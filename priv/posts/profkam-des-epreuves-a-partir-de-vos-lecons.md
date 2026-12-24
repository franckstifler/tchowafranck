-----
title: ProfKam, des épreuves à partir de vos leçons
slug: profkam-des-epreuves-a-partir-de-vos-lecons
published: true
published_date: 2026-12-24 09:00:00
blurb: ProfKam prépare une épreuve et son corrigé à partir des leçons vraiment faites en classe. Le service n'est pas encore ouvert, et voici ce que je construis.
language: fr
translation_key: profkam-case-study
tags: profkam, case-study, education, elixir, ash, cameroon
-----

Bonjour à tous,

Cet article est un avant-goût. ProfKam n'est pas encore ouvert au public, mais je veux vous montrer ce sur quoi je travaille.

ProfKam aide les enseignants du secondaire au Cameroun à préparer leurs épreuves. L'enseignant coche les leçons déjà vues en classe, compare quelques propositions, puis imprime le sujet et son corrigé.

![Le haut d'une épreuve de physique produite par ProfKam](/images/products/profkam.jpg)

## Le problème

Une épreuve doit couvrir ce qui a été enseigné, et rien d'autre. Le total doit faire 20. Elle doit suivre la structure attendue pour la classe et la matière. Elle ne devrait pas être celle de l'an dernier. Et il faut encore rédiger le corrigé.

Les enseignants font ce travail pour plusieurs classes, plusieurs fois par an, souvent tard le soir.

## Une banque d'exercices, pas un chatbot

ProfKam ne demande pas à une IA d'écrire un sujet au moment du clic. Il choisit des exercices dans une banque qui existe déjà, où chacun est rattaché à une leçon et possède sa réponse et ses points.

Beaucoup d'exercices ont des valeurs qui changent : des noms, des nombres, des listes. Le même exercice peut donner plusieurs versions, et le corrigé suit.

## Les décisions qui ont compté

**Le même tirage donne toujours la même épreuve.** Chaque choix part d'un nombre enregistré, appelé graine. Si l'enseignant revient plus tard, ProfKam peut reconstruire exactement la même épreuve.

**Le barème est exact.** Les points sont répartis au quart de point, et le total est toujours le bon. Cela paraît évident, jusqu'au jour où l'on arrondit cinq nombres.

**Un exercice est une donnée, jamais du code.** Les exercices contiennent de petites formules, et les exécuter comme du code Elixir serait dangereux. ProfKam a son propre petit langage, qui sait calculer et rien d'autre.

**La page compte.** Les épreuves sont mises en page avec Typst, un outil de composition moderne, pour que les formules, les tableaux et les figures s'impriment proprement.

**Une erreur doit être facile à signaler.** L'enseignant peut signaler un problème dans une épreuve. Si l'erreur est confirmée, l'épreuve lui est rendue.

## Ce qui reste à faire

Produire un PDF correct ne suffit pas. Avant l'ouverture, des enseignants de chaque matière doivent résoudre les sujets sans regarder le corrigé. Il faut ensuite les essayer avec de vraies classes pour vérifier que la durée est réaliste.

ProfKam est construit avec Elixir, Ash, Phoenix LiveView, Typst et PostgreSQL. Si vous enseignez au Cameroun et souhaitez l'essayer en avance, [écrivez-moi](/contact).
