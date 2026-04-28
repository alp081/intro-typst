#let _ = ```typ
exec typst c "$0" --root "$(readlink -f "$0" | xargs dirname)/./"
⁠```
#set document(title: "Diaporamas As-A-Code : Touying et ox-typst", date: datetime(year: 2026, month: 4, day: 23), author: "alp081")
#set text(lang: "fr")
#set text(lang: "fr")
#set heading(numbering: "1.")
#import "@preview/touying:0.7.1": *
#import themes.metropolis: *

#show: metropolis-theme.with(
  aspect-ratio: "16-9",
  config-info(
    title: [Diaporamas As-A-Code],
    subtitle: [Touying et ox-typst],
    author: [alp],
    date: datetime.today(),
  ),
)

#title-slide[
  #text(size: 2em, weight: "bold")[Diaporamas As-A-Code]

  #v(0.5em)
  #text(size: 1.2em)[Touying et ox-typst]

  #v(2em)
  alp · #datetime.today().display()
]
= Changement de paradigme
 #label("orgc5bf4a4")
== Nouveau regard sur les slides
 #label("org5e8c859")
Oubliez la souris, les alignements au pixel et les polices qui sautent d\u{27}un poste à l\u{27}autre.

Ici, le diaporama devient du #text(weight: "bold", [code source]).
== But du module
 #label("orgd5bc6ea")
#list(list.item[Comprendre le gestionnaire de paquets Typst (Universe).])#list(list.item[Initialiser une présentation avec #raw("touying").])#list(list.item[Interfacer Emacs (#raw("org-mode")) avec Typst via #raw("ox-typst").])#list(list.item[Automatiser la création de slides à partir de notes de réunion.])
= Touying
 #label("org805d624")
== C\u{27}est quoi ?
 #label("org6c769d0")
#raw("Touying") est le package de référence de l\u{27}écosystème Typst pour les présentations.

#pause

Il remplace avantageusement LaTeX Beamer :

#pause

#list(list.item[syntaxe beaucoup plus légère])
#pause
#list(list.item[compilation quasi instantanée])
#pause
#list(list.item[animations natives (#raw(block: false, "#pause"), #raw(block: false, "#only"), #raw(block: false, "#uncover"))])
== Installation ? Aucune.
 #label("org9124892")
Contrairement à #raw("pip") ou #raw("npm"), pas de commande à taper.

Le compilateur Typst télécharge et met en cache automatiquement :

#figure([#raw(block: true, lang: "typst", "#import \u{22}@preview/touying:0.7.1\u{22}: *
#import themes.simple: *")]) #label("org4aebdce")

Cette ligne #text(weight: "bold", [importe et \u{22}installe\u{22}]) Touying en une fois.
= Intégration Emacs
 #label("org33f5264")
== Pourquoi ne pas écrire du Typst ?
 #label("orgfcb4474")
Parce qu\u{27}on est dans Emacs. On écrit de l\u{27}#text(weight: "bold", [Org\u{2d}mode]), #raw("ox-typst") s\u{27}occupe du reste.

Pipeline :

#figure([#raw(block: true, lang: "text", "fichier.org → ox-typst → fichier.typ → typst compile → fichier.pdf")]) #label("orgd58b140")
== Mapping Org → Typst → Touying
 #label("org0b838fb")
#figure([#table(columns: 3, [Org],[Typst généré],[Effet dans Touying],
[#raw(block: false, "*") (H1)],[#raw(block: false, "=")],[Section],
[#raw(block: false, "**") (H2)],[#raw(block: false, "==")],[Slide],
[#raw(block: false, "- item")],[liste à puces],[Liste à puces],
[#raw(block: false, "#+TYPST:")],[ligne Typst],[Injection brute],
)]) #label("orga9f3b71")

#text(weight: "bold", [Piège classique]) : un #raw(block: false, "*") tout seul ne crée pas de slide — il crée une section.
Vos slides doivent être des #raw(block: false, "**").
= Atelier : Pitch Deck Technique (30m)
 #label("orgf8db0fd")
== Objectif
 #label("org3d39f8d")
Créer une présentation de #text(weight: "bold", [4 slides]) décrivant une techno de votre choix (Docker, Nix, Typst...).

Tout le travail se fait dans un seul fichier #raw(".org").
== Étape 1 — Le squelette
 #label("org67c67c4")
#list(marker: [#box(stroke: 0.5pt + rgb(0,0,0), width: 8pt, height: 8pt, align(center, " "))], list.item[Créer #raw("pitch.org")])#list(marker: [#box(stroke: 0.5pt + rgb(0,0,0), width: 8pt, height: 8pt, align(center, " "))], list.item[Ajouter #raw("#+TITLE:"), #raw("#+AUTHOR:"), #raw("#+DATE: <YYYY-MM-DD>")])#list(marker: [#box(stroke: 0.5pt + rgb(0,0,0), width: 8pt, height: 8pt, align(center, " "))], list.item[Ajouter un bloc #raw("#+BEGIN_EXPORT typst ... #+END_EXPORT") avec l\u{27}import de Touying et #raw("simple-theme")])
== Étape 2 — Le contenu
 #label("org7eacdd5")
#list(marker: [#box(stroke: 0.5pt + rgb(0,0,0), width: 8pt, height: 8pt, align(center, " "))], list.item[Slide d\u{27}intro (#raw(block: false, "**")) avec un court paragraphe])#list(marker: [#box(stroke: 0.5pt + rgb(0,0,0), width: 8pt, height: 8pt, align(center, " "))], list.item[Slide listant 3 avantages (liste #raw(block: false, "-"))])#list(marker: [#box(stroke: 0.5pt + rgb(0,0,0), width: 8pt, height: 8pt, align(center, " "))], list.item[Slide avec un bloc #raw(block: false, "#+BEGIN_SRC")])
== Étape 3 — Animations incrémentales
 #label("orgba34f68")
L\u{27}essence d\u{27}une présentation : ne pas tout révéler d\u{27}un coup.

Utilisez la directive #raw(block: false, "#+TYPST: #pause") entre chaque puce pour qu\u{27}elles apparaissent au clic.
== Étape 4 — Compilation
 #label("org7d75b2b")
#list(marker: [#box(stroke: 0.5pt + rgb(0,0,0), width: 8pt, height: 8pt, align(center, " "))], list.item[#raw("C-c C-e y p") (ou #raw("y o") pour ouvrir après export)])#list(marker: [#box(stroke: 0.5pt + rgb(0,0,0), width: 8pt, height: 8pt, align(center, " "))], list.item[Vérifier : format paysage 16:9 ?])#list(marker: [#box(stroke: 0.5pt + rgb(0,0,0), width: 8pt, height: 8pt, align(center, " "))], list.item[Vérifier : les #raw(block: false, "#pause") génèrent bien plusieurs pages PDF ?])
= Dépannage
 #label("org8614058")
== Ça ne ressemble pas à un diaporama ?
 #label("org31a0be1")
Vérifier dans l\u{27}ordre :

#list(marker: [#box(stroke: 0.5pt + rgb(0,0,0), width: 8pt, height: 8pt, align(center, " "))], list.item[Le bloc #raw("#+BEGIN_EXPORT typst") est bien #text(weight: "bold", [avant]) le premier titre])#list(marker: [#box(stroke: 0.5pt + rgb(0,0,0), width: 8pt, height: 8pt, align(center, " "))], list.item[Vous utilisez #raw(block: false, "**") (pas #raw(block: false, "*")) pour les slides])#list(marker: [#box(stroke: 0.5pt + rgb(0,0,0), width: 8pt, height: 8pt, align(center, " "))], list.item[#raw("typst --version") ≥ 0.13 (Touying 0.7.x demande Typst récent)])#list(marker: [#box(stroke: 0.5pt + rgb(0,0,0), width: 8pt, height: 8pt, align(center, " "))], list.item[L\u{27}override #raw("org-typst-headline") est bien chargé dans votre config Emacs])#list(marker: [#box(stroke: 0.5pt + rgb(0,0,0), width: 8pt, height: 8pt, align(center, " "))], list.item[Vous exportez avec le backend #raw("typst") (#raw("C-c C-e y")), pas #raw("latex")])
== Logs utiles
 #label("orgc9df065")
En cas de plantage :

#list(list.item[Le tampon #raw("*Org Typst Export*") montre le #raw(".typ") généré])#list(list.item[La ligne de compilation #raw("typst") s\u{27}affiche dans #raw("*Messages*")])#list(list.item[#raw("M-x toggle-debug-on-error") pour tracer les plantages côté Emacs])#list(list.item[Compiler manuellement le #raw(".typ") permet d\u{27}isoler Typst vs ox\u{2d}typst])
= Ressources
 #label("orgdec79f4")
== Liens
 #label("orgd80766b")
#list(list.item[#link("https://github.com/touying-typ/touying")[Touying — dépôt officiel] #footnote(link("https://github.com/touying-typ/touying"))])#list(list.item[#link("https://touying-typ.github.io/")[touying\u{2d}typ.github.io] #footnote(link("https://touying-typ.github.io/")) — documentation])#list(list.item[#link("https://github.com/jmpunkt/ox-typst")[jmpunkt\u{2f}ox\u{2d}typst] #footnote(link("https://github.com/jmpunkt/ox-typst")) — exporteur Org → Typst])#list(list.item[#link("https://typst.app/universe")[Typst Universe] #footnote(link("https://typst.app/universe")) — registre de paquets])
