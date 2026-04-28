#let _ = ```typ
exec typst c "$0" --root "$(readlink -f "$0" | xargs dirname)/./"
⁠```
#set document(title: "Introduction à Typst", author: "alp")
#set text(lang: "en")
#set heading(numbering: "1.")
// Import conditionnel : ce bloc n'est lu QUE par ox-typst (l'export
// PDF). Pour toute autre vue (Org dans Emacs, export HTML, etc.) il
// est ignoré — la mise en page ne fuit pas hors du PDF.
//
// Le template gère : page de garde, en-tête de page, numérotation,
// typographie, blocs de code, liens. Voir templates/cours.typ.
#import "templates/cours.typ": cours

#show: cours.with(
  titre: "Introduction à Typst",
  sous-titre: "Découverte de Typst, mise en page et structuration de projets",
  auteur: "alp081",
  // Date du cours — string libre (mois en français, etc.).
  // Variantes possibles :
  //   date: datetime(year: 2026, month: 4, day: 28),  // typé
  //   date: none,                                      // rien
  date: "28 avril 2026",
)
#heading(level: 1)[Avant le cours : préparation de l\u{27}environnement (15m)] #label("org9acfcb4")
#heading(level: 2)[Setup avec Nix (recommandé)] #label("org723502e")
Le dépôt fournit un #raw("flake.nix") qui livre une version cohérente de tout
le toolchain (Typst, Tinymist, polices, Emacs configuré) sans rien
installer sur le système.

Une fois pour toutes :
#enum(enum.item(1)[Installer Nix (multi\u{2d}user) :
#figure([#raw(block: true, lang: "bash", "sh <(curl -L https://nixos.org/nix/install) --daemon")]) #label("orgf1e0c3d")
Puis ouvrez un nouveau shell.],

enum.item(2)[Activer la fonctionnalité #emph[flakes] — soit ponctuellement avec
#raw("--extra-experimental-features 'nix-command flakes'"), soit en
ajoutant à #raw("~/.config/nix/nix.conf") :
#figure([#raw(block: true, lang: "conf", "experimental-features = nix-command flakes")]) #label("org98060e2")],
)

À chaque session :
#figure([#raw(block: true, lang: "bash", "cd <ce-dépôt>
nix develop          # entre dans un shell avec tout l'outillage")]) #label("org514d365")

Le shell expose :
#list(list.item[#raw("typst") — compilateur (avec polices Fira\u{2f}DejaVu intégrées)])#list(list.item[#raw("tinymist") — serveur LSP Typst])#list(list.item[#raw("typstyle") — formatteur Typst])#list(list.item[#raw("clean-emacs") — Emacs lancé avec un #raw("init.el") minimal qui charge
#raw("ox-typst"), #raw("pdf-tools") et #raw("typst-ts-mode") \u{2b} #raw("eglot") (sans toucher à votre
config perso)])#list(list.item[#raw("compile-demo") — compile #raw("demo-ppt.typ") en PDF (smoke test)])

Vérifier que tout marche :
#figure([#raw(block: true, lang: "bash", "compile-demo                # produit demo-ppt.pdf
clean-emacs demo-ppt.org    # puis C-c C-e y o pour exporter et ouvrir")]) #label("org63e8ea4")
#heading(level: 2)[Installation manuelle (fallback)] #label("orgfdfeef7")
Si vous ne pouvez pas utiliser Nix, installez Typst sur votre machine
ainsi que l\u{27}extension pour votre éditeur (VS Code recommandé).
#list(list.item[Mac : #raw("brew install typst")])#list(list.item[Arch : #raw("sudo pacman -S typst")])#list(list.item[Debian \u{2f} Ubuntu : #raw("sudo snap install typst") (Typst n\u{27}est pas encore
dans les dépôts #raw("apt") officiels — voir #link("https://github.com/typst/typst/issues/3679")[issue \u{23}3679] #footnote(link("https://github.com/typst/typst/issues/3679")))])#list(list.item[Universel (toute distro) : binaire pré\u{2d}compilé depuis #link("https://github.com/typst/typst/releases")[github.com\u{2f}typst\u{2f}typst\u{2f}releases] #footnote(link("https://github.com/typst/typst/releases"))])#list(list.item[VS Code : Installez l\u{27}extension \u{22}Tinymist Typst\u{22}])
#heading(level: 1)[But du cours] #label("org3e2a810")
#list(list.item[Donner une vue d\u{27}ensemble de Typst et de son fonctionnement])#list(list.item[Tester les différents modes (Markup, Math, Code)])#list(list.item[Comprendre la structuration de documents complexes (multi\u{2d}fichiers)])#list(list.item[Développer vos connaissances pour automatiser la création de
rapports techniques et de schémas])#list(list.item[Découvrir la création de présentations (slides) en tant que code])
#heading(level: 1)[Réflexion préalable (5m)] #label("org031752b")
Avant qu\u{27}on parle de Typst : prenez 5 minutes pour identifier les
#emph[pires limites] de Word ou Google Docs que vous avez vécues sur un
document long (\u{3e}20 pages).

#list(list.item[Images qui sautent ? Index cassés ? Numérotation qui se décale ?])#list(list.item[Versionnement façon #raw("rapport_final_v3_REAL.docx") ?])#list(list.item[Collaboration : qui a la dernière version ?])

On compare en groupe, puis on découvre comment Typst règle (ou pas) chacun de ces points.
#heading(level: 1)[Qu\u{27}est\u{2d}ce que Typst ?] #label("orge3df8b7")
Vidéo (\u{3c}1 min) : #link("https://www.youtube.com/shorts/VNGdskSvumo")[Composing a Letter in Typst] #footnote(link("https://www.youtube.com/shorts/VNGdskSvumo")) . Avant qu\u{27}on rentre dans
les concepts, regardez à quoi ressemble Typst quand on tape.

Typst est un langage de balisage conçu pour la composition de
documents. Son compilateur est très rapide (écrit en Rust) et intègre
un véritable langage de programmation. Contrairement aux traitements
de texte classiques, le contenu est du texte brut, ce qui le rend
parfaitement versionnable avec Git.

#list(list.item[Vidéo (\u{3c}1 min) : #link("https://www.youtube.com/shorts/fQQI25uNNWc")[Demo des fonctionnalités] #footnote(link("https://www.youtube.com/shorts/fQQI25uNNWc"))])
#heading(level: 2)[Vocabulaire et concepts] #label("orgbbe4ac0")
#figure([#table(columns: 2, [Concept],[Rôle],
[Markup],[Mode texte par défaut (titres #raw(block: false, "="), gras #raw(block: false, "*"), listes #raw(block: false, "-"))],
[Code],[Mode pour le scripting et les variables (délimité par #raw(block: false, "#"))],
[#raw("#include")],[Évalue un autre fichier #raw(".typ") et insère son contenu rendu],
[#raw("#import")],[Importe des fonctions ou des règles de style depuis un autre fichier],
)]) #label("org14e8b7a")

#emph[Récap interactif] : #raw("#import") ou #raw("#include") pour appeler une fonction
définie dans un autre fichier ? (Réponse : #raw("#import"), parce qu\u{27}on veut
#emph[la fonction] dans le scope, pas le contenu rendu du fichier.)
#heading(level: 2)[Mode Math] #label("org82d4a91")
Typst rend les maths #emph[vraiment] rapides à taper. Le mode math s\u{27}active
avec #raw("$...$"). Ce qui prend plusieurs commandes en LaTeX se tape en
quelques caractères :

#figure([#raw(block: true, lang: "typst", "// Inline : $a^2 + b^2 = c^2$
// Bloc (ligne dédiée) :
$ sum_(k=1)^n k = n(n+1)/2 $

// Les symboles se tapent comme ils se prononcent :
$ alpha + beta arrow.r gamma $    // α + β → γ
$ x in RR, y subset NN $          // x ∈ ℝ, y ⊂ ℕ
$ lim_(x -> oo) 1/x = 0 $         // limite vers ∞")]) #label("org8546f66")

Pas besoin de #raw("\frac"), #raw("\mathbb"), #raw("\rightarrow") : #raw("1/x") devient une fraction, #raw("RR") devient
ℝ, #raw("->") devient une flèche, et les parenthèses s\u{27}agrandissent
automatiquement avec leur contenu. Les variables d\u{27}une lettre passent
en italique mathématique sans rien faire.

#emph[Récap interactif] : Comment écrit\u{2d}on ∞ en mode math ? Et la limite
#raw("lim_(x → ∞) 1/x") ? (Réponse : #raw("oo") pour l\u{27}infini ; #raw("lim_(x -> oo) 1/x").)
#heading(level: 2)[Personnaliser : #raw(block: false, "#set") et #raw(block: false, "#show")] #label("orga7afee5")
Deux mécanismes pour modifier le rendu d\u{27}un document. Tout fichier
Typst sérieux passe par ces deux mots\u{2d}clés — c\u{27}est #emph[la] façon de
configurer la mise en page et le style.

#figure([#table(columns: 3, [Mot\u{2d}clé],[Rôle],[Exemple],
[#raw(block: false, "#set")],[Régler les #text(weight: "bold", [paramètres par défaut]) d\u{27}un type d\u{27}élément],[#raw(block: false, "#set par(justify: true)") — paragraphes justifiés],
[#raw(block: false, "#show")],[#text(weight: "bold", [Remplacer ou décorer]) un type d\u{27}élément à chaque occurrence],[#raw(block: false, "#show link: it => text(fill: green, it)")],
)]) #label("org055c81d")

Mémo : #raw("set") règle des #emph[valeurs], #raw("show") règle un #emph[comportement]. La directive
Touying #raw("#show: metropolis-theme.with(...)") utilise #raw("show") pour appliquer
un thème global à tout le document.

#figure([#raw(block: true, lang: "typst", "// set : police et taille pour tout le document
#set text(font: \u{22}New Computer Modern\u{22}, size: 11pt)

// set : tous les paragraphes justifiés
#set par(justify: true)

// show : toutes les têtières en majuscules
#show heading: it => upper(it)

// show : tous les liens en bleu et soulignés
#show link: it => underline(text(fill: green, it))")]) #label("org6c9b32c")

#emph[Récap interactif] : #raw("set") ou #raw("show") pour…
#list(list.item[justifier tous les paragraphes ? (#raw("set") — c\u{27}est un paramètre par
défaut de l\u{27}élément #raw("par"))])#list(list.item[transformer chaque titre en majuscules ? (#raw("show") — c\u{27}est une
transformation, pas un paramètre)])
#heading(level: 2)[Fonctionnement \u{2f} Utilisation] #label("orgb6e2966")
On écrit un fichier #raw(".typ"). On lance la compilation en direct dans le
terminal avec #raw("typst watch main.typ"). Le PDF se mettra à jour à chaque
sauvegarde.
#heading(level: 1)[Test et découverte de l\u{27}outil (30m)] #label("orgba3d9fa")
#list(marker: [#box(stroke: 0.5pt + rgb(0,0,0), width: 8pt, height: 8pt, align(center, " "))], list.item[Créer un dossier personnel pour ce cours
#list(marker: [#box(stroke: 0.5pt + rgb(0,0,0), width: 8pt, height: 8pt, align(center, " "))], list.item[Lancer la commande de compilation #raw("watch") sur un fichier vierge])#list(marker: [#box(stroke: 0.5pt + rgb(0,0,0), width: 8pt, height: 8pt, align(center, " "))], list.item[Tester le mode Markup (titres, paragraphes)])#list(marker: [#box(stroke: 0.5pt + rgb(0,0,0), width: 8pt, height: 8pt, align(center, " "))], list.item[Tester le mode Code (ex: #raw("#let auteur = \u{22}Votre Nom\u{22}"))])#list(marker: [#box(stroke: 0.5pt + rgb(0,0,0), width: 8pt, height: 8pt, align(center, " "))], list.item[Appliquer une règle globale (ex: #raw("#set par(justify: true)"))])])
#heading(level: 1)[Exercices pratiques] #label("org0b1485c")
Utilisez la documentation officielle pour réaliser ces tâches.
#heading(level: 2)[Exercice 1 : Mise en page de base] #label("orgbb80c7c")
#list(marker: [#box(stroke: 0.5pt + rgb(0,0,0), width: 8pt, height: 8pt, align(center, " "))], list.item[Insérer une liste numérotée])#list(marker: [#box(stroke: 0.5pt + rgb(0,0,0), width: 8pt, height: 8pt, align(center, " "))], list.item[Insérer un tableau de 2 colonnes et 3 lignes (#raw("#table()"))])#list(marker: [#box(stroke: 0.5pt + rgb(0,0,0), width: 8pt, height: 8pt, align(center, " "))], list.item[Insérer une image locale avec une légende (#raw("#figure()"))])
#heading(level: 2)[Exercice 2 : Automatisation et fonctions] #label("orga55c0a4")
#list(marker: [#box(stroke: 0.5pt + rgb(0,0,0), width: 8pt, height: 8pt, align(center, " "))], list.item[Créer une variable contenant un tableau de compétences (ex: #raw("(\u{22}Linux\u{22}, \u{22}Docker\u{22}, \u{22}Réseau\u{22})"))])#list(marker: [#box(stroke: 0.5pt + rgb(0,0,0), width: 8pt, height: 8pt, align(center, " "))], list.item[Faire une boucle #raw("#for") pour afficher ces compétences sous forme de liste])#list(marker: [#box(stroke: 0.5pt + rgb(0,0,0), width: 8pt, height: 8pt, align(center, " "))], list.item[Créer une fonction personnalisée #raw("alerte(texte)") qui affiche le texte dans une boîte rouge (#raw("#rect()"))])
#heading(level: 2)[Exercice 2.5 : Le pattern \u{22}template\u{22} (10m)] #label("org180519d")
Une fonction peut faire plus que retourner un encadré : elle peut
#emph[envelopper tout un document] pour appliquer marges, police, en\u{2d}tête et
numérotation. C\u{27}est exactement ce que demande le Challenge Final, et
c\u{27}est aussi le mécanisme derrière la directive Touying #raw("#show:
metropolis-theme.with(...)") que vous avez vue plus haut — un thème #emph[est]
un template.

La syntaxe\u{2d}clé : un paramètre (souvent appelé #raw("body")) reçoit le contenu
de l\u{27}appelant.

#figure([#raw(block: true, lang: "typst", "// `titre:` et `auteur:` ont des valeurs par défaut → ils sont *nommés*,
// donc on peut les passer comme `rapport.with(titre: ..., auteur: ...)`.
// Sans valeur par défaut ils seraient positionnels et `.with` les
// refuserait par nom.
#let rapport(titre: \u{22}Sans titre\u{22}, auteur: \u{22}Anonyme\u{22}, body) = {
  set page(margin: 2cm, header: [_#titre — #auteur_])
  set text(size: 10pt)
  align(center, text(size: 24pt, weight: \u{22}bold\u{22}, titre))
  v(2em)
  body  // ← tout ce qui suit `#show: rapport.with(...)` arrive ici
}

#show: rapport.with(titre: \u{22}Mon rapport\u{22}, auteur: \u{22}Vous\u{22})

= Introduction
Lorem ipsum…")]) #label("orgaddf0b9")

À vous :
#list(marker: [#box(stroke: 0.5pt + rgb(0,0,0), width: 8pt, height: 8pt, align(center, " "))], list.item[Reproduisez ce squelette dans #raw("rapport.typ") et compilez.])#list(marker: [#box(stroke: 0.5pt + rgb(0,0,0), width: 8pt, height: 8pt, align(center, " "))], list.item[Ajoutez une numérotation des pages dans le pied de page
(cherchez #raw("page(footer: ...)") dans la doc — indice :
#raw("counter(page).display()")).])#list(marker: [#box(stroke: 0.5pt + rgb(0,0,0), width: 8pt, height: 8pt, align(center, " "))], list.item[Supprimez la ligne #raw("#show: rapport.with(...)") et compilez à
nouveau. Comparez : que fait #emph[vraiment] #raw("#show:") ?])

#emph[Récap interactif] : #raw("body") est un paramètre #emph[spécial] ou un paramètre
ordinaire ? (Réponse : ordinaire — on aurait pu l\u{27}appeler #raw("doc") ou
#raw("contenu"). Ce qui le rend \u{22}spécial\u{22}, c\u{27}est la position : #raw("#show:
f.with(...)") passe le reste du document comme dernier argument
positionnel.)
#heading(level: 2)[Exercice 3 : Architecture multi\u{2d}fichiers] #label("org5c47598")
C\u{27}est la structure indispensable pour ne pas perdre le contrôle sur un
gros projet (comme un travail de diplôme).
#list(marker: [#box(stroke: 0.5pt + rgb(0,0,0), width: 8pt, height: 8pt, align(center, " "))], list.item[Créer un fichier #raw("chapitre1.typ") contenant du texte])#list(marker: [#box(stroke: 0.5pt + rgb(0,0,0), width: 8pt, height: 8pt, align(center, " "))], list.item[Dans votre fichier principal, utilisez #raw("#include \u{22}chapitre1.typ\u{22}")])#list(marker: [#box(stroke: 0.5pt + rgb(0,0,0), width: 8pt, height: 8pt, align(center, " "))], list.item[Générer automatiquement une table des matières au début du
document principal avec #raw("#outline()")])

#emph[Récap interactif] : Vous voulez utiliser votre fonction #raw("alerte()")
(Exercice 2) depuis votre #raw("main.typ") — vous écrivez #raw("#include \u{22}ex2.typ\u{22}")
ou #raw("#import \u{22}ex2.typ\u{22}: alerte") ? (Réponse : #raw("#import") ; #raw("#include") n\u{27}expose
pas les fonctions, il insère le contenu #emph[rendu] du fichier.)
#heading(level: 1)[Excursion : Typst Universe (10m)] #label("orgdee4347")
Avant de passer à Touying, allez fouiner sur #link("https://typst.app/universe/")[Typst Universe] #footnote(link("https://typst.app/universe/")) — le
registre central des packages. C\u{27}est l\u{27}équivalent de #raw("npm"), #raw("crates.io") ou
#raw("PyPI"), mais pour le typesetting.

L\u{27}idée : trouver un package qui résout un problème #emph[que vous avez déjà
eu] et l\u{27}essayer.

#list(marker: [#box(stroke: 0.5pt + rgb(0,0,0), width: 8pt, height: 8pt, align(center, " "))], list.item[Ouvrez la page Universe dans votre navigateur])#list(marker: [#box(stroke: 0.5pt + rgb(0,0,0), width: 8pt, height: 8pt, align(center, " "))], list.item[Cherchez un package qui vous parle (CV, diagrammes, encadrés,
glossaire…)])#list(marker: [#box(stroke: 0.5pt + rgb(0,0,0), width: 8pt, height: 8pt, align(center, " "))], list.item[Lisez son #raw("README") sur la page du package])#list(marker: [#box(stroke: 0.5pt + rgb(0,0,0), width: 8pt, height: 8pt, align(center, " "))], list.item[Importez\u{2d}le dans un fichier de test :
#figure([#raw(block: true, lang: "typst", "#import \u{22}@preview/<nom-du-package>:<version>\u{22}: *")]) #label("org3e99e3f")])#list(marker: [#box(stroke: 0.5pt + rgb(0,0,0), width: 8pt, height: 8pt, align(center, " "))], list.item[Reproduisez l\u{27}exemple le plus simple de la doc])

Quelques pistes pour démarrer :
#list(list.item[#raw("cetz") — diagrammes et schémas en code (architectures réseau, graphes…)])#list(list.item[#raw("fletcher") — graphes orientés et diagrammes commutatifs])#list(list.item[#raw("modern-cv") — CV])#list(list.item[#raw("showybox") — encadrés stylisés (notes, warnings, théorèmes)])#list(list.item[#raw("glossarium") — glossaires et index])

#emph[Récap interactif] : à quel moment Typst télécharge\u{2d}t\u{2d}il le package que
vous venez d\u{27}importer ? (réponse dans la section suivante)
#heading(level: 1)[Créer des présentations avec Touying] #label("orgf291dc7")
Typst n\u{27}est pas limité aux documents A4. Le package #raw("touying") permet de
générer des diaporamas (slides) directement sous forme de code. C\u{27}est
particulièrement utile pour faire des présentations techniques
incluant des blocs de code complexes.
#heading(level: 2)[Installation et fonctionnement] #label("org6ae3ea5")
Dans Typst, il n\u{27}y a pas d\u{27}installation manuelle via le terminal. Le
compilateur télécharge et met en cache automatiquement les dépendances
déclarées dans votre code. Il suffit d\u{27}importer le paquet au début de
votre fichier :

#figure([#raw(block: true, lang: "typst", "#import \u{22}@preview/touying:0.7.1\u{22}: *
#import themes.metropolis: *
#show: metropolis-theme.with(aspect-ratio: \u{22}16-9\u{22})")]) #label("org513f8fc")

Touying 0.7.x demande Typst ≥ 0.13. Le shell Nix livre Typst 0.14.
#heading(level: 2)[Intégration avec ox\u{2d}typst (Emacs \u{2f} Org\u{2d}mode)] #label("org7431c60")
Est\u{2d}ce que Touying fonctionne avec le moteur #raw("ox-typst") ? Oui, à
condition de ne pas mélanger sa logique (16:9, #raw("#pause"), slides) avec
celle d\u{27}un rapport classique (A4, chapitres continus).

#text(weight: "bold", [Bonne pratique :]) Créez un fichier séparé (ex: #raw("presentation.org")). Au
lieu d\u{27}utiliser des en\u{2d}têtes Org, on injecte un bloc #raw("#+BEGIN_EXPORT
typst") directement dans le préambule du fichier — c\u{27}est ce bloc qui
donne à #raw("ox-typst") le préambule Touying à recopier dans le #raw(".typ") généré :

#figure([#raw(block: true, lang: "org", "#+BEGIN_EXPORT typst
#import \u{22}@preview/touying:0.7.1\u{22}: *
#import themes.metropolis: *
#show: metropolis-theme.with(
  aspect-ratio: \u{22}16-9\u{22},
  config-info(title: [Mon titre], author: [Moi]),
)
#+END_EXPORT")]) #label("org86e0391")

#text(weight: "bold", [Mapping Org → Typst → Touying]) (à connaître par cœur) :

#figure([#table(columns: 3, [Org],[Typst généré],[Effet dans Touying],
[#raw(block: false, "*") (H1)],[#raw(block: false, "=")],[Section],
[#raw(block: false, "**") (H2)],[#raw(block: false, "==")],[Slide],
[#raw(block: false, "- item")],[liste à puces],[Liste à puces],
[#raw(block: false, "#+TYPST:")],[ligne Typst],[Injection brute],
)]) #label("orgea8c9ca")

Piège classique : un #raw(block: false, "*") tout seul ne crée pas une slide — c\u{27}est une
section. Vos slides doivent être des #raw(block: false, "**"). Voir #raw("demo-ppt.org") pour un
exemple complet qui compile.
#heading(level: 2)[Lancer l\u{27}export depuis Emacs] #label("orgfb05c6f")
Une fois le fichier #raw(".org") prêt, #raw("ox-typst") expose trois raccourcis sous
le préfixe d\u{27}export Org (#raw("C-c C-e")) :

#figure([#table(columns: 2, [Raccourci],[Effet],
[#raw("C-c C-e y t")],[Exporter en #raw(".typ") seulement],
[#raw("C-c C-e y p")],[Exporter en PDF],
[#raw("C-c C-e y o")],[Exporter en PDF et l\u{27}ouvrir],
)]) #label("orgf4d831b")

Avec le #raw("clean-emacs") du dépôt, #raw("C-c C-e y o") ouvre le PDF dans
#raw("pdf-view-mode") en split horizontal, avec #raw("auto-revert") activé : chaque
ré\u{2d}export met à jour le buffer PDF automatiquement, sans toucher à la
fenêtre. C\u{27}est ça, le vrai cycle \u{22}as\u{2d}a\u{2d}code\u{22} — édit → #raw("C-c C-e y o") → on
voit le résultat dans la moitié droite de l\u{27}écran.
#heading(level: 2)[Exercice 4 : Votre premier diaporama] #label("orgfd6d771")
#list(marker: [#box(stroke: 0.5pt + rgb(0,0,0), width: 8pt, height: 8pt, align(center, " "))], list.item[Créez un nouveau fichier #raw("slides.typ") (ou #raw("slides.org") si vous utilisez Emacs).])#list(marker: [#box(stroke: 0.5pt + rgb(0,0,0), width: 8pt, height: 8pt, align(center, " "))], list.item[Initialisez le package #raw("touying") avec le thème de base.])#list(marker: [#box(stroke: 0.5pt + rgb(0,0,0), width: 8pt, height: 8pt, align(center, " "))], list.item[Créez une slide de titre.])#list(marker: [#box(stroke: 0.5pt + rgb(0,0,0), width: 8pt, height: 8pt, align(center, " "))], list.item[Créez une deuxième slide contenant trois points importants.])#list(marker: [#box(stroke: 0.5pt + rgb(0,0,0), width: 8pt, height: 8pt, align(center, " "))], list.item[Utilisez la commande Typst #raw("#pause") entre vos éléments pour qu\u{27}ils apparaissent un par un au clic.])
#heading(level: 1)[Demo live de cas d\u{27}usages avancés] #label("org8df547d")
Je vous montre comment Typst règle des problèmes classiques en
informatique :

#list(list.item[#text(weight: "bold", [Les schémas techniques]) : Utilisation du package #raw("CeTZ") pour dessiner
des graphes ou des architectures réseau directement en code. Ça ne
pixelise jamais et ça se modifie en changeant une ligne.])#list(list.item[#text(weight: "bold", [La bibliographie]) : Gestion des sources via un fichier #raw(".bib"). Typst
formate automatiquement les citations dans le texte et génère la
page de références finale.])#list(list.item[#text(weight: "bold", [Typst comme moteur (Backend)]) : La preuve par l\u{27}exemple. Ce document
même que vous lisez est écrit en Org\u{2d}mode. Je vais exécuter #raw("ox-typst")
devant vous, et vous verrez Emacs générer le code Typst en
arrière\u{2d}plan et le PDF final de ce cours de manière instantanée.])
#heading(level: 2)[Le saviez\u{2d}vous ? Typst ne s\u{27}arrête pas au PDF] #label("org7d52a7f")
Quelques angles morts moins connus de ce que #raw("typst") sait faire :

#list(list.item[#text(weight: "bold", [Export HTML]) (expérimental) — #raw("typst compile --format html doc.typ")
produit du HTML statique. Pas encore 100% supporté ; toutes les
primitives de mise en page n\u{27}ont pas d\u{27}équivalent web.])#list(list.item[#text(weight: "bold", [Typst dans PowerPoint]) via le projet communautaire #raw("pptypst") :
#list(list.item[Vidéo (\u{3c}1 min) : #link("https://www.youtube.com/shorts/O-FMtAGROdA")[Typst Universe in PowerPoint] #footnote(link("https://www.youtube.com/shorts/O-FMtAGROdA"))])])#list(list.item[#text(weight: "bold", [Aperçu web]) — #link("https://typst.app")[typst.app] #footnote(link("https://typst.app")) propose un éditeur en ligne avec
compilation instantanée, utile pour partager rapidement un snippet
sans rien installer.])#list(list.item[#text(weight: "bold", [LSP éditeur\u{2d}agnostique]) — #raw("tinymist") se branche dans VS Code,
Emacs (eglot), Neovim, Helix… avec autocomplétion et erreurs en
temps réel.])
#heading(level: 1)[Challenge Final : Le squelette de rapport] #label("org0eefeef")
Assemblez vos connaissances pour créer une structure de rapport
technique réutilisable.
#heading(level: 2)[Contraintes techniques :] #label("org982cfa3")
#list(marker: [#box(stroke: 0.5pt + rgb(0,0,0), width: 8pt, height: 8pt, align(center, " "))], list.item[Le projet doit contenir au moins 3 fichiers : #raw("main.typ"),
#raw("style.typ") (pour le design), et #raw("contenu.typ").])#list(marker: [#box(stroke: 0.5pt + rgb(0,0,0), width: 8pt, height: 8pt, align(center, " "))], list.item[Le fichier #raw("style.typ") doit contenir une fonction de template qui
configure les marges, la police et l\u{27}en\u{2d}tête (header) avec
numérotation des pages.])#list(marker: [#box(stroke: 0.5pt + rgb(0,0,0), width: 8pt, height: 8pt, align(center, " "))], list.item[Le fichier #raw("main.typ") importe le style, définit des variables
(Titre du projet, Date) et inclut le contenu.])#list(marker: [#box(stroke: 0.5pt + rgb(0,0,0), width: 8pt, height: 8pt, align(center, " "))], list.item[Le document final doit contenir une table des matières
fonctionnelle et du code source formaté (avec la coloration
syntaxique Typst, #raw("```")).])

Je circulerai pour vous aider. Montrez\u{2d}moi l\u{27}arborescence de vos
fichiers et le PDF généré pour validation.
#heading(level: 1)[Des questions ?] #label("org01c343d")
La documentation et les messages d\u{27}erreur du compilateur dans votre
terminal sont très clairs (pas vraiment mais c\u{27}est ce qui est fun :)).

#list(list.item[#link("https://typst.app/docs/")[Documentation officielle Typst] #footnote(link("https://typst.app/docs/"))])#list(list.item[#link("https://typst.app/universe/")[Typst Universe (Packages externes)] #footnote(link("https://typst.app/universe/"))])
