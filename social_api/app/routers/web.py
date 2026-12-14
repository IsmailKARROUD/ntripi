"""
routers/web.py — Server-rendered marketing pages and emailed-link landing pages.

Routes:
  GET  /          → Homepage (hero + download CTAs)
  GET  /login     → 302 → /app/ (auth lives in the Flutter app only)
  GET  /register  → 302 → /app/ (auth lives in the Flutter app only)
  GET  /privacy   → Privacy Policy
  GET  /terms     → Terms of Service
  GET  /guidelines → Community Guidelines
  GET  /reset-password       → Password-reset form (link from email)
  POST /web/reset-password
  GET  /verify-email         → Email-verification landing (link from email)
  GET  /robots.txt           → keeps /admin out of search indexes
  GET  /.well-known/apple-app-site-association → iOS universal links
  GET  /.well-known/assetlinks.json            → Android app links
  GET  /manifest.webmanifest → lets Chrome tell a share page the Android app is installed
  GET  /appeal/{token}       → Moderation appeal form (link from email)
  POST /web/appeal
  GET  /appeal               → Request an appeal link by email (suspended users)
  POST /web/appeal-request
  GET  /delete-account       → Delete an account without the app (Play's deletion URL)
  POST /web/delete-account-request
  GET  /delete-account/confirm → What the emailed link will delete; never deletes
  POST /web/delete-account

/app/ is served by the StaticFiles mount in main.py (Flutter web build).
All sign-in/sign-up happens inside the Flutter app — the server renders no
auth forms and sets no session cookie. The appeal pages are the one exception:
a suspended user cannot authenticate at all, so their appeal path must be a
server-rendered form authorized by a signed link instead of a session. The
deletion pages are the other: someone without the app proves the account is
theirs with a single-use link emailed to its address.
"""

from __future__ import annotations

import uuid

from fastapi import APIRouter, BackgroundTasks, Depends, Form, Request, status
from fastapi.responses import (
    HTMLResponse, JSONResponse, PlainTextResponse, RedirectResponse, Response,
)
from sqlalchemy import select
from sqlalchemy.orm import Session

from app.config import Settings, get_settings
from app.constants import help as help_content
from app.constants.guidelines import (
    GUIDELINES_DATE,
    GUIDELINES_VERSION,
    get_guidelines,
)
from app.constants.privacy import PRIVACY_DATE, PRIVACY_VERSION, get_privacy
from app.constants.tos import TOS_DATE, TOS_VERSION, get_tos
from app.database import get_db
from app.errors import ApiError
from app.i18n import resolve_lang, translator
from app.limiter import limiter, retry_after
from app.models.moderation_log import ModerationLog
from app.models.user import User
from app.services import (
    account_service, app_links, appeal_service, appeal_token, auth_service,
    email_change_service, email_service, email_token_service, help_service, seo,
)
from app.services.help_render import render_markdown
from app.templating import templates
from app.validators.password import validate_password_strength

router = APIRouter(tags=["web"])


# ---------------------------------------------------------------------------
# Internal helpers
# ---------------------------------------------------------------------------

def _alt_langs(path: str) -> tuple[str, ...]:
    """The hreflang set for one sitemap entry — the same rule the pages use."""
    from app.i18n import SUPPORTED

    return seo.HELP_CONTENT_LANGS if path.startswith(seo.HELP_PREFIX) else SUPPORTED


def _t(request: Request):
    """Translator bound to the request's resolved language (for page titles)."""
    from app.i18n import translator

    return translator(resolve_lang(request))


# ---------------------------------------------------------------------------
# Public GET pages
# ---------------------------------------------------------------------------

@router.get("/", response_class=HTMLResponse)
def homepage(
    request: Request,
    settings: Settings = Depends(get_settings),
) -> HTMLResponse:
    t = _t(request)
    return templates.TemplateResponse(request, "home.html", {
        "page_title": t("home_title"),
        "page_description": t("home_description"),
        # The same store links the share pages use, so the two never disagree.
        "stores": app_links.store_links(settings),
    })


# Auth lives in the Flutter app — keep redirects so stale bookmarks/old links
# land on the app, which shows its own login when unauthenticated.
@router.get("/login")
def login_page() -> RedirectResponse:
    return RedirectResponse("/app/", status_code=302)


@router.get("/register")
def register_page() -> RedirectResponse:
    return RedirectResponse("/app/", status_code=302)


def _legal_page(
    request: Request,
    *,
    heading_key: str,
    desc_key: str,
    notice_key: str,
    body: str,
    date: str,
    version: str,
) -> HTMLResponse:
    """Render one of the three legal documents in the request's language.

    `notice` is the prevailing-language clause — empty for English, which is
    the authoritative text and so has nothing to prevail over.
    """
    t = _t(request)
    heading = t(heading_key)
    return templates.TemplateResponse(request, "legal.html", {
        "page_title": f"{heading} — Ntripi",
        "page_description": t(desc_key),
        "heading": heading,
        "content": body,
        "last_updated": date,
        "version": version,
        "notice": t(notice_key),
    })


@router.get("/privacy", response_class=HTMLResponse)
def privacy_page(request: Request) -> HTMLResponse:
    return _legal_page(
        request,
        heading_key="legal_privacy_heading",
        desc_key="legal_desc_privacy",
        notice_key="legal_notice_privacy",
        body=get_privacy(resolve_lang(request)),
        date=PRIVACY_DATE,
        version=PRIVACY_VERSION,
    )


@router.get("/terms", response_class=HTMLResponse)
def terms_page(request: Request) -> HTMLResponse:
    return _legal_page(
        request,
        heading_key="legal_terms_heading",
        desc_key="legal_desc_terms",
        notice_key="legal_notice_terms",
        body=get_tos(resolve_lang(request)),
        date=TOS_DATE,
        version=TOS_VERSION,
    )


@router.get("/guidelines", response_class=HTMLResponse)
def guidelines_page(request: Request) -> HTMLResponse:
    return _legal_page(
        request,
        heading_key="legal_guidelines_heading",
        desc_key="legal_desc_guidelines",
        notice_key="legal_notice_guidelines",
        body=get_guidelines(resolve_lang(request)),
        date=GUIDELINES_DATE,
        version=GUIDELINES_VERSION,
    )


# ---------------------------------------------------------------------------
# Password reset + email verification (emailed link landing pages)
# ---------------------------------------------------------------------------

@router.get("/reset-password", response_class=HTMLResponse)
def reset_password_page(request: Request, token: str = "") -> HTMLResponse:
    return templates.TemplateResponse(request, "reset_password.html", {
        "page_title": "Reset password — Ntripi",
        "token": token,
    })


@router.post("/web/reset-password", response_class=HTMLResponse)
def web_reset_password(
    request: Request,
    token: str = Form(...),
    password: str = Form(...),
    password_confirm: str = Form(...),
    db: Session = Depends(get_db),
) -> HTMLResponse:
    def _form_error(msg: str) -> HTMLResponse:
        return templates.TemplateResponse(request, "reset_password.html", {
            "page_title": "Reset password — Ntripi",
            "token": token,
            "error_message": msg,
        }, status_code=200)

    if password != password_confirm:
        return _form_error("Passwords do not match.")
    if len(password) < 8:
        return _form_error("Password must be at least 8 characters.")
    # The shared policy, not an inline copy: it enforces bcrypt's 72-byte cap
    # (bcrypt 5 raises past it, a 500 here) and ASCII-only digits.
    try:
        validate_password_strength(password)
    except ValueError as exc:
        return _form_error(str(exc))

    try:
        auth_service.reset_password(db, token, password)
    except auth_service.AuthError as e:
        # Bad/expired token — re-showing the form won't help; show a terminal page.
        return templates.TemplateResponse(request, "token_invalid.html", {
            "page_title": "Link expired — Ntripi",
            "message": e.message,
        }, status_code=200)

    return templates.TemplateResponse(request, "reset_password_done.html", {
        "page_title": "Password updated — Ntripi",
    })


@router.get("/verify-email", response_class=HTMLResponse)
def verify_email_page(
    request: Request,
    token: str = "",
    db: Session = Depends(get_db),
) -> HTMLResponse:
    try:
        auth_service.verify_email(db, token)
    except auth_service.AuthError as e:
        return templates.TemplateResponse(request, "token_invalid.html", {
            "page_title": "Link expired — Ntripi",
            "message": e.message,
        }, status_code=200)
    return templates.TemplateResponse(request, "email_verified.html", {
        "page_title": "Email verified — Ntripi",
    })


# ---------------------------------------------------------------------------
# robots.txt
# ---------------------------------------------------------------------------

@router.get("/robots.txt", response_class=PlainTextResponse)
def robots_txt(settings: Settings = Depends(get_settings)) -> PlainTextResponse:
    # Only /admin is disallowed — /app deep links are user-shareable and fine to
    # index. The admin pages additionally carry X-Robots-Tag: noindex.
    #
    # No named GPTBot / ClaudeBot / CCBot groups, deliberately: a named
    # user-agent group *replaces* the `*` group for that crawler rather than
    # adding to it, so an "Allow: /" block written to welcome an AI crawler
    # would also hand it /admin. The `*` group already allows everything else.
    return PlainTextResponse(
        "User-agent: *\n"
        "Disallow: /admin/\n"
        "\n"
        f"Sitemap: {seo.absolute('/sitemap.xml', settings)}\n"
    )


# ---------------------------------------------------------------------------
# App-link association files
#
# Fetched by Apple's CDN and Google's verifier, never by people. Each must
# answer 200 application/json at exactly this path: a redirect, an HTML error
# page or a bot challenge fails the association silently and every shared link
# keeps opening in the browser. Unconfigured, both 404 like any unknown path.
# ---------------------------------------------------------------------------

def _association_file(content, media_type: str = "application/json") -> JSONResponse:
    if content is None:
        raise ApiError(
            status_code=status.HTTP_404_NOT_FOUND,
            code="not_found", detail="Not Found.",
        )
    # Identical for every visitor and keyed by nothing but the URL, so public
    # caching is safe; ETagMiddleware keeps an endpoint-set Cache-Control.
    return JSONResponse(
        content,
        media_type=media_type,
        headers={"Cache-Control": "public, max-age=3600"},
    )


@router.get("/.well-known/apple-app-site-association", include_in_schema=False)
def apple_app_site_association(
    settings: Settings = Depends(get_settings),
) -> JSONResponse:
    return _association_file(app_links.apple_app_site_association(settings))


@router.get("/.well-known/assetlinks.json", include_in_schema=False)
def assetlinks_json(settings: Settings = Depends(get_settings)) -> JSONResponse:
    return _association_file(app_links.asset_links(settings))


# The share pages link it so Chrome on Android can say whether the app is
# installed (navigator.getInstalledRelatedApps). Same rules as the two above:
# built from settings, 404 until an Android app is set.
@router.get("/manifest.webmanifest", include_in_schema=False)
def web_manifest(settings: Settings = Depends(get_settings)) -> JSONResponse:
    return _association_file(
        app_links.web_manifest(settings), media_type="application/manifest+json"
    )


# ---------------------------------------------------------------------------
# Machine-readable surfaces
#
# Siblings of robots.txt rather than /help routes: they describe the whole site.
# All three read constants/help/en.py, the same tuple the router walks, so the
# sitemap cannot list a page that does not exist or miss one that does.
# ---------------------------------------------------------------------------

@router.get("/sitemap.xml")
def sitemap_xml(request: Request, settings: Settings = Depends(get_settings)) -> Response:
    # media_type is explicit: TemplateResponse defaults to text/html, and a
    # sitemap served as HTML is silently ignored by every crawler.
    return templates.TemplateResponse(
        request, "sitemap.xml",
        {"pages": [
            (seo.absolute(path, settings), changefreq, priority,
             seo.hreflang_alternates(path, settings, langs=_alt_langs(path)))
            for path, changefreq, priority in seo.sitemap_paths()
        ]},
        media_type="application/xml",
    )


@router.get("/llms.txt", response_class=PlainTextResponse)
def llms_txt(
    lang: str = "en",
    settings: Settings = Depends(get_settings),
) -> PlainTextResponse:
    # `?lang=` only, never the cookie — same rule as llms-full.txt and the search
    # index, so the URL is the whole cache key and public caching stays safe.
    resolved = lang if lang in seo.HELP_CONTENT_LANGS else "en"
    return PlainTextResponse(help_service.llms_txt(resolved, settings))


@router.get("/llms-full.txt", response_class=PlainTextResponse)
def llms_full_txt(
    lang: str = "en",
    settings: Settings = Depends(get_settings),
) -> PlainTextResponse:
    # `lang` from the query string only, like the other machine surfaces: the
    # URL is the whole cache key, so a CDN cannot serve one reader's language
    # to another.
    resolved = lang if lang in seo.HELP_CONTENT_LANGS else "en"
    return PlainTextResponse(help_service.llms_full_txt(resolved, settings))


# ---------------------------------------------------------------------------
# Moderation appeals (public — a suspended user cannot authenticate)
# ---------------------------------------------------------------------------

def _appeal_invalid(request: Request) -> HTMLResponse:
    return templates.TemplateResponse(request, "token_invalid.html", {
        "page_title": "Link expired — Ntripi",
        "message": "This appeal link is invalid or has expired.",
    }, status_code=200)


@router.get("/appeal/{token}", response_class=HTMLResponse)
def appeal_form(request: Request, token: str, db: Session = Depends(get_db)) -> HTMLResponse:
    claims = appeal_token.decode_appeal_token(token)
    if claims is None:
        return _appeal_invalid(request)

    return templates.TemplateResponse(request, "appeal_form.html", {
        "page_title": "Appeal a decision — Ntripi",
        "token": token,
        "action_label": _ACTION_LABELS.get(claims.get("target_type"), "decision"),
    })


# Human-readable subject of the appeal, derived from what the link points at.
_ACTION_LABELS = {"itinerary": "removed itinerary", "user": "account decision"}


@router.post("/web/appeal", response_class=HTMLResponse)
@limiter.limit("10/hour")
def web_appeal_submit(
    request: Request,  # required first positional for slowapi rate limiting
    token: str = Form(...),
    reason: str = Form(""),
    db: Session = Depends(get_db),
) -> HTMLResponse:
    claims = appeal_token.decode_appeal_token(token)
    if claims is None:
        return _appeal_invalid(request)

    try:
        user_id = uuid.UUID(claims["sub"])
        target_id = uuid.UUID(claims["target_id"]) if claims.get("target_id") else None
    except (ValueError, TypeError, KeyError):
        return _appeal_invalid(request)

    user = db.get(User, user_id)
    if user is None or target_id is None:
        return _appeal_invalid(request)

    def _form_error(msg: str) -> HTMLResponse:
        return templates.TemplateResponse(request, "appeal_form.html", {
            "page_title": "Appeal a decision — Ntripi",
            "token": token,
            "action_label": _ACTION_LABELS.get(claims.get("target_type"), "decision"),
            "error_message": msg,
        }, status_code=200)

    try:
        appeal_service.create_appeal(
            db, user, claims.get("target_type", ""), target_id, reason,
            log_id=uuid.UUID(claims["log_id"]) if claims.get("log_id") else None,
        )
    except appeal_service.AppealError as exc:
        return _form_error(exc.message)

    return templates.TemplateResponse(request, "appeal_done.html", {
        "page_title": "Appeal received — Ntripi",
    })


@router.get("/appeal", response_class=HTMLResponse)
def appeal_request_page(request: Request) -> HTMLResponse:
    return templates.TemplateResponse(request, "appeal_request.html", {
        "page_title": "Appeal a decision — Ntripi",
    })


@router.post("/web/appeal-request", response_class=HTMLResponse)
@limiter.limit("5/hour")
def web_appeal_request(
    request: Request,  # required first positional for slowapi rate limiting
    email: str = Form(""),
    db: Session = Depends(get_db),
) -> HTMLResponse:
    """Email a fresh appeal link. Always renders the same confirmation, whether
    or not the address exists — enumeration-safe, like the password-reset flow."""
    address = (email or "").strip().lower()
    if address:
        user = db.execute(select(User).where(User.email == address)).scalar_one_or_none()
        if user is not None:
            action = db.execute(
                select(ModerationLog)
                .where(
                    ModerationLog.target_type == "user",
                    ModerationLog.target_id == user.id,
                    ModerationLog.action.in_(appeal_service.APPEALABLE_ACTIONS),
                )
                .order_by(ModerationLog.created_at.desc())
            ).scalars().first()
            if action is not None:
                link = appeal_token.appeal_link(
                    appeal_token.mint_appeal_token(user.id, "user", user.id, action.id)
                )
                email_service.send_email(
                    to=user.email,
                    subject="Ntripi — Appeal a moderation decision",
                    html=email_service.branded_email_html(
                        "Appeal a moderation decision",
                        "Use the link below to explain why you believe the decision "
                        "against your account was incorrect. A moderator will review it.",
                        "Appeal this decision",
                        link,
                    ),
                )

    return templates.TemplateResponse(request, "appeal_done.html", {
        "page_title": "Check your email — Ntripi",
        "check_email": True,
    })


# ---------------------------------------------------------------------------
# Account deletion without the app (public — Google Play's deletion URL)
#
# Request → an emailed single-use link (email_tokens, purpose account_delete)
# → a page that says what will go → its button erases. The erasure is
# account_service.erase_account, the same as the app's DELETE /users/me.
# ---------------------------------------------------------------------------

_DELETE_PURPOSE = email_token_service.PURPOSE_ACCOUNT_DELETE

# Answered with a page when rate-limited, in the reader's language (main.py).
DELETION_FORM_PATHS = ("/web/delete-account-request", "/web/delete-account")


def _deletion_form(request: Request, error_message: str | None = None) -> HTMLResponse:
    lang = resolve_lang(request)
    t = translator(lang)
    # What deletion keeps is the help block, rendered here: one text in six
    # languages, so the page and the help centre cannot disagree.
    keeps = next(
        block
        for block in help_content.article(lang, "your-data-and-privacy").blocks
        if block.anchor == "what-deletion-keeps"
    )
    return templates.TemplateResponse(request, "delete_account_request.html", {
        "page_title": f"{t('delete_heading')} — Ntripi",
        "page_description": t("delete_description"),
        "keeps_heading": keeps.heading,
        "keeps_html": render_markdown(keeps.body),
        "error_message": error_message,
    })


def _message_page(
    request: Request, heading: str, body: str, note: str | None = None,
    **response_kwargs,
) -> HTMLResponse:
    """Every answer that is only words, in the deletion and email-change flows.
    `note` is a second paragraph, under the message."""
    return templates.TemplateResponse(request, "message.html", {
        "page_title": f"{heading} — Ntripi",
        "heading": heading,
        "body": body,
        "note": note,
    }, **response_kwargs)


def deletion_rate_limited_page(request: Request, exc) -> HTMLResponse:
    """A person can reach this limit, retrying while the email is slow or from a
    shared address, and slowapi's JSON would be a screen of raw English. Registered
    in main.py."""
    t = _t(request)
    return _message_page(
        request, t("share_rate_limited_heading"), t("delete_rate_limited_body"),
        status_code=429, headers={"Retry-After": retry_after(exc)},
    )


def _deletion_link_invalid(request: Request) -> HTMLResponse:
    t = _t(request)
    return templates.TemplateResponse(request, "token_invalid.html", {
        "page_title": f"{t('token_invalid_heading')} — Ntripi",
        "message": t("delete_link_invalid"),
    }, status_code=200)


@router.get("/delete-account", response_class=HTMLResponse)
def delete_account_page(request: Request) -> HTMLResponse:
    return _deletion_form(request)


@router.post("/web/delete-account-request", response_class=HTMLResponse)
@limiter.limit(lambda: get_settings().ACCOUNT_DELETION_RATE_LIMIT)
def web_delete_account_request(
    request: Request,  # required first positional for slowapi rate limiting
    background_tasks: BackgroundTasks,
    email: str = Form(""),
) -> HTMLResponse:
    """Email a deletion link to the account at `email`, if there is one.

    No database session, on purpose: the lookup, the token and the email all
    happen in account_service.send_deletion_link after this response is sent,
    so the page — and the time it takes — is the same for every address.
    """
    address = (email or "").strip()[:254]
    if not address:
        return _deletion_form(request, error_message=_t(request)("delete_email_required"))
    background_tasks.add_task(
        account_service.send_deletion_link, address, resolve_lang(request),
    )
    # The same page for every address, known or not: never branch on the account.
    t = _t(request)
    return _message_page(request, t("delete_sent_heading"), t("delete_sent_body"))


@router.get("/delete-account/confirm", response_class=HTMLResponse)
def delete_account_confirm_page(
    request: Request,
    token: str = "",
    db: Session = Depends(get_db),
) -> HTMLResponse:
    """What the link will delete, and the button that does it.

    Reads the token without spending it: mail scanners open every link in an
    email, so a GET that consumed — or erased — would act before the owner did.
    """
    try:
        user_id = email_token_service.peek(db, token, _DELETE_PURPOSE)
    except email_token_service.InvalidTokenError:
        return _deletion_link_invalid(request)
    user = db.get(User, user_id)
    if user is None:
        return _deletion_link_invalid(request)
    t = _t(request)
    return templates.TemplateResponse(request, "delete_account_confirm.html", {
        "page_title": f"{t('delete_confirm_heading')} — Ntripi",
        "token": token,
        "username": user.username,
        # Their address will be blocked from signing up again — say so first.
        "suspended": not user.is_active,
    })


@router.post("/web/delete-account", response_class=HTMLResponse)
@limiter.limit("10/hour")
def web_delete_account(
    request: Request,  # required first positional for slowapi rate limiting
    token: str = Form(""),
    db: Session = Depends(get_db),
    settings: Settings = Depends(get_settings),
) -> HTMLResponse:
    try:
        user_id = email_token_service.consume(db, token, _DELETE_PURPOSE)
    except email_token_service.InvalidTokenError:
        return _deletion_link_invalid(request)
    user = db.get(User, user_id)
    if user is None:
        return _deletion_link_invalid(request)

    t = _t(request)
    if account_service.erasure_blocked(db, user):
        # Evidence under an open legal escalation: recorded, and erased by the
        # sweep once it closes. The page says nothing about why.
        account_service.defer_erasure(db, user, resolve_lang(request))
        return _message_page(
            request, t("delete_deferred_heading"),
            t("delete_deferred_body", email=settings.PRIVACY_CONTACT_EMAIL),
        )

    account_service.erase_account(db, user)
    return _message_page(request, t("delete_done_heading"), t("delete_done_body"))


# ── Email change (email_change_service) ───────────────────────────────────────
# Two links, each with a page that reads it without spending it — mail scanners
# open every link in an email — and a form whose button acts.

# Answered with a page when rate-limited, in the reader's language (main.py).
EMAIL_CHANGE_FORM_PATHS = ("/web/email-change/review", "/web/email-change/confirm")


def _client(request: Request) -> tuple[str | None, str | None]:
    return (request.client.host if request.client else None,
            request.headers.get("user-agent"))


def _email_change_invalid(request: Request) -> HTMLResponse:
    t = _t(request)
    return templates.TemplateResponse(request, "token_invalid.html", {
        "page_title": f"{t('token_invalid_heading')} — Ntripi",
        "message": t("email_change_link_invalid"),
    }, status_code=200)


def email_change_rate_limited_page(request: Request, exc) -> HTMLResponse:
    """Registered in main.py, like the deletion forms' limit."""
    t = _t(request)
    return _message_page(
        request, t("share_rate_limited_heading"), t("email_change_rate_limited_body"),
        status_code=429, headers={"Retry-After": retry_after(exc)},
    )


_OUTCOME_MESSAGES = {
    email_change_service.APPROVED: ("email_change_approved_heading", "email_change_approved_body"),
    email_change_service.CONFIRMED: ("email_change_confirmed_heading", "email_change_confirmed_body"),
    email_change_service.CHANGED: ("email_changed_heading", "email_change_done_body"),
    email_change_service.CANCELLED: ("email_change_cancelled_heading", "email_change_cancelled_body"),
    email_change_service.TAKEN: ("email_change_taken_heading", "email_change_taken_body"),
}


def _email_change_outcome(request: Request, outcome) -> HTMLResponse:
    if outcome.kind == email_change_service.INVALID:
        return _email_change_invalid(request)
    t = _t(request)
    heading, body = _OUTCOME_MESSAGES[outcome.kind]
    return _message_page(
        request, t(heading), t(body, new=outcome.new_email or ""),
        note=t(outcome.note) if outcome.note else None,
    )


@router.get("/email-change/review", response_class=HTMLResponse)
def email_change_review_page(
    request: Request,
    token: str = "",
    db: Session = Depends(get_db),
) -> HTMLResponse:
    """The old address's page: approve ("both" mode) or cancel."""
    view = email_change_service.view_review(db, token)
    if view is None:
        return _email_change_invalid(request)
    t = _t(request)
    return templates.TemplateResponse(request, "email_change_review.html", {
        "page_title": f"{t('email_change_heading')} — Ntripi",
        "token": token,
        "username": view.username,
        "new_email": view.masked_new_email,
        "wait": view.mode == email_change_service.MODE_WAIT,
        "can_approve": view.can_approve,
    })


@router.post("/web/email-change/review", response_class=HTMLResponse)
@limiter.limit("10/hour")
def web_email_change_review(
    request: Request,  # required first positional for slowapi rate limiting
    background_tasks: BackgroundTasks,
    token: str = Form(""),
    action: str = Form(""),
    db: Session = Depends(get_db),
) -> HTMLResponse:
    ip, user_agent = _client(request)
    if action == "approve":
        outcome = email_change_service.approve(db, token, ip=ip, user_agent=user_agent)
    elif action == "cancel":
        outcome = email_change_service.cancel(db, token, ip=ip, user_agent=user_agent)
    else:
        return _email_change_invalid(request)
    background_tasks.add_task(email_change_service.send, outcome.mails)
    return _email_change_outcome(request, outcome)


@router.get("/email-change/confirm", response_class=HTMLResponse)
def email_change_confirm_page(
    request: Request,
    token: str = "",
    db: Session = Depends(get_db),
) -> HTMLResponse:
    """The new address's page: confirm it."""
    found = email_change_service.view_confirm(db, token)
    if found is None:
        return _email_change_invalid(request)
    username, new_email = found
    t = _t(request)
    return templates.TemplateResponse(request, "email_change_confirm.html", {
        "page_title": f"{t('email_change_new_heading')} — Ntripi",
        "token": token,
        "username": username,
        "new_email": new_email,
    })


@router.post("/web/email-change/confirm", response_class=HTMLResponse)
@limiter.limit("10/hour")
def web_email_change_confirm(
    request: Request,  # required first positional for slowapi rate limiting
    background_tasks: BackgroundTasks,
    token: str = Form(""),
    db: Session = Depends(get_db),
) -> HTMLResponse:
    ip, user_agent = _client(request)
    outcome = email_change_service.confirm(db, token, ip=ip, user_agent=user_agent)
    background_tasks.add_task(email_change_service.send, outcome.mails)
    return _email_change_outcome(request, outcome)
