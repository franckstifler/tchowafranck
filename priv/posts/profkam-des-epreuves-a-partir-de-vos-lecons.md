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

![Le haut d'une épreuve de physique produite par ProfKam](/images/products/profkam.jpg){:width="910" height="478" fetchpriority="high"}

## Le problème

Une épreuve doit couvrir ce qui a été enseigné, et rien d'autre. Le total doit faire 20. Elle doit suivre la structure attendue pour la classe et la matière. Elle ne devrait pas être celle de l'an dernier. Et il faut encore rédiger le corrigé.

Les enseignants font ce travail pour plusieurs classes, plusieurs fois par an, souvent tard le soir.

## Ce que fait ProfKam

- **Choisir les leçons.** ProfKam coche celles qui ont été faites en classe et pas encore évaluées, et l'enseignant corrige la liste.
- **Comparer trois propositions,** avec les exercices, les leçons et les points de chacune.
- **Imprimer** le sujet et son corrigé en PDF.
- **Retoucher le sujet :** modifier une question, remplacer un exercice ou ajuster les points.
- **Créer un sujet B** pour la table voisine, avec la même structure et le même barème.
- **Préparer un rattrapage** pour les absents, sans reprendre les exercices du premier sujet.
- **Faire une interrogation** rapide sur une ou deux leçons, notée sur 5 ou sur 10.

Certaines de ces fonctions dépendront de la formule choisie.

## Une banque d'exercices, pas un chatbot

ProfKam ne demande pas à une IA d'écrire un sujet au moment du clic. Il choisit des exercices dans une banque qui existe déjà, où chacun est rattaché à une leçon et possède sa réponse et ses points.

Beaucoup d'exercices ont des valeurs qui changent : des noms, des nombres, des listes. Le même exercice peut donner plusieurs versions, et le corrigé suit.

## Les décisions qui ont compté

**Le même tirage donne toujours la même épreuve.** Chaque choix au hasard part d'un nombre enregistré, appelé graine. Erlang a ce qu'il faut : un générateur qui reçoit son état et rend le suivant.

```elixir
state = :rand.seed_s(:exsss, {42, 0, 0})
{first, state} = :rand.uniform_s(20, state)
{second, _state} = :rand.uniform_s(20, state)

{first, second}
# {20, 14}, aujourd'hui comme demain
```

Aucun état n'est caché quelque part dans le processus. Avec le même exercice et la même graine, ProfKam retrouve les mêmes valeurs, et le corrigé correspond toujours au sujet.

**Le barème est exact.** Prenez six questions égales pour un total de 5 points. Chacune devrait valoir 0,83, ce qu'aucun enseignant n'écrit sur un sujet. Arrondies au quart de point, elles valent 0,75 et le total tombe à 4,5. ProfKam compte donc en quarts, qui sont des nombres entiers, et donne ce qui manque à la plus grosse question, ou à la première si elles sont égales :

```elixir
Points.share([1, 1, 1, 1, 1, 1], 5)
# [1.25, 0.75, 0.75, 0.75, 0.75, 0.75]
```

Le total est de nouveau 5. L'enseignant peut toujours changer les points à la main.

**Un exercice est une donnée, jamais du code.** Les exercices contiennent de petites formules, comme « la vitesse multipliée par le temps ». La solution facile en Elixir est `Code.eval_string`, mais une ligne dans un exercice pourrait alors tout faire sur le serveur. ProfKam a son propre petit langage, avec des nombres, du texte, des comparaisons et une vingtaine de fonctions. Il ne peut ni ouvrir un fichier ni appeler un autre module, car ces mots n'y existent pas. Les nombres et la profondeur sont aussi limités : une mauvaise formule donne une erreur et ne bloque pas la machine.

**La page compte.** Les épreuves sont mises en page avec Typst, un outil de composition moderne, pour que les formules, les tableaux et les figures s'impriment proprement.

**Une erreur doit être facile à signaler.** L'enseignant peut signaler un problème dans une épreuve. Si l'erreur est confirmée, l'épreuve lui est rendue.

## Ce qui reste à faire

Produire un PDF correct ne suffit pas. Avant l'ouverture, des enseignants de chaque matière doivent résoudre les sujets sans regarder le corrigé. Il faut ensuite les essayer avec de vraies classes pour vérifier que la durée est réaliste.

ProfKam est construit avec Elixir, Ash, Phoenix LiveView, Typst et PostgreSQL.

## Je cherche des enseignants

Si vous enseignez dans un lycée ou un collège au Cameroun, j'aimerais échanger avec vous, quelle que soit votre matière. Vous pourriez essayer ProfKam avant son ouverture, résoudre quelques sujets, et me dire ce qu'un vrai enseignant n'accepterait jamais. [Écrivez-moi](/contact) avec votre matière et vos classes.
