// set : police et taille pour tout le document
#set text(font: "New Computer Modern", size: 11pt)

// set : tous les paragraphes justifiés
#set par(justify: true)

// show : toutes les têtières en majuscules
#show heading: it => upper(it)

// show : tous les liens en bleu et soulignés
#show link: it => underline(text(fill: green, it))

= Test
== Test2

#link("example.com")[example]
