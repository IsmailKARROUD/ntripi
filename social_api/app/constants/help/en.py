"""
constants/help/en.py — the English help centre. Authoritative.

One module per language, mirroring constants/legal/: a reviewer for fr.py reads
everything a French visitor will ever see, in one place. English is the spine —
articles() in __init__.py substitutes English per *slug*, so a half-finished
translation ships what it has beside English for the rest.

Titles are problem-shaped, not feature-shaped: someone who has never heard of
Ntripi searches for the problem ("plan two options for the same day"), not for
our word for the solution ("tracks"). The feature name lives in a block heading
and in `keywords` so it stays findable either way.

`intro` is the direct answer in 40-60 words. It is what a search engine lifts
into a featured snippet and what an assistant quotes, so it must stand alone
without the blocks beneath it.
"""

from __future__ import annotations

from app.constants.help.models import (
    KIND_DIAGRAM,
    KIND_FAQ,
    KIND_STEP,
    SCHEMA_CONTACT,
    SCHEMA_FAQ,
    SCHEMA_HOWTO,
    SCHEMA_RELEASES,
    Article,
    Block,
    Category,
    Release,
)

# ---------------------------------------------------------------------------
# Categories. Declared in hub display order. A category with no articles yet is
# skipped by the hub template, so this list can run ahead of the content.
# ---------------------------------------------------------------------------

CATEGORIES: tuple[Category, ...] = (
    Category(
        id="getting-started",
        title="Getting started",
        blurb="Set up an account and plan your first trip.",
        icon="rocket",
    ),
    Category(
        id="building",
        title="Building a trip",
        blurb="Stops, places, transport and the notes that go with them.",
        icon="article",
    ),
    Category(
        id="sharing",
        title="Sharing and visibility",
        blurb="Decide who sees a trip, and how you send it to them.",
        icon="lock",
    ),
    Category(
        id="community",
        title="Community",
        blurb="Following, ratings, saved trips and the feed.",
        icon="group",
    ),
    Category(
        id="account",
        title="Account and settings",
        blurb="Sign-in, notifications, permissions and your data.",
        icon="person",
    ),
    Category(
        id="safety",
        title="Safety and moderation",
        blurb="Reporting, blocking, hidden content and appeals.",
        icon="flag",
    ),
    Category(
        id="troubleshooting",
        title="Troubleshooting",
        blurb="When something does not work the way you expected.",
        icon="warning",
    ),
    Category(
        id="about",
        title="About Ntripi",
        blurb="Contact us, and what changed in the latest release.",
        icon="info",
    ),
)

# ---------------------------------------------------------------------------
# Release notes, newest first. Rendered at /help/whats-new.
# ---------------------------------------------------------------------------

RELEASES: tuple[Release, ...] = (
    Release(
        version="0.4.0",
        date="2026-10-07",
        headline="Read trips in your language",
        entries=(
            "**See translation** under a trip, a stop or a review translates it into "
            "your app language; **See original** switches back.",
            "**Feed titles in your language.** Public trip titles arrive already "
            "translated — unless they are in a language you speak.",
            "**Take over from a stop's page.** Tapping the pencil on a stop someone "
            "else is editing now says who and offers to take over; editing a stop "
            "there also starts editing the whole trip.",
            "**Thoughts on transport.** What the author wrote about a leg — which "
            "car to board, where to buy the ticket — now shows under it, while "
            "you edit too, folded to two lines with **view more**, and translates "
            "with the rest.",
            "**Your change is saved before you stop editing.** Tap ✓ while a "
            "change is still saving and Ntripi says so, then leaves edit mode once "
            "it is saved. If the save fails you stay in edit mode, with the reason.",
            "**Closing the app while editing no longer leaves the trip held.** The "
            "next time you open it, Ntripi lets go of it first, instead of telling "
            "you that you are editing it on another device.",
            "**Remove a follower, or unfollow from your lists.** **Remove** beside "
            "someone in your Followers list — or **Remove follower** in the ⋯ menu "
            "on their profile — ends their follow, and they are not told. "
            "**Following** beside someone in your Following list unfollows them.",
            "**Back works after you open a notification.** What a notification "
            "opens now always has somewhere to go back to — usually the screen "
            "you were on, otherwise your profile — and offers **Go back** even "
            "when the trip or person it was about is gone.",
            "**Shared links open in the app.** A link to a trip or a profile now "
            "opens it in Ntripi when the app is installed — after you sign in, if "
            "you were signed out. Without the app, the page offers it, or **See the "
            "full trip** to sign in and open it on the web.",
            "**A clear answer when a trip can't be opened.** A link to a trip you "
            "may not see, or one that was deleted, now says so — with a way back "
            "— instead of an error with a Retry button.",
            "**Links to private trips show nothing in a chat.** The preview of a "
            "trip shared with followers or specific people no longer shows its "
            "title, cover photo or owner — only that it is a private trip on "
            "Ntripi.",
            "**Shared pages show a preview.** Without an account, a link shows a "
            "trip's title, cover photo, rating and description — or a profile's "
            "name and photo — in the same look as the app. The rest is one free "
            "sign-in away, and the sign-in screen says what is waiting.",
            "**A new cover photo saves with the rest.** Changing a trip's cover "
            "along with its title, currency or best time to visit no longer asks "
            "you to reload — it is all saved at once.",
            "**Copy just the link.** The share popup has a new **Copy link** "
            "row that copies the link alone, without the trip's name, stops and "
            "length. On the web, the share button offers it too.",
            "**Shared links go where you already are.** Signed in to Ntripi in "
            "your browser, a shared trip or profile opens straight away instead "
            "of its preview, and on a phone the page offers **Open in Ntripi**. "
            "The web app's address bar now shows the page you are on, so a "
            "reload keeps you there.",
            "**Arrange stops in one place.** In edit mode, **Arrange stops** "
            "(the four arrows) above the stops turns the trip into rows of "
            "stops. Drag or tap a stop to make it another track's "
            "alternative, or to give it a track of its own between two "
            "others; drag a track's number to move the whole track. Nothing "
            "changes until you tap **Save**, and the separate reorder and "
            "move buttons on each stop are gone.",
            "**Send is always in reach.** In the bug reporter — and when you "
            "report something, rate a trip, add transit or appeal — the buttons "
            "now stay at the bottom, above the keyboard while you type, instead "
            "of scrolling out of sight. The bug reporter also asks what went "
            "wrong first; picking a category is optional.",
            "**Choose where the trip's route starts.** The directions arrow "
            "above the stops now asks before opening Google Maps: **From my "
            "location**, for directions from where you are, or **From the first "
            "stop**, to see just the trip.",
            "**Find a place Google Maps knows, without leaving Ntripi.** In a "
            "stop's location, the **Google Maps** tab searches OpenStreetMap "
            "first and Google Maps after; from a Google place Ntripi keeps only "
            "its ID, and you name the stop yourself. A search starts when you "
            "press **Search**. Pasting a link still works, and Ntripi no longer "
            "opens it.",
            "**The trip's map is its route.** The **Map** view now shows the "
            "route through the stops on your screen, on Google's map — Google "
            "places included.",
            "**Feed and your profile at the two ends of the bar.** The bar "
            "along the bottom now reads Feed, Search, Itineraries, Saved, "
            "Profile, and the Profile tab shows your profile photo once you "
            "have added one.",
            "**Updated Terms and Privacy Policy.** They now cover Google Maps, "
            "which draws some of Ntripi's maps and its place search. You'll be "
            "asked to accept them once.",
            "**Delete your account without the app.** "
            "[ntripi.app/delete-account](/delete-account) emails a link to your "
            "account's address; open it and confirm. The updated Terms and Privacy "
            "Policy say what stays afterwards — reviews keep their text, without "
            "your name — and you'll be asked to accept them once more.",
            "**The tabs move to the side on a wide screen.** On a tablet, or "
            "in a browser window with room to spare, the five tabs run down the "
            "left side instead of along the bottom, and every screen stays "
            "centred at a readable width. Tablets can now be turned sideways.",
            "**Wide screens put their room to use.** The side tabs share the "
            "screen's whole height. **New Itinerary** moves to the far right, "
            "clear of your list, and the **My Itineraries** title shares its row "
            "with **All**, **Mine** and **Shared**. On a profile, the name sits "
            "beside the **Followers** and **Following** counts, and **Passport**, "
            "**Lives in** and **Speaks** line up in one row across the screen. "
            "Wherever there isn't room, everything stacks as it does on a phone.",
            "**Pictures that aren't allowed are stopped on the web too.** As on a "
            "phone, a picture that plainly breaks the community guidelines is "
            "refused as soon as you pick it, with a message saying why. A "
            "picture in a format Ntripi can't open — a HEIC photo in a web "
            "browser, for example — is named the moment you pick it, instead "
            "of loading, and AVIF pictures now open in the browser too.",
            "**Tap a trip's cover to see all of it.** On a trip's page, tapping "
            "the cover opens it full screen, as a profile's photo does — pinch "
            "or double-tap to zoom.",
            "**A stop's Google Maps link only leads to Google Maps.** A Google "
            "address that would send readers on to another site is refused, and "
            "any already saved are removed. Links copied from Google Maps work "
            "as before.",
            "**No links in what people write.** Titles, descriptions, notes, "
            "reviews, names and bios no longer take web addresses, e-mail "
            "addresses or site names — a red line names what to remove — and a "
            "picture written into a text is never shown. A stop's Google Maps "
            "link, in its own field, is the one link left. A trip's public page "
            "now shows its description's bold, lists and headings.",
            "**Longer descriptions, and room to say why.** A trip's description "
            "now takes up to 10,000 characters, and **Why this time?** under "
            "the best time to visit up to 4,000, written with bold, lists and "
            "headings like the description. On a trip's page they fold to three "
            "and two lines, with **view more** for the rest, and a short note "
            "shows its formatting at once. Near a text's limit a count appears "
            "under it, and past it Save waits — nothing you type or paste is "
            "ever cut.",
            "**Say how long a trip takes.** Under the best time to visit, "
            "**Recommended time to spend** sets the least time a trip needs, "
            "on the days and hours wheels. It becomes the trip's "
            "length on its page, on cards and when you share it, shown as "
            "\"3d+\" — the total worked out from the stops shows only when "
            "none is set.",
            "**A hidden trip's name stays off your lock screen.** A notification "
            "about a trip that was hidden or removed no longer shows its title, "
            "to anyone — **Settings ▸ Account status** says which trip it was.",
            "**Signing up with Google, checked like everything else.** The "
            "username made from your email address, your Google name and your "
            "profile photo pass the same checks as what you type or upload — a "
            "username with a dot, such as `anna.paris`, becomes `anna_paris` — "
            "and the sign-up always goes through.",
            "**The words in a Google Maps link are checked too.** What a link "
            "searches for shows on the stop's map, so it is held to the same "
            "rules as the stop's name and notes.",
            "**Order by distance.** With three or more tracks, arrange mode can "
            "suggest an order for them by straight-line distance between their "
            "saved locations. You see it first, then save it or cancel.",
            "**Nothing anyone wrote is cut off.** A trip-wide note or a review "
            "too long for its line ends in \"…\": tap it to read all of it, and "
            "tap anywhere else to fold it — an open review can still be selected "
            "and copied. Names, trip titles and transport lines wrap instead of "
            "running off the screen, and a long title makes a trip's cover "
            "taller. Folding a long text scrolls back up to where it starts. At "
            "the largest text sizes, the theme and language buttons on the "
            "sign-up screen move under the logo.",
            "**Exact days fill in the other end.** For the best time to "
            "visit, pick the day a window starts and its end fills in as the "
            "last day of the month; pick the end and the start fills in as "
            "the 1st — until you choose that day yourself. A window with an "
            "exact day now shows a day at both ends, such as "
            "\"Jun 15 – Aug 31\".",
            "**A shorter cue as a trip opens or closes.** The sound is shorter, "
            "and the vibration is one tap instead of a run of them.",
            "**Tap a trip's map to open it in Google Maps.** In a trip's "
            "**Map** view, a tap on the map now does what the arrow above the "
            "stops does: it asks where to start, then opens the route in "
            "Google Maps. A map of a single place opens that place.",
            "**Time wheels you can feel.** On Android, the wheels for a stop's "
            "time to spend, a transport's duration and a trip's recommended "
            "time now give a light tick at each step, as on an iPhone — unless "
            "**Haptics** is off.",
            "**Google sign-in problems say what to do.** When a phone can't run "
            "Google sign-in, the message names another way in — your password, "
            "the verification email or a browser — instead of \"try again\"; a "
            "sign-in cut off by the connection says so, and an email address "
            "Google hasn't verified is explained in your language.",
            "**Get Ntripi on Google Play.** On an Android phone, every download "
            "button on ntripi.app — in the web app too — now opens Ntripi on "
            "Google Play. On a computer it leads to the home page's Google Play "
            "and App Store buttons. On an iPhone it says Ntripi is coming soon to "
            "the App Store, and no longer asks for your email or WhatsApp number.",
            "**Updated Privacy Policy.** It now says who runs Ntripi, "
            "how long the security log and sign-in records are kept, and "
            "how to ask for a copy of your data or a correction: free, "
            "and answered within a month.",
            "**Change your email address in the app.** Profile ▸ edit ▸ "
            "Security ▸ Email address: a link goes to the new address "
            "and another to your current one, and the address changes "
            "once both are opened. Lost your old inbox? The change then "
            "waits 7 days, and can be cancelled until then. Once it "
            "changes, every device is signed out, and the old address "
            "no longer signs in, not even with Google.",
            "**Correct your date of birth in the app.** Profile ▸ edit ▸ "
            "Security ▸ Date of birth: a person checks each request, and "
            "no proof of age is ever asked.",
            "**Tap a photo to open the profile.** A person's photo — on a "
            "trip, in a notification, beside a follow request, under **Who "
            "can edit** — now opens their profile. Your own photo opens your "
            "**Profile** tab.",
            "**The Feed opens on Top.** The best-rated trips come first; "
            "**Recent** is right beside it.",
            "**Forgot password answers accounts made with Google.** Instead "
            "of sending nothing, it emails a link to choose a password — such "
            "an account needs none, but can have one, for a phone that can't "
            "sign in with Google, for example. Every reset email now arrives "
            "in your app's language.",
            "**Moderation records have an end date.** Once an account, a "
            "trip or a review is deleted, the moderation decisions and reports "
            "about it, and the photos kept as evidence, are deleted at the "
            "latest five years after the last of them.",
        ),
    ),
    Release(
        version="0.3.0",
        date="2026-09-01",
        headline="Collaborative editing, push notifications and a help centre",
        entries=(
            "**Invite people to edit a trip.** An owner can now grant edit access "
            "to other accounts, with one person editing at a time so nobody's work "
            "is overwritten.",
            "**Push notifications** on iOS and Android, for follows, ratings, "
            "saves and moderation notices.",
            "**This help centre**, with everything above written down.",
        ),
    ),
)

# ---------------------------------------------------------------------------
# Articles. `en.ARTICLES` is the route table — the sitemap, llms.txt and the
# search index all derive from it, and a slug that is not here does not exist.
# ---------------------------------------------------------------------------

ARTICLES: tuple[Article, ...] = (
    # ── Get started ─────────────────────────────────────────────────────────
    Article(
        slug="getting-started",
        title="How to start planning a trip in Ntripi",
        summary=(
            "Create an account, learn the five tabs, and build your first trip "
            "plan in a few minutes."
        ),
        category="getting-started",
        schema=SCHEMA_HOWTO,
        updated="2026-12-09",
        keywords=(
            "sign up", "signup", "register", "registration", "new account",
            "first time", "beginner", "tour", "basics", "onboarding", "start",
        ),
        related=("plan-a-trip-itinerary", "share-an-itinerary-privately"),
        cta="Ready to plan something? Start your first trip.",
        intro=(
            "Ntripi is a travel app for building trip plans out of real stops — "
            "with what each one costs, how long it takes and how you get between "
            "them — and sharing them with whoever you choose. Create an account, "
            "open the **Itineraries** tab, and add your first trip."
        ),
        blocks=(
            Block(
                anchor="create-an-account",
                heading="Create an account",
                kind=KIND_STEP,
                body=(
                    "You can sign up two ways: with an email address and a "
                    "password, or with **Sign in with Google**. Both land you in "
                    "the same place.\n\n"
                    "You will be asked for a display name, a username, and your "
                    "date of birth. Ntripi has a minimum age of 16. Your date of "
                    "birth is never shown on your profile and no other user can "
                    "see it.\n\n"
                    "Your display name can be anything, in any language, up to 50 "
                    "characters. Your username is the `@name` other people use to "
                    "find you, and it is what shows if you never set a display name.\n\n"
                    "Signing up with Google, you are not asked for a username: it is "
                    "made from your email address, from the part before the @. A dot "
                    "that would make it read like a web address becomes an underscore "
                    "— `anna.paris@…` becomes `@anna_paris` — and one that breaks the "
                    "community guidelines is replaced by a neutral `@traveler` name. "
                    "Your Google name and profile photo are brought in too, checked "
                    "like anything you type or upload; one that does not pass is left "
                    "out, and you can add your own on your profile."
                ),
            ),
            Block(
                anchor="verify-your-email",
                heading="Verify your email address",
                kind=KIND_STEP,
                body=(
                    "Some actions are held back until your email address is "
                    "verified: creating a trip, rating one, and following people. "
                    "This keeps throwaway accounts out of the ratings.\n\n"
                    "Check your inbox for the verification link. If you signed up "
                    "with Google using the same address, signing in with Google "
                    "verifies it for you — a banner on your profile offers this."
                ),
            ),
            Block(
                anchor="the-five-tabs",
                heading="Find your way around: the five tabs",
                kind=KIND_STEP,
                body=(
                    "The bar along the bottom has five tabs. From left to right:\n\n"
                    "- **Feed** — public trips from everyone, in **Top** and "
                    "**Recent** order.\n"
                    "- **Search** — finds *people*, not trips. Search by username.\n"
                    "- **Itineraries** — trips you own, plus any you have been "
                    "invited to edit.\n"
                    "- **Saved** — trips you bookmarked.\n"
                    "- **Profile** — your own profile, and the gear icon that opens "
                    "every setting. Once you add a profile photo, the tab shows it.\n\n"
                    "On a wide screen — a tablet, or a browser window with room "
                    "to spare — the same five tabs run down the left side "
                    "instead, from top to bottom.\n\n"
                    "The bell beside the gear on your profile opens your "
                    "notifications."
                ),
            ),
            Block(
                anchor="build-your-first-trip",
                heading="Build your first trip",
                kind=KIND_STEP,
                body=(
                    "Open **Itineraries** and tap **+**. Give the trip a title and "
                    "pick the currency you will record costs in, then start adding "
                    "stops.\n\n"
                    "New trips are visible to **only you** until you change that, "
                    "so there is no risk in experimenting. See [how to plan a trip "
                    "itinerary](/help/plan-a-trip-itinerary) for the full walk-through."
                ),
            ),
            Block(
                anchor="where-to-get-help",
                heading="Getting help inside the app",
                body=(
                    "Most form fields have a small **?** icon beside their label. "
                    "Tapping it explains what that field is for, without leaving the "
                    "screen — this is the fastest way to understand a field you have "
                    "not used before.\n\n"
                    "**Settings ▸ Help Center** has the common questions and the "
                    "ways to contact us. If something is broken, see [how to report "
                    "a bug](/help/contact)."
                ),
            ),
        ),
    ),
    Article(
        slug="plan-a-trip-itinerary",
        title="How to plan a trip itinerary, step by step",
        summary=(
            "Build a travel itinerary with real stops, costs, time and transport — "
            "from an empty trip to one you can share."
        ),
        category="getting-started",
        schema=SCHEMA_HOWTO,
        updated="2026-12-07",
        keywords=(
            "trip planner", "travel itinerary", "itineraries", "day by day",
            "plan a holiday", "vacation planner", "route", "schedule",
            "stops", "budget", "cost", "planning",
            "trip length",
        ),
        related=(
            "plan-alternative-options",
            "share-an-itinerary-privately",
            "getting-started",
        ),
        cta="Plan your own itinerary — it takes about ten minutes.",
        intro=(
            "A trip in Ntripi is an ordered list of stops. Each stop is a real "
            "place with a location, a rough cost, and how long you expect to spend "
            "there. Between stops you record how you travel. Build it in four "
            "passes: create the trip, add stops, connect them, then choose who "
            "can see it."
        ),
        blocks=(
            Block(
                anchor="create-the-trip",
                heading="Create the trip",
                kind=KIND_STEP,
                body=(
                    "In the **Itineraries** tab, tap **+**. You need a title to "
                    "start; everything else can wait.\n\n"
                    "- **Title** — what the trip is. \"Four days in Marrakech\" "
                    "beats \"Morocco\".\n"
                    "- **Currency** — every cost you record uses this, so the total "
                    "adds up. Pick the one you will actually be spending.\n"
                    "- **Cover image** — optional, and you can add it later. It is "
                    "what people see in the feed and in a shared link.\n"
                    "- **Best time to visit** — the months this trip works, and "
                    "under **Why this time?** your reasons: weather, festivals, "
                    "crowds. Up to 4,000 characters, with bold, lists and "
                    "headings, as in the description. Tap a window under "
                    "**Windows** for **Exact days**: pick the day it starts and "
                    "the end fills in as the last day of its month, or pick the "
                    "end and the start fills in as the 1st — until you choose "
                    "that day yourself.\n"
                    "- **Recommended time to spend** — the least time the trip "
                    "needs, on the days and hours wheels. It is the "
                    "trip's length wherever one shows, as \"3d+\"; set every "
                    "wheel to zero to remove it.\n"
                    "- **Description** — written on the trip's page once it "
                    "exists: in edit mode, tap **Description**. Up to 10,000 "
                    "characters; readers see the first three lines and tap "
                    "**view more** for the rest."
                ),
            ),
            Block(
                anchor="add-stops",
                heading="Add your stops",
                kind=KIND_STEP,
                body=(
                    "Tap **+** inside the trip to add a stop. A stop holds:\n\n"
                    "- **Name and address** — what the place is called.\n"
                    "- **Location** — search for the place (OpenStreetMap first, "
                    "then Google Maps), pick a point on the map, or paste a Google "
                    "Maps link.\n"
                    "- **Place type** — food and drink, sleep, sights, nature, "
                    "shopping and so on. This is what draws the right icon on the "
                    "map and in the list.\n"
                    "- **Cost** — roughly what it costs per person. Leave it empty "
                    "or mark it free.\n"
                    "- **Time to spend** — how long to allow. This is what makes a "
                    "plan realistic rather than optimistic.\n"
                    "- **Notes** — anything you want to remember.\n\n"
                    "Add stops in the order you will visit them. To change the "
                    "order later, tap **Arrange stops** above them in edit mode."
                ),
            ),
            Block(
                anchor="connect-the-stops",
                heading="Record how you get between stops",
                kind=KIND_STEP,
                body=(
                    "Between two stops you can add a **transit segment**: how you "
                    "travel, how long it takes, and what it costs.\n\n"
                    "A segment can have more than one leg — a bus to the station, "
                    "then a train — and each leg can carry the line number and the "
                    "direction, which is exactly the detail you cannot remember on "
                    "the day."
                ),
            ),
            Block(
                anchor="add-warnings-and-tips",
                heading="Add warnings and tips",
                kind=KIND_STEP,
                body=(
                    "Any stop, and the trip as a whole, can carry short notes in "
                    "four flavours: **advice**, **caution**, **avoid** and **info**. "
                    "They render as coloured chips so they are hard to miss.\n\n"
                    "This is where \"buy tickets before you go\" and \"the north "
                    "entrance is closed\" belong — the things a plain itinerary "
                    "never tells you."
                ),
            ),
            Block(
                anchor="choose-who-sees-it",
                heading="Choose who can see it",
                kind=KIND_STEP,
                body=(
                    "New trips start as **only me**. When you are ready, open the "
                    "trip's settings and pick one of four levels — public, "
                    "followers, specific people, or only you.\n\n"
                    "See [how to share a trip without making it "
                    "public](/help/share-an-itinerary-privately) for what each "
                    "level means in practice."
                ),
            ),
        ),
    ),
    Article(
        slug="app-map",
        title="Ntripi's screens and icons, explained",
        summary=(
            "A guided tour of the five tabs, the itinerary screen and the icons "
            "you will meet along the way."
        ),
        category="getting-started",
        updated="2026-11-07",
        keywords=(
            "icons", "buttons", "menu", "navigation", "tabs", "where is",
            "what does this button do", "interface", "layout", "sidebar",
            "side bar", "tablet", "ipad",
        ),
        related=("getting-started", "app-settings"),
        cta="See it for yourself — open Ntripi.",
        intro=(
            "Ntripi has five tabs — along the bottom, or down the side on a wide "
            "screen — and very little chrome around them. Almost everything you "
            "can change lives either behind the gear "
            "on your profile or behind a long press on the thing itself. This "
            "page names each one."
        ),
        blocks=(
            Block(
                anchor="bottom-nav",
                heading="The five tabs",
                kind=KIND_DIAGRAM,
                body=(
                    "1. **Feed** — public trips from everyone, in **Top** and "
                    "**Recent** order.\n"
                    "2. **Search** — finds **people**, not trips. Search by "
                    "username. Public trips are discovered through the Feed "
                    "instead.\n"
                    "3. **Itineraries** — trips you own, and a second view for "
                    "trips other people invited you to edit.\n"
                    "4. **Saved** — trips you bookmarked, with a filter box.\n"
                    "5. **Profile** — your own profile; the tab shows your "
                    "profile photo once you add one. The gear opens every "
                    "setting; the bell beside it opens your notifications.\n\n"
                    "Tapping the tab you are already on returns you to the top of "
                    "it, which is the fastest way out of a deep screen.\n\n"
                    "On a wide screen — a tablet, or a browser window with room "
                    "on both sides of the page — the bar runs down the left side "
                    "instead, the same five tabs from top to bottom."
                ),
            ),
            Block(
                anchor="itinerary-screen",
                heading="Reading an itinerary",
                kind=KIND_DIAGRAM,
                body=(
                    "1. **The visibility pill** under the title — who can open "
                    "this trip. Tap it (as the owner) to change it.\n"
                    "2. **A second column** means these two stops are "
                    "alternatives to each other, not a sequence. See [how to plan "
                    "two options for the same day](/help/plan-alternative-options).\n"
                    "3. **A transport row** between two stops — how you get from "
                    "one to the next, and how long it takes.\n"
                    "4. **A coloured chip** on a stop is a note: advice, caution, "
                    "avoid or info.\n"
                    "5. **The rating row** — the average and how many people have "
                    "rated it. Averages appear once three people have."
                ),
            ),
            Block(
                anchor="icons",
                heading="Icons you will meet",
                body=(
                    "| Icon | What it does |\n"
                    "|---|---|\n"
                    "| **?** | Explains the field beside it, without leaving the screen |\n"
                    "| Bookmark | Saves the trip to your Saved tab |\n"
                    "| Pencil | Edit — shown only if you can edit this |\n"
                    "| Flag | Report this to us |\n"
                    "| Gear | Settings, on your own profile |\n"
                    "| Bell | Notifications, with a dot when something is new |\n\n"
                    "The **?** is worth knowing about: nearly every field in "
                    "every form has one, and it is faster than coming here."
                ),
            ),
            Block(
                anchor="long-press",
                heading="Long-press shortcuts",
                body=(
                    "Holding your finger on part of a trip you own jumps straight "
                    "to editing that part — the title, the cover, a stop, a note. "
                    "It saves walking back through the edit screen.\n\n"
                    "On somebody else's trip the same gesture offers to report or "
                    "block instead. The two never overlap, so you cannot report "
                    "your own trip by accident or edit someone else's."
                ),
            ),
        ),
    ),
    # ── Building a trip ─────────────────────────────────────────────────────
    Article(
        slug="plan-alternative-options",
        title="How to plan two options for the same day",
        summary=(
            "Put alternative places side by side in one trip, so a rainy day or a "
            "different budget does not need a second plan."
        ),
        category="building",
        schema=SCHEMA_HOWTO,
        updated="2026-11-15",
        keywords=(
            "parallel", "track", "tracks", "alternative", "alternatives",
            "options", "optional", "plan b", "backup", "branch", "column",
            "either or", "rainy day", "weather", "choice", "choices",
            "arrange", "rearrange", "reorder", "move a stop", "drag",
            "order by distance", "distance", "shortest route", "optimise", "optimize", "nearest", "sort stops",
            "starting point", "end point",
        ),
        related=("plan-a-trip-itinerary", "getting-started"),
        cta="Plan a trip with real alternatives, not a single fragile line.",
        intro=(
            "Most trip planners force one place per slot. Ntripi lets you stack "
            "**alternatives side by side**: two or three places that occupy the "
            "same point in the trip, so whoever is travelling picks on the day. "
            "Internally these columns are called **tracks**."
        ),
        blocks=(
            Block(
                anchor="what-a-track-is",
                heading="What a track is",
                body=(
                    "A **track** is a vertical column of stops that are "
                    "alternatives to each other. A trip with one track is an "
                    "ordinary straight-line itinerary. Add a second track at the "
                    "same point and you have two ways to spend that part of the "
                    "trip.\n\n"
                    "Tracks are useful whenever the answer is \"it depends\":\n\n"
                    "- **Weather** — an outdoor option and an indoor one.\n"
                    "- **Budget** — the expensive restaurant and the good cheap one.\n"
                    "- **Energy** — the long hike and the short walk.\n"
                    "- **Taste** — the museum for one half of the group and the "
                    "market for the other."
                ),
            ),
            Block(
                anchor="add-an-alternative",
                heading="Add an alternative",
                kind=KIND_STEP,
                body=(
                    "Open the trip and find the stop you want an alternative to. "
                    "Use the add control beside it and choose to place the new stop "
                    "in a **new track** rather than after the existing one.\n\n"
                    "The two stops now sit side by side. Neither is the \"real\" "
                    "one — they are equals, and anyone reading the trip sees both."
                ),
            ),
            Block(
                anchor="move-a-stop",
                heading="Move a stop to another track",
                kind=KIND_STEP,
                body=(
                    "A stop can change track after the fact, so you are not "
                    "committed by the order you happened to add things in. In edit "
                    "mode, tap **Arrange stops** (the four arrows) above the stops: "
                    "the trip turns into rows of stops, one row per track. Drag a "
                    "stop by its handle, or tap it and then tap where it goes:\n\n"
                    "- **onto another track** to make it one of that track's "
                    "alternatives;\n"
                    "- **between two tracks** to give it a track of its own there.\n\n"
                    "Nothing is saved until you tap **Save**. A track exists only "
                    "while it has at least one stop in it — move or delete the last "
                    "stop and the empty column disappears by itself, so there is "
                    "nothing to tidy up."
                ),
            ),
            Block(
                anchor="reorder",
                heading="Reorder tracks and alternatives",
                kind=KIND_STEP,
                body=(
                    "In the same arrange mode, drag a track's number to move the "
                    "whole track, alternatives and all, or drop a stop on another "
                    "stop of its own track to change which alternative comes first. "
                    "Every change waits for **Save**, so you can try an order and "
                    "back out with ✕. The first track in a trip is treated as the "
                    "starting point and the last as the destination, which is what "
                    "the map draws between."
                ),
            ),
            Block(
                anchor="order-by-distance",
                heading="Put the tracks in order by distance",
                kind=KIND_STEP,
                body=(
                    "With three or more tracks, arrange mode offers **Order by "
                    "distance**: an order in which each track is followed by the "
                    "nearest one, measured in a straight line between the stops' "
                    "saved locations. When it changes the answer, Ntripi asks "
                    "whether the first track should stay first, whether the last "
                    "one should stay last, and whether stops joined by transport "
                    "should stay together. If the first track has no saved "
                    "location, it stays first.\n\n"
                    "On a long trip, working out the order can take a moment, and "
                    "**Cancel** beside it stops it. "
                    "You see the suggested order before anything changes: how many "
                    "tracks move, and **was 4** beside each track that moved. "
                    "**Save** saves it; **Cancel** leaves the trip as it was.\n\n"
                    "Only stops placed with an OpenStreetMap search, a pin on the "
                    "map or typed coordinates have a saved location. A stop picked "
                    "from Google Maps, or saved as a Google Maps link, stays right "
                    "after the stop before it. The distance is a straight line, not "
                    "the road, so Ntripi shows no kilometres — only the order."
                ),
            ),
            Block(
                anchor="transport-warning",
                heading="Why inserting a track sometimes warns you",
                body=(
                    "Transport is recorded between two *neighbouring* tracks. If "
                    "you insert a new track between two that already have transport "
                    "connecting them, that connection no longer has anywhere to "
                    "live — the two tracks are no longer neighbours.\n\n"
                    "Ntripi asks before doing this rather than quietly dropping the "
                    "transport you entered. Confirm, and the affected connection is "
                    "removed; cancel, and nothing changes.\n\n"
                    "Arranging works the same way: if a move separates two tracks "
                    "that have transport between them, that transport is marked "
                    "while you arrange, and **Save** asks before removing it."
                ),
            ),
        ),
    ),
    Article(
        slug="add-places-to-an-itinerary",
        title="How to add places, costs and time to a trip plan",
        summary=(
            "Everything a stop can hold — what it is, where it is, what it costs "
            "and how long to allow."
        ),
        category="building",
        schema=SCHEMA_HOWTO,
        updated="2026-12-07",
        keywords=(
            "stop", "stops", "place", "places", "add", "budget", "price",
            "duration", "how long", "category", "restaurant", "hotel", "museum",
        ),
        related=("plan-a-trip-itinerary", "add-locations-from-google-maps",
                 "travel-notes-and-warnings"),
        cta="Start a trip and add your first stop.",
        intro=(
            "A stop is one place you will actually be. Beyond its name, the two "
            "fields that make a plan usable are **cost** and **time to spend** — "
            "they are what turn a list of places into something you can budget "
            "and fit into a day."
        ),
        blocks=(
            Block(
                anchor="add-a-stop",
                heading="Add a stop",
                kind=KIND_STEP,
                body=(
                    "Open the trip and tap **+**. Give the place a name — what you "
                    "would call it out loud, not its official title — and an "
                    "address if you have one.\n\n"
                    "Stops are added in visiting order. To put them in a different "
                    "order later, tap **Arrange stops** above them in edit mode."
                ),
            ),
            Block(
                anchor="place-type",
                heading="Choose a place type",
                kind=KIND_STEP,
                body=(
                    "The place type draws the right icon in the list, so a day "
                    "reads at a glance. There are eleven:\n\n"
                    "- **Eat & Drink** · **Sleep** · **Buy**\n"
                    "- **Learn & See** · **Sight** · **Entertainment**\n"
                    "- **Play & Watch** · **Nature** · **Heal & Bathe**\n"
                    "- **Pray** · **Transport**\n\n"
                    "It is optional. A stop with no type still works; it just "
                    "looks the same as every other untyped one."
                ),
            ),
            Block(
                anchor="cost",
                heading="Record what it costs",
                kind=KIND_STEP,
                body=(
                    "Enter the rough cost **per person**, in the trip's currency. "
                    "Approximate is fine — the point is the total at the end, not "
                    "an invoice.\n\n"
                    "If a place is free, mark it free rather than leaving the "
                    "field empty. Empty means \"I have not looked into it\", and "
                    "the difference matters to anyone reading your plan."
                ),
            ),
            Block(
                anchor="time-to-spend",
                heading="Record how long to allow",
                kind=KIND_STEP,
                body=(
                    "This is the field that stops a plan being a fantasy. Four "
                    "sights in an afternoon looks reasonable as a list and "
                    "impossible once each one carries ninety minutes.\n\n"
                    "Allow the time you would actually want there, not the "
                    "minimum it can be done in.\n\n"
                    "The stops' times add up to the trip's length, options for "
                    "the same time included. If you know better how long the "
                    "trip takes, set its own **Recommended time to spend** — "
                    "that shows instead, as \"3d+\"."
                ),
            ),
            Block(
                anchor="notes",
                heading="Add your own notes",
                body=(
                    "The notes field is free text — booking references, what to "
                    "order, which entrance to use, why you picked this place over "
                    "the one nearby.\n\n"
                    "For a warning that should be hard to miss rather than read "
                    "in passing, use an [advice or caution "
                    "note](/help/travel-notes-and-warnings) instead: those render "
                    "as coloured chips.\n\n"
                    "A note can't hold a link — no web address, e-mail address or "
                    "site name such as booking.com. Name the place in words "
                    "instead: the one link a stop takes is its Google Maps link, "
                    "in a field of its own."
                ),
            ),
        ),
    ),
    Article(
        slug="add-locations-from-google-maps",
        title="How to add a place from Google Maps",
        summary=(
            "Search OpenStreetMap, then Google Maps if it has nothing, or paste a "
            "Maps link. From Google, Ntripi keeps only the place's ID."
        ),
        category="building",
        schema=SCHEMA_HOWTO,
        updated="2026-12-07",
        keywords=(
            "google maps", "search", "find a place", "autocomplete", "place id",
            "link", "paste", "short link", "coordinates", "gps", "pin",
            "location", "map picker", "latitude", "longitude", "directions",
            "route", "navigate", "starting point", "not found",
        ),
        related=("add-places-to-an-itinerary", "permissions"),
        cta="Pin your first stop on the map.",
        intro=(
            "A stop gets its location three ways: search for it — OpenStreetMap "
            "first, then Google Maps when OpenStreetMap does not know the place — "
            "paste a Google Maps link, or drop the pin on Ntripi's own map. "
            "Searching is usually fastest, and you never leave the app to copy a "
            "link."
        ),
        blocks=(
            Block(
                anchor="search-google-maps",
                heading="Search OpenStreetMap, then Google Maps",
                kind=KIND_STEP,
                body=(
                    "In the stop's location, open the **Google Maps** tab, type the "
                    "place and press **Search**. Ntripi looks in OpenStreetMap "
                    "first. When OpenStreetMap finds nothing, Ntripi asks Google "
                    "Maps by itself; you can also tap **Search on Google Maps** "
                    "under OpenStreetMap's results. Google's suggestions then "
                    "follow your typing.\n\n"
                    "Pick a suggestion and the place appears on Google's map. To "
                    "choose another, tap the search field and the list comes back. "
                    "**Type the stop's name yourself**: from Google, Ntripi keeps "
                    "only its identifier for the place and the words you searched "
                    "— never Google's name or address."
                ),
            ),
            Block(
                anchor="paste-a-link",
                heading="Or paste a Google Maps link",
                kind=KIND_STEP,
                body=(
                    "Paste the URL in the link field under the search. Ntripi "
                    "keeps the link as you pasted it and does not open it, so type "
                    "the stop's name yourself.\n\n"
                    "A long link copied from your browser can appear on the trip's "
                    "map. A short share link (maps.app.goo.gl) cannot — it does "
                    "not say which place it is — so Ntripi suggests searching for "
                    "the place instead. Only links Google Maps itself makes are "
                    "accepted, such as the ones its Share button copies. A link to "
                    "anywhere else is refused rather than stored and quietly "
                    "ignored — and so is a Google address that would pass readers "
                    "on to another site.\n\n"
                    "The words in a link — what it searches for, a place's name — "
                    "show on the stop's map, so they are checked like the stop's own "
                    "text."
                ),
            ),
            Block(
                anchor="pick-on-the-map",
                heading="Or drop the pin yourself",
                kind=KIND_STEP,
                body=(
                    "Switch to coordinates and open the map picker. Pan and zoom to "
                    "the spot, and the pin in the centre is what gets saved.\n\n"
                    "This is the better option for a place with no Maps entry — a "
                    "viewpoint, a trailhead, a beach with no name."
                ),
            ),
            Block(
                anchor="locate-me",
                heading="Centring the map on where you are",
                kind=KIND_STEP,
                body=(
                    "The locate button centres the map on your current position, "
                    "which saves scrolling across a continent to find the town you "
                    "are standing in.\n\n"
                    "It asks for location permission the first time. **Refusing "
                    "does not block anything** — the map simply opens somewhere "
                    "else and you pan to where you want. See [what permissions "
                    "Ntripi asks for](/help/permissions)."
                ),
            ),
            Block(
                anchor="opening-in-maps",
                heading="Opening a stop, or the whole trip, in your maps app",
                body=(
                    "A stop with a location offers to open in whichever maps app "
                    "you have installed, so you can get directions on the day "
                    "without retyping anything. A place found on Google Maps, or "
                    "saved as a link, opens in Google Maps.\n\n"
                    "The directions arrow above the stops opens the whole trip in "
                    "Google Maps, the one maps app that takes several stops at once, "
                    "and asks where to start. **From my location** gives you "
                    "directions from where you are now, through the trip's stops — "
                    "Google Maps finds you itself, so Ntripi never asks for your "
                    "location. **From the first stop** shows just the trip, from its "
                    "first stop to its last. Where the trip has alternatives, the "
                    "route goes through the one on your screen. Google Maps takes up "
                    "to 10 stops from your location and 11 from the first stop; a "
                    "longer trip opens with its first stops and its last, and Ntripi "
                    "says so.\n\n"
                    "The **Map** view of a trip shows the same route on Google's "
                    "map, through the stops on your screen. A stop it cannot place "
                    "— a short link — is left out, and the map says how many. "
                    "Tapping the map opens the trip in Google Maps just as the "
                    "arrow does; a map of a single place opens that place."
                ),
            ),
            Block(
                anchor="place-not-found",
                heading="When Google can't find a place any more",
                body=(
                    "Google sometimes retires a place — it closed, moved or was "
                    "merged with another. Ntripi checks each Google place about "
                    "once a year. When one is gone, whoever edits the trip sees it "
                    "on the stop, with **Search again** and the old search words "
                    "ready; readers can still search Google Maps for those words."
                ),
            ),
        ),
    ),
    Article(
        slug="plan-transport-between-stops",
        title="How to plan transport between stops",
        summary=(
            "Record how you get from one place to the next — the mode, the time, "
            "the cost and the line number you will not remember."
        ),
        category="building",
        schema=SCHEMA_HOWTO,
        updated="2026-10-10",
        keywords=(
            "transport", "transit", "bus", "train", "metro", "taxi", "walk",
            "drive", "flight", "connection", "leg", "segment", "how to get there",
            "thoughts", "tips",
        ),
        related=("add-places-to-an-itinerary", "plan-alternative-options"),
        cta="Map out a journey, connections and all.",
        intro=(
            "Between any two stops you can record a **transit segment**: how you "
            "travel, how long it takes and what it costs. A segment can have "
            "several legs, so a bus-then-train journey stays one connection rather "
            "than two unexplained gaps."
        ),
        blocks=(
            Block(
                anchor="add-a-segment",
                heading="Add a connection",
                kind=KIND_STEP,
                body=(
                    "Between two stops, use the add-transport control. Choose the "
                    "mode — walking, cycling, bus, train, metro, taxi, car, ferry, "
                    "flight — and give it a duration.\n\n"
                    "Cost is per person, in the trip's currency, and adds into the "
                    "trip total alongside the stops."
                ),
            ),
            Block(
                anchor="multiple-legs",
                heading="Add more than one leg",
                kind=KIND_STEP,
                body=(
                    "A journey rarely uses one vehicle. Add a leg for each part — "
                    "the walk to the stop, the bus, the change, the train — and "
                    "each keeps its own mode and duration.\n\n"
                    "The connection then shows the true door-to-door time, which "
                    "is the number that decides whether the afternoon works."
                ),
            ),
            Block(
                anchor="line-and-direction",
                heading="Record the line and the direction",
                kind=KIND_STEP,
                body=(
                    "Each leg can carry a line — `M4`, `Bus 12`, `RER B` — and a "
                    "direction, which is the terminus shown on the front of the "
                    "vehicle.\n\n"
                    "The direction is the detail that matters on the day. Knowing "
                    "you want the M4 is no help on a platform with trains going "
                    "both ways."
                ),
            ),
            Block(
                anchor="leg-thoughts",
                heading="Add your thoughts on a leg",
                kind=KIND_STEP,
                body=(
                    "Each leg has a **Thoughts** field for what you would tell a "
                    "friend making the same journey — which car to board for the "
                    "exit, where to buy the ticket, a fare that caught you out.\n\n"
                    "Readers see them under the leg: between the stops on the trip, "
                    "and on the pages of the two stops it joins. You see them there "
                    "while you edit, too. Long ones fold to two lines with **view "
                    "more**."
                ),
            ),
            Block(
                anchor="orphaned-connections",
                heading="Why inserting a stop can warn you",
                body=(
                    "A connection lives *between two neighbours*. If you insert a "
                    "new column between two that already have one, that connection "
                    "no longer has anywhere to sit.\n\n"
                    "Ntripi asks before doing this rather than quietly discarding "
                    "what you entered. Confirm and the affected connection is "
                    "removed; cancel and nothing changes."
                ),
            ),
        ),
    ),
    Article(
        slug="travel-notes-and-warnings",
        title="How to add travel warnings and tips to a trip",
        summary=(
            "Four kinds of note — advice, caution, avoid and info — that render as "
            "coloured chips so nobody scrolls past them."
        ),
        category="building",
        schema=SCHEMA_HOWTO,
        updated="2026-12-04",
        keywords=(
            "note", "notes", "warning", "warnings", "tip", "tips", "advice",
            "caution", "avoid", "info", "annotation", "safety", "scam",
        ),
        related=(
            "add-places-to-an-itinerary", "plan-a-trip-itinerary",
            "read-trips-in-another-language",
        ),
        cta="Write down what you wish someone had told you.",
        intro=(
            "The things that go wrong on a trip are rarely in the guidebook. "
            "Ntripi has four note types — **advice**, **caution**, **avoid** and "
            "**info** — that attach to a single stop or to the whole trip and draw "
            "as coloured chips, so a reader meets them rather than finds them."
        ),
        blocks=(
            Block(
                anchor="the-four-types",
                heading="What each type is for",
                body=(
                    "- **Advice** — do this, and it will go better. \"Buy the "
                    "ticket online, the queue is an hour.\"\n"
                    "- **Caution** — this is fine, but be careful. \"Busy at night; "
                    "keep your bag in front.\"\n"
                    "- **Avoid** — don't. \"The taxi rank outside overcharges; walk "
                    "two streets and hail one.\"\n"
                    "- **Info** — worth knowing, no action needed. \"Closed on "
                    "Tuesdays.\"\n\n"
                    "The type only changes the colour and the label, so pick the "
                    "one a stranger would read the way you meant it."
                ),
            ),
            Block(
                anchor="add-to-a-stop",
                heading="Add a note to one stop",
                kind=KIND_STEP,
                body=(
                    "Open the stop and add a note there. It belongs to that place "
                    "and travels with it if you reorder the trip.\n\n"
                    "This is where anything about a specific entrance, queue, "
                    "opening time or local hazard belongs."
                ),
            ),
            Block(
                anchor="add-to-the-trip",
                heading="Add a note to the whole trip",
                kind=KIND_STEP,
                body=(
                    "From the itinerary itself, a note applies to the trip as a "
                    "whole — visa requirements, the season, which SIM card works, "
                    "what to pack.\n\n"
                    "Trip-level notes are shown near the top, before the stops, "
                    "because they usually need reading before anyone plans a day.\n\n"
                    "A long trip-wide note shows its first line — tap it to read "
                    "it all; tap it again, or anywhere else, to fold it."
                ),
            ),
            Block(
                anchor="notes-vs-notes",
                heading="Notes versus the notes field",
                body=(
                    "Every stop also has a plain **notes** field. Use that for your "
                    "own reminders — a booking reference, what to order.\n\n"
                    "Use a coloured note for anything a reader needs to *act* on. "
                    "The difference is whether it should be easy to skim past.\n\n"
                    "Readers whose app is set to another language can translate both "
                    "with **See translation**."
                ),
            ),
        ),
    ),
    Article(
        slug="trip-cover-photos",
        title="How to add a cover photo to your trip",
        summary=(
            "Pick a cover image, crop it, and know what gets refused before you "
            "upload."
        ),
        category="building",
        updated="2026-11-07",
        keywords=(
            "cover", "photo", "image", "picture", "upload", "crop", "banner",
            "thumbnail", "rejected", "too small", "not allowed", "heic", "avif",
            "format", "full screen", "zoom", "enlarge",
        ),
        related=("plan-a-trip-itinerary", "share-a-trip-link"),
        cta="Give your trip a face.",
        intro=(
            "The cover is what people see in the feed and in a shared link, so it "
            "does more work than any other single field. Only the trip's **owner** "
            "can set it — someone invited to edit can change the content but not "
            "the trip's public face."
        ),
        blocks=(
            Block(
                anchor="add-a-cover",
                heading="Add or change the cover",
                body=(
                    "Open the trip's edit screen and tap the cover area. Your "
                    "photo library opens; pick an image and crop it to the frame.\n\n"
                    "The crop is wide, because that is the shape a link preview "
                    "uses. A tall photo will lose its top and bottom, so choose one "
                    "whose subject sits in the middle."
                ),
            ),
            Block(
                anchor="see-the-whole-cover",
                heading="See the whole cover",
                body=(
                    "On a trip's page the cover is trimmed to fit the space above "
                    "the title. Tap it to see all of it, full screen: pinch or "
                    "double-tap to zoom, and tap ✕ to close. Anyone who can open "
                    "the trip can do this, as with a profile's photo."
                ),
            ),
            Block(
                anchor="what-gets-refused",
                heading="What gets refused, and why",
                body=(
                    "An image can be refused for three reasons:\n\n"
                    "- **Too small.** Anything under 600 pixels on its shortest "
                    "side will look soft on a modern screen.\n"
                    "- **An unsupported format.** JPEG, PNG, WebP and AVIF work "
                    "everywhere, as do GIF and BMP. A picture in any other format — "
                    "a HEIC photo in a web browser, for example — is turned away as "
                    "soon as you pick it, with a message naming its format; save it "
                    "as a JPEG and pick it again. On a phone, HEIC photos are "
                    "converted for you.\n"
                    "- **Content.** Uploads are checked automatically against the "
                    "[community guidelines](/guidelines) before they are stored. A "
                    "picture that plainly breaks them is refused as soon as you "
                    "pick it, on a phone or on the web; the rest are checked when "
                    "you save.\n\n"
                    "A photo refused when you save stops the whole save: nothing "
                    "from it is kept — not your other changes, and not a trip you "
                    "were creating. The screen stays as you left it, so choose "
                    "another photo, or remove it, and save again.\n\n"
                    "If you believe a refusal was wrong, [tell us](/help/contact)."
                ),
            ),
            Block(
                anchor="what-we-strip",
                heading="What Ntripi removes from your photo",
                body=(
                    "Every uploaded image has its **EXIF metadata stripped** before "
                    "it is stored. That is the block of hidden data a camera "
                    "attaches — most importantly the **GPS coordinates of where the "
                    "photo was taken**, along with the device model and timestamp.\n\n"
                    "This happens whether or not the trip is public, and it cannot "
                    "be switched off. A photo of your street should not publish "
                    "your street."
                ),
            ),
            Block(
                anchor="no-cover",
                heading="If you don't add one",
                body=(
                    "A trip with no cover gets a generated placeholder drawn from "
                    "its route, so it never looks broken.\n\n"
                    "It is worth adding a real one before sharing publicly, though "
                    "— in a feed of photographs, the placeholder is the one people "
                    "scroll past."
                ),
            ),
        ),
    ),
    Article(
        slug="plan-a-trip-with-friends",
        title="How to plan a trip together with other people",
        summary=(
            "Invite people to edit a trip, and understand why only one of you can "
            "be typing at a time."
        ),
        category="building",
        schema=SCHEMA_HOWTO,
        updated="2026-10-15",
        keywords=(
            "collaborate", "collaboration", "together", "shared", "editor",
            "editors", "invite", "group", "friends", "family", "co-edit",
            "someone else is editing", "lock",
        ),
        related=("share-an-itinerary-privately", "plan-alternative-options",
                 "troubleshooting"),
        cta="Plan your next trip with the people going on it.",
        intro=(
            "A trip has one owner and any number of **editors**. An editor can "
            "change the content — stops, transport, notes, the title — but not who "
            "can see it, the cover, or the editor list. Only one person edits at a "
            "time, so nobody's work is overwritten."
        ),
        blocks=(
            Block(
                anchor="invite-an-editor",
                heading="Invite someone to edit",
                kind=KIND_STEP,
                body=(
                    "Open the trip's edit screen and find the editors list. Add "
                    "them by username. They get a notification naming the trip, "
                    "which is what lets them find it — a private trip is in no feed "
                    "and no search.\n\n"
                    "Only the **owner** can add or remove editors. An editor cannot "
                    "recruit more: the invitation is your trust decision and does "
                    "not carry the power to hand it on."
                ),
            ),
            Block(
                anchor="cannot-see-it",
                heading="If they can't see the trip yet",
                kind=KIND_STEP,
                body=(
                    "Editing requires being able to see it first. If you invite "
                    "someone who cannot, Ntripi asks whether to give them access "
                    "too, rather than failing.\n\n"
                    "Saying yes adds them to that trip's allowlist and nothing "
                    "else. It never widens the trip's visibility — turning "
                    "\"followers\" into \"specific people\" would silently cut off "
                    "everyone else, so that stays a decision you make deliberately.\n\n"
                    "If the trip is set to followers or to only you, an allowlist "
                    "cannot help, so Ntripi offers **Change visibility** instead, "
                    "which opens the setting for who can see the trip. Choose there, "
                    "save, and invite them again."
                ),
            ),
            Block(
                anchor="one-at-a-time",
                heading="Why only one person can edit at a time",
                body=(
                    "When you open a trip for editing you hold it. Anyone else sees "
                    "**\"someone else is editing\"** and can read but not save.\n\n"
                    "The alternative is two people typing into the same stop and "
                    "one of them losing everything without being told. Holding it "
                    "is brief — it is released when you leave, and it lapses on its "
                    "own if you get distracted.\n\n"
                    "A change still saving when you tap ✓ is finished first: Ntripi "
                    "says it is saving and lets go of the trip once the change has "
                    "landed. If it fails you stay in edit mode, with the reason.\n\n"
                    "If Ntripi closes while you are editing — you swipe it away, "
                    "reload the page, or your phone closes it — the next time you "
                    "open that trip, Ntripi lets go of it first instead of telling "
                    "you that you are editing it on another device."
                ),
            ),
            Block(
                anchor="taking-over",
                heading="Taking over from someone",
                kind=KIND_STEP,
                body=(
                    "If the trip has been idle for a while, anyone who can edit may "
                    "take it. As the owner you can always take it back — including "
                    "from your own other device, which is the usual reason it is "
                    "stuck.\n\n"
                    "Taking over is always a deliberate second step, never "
                    "automatic.\n\n"
                    "You can also take over from a stop's own page. Tap the pencil "
                    "there: if someone else has the trip, Ntripi says who, and offers "
                    "**Take over** whenever you are allowed to. Editing a stop from its "
                    "page starts editing the whole trip, so you come back to the trip "
                    "still editing it."
                ),
            ),
            Block(
                anchor="losing-the-lock",
                heading="If someone takes it while you're typing",
                body=(
                    "A banner appears and Save stops working. **Nothing you typed "
                    "is lost** — every field stays exactly as you left it, and you "
                    "can still select and copy from them.\n\n"
                    "Take the trip back and save, or copy your text out and paste "
                    "it in when the other person is done. Ntripi will not close the "
                    "screen or clear a field on you, because at that moment your "
                    "unsaved text is the only copy of it."
                ),
            ),
            Block(
                anchor="finding-shared-trips",
                heading="Finding a trip someone shared with you",
                body=(
                    "The **Itineraries** tab has a second view for trips you were "
                    "invited to edit. That is the durable way back to one — the "
                    "notification that announced it is eventually cleared away, and "
                    "a private trip appears in no feed and no search."
                ),
            ),
        ),
    ),
    # ── Sharing and visibility ──────────────────────────────────────────────
    Article(
        slug="share-an-itinerary-privately",
        title="How to share a travel itinerary without making it public",
        summary=(
            "Four visibility levels decide who can open a trip — from everyone on "
            "the internet down to a named handful of people."
        ),
        category="sharing",
        schema=SCHEMA_FAQ,
        updated="2026-11-08",
        keywords=(
            "private", "privately", "visibility", "who can see", "public",
            "followers", "restricted", "only me", "hide", "hidden", "secret",
            "share link", "permissions", "friends only", "invite",
            "can't open",
            "not available",
        ),
        related=("plan-a-trip-itinerary", "plan-alternative-options"),
        cta="Plan a trip and share it with exactly the people you mean to.",
        intro=(
            "Every trip has one of four visibility levels, and you can change it "
            "at any time. New trips start at **only me**. To share with a specific "
            "group without publishing, use **specific people** and add them by "
            "username."
        ),
        blocks=(
            Block(
                anchor="the-four-levels",
                heading="What are the four visibility levels?",
                kind=KIND_FAQ,
                body=(
                    "- **Public** — anyone can open it, including people who are "
                    "not signed in. It can appear in the feed and be found by "
                    "search engines through its share link.\n"
                    "- **Followers** — everyone who follows you. If your account is "
                    "private, that means only followers you have accepted.\n"
                    "- **Specific people** — only the usernames you add. Nobody "
                    "else, however they got the link.\n"
                    "- **Only me** — nobody but you and anyone you have made an "
                    "editor."
                ),
            ),
            Block(
                anchor="share-with-a-few-people",
                heading="How do I share with just a few people?",
                kind=KIND_FAQ,
                body=(
                    "Set the trip to **specific people** and add them by username. "
                    "Then send them the trip's share link.\n\n"
                    "The link is not a secret password — it is the address of the "
                    "trip. Access is checked against your list every time someone "
                    "opens it, so forwarding the link to someone who is not on the "
                    "list gets them nothing."
                ),
            ),
            Block(
                anchor="what-others-see",
                heading="What does someone without access see?",
                kind=KIND_FAQ,
                body=(
                    "- **On the web** — a trip shared with **followers** or "
                    "**specific people** shows a page that says it is private, "
                    "without its title, cover photo or owner. A trip set to "
                    "**only me**, a deleted trip, or a link that leads nowhere "
                    "shows a page that says the trip is not available, so the "
                    "link does not even reveal that the trip exists.\n"
                    "- **In the app** — a trip they may not open says they can't "
                    "open it; a deleted trip or a broken link says it is not "
                    "available. Neither says why.\n\n"
                    "In the app, a profile you have been blocked by looks like one "
                    "that does not exist."
                ),
            ),
            Block(
                anchor="change-later",
                heading="Can I change the visibility later?",
                kind=KIND_FAQ,
                body=(
                    "Yes, at any time, in both directions. Changing to a narrower "
                    "level takes effect immediately — anyone who no longer qualifies "
                    "stops being able to open it.\n\n"
                    "Only the trip's owner can change visibility. Someone you have "
                    "invited to edit can change the content, but not who sees it."
                ),
            ),
            Block(
                anchor="link-previews",
                heading="What shows up when I paste the link somewhere?",
                kind=KIND_FAQ,
                body=(
                    "A public trip generates a preview card with its cover image, "
                    "title, rating and the start of its description.\n\n"
                    "A trip that is not public generates only a plain card that "
                    "says it is a private trip on Ntripi — no title, cover photo or "
                    "owner. Anything more would show the trip to everyone in the "
                    "chat, including people who cannot open it."
                ),
            ),
        ),
    ),
    Article(
        slug="share-a-trip-link",
        title="How to share your trip as a link",
        summary=(
            "Send a trip with a link — it opens in the app if they have it, and "
            "as a preview with a way in if they don't."
        ),
        category="sharing",
        updated="2026-10-26",
        keywords=(
            "share", "link", "url", "send", "whatsapp", "preview", "copy",
            "publish", "public",
            "open in app",
            "copy link", "paste",
            "app link",
            "browser",
            "sign in", "account", "see the full trip",
        ),
        related=("share-an-itinerary-privately", "trip-cover-photos"),
        cta="Build something worth sending.",
        intro=(
            "Every trip has a web address. Sharing is just sending it — the link "
            "is the trip's location, not a password, and access is re-checked "
            "against your [visibility "
            "setting](/help/share-an-itinerary-privately) every time anyone opens "
            "it."
        ),
        blocks=(
            Block(
                anchor="get-the-link",
                heading="Get the link",
                body=(
                    "Open the trip and use the share action. Your device's share "
                    "popup appears, so the link can go to any app — messages, email, "
                    "notes — with the trip's name, number of stops and length above "
                    "it. **Copy link**, in that same popup, copies the link alone, "
                    "ready to paste anywhere.\n\n"
                    "On the web, the share action offers **Copy link** and **Share "
                    "via…** — or, in a browser with no share popup, copies the link "
                    "straight away.\n\n"
                    "If the person you send it to has Ntripi, the link opens the "
                    "trip in the app — after they sign in, if they are signed out. "
                    "If they don't, it opens a preview of the trip in their "
                    "browser, with one way in: **See the full trip**, which signs "
                    "them in — or creates a free account — and opens it."
                ),
            ),
            Block(
                anchor="what-the-preview-shows",
                heading="What the preview card shows",
                body=(
                    "A **public** trip generates a preview card in most chat apps: "
                    "the cover image, the title, and — when the trip has them — its "
                    "rating and the start of its description.\n\n"
                    "A trip that is **not** public generates only a plain card that "
                    "says it is a private trip on Ntripi — no title, cover photo or "
                    "owner. That is deliberate — the card is seen by everyone in the "
                    "group chat, including people who cannot open it."
                ),
            ),
            Block(
                anchor="what-they-see",
                heading="What the reader gets",
                body=(
                    "Without an account, the preview: the trip's title, cover "
                    "photo, rating and description. That is all anyone gets "
                    "without signing in — a person, a search engine or a chat app "
                    "alike — so your name, the stops, the transport, the costs, "
                    "your notes and the reviews stay inside Ntripi.\n\n"
                    "Everything else is one free sign-in away: **See the full "
                    "trip** opens it on the web, or in the app where it is "
                    "installed. Saving it, rating it or copying stops from it "
                    "needs the account too.\n\n"
                    "A link to a profile works the same way: without an account "
                    "it shows the name, the @username and the profile photo."
                ),
            ),
            Block(
                anchor="opens-in-browser",
                heading="If a link opens in the browser instead of the app",
                body=(
                    "A link opens the app only on a phone where Ntripi is "
                    "installed, and only when it is tapped — in a message, an email "
                    "or a note. Typed or pasted into the address bar, or opened "
                    "inside another app's built-in browser, it opens the trip's "
                    "page in the browser instead.\n\n"
                    "On Android, when Chrome says the app is installed, that page "
                    "puts **Open in Ntripi** first. On an iPhone the page offers "
                    "it as well, and says so if the app did not open. And if you "
                    "are signed in to Ntripi in that browser, you skip the page and "
                    "land on the trip on the web.\n\n"
                    "On an iPhone, tapping **ntripi.app** at the top right of the "
                    "app sends links to Safari from then on — press and hold a link "
                    "and choose to open it in Ntripi to switch back.\n\n"
                    "If you are signed out, the app asks you to sign in first, then "
                    "opens the trip."
                ),
            ),
            Block(
                anchor="unsharing",
                heading="Taking it back",
                body=(
                    "Change the trip's visibility and the link stops working for "
                    "anyone who no longer qualifies, immediately. There is no need "
                    "to chase the message you sent.\n\n"
                    "What you cannot undo is a screenshot, so treat publishing as "
                    "publishing."
                ),
            ),
        ),
    ),
    # ── Community ───────────────────────────────────────────────────────────
    Article(
        slug="follow-and-private-accounts",
        title="Followers, follow requests and private accounts",
        summary=(
            "How following works, what a private account hides, how to approve or "
            "refuse a request, and how to remove a follower."
        ),
        category="community",
        schema=SCHEMA_FAQ,
        updated="2026-12-14",
        keywords=(
            "follow", "follower", "followers", "following", "request", "private",
            "public account", "approve", "accept", "unfollow", "block",
            "remove follower", "remove followers", "remove", "photo",
            "profile picture",
        ),
        related=("share-an-itinerary-privately", "report-and-block"),
        cta="Find the people whose trips you want to steal.",
        intro=(
            "Following someone puts their public trips in front of you and lets "
            "them share trips with followers. If your account is **private**, a "
            "follow becomes a **request** you approve or refuse."
        ),
        blocks=(
            Block(
                anchor="how-to-follow",
                heading="How do I follow someone?",
                kind=KIND_FAQ,
                body=(
                    "Find them in the **Search** tab — it searches usernames — and "
                    "use Follow on their profile. A tap on someone's **photo** opens "
                    "their profile too: on a trip, in a notification, beside a "
                    "follow request.\n\n"
                    "If their account is public you are following straight away. If "
                    "it is private the button becomes **Requested** until they "
                    "decide."
                ),
            ),
            Block(
                anchor="what-private-hides",
                heading="What does a private account hide?",
                kind=KIND_FAQ,
                body=(
                    "Trips set to **followers** become visible only to followers "
                    "you have actually accepted, rather than anyone who tapped "
                    "Follow.\n\n"
                    "Trips you set to **public** stay public — private is about who "
                    "counts as a follower, not a blanket lock. If you want "
                    "everything hidden, set the trips themselves to [only me or "
                    "specific people](/help/share-an-itinerary-privately)."
                ),
            ),
            Block(
                anchor="handling-requests",
                heading="Where do I approve requests?",
                kind=KIND_FAQ,
                body=(
                    "A banner on your profile shows the count, and **Settings ▸ "
                    "Follow requests** lists them. Tap someone's photo to look at "
                    "their profile before you decide, then accept or refuse each "
                    "one.\n\n"
                    "Refusing does not tell them. They simply stop being requested "
                    "and can ask again."
                ),
            ),
            Block(
                anchor="remove-a-follower",
                heading="How do I remove a follower?",
                kind=KIND_FAQ,
                body=(
                    "Open **Followers** from your profile and tap **Remove** beside "
                    "them — or open their profile and choose **Remove follower** "
                    "from the **⋯** menu.\n\n"
                    "They are not told. They lose access to trips you share with "
                    "followers. If your account is private they would need to send "
                    "a new request to follow you again; if it is public they can "
                    "follow you again straight away, so [block "
                    "them](/help/report-and-block) if you want that to stop."
                ),
            ),
            Block(
                anchor="going-public",
                heading="What happens if I switch from private to public?",
                kind=KIND_FAQ,
                body=(
                    "Every pending request is accepted automatically. Leaving "
                    "people queued behind a gate you have just removed would be a "
                    "queue nobody was ever going to look at again.\n\n"
                    "Going the other way, from public to private, does not remove "
                    "your existing followers."
                ),
            ),
            Block(
                anchor="unfollow-vs-block",
                heading="What's the difference between unfollowing and blocking?",
                kind=KIND_FAQ,
                body=(
                    "**Unfollowing** takes away what following gave you: the trips "
                    "they share with followers. Tap **Following** on their profile, "
                    "or beside them in your **Following** list. They can still see "
                    "whatever they could see before.\n\n"
                    "**Blocking** cuts visibility in both directions, and the "
                    "blocked person is not told. See [reporting and "
                    "blocking](/help/report-and-block)."
                ),
            ),
        ),
    ),
    Article(
        slug="rate-a-trip",
        title="How trip ratings work: safety, accessibility, crowds and more",
        summary=(
            "One overall score plus five optional dimensions, and why averages only "
            "appear once three people have rated."
        ),
        category="community",
        schema=SCHEMA_FAQ,
        updated="2026-12-04",
        keywords=(
            "rating", "ratings", "rate", "review", "reviews", "stars", "score",
            "safety", "accessibility", "family friendly", "crowded", "crowdedness",
        ),
        related=(
            "save-trips-and-find-new-ones", "report-and-block",
            "read-trips-in-another-language",
        ),
        cta="Rate a trip you have actually done.",
        intro=(
            "A rating is one required **overall** score out of five, and up to five "
            "optional dimensions: safety, experience, accessibility, "
            "family-friendliness and crowdedness. You can leave a written note "
            "alongside it."
        ),
        blocks=(
            Block(
                anchor="the-dimensions",
                heading="What do the five dimensions mean?",
                kind=KIND_FAQ,
                body=(
                    "- **Safety** — how safe it felt.\n"
                    "- **Experience** — how good it actually was.\n"
                    "- **Accessibility** — how well it works with limited mobility, "
                    "a pushchair, or heavy luggage.\n"
                    "- **Family-friendly** — how well it works with children.\n"
                    "- **Crowdedness** — how pleasantly uncrowded it was.\n\n"
                    "Every dimension is **higher is better**, crowdedness included: "
                    "five means pleasantly quiet, one means overrun. They are all "
                    "optional — rate only what you can speak to."
                ),
            ),
            Block(
                anchor="three-ratings",
                heading="Why don't I see an average?",
                kind=KIND_FAQ,
                body=(
                    "A dimension shows its average only once **three** people have "
                    "rated it.\n\n"
                    "One person's opinion presented as an average reads as a fact "
                    "about the place rather than a view of it, and two is not much "
                    "better. Below three you see the individual ratings instead."
                ),
            ),
            Block(
                anchor="who-can-rate",
                heading="Who can rate a trip?",
                kind=KIND_FAQ,
                body=(
                    "Anyone who can see it and has a verified email address, except "
                    "its owner. You can update your own rating at any time — "
                    "rating again replaces it rather than adding a second.\n\n"
                    "The email requirement is what keeps throwaway accounts out of "
                    "the scores."
                ),
            ),
            Block(
                anchor="written-notes",
                heading="Can I write a review, not just a score?",
                kind=KIND_FAQ,
                body=(
                    "Yes — the rating dialog has a note field, and it is the part "
                    "other travellers actually read. A score says how it went; the "
                    "note says why.\n\n"
                    "Notes are subject to the [community "
                    "guidelines](/guidelines) like anything else published.\n\n"
                    "A review written in another language has **See translation** "
                    "under it.\n\n"
                    "A long review shows its first line — tap it to read the rest "
                    "(you can select and copy it); tap anywhere else to fold it."
                ),
            ),
            Block(
                anchor="disagreeing",
                heading="Someone rated my trip unfairly",
                kind=KIND_FAQ,
                body=(
                    "You cannot remove a rating of your own trip, and that is the "
                    "point — a score the author can delete is worth nothing to the "
                    "next reader.\n\n"
                    "If a rating breaks the guidelines rather than merely "
                    "disagreeing with you, [report it](/help/report-and-block) and "
                    "a person will look."
                ),
            ),
        ),
    ),
    Article(
        slug="save-trips-and-find-new-ones",
        title="How to save trips and discover new ones",
        summary=(
            "Bookmark anything worth keeping, and understand the difference between "
            "the Top and Recent feeds."
        ),
        category="community",
        schema=SCHEMA_FAQ,
        updated="2026-12-14",
        keywords=(
            "save", "saved", "bookmark", "favourite", "favorite", "feed",
            "discover", "explore", "top", "recent", "trending", "browse",
            "top rated", "default",
        ),
        related=(
            "rate-a-trip", "share-an-itinerary-privately",
            "read-trips-in-another-language",
        ),
        cta="Find a trip worth stealing.",
        intro=(
            "The **Feed** tab shows public trips from everyone. Anything worth "
            "keeping gets bookmarked into the **Saved** tab, which is yours alone — "
            "nobody is told that you saved their trip."
        ),
        blocks=(
            Block(
                anchor="saving",
                heading="How do I save a trip?",
                kind=KIND_FAQ,
                body=(
                    "Tap the bookmark on any trip you can see. It appears in your "
                    "**Saved** tab, which has its own filter box once the list "
                    "grows.\n\n"
                    "The bookmark is not shown on your own trips — saving something "
                    "you wrote would do nothing."
                ),
            ),
            Block(
                anchor="saved-changes",
                heading="What if a saved trip changes or disappears?",
                kind=KIND_FAQ,
                body=(
                    "You always see the current version, not the one you saved.\n\n"
                    "If the author narrows its visibility or deletes it, it leaves "
                    "your Saved tab. A bookmark is a pointer, not a copy — the "
                    "author keeps control of their own work."
                ),
            ),
            Block(
                anchor="top-vs-recent",
                heading="What's the difference between Top and Recent?",
                kind=KIND_FAQ,
                body=(
                    "The **Feed** opens on **Top**: public trips sorted by rating, "
                    "and a trip needs a few ratings before it can appear there at "
                    "all. **Recent**, right beside it, is everything public, newest "
                    "first.\n\n"
                    "Recent is where you find new work; Top is where you find work "
                    "other people have vouched for. If Top is empty, not enough "
                    "trips have been rated yet — switch to Recent."
                ),
            ),
            Block(
                anchor="not-in-top",
                heading="Why isn't my trip in Top?",
                kind=KIND_FAQ,
                body=(
                    "It needs to be public, and it needs enough ratings. A trip with "
                    "one glowing score is not evidence of anything, so the Top feed "
                    "waits for a few.\n\n"
                    "Share it with a [link](/help/share-a-trip-link) to the people "
                    "who have been there — that is what gets the first ratings in."
                ),
            ),
            Block(
                anchor="finding-people",
                heading="How do I find a particular person?",
                kind=KIND_FAQ,
                body=(
                    "The **Search** tab searches usernames, not trips. Trips are "
                    "found through the feed, through a link someone sent you, or "
                    "through a profile once you have found the person.\n\n"
                    "A private trip is in no feed and no search by design; the only "
                    "way to it is an invitation or a link from someone who can see "
                    "it."
                ),
            ),
            Block(
                anchor="translated-titles",
                heading="Why is a trip's title in my language?",
                kind=KIND_FAQ,
                body=(
                    "Titles of public trips are translated ahead of time into each app "
                    "language. A small translate icon beside a title marks a "
                    "translation, and tapping it shows the original — see [reading a "
                    "trip in another "
                    "language](/help/read-trips-in-another-language#feed-titles)."
                ),
            ),
        ),
    ),
    Article(
        slug="read-trips-in-another-language",
        title="How to read a trip written in another language",
        summary=(
            "Translate trips, stop notes and reviews into your app language with one "
            "tap, and switch back to the original whenever you like."
        ),
        category="community",
        schema=SCHEMA_FAQ,
        updated="2026-11-09",
        keywords=(
            "translate", "translator", "translation", "foreign language",
            "other language", "machine translation", "auto translate", "multilingual",
            "original text",
        ),
        related=(
            "app-settings", "save-trips-and-find-new-ones", "rate-a-trip",
            "your-data-and-privacy",
        ),
        cta="Read the trip, whatever language it was written in.",
        intro=(
            "Tap **See translation** under a trip's description, on a stop, or under a "
            "review, and the text switches to the language your app is set to. **See "
            "original** switches it back. Titles in the feed may already be translated "
            "for you; the small translate icon beside them shows which version you are "
            "reading."
        ),
        blocks=(
            Block(
                anchor="see-translation",
                heading="How do I translate something?",
                kind=KIND_FAQ,
                body=(
                    "Look for **See translation**:\n\n"
                    "- on a trip, under its description — the title, the description, "
                    "the best time to visit, the trip-wide notes and the thoughts on "
                    "its transport are translated together;\n"
                    "- on a stop, under its time and cost — its notes, its coloured "
                    "notes and the thoughts on the transport to and from it "
                    "together;\n"
                    "- under each review on the Ratings page.\n\n"
                    "The translation replaces the text and is marked **Automatically "
                    "translated**. Tap **See original** to go back; switching again is "
                    "instant, because the translation is kept. A long description or "
                    "best-time note stays as you left it — folded, or opened with "
                    "**view more** — when it switches."
                ),
            ),
            Block(
                anchor="which-language",
                heading="Which language does it translate into?",
                kind=KIND_FAQ,
                body=(
                    "Always the language the app is set to: English, French, Arabic, "
                    "German, Spanish or Chinese. To read a trip in another one, change "
                    "the app language in [settings](/help/app-settings#language) "
                    "first.\n\n"
                    "The original can be in almost any language."
                ),
            ),
            Block(
                anchor="what-is-translated",
                heading="What gets translated, and what doesn't?",
                kind=KIND_FAQ,
                body=(
                    "Translated: trip titles and descriptions, the best-time-to-visit "
                    "note, trip-wide and stop notes, thoughts on transport, and "
                    "reviews.\n\n"
                    "Not translated: place names and addresses, and a transport "
                    "line and its direction, which stay as written so they still "
                    "match the signs and the map; and usernames and display names."
                ),
            ),
            Block(
                anchor="feed-titles",
                heading="Why are some feed titles already in my language?",
                kind=KIND_FAQ,
                body=(
                    "Titles of public trips are translated ahead of time, so the feed "
                    "can show them in your language without you asking.\n\n"
                    "A title written in a language you list as spoken on your profile "
                    "shows as written, with a small translate icon you can tap for the "
                    "translation. Any other title shows translated, with the icon lit "
                    "to say so — tap it for the original."
                ),
            ),
            Block(
                anchor="no-button",
                heading="Why is there no See translation button?",
                kind=KIND_FAQ,
                body=(
                    "Usually because the text is already in your app language. When "
                    "Ntripi could not tell which language a text is in, the button is "
                    "offered anyway, and disappears if the translation finds it was in "
                    "your language all along.\n\n"
                    "There is no button while you are editing a trip — you always edit "
                    "the original — nor on a trip opened from a shared link in a "
                    "browser, nor when translation is unavailable for your app "
                    "language."
                ),
            ),
            Block(
                anchor="when-it-fails",
                heading="What if a translation doesn't work?",
                kind=KIND_FAQ,
                body=(
                    "The original stays on screen, with a line saying why:\n\n"
                    "- **Translation isn't available right now** — nothing is lost; "
                    "try again later.\n"
                    "- **You've reached the translation limit** — each account has an "
                    "hourly allowance, which ordinary reading rarely reaches. It "
                    "resets within the hour.\n"
                    "- **Couldn't translate** — usually the connection. Check it and "
                    "tap **See translation** again.\n\n"
                    "Translations are made by machine. If one reads oddly, **See "
                    "original** is one tap away."
                ),
            ),
            Block(
                anchor="privacy",
                heading="Who sees the text I ask to translate?",
                kind=KIND_FAQ,
                body=(
                    "The text goes to a translation service — OpenAI, or Microsoft's "
                    "Azure AI Translator as a backup — with the language to translate "
                    "it into, and nothing else: no name, no account, no link to the "
                    "trip.\n\n"
                    "Each translation is stored with the text it was made from and "
                    "reused for the next reader who asks for the same language. It is "
                    "deleted when the author edits or deletes the original, and "
                    "content hidden by moderation is never translated. The [privacy "
                    "policy](/privacy) has the details."
                ),
            ),
        ),
    ),
    # ── Account and settings ────────────────────────────────────────────────
    Article(
        slug="notifications",
        title="How to control which notifications Ntripi sends",
        summary=(
            "The eight things Ntripi will tell you about, which three you can "
            "switch off, and why the rest stay on."
        ),
        category="account",
        schema=SCHEMA_FAQ,
        updated="2026-09-01",
        keywords=(
            "notification", "notifications", "push", "alerts", "bell", "badge",
            "mute", "turn off", "email", "quiet",
        ),
        related=("permissions", "follow-and-private-accounts"),
        cta="Keep up with your trips without the noise.",
        intro=(
            "The bell beside the gear on your profile is the whole list. Three "
            "kinds of notification can be switched off in **Settings ▸ "
            "Notifications**; the rest stay on because an unseen one cannot be "
            "acted on in time."
        ),
        blocks=(
            Block(
                anchor="what-you-get",
                heading="What will Ntripi notify me about?",
                kind=KIND_FAQ,
                body=(
                    "- Someone asked to follow you, or started following you\n"
                    "- Someone accepted your follow request *(optional)*\n"
                    "- Someone rated one of your trips *(optional)*\n"
                    "- Someone saved one of your trips *(optional)*\n"
                    "- You were invited to edit a trip\n"
                    "- You were given access to a trip\n"
                    "- A moderation decision affected your content or account\n\n"
                    "Nothing else. There is no marketing, no re-engagement nudging, "
                    "and no digest."
                ),
            ),
            Block(
                anchor="switching-off",
                heading="How do I switch some off?",
                kind=KIND_FAQ,
                body=(
                    "**Settings ▸ Notifications** has three switches: ratings, "
                    "saves, and follow-accepted. Turning one off stops the "
                    "notification being created at all, not merely hidden.\n\n"
                    "To silence everything, turn Ntripi's notifications off in your "
                    "phone's own settings — see [permissions](/help/permissions)."
                ),
            ),
            Block(
                anchor="always-on",
                heading="Why can't I switch off the others?",
                kind=KIND_FAQ,
                body=(
                    "Follow requests, access grants and moderation decisions all "
                    "need an answer from you within a useful window.\n\n"
                    "A follow request nobody sees is never answered. A trip someone "
                    "shared with you is in no feed and no search, so a notice you "
                    "did not get is access you never knew you had. And a moderation "
                    "decision has an appeal window — silence there would cost you "
                    "the appeal."
                ),
            ),
            Block(
                anchor="arrival",
                heading="Why do some arrive late?",
                kind=KIND_FAQ,
                body=(
                    "Push delivery is best-effort everywhere: battery managers stop "
                    "background processes, phones throttle, connections drop.\n\n"
                    "Ntripi therefore also checks for itself roughly once a minute "
                    "while open, so the bell is right even when a push never "
                    "arrived. If push is off or refused, that check is the only "
                    "channel — and it still works."
                ),
            ),
            Block(
                anchor="clearing",
                heading="Can I delete notifications?",
                kind=KIND_FAQ,
                body=(
                    "Yes, individually or all at once, with a few seconds to undo "
                    "before it is final.\n\n"
                    "Deleting a moderation notice does not delete the decision — "
                    "that stays on **Settings ▸ Account status**, along with the "
                    "appeal button. Read notifications are cleared out after ninety "
                    "days; unread ones stay longer, because they are your only "
                    "record that something happened."
                ),
            ),
        ),
    ),
    Article(
        slug="app-settings",
        title="Language, dark mode, sounds and haptics",
        summary=(
            "Every switch behind the gear on your profile, and what each one "
            "changes."
        ),
        category="account",
        updated="2026-12-09",
        keywords=(
            "settings", "language", "translate", "dark mode", "light mode",
            "theme", "sound", "sounds", "haptics", "vibration", "preferences",
        ),
        related=(
            "app-map", "notifications", "permissions", "read-trips-in-another-language",
        ),
        cta="Make the app yours.",
        intro=(
            "The gear on your own profile opens everything. Settings are stored on "
            "your device, so they are per-install: changing the theme on your phone "
            "does not change it on your tablet."
        ),
        blocks=(
            Block(
                anchor="language",
                heading="Language",
                body=(
                    "Ntripi is available in English, French, Arabic, German, "
                    "Spanish and Chinese. It follows your device's language when "
                    "that is one of the six, and you can override it here.\n\n"
                    "Arabic switches the whole interface to right-to-left. The "
                    "choice also travels with legal documents and this help centre "
                    "when you open them from the app.\n\n"
                    "The app language is also the one **See translation** translates "
                    "into — see [reading a trip in another "
                    "language](/help/read-trips-in-another-language)."
                ),
            ),
            Block(
                anchor="theme",
                heading="Theme",
                body=(
                    "System, Light or Dark. **System** follows your phone, "
                    "including its automatic day-and-night schedule, and is the "
                    "default.\n\n"
                    "Dark mode is a true dark, not a grey — worth knowing if you "
                    "read plans in bed."
                ),
            ),
            Block(
                anchor="sounds-and-haptics",
                heading="Sound effects and haptics",
                body=(
                    "Two independent switches. **Sound effects** are the small cues "
                    "— a notification arriving, a rating landing. **Haptics** are "
                    "the taps you feel: one short buzz per star as you set a "
                    "rating, and a light tick at each step a time wheel turns.\n\n"
                    "Each acknowledges itself with the setting you just chose, so "
                    "you can hear or feel what you are turning on."
                ),
            ),
            Block(
                anchor="shake-to-report",
                heading="Shake to report",
                body=(
                    "On by default on phones: shaking captures the screen and opens "
                    "a bug report. If you gesture a lot while reading, turn it off "
                    "here — **Settings ▸ Support ▸ Shake to report**.\n\n"
                    "It is deliberately hard to trigger by accident: it wants two "
                    "distinct shakes, ignores you unless the app is in front, and "
                    "waits a few seconds before it can fire again."
                ),
            ),
            Block(
                anchor="account-rows",
                heading="The rest of the menu",
                body=(
                    "- **Account status** — moderation decisions and appeals\n"
                    "- **Blocked accounts** — everyone you have blocked, and "
                    "one tap to unblock\n"
                    "- **Follow requests** — only shown if your account is private\n"
                    "- **Help Center** and **About** — including this site\n\n"
                    "Changing your password and deleting your account are on your "
                    "profile's edit screen: the password under Security, the "
                    "account under Danger zone."
                ),
            ),
        ),
    ),
    Article(
        slug="permissions",
        title="What permissions Ntripi asks for, and why",
        summary=(
            "Location, notifications, photos and motion — what each is for, when "
            "you are asked, and how to change your mind."
        ),
        category="account",
        schema=SCHEMA_FAQ,
        updated="2026-10-31",
        keywords=(
            "permission", "permissions", "privacy", "location", "gps", "camera",
            "photos", "notifications", "microphone", "contacts", "tracking",
            "access", "allow", "deny",
        ),
        related=("your-data-and-privacy", "notifications",
                 "add-locations-from-google-maps"),
        cta="See exactly what the app does — and does not — ask for.",
        intro=(
            "Ntripi asks for four things, each at the moment it is first useful "
            "rather than at launch. **It never asks for your camera, your "
            "contacts, your microphone, or your location in the background.** "
            "Refusing any of them leaves the app working."
        ),
        blocks=(
            Block(
                anchor="location",
                heading="Location — why?",
                kind=KIND_FAQ,
                body=(
                    "To centre the map on where you are when you add a stop, so you "
                    "are not scrolling across a continent to find the town you are "
                    "standing in — and, while a trip has no stop with a location "
                    "yet, to show place-search results near you first. Then only "
                    "your approximate position (rounded to about 10 km) goes with "
                    "the search, and it is never stored.\n\n"
                    "It is asked the first time you add or edit a stop, "
                    "and **only while you are using the app** — there is no "
                    "background location and no tracking. Refusing does not block "
                    "anything: the map opens elsewhere and you pan to your spot."
                ),
            ),
            Block(
                anchor="notifications",
                heading="Notifications — why, and why only once?",
                kind=KIND_FAQ,
                body=(
                    "To tell you about follow requests, ratings, saves and "
                    "moderation decisions.\n\n"
                    "You are asked the first time you open the **notifications "
                    "screen** — that is, at the moment you have just shown you want "
                    "them. iOS allows an app exactly one prompt per install, so "
                    "asking at launch, in front of an app you have not seen yet, "
                    "would spend that one chance on a stranger."
                ),
            ),
            Block(
                anchor="photos",
                heading="Photos — what does Ntripi see?",
                kind=KIND_FAQ,
                body=(
                    "Only the image you pick. Ntripi opens your system's photo "
                    "picker, which hands back a single file and nothing else — it "
                    "has no view of your library.\n\n"
                    "Every upload has its **EXIF metadata stripped**, including the "
                    "GPS coordinates of where the photo was taken. See [cover "
                    "photos](/help/trip-cover-photos)."
                ),
            ),
            Block(
                anchor="motion",
                heading="Motion and vibration — what for?",
                kind=KIND_FAQ,
                body=(
                    "Shaking the phone files a bug report, and the phone buzzes "
                    "briefly to acknowledge things like setting a rating.\n\n"
                    "Both can be switched off in **Settings**: **Shake to report** "
                    "and **Haptics**. Nothing about your movement leaves the "
                    "device."
                ),
            ),
            Block(
                anchor="never-asked",
                heading="What does Ntripi never ask for?",
                kind=KIND_FAQ,
                body=(
                    "The **camera**, your **contacts**, your **microphone**, and "
                    "**background location**. None of them appear in the app, and "
                    "none are declared in the builds we ship.\n\n"
                    "If something ever claims Ntripi is asking for one of these, it "
                    "is not us — [tell us](/help/contact)."
                ),
            ),
            Block(
                anchor="changing-your-mind",
                heading="How do I change a permission later?",
                kind=KIND_FAQ,
                body=(
                    "Permissions belong to your operating system, not to Ntripi, so "
                    "they are changed there:\n\n"
                    "- **iPhone or iPad** — Settings ▸ scroll to Ntripi ▸ toggle "
                    "Location or Notifications.\n"
                    "- **Android** — Settings ▸ Apps ▸ Ntripi ▸ Permissions.\n\n"
                    "This matters most for notifications, which iOS will not "
                    "re-prompt for: once refused, the Settings app is the only way "
                    "back."
                ),
            ),
        ),
    ),
    Article(
        slug="your-data-and-privacy",
        title="What data Ntripi stores, and how to delete it",
        summary=(
            "What Ntripi keeps, who can see it, and how to delete your account for "
            "good — in the app, or on the web without it."
        ),
        category="account",
        schema=SCHEMA_FAQ,
        updated="2026-12-15",
        keywords=(
            "privacy", "data", "gdpr", "delete account",
            "delete account without app", "request deletion", "erase my data",
            "remove", "export", "personal data", "tracking", "ads", "advertising",
            "who can see",
            "complaint", "data protection authority", "correct my data",
        ),
        related=(
            "permissions", "sign-in-and-account-security",
            "share-an-itinerary-privately", "read-trips-in-another-language",
        ),
        intro=(
            "Ntripi stores what you type and what you upload, plus what it needs to "
            "sign you in. There is no advertising, no third-party ad tracking, and "
            "nothing is sold. The [privacy policy](/privacy) is the authoritative "
            "text; this is the short version."
        ),
        blocks=(
            Block(
                anchor="what-is-stored",
                heading="What does Ntripi store about me?",
                kind=KIND_FAQ,
                body=(
                    "- **Your account** — display name, username, email address, "
                    "and date of birth (never shown to anyone), with any "
                    "correction of it you asked for.\n"
                    "- **What you create** — trips, stops, notes, ratings, and any "
                    "images you upload.\n"
                    "- **A place found on Google Maps** — only Google's identifier "
                    "for it and the words you searched, never Google's name or "
                    "address.\n"
                    "- **Your connections** — who you follow, who follows you, who "
                    "you have blocked.\n"
                    "- **Session data** — enough to keep you signed in, the "
                    "browser or app each session was started from, and a device "
                    "token if you turned push notifications on. A session's "
                    "record is deleted 30 days after it expires.\n"
                    "- **A security log** — each change of your password, and "
                    "each failed attempt, with the IP address and browser it "
                    "came from. Each entry is deleted after a year.\n\n"
                    "Uploaded images have their EXIF metadata stripped, including "
                    "the GPS coordinates of where a photo was taken."
                ),
            ),
            Block(
                anchor="who-sees-it",
                heading="Who can see what I write?",
                kind=KIND_FAQ,
                body=(
                    "Whoever your [visibility "
                    "setting](/help/share-an-itinerary-privately) says, and nobody "
                    "else. A trip set to **only me** is visible to you and to "
                    "anyone you invited to edit it.\n\n"
                    "Your date of birth is never visible to another user, on any "
                    "setting. Your email address is not shown on your profile."
                ),
            ),
            Block(
                anchor="moderation",
                heading="Does anyone at Ntripi read my trips?",
                kind=KIND_FAQ,
                body=(
                    "Not routinely. Text and images are checked automatically when "
                    "published, and a person only looks at something when it is "
                    "reported or flagged by those checks.\n\n"
                    "Automated checks send the content and nothing else — no user "
                    "id, no email, no name.\n\n"
                    "When someone asks to read your trip in their language, its text "
                    "goes to a translation service the same way — the text and the "
                    "target language, nothing else. [More on "
                    "translations](/help/read-trips-in-another-language#privacy)."
                ),
            ),
            Block(
                anchor="deleting",
                heading="How do I delete my account?",
                kind=KIND_FAQ,
                body=(
                    "**In the app:** your profile's edit screen, under Danger zone ▸ "
                    "**Delete account**. You confirm with your password, or with "
                    "Google if that is how you sign in.\n\n"
                    "**Without the app:** go to "
                    "[ntripi.app/delete-account](/delete-account) and enter the "
                    "email address of your account. A link arrives at that "
                    "address; open it within an hour and confirm. You can ask for a "
                    "link at most twice a day. If you can no "
                    "longer receive email there, write to "
                    "**[privacy@ntripi.app](mailto:privacy@ntripi.app)**.\n\n"
                    "Deletion is permanent and takes your trips with it, along "
                    "with your profile photo, cover and trip covers. Trips other "
                    "people saved stop working, since a bookmark is a pointer "
                    "rather than a copy."
                ),
            ),
            Block(
                anchor="what-deletion-keeps",
                heading="What is kept after I delete my account?",
                kind=KIND_FAQ,
                body=(
                    "Deletion removes your profile, your email address and date of "
                    "birth, your trips with their photos, your follows, blocks and "
                    "saved trips, your notifications and any appeal you had open. "
                    "A few things stay, because other people rely on them or "
                    "because they are evidence:\n\n"
                    "- **Your ratings and reviews** stay on the trips you rated — "
                    "the score and the text — without your name or any link to "
                    "you, so those trips keep their ratings.\n"
                    "- **Moderation records** — reports you filed or that were "
                    "filed about your content, and decisions taken about your "
                    "account or content. A decision a moderator took keeps a copy "
                    "of what it was about, which for an account is its email "
                    "address and username.\n"
                    "- **Photos a moderator removed**, kept as evidence.\n"
                    "- **Bug reports** you sent stay until they are closed and "
                    "have aged out, no longer linked to you.\n\n"
                    "Moderation records and those photos are deleted at the latest "
                    "five years after the last decision or report about your "
                    "account or content — except anything that has been under "
                    "legal review, which is kept as evidence of a possible "
                    "offence.\n\n"
                    "If your account is **suspended** when it is deleted, a "
                    "one-way code made from its email address is kept, so that "
                    "address cannot be used to sign up again until we lift the "
                    "block.\n\n"
                    "If part of your account is **under legal review**, deletion "
                    "waits until the review is closed, then happens on its own, "
                    "and we email you when it is done. The [privacy "
                    "policy](/privacy) has the full detail."
                ),
            ),
            Block(
                anchor="requests",
                heading="How do I ask for a copy of my data?",
                kind=KIND_FAQ,
                body=(
                    "Write to **[privacy@ntripi.app](mailto:privacy@ntripi.app)**"
                    ", the data-protection contact named in the [privacy "
                    "policy](/privacy), which also says who runs Ntripi.\n\n"
                    "You change your email address yourself, in the app "
                    "([how](/help/sign-in-and-account-security#changing-email)), "
                    "and ask there for a correction of your date of birth "
                    "([how](/help/sign-in-and-account-security#age)). "
                    "The same address handles corrections to your username, "
                    "and requests to restrict or object to how "
                    "your data is used. Every request is free and "
                    "answered within one month; a complex one can take up to two "
                    "more months, and you are told so within the first.\n\n"
                    "You can also complain to a data protection authority: "
                    "Belgium's, since Ntripi is run from Belgium, or the one in "
                    "the country where you live or work."
                ),
            ),
        ),
    ),
    Article(
        slug="sign-in-and-account-security",
        title="Signing in, passwords and deleting your account",
        summary=(
            "Email or Google sign-in, resetting a password, why some actions "
            "need a verified email, and how to leave."
        ),
        category="account",
        schema=SCHEMA_FAQ,
        updated="2026-12-15",
        keywords=(
            "login", "log in", "sign in", "password", "forgot password", "reset",
            "google", "apple", "verify", "verification", "email", "locked out",
            "delete account", "age", "16", "delete account without app",
            "change email", "new email address", "date of birth", "birthday",
            "wrong date of birth",
        ),
        related=("your-data-and-privacy", "troubleshooting"),
        intro=(
            "You can sign in with an email address and password, or with Google. "
            "Both reach the same account. If you created your account with "
            "Google, it has no password and needs none, but you can choose one "
            "with Forgot password on the sign-in screen."
        ),
        blocks=(
            Block(
                anchor="forgot-password",
                heading="I've forgotten my password",
                kind=KIND_FAQ,
                body=(
                    "Use **Forgot password** on the sign-in screen. A link "
                    "arrives by email, in your app's language, and is valid for a "
                    "short window.\n\n"
                    "If no mail arrives, check the spam folder and confirm you are "
                    "using your account's current address.\n\n"
                    "An account created with Google has no password and needs "
                    "none: keep signing in with Google. **Forgot password** still "
                    "emails it a link, to choose a password as well — useful on a "
                    "phone that can't sign in with Google. If you have changed "
                    "your email address and not signed in with Google since, that "
                    "password is your way back in.\n\n"
                    "Each request sends a fresh link, up to two an hour and five a "
                    "day. Once you have set a new "
                    "password, every older link stops working."
                ),
            ),
            Block(
                anchor="verify-email",
                heading="Why can't I create a trip, rate, or follow?",
                kind=KIND_FAQ,
                body=(
                    "Those three need a verified email address. Check your inbox "
                    "for the verification link, or use the banner on your profile "
                    "to send another.\n\n"
                    "Signing in with Google on the same address also verifies it. "
                    "The requirement is what keeps throwaway accounts out of the "
                    "ratings and out of people's followers.\n\n"
                    "If you set a password on an account you never verified and "
                    "then sign in with Google, that password is removed and your "
                    "other sessions are signed out — it protects you if someone else "
                    "registered your address first. From then on, you sign in with "
                    "Google."
                ),
            ),
            Block(
                anchor="changing-password",
                heading="How do I change my password?",
                kind=KIND_FAQ,
                body=(
                    "Profile ▸ edit ▸ **Security ▸ Change password**. You confirm "
                    "with your current one.\n\n"
                    "Changing it signs out every **other** session and keeps the one "
                    "you are using — so if you are changing it because you think "
                    "someone else got in, that alone removes them."
                ),
            ),
            Block(
                anchor="changing-email",
                heading="How do I change my email address?",
                kind=KIND_FAQ,
                body=(
                    "Profile ▸ edit ▸ **Security ▸ Email address**. You confirm "
                    "with your password, or with Google if that is how you sign "
                    "in.\n\n"
                    "We email a link to the new address and another to your "
                    "current one; the address changes once both are opened, "
                    "within 24 hours. If you can no longer open your current "
                    "address, turn on **I can no longer open my current "
                    "address**: the change then happens after 7 days, and until "
                    "then it can be cancelled from your current address or on "
                    "the same screen.\n\n"
                    "Once the address changes, every device is signed out: sign "
                    "in again with the new address. Signing in with Google "
                    "belonged to the old address and ends with it: sign in with "
                    "your password, or with Google if the new address is a "
                    "Google account. No password? Choose one with **Forgot "
                    "password** on the sign-in screen.\n\n"
                    "You can ask for a change twice a day, and change your "
                    "address once a day."
                ),
            ),
            Block(
                anchor="age",
                heading="Why does Ntripi ask my date of birth?",
                kind=KIND_FAQ,
                body=(
                    "Ntripi has a minimum age of **16**, and the [terms](/terms) "
                    "say so, which means it has to be asked rather than assumed.\n\n"
                    "It is never shown on your profile and never visible to another "
                    "user. It is asked once. If yours is wrong, ask for a "
                    "correction: Profile ▸ edit ▸ **Security ▸ Date of birth**. "
                    "A person checks each request, and no proof of age is ever "
                    "asked: if the correction can't be confirmed, your account "
                    "keeps the date you gave. A date under 16 means the account "
                    "is suspended, then deleted with its content 30 days later "
                    "unless you appeal."
                ),
            ),
            Block(
                anchor="suspended",
                heading="My account is suspended",
                kind=KIND_FAQ,
                body=(
                    "You will have had an email explaining why, with a link to "
                    "appeal. Appeals are read by a person.\n\n"
                    "If you no longer have the email, the appeal form can send you "
                    "a fresh link. See [hidden content and "
                    "appeals](/help/hidden-content-and-appeals).\n\n"
                    "You can still delete a suspended account, at "
                    "[ntripi.app/delete-account](/delete-account). Its email "
                    "address then can't be used to sign up again."
                ),
            ),
            Block(
                anchor="deleting",
                heading="How do I delete my account?",
                kind=KIND_FAQ,
                body=(
                    "Profile ▸ edit ▸ **Danger zone ▸ Delete account**, confirmed "
                    "with your password or with Google.\n\n"
                    "No longer have the app? "
                    "[ntripi.app/delete-account](/delete-account) emails a link to "
                    "your account's address instead — see [what deletion "
                    "keeps](/help/your-data-and-privacy#what-deletion-keeps).\n\n"
                    "It is permanent, and it takes your trips — and your profile "
                    "photo, cover and trip covers — with it. If you only want to "
                    "disappear from view, setting your trips to [only "
                    "me](/help/share-an-itinerary-privately) and making your "
                    "account private is reversible where deletion is not."
                ),
            ),
        ),
    ),
    # ── Safety and moderation ───────────────────────────────────────────────
    Article(
        slug="report-and-block",
        title="How to report content or block someone",
        summary=(
            "Flag a trip, review or profile that breaks the rules, and cut off "
            "someone you would rather not deal with."
        ),
        category="safety",
        schema=SCHEMA_HOWTO,
        updated="2026-09-01",
        keywords=(
            "report", "flag", "block", "abuse", "harassment", "spam", "unsafe",
            "inappropriate", "unblock", "safety",
        ),
        related=("hidden-content-and-appeals", "follow-and-private-accounts",
                 "contact"),
        intro=(
            "Reporting sends something to moderation; blocking removes a person "
            "from your experience. They are different tools and you can use both. "
            "Neither tells the other person what you did."
        ),
        blocks=(
            Block(
                anchor="report",
                heading="Report a trip, a review or a profile",
                kind=KIND_STEP,
                body=(
                    "Use the flag action on the thing itself — a trip, a stop, a "
                    "review, a note or a profile. Pick a reason and add anything "
                    "that helps.\n\n"
                    "Reporting from the item carries the context with it, which is "
                    "why it is better than emailing us a description. You do not "
                    "need an account to report from a public share page."
                ),
            ),
            Block(
                anchor="reasons",
                heading="Choosing a reason",
                body=(
                    "The reasons are: child sexual abuse material, sexual content, "
                    "violence or threats, hate speech, harassment, spam, and "
                    "other.\n\n"
                    "Pick the closest one — it decides how urgently the report is "
                    "handled. **Anything involving a child is treated as the "
                    "highest priority** and goes into a separate queue."
                ),
            ),
            Block(
                anchor="what-happens",
                heading="What happens after I report?",
                body=(
                    "It joins the moderation queue. Content reported by several "
                    "different people, or corroborated by the automated checks, can "
                    "be hidden immediately while a person reviews it.\n\n"
                    "The author is never told who reported them. You will not "
                    "usually get a reply — the outcome is the content staying or "
                    "going."
                ),
            ),
            Block(
                anchor="block",
                heading="Block someone",
                kind=KIND_STEP,
                body=(
                    "From their profile, or by holding your finger on something "
                    "they published.\n\n"
                    "Blocking cuts visibility **in both directions**: you stop "
                    "seeing them and they stop seeing you. Any follow between you "
                    "is removed. They are not told, and your profile becomes "
                    "indistinguishable to them from one that never existed."
                ),
            ),
            Block(
                anchor="unblock",
                heading="Unblock someone",
                kind=KIND_STEP,
                body=(
                    "**Settings ▸ Blocked accounts** lists everyone you have "
                    "blocked, with one tap to reverse it.\n\n"
                    "Unblocking does not restore the follow that blocking removed — "
                    "either of you can follow again if you want to."
                ),
            ),
            Block(
                anchor="urgent",
                heading="If someone is in danger",
                body=(
                    "Contact your local emergency services first. Ntripi cannot "
                    "reach anyone quickly enough to be the right first call.\n\n"
                    "Then write to **[abuse@ntripi.app](mailto:abuse@ntripi.app)**, "
                    "which is monitored for exactly this."
                ),
            ),
        ),
    ),
    Article(
        slug="hidden-content-and-appeals",
        title="Why your content was hidden, and how to appeal",
        summary=(
            "What it means when a trip or review is hidden, where to see the "
            "reason, and how to ask a person to look again."
        ),
        category="safety",
        schema=SCHEMA_FAQ,
        updated="2026-11-09",
        keywords=(
            "hidden", "removed", "takedown", "moderation", "appeal", "banned",
            "suspended", "warning", "blocked content", "restored",
        ),
        related=("report-and-block", "sign-in-and-account-security", "contact"),
        intro=(
            "If something you published was hidden, you get a notification, and "
            "**Settings ▸ Account status** keeps the record with the reason. The "
            "notification never names the trip — it can show on a locked screen "
            "— so that is where you see which one. Most decisions can be "
            "appealed, and an appeal is read by a person."
        ),
        blocks=(
            Block(
                anchor="what-hidden-means",
                heading="What does hidden mean?",
                kind=KIND_FAQ,
                body=(
                    "Nobody else can open it. **You still can** — it stays in your "
                    "list with a banner explaining why, and nothing is deleted "
                    "while an appeal is possible.\n\n"
                    "Hiding is reversible in a way deleting is not, which is why it "
                    "is the first step rather than the last."
                ),
            ),
            Block(
                anchor="why",
                heading="Why was mine hidden?",
                kind=KIND_FAQ,
                body=(
                    "Either enough different people reported it, an automated check "
                    "flagged it, or a moderator decided it breaks the [community "
                    "guidelines](/guidelines).\n\n"
                    "The reason is on the banner and on **Settings ▸ Account "
                    "status**. Some hides are provisional — applied automatically "
                    "while a person gets to it — which is exactly why they are "
                    "appealable."
                ),
            ),
            Block(
                anchor="appealing",
                heading="How do I appeal?",
                kind=KIND_FAQ,
                body=(
                    "**Settings ▸ Account status** lists every decision with an "
                    "appeal button. Explain in your own words why you think it was "
                    "wrong.\n\n"
                    "One open appeal per decision, and one attempt per decision "
                    "within a month — the limit exists so the queue stays short "
                    "enough that appeals actually get read."
                ),
            ),
            Block(
                anchor="warnings",
                heading="I got a warning but nothing was hidden",
                kind=KIND_FAQ,
                body=(
                    "A warning is a note on your account with nothing taken down. "
                    "It is a signal, and it is also a record — a second warning is "
                    "recorded as a second warning, not folded into the first.\n\n"
                    "Warnings can be appealed like anything else."
                ),
            ),
            Block(
                anchor="suspended",
                heading="My whole account is suspended",
                kind=KIND_FAQ,
                body=(
                    "You cannot sign in, so the appeal cannot live inside the app. "
                    "The suspension email carries a link to a web form; if you no "
                    "longer have it, the form can send a fresh link to your "
                    "address.\n\n"
                    "Suspensions are reversible, and an appeal that succeeds "
                    "restores the account rather than rebuilding it."
                ),
            ),
            Block(
                anchor="after",
                heading="What happens after I appeal?",
                kind=KIND_FAQ,
                body=(
                    "A person reads it and either restores the content or leaves "
                    "the decision standing, and you are told which.\n\n"
                    "If a decision is overturned, the content comes back as it was "
                    "— nothing was deleted in the meantime."
                ),
            ),
        ),
    ),
    # ── Troubleshooting ─────────────────────────────────────────────────────
    Article(
        slug="troubleshooting",
        title="Ntripi isn't working: common problems and fixes",
        summary=(
            "The messages people hit most often, what each one actually means, and "
            "what to do next."
        ),
        category="troubleshooting",
        schema=SCHEMA_FAQ,
        updated="2026-12-15",
        keywords=(
            "error", "problem", "problems", "broken", "not working", "failed",
            "failing", "stuck", "cannot save", "can not save", "reload",
            "offline", "crash", "bug", "fix", "help",
            "link", "links", "website", "greyed out",
            "too long", "character limit", "counter",
            "google", "sign in with google", "continue with google",
            "play services", "google play services", "not available",
            "interrupted", "email already used", "unverified",
        ),
        related=("contact", "getting-started"),
        intro=(
            "Most problems in Ntripi come from one of three things: two people "
            "editing the same trip, a lost connection, or an account step that has "
            "not been completed yet. Find the message you saw below."
        ),
        blocks=(
            Block(
                anchor="modified-please-reload",
                heading="\"This itinerary was modified, please reload\"",
                kind=KIND_FAQ,
                body=(
                    "The trip changed after your screen loaded it — usually because "
                    "you have it open on another device, or someone you invited to "
                    "edit saved something first.\n\n"
                    "Reload the trip and make your change again. Ntripi refuses the "
                    "save rather than silently overwriting whatever came in while "
                    "you were typing."
                ),
            ),
            Block(
                anchor="someone-else-is-editing",
                heading="\"Someone else is editing this trip\"",
                kind=KIND_FAQ,
                body=(
                    "Only one person can edit a trip at a time. Someone else — or "
                    "you, on another device — currently holds it.\n\n"
                    "Wait for them to finish, or take over if they have been idle "
                    "for a while. If you are the owner, you can always take it back. "
                    "Taking over ends the other person's session, so they will be "
                    "told rather than losing work silently."
                ),
            ),
            Block(
                anchor="lost-the-edit",
                heading="I was editing and it stopped letting me save",
                kind=KIND_FAQ,
                body=(
                    "Someone took over the trip while you had it open. **Your typing "
                    "is not lost** — the screen stays exactly as it was, with every "
                    "field still filled in.\n\n"
                    "You have two ways out, and both keep your work: take the trip "
                    "back and save, or copy your text out and paste it in once the "
                    "other person is done. Nothing is discarded until you leave the "
                    "screen yourself."
                ),
            ),
            Block(
                anchor="links-not-allowed",
                heading="\"Links can't be added here\"",
                kind=KIND_FAQ,
                body=(
                    "Ntripi doesn't take links in what you write — titles, "
                    "descriptions, notes, reviews, names and bios: no web address, no "
                    "e-mail address, and no site name such as booking.com. The red "
                    "line under the field quotes what it found, and Save stays greyed "
                    "out until it is gone. If two words ran together around a dot "
                    "(lunch.Tours), a space is all it takes.\n\n"
                    "The one link a stop takes is its Google Maps link, in its own "
                    "field — paste one into the place search and Ntripi offers to put "
                    "it there. A username can't look like a website address either: "
                    "anna.paris ends like one, while anna_paris is fine."
                ),
            ),
            Block(
                anchor="text-too-long",
                heading="\"Too long\" under what I'm writing",
                kind=KIND_FAQ,
                body=(
                    "Every text has a limit: a trip's description 10,000 "
                    "characters, its best-time note 4,000, a stop's notes, a "
                    "coloured note and a review 2,000, a bio 500, a name 50. As "
                    "you get close, a count appears under the field; past the "
                    "limit it turns red, **Too long** gives the limit, and Save "
                    "stays greyed out until the text is shorter.\n\n"
                    "Nothing you type or paste is ever cut — shorten it yourself. "
                    "Part of a long description often belongs in a stop's notes "
                    "anyway."
                ),
            ),
            Block(
                anchor="image-rejected",
                heading="My photo was rejected when I uploaded it",
                kind=KIND_FAQ,
                body=(
                    "Uploads are checked automatically before they are stored. An "
                    "image can be refused for being too small, for being an "
                    "unsupported format, or for content that does not meet the "
                    "[community guidelines](/guidelines).\n\n"
                    "Try a larger image, at least 600 pixels on its shortest side. "
                    "If you believe a rejection was wrong, [get in "
                    "touch](/help/contact)."
                ),
            ),
            Block(
                anchor="text-rejected",
                heading="My text was refused when I tried to save it",
                kind=KIND_FAQ,
                body=(
                    "Text you write is checked against the [community "
                    "guidelines](/guidelines) before it is stored.\n\n"
                    "You may also see a quiet advisory note under a field as you "
                    "type. That one is only a warning — it never blocks you and "
                    "never changes what you wrote. Place names in particular can "
                    "trip a warning without being a problem."
                ),
            ),
            Block(
                anchor="cannot-create",
                heading="I can't create a trip, rate one, or follow anyone",
                kind=KIND_FAQ,
                body=(
                    "These need a verified email address. Check your inbox for the "
                    "verification link, or use the banner on your profile to send "
                    "another.\n\n"
                    "Signing in with Google on the same email address also verifies "
                    "it."
                ),
            ),
            Block(
                anchor="google-unavailable",
                heading="\"Google sign-in isn't available on this device\"",
                kind=KIND_FAQ,
                body=(
                    "Your phone can't run Google sign-in at the moment. On Android "
                    "this almost always means **Google Play services** is missing, "
                    "turned off or out of date: update it from the Play Store, or "
                    "turn it back on in your phone's settings, then try again. On an "
                    "iPhone or iPad it is rarer, and comes from the device's keychain "
                    "or from a profile installed by an employer or school.\n\n"
                    "Meanwhile, sign in with your email and password. An account "
                    "created with Google has no password: choose one with **Forgot "
                    "password** on the sign-in screen, or sign in from a browser "
                    "instead, at [ntripi.app/app](/app/), where Google sign-in works "
                    "without Play services. Deleting such an account works without "
                    "Google too: [ntripi.app/delete-account](/delete-account) emails "
                    "you a link."
                ),
            ),
            Block(
                anchor="google-email-in-use",
                heading=(
                    "\"An Ntripi account already uses this email address, and Google "
                    "hasn't verified that it's yours\""
                ),
                kind=KIND_FAQ,
                body=(
                    "An Ntripi account already has that address, and your Google "
                    "account doesn't confirm that the address is yours — which "
                    "happens when a Google account was opened with an address from "
                    "another provider that was never confirmed. Letting it in anyway "
                    "would hand the Ntripi account to anyone who opened a Google "
                    "account on someone else's address.\n\n"
                    "Sign in with that account's password instead: **Forgot "
                    "password?** on the sign-in screen emails you a link to set a new "
                    "one. Or confirm the address in your Google account, then choose "
                    "**Continue with Google** again.\n\n"
                    "On your profile's verification banner, the same thing reads "
                    "\"Google hasn't verified this email address\": use **Resend "
                    "verification email** instead."
                ),
            ),
            Block(
                anchor="offline",
                heading="There's a bar saying I'm offline",
                kind=KIND_FAQ,
                body=(
                    "Ntripi noticed the connection dropped. You can keep reading "
                    "anything already loaded; controls that would need the server "
                    "are dimmed until you are back.\n\n"
                    "The bar clears itself when the connection returns — there is "
                    "nothing to tap."
                ),
            ),
            Block(
                anchor="still-stuck",
                heading="None of this matches what I'm seeing",
                kind=KIND_FAQ,
                body=(
                    "Report it from inside the app: **shake your phone** and Ntripi "
                    "captures the screen so you can circle the problem before "
                    "sending. See [how to contact us](/help/contact)."
                ),
            ),
        ),
    ),
    Article(
        slug="report-a-bug",
        title="How to report a bug in Ntripi",
        summary=(
            "Shake your phone to capture the screen, circle what is wrong, and "
            "send it — or use the button on the web."
        ),
        category="troubleshooting",
        schema=SCHEMA_HOWTO,
        updated="2026-10-29",
        keywords=(
            "bug", "bugs", "report", "broken", "crash", "feedback", "shake",
            "screenshot", "problem", "glitch",
        ),
        related=("troubleshooting", "contact"),
        intro=(
            "**Shake your phone.** Ntripi captures the screen you were looking at, "
            "hands you a pen to circle the problem, and sends it with your note. "
            "It is far faster than describing a layout in words, and it attaches "
            "your device and version for you."
        ),
        blocks=(
            Block(
                anchor="shake",
                heading="Shake the phone",
                kind=KIND_STEP,
                body=(
                    "Anywhere in the app, at the moment something looks wrong. A "
                    "screenshot of that exact screen is captured.\n\n"
                    "It takes two distinct shakes, so a walk or a bus ride will not "
                    "trigger it. It is also ignored while the app is in the "
                    "background, and waits a few seconds before it can fire again."
                ),
            ),
            Block(
                anchor="draw",
                heading="Circle the problem",
                kind=KIND_STEP,
                body=(
                    "Draw straight onto the screenshot. One circle round the wrong "
                    "thing removes an entire paragraph of explanation.\n\n"
                    "You can navigate while the reporter is open if you need to "
                    "capture a different screen."
                ),
            ),
            Block(
                anchor="describe",
                heading="Describe what went wrong",
                kind=KIND_STEP,
                body=(
                    "Say what you did, what you expected, and what happened. "
                    "Picking a category — crash, visual, data, slow, or other — is "
                    "optional.\n\n"
                    "**Send report** stays in view at the bottom, above the keyboard "
                    "while you type. Nothing is sent until you tap it."
                ),
            ),
            Block(
                anchor="what-is-sent",
                heading="What gets sent with it",
                body=(
                    "Your note, your category, the screenshot, and technical "
                    "details about the device and app version — the things that are "
                    "tedious to type and are always the first questions.\n\n"
                    "The screenshot has its metadata stripped like any other "
                    "upload. It is never shown to another user, and bug reports are "
                    "deleted once they are closed and stale, because a screenshot "
                    "can contain someone else's information."
                ),
            ),
            Block(
                anchor="web-and-off",
                heading="On the web, or with the gesture off",
                body=(
                    "Browsers have no shake, so on the web use **Settings ▸ Support "
                    "▸ Report a bug**, which opens the same reporter.\n\n"
                    "If you turned the gesture off on a phone, the same menu item "
                    "still works. To turn it back on: **Settings ▸ Support ▸ Shake "
                    "to report**."
                ),
            ),
        ),
    ),
    # ── About Ntripi ────────────────────────────────────────────────────────
    Article(
        slug="contact",
        title="How to contact Ntripi support",
        summary=(
            "Where to send a bug, a safety concern, a privacy request or a general "
            "question — and what to include."
        ),
        category="about",
        schema=SCHEMA_CONTACT,
        updated="2026-09-01",
        keywords=(
            "support", "email", "contact", "help", "feedback", "bug", "bugs",
            "report", "abuse", "privacy", "complaint",
        ),
        related=("troubleshooting",),
        intro=(
            "The fastest way to report a problem with the app is to **shake your "
            "phone** — Ntripi captures the screen and lets you draw on it before "
            "sending. For anything else, use the address below that matches what "
            "you need."
        ),
        blocks=(
            Block(
                anchor="report-a-bug",
                heading="Report a bug from inside the app",
                body=(
                    "**Shake your phone.** Ntripi takes a screenshot, hands you a "
                    "pen to circle what is wrong, and lets you add a note and a "
                    "category before sending.\n\n"
                    "The screenshot goes with the report, which saves you "
                    "describing a layout in words. Nothing is sent until you tap "
                    "send.\n\n"
                    "You can turn the gesture off in **Settings ▸ Support ▸ Shake "
                    "to report**. On the web there is no shake, so use **Settings ▸ "
                    "Support ▸ Report a bug** instead."
                ),
            ),
            Block(
                anchor="email-us",
                heading="Email us",
                body=(
                    "- **[support@ntripi.app](mailto:support@ntripi.app)** — the app "
                    "is broken, or you are stuck.\n"
                    "- **[abuse@ntripi.app](mailto:abuse@ntripi.app)** — content or "
                    "behaviour that breaks the [community "
                    "guidelines](/guidelines), and anything urgent about someone's "
                    "safety.\n"
                    "- **[privacy@ntripi.app](mailto:privacy@ntripi.app)** — data "
                    "protection requests, and anything covered by the [privacy "
                    "policy](/privacy).\n"
                    "- **[contact@ntripi.app](mailto:contact@ntripi.app)** — "
                    "everything else."
                ),
            ),
            Block(
                anchor="what-to-include",
                heading="What to include",
                body=(
                    "A report is much faster to act on with:\n\n"
                    "- **What you did**, in the order you did it.\n"
                    "- **What you expected**, and what happened instead.\n"
                    "- **A screenshot**, if the problem is visible.\n"
                    "- **Your device and app version** — the in-app reporter "
                    "attaches these automatically, which is one more reason to use "
                    "it where you can."
                ),
            ),
            Block(
                anchor="reporting-content",
                heading="Reporting content rather than a bug",
                body=(
                    "To report something another person published, use the flag "
                    "action on the trip, review or profile itself rather than "
                    "email. It reaches the moderation queue directly and carries "
                    "the context with it.\n\n"
                    "Reports are not shown to the person you reported."
                ),
            ),
        ),
    ),
    Article(
        slug="whats-new",
        title="What's new in Ntripi",
        summary=(
            "Recent releases: what was added, what changed and what was fixed."
        ),
        category="about",
        schema=SCHEMA_RELEASES,
        updated="2026-12-09",
        keywords=(
            "changelog", "release notes", "updates", "new", "version", "changes",
            "what changed", "history",
        ),
        related=("getting-started", "contact"),
        intro=(
            "Ntripi is in active development. Each release below names what "
            "changed and why it might matter to you."
        ),
        releases=RELEASES,
    ),
)

