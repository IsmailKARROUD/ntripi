"""i18n.py — Lightweight translations for server-rendered web pages.

Stdlib only — no gettext catalogs or extra dependencies. Templates call the
`_('key')` global (injected via a context processor in templating.py) and read
`lang` for the <html lang>/<html dir> attributes and the language switcher.

Language resolution order: ?lang= query override → ntripi_lang cookie →
Accept-Language header (first tag whose primary subtag is supported) →
English default.

SUPPORTED must stay in step with the Flutter app's kAppLocaleCodes: the app
appends ?lang=<its locale> when it opens a legal page in the browser, and a
code missing here would silently serve English.
"""

from __future__ import annotations

from starlette.requests import Request

SUPPORTED = ("en", "fr", "ar", "de", "es", "zh")

# Native language names for the switcher — deliberately untranslated.
LANG_NAMES = {
    "en": "English",
    "fr": "Français",
    "ar": "العربية",
    "de": "Deutsch",
    "es": "Español",
    "zh": "中文",
}

# Languages rendered right-to-left (drives <html dir=...>).
RTL_LANGS = ("ar",)

# key -> {lang: text}. UI chrome and page copy only — the legal bodies live in
# app/constants/legal/<lang>.py. `translator()` falls back to English per key,
# so a missing translation degrades rather than breaking the page.
TRANSLATIONS: dict[str, dict[str, str]] = {
    # ── Nav / footer chrome (_base.html) ──────────────────────────────────
    "footer_privacy": {
        "en": "Privacy",
        "fr": "Confidentialité",
        "ar": "الخصوصية",
        "de": "Datenschutz",
        "es": "Privacidad",
        "zh": "隐私",
    },
    "footer_terms": {
        "en": "Terms",
        "fr": "Conditions",
        "ar": "الشروط",
        "de": "Bedingungen",
        "es": "Condiciones",
        "zh": "条款",
    },
    "footer_guidelines": {
        "en": "Guidelines",
        "fr": "Règles",
        "ar": "إرشادات المجتمع",
        "de": "Richtlinien",
        "es": "Normas",
        "zh": "社区准则",
    },
    "meta_default_desc": {
        "en": "Travel itineraries, shared.",
        "fr": "Des itinéraires de voyage, partagés.",
        "ar": "مسارات للرحلات، تتم مشاركتها.",
        "de": "Reiserouten, geteilt.",
        "es": "Itinerarios de viaje, compartidos.",
        "zh": "分享旅行行程。",
    },
    # login_submit is kept: reset_password_done.html labels its /app/ CTA with it.
    "login_submit": {
        "en": "Sign in",
        "fr": "Se connecter",
        "ar": "تسجيل الدخول",
        "de": "Anmelden",
        "es": "Iniciar sesión",
        "zh": "登录",
    },
    # ── Password reset ────────────────────────────────────────────────────
    "reset_title": {
        "en": "Reset password — Ntripi",
        "fr": "Réinitialiser — Ntripi",
        "ar": "إعادة تعيين كلمة المرور — Ntripi",
        "de": "Passwort zurücksetzen — Ntripi",
        "es": "Restablecer contraseña — Ntripi",
        "zh": "重置密码 — Ntripi",
    },
    "reset_heading": {
        "en": "Set a new password",
        "fr": "Définir un nouveau mot de passe",
        "ar": "عيّن كلمة مرور جديدة",
        "de": "Neues Passwort festlegen",
        "es": "Establece una nueva contraseña",
        "zh": "设置新密码",
    },
    "reset_new_password": {
        "en": "New password",
        "fr": "Nouveau mot de passe",
        "ar": "كلمة المرور الجديدة",
        "de": "Neues Passwort",
        "es": "Nueva contraseña",
        "zh": "新密码",
    },
    "reset_password_placeholder": {
        "en": "At least 8 characters, one number",
        "fr": "Au moins 8 caractères, un chiffre",
        "ar": "8 أحرف على الأقل، ورقم واحد",
        "de": "Mindestens 8 Zeichen, eine Ziffer",
        "es": "Al menos 8 caracteres y un número",
        "zh": "至少 8 个字符，包含一个数字",
    },
    "reset_confirm": {
        "en": "Confirm new password",
        "fr": "Confirmer le nouveau mot de passe",
        "ar": "تأكيد كلمة المرور الجديدة",
        "de": "Neues Passwort bestätigen",
        "es": "Confirma la nueva contraseña",
        "zh": "确认新密码",
    },
    "reset_submit": {
        "en": "Update password",
        "fr": "Mettre à jour le mot de passe",
        "ar": "تحديث كلمة المرور",
        "de": "Passwort aktualisieren",
        "es": "Actualizar contraseña",
        "zh": "更新密码",
    },
    "reset_done_heading": {
        "en": "Password updated",
        "fr": "Mot de passe mis à jour",
        "ar": "تم تحديث كلمة المرور",
        "de": "Passwort aktualisiert",
        "es": "Contraseña actualizada",
        "zh": "密码已更新",
    },
    "reset_done_body": {
        "en": "Your password has been changed. You can now sign in with your new password.",
        "fr": "Votre mot de passe a été changé. Vous pouvez maintenant vous connecter avec votre nouveau mot de passe.",
        "ar": "تم تغيير كلمة المرور. يمكنك الآن تسجيل الدخول بكلمة المرور الجديدة.",
        "de": "Ihr Passwort wurde geändert. Sie können sich jetzt mit dem neuen Passwort anmelden.",
        "es": "Tu contraseña se ha cambiado. Ya puedes iniciar sesión con la nueva contraseña.",
        "zh": "您的密码已更改。现在可以使用新密码登录。",
    },
    # "Forgot password?"'s emails (auth_service.send_password_reset), in the
    # language the app sent. An account without a password chooses one: it signs
    # in with Google (the button is quoted with the sign-in screen's own label,
    # loginContinueWithProvider), or it lost Google with an email change.
    "reset_email_subject": {
        "en": "Reset your Ntripi password",
        "fr": "Réinitialisez votre mot de passe Ntripi",
        "ar": "أعِد تعيين كلمة مرور حسابك على Ntripi",
        "de": "Setzen Sie Ihr Ntripi-Passwort zurück",
        "es": "Restablece tu contraseña de Ntripi",
        "zh": "重置你的 Ntripi 密码",
    },
    "reset_email_heading": {
        "en": "Reset your password",
        "fr": "Réinitialisez votre mot de passe",
        "ar": "أعِد تعيين كلمة المرور",
        "de": "Passwort zurücksetzen",
        "es": "Restablece tu contraseña",
        "zh": "重置密码",
    },
    "reset_email_body": {
        "en": "We received a request to reset your password. This link expires in 30 minutes. If you didn't ask for this, ignore this email: your password stays as it is.",
        "fr": "Nous avons reçu une demande de réinitialisation de votre mot de passe. Ce lien expire dans 30 minutes. Si vous n’êtes pas à l’origine de cette demande, ignorez cet e-mail : votre mot de passe reste inchangé.",
        "ar": "تلقّينا طلبًا لإعادة تعيين كلمة المرور. تنتهي صلاحية هذا الرابط خلال 30 دقيقة. وإن لم تطلب ذلك، فتجاهل هذه الرسالة: تبقى كلمة المرور كما هي.",
        "de": "Wir haben eine Anfrage erhalten, Ihr Passwort zurückzusetzen. Dieser Link läuft in 30 Minuten ab. Haben Sie das nicht angefordert, ignorieren Sie diese E-Mail: Ihr Passwort bleibt unverändert.",
        "es": "Hemos recibido una solicitud para restablecer tu contraseña. Este enlace caduca en 30 minutos. Si no lo has pedido tú, ignora este correo: tu contraseña no cambia.",
        "zh": "我们收到了重置你密码的请求。此链接将在 30 分钟后失效。如果这不是你本人提出的，请忽略这封邮件，你的密码不会改变。",
    },
    "reset_email_button": {
        "en": "Reset password",
        "fr": "Réinitialiser le mot de passe",
        "ar": "إعادة تعيين كلمة المرور",
        "de": "Passwort zurücksetzen",
        "es": "Restablecer contraseña",
        "zh": "重置密码",
    },
    "choose_password_email_subject": {
        "en": "Choose a password for your Ntripi account",
        "fr": "Choisissez un mot de passe pour votre compte Ntripi",
        "ar": "اختر كلمة مرور لحسابك على Ntripi",
        "de": "Wählen Sie ein Passwort für Ihr Ntripi-Konto",
        "es": "Elige una contraseña para tu cuenta de Ntripi",
        "zh": "为你的 Ntripi 账号设置密码",
    },
    "choose_password_email_heading": {
        "en": "Choose a password",
        "fr": "Choisissez un mot de passe",
        "ar": "اختر كلمة مرور",
        "de": "Passwort wählen",
        "es": "Elige una contraseña",
        "zh": "设置密码",
    },
    "choose_password_email_body_google": {
        "en": "We received a request to reset the password of the Ntripi account that uses this email address. This account signs in with Google, so it has no password and needs none: “Continue with Google” keeps working. If you'd like a password too — for example to sign in on a phone that can't use Google sign-in — choose one with this link. It expires in 30 minutes. If you didn't ask for this, ignore this email: nothing changes.",
        "fr": "Nous avons reçu une demande de réinitialisation du mot de passe du compte Ntripi qui utilise cette adresse e-mail. Ce compte se connecte avec Google : il n’a pas de mot de passe et n’en a pas besoin, « Continuer avec Google » continue de fonctionner. Si vous souhaitez aussi un mot de passe — par exemple pour vous connecter sur un téléphone qui ne peut pas utiliser la connexion avec Google —, choisissez-le avec ce lien. Il expire dans 30 minutes. Si vous n’êtes pas à l’origine de cette demande, ignorez cet e-mail : rien ne change.",
        "ar": "تلقّينا طلبًا لإعادة تعيين كلمة مرور حساب Ntripi المرتبط بعنوان البريد الإلكتروني هذا. يسجّل هذا الحساب الدخول باستخدام Google، فلا كلمة مرور له ولا يحتاج إليها: يظل «تسجيل الدخول باستخدام Google» يعمل. وإن أردت كلمة مرور أيضًا — مثلًا لتسجيل الدخول على هاتف لا يتيح تسجيل الدخول باستخدام Google — فاخترها عبر هذا الرابط. تنتهي صلاحيته خلال 30 دقيقة. وإن لم تطلب ذلك، فتجاهل هذه الرسالة: لن يتغيّر شيء.",
        "de": "Wir haben eine Anfrage erhalten, das Passwort des Ntripi-Kontos mit dieser E-Mail-Adresse zurückzusetzen. Dieses Konto meldet sich mit Google an, hat also kein Passwort und braucht keines: „Weiter mit Google“ funktioniert weiterhin. Möchten Sie zusätzlich ein Passwort – zum Beispiel, um sich auf einem Telefon anzumelden, das die Google-Anmeldung nicht nutzen kann –, wählen Sie es über diesen Link. Er läuft in 30 Minuten ab. Haben Sie das nicht angefordert, ignorieren Sie diese E-Mail: Es ändert sich nichts.",
        "es": "Hemos recibido una solicitud para restablecer la contraseña de la cuenta de Ntripi que usa esta dirección de correo. Esta cuenta inicia sesión con Google, así que no tiene contraseña ni la necesita: «Continuar con Google» sigue funcionando. Si también quieres una contraseña —por ejemplo, para iniciar sesión en un teléfono que no puede usar el inicio de sesión con Google—, elígela con este enlace. Caduca en 30 minutos. Si no lo has pedido tú, ignora este correo: no cambia nada.",
        "zh": "我们收到了为使用此邮箱的 Ntripi 账号重置密码的请求。这个账号通过 Google 登录，因此没有密码，也不需要密码：“使用 Google 继续”仍然可用。如果你还想要一个密码（例如在无法使用 Google 登录的手机上登录），请通过此链接设置。链接将在 30 分钟后失效。如果这不是你本人提出的，请忽略这封邮件，什么都不会改变。",
    },
    "choose_password_email_body": {
        "en": "We received a request to reset the password of the Ntripi account that uses this email address. This account has no password, and since its email address changed it no longer signs in with Google. Choose a password with this link to sign in again. It expires in 30 minutes. If you didn't ask for this, ignore this email: nothing changes.",
        "fr": "Nous avons reçu une demande de réinitialisation du mot de passe du compte Ntripi qui utilise cette adresse e-mail. Ce compte n’a pas de mot de passe et, depuis le changement de son adresse e-mail, il ne se connecte plus avec Google. Choisissez un mot de passe avec ce lien pour vous connecter de nouveau. Il expire dans 30 minutes. Si vous n’êtes pas à l’origine de cette demande, ignorez cet e-mail : rien ne change.",
        "ar": "تلقّينا طلبًا لإعادة تعيين كلمة مرور حساب Ntripi المرتبط بعنوان البريد الإلكتروني هذا. لا كلمة مرور لهذا الحساب، ولم يعد يسجّل الدخول باستخدام Google منذ تغيّر عنوان بريده الإلكتروني. اختر كلمة مرور عبر هذا الرابط لتسجّل الدخول من جديد. تنتهي صلاحيته خلال 30 دقيقة. وإن لم تطلب ذلك، فتجاهل هذه الرسالة: لن يتغيّر شيء.",
        "de": "Wir haben eine Anfrage erhalten, das Passwort des Ntripi-Kontos mit dieser E-Mail-Adresse zurückzusetzen. Dieses Konto hat kein Passwort und meldet sich seit der Änderung seiner E-Mail-Adresse nicht mehr mit Google an. Wählen Sie über diesen Link ein Passwort, um sich wieder anzumelden. Er läuft in 30 Minuten ab. Haben Sie das nicht angefordert, ignorieren Sie diese E-Mail: Es ändert sich nichts.",
        "es": "Hemos recibido una solicitud para restablecer la contraseña de la cuenta de Ntripi que usa esta dirección de correo. Esta cuenta no tiene contraseña y, desde que cambió su dirección de correo, ya no inicia sesión con Google. Elige una contraseña con este enlace para volver a iniciar sesión. Caduca en 30 minutos. Si no lo has pedido tú, ignora este correo: no cambia nada.",
        "zh": "我们收到了为使用此邮箱的 Ntripi 账号重置密码的请求。这个账号没有密码，而且自邮箱地址更改后已不能再用 Google 登录。请通过此链接设置密码，以便重新登录。链接将在 30 分钟后失效。如果这不是你本人提出的，请忽略这封邮件，什么都不会改变。",
    },
    "choose_password_email_button": {
        "en": "Choose a password",
        "fr": "Choisir un mot de passe",
        "ar": "اختيار كلمة مرور",
        "de": "Passwort wählen",
        "es": "Elegir una contraseña",
        "zh": "设置密码",
    },
    # ── Email verified / token invalid ────────────────────────────────────
    "email_verified_heading": {
        "en": "Email verified",
        "fr": "E-mail vérifié",
        "ar": "تم تأكيد البريد الإلكتروني",
        "de": "E-Mail bestätigt",
        "es": "Correo verificado",
        "zh": "邮箱已验证",
    },
    "email_verified_body": {
        "en": "Your email is verified. You can head back to the app.",
        "fr": "Votre e-mail est vérifié. Vous pouvez retourner dans l'application.",
        "ar": "تم تأكيد بريدك الإلكتروني. يمكنك العودة إلى التطبيق.",
        "de": "Ihre E-Mail-Adresse ist bestätigt. Sie können zur App zurückkehren.",
        "es": "Tu correo está verificado. Ya puedes volver a la aplicación.",
        "zh": "您的邮箱已通过验证，可以返回应用了。",
    },
    "open_ntripi": {
        "en": "Open Ntripi",
        "fr": "Ouvrir Ntripi",
        "ar": "افتح Ntripi",
        "de": "Ntripi öffnen",
        "es": "Abrir Ntripi",
        "zh": "打开 Ntripi",
    },
    "token_invalid_heading": {
        "en": "Link no longer valid",
        "fr": "Lien expiré",
        "ar": "انتهت صلاحية الرابط",
        "de": "Link nicht mehr gültig",
        "es": "El enlace ya no es válido",
        "zh": "链接已失效",
    },
    "token_invalid_body": {
        "en": "This link has expired or already been used.",
        "fr": "Ce lien a expiré ou a déjà été utilisé.",
        "ar": "انتهت صلاحية هذا الرابط أو سبق استخدامه.",
        "de": "Dieser Link ist abgelaufen oder wurde bereits verwendet.",
        "es": "Este enlace ha caducado o ya se ha utilizado.",
        "zh": "此链接已过期或已被使用。",
    },
    # ── Emails (email_service.branded_email_html) ─────────────────────────
    # Printed under every email's button. The English text is the line the
    # builder carried before it was translated — existing emails are unchanged.
    "email_button_fallback": {
        "en": "If the button doesn't work, paste this link into your browser:",
        "fr": "Si le bouton ne fonctionne pas, collez ce lien dans votre navigateur :",
        "ar": "إن لم يعمل الزر، فالصق هذا الرابط في متصفحك:",
        "de": "Falls die Schaltfläche nicht funktioniert, fügen Sie diesen Link in Ihren Browser ein:",
        "es": "Si el botón no funciona, pega este enlace en tu navegador:",
        "zh": "如果按钮无法使用，请将此链接粘贴到浏览器中：",
    },
    # ── Account deletion without the app (/delete-account) ────────────────
    # The pages, the link email and the email sent when a deferred deletion is
    # done. What a deletion keeps is NOT here: it is the help block
    # your-data-and-privacy#what-deletion-keeps, rendered on the page.
    "delete_heading": {
        "en": "Delete your Ntripi account",
        "fr": "Supprimer votre compte Ntripi",
        "ar": "حذف حسابك على Ntripi",
        "de": "Ihr Ntripi-Konto löschen",
        "es": "Eliminar tu cuenta de Ntripi",
        "zh": "删除你的 Ntripi 账号",
    },
    "delete_description": {
        "en": "Delete your Ntripi account without the app: enter your account's email address and confirm with the link we send it.",
        "fr": "Supprimez votre compte Ntripi sans l’application : saisissez l’adresse e-mail de votre compte et confirmez avec le lien que nous y envoyons.",
        "ar": "احذف حسابك على Ntripi دون التطبيق: أدخل عنوان البريد الإلكتروني لحسابك، ثم أكّد بالرابط الذي نرسله إليه.",
        "de": "Löschen Sie Ihr Ntripi-Konto ohne die App: Geben Sie die E-Mail-Adresse Ihres Kontos ein und bestätigen Sie mit dem Link, den wir dorthin senden.",
        "es": "Elimina tu cuenta de Ntripi sin la aplicación: escribe la dirección de correo de tu cuenta y confirma con el enlace que te enviamos.",
        "zh": "无需应用即可删除你的 Ntripi 账号：输入账号所用的电子邮箱，再用我们发到该邮箱的链接确认。",
    },
    "delete_intro": {
        "en": "No longer have the app? Enter the email address of your Ntripi account. We'll send that address a link: open it within an hour and confirm, and the account is deleted.",
        "fr": "Vous n’avez plus l’application ? Saisissez l’adresse e-mail de votre compte Ntripi. Nous envoyons un lien à cette adresse : ouvrez-le dans l’heure et confirmez, et le compte est supprimé.",
        "ar": "ألم يعد التطبيق لديك؟ أدخل عنوان البريد الإلكتروني لحسابك على Ntripi. سنرسل إلى هذا العنوان رابطًا: افتحه خلال ساعة وأكّد، فيُحذف الحساب.",
        "de": "Sie haben die App nicht mehr? Geben Sie die E-Mail-Adresse Ihres Ntripi-Kontos ein. Wir senden an diese Adresse einen Link: Öffnen Sie ihn innerhalb einer Stunde und bestätigen Sie, dann wird das Konto gelöscht.",
        "es": "¿Ya no tienes la aplicación? Escribe la dirección de correo de tu cuenta de Ntripi. Enviaremos un enlace a esa dirección: ábrelo antes de una hora y confirma, y la cuenta se eliminará.",
        "zh": "手机上已经没有这个应用了？请输入你的 Ntripi 账号所用的电子邮箱。我们会向该邮箱发送一个链接：在一小时内打开并确认，账号即被删除。",
    },
    "delete_in_app": {
        "en": "Still have the app? You can delete your account there too: your profile's edit screen, under Security ▸ Delete account.",
        "fr": "Vous avez encore l’application ? Vous pouvez aussi y supprimer votre compte : sur l’écran de modification de votre profil, sous Sécurité ▸ Supprimer le compte.",
        "ar": "ما زال التطبيق لديك؟ يمكنك حذف حسابك منه أيضًا: من شاشة تحرير ملفك الشخصي، تحت الأمان ▸ حذف الحساب.",
        "de": "Sie haben die App noch? Dort können Sie Ihr Konto ebenfalls löschen: im Bearbeitungsbildschirm Ihres Profils unter Sicherheit ▸ Konto löschen.",
        "es": "¿Aún tienes la aplicación? También puedes eliminar tu cuenta allí: en la pantalla de edición de tu perfil, en Seguridad ▸ Eliminar cuenta.",
        "zh": "应用还在？你也可以在应用里删除账号：个人资料的编辑页面，安全 ▸ 删除账号。",
    },
    "delete_email_label": {
        "en": "Email address",
        "fr": "Adresse e-mail",
        "ar": "عنوان البريد الإلكتروني",
        "de": "E-Mail-Adresse",
        "es": "Dirección de correo",
        "zh": "电子邮箱",
    },
    "delete_submit": {
        "en": "Send the link",
        "fr": "Envoyer le lien",
        "ar": "أرسل الرابط",
        "de": "Link senden",
        "es": "Enviar el enlace",
        "zh": "发送链接",
    },
    "delete_email_required": {
        "en": "Enter the email address of your account.",
        "fr": "Saisissez l’adresse e-mail de votre compte.",
        "ar": "أدخل عنوان البريد الإلكتروني لحسابك.",
        "de": "Geben Sie die E-Mail-Adresse Ihres Kontos ein.",
        "es": "Escribe la dirección de correo de tu cuenta.",
        "zh": "请输入账号所用的电子邮箱。",
    },
    "delete_more": {
        "en": "Your data and privacy, in full",
        "fr": "Vos données et votre vie privée, en détail",
        "ar": "بياناتك وخصوصيتك بالتفصيل",
        "de": "Ihre Daten und Ihr Datenschutz im Detail",
        "es": "Tus datos y tu privacidad, en detalle",
        "zh": "关于你的数据与隐私的完整说明",
    },
    "delete_sent_heading": {
        "en": "Check your email",
        "fr": "Consultez vos e-mails",
        "ar": "تفقّد بريدك الإلكتروني",
        "de": "Sehen Sie in Ihr Postfach",
        "es": "Revisa tu correo",
        "zh": "请查收邮件",
    },
    "delete_sent_body": {
        "en": "If that address belongs to a Ntripi account, we've sent it a link to delete the account. The link works for one hour. Nothing arrived? Check your spam folder, or ask again in a few minutes. We send at most two links a day.",
        "fr": "Si cette adresse correspond à un compte Ntripi, nous lui avons envoyé un lien pour supprimer le compte. Le lien est valable une heure. Rien reçu ? Vérifiez vos courriers indésirables, ou refaites la demande dans quelques minutes. Nous envoyons au plus deux liens par jour.",
        "ar": "إن كان هذا العنوان يخصّ حسابًا على Ntripi، فقد أرسلنا إليه رابطًا لحذف الحساب. ويبقى الرابط صالحًا ساعة واحدة. لم يصلك شيء؟ تفقّد مجلد الرسائل غير المرغوب فيها، أو أعد الطلب بعد بضع دقائق. نرسل رابطين على الأكثر في اليوم.",
        "de": "Gehört diese Adresse zu einem Ntripi-Konto, haben wir ihr einen Link zum Löschen des Kontos geschickt. Der Link gilt eine Stunde. Nichts angekommen? Sehen Sie im Spam-Ordner nach, oder fragen Sie in ein paar Minuten erneut an. Wir senden höchstens zwei Links pro Tag.",
        "es": "Si esa dirección pertenece a una cuenta de Ntripi, le hemos enviado un enlace para eliminar la cuenta. El enlace es válido durante una hora. ¿No te ha llegado nada? Revisa la carpeta de spam o vuelve a pedirlo dentro de unos minutos. Enviamos como máximo dos enlaces al día.",
        "zh": "如果该邮箱属于某个 Ntripi 账号，我们已向它发送了删除账号的链接。链接在一小时内有效。没收到？请查看垃圾邮件文件夹，或几分钟后再申请一次。每天最多发送两个链接。",
    },
    "delete_confirm_heading": {
        "en": "Delete this account?",
        "fr": "Supprimer ce compte ?",
        "ar": "هل تريد حذف هذا الحساب؟",
        "de": "Dieses Konto löschen?",
        "es": "¿Eliminar esta cuenta?",
        "zh": "要删除这个账号吗？",
    },
    "delete_confirm_body": {
        "en": "This permanently deletes the account, its trips with their photos, its connections and its saved trips. It can't be undone.",
        "fr": "Cela supprime définitivement le compte, ses voyages avec leurs photos, ses abonnements et abonnés, et ses voyages enregistrés. C’est irréversible.",
        "ar": "يحذف هذا الحسابَ نهائيًا، ومعه مساراته وصورها وصِلاته ومساراته المحفوظة. ولا يمكن التراجع عنه.",
        "de": "Damit werden das Konto, seine Reisen samt Fotos, seine Verbindungen und seine gespeicherten Reisen endgültig gelöscht. Das lässt sich nicht rückgängig machen.",
        "es": "Esto elimina para siempre la cuenta, sus viajes con sus fotos, sus conexiones y sus viajes guardados. No se puede deshacer.",
        "zh": "这会永久删除该账号、它的行程及照片、关注关系和保存的行程，且无法撤销。",
    },
    "delete_confirm_keeps": {
        "en": "Ratings and reviews it wrote stay on the trips they rate, without its name.",
        "fr": "Les évaluations et les avis qu’il a rédigés restent sur les voyages évalués, sans son nom.",
        "ar": "وتبقى التقييمات والمراجعات التي كتبها على المسارات التي قيّمها، دون اسمه.",
        "de": "Bewertungen und Rezensionen, die es geschrieben hat, bleiben ohne seinen Namen bei den bewerteten Reisen.",
        "es": "Las valoraciones y reseñas que escribió se quedan en los viajes valorados, sin su nombre.",
        "zh": "它写过的评分和点评会留在被评价的行程上，但不再署它的名字。",
    },
    "delete_keeps_link": {
        "en": "What stays after deletion",
        "fr": "Ce qui reste après la suppression",
        "ar": "ما يبقى بعد الحذف",
        "de": "Was nach der Löschung bleibt",
        "es": "Qué se conserva tras la eliminación",
        "zh": "删除后会保留什么",
    },
    "delete_confirm_suspended": {
        "en": "This account is suspended. Once it is deleted, its email address can't be used to create a new account.",
        "fr": "Ce compte est suspendu. Une fois supprimé, son adresse e-mail ne pourra plus servir à créer un nouveau compte.",
        "ar": "هذا الحساب موقوف. وبعد حذفه لن يمكن استخدام عنوان بريده الإلكتروني لإنشاء حساب جديد.",
        "de": "Dieses Konto ist gesperrt. Nach der Löschung kann seine E-Mail-Adresse nicht mehr für ein neues Konto verwendet werden.",
        "es": "Esta cuenta está suspendida. Una vez eliminada, su dirección de correo no podrá usarse para crear una cuenta nueva.",
        "zh": "该账号已被停用。删除后，它的电子邮箱将无法再用于注册新账号。",
    },
    "delete_confirm_button": {
        "en": "Delete my account permanently",
        "fr": "Supprimer définitivement mon compte",
        "ar": "احذف حسابي نهائيًا",
        "de": "Mein Konto endgültig löschen",
        "es": "Eliminar mi cuenta para siempre",
        "zh": "永久删除我的账号",
    },
    "delete_confirm_cancel": {
        "en": "Keep my account",
        "fr": "Garder mon compte",
        "ar": "أبقِ على حسابي",
        "de": "Konto behalten",
        "es": "Conservar mi cuenta",
        "zh": "保留我的账号",
    },
    "delete_done_heading": {
        "en": "Your account has been deleted",
        "fr": "Votre compte a été supprimé",
        "ar": "حُذف حسابك",
        "de": "Ihr Konto wurde gelöscht",
        "es": "Tu cuenta se ha eliminado",
        "zh": "你的账号已删除",
    },
    "delete_done_body": {
        "en": "Your Ntripi account and its content have been deleted. A device still signed in is signed out the next time it connects.",
        "fr": "Votre compte Ntripi et son contenu ont été supprimés. Un appareil encore connecté sera déconnecté la prochaine fois qu’il se connectera.",
        "ar": "حُذف حسابك على Ntripi ومحتواه. وأي جهاز ما زال مسجَّل الدخول يُسجَّل خروجه في المرة التالية التي يتصل فيها.",
        "de": "Ihr Ntripi-Konto und seine Inhalte wurden gelöscht. Ein noch angemeldetes Gerät wird bei seiner nächsten Verbindung abgemeldet.",
        "es": "Tu cuenta de Ntripi y su contenido se han eliminado. Un dispositivo que siga con la sesión iniciada la cerrará la próxima vez que se conecte.",
        "zh": "你的 Ntripi 账号及其内容已删除。仍处于登录状态的设备会在下次联网时自动退出。",
    },
    "delete_deferred_heading": {
        "en": "We've received your request",
        "fr": "Nous avons bien reçu votre demande",
        "ar": "تلقّينا طلبك",
        "de": "Wir haben Ihre Anfrage erhalten",
        "es": "Hemos recibido tu solicitud",
        "zh": "我们已收到你的请求",
    },
    # Neutral on purpose: never says why — a legal hold is not ours to announce.
    "delete_deferred_body": {
        "en": "We can't delete this account straight away. It will be deleted automatically as soon as we can, and we'll email you when it's done. Questions: {email}",
        "fr": "Nous ne pouvons pas supprimer ce compte tout de suite. Il sera supprimé automatiquement dès que possible, et nous vous écrirons quand ce sera fait. Une question : {email}",
        "ar": "لا يمكننا حذف هذا الحساب فورًا. سيُحذف تلقائيًا في أقرب وقت ممكن، وسنراسلك عند إتمام ذلك. لأي سؤال: {email}",
        "de": "Wir können dieses Konto nicht sofort löschen. Es wird automatisch gelöscht, sobald es möglich ist, und wir schreiben Ihnen, wenn es erledigt ist. Fragen: {email}",
        "es": "No podemos eliminar esta cuenta de inmediato. Se eliminará automáticamente en cuanto sea posible, y te escribiremos cuando esté hecho. Preguntas: {email}",
        "zh": "我们暂时无法立即删除该账号。它会在条件允许时自动删除，完成后我们会发邮件告诉你。如有疑问：{email}",
    },
    "delete_link_invalid": {
        "en": "This link has expired or has already been used. Ask for a new one on the page where you requested it.",
        "fr": "Ce lien a expiré ou a déjà été utilisé. Demandez-en un nouveau sur la page où vous l’avez demandé.",
        "ar": "انتهت صلاحية هذا الرابط أو سبق استخدامه. اطلب رابطًا جديدًا من الصفحة التي طلبته منها.",
        "de": "Dieser Link ist abgelaufen oder wurde bereits verwendet. Fordern Sie auf der Seite, auf der Sie ihn angefordert haben, einen neuen an.",
        "es": "Este enlace ha caducado o ya se ha utilizado. Pide uno nuevo en la página donde lo solicitaste.",
        "zh": "此链接已过期或已被使用。请回到申请页面重新获取。",
    },
    "delete_rate_limited_body": {
        "en": "Too many deletion requests came from this connection. Try again later, and check your spam folder: a link may already be on its way.",
        "fr": "Trop de demandes de suppression sont venues de cette connexion. Réessayez plus tard, et vérifiez vos courriers indésirables : un lien est peut-être déjà en route.",
        "ar": "وردت طلبات حذف كثيرة جدًا من هذا الاتصال. حاول مجددًا لاحقًا، وتفقّد مجلد الرسائل غير المرغوب فيها، فربما أُرسل الرابط بالفعل.",
        "de": "Von dieser Verbindung kamen zu viele Löschanfragen. Versuchen Sie es später erneut, und sehen Sie im Spam-Ordner nach: Vielleicht ist schon ein Link unterwegs.",
        "es": "Han llegado demasiadas solicitudes de eliminación desde esta conexión. Inténtalo más tarde y revisa la carpeta de spam: puede que ya vaya de camino un enlace.",
        "zh": "来自此网络连接的删除请求过多。请稍后再试，并查看垃圾邮件文件夹，链接可能已经发出。",
    },
    "delete_email_subject": {
        "en": "Confirm the deletion of your Ntripi account",
        "fr": "Confirmez la suppression de votre compte Ntripi",
        "ar": "أكّد حذف حسابك على Ntripi",
        "de": "Bestätigen Sie die Löschung Ihres Ntripi-Kontos",
        "es": "Confirma la eliminación de tu cuenta de Ntripi",
        "zh": "确认删除你的 Ntripi 账号",
    },
    "delete_email_body": {
        "en": "We received a request to delete the Ntripi account that uses this email address. Open the link within an hour to review and confirm. If you didn't ask for this, ignore this email: nothing is deleted.",
        "fr": "Nous avons reçu une demande de suppression du compte Ntripi associé à cette adresse e-mail. Ouvrez le lien dans l’heure pour vérifier et confirmer. Si vous n’êtes pas à l’origine de cette demande, ignorez cet e-mail : rien ne sera supprimé.",
        "ar": "تلقّينا طلبًا لحذف حساب Ntripi المرتبط بعنوان البريد الإلكتروني هذا. افتح الرابط خلال ساعة لمراجعة الطلب وتأكيده. وإن لم تطلب ذلك، فتجاهل هذه الرسالة: لن يُحذف شيء.",
        "de": "Wir haben eine Anfrage erhalten, das Ntripi-Konto mit dieser E-Mail-Adresse zu löschen. Öffnen Sie den Link innerhalb einer Stunde, um sie zu prüfen und zu bestätigen. Haben Sie das nicht angefordert, ignorieren Sie diese E-Mail: Es wird nichts gelöscht.",
        "es": "Hemos recibido una solicitud para eliminar la cuenta de Ntripi que usa esta dirección de correo. Abre el enlace antes de una hora para revisarla y confirmarla. Si no lo has pedido tú, ignora este correo: no se eliminará nada.",
        "zh": "我们收到了删除使用此邮箱的 Ntripi 账号的请求。请在一小时内打开链接查看并确认。如果这不是你本人提出的，请忽略这封邮件，什么都不会被删除。",
    },
    "delete_email_button": {
        "en": "Review and delete",
        "fr": "Vérifier et supprimer",
        "ar": "راجِع واحذف",
        "de": "Prüfen und löschen",
        "es": "Revisar y eliminar",
        "zh": "查看并删除",
    },
    "deleted_email_subject": {
        "en": "Your Ntripi account has been deleted",
        "fr": "Votre compte Ntripi a été supprimé",
        "ar": "حُذف حسابك على Ntripi",
        "de": "Ihr Ntripi-Konto wurde gelöscht",
        "es": "Tu cuenta de Ntripi se ha eliminado",
        "zh": "你的 Ntripi 账号已删除",
    },
    "deleted_email_body": {
        "en": "The deletion you asked for is complete: your Ntripi account and its content have been deleted.",
        "fr": "La suppression que vous avez demandée est terminée : votre compte Ntripi et son contenu ont été supprimés.",
        "ar": "اكتمل الحذف الذي طلبته: حُذف حسابك على Ntripi ومحتواه.",
        "de": "Die von Ihnen angeforderte Löschung ist abgeschlossen: Ihr Ntripi-Konto und seine Inhalte wurden gelöscht.",
        "es": "La eliminación que pediste se ha completado: tu cuenta de Ntripi y su contenido se han eliminado.",
        "zh": "你申请的删除已完成：你的 Ntripi 账号及其内容已被删除。",
    },
    # ── Email change (email_change_service; web.py email-change pages) ─────
    "email_change_heading": {
        "en": "Change of email address",
        "fr": "Changement d’adresse e-mail",
        "ar": "تغيير البريد الإلكتروني",
        "de": "Änderung der E-Mail-Adresse",
        "es": "Cambio de dirección de correo",
        "zh": "更改邮箱地址",
    },
    "email_change_old_subject": {
        "en": "Approve the change of your Ntripi email address",
        "fr": "Approuvez le changement d’adresse e-mail de votre compte Ntripi",
        "ar": "وافِق على تغيير البريد الإلكتروني لحسابك على Ntripi",
        "de": "Genehmigen Sie die Änderung der E-Mail-Adresse Ihres Ntripi-Kontos",
        "es": "Aprueba el cambio de correo de tu cuenta de Ntripi",
        "zh": "批准更改你的 Ntripi 邮箱地址",
    },
    "email_change_old_body": {
        "en": "Someone asked to change the email address of your Ntripi account to {new}. If it was you, approve the change within 24 hours; the new address must confirm it too. If it wasn't you, cancel it and change your password.",
        "fr": "Quelqu’un a demandé à remplacer l’adresse e-mail de votre compte Ntripi par {new}. Si c’est vous, approuvez le changement dans les 24 heures ; la nouvelle adresse doit aussi le confirmer. Si ce n’est pas vous, annulez-le et changez votre mot de passe.",
        "ar": "طلب أحدهم تغيير البريد الإلكتروني لحسابك على Ntripi إلى {new}. إن كنت أنت، فوافِق على التغيير خلال 24 ساعة؛ ويجب أن يؤكده العنوان الجديد أيضًا. وإن لم تكن أنت، فألغِه وغيّر كلمة المرور.",
        "de": "Jemand hat angefordert, die E-Mail-Adresse Ihres Ntripi-Kontos in {new} zu ändern. Waren Sie das, genehmigen Sie die Änderung innerhalb von 24 Stunden; die neue Adresse muss sie zudem bestätigen. Waren Sie es nicht, brechen Sie sie ab und ändern Sie Ihr Passwort.",
        "es": "Alguien ha pedido cambiar el correo de tu cuenta de Ntripi a {new}. Si has sido tú, aprueba el cambio antes de 24 horas; la nueva dirección también tiene que confirmarlo. Si no has sido tú, cancélalo y cambia tu contraseña.",
        "zh": "有人申请将你的 Ntripi 账号邮箱更改为 {new}。如果是你本人，请在 24 小时内批准此更改；新地址也需要确认。如果不是你，请取消并修改密码。",
    },
    "email_change_old_button": {
        "en": "Review the change",
        "fr": "Examiner le changement",
        "ar": "راجِع التغيير",
        "de": "Änderung prüfen",
        "es": "Revisar el cambio",
        "zh": "查看此更改",
    },
    "email_change_wait_subject": {
        "en": "Your Ntripi email address will change in 7 days",
        "fr": "L’adresse e-mail de votre compte Ntripi changera dans 7 jours",
        "ar": "سيتغيّر البريد الإلكتروني لحسابك على Ntripi بعد 7 أيام",
        "de": "Die E-Mail-Adresse Ihres Ntripi-Kontos ändert sich in 7 Tagen",
        "es": "El correo de tu cuenta de Ntripi cambiará dentro de 7 días",
        "zh": "你的 Ntripi 邮箱地址将在 7 天后更改",
    },
    "email_change_wait_body": {
        "en": "Someone asked to change the email address of your Ntripi account to {new}, saying this address can no longer be opened. The change happens in 7 days unless it is cancelled. If it wasn't you, cancel it now and change your password.",
        "fr": "Quelqu’un a demandé à remplacer l’adresse e-mail de votre compte Ntripi par {new}, en indiquant que cette adresse n’est plus accessible. Le changement aura lieu dans 7 jours, sauf s’il est annulé. Si ce n’est pas vous, annulez-le maintenant et changez votre mot de passe.",
        "ar": "طلب أحدهم تغيير البريد الإلكتروني لحسابك على Ntripi إلى {new}، قائلًا إن هذا العنوان لم يعد بالإمكان فتحه. سيتم التغيير بعد 7 أيام ما لم يُلغَ. وإن لم تكن أنت، فألغِه الآن وغيّر كلمة المرور.",
        "de": "Jemand hat angefordert, die E-Mail-Adresse Ihres Ntripi-Kontos in {new} zu ändern, mit der Angabe, dass diese Adresse nicht mehr geöffnet werden kann. Die Änderung erfolgt in 7 Tagen, sofern sie nicht abgebrochen wird. Waren Sie es nicht, brechen Sie sie jetzt ab und ändern Sie Ihr Passwort.",
        "es": "Alguien ha pedido cambiar el correo de tu cuenta de Ntripi a {new}, indicando que ya no puede abrir esta dirección. El cambio se hará dentro de 7 días, salvo que se cancele. Si no has sido tú, cancélalo ahora y cambia tu contraseña.",
        "zh": "有人申请将你的 Ntripi 账号邮箱更改为 {new}，并表示已无法打开此邮箱。除非被取消，此更改将在 7 天后生效。如果不是你，请立即取消并修改密码。",
    },
    "email_change_wait_button": {
        "en": "Review or cancel",
        "fr": "Examiner ou annuler",
        "ar": "راجِع أو ألغِ",
        "de": "Prüfen oder abbrechen",
        "es": "Revisar o cancelar",
        "zh": "查看或取消",
    },
    "email_change_new_subject": {
        "en": "Confirm your new Ntripi email address",
        "fr": "Confirmez votre nouvelle adresse e-mail Ntripi",
        "ar": "أكّد بريدك الإلكتروني الجديد على Ntripi",
        "de": "Bestätigen Sie Ihre neue E-Mail-Adresse für Ntripi",
        "es": "Confirma tu nuevo correo de Ntripi",
        "zh": "确认你的 Ntripi 新邮箱地址",
    },
    "email_change_new_heading": {
        "en": "Confirm your new email address",
        "fr": "Confirmez votre nouvelle adresse e-mail",
        "ar": "أكّد بريدك الإلكتروني الجديد",
        "de": "Bestätigen Sie Ihre neue E-Mail-Adresse",
        "es": "Confirma tu nuevo correo",
        "zh": "确认你的新邮箱地址",
    },
    "email_change_new_body": {
        "en": "Confirm that this address should become the email address of your Ntripi account. The link works for 24 hours. If you didn't ask for this, ignore this email: nothing changes.",
        "fr": "Confirmez que cette adresse doit devenir l’adresse e-mail de votre compte Ntripi. Le lien est valable 24 heures. Si vous n’êtes pas à l’origine de cette demande, ignorez cet e-mail : rien ne changera.",
        "ar": "أكّد أن هذا العنوان يجب أن يصبح البريد الإلكتروني لحسابك على Ntripi. يعمل الرابط لمدة 24 ساعة. وإن لم تطلب ذلك، فتجاهل هذه الرسالة: لن يتغيّر شيء.",
        "de": "Bestätigen Sie, dass diese Adresse die E-Mail-Adresse Ihres Ntripi-Kontos werden soll. Der Link gilt 24 Stunden. Haben Sie das nicht angefordert, ignorieren Sie diese E-Mail: Es ändert sich nichts.",
        "es": "Confirma que esta dirección debe pasar a ser el correo de tu cuenta de Ntripi. El enlace funciona durante 24 horas. Si no lo has pedido tú, ignora este correo: no cambiará nada.",
        "zh": "请确认此地址将成为你的 Ntripi 账号邮箱。链接 24 小时内有效。如果这不是你本人提出的，请忽略这封邮件，什么都不会改变。",
    },
    "email_change_new_button": {
        "en": "Confirm this address",
        "fr": "Confirmer cette adresse",
        "ar": "أكّد هذا العنوان",
        "de": "Diese Adresse bestätigen",
        "es": "Confirmar esta dirección",
        "zh": "确认此地址",
    },
    "email_changed_heading": {
        "en": "Email address changed",
        "fr": "Adresse e-mail modifiée",
        "ar": "تغيّر البريد الإلكتروني",
        "de": "E-Mail-Adresse geändert",
        "es": "Correo cambiado",
        "zh": "邮箱地址已更改",
    },
    "email_changed_old_subject": {
        "en": "Your Ntripi email address was changed",
        "fr": "L’adresse e-mail de votre compte Ntripi a été modifiée",
        "ar": "تغيّر البريد الإلكتروني لحسابك على Ntripi",
        "de": "Die E-Mail-Adresse Ihres Ntripi-Kontos wurde geändert",
        "es": "Se ha cambiado el correo de tu cuenta de Ntripi",
        "zh": "你的 Ntripi 邮箱地址已更改",
    },
    "email_changed_old_body": {
        "en": "The email address of your Ntripi account is now {new}, and every device signed in to it was signed out. If you didn't do this, write to {support} straight away.",
        "fr": "L’adresse e-mail de votre compte Ntripi est désormais {new}, et tous les appareils qui y étaient connectés ont été déconnectés. Si ce n’est pas vous, écrivez immédiatement à {support}.",
        "ar": "أصبح البريد الإلكتروني لحسابك على Ntripi الآن {new}، وسُجّل الخروج من كل الأجهزة التي كانت مسجّلة الدخول إليه. وإن لم تكن أنت من فعل ذلك، فراسل {support} فورًا.",
        "de": "Die E-Mail-Adresse Ihres Ntripi-Kontos lautet jetzt {new}, und alle angemeldeten Geräte wurden abgemeldet. Waren Sie das nicht, schreiben Sie sofort an {support}.",
        "es": "El correo de tu cuenta de Ntripi es ahora {new}, y se ha cerrado la sesión en todos los dispositivos. Si no has sido tú, escribe de inmediato a {support}.",
        "zh": "你的 Ntripi 账号邮箱现在是 {new}，所有已登录的设备都已退出登录。如果这不是你本人操作的，请立即写信至 {support}。",
    },
    "email_changed_new_subject": {
        "en": "This is now your Ntripi email address",
        "fr": "C’est désormais votre adresse e-mail Ntripi",
        "ar": "أصبح هذا بريدك الإلكتروني على Ntripi",
        "de": "Dies ist jetzt Ihre E-Mail-Adresse für Ntripi",
        "es": "Este es ahora tu correo de Ntripi",
        "zh": "这是你现在的 Ntripi 邮箱地址",
    },
    "email_changed_new_body": {
        "en": "Your Ntripi account now uses this address to sign in and to receive our emails. Every device was signed out: sign in again with this address.",
        "fr": "Votre compte Ntripi utilise désormais cette adresse pour la connexion et pour recevoir nos e-mails. Tous les appareils ont été déconnectés : reconnectez-vous avec cette adresse.",
        "ar": "يستخدم حسابك على Ntripi الآن هذا العنوان لتسجيل الدخول ولتلقي رسائلنا. سُجّل الخروج من كل الأجهزة: سجّل الدخول مجددًا بهذا العنوان.",
        "de": "Ihr Ntripi-Konto verwendet jetzt diese Adresse für die Anmeldung und für unsere E-Mails. Alle Geräte wurden abgemeldet: Melden Sie sich mit dieser Adresse erneut an.",
        "es": "Tu cuenta de Ntripi usa ahora esta dirección para iniciar sesión y recibir nuestros correos. Se ha cerrado la sesión en todos los dispositivos: vuelve a iniciar sesión con esta dirección.",
        "zh": "你的 Ntripi 账号现在使用此地址登录并接收我们的邮件。所有设备都已退出登录：请用此地址重新登录。",
    },
    "email_change_review_body": {
        "en": "Someone asked to change this account's email address to {new}.",
        "fr": "Quelqu’un a demandé à remplacer l’adresse e-mail de ce compte par {new}.",
        "ar": "طلب أحدهم تغيير البريد الإلكتروني لهذا الحساب إلى {new}.",
        "de": "Jemand hat angefordert, die E-Mail-Adresse dieses Kontos in {new} zu ändern.",
        "es": "Alguien ha pedido cambiar el correo de esta cuenta a {new}.",
        "zh": "有人申请将此账号的邮箱更改为 {new}。",
    },
    "email_change_review_wait": {
        "en": "They said this address can no longer be opened, so the change happens after a 7-day wait unless it is cancelled.",
        "fr": "Selon la demande, cette adresse n’est plus accessible : le changement aura donc lieu après un délai de 7 jours, sauf s’il est annulé.",
        "ar": "قيل إن هذا العنوان لم يعد بالإمكان فتحه، لذا سيتم التغيير بعد مهلة 7 أيام ما لم يُلغَ.",
        "de": "Laut Anfrage kann diese Adresse nicht mehr geöffnet werden, daher erfolgt die Änderung nach einer Wartezeit von 7 Tagen, sofern sie nicht abgebrochen wird.",
        "es": "Según la solicitud, ya no se puede abrir esta dirección, así que el cambio se hará tras una espera de 7 días, salvo que se cancele.",
        "zh": "申请中表示已无法打开此邮箱，因此除非被取消，更改将在等待 7 天后生效。",
    },
    "email_change_approve_button": {
        "en": "Approve the change",
        "fr": "Approuver le changement",
        "ar": "وافِق على التغيير",
        "de": "Änderung genehmigen",
        "es": "Aprobar el cambio",
        "zh": "批准更改",
    },
    "email_change_cancel_button": {
        "en": "This wasn't me: cancel",
        "fr": "Ce n’était pas moi : annuler",
        "ar": "لم أكن أنا: ألغِ",
        "de": "Das war ich nicht: abbrechen",
        "es": "No he sido yo: cancelar",
        "zh": "不是我：取消",
    },
    "email_change_confirm_body": {
        "en": "{new} will become this account's email address.",
        "fr": "{new} deviendra l’adresse e-mail de ce compte.",
        "ar": "سيصبح {new} البريد الإلكتروني لهذا الحساب.",
        "de": "{new} wird die E-Mail-Adresse dieses Kontos.",
        "es": "{new} pasará a ser el correo de esta cuenta.",
        "zh": "{new} 将成为此账号的邮箱地址。",
    },
    "email_change_approved_heading": {
        "en": "Change approved",
        "fr": "Changement approuvé",
        "ar": "تمت الموافقة على التغيير",
        "de": "Änderung genehmigt",
        "es": "Cambio aprobado",
        "zh": "已批准更改",
    },
    "email_change_approved_body": {
        "en": "The new address must confirm it too, from the link we sent there.",
        "fr": "La nouvelle adresse doit aussi le confirmer, depuis le lien que nous lui avons envoyé.",
        "ar": "يجب أن يؤكده العنوان الجديد أيضًا، من الرابط الذي أرسلناه إليه.",
        "de": "Die neue Adresse muss sie zudem bestätigen, über den Link, den wir dorthin gesendet haben.",
        "es": "La nueva dirección también tiene que confirmarlo, desde el enlace que le hemos enviado.",
        "zh": "新地址也需要通过我们发送给它的链接进行确认。",
    },
    "email_change_confirmed_heading": {
        "en": "Address confirmed",
        "fr": "Adresse confirmée",
        "ar": "تم تأكيد العنوان",
        "de": "Adresse bestätigt",
        "es": "Dirección confirmada",
        "zh": "地址已确认",
    },
    "email_change_confirmed_body": {
        "en": "The change also needs approving from the link we sent to the account's current address.",
        "fr": "Le changement doit aussi être approuvé depuis le lien envoyé à l’adresse actuelle du compte.",
        "ar": "يحتاج التغيير أيضًا إلى موافقة من الرابط الذي أرسلناه إلى العنوان الحالي للحساب.",
        "de": "Die Änderung muss zudem über den Link genehmigt werden, den wir an die aktuelle Adresse des Kontos gesendet haben.",
        "es": "El cambio también tiene que aprobarse desde el enlace que enviamos a la dirección actual de la cuenta.",
        "zh": "此更改还需要通过我们发送到账号当前邮箱的链接进行批准。",
    },
    "email_change_done_body": {
        "en": "This account now uses {new}. Every device was signed out: sign in again with the new address.",
        "fr": "Ce compte utilise désormais {new}. Tous les appareils ont été déconnectés : reconnectez-vous avec la nouvelle adresse.",
        "ar": "يستخدم هذا الحساب الآن {new}. سُجّل الخروج من كل الأجهزة: سجّل الدخول مجددًا بالعنوان الجديد.",
        "de": "Dieses Konto verwendet jetzt {new}. Alle Geräte wurden abgemeldet: Melden Sie sich mit der neuen Adresse erneut an.",
        "es": "Esta cuenta usa ahora {new}. Se ha cerrado la sesión en todos los dispositivos: vuelve a iniciar sesión con la nueva dirección.",
        "zh": "此账号现在使用 {new}。所有设备都已退出登录：请用新地址重新登录。",
    },
    # Under the change's last page and in the new address's email, when the
    # account signed in with Google (email_change_service._google_ended_note).
    "email_change_google_ended_password": {
        "en": "Your Google sign-in was tied to the old address and ended with the change. Sign in with your password, or with Google if the new address is a Google account.",
        "fr": "Votre connexion avec Google était liée à l’ancienne adresse et a pris fin avec le changement. Connectez-vous avec votre mot de passe, ou avec Google si la nouvelle adresse est un compte Google.",
        "ar": "كان تسجيل دخولك باستخدام Google مرتبطًا بالعنوان القديم وانتهى مع التغيير. سجّل الدخول بكلمة المرور، أو باستخدام Google إن كان العنوان الجديد حساب Google.",
        "de": "Ihre Anmeldung mit Google war an die alte Adresse gebunden und endete mit der Änderung. Melden Sie sich mit Ihrem Passwort an oder mit Google, wenn die neue Adresse ein Google-Konto ist.",
        "es": "Tu inicio de sesión con Google estaba ligado a la dirección anterior y terminó con el cambio. Inicia sesión con tu contraseña, o con Google si la nueva dirección es una cuenta de Google.",
        "zh": "你的 Google 登录与旧地址绑定，已随这次更改一同失效。请用密码登录；如果新地址是 Google 账号，也可以用 Google 登录。",
    },
    "email_change_google_ended_no_password": {
        "en": "Your Google sign-in was tied to the old address and ended with the change. Sign in with Google if the new address is a Google account; if it isn't, choose a password with “Forgot password?” on the sign-in screen.",
        "fr": "Votre connexion avec Google était liée à l’ancienne adresse et a pris fin avec le changement. Connectez-vous avec Google si la nouvelle adresse est un compte Google ; sinon, choisissez un mot de passe avec « Mot de passe oublié ? » sur l’écran de connexion.",
        "ar": "كان تسجيل دخولك باستخدام Google مرتبطًا بالعنوان القديم وانتهى مع التغيير. سجّل الدخول باستخدام Google إن كان العنوان الجديد حساب Google؛ وإلا فاختر كلمة مرور عبر «هل نسيت كلمة المرور؟» في شاشة تسجيل الدخول.",
        "de": "Ihre Anmeldung mit Google war an die alte Adresse gebunden und endete mit der Änderung. Melden Sie sich mit Google an, wenn die neue Adresse ein Google-Konto ist; andernfalls wählen Sie auf dem Anmeldebildschirm über „Passwort vergessen?“ ein Passwort.",
        "es": "Tu inicio de sesión con Google estaba ligado a la dirección anterior y terminó con el cambio. Inicia sesión con Google si la nueva dirección es una cuenta de Google; si no lo es, elige una contraseña con «¿Olvidaste tu contraseña?» en la pantalla de inicio de sesión.",
        "zh": "你的 Google 登录与旧地址绑定，已随这次更改一同失效。如果新地址是 Google 账号，请用 Google 登录；如果不是，请在登录页点按“忘记密码？”设置密码。",
    },
    # Date-of-birth corrections (dob_correction_service): the emails a
    # moderator's decision sends, and the deletion that follows an under-age one.
    "dob_correction_heading": {
        "en": "Your date of birth",
        "fr": "Votre date de naissance",
        "ar": "تاريخ ميلادك",
        "de": "Ihr Geburtsdatum",
        "es": "Tu fecha de nacimiento",
        "zh": "你的出生日期",
    },
    "dob_correction_approved_subject": {
        "en": "Your date of birth was corrected",
        "fr": "Votre date de naissance a été corrigée",
        "ar": "صُحّح تاريخ ميلادك",
        "de": "Ihr Geburtsdatum wurde korrigiert",
        "es": "Se ha corregido tu fecha de nacimiento",
        "zh": "你的出生日期已更正",
    },
    "dob_correction_approved_body": {
        "en": "A moderator approved your request: your Ntripi account now has the date of birth you asked for.",
        "fr": "Un modérateur a accepté votre demande : votre compte Ntripi a désormais la date de naissance que vous avez demandée.",
        "ar": "وافق أحد المشرفين على طلبك: أصبح لحسابك على Ntripi تاريخ الميلاد الذي طلبته.",
        "de": "Ein Moderator hat Ihre Anfrage angenommen: Ihr Ntripi-Konto hat jetzt das Geburtsdatum, das Sie angegeben haben.",
        "es": "Un moderador aprobó tu solicitud: tu cuenta de Ntripi tiene ahora la fecha de nacimiento que pediste.",
        "zh": "审核员已批准你的申请：你的 Ntripi 账号现在使用你申请的出生日期。",
    },
    "dob_correction_declined_subject": {
        "en": "Your date of birth was not changed",
        "fr": "Votre date de naissance n’a pas été modifiée",
        "ar": "لم يُغيَّر تاريخ ميلادك",
        "de": "Ihr Geburtsdatum wurde nicht geändert",
        "es": "Tu fecha de nacimiento no se ha cambiado",
        "zh": "你的出生日期未更改",
    },
    "dob_correction_declined_body": {
        "en": "A moderator declined your request to correct your date of birth, so your Ntripi account keeps its current date.",
        "fr": "Un modérateur a refusé votre demande de correction de la date de naissance : votre compte Ntripi garde sa date actuelle.",
        "ar": "رفض أحد المشرفين طلبك تصحيح تاريخ ميلادك، لذا يحتفظ حسابك على Ntripi بتاريخه الحالي.",
        "de": "Ein Moderator hat Ihre Anfrage zur Korrektur des Geburtsdatums abgelehnt: Ihr Ntripi-Konto behält sein aktuelles Datum.",
        "es": "Un moderador rechazó tu solicitud de corregir tu fecha de nacimiento, así que tu cuenta de Ntripi conserva su fecha actual.",
        "zh": "审核员拒绝了你更正出生日期的申请，你的 Ntripi 账号保留当前日期。",
    },
    "dob_underage_suspended_subject": {
        "en": "Your Ntripi account is suspended",
        "fr": "Votre compte Ntripi est suspendu",
        "ar": "تم تعليق حسابك على Ntripi",
        "de": "Ihr Ntripi-Konto ist gesperrt",
        "es": "Tu cuenta de Ntripi está suspendida",
        "zh": "你的 Ntripi 账号已被封停",
    },
    "dob_underage_suspended_heading": {
        "en": "Your account is suspended",
        "fr": "Votre compte est suspendu",
        "ar": "تم تعليق حسابك",
        "de": "Ihr Konto ist gesperrt",
        "es": "Tu cuenta está suspendida",
        "zh": "你的账号已被封停",
    },
    "dob_underage_suspended_body": {
        "en": "The date of birth you sent says you are under {age}, the minimum age for Ntripi. Your account is suspended, and in {days} days it will be deleted with its content. If the date was a mistake, appeal before then: a person reads every appeal.",
        "fr": "La date de naissance que vous avez envoyée indique que vous avez moins de {age} ans, l’âge minimum sur Ntripi. Votre compte est suspendu et, dans {days} jours, il sera supprimé avec son contenu. Si la date est une erreur, contestez cette décision d’ici là : chaque contestation est lue par une personne.",
        "ar": "يشير تاريخ الميلاد الذي أرسلته إلى أن عمرك أقل من {age} عامًا، وهو الحد الأدنى للعمر على Ntripi. تم تعليق حسابك، وسيُحذف مع محتواه بعد {days} يومًا. إن كان التاريخ خطأً، فاعترض على القرار قبل ذلك: يقرأ شخصٌ كلَّ اعتراض.",
        "de": "Das Geburtsdatum, das Sie gesendet haben, besagt, dass Sie jünger als {age} Jahre sind, das Mindestalter für Ntripi. Ihr Konto ist gesperrt und wird in {days} Tagen mit seinen Inhalten gelöscht. War das Datum ein Fehler, fechten Sie die Entscheidung vorher an: Jeder Einspruch wird von einer Person gelesen.",
        "es": "La fecha de nacimiento que enviaste indica que tienes menos de {age} años, la edad mínima en Ntripi. Tu cuenta está suspendida y dentro de {days} días se eliminará con su contenido. Si la fecha fue un error, apela antes: una persona lee cada apelación.",
        "zh": "你提交的出生日期显示你未满 {age} 岁，而 Ntripi 的最低年龄为 {age} 岁。你的账号已被封停，并将在 {days} 天后连同其内容一起删除。如果日期有误，请在此之前申诉：每份申诉都会由专人阅读。",
    },
    "dob_underage_appeal_button": {
        "en": "Appeal this decision",
        "fr": "Contester cette décision",
        "ar": "الاعتراض على القرار",
        "de": "Entscheidung anfechten",
        "es": "Apelar esta decisión",
        "zh": "申诉此决定",
    },
    "dob_underage_erased_subject": {
        "en": "Your Ntripi account has been deleted",
        "fr": "Votre compte Ntripi a été supprimé",
        "ar": "حُذف حسابك على Ntripi",
        "de": "Ihr Ntripi-Konto wurde gelöscht",
        "es": "Tu cuenta de Ntripi se ha eliminado",
        "zh": "你的 Ntripi 账号已删除",
    },
    "dob_underage_erased_body": {
        "en": "As we said when we suspended it, your Ntripi account has been deleted with its content: its date of birth is under {age}, the minimum age for Ntripi.",
        "fr": "Comme annoncé lors de sa suspension, votre compte Ntripi a été supprimé avec son contenu : sa date de naissance indique moins de {age} ans, l’âge minimum sur Ntripi.",
        "ar": "كما أخبرناك عند تعليقه، حُذف حسابك على Ntripi مع محتواه: فتاريخ ميلاده يشير إلى عمر أقل من {age} عامًا، وهو الحد الأدنى للعمر على Ntripi.",
        "de": "Wie bei der Sperrung angekündigt, wurde Ihr Ntripi-Konto mit seinen Inhalten gelöscht: Sein Geburtsdatum liegt unter dem Mindestalter von {age} Jahren für Ntripi.",
        "es": "Como te dijimos al suspenderla, tu cuenta de Ntripi se ha eliminado con su contenido: su fecha de nacimiento indica menos de {age} años, la edad mínima en Ntripi.",
        "zh": "正如我们在封停时告知的，你的 Ntripi 账号已连同其内容一起删除：其出生日期显示未满 Ntripi 的最低年龄 {age} 岁。",
    },
    "email_change_cancelled_heading": {
        "en": "Change cancelled",
        "fr": "Changement annulé",
        "ar": "أُلغي التغيير",
        "de": "Änderung abgebrochen",
        "es": "Cambio cancelado",
        "zh": "已取消更改",
    },
    "email_change_cancelled_body": {
        "en": "The email address stays as it was. If you didn't ask for this change, change your password.",
        "fr": "L’adresse e-mail reste la même. Si vous n’avez pas demandé ce changement, changez votre mot de passe.",
        "ar": "يبقى البريد الإلكتروني كما كان. وإن لم تطلب هذا التغيير، فغيّر كلمة المرور.",
        "de": "Die E-Mail-Adresse bleibt, wie sie war. Haben Sie diese Änderung nicht angefordert, ändern Sie Ihr Passwort.",
        "es": "El correo sigue siendo el mismo. Si no pediste este cambio, cambia tu contraseña.",
        "zh": "邮箱地址保持不变。如果你没有申请此更改，请修改密码。",
    },
    "email_change_taken_heading": {
        "en": "This address can't be used",
        "fr": "Cette adresse ne peut pas être utilisée",
        "ar": "لا يمكن استخدام هذا العنوان",
        "de": "Diese Adresse kann nicht verwendet werden",
        "es": "No se puede usar esta dirección",
        "zh": "无法使用此地址",
    },
    "email_change_taken_body": {
        "en": "The change was cancelled: this address can't be used for this account any more.",
        "fr": "Le changement a été annulé : cette adresse ne peut plus être utilisée pour ce compte.",
        "ar": "أُلغي التغيير: لم يعد بالإمكان استخدام هذا العنوان لهذا الحساب.",
        "de": "Die Änderung wurde abgebrochen: Diese Adresse kann für dieses Konto nicht mehr verwendet werden.",
        "es": "El cambio se ha cancelado: ya no se puede usar esta dirección para esta cuenta.",
        "zh": "更改已取消：此地址已无法用于此账号。",
    },
    "email_change_link_invalid": {
        "en": "This link has expired or was already used, or the change is no longer open.",
        "fr": "Ce lien a expiré ou a déjà été utilisé, ou le changement n’est plus en cours.",
        "ar": "انتهت صلاحية هذا الرابط أو سبق استخدامه، أو لم يعد التغيير قائمًا.",
        "de": "Dieser Link ist abgelaufen oder wurde bereits verwendet, oder die Änderung ist nicht mehr offen.",
        "es": "Este enlace ha caducado o ya se ha usado, o el cambio ya no está abierto.",
        "zh": "此链接已过期或已被使用，或此更改已不再进行。",
    },
    "email_change_rate_limited_body": {
        "en": "Too many attempts from this connection. Please try again later.",
        "fr": "Trop de tentatives depuis cette connexion. Réessayez plus tard.",
        "ar": "محاولات كثيرة جدًا من هذا الاتصال. يُرجى المحاولة لاحقًا.",
        "de": "Zu viele Versuche von dieser Verbindung. Bitte versuchen Sie es später erneut.",
        "es": "Demasiados intentos desde esta conexión. Vuelve a intentarlo más tarde.",
        "zh": "来自此网络连接的尝试过多。请稍后再试。",
    },
    # ── Share pages ───────────────────────────────────────────────────────
    "share_not_found_title": {
        "en": "Itinerary Not Found — Ntripi",
        "fr": "Itinéraire introuvable — Ntripi",
        "ar": "المسار غير موجود — Ntripi",
        "de": "Reiseroute nicht gefunden — Ntripi",
        "es": "Itinerario no encontrado — Ntripi",
        "zh": "未找到行程 — Ntripi",
    },
    "share_not_found_heading": {
        "en": "Itinerary not found",
        "fr": "Itinéraire introuvable",
        "ar": "المسار غير موجود",
        "de": "Reiseroute nicht gefunden",
        "es": "Itinerario no encontrado",
        "zh": "未找到行程",
    },
    "share_not_found_body": {
        "en": "This itinerary is not available or may have been removed.",
        "fr": "Cet itinéraire n'est pas disponible ou a peut-être été supprimé.",
        "ar": "المسار هذا غير متاح أو ربما تمت إزالته.",
        "de": "Diese Reiseroute ist nicht verfügbar oder wurde möglicherweise entfernt.",
        "es": "Este itinerario no está disponible o puede que se haya eliminado.",
        "zh": "此行程不可用，或可能已被移除。",
    },
    # A dead profile link. Same words as the app's ProfileUnavailableView, so
    # the page and the app never disagree about what happened.
    "share_profile_not_found_title": {
        "en": "Account unavailable — Ntripi",
        "fr": "Compte indisponible — Ntripi",
        "ar": "الحساب غير متاح — Ntripi",
        "de": "Konto nicht verfügbar — Ntripi",
        "es": "Cuenta no disponible — Ntripi",
        "zh": "账号不可用 — Ntripi",
    },
    "share_profile_not_found_heading": {
        "en": "Account unavailable",
        "fr": "Compte indisponible",
        "ar": "الحساب غير متاح",
        "de": "Konto nicht verfügbar",
        "es": "Cuenta no disponible",
        "zh": "账号不可用",
    },
    "share_profile_not_found_body": {
        "en": "This account doesn't exist or is no longer available.",
        "fr": "Ce compte n'existe pas ou n'est plus disponible.",
        "ar": "هذا الحساب غير موجود أو لم يعد متاحًا.",
        "de": "Dieses Konto existiert nicht oder ist nicht mehr verfügbar.",
        "es": "Esta cuenta no existe o ya no está disponible.",
        "zh": "该账号不存在或已不再可用。",
    },
    "share_go_to_ntripi": {
        "en": "Go to Ntripi",
        "fr": "Aller sur Ntripi",
        "ar": "الانتقال إلى Ntripi",
        "de": "Zu Ntripi",
        "es": "Ir a Ntripi",
        "zh": "前往 Ntripi",
    },
    "share_private_heading": {
        "en": "This itinerary is private",
        "fr": "Cet itinéraire est privé",
        "ar": "المسار هذا خاص",
        "de": "Diese Reiseroute ist privat",
        "es": "Este itinerario es privado",
        "zh": "此行程为私密",
    },
    "share_stops": {
        "en": "stops",
        "fr": "étapes",
        "ar": "محطات",
        "de": "Stationen",
        "es": "paradas",
        "zh": "个站点",
    },
    "share_open_in_app": {
        "en": "Open in Ntripi",
        "fr": "Ouvrir dans Ntripi",
        "ar": "افتحه في Ntripi",
        "de": "In Ntripi öffnen",
        "es": "Abrir en Ntripi",
        "zh": "在 Ntripi 中打开",
    },
    "share_download": {
        "en": "Download the app",
        "fr": "Télécharger l'application",
        "ar": "نزّل التطبيق",
        "de": "App herunterladen",
        "es": "Descargar la aplicación",
        "zh": "下载应用",
    },
    # Not "open the app to view it": most people who reach this page cannot
    # open the trip anywhere, and the page must not promise them otherwise.
    "share_private_message": {
        "en": "Only the people its owner shares it with can open it, in the Ntripi app or on the web.",
        "fr": "Seules les personnes avec qui son propriétaire le partage peuvent l'ouvrir, dans l'application Ntripi ou sur le web.",
        "ar": "لا يستطيع فتحه إلا الأشخاص الذين يشاركه مالكه معهم، في تطبيق Ntripi أو على الويب.",
        "de": "Nur die Personen, mit denen der Eigentümer sie teilt, können sie öffnen – in der Ntripi-App oder im Web.",
        "es": "Solo las personas con las que su propietario lo comparte pueden abrirlo, en la aplicación Ntripi o en la web.",
        "zh": "只有所有者分享给的人才能在 Ntripi 应用或网页版中打开。",
    },
    # The private page's <title> and preview card. Deliberately generic: the
    # card is seen by everyone in the chat, so it names no trip and no owner.
    "share_private_title": {
        "en": "Private itinerary — Ntripi",
        "fr": "Itinéraire privé — Ntripi",
        "ar": "مسار خاص — Ntripi",
        "de": "Private Reiseroute — Ntripi",
        "es": "Itinerario privado — Ntripi",
        "zh": "私密行程 — Ntripi",
    },
    "share_private_preview": {
        "en": "Only the people its owner shares it with can open it.",
        "fr": "Seules les personnes avec qui son propriétaire le partage peuvent l'ouvrir.",
        "ar": "لا يستطيع فتحه إلا الأشخاص الذين يشاركه مالكه معهم.",
        "de": "Nur die Personen, mit denen der Eigentümer sie teilt, können sie öffnen.",
        "es": "Solo las personas con las que su propietario lo comparte pueden abrirlo.",
        "zh": "只有所有者分享给的人才能打开。",
    },
    "share_get_the_app": {
        "en": "Get the app",
        "fr": "Obtenir l'application",
        "ar": "احصل على التطبيق",
        "de": "App holen",
        "es": "Consigue la aplicación",
        "zh": "获取应用",
    },
    "share_public_badge": {
        "en": "Public itinerary",
        "fr": "Itinéraire public",
        "ar": "مسار عام",
        "de": "Öffentliche Reiseroute",
        "es": "Itinerario público",
        "zh": "公开行程",
    },
    "share_free": {"en": "Free", "fr": "Gratuit", "ar": "مجاني", "de": "Kostenlos", "es": "Gratis", "zh": "免费"},
    # ── Profile landing page (/share/u/{username}) ────────────────────────
    # Kept free of gendered pronouns: the page renders for any account and the
    # owner's gender is never known.
    "share_profile_private_message": {
        "en": "This account is private. Open the Ntripi app to send a follow request.",
        "fr": "Ce compte est privé. Ouvrez l'application Ntripi pour envoyer une demande d'abonnement.",
        "ar": "هذا الحساب خاص. افتح تطبيق Ntripi لإرسال طلب متابعة.",
        "de": "Dieses Konto ist privat. Öffnen Sie die Ntripi-App, um eine Follower-Anfrage zu senden.",
        "es": "Esta cuenta es privada. Abre la aplicación Ntripi para enviar una solicitud de seguimiento.",
        "zh": "此账户为私密账户。请打开 Ntripi 应用发送关注请求。",
    },
    # ── The teaser gate (every share page) ─────────────────────────────────
    # The one way into a teaser's full content: the web app, which signs the
    # visitor in and opens the same trip or profile.
    "share_see_full_trip": {
        "en": "See the full trip",
        "fr": "Voir l'itinéraire complet",
        "ar": "اعرض المسار كاملًا",
        "de": "Ganze Reiseroute ansehen",
        "es": "Ver el itinerario completo",
        "zh": "查看完整行程",
    },
    "share_see_full_profile": {
        "en": "See the full profile",
        "fr": "Voir le profil complet",
        "ar": "اعرض الملف الشخصي كاملًا",
        "de": "Ganzes Profil ansehen",
        "es": "Ver el perfil completo",
        "zh": "查看完整个人资料",
    },
    "share_free_account_needed": {
        "en": "Free account needed",
        "fr": "Compte gratuit requis",
        "ar": "يلزم حساب مجاني",
        "de": "Kostenloses Konto erforderlich",
        "es": "Se necesita una cuenta gratuita",
        "zh": "需要免费账号",
    },
    # On an iPhone back from APP_OPEN_HOST: Safari loaded the "Open in Ntripi"
    # link, so the app is not installed, or this device sends links to Safari.
    "share_app_did_not_open": {
        "en": "The Ntripi app didn't open on this device. You can get it below, or carry on in your browser.",
        "fr": "L'application Ntripi ne s'est pas ouverte sur cet appareil. Vous pouvez la télécharger ci-dessous ou continuer dans votre navigateur.",
        "ar": "لم يُفتح تطبيق Ntripi على هذا الجهاز. يمكنك تنزيله أدناه أو الاستمرار في المتصفح.",
        "de": "Die Ntripi-App wurde auf diesem Gerät nicht geöffnet. Sie können sie unten herunterladen oder im Browser weitermachen.",
        "es": "La aplicación Ntripi no se abrió en este dispositivo. Puedes descargarla abajo o seguir en tu navegador.",
        "zh": "Ntripi 应用没有在此设备上打开。你可以在下方下载，或继续在浏览器中查看。",
    },
    # Shown under the store buttons only once a store is live: installing from
    # the page does not carry the link into the app (no deferred deep linking).
    "share_tap_link_again": {
        "en": "Once it's installed, tap the link again to open it in the app.",
        "fr": "Une fois l'application installée, touchez à nouveau le lien pour l'ouvrir dans l'application.",
        "ar": "بعد تثبيت التطبيق، اضغط على الرابط مجددًا لفتحه فيه.",
        "de": "Tippen Sie nach der Installation erneut auf den Link, um ihn in der App zu öffnen.",
        "es": "Cuando esté instalada, vuelve a tocar el enlace para abrirlo en la aplicación.",
        "zh": "安装完成后，再次点击链接即可在应用中打开。",
    },
    "share_gate_lead_trip": {
        "en": "The stops, routes, costs and tips are in Ntripi.",
        "fr": "Les étapes, les trajets, les coûts et les conseils sont dans Ntripi.",
        "ar": "المحطات والطرق والتكاليف والنصائح موجودة في Ntripi.",
        "de": "Stationen, Wege, Kosten und Tipps finden Sie in Ntripi.",
        "es": "Las paradas, los trayectos, los costes y los consejos están en Ntripi.",
        "zh": "站点、路线、费用和建议都在 Ntripi 里。",
    },
    "share_gate_lead_profile": {
        "en": "The trips, followers and the rest of this profile are in Ntripi.",
        "fr": "Les itinéraires, les abonnés et le reste de ce profil sont dans Ntripi.",
        "ar": "المسارات والمتابِعون وبقية هذا الملف الشخصي موجودة في Ntripi.",
        "de": "Reiserouten, Follower und der Rest dieses Profils sind in Ntripi.",
        "es": "Los itinerarios, los seguidores y el resto de este perfil están en Ntripi.",
        "zh": "这个个人资料的行程、粉丝和其他内容都在 Ntripi 里。",
    },
    # The private page cannot know whether the visitor is among the people it
    # was shared with — signing in is how they find out.
    "share_gate_lead_private": {
        "en": "If it was shared with you, sign in to open it.",
        "fr": "S'il a été partagé avec vous, connectez-vous pour l'ouvrir.",
        "ar": "إذا شاركه مالكه معك، فسجّل الدخول لفتحه.",
        "de": "Wenn sie mit Ihnen geteilt wurde, melden Sie sich an, um sie zu öffnen.",
        "es": "Si se ha compartido contigo, inicia sesión para abrirlo.",
        "zh": "如果它已分享给你，请登录后打开。",
    },
    # The app's own label (descriptionLabel in the .arb files).
    "share_description": {
        "en": "Description",
        "fr": "Description",
        "ar": "الوصف",
        "de": "Beschreibung",
        "es": "Descripción",
        "zh": "描述",
    },
    # A public trip's preview card when it has neither a rating nor a description.
    "share_card_fallback": {
        "en": "A trip on Ntripi",
        "fr": "Un itinéraire sur Ntripi",
        "ar": "مسار على Ntripi",
        "de": "Eine Reiseroute auf Ntripi",
        "es": "Un itinerario en Ntripi",
        "zh": "Ntripi 上的行程",
    },
    "share_rate_limited_heading": {
        "en": "Too many requests",
        "fr": "Trop de requêtes",
        "ar": "طلبات كثيرة جدًا",
        "de": "Zu viele Anfragen",
        "es": "Demasiadas solicitudes",
        "zh": "请求过多",
    },
    "share_rate_limited_body": {
        "en": "This page was opened too many times in a short while. Wait a minute, then try again.",
        "fr": "Cette page a été ouverte trop de fois en peu de temps. Patientez une minute, puis réessayez.",
        "ar": "فُتحت هذه الصفحة مرات كثيرة خلال وقت قصير. انتظر دقيقة ثم حاول مجددًا.",
        "de": "Diese Seite wurde in kurzer Zeit zu oft geöffnet. Warten Sie eine Minute und versuchen Sie es dann erneut.",
        "es": "Esta página se ha abierto demasiadas veces en poco tiempo. Espera un minuto y vuelve a intentarlo.",
        "zh": "此页面在短时间内被打开次数过多。请稍等一分钟后再试。",
    },
    "share_download_on": {
        "en": "Download on the",
        "fr": "Télécharger sur l'",
        "ar": "حمّله من",
        "de": "Laden im",
        "es": "Descárgalo en el",
        "zh": "下载于",
    },
    "share_get_it_on": {
        "en": "Get it on",
        "fr": "Disponible sur",
        "ar": "متوفر على",
        "de": "Jetzt bei",
        "es": "Disponible en",
        "zh": "下载于",
    },
    # ── Content reporting (share page) ────────────────────────────────────
    "report_link": {
        "en": "Report this itinerary",
        "fr": "Signaler cet itinéraire",
        "ar": "الإبلاغ عن هذا المسار",
        "de": "Diese Reiseroute melden",
        "es": "Denunciar este itinerario",
        "zh": "举报此行程",
    },
    "report_short": {"en": "Report", "fr": "Signaler", "ar": "إبلاغ", "de": "Melden", "es": "Denunciar", "zh": "举报"},
    "report_title": {
        "en": "Report this itinerary",
        "fr": "Signaler cet itinéraire",
        "ar": "الإبلاغ عن هذا المسار",
        "de": "Diese Reiseroute melden",
        "es": "Denunciar este itinerario",
        "zh": "举报此行程",
    },
    "report_reason_label": {"en": "Reason", "fr": "Motif", "ar": "السبب", "de": "Grund", "es": "Motivo", "zh": "理由"},
    "report_reason_spam": {"en": "Spam", "fr": "Spam", "ar": "محتوى مزعج", "de": "Spam", "es": "Spam", "zh": "垃圾信息"},
    "report_reason_nsfw": {
        "en": "Nudity or sexual content",
        "fr": "Nudité ou contenu sexuel",
        "ar": "عُري أو محتوى جنسي",
        "de": "Nacktheit oder sexuelle Inhalte",
        "es": "Desnudos o contenido sexual",
        "zh": "裸露或性内容",
    },
    "report_reason_violence": {
        "en": "Violence",
        "fr": "Violence",
        "ar": "عنف",
        "de": "Gewalt",
        "es": "Violencia",
        "zh": "暴力",
    },
    "report_reason_hate_speech": {
        "en": "Hate speech",
        "fr": "Discours haineux",
        "ar": "خطاب كراهية",
        "de": "Hassrede",
        "es": "Discurso de odio",
        "zh": "仇恨言论",
    },
    "report_reason_harassment": {
        "en": "Harassment",
        "fr": "Harcèlement",
        "ar": "تحرّش",
        "de": "Belästigung",
        "es": "Acoso",
        "zh": "骚扰",
    },
    "report_reason_copyright": {
        "en": "Copyright infringement",
        "fr": "Atteinte au droit d'auteur",
        "ar": "انتهاك حقوق النشر",
        "de": "Urheberrechtsverletzung",
        "es": "Infracción de derechos de autor",
        "zh": "侵犯著作权",
    },
    "report_reason_other": {"en": "Other", "fr": "Autre", "ar": "أخرى", "de": "Sonstiges", "es": "Otro", "zh": "其他"},
    "report_notes_label": {
        "en": "Details (optional)",
        "fr": "Détails (facultatif)",
        "ar": "تفاصيل (اختياري)",
        "de": "Details (optional)",
        "es": "Detalles (opcional)",
        "zh": "详情（可选）",
    },
    "report_submit": {
        "en": "Submit report",
        "fr": "Envoyer le signalement",
        "ar": "إرسال البلاغ",
        "de": "Meldung senden",
        "es": "Enviar denuncia",
        "zh": "提交举报",
    },
    "report_cancel": {"en": "Cancel", "fr": "Annuler", "ar": "إلغاء", "de": "Abbrechen", "es": "Cancelar", "zh": "取消"},
    "report_thanks": {
        "en": "Thanks. We'll review this report.",
        "fr": "Merci. Nous examinerons ce signalement.",
        "ar": "شكرًا. سنراجع هذا البلاغ.",
        "de": "Danke. Wir prüfen diese Meldung.",
        "es": "Gracias. Revisaremos esta denuncia.",
        "zh": "感谢。我们会审查这条举报。",
    },
    "report_close": {"en": "Close", "fr": "Fermer", "ar": "إغلاق", "de": "Schließen", "es": "Cerrar", "zh": "关闭"},
    "report_error": {
        "en": "Something went wrong. Please try again.",
        "fr": "Une erreur s'est produite. Veuillez réessayer.",
        "ar": "حدث خطأ ما. يُرجى المحاولة مرة أخرى.",
        "de": "Etwas ist schiefgelaufen. Bitte versuchen Sie es erneut.",
        "es": "Algo ha salido mal. Inténtalo de nuevo.",
        "zh": "出了点问题，请重试。",
    },
    "report_rate_limited": {
        "en": "Too many reports from your connection. Please try again later.",
        "fr": "Trop de signalements depuis votre connexion. Veuillez réessayer plus tard.",
        "ar": "عدد كبير جدًا من البلاغات من اتصالك. يُرجى المحاولة لاحقًا.",
        "de": "Zu viele Meldungen von Ihrer Verbindung. Bitte versuchen Sie es später erneut.",
        "es": "Demasiadas denuncias desde tu conexión. Inténtalo más tarde.",
        "zh": "来自您网络的举报过多，请稍后再试。",
    },
    # ── Homepage ──────────────────────────────────────────────────────────
    "home_title": {
        "en": "Ntripi — Share your travel itineraries",
        "fr": "Ntripi — Partagez vos itinéraires de voyage",
        "ar": "Ntripi — شارك مسارات رحلاتك",
        "de": "Ntripi — Teilen Sie Ihre Reiserouten",
        "es": "Ntripi — Comparte tus itinerarios de viaje",
        "zh": "Ntripi — 分享你的旅行行程",
    },
    "home_description": {
        "en": "Plan, share, and discover travel itineraries",
        "fr": "Planifiez, partagez et découvrez des itinéraires de voyage",
        "ar": "خطط وشارك واكتشف مسارات الرحلات",
        "de": "Reiserouten planen, teilen und entdecken",
        "es": "Planifica, comparte y descubre itinerarios de viaje",
        "zh": "规划、分享并发现旅行行程",
    },
    "home_coming_soon": {
        "en": "Coming soon on iOS & Android",
        "fr": "Bientôt sur iOS et Android",
        "ar": "قريبًا على iOS وAndroid",
        "de": "Demnächst für iOS & Android",
        "es": "Próximamente en iOS y Android",
        "zh": "即将登陆 iOS 与 Android",
    },
    # The homepage badge once a store is live (its URL set) — home.html picks one.
    "home_now_on_android": {
        "en": "Now on Android · coming soon on iOS",
        "fr": "Disponible sur Android · bientôt sur iOS",
        "ar": "متوفر الآن على Android · قريبًا على iOS",
        "de": "Jetzt für Android · demnächst für iOS",
        "es": "Disponible en Android · próximamente en iOS",
        "zh": "已登陆 Android · 即将登陆 iOS",
    },
    "home_now_on_ios": {
        "en": "Now on iOS · coming soon on Android",
        "fr": "Disponible sur iOS · bientôt sur Android",
        "ar": "متوفر الآن على iOS · قريبًا على Android",
        "de": "Jetzt für iOS · demnächst für Android",
        "es": "Disponible en iOS · próximamente en Android",
        "zh": "已登陆 iOS · 即将登陆 Android",
    },
    "home_now_on_both": {
        "en": "Now on iOS & Android",
        "fr": "Disponible sur iOS et Android",
        "ar": "متوفر الآن على iOS وAndroid",
        "de": "Jetzt für iOS & Android",
        "es": "Disponible en iOS y Android",
        "zh": "已登陆 iOS 与 Android",
    },
    "home_hero_title_1": {
        "en": "Plan. Share.",
        "fr": "Planifiez. Partagez.",
        "ar": "خطط. شارك.",
        "de": "Planen. Teilen.",
        "es": "Planifica. Comparte.",
        "zh": "规划。分享。",
    },
    "home_hero_title_2": {
        "en": "Discover.",
        "fr": "Découvrez.",
        "ar": "اكتشف.",
        "de": "Entdecken.",
        "es": "Descubre.",
        "zh": "发现。",
    },
    "home_hero_sub": {
        "en": "Build travel itineraries with real stops, costs, and routes. Share what works. Discover trips that locals love.",
        "fr": "Créez des itinéraires de voyage avec de vraies étapes, coûts et parcours. Partagez ce qui fonctionne. Découvrez des voyages que les locaux adorent.",
        "ar": "أنشئ مسارات للرحلات بمحطات وتكاليف وطرق حقيقية. شارك ما ينجح. واكتشف رحلات يحبها السكان المحليون.",
        "de": "Erstellen Sie Reiserouten mit echten Stationen, Kosten und Wegen. Teilen Sie, was funktioniert. Entdecken Sie Reisen, die Einheimische lieben.",
        "es": "Crea itinerarios con paradas, costes y rutas reales. Comparte lo que funciona. Descubre viajes que encantan a los locales.",
        "zh": "用真实的站点、花费与路线来规划行程。分享行之有效的经验，发现当地人钟爱的旅程。",
    },
    "home_hero_have_account": {
        "en": "Already have an account?",
        "fr": "Vous avez déjà un compte ?",
        "ar": "لديك حساب بالفعل؟",
        "de": "Sie haben bereits ein Konto?",
        "es": "¿Ya tienes una cuenta?",
        "zh": "已经有账户了？",
    },
    "home_get_it_on": {
        "en": "Get it on",
        "fr": "Disponible sur",
        "ar": "متوفر على",
        "de": "Jetzt bei",
        "es": "Disponible en",
        "zh": "下载于",
    },
    "home_download_on": {
        "en": "Download on the",
        "fr": "Télécharger sur l'",
        "ar": "حمّله من",
        "de": "Laden im",
        "es": "Descárgalo en el",
        "zh": "下载于",
    },
    "home_features_label": {
        "en": "Everything you need",
        "fr": "Tout ce qu'il vous faut",
        "ar": "كل ما تحتاجه",
        "de": "Alles, was Sie brauchen",
        "es": "Todo lo que necesitas",
        "zh": "你需要的一切",
    },
    "home_features_title_pre": {
        "en": "Built for",
        "fr": "Conçu pour",
        "ar": "صُمم من أجل",
        "de": "Gemacht für",
        "es": "Hecho para",
        "zh": "专为",
    },
    "home_features_title_em": {
        "en": "real travelers",
        "fr": "les vrais voyageurs",
        "ar": "المسافرين الحقيقيين",
        "de": "echte Reisende",
        "es": "viajeros de verdad",
        "zh": "真正的旅行者而生",
    },
    "home_feat1_h": {
        "en": "Plan together",
        "fr": "Planifiez ensemble",
        "ar": "خططوا معًا",
        "de": "Gemeinsam planen",
        "es": "Planificad juntos",
        "zh": "一起规划",
    },
    "home_feat1_p": {
        "en": "Build itineraries with stops, transit modes, costs, and personal notes. Everything in one place, easy to share.",
        "fr": "Créez des itinéraires avec étapes, modes de transport, coûts et notes personnelles. Tout au même endroit, facile à partager.",
        "ar": "أنشئ مسارات بمحطات ووسائل نقل وتكاليف وملاحظات شخصية. كل شيء في مكان واحد وسهل المشاركة.",
        "de": "Erstellen Sie Reiserouten mit Stationen, Verkehrsmitteln, Kosten und eigenen Notizen. Alles an einem Ort, leicht zu teilen.",
        "es": "Crea itinerarios con paradas, medios de transporte, costes y notas personales. Todo en un sitio y fácil de compartir.",
        "zh": "用站点、交通方式、花费和个人备注来搭建行程。一切集中在一处，分享轻而易举。",
    },
    "home_feat2_h": {
        "en": "Share anywhere",
        "fr": "Partagez partout",
        "ar": "شارك في أي مكان",
        "de": "Überall teilen",
        "es": "Comparte donde sea",
        "zh": "随处分享",
    },
    "home_feat2_p": {
        "en": "Send a link to anyone. No install required — they can browse your full itinerary in any browser.",
        "fr": "Envoyez un lien à qui vous voulez. Aucune installation requise — chacun peut parcourir votre itinéraire complet dans son navigateur.",
        "ar": "أرسل رابطًا لأي شخص. لا حاجة إلى تثبيت — يمكن للجميع تصفح مسارك كاملاً في أي متصفح.",
        "de": "Senden Sie jedem einen Link. Keine Installation nötig — die ganze Reiseroute lässt sich in jedem Browser ansehen.",
        "es": "Envía un enlace a quien quieras. Sin instalar nada: pueden ver tu itinerario completo en cualquier navegador.",
        "zh": "把链接发给任何人。无需安装——在任意浏览器中即可浏览你的完整行程。",
    },
    "home_feat3_h": {
        "en": "Trust the community",
        "fr": "Faites confiance à la communauté",
        "ar": "ثق بالمجتمع",
        "de": "Der Community vertrauen",
        "es": "Confía en la comunidad",
        "zh": "信赖社区",
    },
    "home_feat3_p": {
        "en": "Multi-dimensional ratings: safety, experience, accessibility, and family-friendliness — from people who've been there.",
        "fr": "Des évaluations multidimensionnelles : sécurité, expérience, accessibilité et adaptation aux familles — par ceux qui y sont allés.",
        "ar": "تقييمات متعددة الأبعاد: السلامة والتجربة وسهولة الوصول والملاءمة للعائلات — من أشخاص زاروا المكان فعلاً.",
        "de": "Mehrdimensionale Bewertungen: Sicherheit, Erlebnis, Barrierefreiheit und Familienfreundlichkeit — von Menschen, die dort waren.",
        "es": "Valoraciones multidimensionales: seguridad, experiencia, accesibilidad y adecuación para familias, de quienes ya han estado allí.",
        "zh": "多维度评分：安全、体验、无障碍与适合家庭——来自真正去过的人。",
    },
    "home_feat4_h": {
        "en": "Explore the feed",
        "fr": "Explorez le fil",
        "ar": "استكشف الرحلات",
        "de": "Den Feed entdecken",
        "es": "Explora el feed",
        "zh": "探索发现页",
    },
    "home_feat4_p": {
        "en": "Discover public itineraries shared by travelers worldwide. Follow explorers and get inspired for your next trip.",
        "fr": "Découvrez des itinéraires publics partagés par des voyageurs du monde entier. Suivez des explorateurs et inspirez-vous pour votre prochain voyage.",
        "ar": "اكتشف مسارات عامة يشاركها مسافرون من حول العالم. تابِع المستكشفين واستلهم رحلتك القادمة.",
        "de": "Entdecken Sie öffentliche Reiserouten von Reisenden weltweit. Folgen Sie Entdeckern und lassen Sie sich für die nächste Reise inspirieren.",
        "es": "Descubre itinerarios públicos compartidos por viajeros de todo el mundo. Sigue a exploradores e inspírate para tu próximo viaje.",
        "zh": "发现全球旅行者分享的公开行程。关注探索者，为下一次旅行寻找灵感。",
    },
    "home_feat5_h": {
        "en": "Detailed stop info",
        "fr": "Détails de chaque étape",
        "ar": "تفاصيل كل محطة",
        "de": "Detaillierte Stationsinfos",
        "es": "Información detallada de cada parada",
        "zh": "详尽的站点信息",
    },
    "home_feat5_p": {
        "en": "Each stop includes location, cost, transport connections and custom notes — so nothing gets missed on the road.",
        "fr": "Chaque étape inclut lieu, coût, correspondances de transport et notes personnalisées — pour ne rien oublier en route.",
        "ar": "كل محطة تتضمن الموقع والتكلفة ووصلات النقل وملاحظات مخصصة — حتى لا يفوتك شيء على الطريق.",
        "de": "Jede Station enthält Ort, Kosten, Verkehrsanbindungen und eigene Notizen — damit unterwegs nichts untergeht.",
        "es": "Cada parada incluye ubicación, coste, conexiones de transporte y notas propias, para que no se te escape nada por el camino.",
        "zh": "每个站点都包含位置、花费、交通接驳与自定义备注——旅途中不遗漏任何细节。",
    },
    "home_feat6_h": {
        "en": "Follow & connect",
        "fr": "Suivez et connectez-vous",
        "ar": "تابِع وتواصل",
        "de": "Folgen & vernetzen",
        "es": "Sigue y conecta",
        "zh": "关注与连接",
    },
    "home_feat6_p": {
        "en": "Build a profile, follow fellow explorers, and grow your travel network — public or private, your choice.",
        "fr": "Créez un profil, suivez d'autres explorateurs et développez votre réseau de voyage — public ou privé, à vous de choisir.",
        "ar": "أنشئ ملفًا شخصيًا، وتابِع المستكشفين الآخرين، ووسّع شبكة أسفارك — عامة أو خاصة، الخيار لك.",
        "de": "Legen Sie ein Profil an, folgen Sie anderen Entdeckern und bauen Sie Ihr Reisenetzwerk auf — öffentlich oder privat, Sie entscheiden.",
        "es": "Crea un perfil, sigue a otros exploradores y haz crecer tu red de viaje: público o privado, tú eliges.",
        "zh": "建立个人资料，关注同好探索者，拓展你的旅行人脉——公开或私密，由你决定。",
    },
    "home_how_label": {
        "en": "How it works",
        "fr": "Comment ça marche",
        "ar": "كيف يعمل",
        "de": "So funktioniert es",
        "es": "Cómo funciona",
        "zh": "如何使用",
    },
    "home_how_title_pre": {
        "en": "Three steps to your next",
        "fr": "Trois étapes vers votre prochaine",
        "ar": "ثلاث خطوات نحو",
        "de": "Drei Schritte zu Ihrem nächsten",
        "es": "Tres pasos hacia tu próxima",
        "zh": "三步开启你的下一场",
    },
    "home_how_title_em": {
        "en": "adventure",
        "fr": "aventure",
        "ar": "مغامرتك القادمة",
        "de": "Abenteuer",
        "es": "aventura",
        "zh": "冒险",
    },
    "home_step1_h": {
        "en": "Create an itinerary",
        "fr": "Créez un itinéraire",
        "ar": "أنشئ مسار",
        "de": "Reiseroute erstellen",
        "es": "Crea un itinerario",
        "zh": "创建行程",
    },
    "home_step1_p": {
        "en": "Add your stops, choose transport, set costs and notes for each leg of the journey.",
        "fr": "Ajoutez vos étapes, choisissez le transport, définissez les coûts et notes pour chaque tronçon du voyage.",
        "ar": "أضف محطاتك، واختر وسيلة النقل، وحدد التكاليف والملاحظات لكل مرحلة من الرحلة.",
        "de": "Fügen Sie Stationen hinzu, wählen Sie das Verkehrsmittel und legen Sie Kosten und Notizen für jede Etappe fest.",
        "es": "Añade tus paradas, elige el transporte y define costes y notas para cada tramo del viaje.",
        "zh": "添加站点，选择交通方式，为每一段旅程设定花费与备注。",
    },
    "home_step2_h": {
        "en": "Share with the world",
        "fr": "Partagez avec le monde",
        "ar": "شاركه مع العالم",
        "de": "Mit der Welt teilen",
        "es": "Compártelo con el mundo",
        "zh": "与世界分享",
    },
    "home_step2_p": {
        "en": "Make it public and let the community discover your route via the feed or a direct link.",
        "fr": "Rendez-le public et laissez la communauté découvrir votre parcours via le fil ou un lien direct.",
        "ar": "اجعله عامًا ودع المجتمع يكتشف طريقك عبر صفحة الاستكشاف أو برابط مباشر.",
        "de": "Machen Sie sie öffentlich und lassen Sie die Community Ihre Route über den Feed oder einen Direktlink entdecken.",
        "es": "Hazlo público y deja que la comunidad descubra tu ruta desde el feed o con un enlace directo.",
        "zh": "将其设为公开，让社区通过发现页或直接链接找到你的路线。",
    },
    "home_step3_h": {
        "en": "Rate & improve",
        "fr": "Évaluez et améliorez",
        "ar": "قيّم وحسّن",
        "de": "Bewerten & verbessern",
        "es": "Valora y mejora",
        "zh": "评分与改进",
    },
    "home_step3_p": {
        "en": "Travelers who follow your route leave multi-dimensional ratings so everyone benefits.",
        "fr": "Les voyageurs qui suivent votre parcours laissent des évaluations multidimensionnelles pour que tout le monde en profite.",
        "ar": "المسافرون الذين يسلكون طريقك يتركون تقييمات متعددة الأبعاد ليستفيد الجميع.",
        "de": "Reisende, die Ihrer Route folgen, hinterlassen mehrdimensionale Bewertungen — davon profitieren alle.",
        "es": "Los viajeros que siguen tu ruta dejan valoraciones multidimensionales para que todos salgan ganando.",
        "zh": "沿着你的路线出行的旅行者会留下多维度评分，让所有人受益。",
    },
    "home_ratings_title_pre": {
        "en": "Ratings that actually",
        "fr": "Des évaluations qui",
        "ar": "تقييمات",
        "de": "Bewertungen, die wirklich",
        "es": "Valoraciones que de verdad",
        "zh": "真正",
    },
    "home_ratings_title_em": {
        "en": "mean something",
        "fr": "veulent dire quelque chose",
        "ar": "ذات معنى حقيقي",
        "de": "etwas aussagen",
        "es": "significan algo",
        "zh": "有意义的评分",
    },
    "home_ratings_p": {
        "en": "We go beyond a single star. Every itinerary is rated across multiple dimensions so you always know what to expect before you go.",
        "fr": "Nous allons au-delà d'une simple étoile. Chaque itinéraire est évalué sur plusieurs dimensions pour que vous sachiez toujours à quoi vous attendre.",
        "ar": "نذهب أبعد من نجمة واحدة. يُقيَّم كل مسار عبر أبعاد متعددة لتعرف دائمًا ما ينتظرك قبل أن تنطلق.",
        "de": "Wir gehen über einen einzelnen Stern hinaus. Jede Reiseroute wird in mehreren Dimensionen bewertet, damit Sie vorher wissen, was Sie erwartet.",
        "es": "Vamos más allá de una sola estrella. Cada itinerario se valora en varias dimensiones para que sepas qué esperar antes de ir.",
        "zh": "我们不止于一颗星。每条行程都会在多个维度上被评分，让你出发前就心中有数。",
    },
    # Dimension pills mirror the app's DimensionKey labels (Flutter l10n) verbatim.
    "home_rating_overall": {
        "en": "Overall",
        "fr": "Globale",
        "ar": "عام",
        "de": "Gesamt",
        "es": "General",
        "zh": "总体",
    },
    "home_rating_safety": {
        "en": "Safety",
        "fr": "Sécurité",
        "ar": "السلامة",
        "de": "Sicherheit",
        "es": "Seguridad",
        "zh": "安全",
    },
    "home_rating_experience": {
        "en": "Experience",
        "fr": "Expérience",
        "ar": "التجربة",
        "de": "Erlebnis",
        "es": "Experiencia",
        "zh": "体验",
    },
    "home_rating_accessibility": {
        "en": "Accessibility",
        "fr": "Accessibilité",
        "ar": "سهولة الوصول",
        "de": "Barrierefreiheit",
        "es": "Accesibilidad",
        "zh": "无障碍",
    },
    "home_rating_family": {
        "en": "Family-friendly",
        "fr": "Adapté aux familles",
        "ar": "مناسب للعائلات",
        "de": "Familienfreundlich",
        "es": "Apto para familias",
        "zh": "适合家庭",
    },
    "home_rating_uncrowded": {
        "en": "Uncrowded",
        "fr": "Tranquillité",
        "ar": "غير مزدحم",
        "de": "Wenig überlaufen",
        "es": "Poco concurrido",
        "zh": "人少不挤",
    },
    "home_cta_title": {
        "en": "Ready to explore?",
        "fr": "Prêt à explorer ?",
        "ar": "مستعد للاستكشاف؟",
        "de": "Bereit zu entdecken?",
        "es": "¿Listo para explorar?",
        "zh": "准备好去探索了吗？",
    },
    "home_cta_sub": {
        "en": "Download the app or jump straight into the web experience.",
        "fr": "Téléchargez l'application ou lancez-vous directement dans l'expérience web.",
        "ar": "نزّل التطبيق أو انطلق مباشرة إلى تجربة الويب.",
        "de": "Laden Sie die App herunter oder starten Sie direkt im Web.",
        "es": "Descarga la aplicación o entra directamente en la versión web.",
        "zh": "下载应用，或直接进入网页版体验。",
    },
    "home_cta_download": {
        "en": "Download the App",
        "fr": "Télécharger l'application",
        "ar": "نزّل التطبيق",
        "de": "App herunterladen",
        "es": "Descargar la aplicación",
        "zh": "下载应用",
    },
    "home_cta_continue_web": {
        "en": "Continue on web",
        "fr": "Continuer sur le web",
        "ar": "الاستمرار على الويب",
        "de": "Im Web fortfahren",
        "es": "Continuar en la web",
        "zh": "在网页版继续",
    },
    # Phone-mockup labels (share_public_badge is too long for the tiny pill).
    "home_mock_public": {
        "en": "Public",
        "fr": "Public",
        "ar": "عام",
        "de": "Öffentlich",
        "es": "Público",
        "zh": "公开",
    },
    "home_mock_taxi": {"en": "Taxi", "fr": "Taxi", "ar": "تاكسي", "de": "Taxi", "es": "Taxi", "zh": "出租车"},
    "home_mock_trip_title": {
        "en": "Marrakech in a Day",
        "fr": "Marrakech en un jour",
        "ar": "مراكش في يوم واحد",
        "de": "Marrakesch an einem Tag",
        "es": "Marrakech en un día",
        "zh": "一日游马拉喀什",
    },
    "home_mock_desc": {
        "en": "One perfect day in the Red City — souks, palaces and gardens. Every stop is worth it!",
        "fr": "Une journée parfaite dans la ville rouge — souks, palais et jardins. Chaque étape en vaut la peine !",
        "ar": "يوم مثالي في المدينة الحمراء — أسواق وقصور وحدائق. كل محطة تستحق الزيارة!",
        "de": "Ein perfekter Tag in der Roten Stadt — Souks, Paläste und Gärten. Jede Station lohnt sich!",
        "es": "Un día perfecto en la Ciudad Roja: zocos, palacios y jardines. ¡Cada parada merece la pena!",
        "zh": "在红城度过完美的一天——露天集市、宫殿与花园。每一站都值得！",
    },
    "home_mock_advice": {
        "en": "Go early — the souks are calm at sunrise",
        "fr": "Partez tôt — les souks sont calmes au lever du soleil",
        "ar": "انطلق باكرًا — الأسواق هادئة عند الشروق",
        "de": "Früh losgehen — die Souks sind bei Sonnenaufgang ruhig",
        "es": "Ve temprano: los zocos están tranquilos al amanecer",
        "zh": "早点出发——日出时的集市很安静",
    },
    # ── Coming soon (_app_links.html coming_soon) ─────────────────────────
    # What a tap on a store not yet live says, on the homepage and the share
    # pages. soon_ok is the app's own `ok`, word for word.
    "soon_title": {
        "en": "Coming soon",
        "fr": "Bientôt disponible",
        "ar": "قريبًا",
        "de": "Demnächst verfügbar",
        "es": "Próximamente",
        "zh": "即将推出",
    },
    "soon_ios": {
        "en": "The app is coming soon to the App Store.",
        "fr": "L'application arrive bientôt sur l'App Store.",
        "ar": "سيتوفر التطبيق قريبًا على App Store.",
        "de": "Die App gibt es bald im App Store.",
        "es": "La aplicación llegará pronto al App Store.",
        "zh": "应用即将登陆 App Store。",
    },
    "soon_android": {
        "en": "The app is coming soon to Google Play.",
        "fr": "L'application arrive bientôt sur Google Play.",
        "ar": "سيتوفر التطبيق قريبًا على Google Play.",
        "de": "Die App gibt es bald bei Google Play.",
        "es": "La aplicación llegará pronto a Google Play.",
        "zh": "应用即将登陆 Google Play。",
    },
    "soon_both": {
        "en": "The app is coming soon to the App Store and Google Play.",
        "fr": "L'application arrive bientôt sur l'App Store et Google Play.",
        "ar": "سيتوفر التطبيق قريبًا على App Store وGoogle Play.",
        "de": "Die App gibt es bald im App Store und bei Google Play.",
        "es": "La aplicación llegará pronto al App Store y a Google Play.",
        "zh": "应用即将登陆 App Store 与 Google Play。",
    },
    "soon_ok": {"en": "OK", "fr": "OK", "ar": "حسنًا", "de": "OK", "es": "Aceptar", "zh": "好的"},
    # ── Legal ─────────────────────────────────────────────────────────────
    # Document headings and labels, so the legal pages are not an English
    # island inside an otherwise translated site.
    "legal_terms_heading": {
        "en": "Terms of Service",
        "fr": "Conditions d'utilisation",
        "ar": "شروط الاستخدام",
        "de": "Nutzungsbedingungen",
        "es": "Condiciones de uso",
        "zh": "使用条款",
    },
    "legal_privacy_heading": {
        "en": "Privacy Policy",
        "fr": "Politique de confidentialité",
        "ar": "سياسة الخصوصية",
        "de": "Datenschutzerklärung",
        "es": "Política de privacidad",
        "zh": "隐私政策",
    },
    "legal_guidelines_heading": {
        "en": "Community Guidelines",
        "fr": "Règles de la communauté",
        "ar": "إرشادات المجتمع",
        "de": "Community-Richtlinien",
        "es": "Normas de la comunidad",
        "zh": "社区准则",
    },
    "legal_last_updated": {
        "en": "Last updated:",
        "fr": "Dernière mise à jour :",
        "ar": "آخر تحديث:",
        "de": "Zuletzt aktualisiert:",
        "es": "Última actualización:",
        "zh": "最后更新：",
    },
    "legal_version": {
        "en": "Version",
        "fr": "Version",
        "ar": "النسخة",
        "de": "Version",
        "es": "Versión",
        "zh": "版本",
    },
    # Prevailing-language notice. Empty for English — it is the authoritative
    # text, so there is nothing for it to prevail over. One key per document
    # rather than one with a {document} placeholder: Arabic and Chinese put
    # the noun somewhere an interpolation cannot reach.
    "legal_notice_terms": {
        "en": "",
        "fr": "Ces Conditions ont été traduites pour votre commodité. En cas de conflit ou d'incohérence entre la version traduite et la version anglaise, la version anglaise prévaut.",
        "ar": "تُرجمت هذه الشروط تيسيرًا عليك. وفي حال وجود أي تعارض أو تباين بين النسخة المترجمة والنسخة الإنجليزية، تكون العبرة بالنسخة الإنجليزية.",
        "de": "Diese Bedingungen wurden zu Ihrer Bequemlichkeit übersetzt. Bei Widersprüchen oder Abweichungen zwischen der übersetzten und der englischen Fassung ist die englische Fassung maßgeblich.",
        "es": "Estas Condiciones se han traducido para tu comodidad. En caso de conflicto o discrepancia entre la versión traducida y la versión en inglés, prevalecerá la versión en inglés.",
        "zh": "本条款的翻译仅为方便阅读。若翻译版本与英文版本存在任何冲突或不一致，以英文版本为准。",
    },
    "legal_notice_privacy": {
        "en": "",
        "fr": "Cette Politique de confidentialité a été traduite pour votre commodité. En cas de conflit ou d'incohérence entre la version traduite et la version anglaise, la version anglaise prévaut.",
        "ar": "تُرجمت سياسة الخصوصية هذه تيسيرًا عليك. وفي حال وجود أي تعارض أو تباين بين النسخة المترجمة والنسخة الإنجليزية، تكون العبرة بالنسخة الإنجليزية.",
        "de": "Diese Datenschutzerklärung wurde zu Ihrer Bequemlichkeit übersetzt. Bei Widersprüchen oder Abweichungen zwischen der übersetzten und der englischen Fassung ist die englische Fassung maßgeblich.",
        "es": "Esta Política de privacidad se ha traducido para tu comodidad. En caso de conflicto o discrepancia entre la versión traducida y la versión en inglés, prevalecerá la versión en inglés.",
        "zh": "本隐私政策的翻译仅为方便阅读。若翻译版本与英文版本存在任何冲突或不一致，以英文版本为准。",
    },
    "legal_notice_guidelines": {
        "en": "",
        "fr": "Ces Règles de la communauté ont été traduites pour votre commodité. En cas de conflit ou d'incohérence entre la version traduite et la version anglaise, la version anglaise prévaut.",
        "ar": "تُرجمت إرشادات المجتمع هذه تيسيرًا عليك. وفي حال وجود أي تعارض أو تباين بين النسخة المترجمة والنسخة الإنجليزية، تكون العبرة بالنسخة الإنجليزية.",
        "de": "Diese Community-Richtlinien wurden zu Ihrer Bequemlichkeit übersetzt. Bei Widersprüchen oder Abweichungen zwischen der übersetzten und der englischen Fassung ist die englische Fassung maßgeblich.",
        "es": "Estas Normas de la comunidad se han traducido para tu comodidad. En caso de conflicto o discrepancia entre la versión traducida y la versión en inglés, prevalecerá la versión en inglés.",
        "zh": "本社区准则的翻译仅为方便阅读。若翻译版本与英文版本存在任何冲突或不一致，以英文版本为准。",
    },
    # ── Help centre ───────────────────────────────────────────────────────
    # Chrome only — nav labels, headings, the search box. Article bodies live in
    # app/constants/help/<lang>.py. These carry all six languages even while the
    # articles are English-only, so the hub, breadcrumbs and search box read
    # natively from day one and only the prose falls back.
    "nav_help": {
        "en": "Help", "fr": "Aide", "ar": "مساعدة",
        "de": "Hilfe", "es": "Ayuda", "zh": "帮助",
    },
    "footer_help": {
        "en": "Help", "fr": "Aide", "ar": "مساعدة",
        "de": "Hilfe", "es": "Ayuda", "zh": "帮助",
    },
    "help_title": {
        "en": "Help Centre", "fr": "Centre d'aide", "ar": "مركز المساعدة",
        "de": "Hilfebereich", "es": "Centro de ayuda", "zh": "帮助中心",
    },
    "help_description": {
        "en": "How to use Ntripi: plan a trip itinerary, add stops and transport, share it with the people you choose, and fix common problems.",
        "fr": "Comment utiliser Ntripi : planifier un itinéraire, ajouter des étapes et des trajets, le partager avec qui vous voulez et résoudre les problèmes courants.",
        "ar": "كيفية استخدام Ntripi: تخطيط مسار رحلة، وإضافة المحطات ووسائل التنقّل، ومشاركته مع من تختار، وحلّ المشكلات الشائعة.",
        "de": "So nutzen Sie Ntripi: eine Reiseroute planen, Stopps und Verbindungen hinzufügen, sie gezielt teilen und häufige Probleme lösen.",
        "es": "Cómo usar Ntripi: planificar un itinerario, añadir paradas y transporte, compartirlo con quien quieras y resolver problemas frecuentes.",
        "zh": "如何使用 Ntripi：规划行程、添加站点与交通、按你的选择分享，以及解决常见问题。",
    },
    "help_tagline": {
        "en": "How to plan, share and troubleshoot a trip in Ntripi.",
        "fr": "Planifier, partager et dépanner un voyage dans Ntripi.",
        "ar": "كيف تخطّط لرحلة وتشاركها وتحلّ مشكلاتها في Ntripi.",
        "de": "Eine Reise in Ntripi planen, teilen und Probleme beheben.",
        "es": "Cómo planificar, compartir y solucionar problemas de un viaje en Ntripi.",
        "zh": "在 Ntripi 中规划、分享和排查行程问题。",
    },
    "help_search_placeholder": {
        "en": "Search help — try “share privately”",
        "fr": "Rechercher — essayez « partager en privé »",
        "ar": "ابحث في المساعدة — جرّب «مشاركة خاصة»",
        "de": "Hilfe durchsuchen — z. B. „privat teilen“",
        "es": "Buscar ayuda — prueba «compartir en privado»",
        "zh": "搜索帮助 — 试试“私密分享”",
    },
    "help_search_label": {
        "en": "Search the help centre", "fr": "Rechercher dans le centre d'aide",
        "ar": "ابحث في مركز المساعدة", "de": "Hilfebereich durchsuchen",
        "es": "Buscar en el centro de ayuda", "zh": "搜索帮助中心",
    },
    "help_search_button": {
        "en": "Search", "fr": "Rechercher", "ar": "بحث",
        "de": "Suchen", "es": "Buscar", "zh": "搜索",
    },
    "help_search_results": {
        "en": "Results for “{q}”", "fr": "Résultats pour « {q} »",
        "ar": "نتائج البحث عن «{q}»", "de": "Ergebnisse für „{q}“",
        "es": "Resultados de «{q}»", "zh": "“{q}”的搜索结果",
    },
    "help_search_none": {
        "en": "Nothing matched “{q}”.", "fr": "Aucun résultat pour « {q} ».",
        "ar": "لا توجد نتائج مطابقة لـ «{q}».", "de": "Keine Treffer für „{q}“.",
        "es": "No hay resultados para «{q}».", "zh": "没有匹配“{q}”的结果。",
    },
    "help_search_none_hint": {
        "en": "Try fewer words, or browse the topics below.",
        "fr": "Essayez moins de mots, ou parcourez les sujets ci-dessous.",
        "ar": "جرّب كلمات أقل، أو تصفّح المواضيع أدناه.",
        "de": "Versuchen Sie es mit weniger Wörtern oder stöbern Sie unten.",
        "es": "Prueba con menos palabras o explora los temas de abajo.",
        "zh": "试试更少的关键词，或浏览下面的主题。",
    },
    "help_search_empty": {
        "en": "Type a few words to search the help centre.",
        "fr": "Saisissez quelques mots pour rechercher dans le centre d'aide.",
        "ar": "اكتب بضع كلمات للبحث في مركز المساعدة.",
        "de": "Geben Sie ein paar Wörter ein, um den Hilfebereich zu durchsuchen.",
        "es": "Escribe unas palabras para buscar en el centro de ayuda.",
        "zh": "输入几个关键词来搜索帮助中心。",
    },
    "help_on_this_page": {
        "en": "On this page", "fr": "Sur cette page", "ar": "في هذه الصفحة",
        "de": "Auf dieser Seite", "es": "En esta página", "zh": "本页内容",
    },
    "help_related": {
        "en": "Related", "fr": "À lire aussi", "ar": "ذات صلة",
        "de": "Auch interessant", "es": "Relacionado", "zh": "相关内容",
    },
    "help_updated": {
        "en": "Updated", "fr": "Mis à jour le", "ar": "آخر تحديث",
        "de": "Aktualisiert am", "es": "Actualizado el", "zh": "更新于",
    },
    "help_read_markdown": {
        "en": "Read this page as Markdown", "fr": "Lire cette page en Markdown",
        "ar": "اقرأ هذه الصفحة بصيغة Markdown", "de": "Diese Seite als Markdown lesen",
        "es": "Leer esta página en Markdown", "zh": "以 Markdown 格式阅读本页",
    },
    "help_all_topics": {
        "en": "All topics", "fr": "Tous les sujets", "ar": "كل المواضيع",
        "de": "Alle Themen", "es": "Todos los temas", "zh": "全部主题",
    },
    "help_popular": {
        "en": "Popular questions", "fr": "Questions fréquentes",
        "ar": "الأسئلة الشائعة", "de": "Häufige Fragen",
        "es": "Preguntas frecuentes", "zh": "常见问题",
    },
    "help_not_found_title": {
        "en": "We couldn’t find that page",
        "fr": "Page introuvable",
        "ar": "تعذّر العثور على هذه الصفحة",
        "de": "Diese Seite wurde nicht gefunden",
        "es": "No hemos encontrado esa página",
        "zh": "找不到该页面",
    },
    "help_not_found_body": {
        "en": "The address may be out of date. Search for what you need, or start from the topics below.",
        "fr": "L’adresse est peut-être obsolète. Recherchez ce dont vous avez besoin, ou partez des sujets ci-dessous.",
        "ar": "قد يكون العنوان قديمًا. ابحث عمّا تحتاجه، أو ابدأ من المواضيع أدناه.",
        "de": "Die Adresse ist womöglich veraltet. Suchen Sie nach dem, was Sie brauchen, oder beginnen Sie unten.",
        "es": "Puede que la dirección esté desactualizada. Busca lo que necesitas o empieza por los temas de abajo.",
        "zh": "该地址可能已失效。搜索你需要的内容，或从下面的主题开始。",
    },
    "help_contact_title": {
        "en": "Still stuck?", "fr": "Toujours bloqué ?", "ar": "ما زالت المشكلة قائمة؟",
        "de": "Kommen Sie nicht weiter?", "es": "¿Sigues atascado?", "zh": "仍未解决？",
    },
    "help_contact_body": {
        "en": "Write to us and we will take a look.",
        "fr": "Écrivez-nous et nous regarderons cela.",
        "ar": "راسِلنا وسننظر في الأمر.",
        "de": "Schreiben Sie uns, wir sehen uns das an.",
        "es": "Escríbenos y lo revisamos.",
        "zh": "给我们写信，我们会来看看。",
    },
    "help_contact_support": {
        "en": "Something is broken", "fr": "Quelque chose ne marche pas",
        "ar": "هناك خلل ما", "de": "Etwas funktioniert nicht",
        "es": "Algo no funciona", "zh": "有功能出错",
    },
    "help_contact_abuse": {
        "en": "Report abuse or a safety concern",
        "fr": "Signaler un abus ou un problème de sécurité",
        "ar": "الإبلاغ عن إساءة أو مخاوف تتعلّق بالسلامة",
        "de": "Missbrauch oder ein Sicherheitsproblem melden",
        "es": "Denunciar abuso o un problema de seguridad",
        "zh": "举报滥用或安全问题",
    },
    "help_contact_privacy": {
        "en": "Data protection request", "fr": "Demande relative aux données",
        "ar": "طلب متعلّق بحماية البيانات", "de": "Datenschutzanfrage",
        "es": "Solicitud de protección de datos", "zh": "数据保护请求",
    },
    "help_contact_general": {
        "en": "Anything else", "fr": "Autre demande", "ar": "أي شيء آخر",
        "de": "Alles Weitere", "es": "Cualquier otra cosa", "zh": "其他事项",
    },
    "help_cta_default": {
        "en": "Plan your next trip with Ntripi.",
        "fr": "Planifiez votre prochain voyage avec Ntripi.",
        "ar": "خطّط لرحلتك القادمة مع Ntripi.",
        "de": "Planen Sie Ihre nächste Reise mit Ntripi.",
        "es": "Planifica tu próximo viaje con Ntripi.",
        "zh": "用 Ntripi 规划你的下一次旅行。",
    },
    # The contact strip prints each address as text beside its mailto, because a
    # mailto with no registered handler does nothing at all on desktop.
    "help_contact_copy": {
        "en": "Copy", "fr": "Copier", "ar": "نسخ",
        "de": "Kopieren", "es": "Copiar", "zh": "复制",
    },
    "help_contact_copied": {
        "en": "Copied", "fr": "Copié", "ar": "تم النسخ",
        "de": "Kopiert", "es": "Copiado", "zh": "已复制",
    },
    "help_cta_button": {
        "en": "Open Ntripi", "fr": "Ouvrir Ntripi", "ar": "افتح Ntripi",
        "de": "Ntripi öffnen", "es": "Abrir Ntripi", "zh": "打开 Ntripi",
    },
    "help_quickstart_title": {
        "en": "New here?", "fr": "Vous débutez ?", "ar": "جديد هنا؟",
        "de": "Neu hier?", "es": "¿Es tu primera vez?", "zh": "第一次使用？",
    },
    # Diagram labels for /help/app-map. Inline SVG text nodes, so they are real
    # translatable text — the whole reason the diagrams are not <img src="…svg">.
    # Tab names, "Public" and "Caution" are the app's own strings from
    # lib/l10n/app_<lang>.arb, not re-invented here: a diagram that names a
    # button differently from the button is worse than no diagram.
    #
    # The geometry stays left-to-right in every language, Arabic included. The
    # diagram is decoration and the legend beneath it is the content; mirroring
    # a phone mockup would cost a counter-flip on every text node for no gain.
    "help_diag_nav_alt": {
        "en": "The five tabs of Ntripi’s bottom bar, numbered left to right",
        "fr": "Les cinq onglets de la barre inférieure de Ntripi, numérotés de gauche à droite",
        "ar": "علامات التبويب الخمس في الشريط السفلي لـ Ntripi، مرقّمة من اليسار إلى اليمين",
        "de": "Die fünf Tabs der unteren Leiste von Ntripi, von links nach rechts nummeriert",
        "es": "Las cinco pestañas de la barra inferior de Ntripi, numeradas de izquierda a derecha",
        "zh": "Ntripi 底部导航栏的五个标签，自左至右编号",
    },
    "help_diag_screen_alt": {
        "en": "An itinerary screen: two tracks side by side with a transport row between them",
        "fr": "Un écran d’itinéraire : deux pistes côte à côte, avec un transit entre elles",
        "ar": "شاشة مسار: ممرّان جنبًا إلى جنب وبينهما صف تنقّل",
        "de": "Ein Reiserouten-Bildschirm: zwei Spalten nebeneinander, dazwischen eine Transportzeile",
        "es": "Una pantalla de itinerario: dos columnas en paralelo con una fila de transporte entre ellas",
        "zh": "行程页面：并排的两列，中间是一行交通",
    },
    "help_diag_tab_search": {
        "en": "Search", "fr": "Recherche", "ar": "بحث",
        "de": "Suche", "es": "Buscar", "zh": "搜索",
    },
    "help_diag_tab_profile": {
        "en": "Profile", "fr": "Profil", "ar": "الملف الشخصي",
        "de": "Profil", "es": "Perfil", "zh": "个人资料",
    },
    "help_diag_tab_itineraries": {
        "en": "Itineraries", "fr": "Itinéraires", "ar": "المسارات",
        "de": "Reiserouten", "es": "Itinerarios", "zh": "行程",
    },
    "help_diag_tab_saved": {
        "en": "Saved", "fr": "Enregistrés", "ar": "المحفوظات",
        "de": "Gespeichert", "es": "Guardados", "zh": "已保存",
    },
    "help_diag_tab_feed": {
        "en": "Feed", "fr": "Fil", "ar": "اكتشف",
        "de": "Feed", "es": "Feed", "zh": "动态",
    },
    "help_diag_trip_title": {
        "en": "Four days in Marrakech",
        "fr": "Quatre jours à Marrakech",
        "ar": "أربعة أيام في مراكش",
        "de": "Vier Tage in Marrakesch",
        "es": "Cuatro días en Marrakech",
        "zh": "马拉喀什四日游",
    },
    "help_diag_public": {
        "en": "Public", "fr": "Public", "ar": "عام",
        "de": "Öffentlich", "es": "Público", "zh": "公开",
    },
    "help_diag_place_garden": {
        "en": "Jardin Majorelle", "fr": "Jardin Majorelle",
        "ar": "حديقة ماجوريل",
        "de": "Jardin Majorelle", "es": "Jardin Majorelle", "zh": "马孟花园",
    },
    "help_diag_place_palace": {
        "en": "Bahia Palace", "fr": "Palais de la Bahia",
        "ar": "قصر الباهية",
        "de": "Bahia-Palast", "es": "Palacio de la Bahia", "zh": "巴伊亚宫",
    },
    "help_diag_place_square": {
        "en": "Jemaa el-Fnaa", "fr": "Jemaa el-Fna",
        "ar": "جامع الفناء",
        "de": "Djemaa el-Fna", "es": "Yamaa el-Fna", "zh": "德吉马广场",
    },
    # "h" for hours and "min" are units, not prose — every locale keeps the
    # numbers and only the unit and separator move.
    "help_diag_dur_garden": {
        "en": "2 h · 70 MAD", "fr": "2 h · 70 MAD",
        "ar": "ساعتان · 70 درهم",
        "de": "2 Std. · 70 MAD", "es": "2 h · 70 MAD", "zh": "2 小时 · 70 迪拉姆",
    },
    "help_diag_dur_palace": {
        "en": "1 h 30 · 70 MAD", "fr": "1 h 30 · 70 MAD",
        "ar": "ساعة و30 دقيقة · 70 درهم",
        "de": "1 Std. 30 · 70 MAD", "es": "1 h 30 · 70 MAD", "zh": "1.5 小时 · 70 迪拉姆",
    },
    "help_diag_transit": {
        "en": "Taxi · 15 min", "fr": "Taxi · 15 min",
        "ar": "سيارة أجرة · 15 دقيقة",
        "de": "Taxi · 15 Min.", "es": "Taxi · 15 min", "zh": "出租车 · 15 分钟",
    },
    "help_diag_caution": {
        "en": "Caution · pickpockets",
        "fr": "Prudence · pickpockets",
        "ar": "احترس · نشّالون",
        "de": "Vorsicht · Taschendiebe",
        "es": "Precaución · carteristas",
        "zh": "注意 · 小心扒手",
    },
    "help_diag_rating": {
        "en": "★ 4.8 · 26 ratings",
        "fr": "★ 4,8 · 26 évaluations",
        "ar": "★ 4.8 · 26 تقييمًا",
        "de": "★ 4,8 · 26 Bewertungen",
        "es": "★ 4,8 · 26 valoraciones",
        "zh": "★ 4.8 · 26 条评分",
    },
    # Meta descriptions. One key per document rather than one with a {document}
    # placeholder, for the same reason legal_notice_* is split: Arabic and
    # Chinese put the noun where an interpolation cannot reach it.
    "legal_desc_terms": {
        "en": "The agreement between you and Ntripi: what the service does, what you may publish, and the rules that apply to your account.",
        "fr": "L’accord entre vous et Ntripi : ce que fait le service, ce que vous pouvez publier et les règles qui s’appliquent à votre compte.",
        "ar": "الاتفاقية بينك وبين Ntripi: ما الذي تقدّمه الخدمة، وما الذي يمكنك نشره، والقواعد التي تسري على حسابك.",
        "de": "Die Vereinbarung zwischen Ihnen und Ntripi: was der Dienst leistet, was Sie veröffentlichen dürfen und welche Regeln für Ihr Konto gelten.",
        "es": "El acuerdo entre tú y Ntripi: qué hace el servicio, qué puedes publicar y las normas que se aplican a tu cuenta.",
        "zh": "你与 Ntripi 之间的协议：本服务提供什么、你可以发布什么，以及适用于你账户的规则。",
    },
    "legal_desc_privacy": {
        "en": "What data Ntripi collects, why it is stored, who it is shared with, how long it is kept, and how to have it deleted.",
        "fr": "Quelles données Ntripi collecte, pourquoi elles sont conservées, avec qui elles sont partagées, combien de temps et comment les faire supprimer.",
        "ar": "ما البيانات التي يجمعها Ntripi، ولماذا تُخزَّن، ومع من تُشارَك، وكم تُحفَظ، وكيف يمكنك طلب حذفها.",
        "de": "Welche Daten Ntripi erhebt, warum sie gespeichert werden, mit wem sie geteilt werden, wie lange sie bleiben und wie Sie sie löschen lassen.",
        "es": "Qué datos recopila Ntripi, por qué se almacenan, con quién se comparten, cuánto tiempo se conservan y cómo eliminarlos.",
        "zh": "Ntripi 收集哪些数据、为何存储、与谁共享、保留多久，以及如何要求删除。",
    },
    "legal_desc_guidelines": {
        "en": "What may and may not be published on Ntripi, how content is moderated, and how to appeal a decision.",
        "fr": "Ce qui peut ou non être publié sur Ntripi, comment les contenus sont modérés et comment contester une décision.",
        "ar": "ما الذي يجوز نشره على Ntripi وما لا يجوز، وكيف يُراجَع المحتوى، وكيف تعترض على قرار.",
        "de": "Was auf Ntripi veröffentlicht werden darf und was nicht, wie Inhalte moderiert werden und wie Sie Einspruch erheben.",
        "es": "Qué se puede y qué no se puede publicar en Ntripi, cómo se modera el contenido y cómo recurrir una decisión.",
        "zh": "在 Ntripi 上可以和不可以发布什么、内容如何审核，以及如何申诉。",
    },
}


def resolve_lang(request: Request) -> str:
    """Pick the display language from ?lang=, cookie, then Accept-Language."""
    q = request.query_params.get("lang")
    if q in SUPPORTED:
        return q
    cookie = request.cookies.get("ntripi_lang")
    if cookie in SUPPORTED:
        return cookie
    accept = request.headers.get("accept-language", "")
    # first tag whose primary subtag is supported wins (fr-CA → fr, ar-MA → ar)
    for part in accept.split(","):
        tag = part.split(";")[0].strip().lower()
        primary = tag.split("-")[0]
        if primary in SUPPORTED:
            return primary
    return "en"


def translator(lang: str):
    """Return a `_(key, **kw)` function for the given language, EN-fallback."""
    def _(key: str, **kwargs: str) -> str:
        entry = TRANSLATIONS.get(key)
        if entry is None:
            return key  # surfaces missing keys loudly in dev
        text = entry.get(lang) or entry["en"]
        return text.format(**kwargs) if kwargs else text

    return _


# Count-bearing strings, by CLDR plural category: key → lang → category → text.
# Copied from the app's .arb ICU plurals, so a page and the app say one thing.
PLURALS: dict[str, dict[str, dict[str, str]]] = {
    "share_rating_count": {
        "en": {"one": "{count} rating", "other": "{count} ratings"},
        "fr": {"one": "{count} évaluation", "other": "{count} évaluations"},
        "ar": {
            "zero": "لا تقييمات", "one": "تقييم واحد", "two": "تقييمان",
            "few": "{count} تقييمات", "many": "{count} تقييمًا", "other": "{count} تقييم",
        },
        "de": {"one": "{count} Bewertung", "other": "{count} Bewertungen"},
        "es": {"one": "{count} valoración", "other": "{count} valoraciones"},
        "zh": {"other": "{count} 条评分"},
    },
}


def plural_category(lang: str, count: int) -> str:
    """The CLDR plural category of `count` — for the six languages served only."""
    if lang == "ar":
        if count in (0, 1, 2):
            return ("zero", "one", "two")[count]
        rest = count % 100
        if 3 <= rest <= 10:
            return "few"
        return "many" if 11 <= rest <= 99 else "other"
    if lang == "zh":
        return "other"
    if lang == "fr":
        return "one" if count in (0, 1) else "other"
    return "one" if count == 1 else "other"


def plural_translator(lang: str):
    """Return a `_n(key, count)` function: the PLURALS form for `count`, falling
    back to the language's `other`, then to English."""
    def _n(key: str, count: int) -> str:
        forms = PLURALS[key].get(lang) or PLURALS[key]["en"]
        text = forms.get(plural_category(lang, count)) or forms["other"]
        return text.format(count=count)

    return _n
