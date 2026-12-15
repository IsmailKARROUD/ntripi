"""
constants/help/fr.py — the French help centre.

English (en.py) is authoritative and is the route table. Everything
structural — slug, category, schema, block anchors and kinds, related, the
updated date — is identical to en.py by construction: the anchor is both the
in-page fragment and the HowToStep url, and `kind` is what FAQPage.mainEntity
and HowTo.step are built from, so a translation that moved one would empty the
structured data while the page still looked right.

`keywords` are the exception that is deliberately NOT a translation: they are
search synonyms, so they carry the words someone actually types in this
language rather than the English list rendered word for word.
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

CATEGORIES: tuple[Category, ...] = (
    Category(
        id="getting-started",
        title="Premiers pas",
        blurb="Créez un compte et planifiez votre premier voyage.",
        icon="rocket",
    ),
    Category(
        id="building",
        title="Construire un voyage",
        blurb="Les étapes, les lieux, les transits et les notes qui vont avec.",
        icon="article",
    ),
    Category(
        id="sharing",
        title="Partage et visibilité",
        blurb="Décidez qui voit un voyage, et comment vous le leur envoyez.",
        icon="lock",
    ),
    Category(
        id="community",
        title="Communauté",
        blurb="Abonnements, évaluations, voyages enregistrés et fil.",
        icon="group",
    ),
    Category(
        id="account",
        title="Compte et paramètres",
        blurb="Connexion, notifications, autorisations et vos données.",
        icon="person",
    ),
    Category(
        id="safety",
        title="Sécurité et modération",
        blurb="Signalement, blocage, contenus masqués et recours.",
        icon="flag",
    ),
    Category(
        id="troubleshooting",
        title="Dépannage",
        blurb="Quand quelque chose ne fonctionne pas comme prévu.",
        icon="warning",
    ),
    Category(
        id="about",
        title="À propos de Ntripi",
        blurb="Nous contacter, et ce qui a changé dans la dernière version.",
        icon="info",
    ),
)

RELEASES: tuple[Release, ...] = (
    Release(
        version="0.4.0",
        date="2026-10-07",
        headline="Lisez les voyages dans votre langue",
        entries=(
            "**Voir la traduction**, sous un voyage, une étape ou un avis, le traduit dans la langue de votre application ; **Voir l’original** le rétablit.",
            "**Les titres du fil dans votre langue.** Les titres des voyages publics arrivent déjà traduits — sauf s’ils sont dans une langue que vous parlez.",
            "**Reprendre la main depuis une étape.** Toucher le crayon d’une étape que quelqu’un d’autre modifie indique désormais qui, et propose de reprendre la main ; modifier une étape depuis sa page lance aussi la modification de tout le voyage.",
            "**Les réflexions sur les transports.** Ce que l’auteur a écrit sur un trajet — dans quelle voiture monter, où acheter le billet — s’affiche désormais dessous, y compris pendant la modification, replié sur deux lignes avec **voir plus**, et se traduit avec le reste.",
            "**Votre modification est enregistrée avant la fin de l’édition.** Touchez ✓ pendant qu’une modification s’enregistre encore : Ntripi vous le dit, puis quitte le mode édition une fois l’enregistrement terminé. S’il échoue, vous restez en mode édition, avec la raison.",
            "**Fermer l’application pendant une modification ne retient plus le voyage.** La prochaine fois que vous l’ouvrez, Ntripi le relâche d’abord, au lieu de vous dire que vous le modifiez sur un autre appareil.",
            "**Retirer un abonné, ou se désabonner depuis vos listes.** **Retirer** à côté d’une personne dans votre liste d’abonnés — ou **Retirer l’abonné** dans le menu ⋯ de son profil — met fin à son abonnement, sans qu’elle en soit informée. **Abonné** à côté d’une personne dans votre liste d’abonnements vous désabonne.",
            "**Le bouton Retour fonctionne après l’ouverture d’une notification.** Ce qu’ouvre une notification a désormais toujours un écran où revenir — en général celui où vous étiez, sinon votre profil — et propose **Retour** même si le voyage ou la personne en question n’existe plus.",
            "**Les liens partagés s’ouvrent dans l’application.** Un lien vers un voyage ou un profil l’ouvre désormais dans Ntripi quand l’application est installée — après connexion, si vous étiez déconnecté. Sans l’application, la page la propose, ou **Voir l’itinéraire complet** pour vous connecter et l’ouvrir sur le web.",
            "**Une réponse claire quand un voyage ne peut pas s’ouvrir.** Un lien vers un voyage que vous n’avez pas le droit de voir, ou qui a été supprimé, le dit désormais — avec un moyen de revenir en arrière — au lieu d’une erreur qui proposait de réessayer.",
            "**Les liens vers des voyages privés ne montrent rien dans une conversation.** L’aperçu d’un voyage partagé avec les abonnés ou des personnes précises n’affiche plus son titre, sa photo de couverture ni son propriétaire — seulement qu’il s’agit d’un voyage privé sur Ntripi.",
            "**Les pages partagées montrent un aperçu.** Sans compte, un lien montre le titre, la photo de couverture, l’évaluation et la description d’un voyage — ou le nom et la photo d’un profil — avec l’allure de l’application. Le reste est à une connexion gratuite, et l’écran de connexion dit ce qui attend.",
            "**Une nouvelle photo de couverture s’enregistre avec le reste.** Changer la couverture d’un voyage en même temps que son titre, sa devise ou sa meilleure période ne vous demande plus de recharger — tout est enregistré d’un coup.",
            "**Copier le lien seul.** La feuille de partage a une nouvelle ligne **Copier le lien**, qui copie le lien sans le nom du voyage, ses étapes ni sa durée. Sur le web, le bouton de partage la propose aussi.",
            "**Les liens partagés mènent là où vous êtes déjà.** Connecté à Ntripi dans votre navigateur, un voyage ou un profil partagé s’ouvre directement au lieu de son aperçu, et sur un téléphone la page propose **Ouvrir dans Ntripi**. La barre d’adresse de l’application web affiche désormais la page où vous êtes : recharger vous y laisse.",
            "**Organiser les étapes au même endroit.** En mode édition, **Organiser les étapes** (les quatre flèches) au-dessus des étapes transforme le voyage en rangées d’étapes. Faites glisser ou touchez une étape pour en faire l’alternative d’une autre piste, ou pour lui donner sa propre piste entre deux autres ; faites glisser le numéro d’une piste pour déplacer toute la piste. Rien ne change avant que vous touchiez **Enregistrer**, et les boutons séparés pour réorganiser et déplacer sur chaque étape ont disparu.",
            "**Le bouton Envoyer reste à portée de main.** En signalant un bug — et en signalant un contenu, en évaluant un voyage, en ajoutant un transit ou en contestant une décision — les boutons restent désormais en bas, au-dessus du clavier pendant la saisie, au lieu de sortir de l’écran. Le signalement d’un bug demande aussi d’abord ce qui ne va pas ; choisir une catégorie est facultatif.",
            "**Choisissez d’où part le trajet.** La flèche au-dessus des étapes demande maintenant d’où partir avant d’ouvrir Google Maps : **Depuis ma position**, pour l’itinéraire depuis l’endroit où vous êtes, ou **Depuis la première étape**, pour voir seulement le voyage.",
            "**Trouvez un lieu que connaît Google Maps, sans quitter Ntripi.** Dans la position d’une étape, l’onglet **Google Maps** cherche d’abord dans OpenStreetMap, puis dans Google Maps ; d’un lieu Google, Ntripi ne garde que son identifiant, et c’est vous qui nommez l’étape. Une recherche part quand vous appuyez sur **Rechercher**. Coller un lien fonctionne toujours, et Ntripi ne l’ouvre plus.",
            "**La carte du voyage, c’est son trajet.** La vue **Carte** montre désormais le trajet par les étapes affichées à l’écran, sur la carte de Google — lieux Google compris.",
            "**Le Fil et votre profil aux deux bouts de la barre.** La barre du bas se lit désormais Fil, Recherche, Itinéraires, Enregistrés, Profil, et l’onglet Profil affiche votre photo de profil une fois que vous en avez ajouté une.",
            "**Conditions et Politique de confidentialité mises à jour.** Elles couvrent désormais Google Maps, qui dessine une partie des cartes de Ntripi et sa recherche de lieux. Il vous sera demandé de les accepter une fois.",
            "**Supprimer votre compte sans l’application.** [ntripi.app/delete-account](/delete-account) envoie un lien à l’adresse de votre compte ; ouvrez-le et confirmez. Les Conditions et la Politique de confidentialité mises à jour disent ce qui reste ensuite — les avis gardent leur texte, sans votre nom — et il vous sera demandé de les accepter une nouvelle fois.",
            "**Les onglets passent sur le côté sur un grand écran.** Sur une tablette, ou dans une fenêtre de navigateur assez large, les cinq onglets s’affichent sur le côté gauche plutôt qu’en bas, et chaque écran reste centré, à une largeur confortable à lire. Les tablettes peuvent désormais être tournées à l’horizontale.",
            "**Les grands écrans tirent parti de leur place.** Les onglets sur le côté occupent toute la hauteur de l’écran. **Nouvel itinéraire** passe tout à droite, à l’écart de votre liste, et le titre **Mes itinéraires** partage sa ligne avec **Tous**, **Les miens** et **Partagés**. Sur un profil, le nom se place à côté des compteurs **Abonnés** et **Abonnements**, et **Passeport**, **Réside à** et **Parle** s’alignent sur une seule ligne, d’un bord à l’autre de l’écran. Quand la place manque, tout s’empile comme sur un téléphone.",
            "**Les images non autorisées sont aussi arrêtées sur le web.** Comme sur téléphone, une image qui enfreint manifestement les règles de la communauté est refusée dès que vous la choisissez, et la raison s’affiche. Une image dans un format que Ntripi ne peut pas ouvrir — une photo HEIC dans un navigateur web, par exemple — est nommée dès que vous la choisissez, au lieu de charger, et les images AVIF s’ouvrent désormais aussi dans le navigateur.",
            "**Appuyez sur la couverture d’un voyage pour la voir en entier.** Sur la page d’un voyage, appuyer sur la couverture l’ouvre en plein écran, comme la photo d’un profil — pincez ou appuyez deux fois pour zoomer.",
            "**Le lien Google Maps d’une étape ne mène qu’à Google Maps.** Une adresse Google qui renverrait les lecteurs vers un autre site est refusée, et celles déjà enregistrées sont supprimées. Les liens copiés depuis Google Maps fonctionnent comme avant.",
            "**Pas de liens dans ce que l’on écrit.** Titres, descriptions, notes, avis, noms et bios n’acceptent plus d’adresses web, d’adresses e-mail ni de noms de site — une ligne rouge indique quoi retirer — et une image écrite dans un texte n’est jamais affichée. Le lien Google Maps d’une étape, dans son propre champ, est le seul lien qui reste. La page publique d’un voyage affiche désormais le gras, les listes et les titres de sa description.",
            "**Des descriptions plus longues, et la place de dire pourquoi.** La description d’un voyage accepte désormais jusqu’à 10 000 caractères, et **Pourquoi cette période ?**, sous la meilleure période, jusqu’à 4 000, avec gras, listes et titres comme la description. Sur la page d’un voyage, elles se replient sur trois et deux lignes, avec **voir plus** pour la suite, et une note courte s’affiche mise en forme d’emblée. Près de la limite d’un texte, un compteur apparaît dessous, et au-delà Enregistrer attend — rien de ce que vous tapez ou collez n’est jamais coupé.",
            "**Dire combien de temps prend un voyage.** Sous la meilleure période, **Temps recommandé à passer** fixe le temps minimum que demande un voyage, sur les roues jours et heures. Il devient la durée du voyage sur sa page, sur les cartes et quand vous le partagez, affiché « 3j+ » — le total calculé à partir des étapes ne s’affiche que si aucun temps n’est fixé.",
            "**Le nom d’un voyage masqué reste hors de votre écran verrouillé.** Une notification sur un voyage masqué ou supprimé n’affiche plus son titre, pour personne — **Paramètres ▸ État du compte** indique de quel voyage il s’agit.",
            "**S’inscrire avec Google, vérifié comme le reste.** Le nom d’utilisateur tiré de votre adresse e-mail, votre nom Google et votre photo de profil passent les mêmes vérifications que ce que vous écrivez ou téléversez — un nom avec un point, comme `anna.paris`, devient `anna_paris` — et l’inscription aboutit toujours.",
            "**Les mots d’un lien Google Maps sont vérifiés aussi.** Ce qu’un lien recherche s’affiche sur la carte de l’étape : il suit donc les mêmes règles que le nom et les notes de l’étape.",
            "**Ordonner par distance.** À partir de trois pistes, le mode **Organiser les étapes** peut proposer un ordre selon la distance en ligne droite entre leurs localisations enregistrées. Vous le voyez d’abord, puis vous l’enregistrez ou l’annulez.",
            "**Plus rien de ce qu’on écrit n’est coupé.** Une note au niveau du voyage ou un avis trop long pour sa ligne se termine par « … » : touchez-le pour le lire en entier, et touchez n’importe où ailleurs pour le replier — un avis ouvert peut toujours être sélectionné et copié. Les noms, les titres de voyage et les lignes de transport passent à la ligne au lieu de déborder de l’écran, et un long titre agrandit la couverture du voyage. Replier un long texte ramène à son début. Aux plus grandes tailles de texte, les boutons de thème et de langue de l’écran d’inscription passent sous le logo.",
            "**Les dates précises se complètent.** Pour la meilleure période, choisissez le jour où commence une période et sa fin se remplit avec le dernier jour du mois ; choisissez la fin et le début se remplit avec le 1er — tant que vous n’avez pas choisi ce jour vous-même. Une période avec une date précise affiche désormais un jour aux deux bouts, comme « 15 juin – 31 août ».",
            "**Un signal plus court à l’ouverture et à la fermeture d’un voyage.** Le son est plus court, et la vibration n’est plus qu’une seule impulsion au lieu d’une série.",
            "**Appuyez sur la carte d’un voyage pour l’ouvrir dans Google Maps.** Dans la vue **Carte** d’un voyage, appuyer sur la carte fait désormais comme la flèche au-dessus des étapes : elle demande d’où partir, puis ouvre le trajet dans Google Maps. Une carte d’un seul lieu ouvre ce lieu.",
            "**Des roues que l’on sent tourner.** Sur Android, les roues du temps à passer d’une étape, de la durée d’un transport et du temps recommandé d’un voyage donnent désormais une légère impulsion à chaque cran, comme sur iPhone — sauf si les **retours haptiques** sont désactivés.",
            "**Les problèmes de connexion avec Google disent quoi faire.** Quand un téléphone ne peut pas utiliser la connexion avec Google, le message propose une autre façon d’entrer — votre mot de passe, l’e-mail de vérification ou un navigateur — au lieu de « réessayez » ; une connexion coupée par le réseau le dit, et une adresse e-mail que Google n’a pas vérifiée est expliquée dans votre langue.",
            "**Téléchargez Ntripi sur Google Play.** Sur un téléphone Android, chaque bouton de téléchargement de ntripi.app — y compris dans l’application web — ouvre désormais Ntripi sur Google Play. Sur un ordinateur, il mène aux boutons Google Play et App Store de la page d’accueil. Sur un iPhone, il indique que Ntripi arrive bientôt sur l’App Store, et ne demande plus votre e-mail ni votre numéro WhatsApp.",
            "**Politique de confidentialité mise à jour.** Elle indique "
            "désormais qui exploite Ntripi, combien de temps le journal "
            "de sécurité et les enregistrements de connexion sont "
            "conservés, et comment demander une copie de vos données ou "
            "une rectification : c’est gratuit, avec une réponse sous un "
            "mois.",
            "**Changez votre adresse e-mail dans l’application.** Profil "
            "▸ modifier ▸ Sécurité ▸ Adresse e-mail : un lien part vers "
            "la nouvelle adresse et un autre vers l’actuelle, et "
            "l’adresse change une fois les deux ouverts. Vous n’avez "
            "plus accès à l’ancienne boîte ? Le changement attend alors "
            "7 jours, et peut être annulé d’ici là. Une fois l’adresse "
            "changée, tous les appareils sont déconnectés, et l’ancienne "
            "adresse ne permet plus de se connecter, même avec Google.",
            "**Corrigez votre date de naissance dans l’application.** "
            "Profil ▸ modifier ▸ Sécurité ▸ Date de naissance : une "
            "personne examine chaque demande, et aucune preuve d’âge "
            "n’est jamais demandée.",
            "**Touchez une photo pour ouvrir le profil.** La photo d’une "
            "personne — sur un voyage, dans une notification, à côté d’une "
            "demande d’abonnement, sous **Qui peut modifier** — ouvre "
            "désormais son profil. Votre propre photo ouvre votre onglet "
            "**Profil**.",
            "**Le Fil s’ouvre sur Top.** Les voyages les mieux évalués "
            "d’abord ; **Récents** est juste à côté.",
            "**Mot de passe oublié répond aux comptes créés avec Google.** "
            "Au lieu de ne rien envoyer, il envoie un lien pour choisir un "
            "mot de passe — un tel compte n’en a pas besoin, mais peut en "
            "avoir un, par exemple pour un téléphone qui ne peut pas utiliser "
            "la connexion avec Google. Chaque e-mail de réinitialisation "
            "arrive désormais dans la langue de l’application.",
            "**Les dossiers de modération ont une fin.** Une fois un compte, "
            "un voyage ou un avis supprimé, les décisions de modération et les "
            "signalements le concernant, ainsi que les photos conservées comme "
            "preuves, sont supprimés au plus tard cinq ans après le dernier "
            "d’entre eux.",
        ),
    ),
    Release(
        version="0.3.0",
        date="2026-09-01",
        headline="Édition collaborative, notifications push et un centre d’aide",
        entries=(
            "**Invitez des personnes à modifier un voyage.** Un propriétaire peut désormais accorder l’accès en modification à d’autres comptes, une seule personne modifiant à la fois pour que le travail de personne ne soit écrasé.",
            "**Notifications push** sur iOS et Android, pour les abonnements, les évaluations, les enregistrements et les avis de modération.",
            "**Ce centre d’aide**, avec tout ce qui précède mis par écrit.",
        ),
    ),
)

ARTICLES: tuple[Article, ...] = (
    Article(
        slug="getting-started",
        title="Comment commencer à planifier un voyage dans Ntripi",
        summary="Créez un compte, découvrez les cinq onglets et construisez votre premier voyage en quelques minutes.",
        category="getting-started",
        schema=SCHEMA_HOWTO,
        intro="Ntripi est une application de voyage qui sert à construire des plans de voyage à partir d’étapes réelles — avec ce que coûte chacune, le temps qu’elle prend et comment on passe de l’une à l’autre — et à les partager avec qui vous voulez. Créez un compte, ouvrez l’onglet **Itinéraires** et ajoutez votre premier voyage.",
        blocks=(
            Block(
                anchor="create-an-account",
                heading="Créer un compte",
                kind=KIND_STEP,
                body="""Deux façons de s’inscrire : avec une adresse e-mail et un mot de passe, ou avec **Se connecter avec Google**. Les deux mènent au même endroit.

On vous demandera un nom affiché, un nom d’utilisateur et votre date de naissance. Ntripi impose un âge minimum de 16 ans. Votre date de naissance n’apparaît jamais sur votre profil et aucun autre utilisateur ne peut la voir.

Votre nom affiché peut être n’importe quoi, dans n’importe quelle langue, jusqu’à 50 caractères. Votre nom d’utilisateur est le `@nom` que les autres utilisent pour vous trouver, et c’est lui qui s’affiche si vous ne définissez jamais de nom affiché.

En vous inscrivant avec Google, on ne vous demande pas de nom d’utilisateur : il est tiré de votre adresse e-mail, de la partie avant le @. Un point qui le ferait ressembler à une adresse web devient un tiret bas — `anna.paris@…` devient `@anna_paris` —, et un nom contraire aux règles de la communauté est remplacé par un nom neutre, `@traveler`. Votre nom Google et votre photo de profil sont repris aussi, et vérifiés comme tout ce que vous écrivez ou téléversez ; ce qui ne passe pas est laissé de côté, et vous pouvez ajouter les vôtres sur votre profil.""",
            ),
            Block(
                anchor="verify-your-email",
                heading="Vérifier votre adresse e-mail",
                kind=KIND_STEP,
                body="""Certaines actions restent bloquées tant que votre adresse e-mail n’est pas vérifiée : créer un voyage, en évaluer un, et suivre des personnes. Cela évite que des comptes jetables pèsent sur les évaluations.

Cherchez le lien de vérification dans votre boîte de réception. Si vous vous êtes inscrit avec Google en utilisant la même adresse, se connecter avec Google la vérifie pour vous — une bannière sur votre profil vous le propose.""",
            ),
            Block(
                anchor="the-five-tabs",
                heading="S’orienter : les cinq onglets",
                kind=KIND_STEP,
                body="""La barre du bas comporte cinq onglets. De gauche à droite :

- **Fil** — les voyages publics de tout le monde, dans l’ordre **Top** et **Récents**.
- **Recherche** — trouve des *personnes*, pas des voyages. Cherchez par nom d’utilisateur.
- **Itinéraires** — les voyages qui vous appartiennent, plus ceux que l’on vous a invité à modifier.
- **Enregistrés** — les voyages que vous avez mis en favori.
- **Profil** — votre propre profil, et l’icône d’engrenage qui ouvre tous les paramètres. Une fois votre photo de profil ajoutée, l’onglet l’affiche.

Sur un grand écran — une tablette, ou une fenêtre de navigateur assez large — ces cinq onglets passent sur le côté gauche, de haut en bas.

La cloche à côté de l’engrenage, sur votre profil, ouvre vos notifications.""",
            ),
            Block(
                anchor="build-your-first-trip",
                heading="Construire votre premier voyage",
                kind=KIND_STEP,
                body="""Ouvrez **Itinéraires** et appuyez sur **+**. Donnez un titre au voyage et choisissez la devise dans laquelle vous noterez les coûts, puis commencez à ajouter des étapes.

Les nouveaux voyages ne sont visibles que par **vous seul** tant que vous ne changez rien, donc expérimenter ne présente aucun risque. Voir [comment planifier un itinéraire de voyage](/help/plan-a-trip-itinerary) pour le parcours complet.""",
            ),
            Block(
                anchor="where-to-get-help",
                heading="Obtenir de l’aide dans l’application",
                body="""La plupart des champs de formulaire ont une petite icône **?** à côté de leur libellé. Appuyer dessus explique à quoi sert ce champ, sans quitter l’écran — c’est le moyen le plus rapide de comprendre un champ que vous n’avez jamais utilisé.

**Paramètres ▸ Centre d’aide** rassemble les questions courantes et les moyens de nous contacter. Si quelque chose est cassé, voir [comment signaler un bug](/help/contact).""",
            ),
        ),
        keywords=(
            "inscription",
            "s’inscrire",
            "créer un compte",
            "nouveau compte",
            "première fois",
            "débutant",
            "découverte",
            "bases",
            "démarrer",
            "commencer",
            "prise en main",
        ),
        related=("plan-a-trip-itinerary", "share-an-itinerary-privately"),
        updated="2026-12-09",
        cta="Envie de planifier quelque chose ? Lancez votre premier voyage.",
    ),
    Article(
        slug="plan-a-trip-itinerary",
        title="Comment planifier un itinéraire de voyage, étape par étape",
        summary="Construisez un itinéraire avec de vraies étapes, des coûts, du temps et des transits — d’un voyage vide à un voyage partageable.",
        category="getting-started",
        schema=SCHEMA_HOWTO,
        intro="Un voyage dans Ntripi est une liste ordonnée d’étapes. Chaque étape est un lieu réel avec une position, un coût approximatif et le temps que vous comptez y passer. Entre les étapes, vous notez comment vous vous déplacez. Construisez-le en quatre passages : créer le voyage, ajouter les étapes, les relier, puis choisir qui peut le voir.",
        blocks=(
            Block(
                anchor="create-the-trip",
                heading="Créer le voyage",
                kind=KIND_STEP,
                body="""Dans l’onglet **Itinéraires**, appuyez sur **+**. Il faut un titre pour démarrer ; tout le reste peut attendre.

- **Titre** — ce qu’est le voyage. « Quatre jours à Marrakech » vaut mieux que « Maroc ».
- **Devise** — chaque coût que vous notez l’utilise, pour que le total ait un sens. Choisissez celle que vous allez réellement dépenser.
- **Image de couverture** — facultative, et vous pouvez l’ajouter plus tard. C’est ce que les gens voient dans le fil et dans un lien partagé.
- **Meilleure période** — les mois où ce voyage fonctionne et, sous **Pourquoi cette période ?**, vos raisons : météo, fêtes, affluence. Jusqu’à 4 000 caractères, avec gras, listes et titres, comme la description. Touchez une période sous **Périodes** pour ses **Dates précises** : choisissez le jour où elle commence et la fin se remplit avec le dernier jour de son mois, ou choisissez la fin et le début se remplit avec le 1er — tant que vous n’avez pas choisi ce jour vous-même.
- **Temps recommandé à passer** — le temps minimum que demande le voyage, sur les roues jours et heures. C’est la durée du voyage partout où elle s’affiche, sous la forme « 3j+ » ; remettez chaque roue à zéro pour le retirer.
- **Description** — elle s’écrit sur la page du voyage une fois créé : en mode modification, appuyez sur **Description**. Jusqu’à 10 000 caractères ; les lecteurs en voient les trois premières lignes et touchent **voir plus** pour la suite.""",
            ),
            Block(
                anchor="add-stops",
                heading="Ajouter vos étapes",
                kind=KIND_STEP,
                body="""Appuyez sur **+** à l’intérieur du voyage pour ajouter une étape. Une étape contient :

- **Nom et adresse** — comment s’appelle le lieu.
- **Position** — cherchez le lieu (d’abord dans OpenStreetMap, puis dans Google Maps), choisissez un point sur la carte, ou collez un lien Google Maps.
- **Type de lieu** — manger et boire, dormir, visites, nature, achats, etc. C’est ce qui dessine la bonne icône sur la carte et dans la liste.
- **Coût** — approximativement ce que cela coûte par personne. Laissez vide ou marquez-le gratuit.
- **Temps à prévoir** — combien de temps compter. C’est ce qui rend un plan réaliste plutôt qu’optimiste.
- **Notes** — tout ce dont vous voulez vous souvenir.

Ajoutez les étapes dans l’ordre où vous les visiterez. Pour changer l’ordre plus tard, touchez **Organiser les étapes** au-dessus d’elles en mode édition.""",
            ),
            Block(
                anchor="connect-the-stops",
                heading="Noter comment vous passez d’une étape à l’autre",
                kind=KIND_STEP,
                body="""Entre deux étapes, vous pouvez ajouter un **transit** : comment vous voyagez, combien de temps cela prend et ce que cela coûte.

Un transit peut comporter plusieurs trajets — un bus jusqu’à la gare, puis un train — et chaque trajet peut porter le numéro de ligne et la direction, c’est-à-dire exactement le détail dont on ne se souvient pas le jour même.""",
            ),
            Block(
                anchor="add-warnings-and-tips",
                heading="Ajouter des avertissements et des conseils",
                kind=KIND_STEP,
                body="""Toute étape, et le voyage dans son ensemble, peut porter de courtes notes de quatre sortes : **conseil**, **prudence**, **éviter** et **info**. Elles s’affichent en pastilles colorées, donc difficiles à manquer.

C’est là que « acheter les billets à l’avance » et « l’entrée nord est fermée » ont leur place — les choses qu’un simple itinéraire ne dit jamais.""",
            ),
            Block(
                anchor="choose-who-sees-it",
                heading="Choisir qui peut le voir",
                kind=KIND_STEP,
                body="""Les nouveaux voyages démarrent en **moi uniquement**. Quand vous êtes prêt, ouvrez les paramètres du voyage et choisissez l’un des quatre niveaux — public, abonnés, personnes précises, ou vous seul.

Voir [comment partager un voyage sans le rendre public](/help/share-an-itinerary-privately) pour ce que chaque niveau signifie en pratique.""",
            ),
        ),
        keywords=(
            "planificateur de voyage",
            "itinéraire de voyage",
            "itinéraires",
            "jour par jour",
            "planifier des vacances",
            "organiser un voyage",
            "parcours",
            "programme",
            "étapes",
            "budget",
            "coût",
            "planification",
            "durée du voyage",
        ),
        related=("plan-alternative-options", "share-an-itinerary-privately", "getting-started"),
        updated="2026-12-07",
        cta="Planifiez votre propre itinéraire — comptez une dizaine de minutes.",
    ),
    Article(
        slug="app-map",
        title="Les écrans et les icônes de Ntripi, expliqués",
        summary="Une visite guidée des cinq onglets, de l’écran d’itinéraire et des icônes que vous croiserez en chemin.",
        category="getting-started",
        intro="Ntripi a cinq onglets — en bas, ou sur le côté sur un grand écran — et très peu d’habillage autour. Presque tout ce que vous pouvez changer se trouve soit derrière l’engrenage de votre profil, soit derrière un appui long sur l’élément lui-même. Cette page nomme chaque chose.",
        blocks=(
            Block(
                anchor="bottom-nav",
                heading="Les cinq onglets",
                kind=KIND_DIAGRAM,
                body="""1. **Fil** — les voyages publics de tout le monde, dans l’ordre **Top** et **Récents**.
2. **Recherche** — trouve des **personnes**, pas des voyages. Cherchez par nom d’utilisateur. Les voyages publics se découvrent plutôt dans le Fil.
3. **Itinéraires** — les voyages qui vous appartiennent, et une seconde vue pour ceux que d’autres vous ont invité à modifier.
4. **Enregistrés** — les voyages mis en favori, avec un champ de filtre.
5. **Profil** — votre propre profil ; l’onglet affiche votre photo de profil une fois que vous en avez ajouté une. L’engrenage ouvre tous les paramètres ; la cloche à côté ouvre vos notifications.

Appuyer sur l’onglet où vous êtes déjà vous ramène en haut de celui-ci, c’est le moyen le plus rapide de sortir d’un écran profond.

Sur un grand écran — une tablette, ou une fenêtre de navigateur avec de la place des deux côtés de la page — la barre passe sur le côté gauche, avec les mêmes cinq onglets de haut en bas.""",
            ),
            Block(
                anchor="itinerary-screen",
                heading="Lire un itinéraire",
                kind=KIND_DIAGRAM,
                body="""1. **La pastille de visibilité** sous le titre — qui peut ouvrir ce voyage. Appuyez dessus (en tant que propriétaire) pour la changer.
2. **Une deuxième colonne** signifie que ces deux étapes sont des alternatives l’une de l’autre, pas une suite. Voir [comment prévoir deux options pour la même journée](/help/plan-alternative-options).
3. **Une ligne de transit** entre deux étapes — comment aller de l’une à l’autre, et en combien de temps.
4. **Une pastille colorée** sur une étape est une note : conseil, prudence, éviter ou info.
5. **La ligne d’évaluation** — la moyenne et le nombre de personnes qui ont évalué. Les moyennes apparaissent à partir de trois évaluations.""",
            ),
            Block(
                anchor="icons",
                heading="Les icônes que vous croiserez",
                body="""| Icône | Ce qu’elle fait |
|---|---|
| **?** | Explique le champ à côté, sans quitter l’écran |
| Marque-page | Enregistre le voyage dans votre onglet Enregistrés |
| Crayon | Modifier — affiché seulement si vous en avez le droit |
| Drapeau | Nous le signaler |
| Engrenage | Paramètres, sur votre propre profil |
| Cloche | Notifications, avec un point quand il y a du nouveau |

Le **?** vaut la peine d’être connu : presque chaque champ de chaque formulaire en a un, et c’est plus rapide que de venir ici.""",
            ),
            Block(
                anchor="long-press",
                heading="Les raccourcis par appui long",
                body="""Garder le doigt sur une partie d’un voyage qui vous appartient mène directement à la modification de cette partie — le titre, la couverture, une étape, une note. Cela évite de repasser par l’écran de modification.

Sur le voyage de quelqu’un d’autre, le même geste propose de signaler ou de bloquer. Les deux ne se chevauchent jamais, vous ne pouvez donc pas signaler votre propre voyage par accident ni modifier celui d’un autre.""",
            ),
        ),
        keywords=(
            "icônes",
            "boutons",
            "menu",
            "navigation",
            "onglets",
            "où se trouve",
            "à quoi sert ce bouton",
            "interface",
            "disposition",
            "écrans",
            "barre latérale",
            "tablette",
            "ipad",
        ),
        related=("getting-started", "app-settings"),
        updated="2026-11-07",
        cta="Voyez par vous-même — ouvrez Ntripi.",
    ),
    Article(
        slug="plan-alternative-options",
        title="Comment prévoir deux options pour la même journée",
        summary="Placez des lieux alternatifs côte à côte dans un même voyage, pour qu’un jour de pluie ou un autre budget n’exige pas un second plan.",
        category="building",
        schema=SCHEMA_HOWTO,
        intro="La plupart des planificateurs imposent un lieu par créneau. Ntripi vous laisse empiler des **alternatives côte à côte** : deux ou trois lieux qui occupent le même point du voyage, pour que celui qui voyage choisisse le jour même. En interne, ces colonnes s’appellent des **pistes**.",
        blocks=(
            Block(
                anchor="what-a-track-is",
                heading="Ce qu’est une piste",
                body="""Une **piste** est une colonne verticale d’étapes qui sont des alternatives les unes des autres. Un voyage à une seule piste est un itinéraire linéaire ordinaire. Ajoutez une deuxième piste au même endroit et vous avez deux façons de passer cette partie du voyage.

Les pistes servent chaque fois que la réponse est « ça dépend » :

- **Météo** — une option en extérieur et une en intérieur.
- **Budget** — le restaurant cher et le bon pas cher.
- **Énergie** — la longue randonnée et la petite balade.
- **Goûts** — le musée pour une moitié du groupe et le marché pour l’autre.""",
            ),
            Block(
                anchor="add-an-alternative",
                heading="Ajouter une alternative",
                kind=KIND_STEP,
                body="""Ouvrez le voyage et trouvez l’étape à laquelle vous voulez une alternative. Utilisez la commande d’ajout à côté d’elle et choisissez de placer la nouvelle étape dans une **nouvelle piste** plutôt qu’après l’existante.

Les deux étapes sont maintenant côte à côte. Aucune n’est la « vraie » — elles sont à égalité, et quiconque lit le voyage voit les deux.""",
            ),
            Block(
                anchor="move-a-stop",
                heading="Déplacer une étape vers une autre piste",
                kind=KIND_STEP,
                body="""Une étape peut changer de piste après coup, vous n’êtes donc pas prisonnier de l’ordre dans lequel vous avez ajouté les choses. En mode édition, touchez **Organiser les étapes** (les quatre flèches) au-dessus des étapes : le voyage devient des rangées d’étapes, une rangée par piste. Faites glisser une étape par sa poignée, ou touchez-la puis touchez sa nouvelle place :

- **sur une autre piste** pour en faire une des alternatives de cette piste ;
- **entre deux pistes** pour lui donner sa propre piste à cet endroit.

Rien n’est enregistré avant que vous touchiez **Enregistrer**. Une piste n’existe que tant qu’elle contient au moins une étape. Déplacez ou supprimez la dernière étape et la colonne vide disparaît d’elle-même — il n’y a rien à ranger.""",
            ),
            Block(
                anchor="reorder",
                heading="Réorganiser les pistes et les alternatives",
                kind=KIND_STEP,
                body="Dans ce même mode, faites glisser le numéro d’une piste pour déplacer toute la piste, alternatives comprises, ou déposez une étape sur une autre étape de sa piste pour changer l’alternative qui vient en premier. Tout attend **Enregistrer** : vous pouvez essayer un ordre et y renoncer avec ✕. La première piste d’un voyage est traitée comme le point de départ et la dernière comme la destination, c’est ce que la carte relie.",
            ),
            Block(
                anchor="order-by-distance",
                heading="Ordonner les pistes par distance",
                kind=KIND_STEP,
                body="""À partir de trois pistes, le mode **Organiser les étapes** propose **Ordonner par distance** : un ordre où chaque piste est suivie de la plus proche, mesuré en ligne droite entre les localisations enregistrées des étapes. Quand cela change la réponse, Ntripi demande si la première piste doit rester la première, si la dernière doit rester la dernière, et si les étapes reliées par un transit doivent rester ensemble. Une première piste sans localisation enregistrée reste la première.

Sur un long voyage, le calcul de l’ordre peut prendre un moment ; **Annuler**, juste à côté, l’arrête. Vous voyez l’ordre proposé avant que rien ne change : combien de pistes bougent, et **avant : 4** à côté de chaque piste déplacée. **Enregistrer** l’enregistre ; **Annuler** laisse le voyage tel qu’il était.

Seules les étapes placées par une recherche OpenStreetMap, une épingle sur la carte ou des coordonnées saisies ont une localisation enregistrée. Une étape choisie dans Google Maps, ou enregistrée comme lien Google Maps, reste juste après l’étape qui la précède. La distance est une ligne droite, pas la route : Ntripi n’affiche donc aucun kilomètre, seulement l’ordre.""",
            ),
            Block(
                anchor="transport-warning",
                heading="Pourquoi insérer une piste déclenche parfois un avertissement",
                body="""Un transit se note entre deux pistes *voisines*. Si vous insérez une nouvelle piste entre deux qui sont déjà reliées par un transit, cette liaison n’a plus où se loger — les deux pistes ne sont plus voisines.

Ntripi demande confirmation plutôt que de supprimer discrètement le transit que vous avez saisi. Confirmez, et la liaison concernée est supprimée ; annulez, et rien ne change.

L’organisation fonctionne de la même façon : si un déplacement sépare deux pistes reliées par un transit, ce transit est signalé pendant que vous organisez, et **Enregistrer** demande confirmation avant de le supprimer.""",
            ),
        ),
        keywords=(
            "organiser",
            "réorganiser",
            "déplacer",
            "glisser",
            "parallèle",
            "piste",
            "pistes",
            "alternative",
            "alternatives",
            "options",
            "facultatif",
            "plan b",
            "solution de repli",
            "branche",
            "colonne",
            "au choix",
            "jour de pluie",
            "météo",
            "choix",
            "ordonner par distance",
            "distance",
            "itinéraire le plus court",
            "optimiser",
            "plus proche",
            "trier les étapes",
            "point de départ",
            "point d'arrivée",
        ),
        related=("plan-a-trip-itinerary", "getting-started"),
        updated="2026-11-15",
        cta="Planifiez un voyage avec de vraies alternatives, pas une seule ligne fragile.",
    ),
    Article(
        slug="add-places-to-an-itinerary",
        title="Comment ajouter des lieux, des coûts et du temps à un plan de voyage",
        summary="Tout ce qu’une étape peut contenir — ce que c’est, où c’est, ce que cela coûte et combien de temps prévoir.",
        category="building",
        schema=SCHEMA_HOWTO,
        intro="Une étape est un lieu où vous serez vraiment. Au-delà de son nom, les deux champs qui rendent un plan utilisable sont le **coût** et le **temps à prévoir** — ce sont eux qui transforment une liste de lieux en quelque chose que l’on peut budgéter et faire tenir dans une journée.",
        blocks=(
            Block(
                anchor="add-a-stop",
                heading="Ajouter une étape",
                kind=KIND_STEP,
                body="""Ouvrez le voyage et appuyez sur **+**. Donnez au lieu un nom — celui que vous diriez à voix haute, pas son intitulé officiel — et une adresse si vous en avez une.

Les étapes s’ajoutent dans l’ordre de visite. Pour les mettre dans un autre ordre plus tard, touchez **Organiser les étapes** au-dessus d’elles en mode édition.""",
            ),
            Block(
                anchor="place-type",
                heading="Choisir un type de lieu",
                kind=KIND_STEP,
                body="""Le type de lieu dessine la bonne icône dans la liste, pour qu’une journée se lise d’un coup d’œil. Il y en a onze :

- **Manger & Boire** · **Dormir** · **Acheter**
- **Apprendre & Voir** · **Site** · **Divertissement**
- **Jouer & Regarder** · **Nature** · **Soins & Bains**
- **Prier** · **Transport**

C’est facultatif. Une étape sans type fonctionne quand même ; elle ressemble simplement à toutes les autres étapes sans type.""",
            ),
            Block(
                anchor="cost",
                heading="Noter ce que cela coûte",
                kind=KIND_STEP,
                body="""Saisissez le coût approximatif **par personne**, dans la devise du voyage. Une approximation suffit — ce qui compte, c’est le total à la fin, pas une facture.

Si un lieu est gratuit, marquez-le gratuit plutôt que de laisser le champ vide. Vide signifie « je ne me suis pas renseigné », et la différence compte pour qui lit votre plan.""",
            ),
            Block(
                anchor="time-to-spend",
                heading="Noter combien de temps prévoir",
                kind=KIND_STEP,
                body="""C’est le champ qui empêche un plan d’être un fantasme. Quatre sites en un après-midi paraît raisonnable en liste et devient impossible une fois que chacun porte quatre-vingt-dix minutes.

Prévoyez le temps que vous voudriez vraiment y passer, pas le minimum en lequel c’est faisable.

Les temps des étapes s’additionnent pour donner la durée du voyage, options prévues pour un même moment comprises. Si vous savez mieux combien de temps demande le voyage, renseignez son **Temps recommandé à passer** : c’est lui qui s’affiche alors, sous la forme « 3j+ ».""",
            ),
            Block(
                anchor="notes",
                heading="Ajouter vos propres notes",
                body="""Le champ notes est du texte libre — références de réservation, quoi commander, quelle entrée utiliser, pourquoi vous avez choisi ce lieu plutôt que celui d’à côté.

Pour un avertissement qui doit être difficile à manquer plutôt que lu en passant, utilisez plutôt [une note conseil ou prudence](/help/travel-notes-and-warnings) : celles-ci s’affichent en pastilles colorées.

Une note ne peut pas contenir de lien — ni adresse web, ni adresse e-mail, ni nom de site comme booking.com. Nommez plutôt le lieu en toutes lettres : le seul lien qu’accepte une étape est son lien Google Maps, dans un champ à part.""",
            ),
        ),
        keywords=(
            "étape",
            "étapes",
            "lieu",
            "lieux",
            "ajouter",
            "budget",
            "prix",
            "durée",
            "combien de temps",
            "catégorie",
            "restaurant",
            "hôtel",
            "musée",
        ),
        related=("plan-a-trip-itinerary", "add-locations-from-google-maps", "travel-notes-and-warnings"),
        updated="2026-12-07",
        cta="Lancez un voyage et ajoutez votre première étape.",
    ),
    Article(
        slug="add-locations-from-google-maps",
        title="Comment ajouter un lieu depuis Google Maps",
        summary="Cherchez dans OpenStreetMap, puis dans Google Maps s’il ne trouve rien, ou collez un lien Maps. De Google, Ntripi ne garde que l’identifiant du lieu.",
        category="building",
        schema=SCHEMA_HOWTO,
        intro="Une étape peut obtenir sa position de trois façons : la chercher — d’abord dans OpenStreetMap, puis dans Google Maps quand OpenStreetMap ne connaît pas le lieu —, coller un lien Google Maps, ou placer le point sur la carte de Ntripi. Chercher est souvent le plus rapide, sans quitter l’application pour copier un lien.",
        blocks=(
            Block(
                anchor="search-google-maps",
                heading="Chercher dans OpenStreetMap, puis dans Google Maps",
                kind=KIND_STEP,
                body="""Dans la position de l’étape, ouvrez l’onglet **Google Maps**, saisissez le lieu et appuyez sur **Rechercher**. Ntripi cherche d’abord dans OpenStreetMap. Quand OpenStreetMap ne trouve rien, Ntripi interroge Google Maps de lui-même ; vous pouvez aussi toucher **Rechercher dans Google Maps** sous les résultats d’OpenStreetMap. Les suggestions de Google suivent alors votre saisie.

Choisissez une suggestion et le lieu apparaît sur la carte de Google. Pour en choisir une autre, touchez le champ de recherche : la liste revient. **Saisissez vous-même le nom de l’étape** : de Google, Ntripi ne garde que l’identifiant du lieu et les mots que vous avez cherchés — jamais le nom ni l’adresse de Google.""",
            ),
            Block(
                anchor="paste-a-link",
                heading="Ou collez un lien Google Maps",
                kind=KIND_STEP,
                body="""Collez l’URL dans le champ de lien sous la recherche. Ntripi garde le lien tel que vous l’avez collé et ne l’ouvre pas : saisissez donc vous-même le nom de l’étape.

Un lien long copié depuis votre navigateur peut apparaître sur la carte du voyage. Un lien de partage court (maps.app.goo.gl) ne le peut pas — il ne dit pas de quel lieu il s’agit — et Ntripi vous propose plutôt de chercher le lieu. Seuls les liens créés par Google Maps lui-même sont acceptés, comme ceux que copie son bouton Partager. Un lien vers autre chose est refusé plutôt que stocké et ignoré en silence — tout comme une adresse Google qui renverrait les lecteurs vers un autre site.

Les mots d’un lien — ce qu’il recherche, le nom d’un lieu — s’affichent sur la carte de l’étape : ils sont donc vérifiés comme le texte de l’étape.""",
            ),
            Block(
                anchor="pick-on-the-map",
                heading="Ou placez le point vous-même",
                kind=KIND_STEP,
                body="""Basculez sur les coordonnées et ouvrez le sélecteur de carte. Déplacez et zoomez jusqu’à l’endroit voulu : le point au centre est ce qui sera enregistré.

C’est la meilleure option pour un lieu absent de Maps — un point de vue, un départ de sentier, une plage sans nom.""",
            ),
            Block(
                anchor="locate-me",
                heading="Centrer la carte sur votre position",
                kind=KIND_STEP,
                body="""Le bouton de localisation centre la carte sur votre position actuelle, ce qui évite de traverser un continent pour retrouver la ville où vous vous trouvez.

Il demande l’autorisation de localisation la première fois. **Refuser ne bloque rien** — la carte s’ouvre simplement ailleurs et vous vous déplacez jusqu’où vous voulez. Voir [quelles autorisations Ntripi demande](/help/permissions).""",
            ),
            Block(
                anchor="opening-in-maps",
                heading="Ouvrir une étape, ou tout le voyage, dans votre application de cartes",
                body="""Une étape qui a une position propose de s’ouvrir dans l’application de cartes que vous avez installée, pour obtenir l’itinéraire le jour même sans rien retaper. Un lieu trouvé dans Google Maps, ou enregistré comme lien, s’ouvre dans Google Maps.

La flèche au-dessus des étapes ouvre tout le voyage dans Google Maps, la seule application de cartes qui accepte plusieurs étapes à la fois, et demande d’où partir. **Depuis ma position** vous donne l’itinéraire depuis l’endroit où vous êtes, par les étapes du voyage — c’est Google Maps qui trouve où vous êtes, Ntripi ne demande donc jamais votre position. **Depuis la première étape** montre seulement le voyage, de sa première étape à la dernière. Là où le voyage propose des alternatives, le trajet passe par celle affichée à l’écran. Google Maps accepte jusqu’à 10 étapes depuis votre position et 11 depuis la première étape ; un voyage plus long s’ouvre avec ses premières étapes et la dernière, et Ntripi vous le signale.

La vue **Carte** d’un voyage montre ce même trajet sur la carte de Google, par les étapes affichées à l’écran. Une étape qu’elle ne peut pas placer — un lien court — est laissée de côté, et la carte indique combien. Appuyer sur la carte ouvre le voyage dans Google Maps, comme la flèche ; une carte d’un seul lieu ouvre ce lieu.""",
            ),
            Block(
                anchor="place-not-found",
                heading="Quand Google ne trouve plus un lieu",
                body="""Google retire parfois un lieu — il a fermé, déménagé ou été fusionné avec un autre. Ntripi vérifie chaque lieu Google environ une fois par an. Quand l’un d’eux a disparu, la personne qui modifie le voyage le voit sur l’étape, avec **Rechercher à nouveau** et les anciens mots de recherche prêts ; les lecteurs peuvent toujours chercher ces mots dans Google Maps.""",
            ),
        ),
        keywords=(
            "google maps",
            "rechercher",
            "trouver un lieu",
            "saisie automatique",
            "identifiant du lieu",
            "lien",
            "coller",
            "lien court",
            "coordonnées",
            "gps",
            "point",
            "position",
            "sélecteur de carte",
            "latitude",
            "longitude",
            "itinéraire",
            "trajet",
            "navigation",
            "point de départ",
            "introuvable",
        ),
        related=("add-places-to-an-itinerary", "permissions"),
        updated="2026-12-07",
        cta="Placez votre première étape sur la carte.",
    ),
    Article(
        slug="plan-transport-between-stops",
        title="Comment prévoir les transports entre les étapes",
        summary="Notez comment vous passez d’un lieu au suivant — le mode, la durée, le coût et le numéro de ligne dont vous ne vous souviendrez pas.",
        category="building",
        schema=SCHEMA_HOWTO,
        intro="Entre deux étapes quelconques, vous pouvez noter un **transit** : comment vous voyagez, combien de temps cela prend et ce que cela coûte. Un transit peut comporter plusieurs trajets, si bien qu’un déplacement bus-puis-train reste une seule liaison plutôt que deux trous inexpliqués.",
        blocks=(
            Block(
                anchor="add-a-segment",
                heading="Ajouter une liaison",
                kind=KIND_STEP,
                body="""Entre deux étapes, utilisez la commande d’ajout de transport. Choisissez le mode — à pied, à vélo, bus, train, métro, taxi, voiture, ferry, avion — et donnez-lui une durée.

Le coût est par personne, dans la devise du voyage, et s’additionne au total du voyage à côté des étapes.""",
            ),
            Block(
                anchor="multiple-legs",
                heading="Ajouter plus d’un trajet",
                kind=KIND_STEP,
                body="""Un déplacement utilise rarement un seul véhicule. Ajoutez un trajet pour chaque partie — la marche jusqu’à l’arrêt, le bus, la correspondance, le train — et chacun garde son mode et sa durée.

La liaison affiche alors le vrai temps de porte à porte, c’est-à-dire le chiffre qui décide si l’après-midi tient debout.""",
            ),
            Block(
                anchor="line-and-direction",
                heading="Noter la ligne et la direction",
                kind=KIND_STEP,
                body="""Chaque trajet peut porter une ligne — `M4`, `Bus 12`, `RER B` — et une direction, c’est-à-dire le terminus affiché à l’avant du véhicule.

La direction est le détail qui compte le jour même. Savoir que vous voulez le M4 n’aide en rien sur un quai où les rames partent dans les deux sens.""",
            ),
            Block(
                anchor="leg-thoughts",
                heading="Ajouter vos réflexions sur un trajet",
                kind=KIND_STEP,
                body="""Chaque trajet a un champ **Réflexions** pour ce que vous diriez à un ami qui fait le même déplacement — dans quelle voiture monter pour être près de la sortie, où acheter le billet, un tarif qui vous a pris de court.

Les lecteurs les voient sous le trajet : entre les étapes sur le voyage, et sur les pages des deux étapes qu’il relie. Vous les y voyez aussi pendant que vous modifiez. Les plus longues se replient sur deux lignes avec **voir plus**.""",
            ),
            Block(
                anchor="orphaned-connections",
                heading="Pourquoi insérer une étape peut déclencher un avertissement",
                body="""Une liaison vit *entre deux voisines*. Si vous insérez une nouvelle colonne entre deux qui en ont déjà une, cette liaison n’a plus où se placer.

Ntripi demande confirmation plutôt que d’abandonner discrètement ce que vous avez saisi. Confirmez et la liaison concernée est supprimée ; annulez et rien ne change.""",
            ),
        ),
        keywords=(
            "transport",
            "transit",
            "bus",
            "train",
            "métro",
            "taxi",
            "marche",
            "voiture",
            "avion",
            "correspondance",
            "trajet",
            "liaison",
            "comment s’y rendre",
            "réflexions",
            "conseils",
        ),
        related=("add-places-to-an-itinerary", "plan-alternative-options"),
        updated="2026-10-10",
        cta="Cartographiez un déplacement, correspondances comprises.",
    ),
    Article(
        slug="travel-notes-and-warnings",
        title="Comment ajouter des avertissements et des conseils de voyage",
        summary="Quatre sortes de notes — conseil, prudence, éviter et info — qui s’affichent en pastilles colorées pour que personne ne passe à côté.",
        category="building",
        schema=SCHEMA_HOWTO,
        intro="Ce qui tourne mal en voyage est rarement dans le guide. Ntripi propose quatre types de notes — **conseil**, **prudence**, **éviter** et **info** — qui s’attachent à une seule étape ou au voyage entier et s’affichent en pastilles colorées, si bien qu’un lecteur les rencontre plutôt qu’il ne les découvre.",
        blocks=(
            Block(
                anchor="the-four-types",
                heading="À quoi sert chaque type",
                body="""- **Conseil** — faites ceci, et cela ira mieux. « Achetez le billet en ligne, la file dure une heure. »
- **Prudence** — ça va, mais faites attention. « Fréquenté le soir ; gardez votre sac devant vous. »
- **Éviter** — non. « La station de taxis devant surfacture ; marchez deux rues et hélez-en un. »
- **Info** — bon à savoir, rien à faire. « Fermé le mardi. »

Le type ne change que la couleur et le libellé, choisissez donc celui qu’un inconnu lirait comme vous l’entendiez.""",
            ),
            Block(
                anchor="add-to-a-stop",
                heading="Ajouter une note à une étape",
                kind=KIND_STEP,
                body="""Ouvrez l’étape et ajoutez-y une note. Elle appartient à ce lieu et le suit si vous réorganisez le voyage.

C’est là qu’a sa place tout ce qui concerne une entrée précise, une file, un horaire d’ouverture ou un danger local.""",
            ),
            Block(
                anchor="add-to-the-trip",
                heading="Ajouter une note au voyage entier",
                kind=KIND_STEP,
                body="""Depuis l’itinéraire lui-même, une note s’applique au voyage dans son ensemble — formalités de visa, saison, quelle carte SIM fonctionne, quoi emporter.

Les notes au niveau du voyage s’affichent près du haut, avant les étapes, parce qu’il faut généralement les lire avant de planifier une journée.

Une longue note au niveau du voyage n’affiche que sa première ligne — touchez-la pour la lire en entier ; touchez-la de nouveau, ou n’importe où ailleurs, pour la replier.""",
            ),
            Block(
                anchor="notes-vs-notes",
                heading="Notes colorées et champ notes",
                body="""Chaque étape a aussi un simple champ **notes**. Utilisez-le pour vos propres pense-bêtes — une référence de réservation, quoi commander.

Utilisez une note colorée pour tout ce sur quoi un lecteur doit *agir*. La différence tient à ce qu’il doit être facile ou non de passer outre.

Les lecteurs dont l’application est réglée sur une autre langue peuvent traduire les deux avec **Voir la traduction**.""",
            ),
        ),
        keywords=(
            "note",
            "notes",
            "avertissement",
            "avertissements",
            "conseil",
            "conseils",
            "astuce",
            "prudence",
            "éviter",
            "info",
            "annotation",
            "sécurité",
            "arnaque",
        ),
        related=(
            "add-places-to-an-itinerary", "plan-a-trip-itinerary",
            "read-trips-in-another-language",
        ),
        updated="2026-12-04",
        cta="Écrivez ce que vous auriez aimé qu’on vous dise.",
    ),
    Article(
        slug="trip-cover-photos",
        title="Comment ajouter une photo de couverture à votre voyage",
        summary="Choisissez une image de couverture, recadrez-la, et sachez ce qui est refusé avant de l’envoyer.",
        category="building",
        intro="La couverture est ce que les gens voient dans le fil et dans un lien partagé, elle travaille donc plus que n’importe quel autre champ. Seul le **propriétaire** du voyage peut la définir — une personne invitée à modifier peut changer le contenu, mais pas le visage public du voyage.",
        blocks=(
            Block(
                anchor="add-a-cover",
                heading="Ajouter ou changer la couverture",
                body="""Ouvrez l’écran de modification du voyage et appuyez sur la zone de couverture. Votre photothèque s’ouvre ; choisissez une image et recadrez-la au cadre.

Le recadrage est large, parce que c’est la forme qu’utilise un aperçu de lien. Une photo verticale perdra son haut et son bas, choisissez-en donc une dont le sujet est au milieu.""",
            ),
            Block(
                anchor="see-the-whole-cover",
                heading="Voir toute la couverture",
                body="""Sur la page d’un voyage, la couverture est rognée pour tenir dans l’espace au-dessus du titre. Appuyez dessus pour la voir en entier, en plein écran : pincez ou appuyez deux fois pour zoomer, et appuyez sur ✕ pour fermer. Toute personne qui peut ouvrir le voyage peut le faire, comme avec la photo d’un profil.""",
            ),
            Block(
                anchor="what-gets-refused",
                heading="Ce qui est refusé, et pourquoi",
                body="""Une image peut être refusée pour trois raisons :

- **Trop petite.** En dessous de 600 pixels sur son plus petit côté, elle paraîtra floue sur un écran moderne.
- **Un format non pris en charge.** JPEG, PNG, WebP et AVIF conviennent partout, tout comme GIF et BMP. Une image dans un autre format — une photo HEIC dans un navigateur web, par exemple — est écartée dès que vous la choisissez, avec un message qui nomme son format ; enregistrez-la en JPEG et choisissez-la de nouveau. Sur un téléphone, les photos HEIC sont converties pour vous.
- **Le contenu.** Les envois sont vérifiés automatiquement au regard des [règles de la communauté](/guidelines) avant d’être stockés. Une image qui les enfreint manifestement est refusée dès que vous la choisissez, sur téléphone comme sur le web ; les autres sont vérifiées à l’enregistrement.

Une photo refusée au moment d’enregistrer arrête tout l’enregistrement : rien n’en est conservé — ni vos autres modifications, ni un voyage que vous étiez en train de créer. L’écran reste tel que vous l’avez laissé : choisissez une autre photo, ou retirez-la, puis enregistrez de nouveau.

Si vous pensez qu’un refus était injustifié, [dites-le-nous](/help/contact).""",
            ),
            Block(
                anchor="what-we-strip",
                heading="Ce que Ntripi retire de votre photo",
                body="""Chaque image envoyée voit ses **métadonnées EXIF supprimées** avant d’être stockée. C’est le bloc de données cachées qu’un appareil photo attache — surtout les **coordonnées GPS du lieu de la prise de vue**, ainsi que le modèle de l’appareil et l’horodatage.

Cela vaut que le voyage soit public ou non, et ne peut pas être désactivé. Une photo de votre rue ne devrait pas publier votre rue.""",
            ),
            Block(
                anchor="no-cover",
                heading="Si vous n’en ajoutez pas",
                body="""Un voyage sans couverture reçoit un visuel de remplacement généré à partir de son parcours, il n’a donc jamais l’air cassé.

Mieux vaut tout de même en ajouter une vraie avant de partager publiquement : dans un fil de photographies, c’est le visuel de remplacement que l’on fait défiler.""",
            ),
        ),
        keywords=(
            "couverture",
            "photo",
            "image",
            "envoyer",
            "téléverser",
            "recadrer",
            "bannière",
            "vignette",
            "refusée",
            "trop petite",
            "non autorisée",
            "heic",
            "avif",
            "format",
            "plein écran",
            "agrandir",
            "zoom",
        ),
        related=("plan-a-trip-itinerary", "share-a-trip-link"),
        updated="2026-11-07",
        cta="Donnez un visage à votre voyage.",
    ),
    Article(
        slug="plan-a-trip-with-friends",
        title="Comment planifier un voyage à plusieurs",
        summary="Invitez des personnes à modifier un voyage, et comprenez pourquoi une seule d’entre elles peut écrire à la fois.",
        category="building",
        schema=SCHEMA_HOWTO,
        intro="Un voyage a un propriétaire et un nombre quelconque d’**éditeurs**. Un éditeur peut changer le contenu — étapes, transits, notes, titre — mais pas qui peut le voir, ni la couverture, ni la liste des éditeurs. Une seule personne modifie à la fois, pour que le travail de personne ne soit écrasé.",
        blocks=(
            Block(
                anchor="invite-an-editor",
                heading="Inviter quelqu’un à modifier",
                kind=KIND_STEP,
                body="""Ouvrez l’écran de modification du voyage et trouvez la liste des éditeurs. Ajoutez la personne par son nom d’utilisateur. Elle reçoit une notification qui nomme le voyage, ce qui est précisément ce qui lui permet de le retrouver — un voyage privé n’est dans aucun fil ni aucune recherche.

Seul le **propriétaire** peut ajouter ou retirer des éditeurs. Un éditeur ne peut pas en recruter d’autres : l’invitation est votre décision de confiance et ne s’accompagne pas du pouvoir de la transmettre.""",
            ),
            Block(
                anchor="cannot-see-it",
                heading="S’ils ne voient pas encore le voyage",
                kind=KIND_STEP,
                body="""Modifier suppose de pouvoir d’abord voir. Si vous invitez quelqu’un qui ne le peut pas, Ntripi demande s’il faut aussi lui donner l’accès, plutôt que d’échouer.

Répondre oui l’ajoute à la liste d’autorisation de ce voyage, et rien d’autre. Cela n’élargit jamais la visibilité du voyage — transformer « abonnés » en « personnes précises » couperait silencieusement tous les autres, cela reste donc une décision que vous prenez délibérément.

Si le voyage est réservé aux abonnés ou à vous seul, une liste d’autorisation n’y changerait rien : Ntripi propose alors **Changer la visibilité**, qui ouvre le réglage de qui peut voir le voyage. Choisissez-y, enregistrez, puis invitez la personne à nouveau.""",
            ),
            Block(
                anchor="one-at-a-time",
                heading="Pourquoi une seule personne peut modifier à la fois",
                body="""Quand vous ouvrez un voyage pour le modifier, vous le tenez. Toute autre personne voit **« quelqu’un d’autre est en train de modifier »** et peut lire mais pas enregistrer.

L’alternative, c’est deux personnes qui écrivent dans la même étape et l’une des deux qui perd tout sans qu’on le lui dise. Le maintien est bref — il est relâché quand vous partez, et il expire de lui-même si vous êtes distrait.

Une modification encore en cours d’enregistrement quand vous touchez ✓ est d’abord terminée : Ntripi indique qu’il enregistre et ne relâche le voyage qu’une fois la modification arrivée. Si elle échoue, vous restez en mode édition, avec la raison.

Si Ntripi se ferme pendant que vous modifiez — vous le fermez d’un geste, vous rechargez la page, ou votre téléphone le ferme —, la prochaine fois que vous ouvrez ce voyage, Ntripi le relâche d’abord, au lieu de vous dire que vous le modifiez sur un autre appareil.""",
            ),
            Block(
                anchor="taking-over",
                heading="Reprendre la main sur quelqu’un",
                kind=KIND_STEP,
                body="""Si le voyage est resté inactif un moment, toute personne pouvant le modifier peut le reprendre. En tant que propriétaire, vous pouvez toujours le reprendre — y compris depuis votre propre autre appareil, ce qui est la raison habituelle d’un blocage.

Reprendre la main est toujours une deuxième étape délibérée, jamais automatique.

Vous pouvez aussi reprendre la main depuis la page d’une étape. Touchez le crayon : si quelqu’un d’autre a le voyage, Ntripi vous dit qui, et propose **Reprendre** dès que vous en avez le droit. Modifier une étape depuis sa page lance la modification de tout le voyage : vous revenez donc au voyage toujours en cours de modification.""",
            ),
            Block(
                anchor="losing-the-lock",
                heading="Si quelqu’un reprend la main pendant que vous écrivez",
                body="""Une bannière apparaît et Enregistrer cesse de fonctionner. **Rien de ce que vous avez saisi n’est perdu** — chaque champ reste exactement tel que vous l’avez laissé, et vous pouvez toujours y sélectionner et copier.

Reprenez le voyage et enregistrez, ou copiez votre texte et collez-le quand l’autre personne a fini. Ntripi ne fermera pas l’écran et ne videra pas un champ à votre place, parce qu’à cet instant votre texte non enregistré en est la seule copie.""",
            ),
            Block(
                anchor="finding-shared-trips",
                heading="Retrouver un voyage que l’on a partagé avec vous",
                body="L’onglet **Itinéraires** comporte une seconde vue pour les voyages que l’on vous a invité à modifier. C’est le chemin durable pour y revenir — la notification qui l’a annoncé finit par disparaître, et un voyage privé n’apparaît dans aucun fil ni aucune recherche.",
            ),
        ),
        keywords=(
            "collaborer",
            "collaboration",
            "ensemble",
            "partagé",
            "éditeur",
            "éditeurs",
            "inviter",
            "groupe",
            "amis",
            "famille",
            "à plusieurs",
            "quelqu’un d’autre modifie",
            "verrou",
        ),
        related=("share-an-itinerary-privately", "plan-alternative-options", "troubleshooting"),
        updated="2026-10-15",
        cta="Planifiez votre prochain voyage avec ceux qui le feront.",
    ),
    Article(
        slug="share-an-itinerary-privately",
        title="Comment partager un itinéraire de voyage sans le rendre public",
        summary="Quatre niveaux de visibilité décident qui peut ouvrir un voyage — de tout internet à une poignée de personnes nommées.",
        category="sharing",
        schema=SCHEMA_FAQ,
        intro="Chaque voyage a l’un des quatre niveaux de visibilité, et vous pouvez le changer à tout moment. Les nouveaux voyages démarrent en **moi uniquement**. Pour partager avec un groupe précis sans publier, utilisez **personnes précises** et ajoutez-les par nom d’utilisateur.",
        blocks=(
            Block(
                anchor="the-four-levels",
                heading="Quels sont les quatre niveaux de visibilité ?",
                kind=KIND_FAQ,
                body="""- **Public** — n’importe qui peut l’ouvrir, y compris des personnes non connectées. Il peut apparaître dans le fil et être trouvé par les moteurs de recherche via son lien de partage.
- **Abonnés** — toutes les personnes qui vous suivent. Si votre compte est privé, cela ne concerne que les abonnés que vous avez acceptés.
- **Personnes précises** — seulement les noms d’utilisateur que vous ajoutez. Personne d’autre, quelle que soit la façon dont il a obtenu le lien.
- **Moi uniquement** — personne à part vous et ceux que vous avez désignés éditeurs.""",
            ),
            Block(
                anchor="share-with-a-few-people",
                heading="Comment partager avec quelques personnes seulement ?",
                kind=KIND_FAQ,
                body="""Réglez le voyage sur **personnes précises** et ajoutez-les par nom d’utilisateur. Envoyez-leur ensuite le lien de partage du voyage.

Le lien n’est pas un mot de passe secret — c’est l’adresse du voyage. L’accès est vérifié par rapport à votre liste chaque fois que quelqu’un l’ouvre, donc transférer le lien à une personne absente de la liste ne lui donne rien.""",
            ),
            Block(
                anchor="what-others-see",
                heading="Que voit une personne sans accès ?",
                kind=KIND_FAQ,
                body="""- **Sur le web** — un voyage partagé avec les **abonnés** ou des **personnes précises** affiche une page indiquant qu’il est privé, sans son titre, sa photo de couverture ni son propriétaire. Un voyage réglé sur **moi uniquement**, un voyage supprimé ou un lien qui ne mène nulle part affiche une page indiquant que le voyage n’est pas disponible : le lien ne révèle même pas que le voyage existe.
- **Dans l’application** — un voyage qu’elle n’a pas le droit d’ouvrir indique qu’elle ne peut pas l’ouvrir ; un voyage supprimé ou un lien cassé indique qu’il n’est pas disponible. Aucun des deux ne dit pourquoi.

Dans l’application, un profil qui vous a bloqué ressemble à un profil qui n’existe pas.""",
            ),
            Block(
                anchor="change-later",
                heading="Puis-je changer la visibilité plus tard ?",
                kind=KIND_FAQ,
                body="""Oui, à tout moment, dans les deux sens. Passer à un niveau plus restreint prend effet immédiatement — toute personne qui ne remplit plus les conditions cesse de pouvoir l’ouvrir.

Seul le propriétaire du voyage peut changer la visibilité. Une personne que vous avez invitée à modifier peut changer le contenu, mais pas qui le voit.""",
            ),
            Block(
                anchor="link-previews",
                heading="Qu’est-ce qui s’affiche quand je colle le lien quelque part ?",
                kind=KIND_FAQ,
                body="""Un voyage public génère une carte d’aperçu avec son image de couverture, son titre, son évaluation et le début de sa description.

Un voyage qui n’est pas public ne génère qu’une carte neutre indiquant qu’il s’agit d’un voyage privé sur Ntripi — sans titre, photo de couverture ni propriétaire. En montrer davantage exposerait le voyage à tout le monde dans la conversation, y compris à ceux qui ne peuvent pas l’ouvrir.""",
            ),
        ),
        keywords=(
            "privé",
            "en privé",
            "visibilité",
            "qui peut voir",
            "public",
            "abonnés",
            "restreint",
            "moi uniquement",
            "masquer",
            "caché",
            "secret",
            "lien de partage",
            "autorisations",
            "amis seulement",
            "inviter",
            "impossible d’ouvrir",
            "pas disponible",
        ),
        related=("plan-a-trip-itinerary", "plan-alternative-options"),
        updated="2026-11-08",
        cta="Planifiez un voyage et partagez-le exactement avec les personnes visées.",
    ),
    Article(
        slug="share-a-trip-link",
        title="Comment partager votre voyage sous forme de lien",
        summary="Envoyez un voyage par un lien — il s’ouvre dans l’application si la personne l’a, sinon en aperçu, avec un moyen d’entrer.",
        category="sharing",
        intro="Chaque voyage a une adresse web. Partager, c’est simplement l’envoyer — le lien est l’emplacement du voyage, pas un mot de passe, et l’accès est revérifié par rapport à votre [réglage de visibilité](/help/share-an-itinerary-privately) chaque fois que quelqu’un l’ouvre.",
        blocks=(
            Block(
                anchor="get-the-link",
                heading="Obtenir le lien",
                body="""Ouvrez le voyage et utilisez l’action de partage. La feuille de partage de votre appareil apparaît, le lien peut donc partir vers n’importe quelle application — messages, e-mail, notes — précédé du nom du voyage, de son nombre d’étapes et de sa durée. **Copier le lien**, dans cette même feuille, copie le lien seul, prêt à être collé où vous voulez.

Sur le web, l’action de partage propose **Copier le lien** et **Partager via…** — ou, dans un navigateur sans feuille de partage, copie directement le lien.

Si la personne à qui vous l’envoyez a Ntripi, le lien ouvre le voyage dans l’application — après connexion, si elle est déconnectée. Sinon, il ouvre un aperçu du voyage dans son navigateur, avec une seule porte d’entrée : **Voir l’itinéraire complet**, qui la connecte — ou lui crée un compte gratuit — et l’ouvre.""",
            ),
            Block(
                anchor="what-the-preview-shows",
                heading="Ce que montre la carte d’aperçu",
                body="""Un voyage **public** génère une carte d’aperçu dans la plupart des messageries : l’image de couverture, le titre et — s’il en a — son évaluation et le début de sa description.

Un voyage qui n’est **pas** public ne génère qu’une carte neutre indiquant qu’il s’agit d’un voyage privé sur Ntripi — sans titre, photo de couverture ni propriétaire. C’est délibéré — la carte est vue par tout le monde dans la conversation de groupe, y compris par ceux qui ne peuvent pas l’ouvrir.""",
            ),
            Block(
                anchor="what-they-see",
                heading="Ce que reçoit le lecteur",
                body="""Sans compte, l’aperçu : le titre du voyage, sa photo de couverture, son évaluation et sa description. C’est tout ce que l’on obtient sans se connecter — une personne, un moteur de recherche ou une messagerie, sans distinction — si bien que votre nom, les étapes, les transits, les coûts, vos notes et les avis restent dans Ntripi.

Tout le reste est à une connexion gratuite : **Voir l’itinéraire complet** l’ouvre sur le web, ou dans l’application là où elle est installée. L’enregistrer, l’évaluer ou en copier des étapes demande aussi le compte.

Un lien vers un profil fonctionne de la même façon : sans compte, il montre le nom, le @nom d’utilisateur et la photo de profil.""",
            ),
            Block(
                anchor="opens-in-browser",
                heading="Si un lien s’ouvre dans le navigateur au lieu de l’application",
                body="""Un lien n’ouvre l’application que sur un téléphone où Ntripi est installé, et seulement quand on le touche — dans un message, un e-mail ou une note. Tapé ou collé dans la barre d’adresse, ou ouvert dans le navigateur intégré d’une autre application, il ouvre la page du voyage dans le navigateur.

Sur Android, quand Chrome indique que l’application est installée, cette page place **Ouvrir dans Ntripi** en premier. Sur iPhone, elle le propose aussi, et vous prévient si l’application ne s’est pas ouverte. Et si vous êtes connecté à Ntripi dans ce navigateur, vous passez la page et arrivez directement sur le voyage, sur le web.

Sur iPhone, toucher **ntripi.app** en haut à droite de l’application envoie ensuite les liens vers Safari : appuyez longuement sur un lien et choisissez de l’ouvrir dans Ntripi pour revenir en arrière.

Si vous êtes déconnecté, l’application vous demande d’abord de vous connecter, puis ouvre le voyage.""",
            ),
            Block(
                anchor="unsharing",
                heading="Revenir en arrière",
                body="""Changez la visibilité du voyage et le lien cesse de fonctionner, immédiatement, pour quiconque ne remplit plus les conditions. Inutile de courir après le message envoyé.

Ce que vous ne pouvez pas défaire, c’est une capture d’écran : traitez donc la publication comme une publication.""",
            ),
        ),
        keywords=(
            "partager",
            "lien",
            "url",
            "envoyer",
            "whatsapp",
            "aperçu",
            "copier",
            "publier",
            "public",
            "ouvrir dans l’application",
            "copier le lien",
            "coller",
            "navigateur",
            "se connecter",
            "compte",
            "voir l’itinéraire complet",
        ),
        related=("share-an-itinerary-privately", "trip-cover-photos"),
        updated="2026-10-26",
        cta="Construisez quelque chose qui mérite d’être envoyé.",
    ),
    Article(
        slug="follow-and-private-accounts",
        title="Abonnés, demandes d’abonnement et comptes privés",
        summary="Comment fonctionne l’abonnement, ce qu’un compte privé masque, comment approuver ou refuser une demande, et comment retirer un abonné.",
        category="community",
        schema=SCHEMA_FAQ,
        intro="Suivre quelqu’un met ses voyages publics sous vos yeux et lui permet de partager des voyages avec ses abonnés. Si votre compte est **privé**, un abonnement devient une **demande** que vous approuvez ou refusez.",
        blocks=(
            Block(
                anchor="how-to-follow",
                heading="Comment suivre quelqu’un ?",
                kind=KIND_FAQ,
                body="""Trouvez la personne dans l’onglet **Recherche** — il cherche parmi les noms d’utilisateur — et utilisez Suivre sur son profil. Toucher la **photo** de quelqu’un ouvre aussi son profil : sur un voyage, dans une notification, à côté d’une demande d’abonnement.

Si son compte est public, vous la suivez immédiatement. S’il est privé, le bouton devient **Demandé** jusqu’à sa décision.""",
            ),
            Block(
                anchor="what-private-hides",
                heading="Que masque un compte privé ?",
                kind=KIND_FAQ,
                body="""Les voyages réglés sur **abonnés** ne deviennent visibles que pour les abonnés que vous avez réellement acceptés, plutôt que pour quiconque a appuyé sur Suivre.

Les voyages que vous réglez sur **public** restent publics — privé concerne qui compte comme abonné, ce n’est pas un verrou général. Si vous voulez tout masquer, réglez les voyages eux-mêmes sur [moi uniquement ou personnes précises](/help/share-an-itinerary-privately).""",
            ),
            Block(
                anchor="handling-requests",
                heading="Où approuver les demandes ?",
                kind=KIND_FAQ,
                body="""Une bannière sur votre profil affiche le compte, et **Paramètres ▸ Demandes d’abonnement** les liste. Touchez une photo pour voir le profil de la personne avant de décider, puis acceptez ou refusez chacune.

Le refus n’est pas annoncé. La demande cesse simplement d’être en attente et la personne peut redemander.""",
            ),
            Block(
                anchor="remove-a-follower",
                heading="Comment retirer un abonné ?",
                kind=KIND_FAQ,
                body="""Ouvrez **Abonnés** depuis votre profil et touchez **Retirer** à côté de la personne — ou ouvrez son profil et choisissez **Retirer l’abonné** dans le menu **⋯**.

La personne n’en est pas informée. Elle perd l’accès aux voyages que vous partagez avec vos abonnés. Si votre compte est privé, elle devra envoyer une nouvelle demande pour vous suivre à nouveau ; s’il est public, elle peut vous suivre à nouveau tout de suite, alors [bloquez-la](/help/report-and-block) si vous voulez l’en empêcher.""",
            ),
            Block(
                anchor="going-public",
                heading="Que se passe-t-il si je passe de privé à public ?",
                kind=KIND_FAQ,
                body="""Toute demande en attente est acceptée automatiquement. Laisser des gens en file derrière un portail que vous venez de retirer ferait une file que personne n’allait jamais rouvrir.

Dans l’autre sens, de public à privé, vos abonnés existants ne sont pas retirés.""",
            ),
            Block(
                anchor="unfollow-vs-block",
                heading="Quelle différence entre se désabonner et bloquer ?",
                kind=KIND_FAQ,
                body="""**Se désabonner** vous retire ce que l’abonnement vous donnait : les voyages que la personne partage avec ses abonnés. Touchez **Abonné** sur son profil, ou à côté d’elle dans votre liste **Abonnements**. La personne voit toujours ce qu’elle voyait avant.

**Bloquer** coupe la visibilité dans les deux sens, et la personne bloquée n’en est pas informée. Voir [signaler et bloquer](/help/report-and-block).""",
            ),
        ),
        keywords=(
            "suivre",
            "abonné",
            "abonnés",
            "abonnements",
            "demande",
            "privé",
            "compte public",
            "approuver",
            "accepter",
            "se désabonner",
            "bloquer",
            "retirer un abonné",
            "supprimer un abonné",
            "retirer",
            "photo",
            "photo de profil",
        ),
        related=("share-an-itinerary-privately", "report-and-block"),
        updated="2026-12-14",
        cta="Trouvez les gens dont vous voulez piquer les voyages.",
    ),
    Article(
        slug="rate-a-trip",
        title="Comment fonctionnent les évaluations : sécurité, accessibilité, affluence et plus",
        summary="Une note globale plus cinq dimensions facultatives, et pourquoi les moyennes n’apparaissent qu’à partir de trois évaluations.",
        category="community",
        schema=SCHEMA_FAQ,
        intro="Une évaluation, c’est une note **globale** obligatoire sur cinq, et jusqu’à cinq dimensions facultatives : sécurité, expérience, accessibilité, adapté aux familles et affluence. Vous pouvez y joindre un commentaire écrit.",
        blocks=(
            Block(
                anchor="the-dimensions",
                heading="Que signifient les cinq dimensions ?",
                kind=KIND_FAQ,
                body="""- **Sécurité** — à quel point on s’y est senti en sécurité.
- **Expérience** — à quel point c’était réellement bien.
- **Accessibilité** — à quel point cela fonctionne avec une mobilité réduite, une poussette ou de gros bagages.
- **Adapté aux familles** — à quel point cela fonctionne avec des enfants.
- **Affluence** — à quel point c’était agréablement peu fréquenté.

Toutes les dimensions suivent la règle **plus c’est haut, mieux c’est**, affluence comprise : cinq signifie agréablement calme, un signifie bondé. Elles sont toutes facultatives — n’évaluez que ce dont vous pouvez parler.""",
            ),
            Block(
                anchor="three-ratings",
                heading="Pourquoi je ne vois pas de moyenne ?",
                kind=KIND_FAQ,
                body="""Une dimension n’affiche sa moyenne qu’à partir de **trois** évaluations.

L’opinion d’une seule personne présentée comme une moyenne se lit comme un fait sur le lieu plutôt que comme un point de vue, et deux ne valent guère mieux. En dessous de trois, vous voyez les évaluations individuelles à la place.""",
            ),
            Block(
                anchor="who-can-rate",
                heading="Qui peut évaluer un voyage ?",
                kind=KIND_FAQ,
                body="""Toute personne qui peut le voir et dont l’adresse e-mail est vérifiée, sauf son propriétaire. Vous pouvez modifier votre propre évaluation à tout moment — réévaluer la remplace plutôt que d’en ajouter une seconde.

L’exigence de l’e-mail est ce qui tient les comptes jetables à l’écart des notes.""",
            ),
            Block(
                anchor="written-notes",
                heading="Puis-je écrire un avis, pas seulement une note ?",
                kind=KIND_FAQ,
                body="""Oui — la boîte de dialogue d’évaluation comporte un champ de commentaire, et c’est la partie que les autres voyageurs lisent vraiment. Une note dit comment cela s’est passé ; le commentaire dit pourquoi.

Les commentaires sont soumis aux [règles de la communauté](/guidelines) comme tout ce qui est publié.

Un avis écrit dans une autre langue porte **Voir la traduction** en dessous.

Un long avis n’affiche que sa première ligne — touchez-le pour lire la suite (vous pouvez le sélectionner et le copier) ; touchez n’importe où ailleurs pour le replier.""",
            ),
            Block(
                anchor="disagreeing",
                heading="Quelqu’un a mal évalué mon voyage",
                kind=KIND_FAQ,
                body="""Vous ne pouvez pas supprimer une évaluation de votre propre voyage, et c’est bien l’intention — une note que l’auteur peut effacer ne vaut rien pour le lecteur suivant.

Si une évaluation enfreint les règles plutôt que de simplement vous déplaire, [signalez-la](/help/report-and-block) et une personne l’examinera.""",
            ),
        ),
        keywords=(
            "évaluation",
            "évaluations",
            "noter",
            "avis",
            "commentaire",
            "étoiles",
            "note",
            "sécurité",
            "accessibilité",
            "familles",
            "affluence",
            "fréquentation",
        ),
        related=(
            "save-trips-and-find-new-ones", "report-and-block",
            "read-trips-in-another-language",
        ),
        updated="2026-12-04",
        cta="Évaluez un voyage que vous avez vraiment fait.",
    ),
    Article(
        slug="save-trips-and-find-new-ones",
        title="Comment enregistrer des voyages et en découvrir de nouveaux",
        summary="Mettez en favori tout ce qui mérite d’être gardé, et comprenez la différence entre les fils Top et Récents.",
        category="community",
        schema=SCHEMA_FAQ,
        intro="L’onglet **Fil** montre les voyages publics de tout le monde. Tout ce qui mérite d’être gardé se met en favori dans l’onglet **Enregistrés**, qui n’appartient qu’à vous — personne n’est informé que vous avez enregistré son voyage.",
        blocks=(
            Block(
                anchor="saving",
                heading="Comment enregistrer un voyage ?",
                kind=KIND_FAQ,
                body="""Appuyez sur le marque-page de n’importe quel voyage que vous pouvez voir. Il apparaît dans votre onglet **Enregistrés**, qui dispose de son propre champ de filtre dès que la liste s’allonge.

Le marque-page ne s’affiche pas sur vos propres voyages — enregistrer ce que vous avez écrit ne servirait à rien.""",
            ),
            Block(
                anchor="saved-changes",
                heading="Et si un voyage enregistré change ou disparaît ?",
                kind=KIND_FAQ,
                body="""Vous voyez toujours la version actuelle, pas celle que vous avez enregistrée.

Si l’auteur en restreint la visibilité ou le supprime, il quitte votre onglet Enregistrés. Un favori est un renvoi, pas une copie — l’auteur garde le contrôle de son propre travail.""",
            ),
            Block(
                anchor="top-vs-recent",
                heading="Quelle différence entre Top et Récents ?",
                kind=KIND_FAQ,
                body="""Le **Fil** s’ouvre sur **Top** : les voyages publics triés par évaluation, et un voyage a besoin de quelques évaluations avant de pouvoir y apparaître. **Récents**, juste à côté, c’est tout ce qui est public, du plus récent au plus ancien.

Récents, c’est là qu’on trouve du nouveau ; Top, c’est là qu’on trouve ce que d’autres ont approuvé. Si Top est vide, trop peu de voyages ont encore été évalués — passez à Récents.""",
            ),
            Block(
                anchor="not-in-top",
                heading="Pourquoi mon voyage n’est-il pas dans Top ?",
                kind=KIND_FAQ,
                body="""Il doit être public, et il lui faut assez d’évaluations. Un voyage avec une seule note élogieuse ne prouve rien, le fil Top en attend donc quelques-unes.

Partagez-le par [lien](/help/share-a-trip-link) aux gens qui y sont allés — c’est ce qui fait rentrer les premières évaluations.""",
            ),
            Block(
                anchor="finding-people",
                heading="Comment trouver une personne en particulier ?",
                kind=KIND_FAQ,
                body="""L’onglet **Recherche** cherche parmi les noms d’utilisateur, pas les voyages. Les voyages se trouvent par le fil, par un lien qu’on vous a envoyé, ou par un profil une fois la personne trouvée.

Un voyage privé n’est dans aucun fil ni aucune recherche, par conception ; le seul chemin vers lui est une invitation ou un lien de la part de quelqu’un qui peut le voir.""",
            ),
            Block(
                anchor="translated-titles",
                heading="Pourquoi le titre d’un voyage est-il dans ma langue ?",
                kind=KIND_FAQ,
                body="""Les titres des voyages publics sont traduits à l’avance dans chaque langue de l’application. Une petite icône de traduction à côté d’un titre signale une traduction, et la toucher affiche l’original — voir [lire un voyage dans une autre langue](/help/read-trips-in-another-language#feed-titles).""",
            ),
        ),
        keywords=(
            "enregistrer",
            "enregistrés",
            "favori",
            "favoris",
            "marque-page",
            "fil",
            "découvrir",
            "explorer",
            "top",
            "récents",
            "tendances",
            "parcourir",
            "mieux notés",
            "par défaut",
        ),
        related=(
            "rate-a-trip", "share-an-itinerary-privately",
            "read-trips-in-another-language",
        ),
        updated="2026-12-14",
        cta="Trouvez un voyage qui mérite d’être piqué.",
    ),
    Article(
        slug="read-trips-in-another-language",
        title="Comment lire un voyage écrit dans une autre langue",
        summary="Traduisez voyages, notes d’étape et avis dans la langue de l’application d’un geste, et revenez à l’original quand vous voulez.",
        category="community",
        schema=SCHEMA_FAQ,
        intro="Touchez **Voir la traduction** sous la description d’un voyage, sur une étape ou sous un avis : le texte passe dans la langue de votre application. **Voir l’original** le rétablit. Dans le fil, certains titres sont peut-être déjà traduits pour vous ; la petite icône de traduction à côté indique quelle version vous lisez.",
        blocks=(
            Block(
                anchor="see-translation",
                heading="Comment traduire quelque chose ?",
                kind=KIND_FAQ,
                body="""Cherchez **Voir la traduction** :

- sur un voyage, sous sa description — le titre, la description, la meilleure période, les notes de tout le voyage et les réflexions sur ses transports sont traduits ensemble ;
- sur une étape, sous la durée et le coût — ses notes, ses notes colorées et les réflexions sur les transports qui y mènent et qui en partent ensemble ;
- sous chaque avis, sur la page Évaluations.

La traduction remplace le texte et porte la mention **Traduit automatiquement**. Touchez **Voir l’original** pour revenir ; repasser à la traduction est instantané, car elle est conservée. Une longue description ou une note sur la meilleure période reste comme vous l’avez laissée — repliée, ou ouverte avec **voir plus** — quand elle bascule.""",
            ),
            Block(
                anchor="which-language",
                heading="Dans quelle langue est-ce traduit ?",
                kind=KIND_FAQ,
                body="""Toujours dans la langue de l’application : anglais, français, arabe, allemand, espagnol ou chinois. Pour lire un voyage dans une autre langue, changez d’abord la langue de l’application dans les [réglages](/help/app-settings#language).

L’original peut être dans presque n’importe quelle langue.""",
            ),
            Block(
                anchor="what-is-translated",
                heading="Qu’est-ce qui est traduit, et qu’est-ce qui ne l’est pas ?",
                kind=KIND_FAQ,
                body="""Traduits : les titres et descriptions des voyages, la note sur la meilleure période, les notes du voyage et des étapes, les réflexions sur les transports, et les avis.

Non traduits : les noms de lieux et les adresses, ainsi que la ligne et la direction d’un transport, qui restent tels qu’ils ont été écrits pour correspondre aux panneaux et à la carte ; et les noms d’utilisateur et les noms affichés.""",
            ),
            Block(
                anchor="feed-titles",
                heading="Pourquoi certains titres du fil sont-ils déjà dans ma langue ?",
                kind=KIND_FAQ,
                body="""Les titres des voyages publics sont traduits à l’avance, pour que le fil puisse les afficher dans votre langue sans que vous le demandiez.

Un titre écrit dans une langue que vous déclarez parler sur votre profil s’affiche tel quel, avec une petite icône de traduction à toucher pour lire la traduction. Tout autre titre s’affiche traduit, l’icône allumée pour le signaler — touchez-la pour lire l’original.""",
            ),
            Block(
                anchor="no-button",
                heading="Pourquoi n’y a-t-il pas de bouton Voir la traduction ?",
                kind=KIND_FAQ,
                body="""Le plus souvent parce que le texte est déjà dans la langue de votre application. Quand Ntripi n’a pas pu déterminer la langue d’un texte, le bouton est proposé quand même, et disparaît si la traduction révèle que le texte était déjà dans votre langue.

Il n’y a pas de bouton pendant que vous modifiez un voyage — vous modifiez toujours l’original —, ni sur un voyage ouvert depuis un lien partagé dans un navigateur, ni quand la traduction n’est pas disponible pour la langue de votre application.""",
            ),
            Block(
                anchor="when-it-fails",
                heading="Et si une traduction ne fonctionne pas ?",
                kind=KIND_FAQ,
                body="""L’original reste affiché, avec une ligne qui explique pourquoi :

- **La traduction n’est pas disponible pour le moment** — rien n’est perdu ; réessayez plus tard.
- **Vous avez atteint la limite de traductions** — chaque compte dispose d’un quota horaire, que la lecture ordinaire atteint rarement. Il se renouvelle dans l’heure.
- **Impossible de traduire** — le plus souvent la connexion. Vérifiez-la et touchez à nouveau **Voir la traduction**.

Les traductions sont faites par une machine. Si l’une d’elles sonne bizarrement, **Voir l’original** est à un geste.""",
            ),
            Block(
                anchor="privacy",
                heading="Qui voit le texte que je fais traduire ?",
                kind=KIND_FAQ,
                body="""Le texte part vers un service de traduction — OpenAI, ou Azure AI Translator de Microsoft en secours — avec la langue cible, et rien d’autre : ni nom, ni compte, ni lien vers le voyage.

Chaque traduction est conservée avec le texte dont elle est issue et réutilisée pour le lecteur suivant qui demande la même langue. Elle est supprimée quand l’auteur modifie ou supprime l’original, et un contenu masqué par la modération n’est jamais traduit. La [politique de confidentialité](/privacy) donne les détails.""",
            ),
        ),
        keywords=(
            "traduire",
            "traduction",
            "traducteur",
            "langue étrangère",
            "autre langue",
            "traduction automatique",
            "multilingue",
            "texte d’origine",
            "version originale",
        ),
        related=(
            "app-settings", "save-trips-and-find-new-ones", "rate-a-trip",
            "your-data-and-privacy",
        ),
        updated="2026-11-09",
        cta="Lisez le voyage, quelle que soit sa langue.",
    ),
    Article(
        slug="notifications",
        title="Comment choisir les notifications que Ntripi envoie",
        summary="Les huit choses dont Ntripi vous informera, les trois que vous pouvez désactiver, et pourquoi les autres restent actives.",
        category="account",
        schema=SCHEMA_FAQ,
        intro="La cloche à côté de l’engrenage sur votre profil, c’est toute la liste. Trois sortes de notifications peuvent être désactivées dans **Paramètres ▸ Notifications** ; les autres restent actives parce qu’on ne peut pas agir à temps sur ce qu’on n’a pas vu.",
        blocks=(
            Block(
                anchor="what-you-get",
                heading="De quoi Ntripi va-t-il me prévenir ?",
                kind=KIND_FAQ,
                body="""- Quelqu’un a demandé à vous suivre, ou s’est abonné à vous
- Quelqu’un a accepté votre demande d’abonnement *(facultatif)*
- Quelqu’un a évalué l’un de vos voyages *(facultatif)*
- Quelqu’un a enregistré l’un de vos voyages *(facultatif)*
- Vous avez été invité à modifier un voyage
- On vous a donné accès à un voyage
- Une décision de modération a touché votre contenu ou votre compte

Rien d’autre. Pas de marketing, pas de relance pour vous faire revenir, pas de résumé périodique.""",
            ),
            Block(
                anchor="switching-off",
                heading="Comment en désactiver certaines ?",
                kind=KIND_FAQ,
                body="""**Paramètres ▸ Notifications** comporte trois interrupteurs : évaluations, enregistrements, et abonnement accepté. En désactiver un empêche la notification d’être créée du tout, et pas seulement de s’afficher.

Pour tout faire taire, désactivez les notifications de Ntripi dans les réglages de votre téléphone — voir [les autorisations](/help/permissions).""",
            ),
            Block(
                anchor="always-on",
                heading="Pourquoi ne puis-je pas désactiver les autres ?",
                kind=KIND_FAQ,
                body="""Les demandes d’abonnement, les octrois d’accès et les décisions de modération réclament tous une réponse de votre part dans un délai utile.

Une demande d’abonnement que personne ne voit n’obtient jamais de réponse. Un voyage que l’on a partagé avec vous n’est dans aucun fil ni aucune recherche : un avis que vous n’avez pas reçu est un accès dont vous n’avez jamais su qu’il existait. Et une décision de modération a un délai de recours — le silence vous coûterait le recours.""",
            ),
            Block(
                anchor="arrival",
                heading="Pourquoi certaines arrivent-elles en retard ?",
                kind=KIND_FAQ,
                body="""La distribution push relève partout du meilleur effort : les gestionnaires de batterie arrêtent les processus en arrière-plan, les téléphones brident, les connexions tombent.

Ntripi vérifie donc aussi de lui-même environ une fois par minute quand il est ouvert, pour que la cloche soit juste même si aucun push n’est arrivé. Si le push est désactivé ou refusé, cette vérification est le seul canal — et elle fonctionne toujours.""",
            ),
            Block(
                anchor="clearing",
                heading="Puis-je supprimer des notifications ?",
                kind=KIND_FAQ,
                body="""Oui, une par une ou toutes d’un coup, avec quelques secondes pour annuler avant que ce soit définitif.

Supprimer un avis de modération ne supprime pas la décision — elle reste dans **Paramètres ▸ État du compte**, avec le bouton de recours. Les notifications lues sont effacées au bout de quatre-vingt-dix jours ; les non lues restent plus longtemps, parce qu’elles sont votre seule trace qu’il s’est passé quelque chose.""",
            ),
        ),
        keywords=(
            "notification",
            "notifications",
            "push",
            "alertes",
            "cloche",
            "pastille",
            "couper",
            "désactiver",
            "e-mail",
            "silence",
        ),
        related=("permissions", "follow-and-private-accounts"),
        updated="2026-09-01",
        cta="Suivez vos voyages sans le bruit.",
    ),
    Article(
        slug="app-settings",
        title="Langue, mode sombre, sons et retours haptiques",
        summary="Tous les réglages derrière l’engrenage de votre profil, et ce que chacun change.",
        category="account",
        intro="L’engrenage de votre propre profil ouvre tout. Les réglages sont stockés sur votre appareil, ils sont donc propres à chaque installation : changer le thème sur votre téléphone ne le change pas sur votre tablette.",
        blocks=(
            Block(
                anchor="language",
                heading="Langue",
                body="""Ntripi est disponible en anglais, français, arabe, allemand, espagnol et chinois. L’application suit la langue de votre appareil quand c’est l’une des six, et vous pouvez la remplacer ici.

L’arabe bascule toute l’interface de droite à gauche. Ce choix suit aussi les documents juridiques et ce centre d’aide quand vous les ouvrez depuis l’application.

La langue de l’application est aussi celle vers laquelle **Voir la traduction** traduit — voir [lire un voyage dans une autre langue](/help/read-trips-in-another-language).""",
            ),
            Block(
                anchor="theme",
                heading="Thème",
                body="""Système, Clair ou Sombre. **Système** suit votre téléphone, y compris son passage automatique jour/nuit, et c’est la valeur par défaut.

Le mode sombre est un vrai noir, pas un gris — bon à savoir si vous lisez vos plans au lit.""",
            ),
            Block(
                anchor="sounds-and-haptics",
                heading="Effets sonores et retours haptiques",
                body="""Deux interrupteurs indépendants. Les **effets sonores** sont les petits repères — une notification qui arrive, une évaluation qui se pose. Les **retours haptiques** sont les impulsions que vous sentez : une courte vibration par étoile quand vous donnez une note, et une légère impulsion à chaque cran d’une roue de durée.

Chacun s’annonce lui-même avec le réglage que vous venez de choisir, pour que vous entendiez ou sentiez ce que vous activez.""",
            ),
            Block(
                anchor="shake-to-report",
                heading="Secouer pour signaler",
                body="""Activé par défaut sur téléphone : secouer capture l’écran et ouvre un signalement de bug. Si vous gesticulez beaucoup en lisant, désactivez-le ici — **Paramètres ▸ Assistance ▸ Secouer pour signaler**.

C’est délibérément difficile à déclencher par accident : il faut deux secousses distinctes, l’application vous ignore si elle n’est pas au premier plan, et elle attend quelques secondes avant de pouvoir se redéclencher.""",
            ),
            Block(
                anchor="account-rows",
                heading="Le reste du menu",
                body="""- **État du compte** — décisions de modération et recours
- **Comptes bloqués** — toutes les personnes que vous avez bloquées, et un appui pour débloquer
- **Demandes d’abonnement** — affiché seulement si votre compte est privé
- **Centre d’aide** et **À propos** — dont ce site

Changer votre mot de passe et supprimer votre compte se font sur l’écran de modification de votre profil : le mot de passe sous Sécurité, le compte sous Zone de danger.""",
            ),
        ),
        keywords=(
            "paramètres",
            "réglages",
            "langue",
            "traduire",
            "mode sombre",
            "mode clair",
            "thème",
            "son",
            "sons",
            "haptique",
            "vibration",
            "préférences",
        ),
        related=(
            "app-map", "notifications", "permissions", "read-trips-in-another-language",
        ),
        updated="2026-12-09",
        cta="Faites de l’application la vôtre.",
    ),
    Article(
        slug="permissions",
        title="Quelles autorisations Ntripi demande, et pourquoi",
        summary="Localisation, notifications, photos et mouvement — à quoi sert chacune, quand on vous la demande, et comment changer d’avis.",
        category="account",
        schema=SCHEMA_FAQ,
        intro="Ntripi demande quatre choses, chacune au moment où elle devient utile plutôt qu’au lancement. **Elle ne demande jamais votre appareil photo, vos contacts, votre micro, ni votre position en arrière-plan.** Refuser l’une d’elles laisse l’application fonctionnelle.",
        blocks=(
            Block(
                anchor="location",
                heading="Localisation — pourquoi ?",
                kind=KIND_FAQ,
                body="""Pour centrer la carte sur votre position quand vous ajoutez une étape, afin de ne pas traverser un continent pour retrouver la ville où vous vous tenez. Et, tant qu’un voyage n’a encore aucune étape avec une position, pour montrer d’abord les résultats proches de vous dans une recherche de lieu : seule votre position approximative (arrondie à environ 10 km) accompagne alors la recherche, et elle n’est jamais conservée.

Elle est demandée la première fois que vous ajoutez ou modifiez une étape, et **uniquement pendant que vous utilisez l’application** — pas de position en arrière-plan, pas de pistage. La refuser ne bloque rien : la carte s’ouvre ailleurs et vous vous déplacez jusqu’à votre point.""",
            ),
            Block(
                anchor="notifications",
                heading="Notifications — pourquoi, et pourquoi une seule fois ?",
                kind=KIND_FAQ,
                body="""Pour vous informer des demandes d’abonnement, des évaluations, des enregistrements et des décisions de modération.

Elles sont demandées la première fois que vous ouvrez l’**écran des notifications** — c’est-à-dire au moment où vous venez de montrer que vous les voulez. iOS n’autorise qu’une seule demande par installation : la poser au lancement, devant une application que vous n’avez pas encore vue, dépenserait cette unique chance auprès d’un inconnu.""",
            ),
            Block(
                anchor="photos",
                heading="Photos — que voit Ntripi ?",
                kind=KIND_FAQ,
                body="""Seulement l’image que vous choisissez. Ntripi ouvre le sélecteur de photos de votre système, qui renvoie un seul fichier et rien d’autre — l’application n’a aucune vue sur votre photothèque.

Chaque envoi voit ses **métadonnées EXIF supprimées**, y compris les coordonnées GPS du lieu de la prise de vue. Voir [les photos de couverture](/help/trip-cover-photos).""",
            ),
            Block(
                anchor="motion",
                heading="Mouvement et vibration — pour quoi faire ?",
                kind=KIND_FAQ,
                body="""Secouer le téléphone dépose un signalement de bug, et le téléphone vibre brièvement pour accuser réception de choses comme une note donnée.

Les deux se désactivent dans les **Paramètres** : **Secouer pour signaler** et **Retours haptiques**. Rien de vos mouvements ne quitte l’appareil.""",
            ),
            Block(
                anchor="never-asked",
                heading="Que Ntripi ne demande jamais",
                kind=KIND_FAQ,
                body="""L’**appareil photo**, vos **contacts**, votre **micro**, et la **position en arrière-plan**. Aucun n’apparaît dans l’application, et aucun n’est déclaré dans les versions que nous publions.

Si quelque chose prétend un jour que Ntripi demande l’un d’eux, ce n’est pas nous — [dites-le-nous](/help/contact).""",
            ),
            Block(
                anchor="changing-your-mind",
                heading="Comment changer une autorisation plus tard ?",
                kind=KIND_FAQ,
                body="""Les autorisations appartiennent à votre système d’exploitation, pas à Ntripi, elles se changent donc là-bas :

- **iPhone ou iPad** — Réglages ▸ faire défiler jusqu’à Ntripi ▸ activer ou désactiver Position ou Notifications.
- **Android** — Paramètres ▸ Applications ▸ Ntripi ▸ Autorisations.

Cela compte surtout pour les notifications, qu’iOS ne redemandera pas : une fois refusées, l’application Réglages est le seul retour possible.""",
            ),
        ),
        keywords=(
            "autorisation",
            "autorisations",
            "permissions",
            "confidentialité",
            "localisation",
            "gps",
            "appareil photo",
            "caméra",
            "photos",
            "notifications",
            "micro",
            "contacts",
            "pistage",
            "suivi",
            "autoriser",
            "refuser",
        ),
        related=("your-data-and-privacy", "notifications", "add-locations-from-google-maps"),
        updated="2026-10-31",
        cta="Voyez exactement ce que l’application demande — et ne demande pas.",
    ),
    Article(
        slug="your-data-and-privacy",
        title="Quelles données Ntripi conserve, et comment les supprimer",
        summary="Ce que Ntripi conserve, qui peut le voir, et comment supprimer votre compte pour de bon — dans l’application, ou sur le web sans elle.",
        category="account",
        schema=SCHEMA_FAQ,
        intro="Ntripi conserve ce que vous écrivez et ce que vous envoyez, plus ce qu’il faut pour vous connecter. Il n’y a pas de publicité, pas de pistage publicitaire tiers, et rien n’est vendu. La [politique de confidentialité](/privacy) est le texte qui fait foi ; ceci en est la version courte.",
        blocks=(
            Block(
                anchor="what-is-stored",
                heading="Quelles données Ntripi conserve-t-il sur moi ?",
                kind=KIND_FAQ,
                body="- **Votre compte** — nom affiché, nom d’utilisateur, "
                "adresse e-mail et date de naissance (jamais montrée à "
                "personne), avec toute correction que vous en avez demandée.\n"
                "- **Ce que vous créez** — voyages, étapes, notes, "
                "évaluations et toutes les images que vous envoyez.\n"
                "- **Un lieu trouvé dans Google Maps** — seulement "
                "l’identifiant que Google lui attribue et les mots que vous "
                "avez cherchés, jamais le nom ni l’adresse de Google.\n"
                "- **Vos liens** — qui vous suivez, qui vous suit, qui vous "
                "avez bloqué.\n"
                "- **Données de session** — de quoi vous garder connecté, le "
                "navigateur ou l’application depuis lequel chaque session a "
                "été ouverte, et un jeton d’appareil si vous avez activé les "
                "notifications push. L’enregistrement d’une session est "
                "supprimé 30 jours après son expiration.\n"
                "- **Un journal de sécurité** — chaque changement de votre "
                "mot de passe, et chaque tentative échouée, avec l’adresse "
                "IP et le navigateur d’origine. Chaque entrée est supprimée "
                "au bout d’un an.\n\n"
                "Les images envoyées voient leurs métadonnées EXIF "
                "supprimées, y compris les coordonnées GPS du lieu de la "
                "prise de vue.",
            ),
            Block(
                anchor="who-sees-it",
                heading="Qui peut voir ce que j’écris ?",
                kind=KIND_FAQ,
                body="""Ceux que désigne votre [réglage de visibilité](/help/share-an-itinerary-privately), et personne d’autre. Un voyage réglé sur **moi uniquement** est visible par vous et par les personnes que vous avez invitées à le modifier.

Votre date de naissance n’est jamais visible par un autre utilisateur, quel que soit le réglage. Votre adresse e-mail n’apparaît pas sur votre profil.""",
            ),
            Block(
                anchor="moderation",
                heading="Est-ce que quelqu’un chez Ntripi lit mes voyages ?",
                kind=KIND_FAQ,
                body="""Pas de façon systématique. Les textes et les images sont vérifiés automatiquement à la publication, et une personne ne regarde quelque chose que lorsque c’est signalé ou marqué par ces vérifications.

Les vérifications automatiques envoient le contenu et rien d’autre — pas d’identifiant, pas d’e-mail, pas de nom.

Quand quelqu’un demande à lire votre voyage dans sa langue, son texte part de la même façon vers un service de traduction — le texte et la langue cible, rien d’autre. [En savoir plus sur les traductions](/help/read-trips-in-another-language#privacy).""",
            ),
            Block(
                anchor="deleting",
                heading="Comment supprimer mon compte ?",
                kind=KIND_FAQ,
                body="""**Dans l’application :** sur l’écran de modification de votre profil, sous Zone de danger ▸ **Supprimer le compte**. Vous confirmez avec votre mot de passe, ou avec Google si c’est ainsi que vous vous connectez.

**Sans l’application :** rendez-vous sur [ntripi.app/delete-account](/delete-account) et saisissez l’adresse e-mail de votre compte. Un lien arrive à cette adresse ; ouvrez-le dans l’heure et confirmez. Vous pouvez demander au plus deux liens par jour. Si vous ne recevez plus d’e-mails à cette adresse, écrivez à **[privacy@ntripi.app](mailto:privacy@ntripi.app)**.

La suppression est définitive et emporte vos voyages, votre photo de profil, votre couverture et les photos de couverture de vos voyages. Les voyages que d’autres avaient enregistrés cessent de fonctionner, puisqu’un favori est un renvoi et non une copie.""",
            ),
            Block(
                anchor="what-deletion-keeps",
                heading="Que reste-t-il après la suppression de mon compte ?",
                kind=KIND_FAQ,
                body="""La suppression efface votre profil, votre adresse e-mail et votre date de naissance, vos voyages et leurs photos, vos abonnements, vos blocages et vos voyages enregistrés, vos notifications et tout recours en cours. Quelques éléments restent, parce que d’autres personnes en dépendent ou parce qu’ils servent de preuve :

- **Vos évaluations et vos avis** restent sur les voyages évalués — la note et le texte —, sans votre nom ni aucun lien avec vous, pour que ces voyages gardent leur évaluation.
- **Les dossiers de modération** — les signalements que vous avez faits ou qui visaient vos contenus, et les décisions prises au sujet de votre compte ou de vos contenus. Une décision prise par un modérateur garde une copie de ce qu’elle visait, c’est-à-dire, pour un compte, son adresse e-mail et son nom d’utilisateur.
- **Les photos retirées par un modérateur**, conservées comme preuves.
- **Les rapports de bogue** que vous avez envoyés restent jusqu’à leur clôture et leur expiration, sans plus être liés à vous.

Les dossiers de modération et ces photos sont supprimés au plus tard cinq ans après la dernière décision ou le dernier signalement concernant votre compte ou vos contenus — sauf ce qui a fait l’objet d’un examen juridique, conservé comme preuve d’une possible infraction.

Si votre compte est **suspendu** au moment de sa suppression, un code à sens unique tiré de son adresse e-mail est conservé, pour que cette adresse ne puisse pas servir à une nouvelle inscription tant que nous ne levons pas ce blocage.

Si une partie de votre compte fait l’objet d’un **examen juridique**, la suppression attend la clôture de l’examen, puis se fait d’elle-même, et nous vous écrivons une fois qu’elle est faite. La [politique de confidentialité](/privacy) donne tous les détails.""",
            ),
            Block(
                anchor="requests",
                heading="Comment demander une copie de mes données ?",
                kind=KIND_FAQ,
                body="Écrivez à **[privacy@ntripi.app](mailto:privacy@ntripi.app)*"
                "*, le contact de protection des données nommé dans la "
                "[politique de confidentialité](/privacy), qui indique aussi "
                "qui exploite Ntripi.\n\n"
                "Votre adresse e-mail, vous la changez vous-même dans "
                "l’application ([comment](/help/sign-in-and-account-security#"
                "changing-email)), et c’est là aussi que vous demandez la "
                "correction de votre date de naissance ([comment](/help/"
                "sign-in-and-account-security#age)). La même adresse traite "
                "les rectifications de votre nom d’utilisateur, "
                "et les demandes de limitation ou d’opposition. Chaque "
                "demande est gratuite et reçoit une réponse dans un délai "
                "d’un mois ; une demande complexe peut prendre jusqu’à deux "
                "mois de plus, et vous en êtes informé dans le premier.\n\n"
                "Vous pouvez aussi saisir une autorité de protection des "
                "données : celle de Belgique, puisque Ntripi est exploité "
                "depuis la Belgique, ou celle du pays où vous vivez ou "
                "travaillez.",
            ),
        ),
        keywords=(
            "confidentialité",
            "vie privée",
            "données",
            "rgpd",
            "supprimer mon compte",
            "supprimer mon compte sans l’application",
            "demande de suppression",
            "effacer mes données",
            "exporter",
            "données personnelles",
            "pistage",
            "publicité",
            "qui peut voir",
            "réclamation", "autorité de protection des données", "rectifier mes données",
        ),
        related=(
            "permissions", "sign-in-and-account-security",
            "share-an-itinerary-privately", "read-trips-in-another-language",
        ),
        updated="2026-12-15",
    ),
    Article(
        slug="sign-in-and-account-security",
        title="Connexion, mots de passe et suppression du compte",
        summary="Connexion par e-mail ou Google, réinitialisation d’un mot de passe, pourquoi certaines actions exigent un e-mail vérifié, et comment partir.",
        category="account",
        schema=SCHEMA_FAQ,
        intro="Vous pouvez vous connecter avec une adresse e-mail et un mot de passe, ou avec Google. Les deux mènent au même compte. Si vous avez créé votre compte avec Google, il n’a pas de mot de passe et n’en a pas besoin, mais vous pouvez en choisir un avec Mot de passe oublié sur l’écran de connexion.",
        blocks=(
            Block(
                anchor="forgot-password",
                heading="J’ai oublié mon mot de passe",
                kind=KIND_FAQ,
                body="""Utilisez **Mot de passe oublié** sur l’écran de connexion. Un lien arrive par e-mail, dans la langue de l’application, et reste valable un court moment.

Si aucun message n’arrive, regardez dans les indésirables et vérifiez que vous utilisez bien l’adresse actuelle de votre compte.

Un compte créé avec Google n’a pas de mot de passe et n’en a pas besoin : continuez à vous connecter avec Google. **Mot de passe oublié** lui envoie tout de même un lien pour en choisir un — utile sur un téléphone qui ne peut pas utiliser la connexion avec Google. Si vous avez changé d’adresse e-mail sans vous reconnecter avec Google depuis, ce mot de passe est votre moyen de revenir.

Chaque demande envoie un nouveau lien, dans la limite de deux par heure et cinq par jour. Dès que vous avez choisi un nouveau mot de passe, tous les liens plus anciens cessent de fonctionner.""",
            ),
            Block(
                anchor="verify-email",
                heading="Pourquoi ne puis-je pas créer un voyage, évaluer ou suivre ?",
                kind=KIND_FAQ,
                body="""Ces trois actions exigent une adresse e-mail vérifiée. Cherchez le lien de vérification dans votre boîte de réception, ou utilisez la bannière de votre profil pour en renvoyer un.

Se connecter avec Google sur la même adresse la vérifie aussi. Cette exigence est ce qui tient les comptes jetables à l’écart des évaluations et des listes d’abonnés.

Si vous aviez créé un mot de passe sur un compte jamais vérifié, vous connecter ensuite avec Google supprime ce mot de passe et déconnecte les autres sessions — cela vous protège si quelqu’un d’autre avait inscrit votre adresse avant vous. Dès lors, vous vous connectez avec Google.""",
            ),
            Block(
                anchor="changing-password",
                heading="Comment changer mon mot de passe ?",
                kind=KIND_FAQ,
                body="""Profil ▸ modifier ▸ **Sécurité ▸ Changer le mot de passe**. Vous confirmez avec l’actuel.

Le changer déconnecte toutes les **autres** sessions et conserve celle que vous utilisez — si vous le changez parce que vous pensez que quelqu’un s’est introduit, cela seul l’expulse.""",
            ),
            Block(
                anchor="changing-email",
                heading="Comment changer mon adresse e-mail ?",
                kind=KIND_FAQ,
                body=(
                    "Profil ▸ modifier ▸ **Sécurité ▸ Adresse e-mail**. Vous "
                    "confirmez avec votre mot de passe, ou avec Google si c’est "
                    "ainsi que vous vous connectez.\n\n"
                    "Nous envoyons un lien à la nouvelle adresse et un autre à "
                    "votre adresse actuelle ; l’adresse change une fois les deux "
                    "ouverts, dans les 24 heures. Si vous ne pouvez plus ouvrir "
                    "votre adresse actuelle, activez **Je ne peux plus ouvrir "
                    "mon adresse actuelle** : le changement a alors lieu après 7 "
                    "jours, et d’ici là il peut être annulé depuis votre adresse "
                    "actuelle ou sur le même écran.\n\n"
                    "Une fois l’adresse changée, tous les appareils sont "
                    "déconnectés : reconnectez-vous avec la nouvelle adresse. "
                    "La connexion avec Google était liée à l’ancienne adresse "
                    "et prend fin avec elle : connectez-vous avec votre mot de "
                    "passe, ou avec Google si la nouvelle adresse est un compte "
                    "Google. Pas de mot de passe ? Choisissez-en un avec **Mot "
                    "de passe oublié** sur l’écran de connexion.\n\n"
                    "Vous pouvez demander un changement deux fois par jour, et "
                    "changer d’adresse une fois par jour."
                ),
            ),
            Block(
                anchor="age",
                heading="Pourquoi Ntripi demande-t-il ma date de naissance ?",
                kind=KIND_FAQ,
                body="""Ntripi impose un âge minimum de **16 ans**, et les [conditions](/terms) le disent, ce qui suppose de le demander plutôt que de le supposer.

Elle n’apparaît jamais sur votre profil et n’est jamais visible par un autre utilisateur. Elle est demandée une fois. Si la vôtre est fausse, demandez une correction : Profil ▸ modifier ▸ **Sécurité ▸ Date de naissance**. Une personne examine chaque demande, et aucune preuve d’âge n’est jamais demandée : si la correction ne peut pas être confirmée, votre compte garde la date que vous avez donnée. Une date indiquant moins de 16 ans entraîne la suspension du compte, puis sa suppression avec son contenu 30 jours plus tard, sauf si vous contestez la décision.""",
            ),
            Block(
                anchor="suspended",
                heading="Mon compte est suspendu",
                kind=KIND_FAQ,
                body="""Vous aurez reçu un e-mail expliquant pourquoi, avec un lien pour former un recours. Les recours sont lus par une personne.

Si vous n’avez plus l’e-mail, le formulaire de recours peut vous envoyer un nouveau lien. Voir [contenus masqués et recours](/help/hidden-content-and-appeals).

Vous pouvez quand même supprimer un compte suspendu, sur [ntripi.app/delete-account](/delete-account). Son adresse e-mail ne pourra alors plus servir à une nouvelle inscription.""",
            ),
            Block(
                anchor="deleting",
                heading="Comment supprimer mon compte ?",
                kind=KIND_FAQ,
                body="""Profil ▸ modifier ▸ **Zone de danger ▸ Supprimer le compte**, confirmé par votre mot de passe ou par Google.

Vous n’avez plus l’application ? [ntripi.app/delete-account](/delete-account) envoie un lien à l’adresse de votre compte à la place — voir [ce que la suppression conserve](/help/your-data-and-privacy#what-deletion-keeps).

C’est définitif, et cela emporte vos voyages. Si vous voulez seulement disparaître de la vue, régler vos voyages sur [moi uniquement](/help/share-an-itinerary-privately) et passer votre compte en privé est réversible, là où la suppression ne l’est pas.""",
            ),
        ),
        keywords=(
            "connexion",
            "se connecter",
            "identifiant",
            "mot de passe",
            "mot de passe oublié",
            "réinitialiser",
            "google",
            "apple",
            "vérifier",
            "vérification",
            "e-mail",
            "bloqué dehors",
            "supprimer le compte",
            "âge",
            "16 ans",
            "supprimer mon compte sans l’application",
            "changer d’adresse e-mail", "nouvelle adresse e-mail",
            "date de naissance", "anniversaire", "corriger la date de naissance",
        ),
        related=("your-data-and-privacy", "troubleshooting"),
        updated="2026-12-15",
    ),
    Article(
        slug="report-and-block",
        title="Comment signaler un contenu ou bloquer quelqu’un",
        summary="Signalez un voyage, un avis ou un profil qui enfreint les règles, et coupez court avec quelqu’un dont vous préférez vous passer.",
        category="safety",
        schema=SCHEMA_HOWTO,
        intro="Signaler envoie quelque chose à la modération ; bloquer retire une personne de votre expérience. Ce sont deux outils différents et vous pouvez utiliser les deux. Ni l’un ni l’autre n’informe l’autre personne de ce que vous avez fait.",
        blocks=(
            Block(
                anchor="report",
                heading="Signaler un voyage, un avis ou un profil",
                kind=KIND_STEP,
                body="""Utilisez l’action drapeau sur l’élément lui-même — un voyage, une étape, un avis, une note ou un profil. Choisissez un motif et ajoutez tout ce qui peut aider.

Signaler depuis l’élément emporte le contexte avec lui, c’est pourquoi cela vaut mieux que de nous envoyer une description par e-mail. Vous n’avez pas besoin de compte pour signaler depuis une page de partage publique.""",
            ),
            Block(
                anchor="reasons",
                heading="Choisir un motif",
                body="""Les motifs sont : contenu d’abus sexuel sur mineur, contenu sexuel, violence ou menaces, discours haineux, harcèlement, spam, et autre.

Choisissez le plus proche — c’est lui qui décide de l’urgence du traitement. **Tout ce qui implique un enfant est traité en priorité absolue** et part dans une file distincte.""",
            ),
            Block(
                anchor="what-happens",
                heading="Que se passe-t-il après un signalement ?",
                body="""Il rejoint la file de modération. Un contenu signalé par plusieurs personnes différentes, ou corroboré par les vérifications automatiques, peut être masqué immédiatement pendant qu’une personne l’examine.

L’auteur n’apprend jamais qui l’a signalé. Vous n’aurez généralement pas de réponse — le résultat, c’est le contenu qui reste ou qui part.""",
            ),
            Block(
                anchor="block",
                heading="Bloquer quelqu’un",
                kind=KIND_STEP,
                body="""Depuis son profil, ou en gardant le doigt sur quelque chose qu’il a publié.

Bloquer coupe la visibilité **dans les deux sens** : vous cessez de le voir et il cesse de vous voir. Tout abonnement entre vous est supprimé. La personne n’en est pas informée, et votre profil devient pour elle indiscernable d’un profil qui n’a jamais existé.""",
            ),
            Block(
                anchor="unblock",
                heading="Débloquer quelqu’un",
                kind=KIND_STEP,
                body="""**Paramètres ▸ Comptes bloqués** liste toutes les personnes que vous avez bloquées, avec un appui pour revenir en arrière.

Débloquer ne rétablit pas l’abonnement supprimé par le blocage — l’un ou l’autre peut se réabonner s’il le souhaite.""",
            ),
            Block(
                anchor="urgent",
                heading="Si quelqu’un est en danger",
                body="""Contactez d’abord vos services d’urgence locaux. Ntripi ne peut joindre personne assez vite pour être le bon premier appel.

Écrivez ensuite à **[abuse@ntripi.app](mailto:abuse@ntripi.app)**, qui est surveillée exactement pour cela.""",
            ),
        ),
        keywords=(
            "signaler",
            "signalement",
            "drapeau",
            "bloquer",
            "abus",
            "harcèlement",
            "spam",
            "dangereux",
            "inapproprié",
            "débloquer",
            "sécurité",
        ),
        related=("hidden-content-and-appeals", "follow-and-private-accounts", "contact"),
        updated="2026-09-01",
    ),
    Article(
        slug="hidden-content-and-appeals",
        title="Pourquoi votre contenu a été masqué, et comment former un recours",
        summary="Ce que signifie un voyage ou un avis masqué, où en voir le motif, et comment demander qu’une personne le réexamine.",
        category="safety",
        schema=SCHEMA_FAQ,
        intro="Si quelque chose que vous avez publié a été masqué, vous recevez une notification, et **Paramètres ▸ État du compte** en garde la trace, avec le motif. La notification ne nomme jamais le voyage — elle peut s’afficher sur un écran verrouillé —, c’est donc là que vous voyez lequel. La plupart des décisions peuvent être contestées, et un recours est lu par une personne.",
        blocks=(
            Block(
                anchor="what-hidden-means",
                heading="Que signifie « masqué » ?",
                kind=KIND_FAQ,
                body="""Personne d’autre ne peut l’ouvrir. **Vous, si** — cela reste dans votre liste avec une bannière expliquant pourquoi, et rien n’est supprimé tant qu’un recours est possible.

Masquer est réversible là où supprimer ne l’est pas, c’est pourquoi c’est la première étape et non la dernière.""",
            ),
            Block(
                anchor="why",
                heading="Pourquoi le mien a-t-il été masqué ?",
                kind=KIND_FAQ,
                body="""Soit assez de personnes différentes l’ont signalé, soit une vérification automatique l’a marqué, soit un modérateur a estimé qu’il enfreint les [règles de la communauté](/guidelines).

Le motif est sur la bannière et dans **Paramètres ▸ État du compte**. Certains masquages sont provisoires — appliqués automatiquement en attendant qu’une personne s’en occupe — et c’est précisément pourquoi ils sont contestables.""",
            ),
            Block(
                anchor="appealing",
                heading="Comment former un recours ?",
                kind=KIND_FAQ,
                body="""**Paramètres ▸ État du compte** liste chaque décision avec un bouton de recours. Expliquez avec vos mots pourquoi vous la jugez erronée.

Un seul recours ouvert par décision, et une seule tentative par décision sur un mois — cette limite existe pour que la file reste assez courte pour que les recours soient réellement lus.""",
            ),
            Block(
                anchor="warnings",
                heading="J’ai reçu un avertissement mais rien n’a été masqué",
                kind=KIND_FAQ,
                body="""Un avertissement est une mention sur votre compte, sans retrait. C’est un signal, et c’est aussi une trace — un deuxième avertissement est enregistré comme un deuxième, il n’est pas fondu dans le premier.

Les avertissements peuvent être contestés comme le reste.""",
            ),
            Block(
                anchor="suspended",
                heading="Tout mon compte est suspendu",
                kind=KIND_FAQ,
                body="""Vous ne pouvez pas vous connecter, le recours ne peut donc pas vivre dans l’application. L’e-mail de suspension contient un lien vers un formulaire web ; si vous ne l’avez plus, le formulaire peut envoyer un nouveau lien à votre adresse.

Les suspensions sont réversibles, et un recours qui aboutit rétablit le compte plutôt que de le reconstruire.""",
            ),
            Block(
                anchor="after",
                heading="Que se passe-t-il après mon recours ?",
                kind=KIND_FAQ,
                body="""Une personne le lit et soit rétablit le contenu, soit maintient la décision, et on vous dit laquelle des deux.

Si une décision est annulée, le contenu revient tel qu’il était — rien n’avait été supprimé entre-temps.""",
            ),
        ),
        keywords=(
            "masqué",
            "caché",
            "supprimé",
            "retrait",
            "modération",
            "recours",
            "contestation",
            "banni",
            "suspendu",
            "avertissement",
            "contenu bloqué",
            "rétabli",
        ),
        related=("report-and-block", "sign-in-and-account-security", "contact"),
        updated="2026-11-09",
    ),
    Article(
        slug="troubleshooting",
        title="Ntripi ne fonctionne pas : problèmes courants et solutions",
        summary="Les messages que l’on rencontre le plus souvent, ce que chacun veut vraiment dire, et quoi faire ensuite.",
        category="troubleshooting",
        schema=SCHEMA_FAQ,
        intro="La plupart des problèmes dans Ntripi viennent de trois choses : deux personnes qui modifient le même voyage, une connexion perdue, ou une étape de compte qui n’a pas encore été faite. Trouvez ci-dessous le message que vous avez vu.",
        blocks=(
            Block(
                anchor="modified-please-reload",
                heading="« Cet itinéraire a été modifié, veuillez recharger »",
                kind=KIND_FAQ,
                body="""Le voyage a changé après que votre écran l’a chargé — généralement parce que vous l’avez ouvert sur un autre appareil, ou parce qu’une personne que vous avez invitée à modifier a enregistré avant vous.

Rechargez le voyage et refaites votre modification. Ntripi refuse l’enregistrement plutôt que d’écraser en silence ce qui est arrivé pendant que vous écriviez.""",
            ),
            Block(
                anchor="someone-else-is-editing",
                heading="« Quelqu’un d’autre est en train de modifier ce voyage »",
                kind=KIND_FAQ,
                body="""Une seule personne peut modifier un voyage à la fois. Quelqu’un d’autre — ou vous, sur un autre appareil — le détient actuellement.

Attendez qu’il ait fini, ou reprenez la main s’il est resté inactif un moment. Si vous êtes le propriétaire, vous pouvez toujours la reprendre. Reprendre la main met fin à la session de l’autre personne : elle en sera informée plutôt que de perdre son travail en silence.""",
            ),
            Block(
                anchor="lost-the-edit",
                heading="J’étais en train de modifier et l’enregistrement ne marche plus",
                kind=KIND_FAQ,
                body="""Quelqu’un a repris le voyage pendant que vous l’aviez ouvert. **Ce que vous avez saisi n’est pas perdu** — l’écran reste exactement tel qu’il était, tous les champs encore remplis.

Deux sorties possibles, et toutes deux préservent votre travail : reprenez le voyage et enregistrez, ou copiez votre texte et collez-le une fois l’autre personne terminée. Rien n’est jeté tant que vous ne quittez pas l’écran vous-même.""",
            ),
            Block(
                anchor="links-not-allowed",
                heading="« Les liens ne sont pas acceptés ici »",
                kind=KIND_FAQ,
                body="""Ntripi n’accepte pas de liens dans ce que vous écrivez — titres, descriptions, notes, avis, noms et bios : ni adresse web, ni adresse e-mail, ni nom de site comme booking.com. La ligne rouge sous le champ cite ce qu’elle a trouvé, et Enregistrer reste grisé tant qu’il est là. Si deux mots se sont collés autour d’un point (lunch.Tours), une espace suffit.

Le seul lien qu’accepte une étape est son lien Google Maps, dans son propre champ — collez-en un dans la recherche de lieu et Ntripi propose de l’y placer. Un identifiant ne peut pas non plus ressembler à une adresse de site : anna.paris se termine comme une adresse, alors qu’anna_paris convient.""",
            ),
            Block(
                anchor="text-too-long",
                heading="« Trop long » sous ce que j’écris",
                kind=KIND_FAQ,
                body="""Chaque texte a une limite : la description d’un voyage 10 000 caractères, sa note sur la meilleure période 4 000, les notes d’une étape, une note colorée et un avis 2 000, une bio 500, un nom 50. À l’approche de la limite, un compteur apparaît sous le champ ; au-delà, il passe au rouge, **Trop long** indique la limite, et Enregistrer reste grisé tant que le texte n’est pas plus court.

Rien de ce que vous tapez ou collez n’est jamais coupé — raccourcissez-le vous-même. Une partie d’une longue description a souvent sa place dans les notes d’une étape.""",
            ),
            Block(
                anchor="image-rejected",
                heading="Ma photo a été refusée lors de l’envoi",
                kind=KIND_FAQ,
                body="""Les envois sont vérifiés automatiquement avant d’être stockés. Une image peut être refusée parce qu’elle est trop petite, parce que son format n’est pas pris en charge, ou pour un contenu qui ne respecte pas les [règles de la communauté](/guidelines).

Essayez une image plus grande, au moins 600 pixels sur son plus petit côté. Si vous pensez qu’un refus était injustifié, [contactez-nous](/help/contact).""",
            ),
            Block(
                anchor="text-rejected",
                heading="Mon texte a été refusé au moment d’enregistrer",
                kind=KIND_FAQ,
                body="""Le texte que vous écrivez est vérifié au regard des [règles de la communauté](/guidelines) avant d’être stocké.

Vous pouvez aussi voir un discret message d’avertissement sous un champ pendant que vous tapez. Celui-là n’est qu’un avertissement — il ne vous bloque jamais et ne modifie jamais ce que vous avez écrit. Les noms de lieux en particulier peuvent déclencher un avertissement sans poser le moindre problème.""",
            ),
            Block(
                anchor="cannot-create",
                heading="Je ne peux pas créer de voyage, en évaluer un, ni suivre quelqu’un",
                kind=KIND_FAQ,
                body="""Ces actions exigent une adresse e-mail vérifiée. Cherchez le lien de vérification dans votre boîte de réception, ou utilisez la bannière de votre profil pour en renvoyer un.

Se connecter avec Google sur la même adresse la vérifie aussi.""",
            ),
            Block(
                anchor="google-unavailable",
                heading="« La connexion avec Google n’est pas disponible sur cet appareil »",
                kind=KIND_FAQ,
                body="""Votre téléphone ne peut pas utiliser la connexion avec Google pour le moment. Sur Android, cela veut presque toujours dire que les **services Google Play** sont absents, désactivés ou pas à jour : mettez-les à jour depuis le Play Store, ou réactivez-les dans les réglages du téléphone, puis réessayez. Sur iPhone ou iPad, c’est plus rare, et cela vient du trousseau de l’appareil ou d’un profil installé par un employeur ou un établissement scolaire.

En attendant, connectez-vous avec votre e-mail et votre mot de passe. Un compte créé avec Google n’a pas de mot de passe : choisissez-en un avec **Mot de passe oublié** sur l’écran de connexion, ou connectez-vous plutôt depuis un navigateur, sur [ntripi.app/app](/app/), où la connexion avec Google fonctionne sans les services Google Play. Un tel compte se supprime aussi sans Google : [ntripi.app/delete-account](/delete-account) vous envoie un lien par e-mail.""",
            ),
            Block(
                anchor="google-email-in-use",
                heading="« Un compte Ntripi utilise déjà cette adresse e-mail, et Google n’a pas vérifié qu’elle vous appartient »",
                kind=KIND_FAQ,
                body="""Un compte Ntripi existe déjà avec cette adresse, et votre compte Google ne confirme pas qu’elle est à vous — ce qui arrive quand un compte Google a été ouvert avec l’adresse d’un autre fournisseur, sans que celle-ci ait jamais été confirmée. Le laisser entrer quand même livrerait le compte Ntripi à quiconque ouvre un compte Google avec l’adresse de quelqu’un d’autre.

Connectez-vous plutôt avec le mot de passe de ce compte : **Mot de passe oublié ?** sur l’écran de connexion vous envoie un lien pour en choisir un nouveau. Ou confirmez l’adresse dans votre compte Google, puis choisissez à nouveau **Continuer avec Google**.

Sur la bannière de vérification de votre profil, le même problème s’affiche ainsi : « Google n’a pas vérifié cette adresse e-mail ». Utilisez plutôt **Renvoyer l’e-mail de vérification**.""",
            ),
            Block(
                anchor="offline",
                heading="Une barre m’indique que je suis hors ligne",
                kind=KIND_FAQ,
                body="""Ntripi a remarqué que la connexion est tombée. Vous pouvez continuer à lire tout ce qui est déjà chargé ; les commandes qui auraient besoin du serveur sont estompées jusqu’à votre retour.

La barre disparaît d’elle-même au retour de la connexion — il n’y a rien à toucher.""",
            ),
            Block(
                anchor="still-stuck",
                heading="Rien de tout cela ne correspond à ce que je vois",
                kind=KIND_FAQ,
                body="Signalez-le depuis l’application : **secouez votre téléphone** et Ntripi capture l’écran pour que vous puissiez entourer le problème avant d’envoyer. Voir [comment nous contacter](/help/contact).",
            ),
        ),
        keywords=(
            "erreur",
            "problème",
            "problèmes",
            "cassé",
            "ne fonctionne pas",
            "échec",
            "bloqué",
            "impossible d’enregistrer",
            "recharger",
            "hors ligne",
            "plantage",
            "bug",
            "réparer",
            "aide",
            "lien",
            "liens",
            "site web",
            "grisé",
            "trop long",
            "limite de caractères",
            "google",
            "se connecter avec google",
            "continuer avec google",
            "services google play",
            "indisponible",
            "pas disponible",
            "interrompue",
            "adresse déjà utilisée",
            "non vérifiée",
        ),
        related=("contact", "getting-started"),
        updated="2026-12-15",
    ),
    Article(
        slug="report-a-bug",
        title="Comment signaler un bug dans Ntripi",
        summary="Secouez votre téléphone pour capturer l’écran, entourez ce qui cloche et envoyez — ou utilisez le bouton sur le web.",
        category="troubleshooting",
        schema=SCHEMA_HOWTO,
        intro="**Secouez votre téléphone.** Ntripi capture l’écran que vous regardiez, vous tend un stylo pour entourer le problème, et l’envoie avec votre commentaire. C’est bien plus rapide que de décrire une mise en page avec des mots, et l’appareil et la version sont joints pour vous.",
        blocks=(
            Block(
                anchor="shake",
                heading="Secouer le téléphone",
                kind=KIND_STEP,
                body="""N’importe où dans l’application, au moment où quelque chose semble anormal. Une capture de cet écran précis est prise.

Il faut deux secousses distinctes, donc une marche ou un trajet en bus ne le déclenchera pas. C’est aussi ignoré quand l’application est en arrière-plan, et il faut attendre quelques secondes avant un nouveau déclenchement.""",
            ),
            Block(
                anchor="draw",
                heading="Entourer le problème",
                kind=KIND_STEP,
                body="""Dessinez directement sur la capture d’écran. Un cercle autour de ce qui ne va pas remplace un paragraphe entier d’explications.

Vous pouvez naviguer pendant que le rapporteur est ouvert si vous devez capturer un autre écran.""",
            ),
            Block(
                anchor="describe",
                heading="Décrire ce qui ne va pas",
                kind=KIND_STEP,
                body="""Dites ce que vous avez fait, ce que vous attendiez, et ce qui s’est produit. Choisir une catégorie — plantage, visuel, données, lenteur, ou autre — est facultatif.

**Envoyer le rapport** reste visible en bas, au-dessus du clavier pendant la saisie. Rien n’est envoyé tant que vous n’appuyez pas dessus.""",
            ),
            Block(
                anchor="what-is-sent",
                heading="Ce qui part avec le signalement",
                body="""Votre commentaire, votre catégorie, la capture d’écran, et des détails techniques sur l’appareil et la version de l’application — les choses fastidieuses à saisir et qui sont toujours les premières questions.

La capture d’écran voit ses métadonnées supprimées comme tout autre envoi. Elle n’est jamais montrée à un autre utilisateur, et les signalements de bugs sont supprimés une fois clos et anciens, parce qu’une capture d’écran peut contenir les informations de quelqu’un d’autre.""",
            ),
            Block(
                anchor="web-and-off",
                heading="Sur le web, ou avec le geste désactivé",
                body="""Les navigateurs ne savent pas détecter une secousse : sur le web, utilisez **Paramètres ▸ Assistance ▸ Signaler un bug**, qui ouvre le même rapporteur.

Si vous avez désactivé le geste sur un téléphone, la même entrée de menu fonctionne toujours. Pour le réactiver : **Paramètres ▸ Assistance ▸ Secouer pour signaler**.""",
            ),
        ),
        keywords=(
            "bug",
            "bugs",
            "signaler",
            "cassé",
            "plantage",
            "retour",
            "secouer",
            "capture d’écran",
            "problème",
            "anomalie",
        ),
        related=("troubleshooting", "contact"),
        updated="2026-10-29",
    ),
    Article(
        slug="contact",
        title="Comment contacter l’assistance Ntripi",
        summary="Où envoyer un bug, un problème de sécurité, une demande de confidentialité ou une question générale — et quoi y mettre.",
        category="about",
        schema=SCHEMA_CONTACT,
        intro="Le moyen le plus rapide de signaler un problème dans l’application est de **secouer votre téléphone** — Ntripi capture l’écran et vous laisse dessiner dessus avant l’envoi. Pour tout le reste, utilisez ci-dessous l’adresse qui correspond à votre besoin.",
        blocks=(
            Block(
                anchor="report-a-bug",
                heading="Signaler un bug depuis l’application",
                body="""**Secouez votre téléphone.** Ntripi prend une capture d’écran, vous tend un stylo pour entourer ce qui ne va pas, et vous laisse ajouter un commentaire et une catégorie avant l’envoi.

La capture part avec le signalement, ce qui vous évite de décrire une mise en page avec des mots. Rien n’est envoyé tant que vous n’appuyez pas sur envoyer.

Vous pouvez désactiver le geste dans **Paramètres ▸ Assistance ▸ Secouer pour signaler**. Sur le web il n’y a pas de secousse : utilisez **Paramètres ▸ Assistance ▸ Signaler un bug**.""",
            ),
            Block(
                anchor="email-us",
                heading="Nous écrire",
                body="""- **[support@ntripi.app](mailto:support@ntripi.app)** — l’application est cassée, ou vous êtes bloqué.
- **[abuse@ntripi.app](mailto:abuse@ntripi.app)** — un contenu ou un comportement qui enfreint les [règles de la communauté](/guidelines), et tout ce qui est urgent concernant la sécurité de quelqu’un.
- **[privacy@ntripi.app](mailto:privacy@ntripi.app)** — demandes de protection des données, et tout ce que couvre la [politique de confidentialité](/privacy).
- **[contact@ntripi.app](mailto:contact@ntripi.app)** — tout le reste.""",
            ),
            Block(
                anchor="what-to-include",
                heading="Quoi indiquer",
                body="""Un signalement est bien plus rapide à traiter avec :

- **Ce que vous avez fait**, dans l’ordre où vous l’avez fait.
- **Ce que vous attendiez**, et ce qui s’est produit à la place.
- **Une capture d’écran**, si le problème est visible.
- **Votre appareil et la version de l’application** — le rapporteur intégré les joint automatiquement, une raison de plus de l’utiliser quand c’est possible.""",
            ),
            Block(
                anchor="reporting-content",
                heading="Signaler un contenu plutôt qu’un bug",
                body="""Pour signaler quelque chose qu’une autre personne a publié, utilisez l’action drapeau sur le voyage, l’avis ou le profil lui-même plutôt que l’e-mail. Cela rejoint directement la file de modération et emporte le contexte avec soi.

Les signalements ne sont pas montrés à la personne signalée.""",
            ),
        ),
        keywords=(
            "assistance",
            "support",
            "e-mail",
            "contact",
            "aide",
            "retour",
            "bug",
            "bugs",
            "signaler",
            "abus",
            "confidentialité",
            "réclamation",
        ),
        related=("troubleshooting",),
        updated="2026-09-01",
    ),
    Article(
        slug="whats-new",
        title="Nouveautés de Ntripi",
        summary="Versions récentes : ce qui a été ajouté, ce qui a changé et ce qui a été corrigé.",
        category="about",
        schema=SCHEMA_RELEASES,
        intro="Ntripi est en développement actif. Chaque version ci-dessous indique ce qui a changé et pourquoi cela peut vous concerner.",
        releases=RELEASES,
        keywords=(
            "journal des modifications",
            "notes de version",
            "mises à jour",
            "nouveautés",
            "version",
            "changements",
            "ce qui a changé",
            "historique",
        ),
        related=("getting-started", "contact"),
        updated="2026-12-09",
    ),
)
