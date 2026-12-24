-----
title: Scolaka, de l'appel au bulletin
published: true
published_date: 2026-12-24 11:00:00
blurb: Scolaka aide les lycées et collèges du Cameroun à suivre l'appel, les notes, les bulletins et les frais depuis un téléphone. Au départ, c'était un tout autre projet.
language: fr
translation_key: scolaka-case-study
tags: scolaka, case-study, education, elixir, ash, cameroon
-----

Bonjour à tous,

[Scolaka](https://scolaka.com) est une plateforme pour les lycées et collèges du Cameroun. Elle couvre l'appel, les notes, les bulletins, les emplois du temps, la discipline et les frais, en français et en anglais. Elle est en phase pilote pour l'année 2026-2027, et gratuite pendant cette période.

![La page du censeur dans Scolaka, avec l'avancement de la saisie de chaque enseignant](/images/products/scolaka.jpg)

*Les noms et les notes de ces captures viennent d'un établissement de démonstration. Ce ne sont pas de vraies personnes.*

## Le problème

À la fin d'une séquence, il faut réunir les notes de chaque enseignant, pour chaque classe et chaque matière. Il faut ensuite appliquer les coefficients, calculer les moyennes et les rangs, tenir les conseils de classe et imprimer les bulletins.

Si un seul enseignant est en retard, toute la classe attend. Et le censeur l'apprend souvent au dernier moment.

Dans Scolaka, chacun fait sa part une fois et la personne suivante la trouve prête. L'enseignant fait l'appel et saisit les notes sur son téléphone. Le censeur voit qui est en retard, classe par classe. Le proviseur tient le conseil, puis imprime les bulletins.

![Les résultats d'une classe dans Scolaka, avec les moyennes et les rangs](/images/posts/scolaka-results.jpg)

## J'avais commencé par le mauvais utilisateur

Le projet s'appelait d'abord TeacherAssistant. Il était fait pour un enseignant seul : préparer l'année, noter les leçons faites, suivre le programme.

En septembre 2026, j'ai changé de direction. L'établissement est devenu le produit, et j'ai supprimé l'espace de l'enseignant indépendant. Effacer du code qui marche n'est pas agréable, mais garder deux produits dans une seule application aurait rendu les deux moins bons.

## Les décisions qui ont compté

**Un numéro de téléphone suffit.** Les enseignants se connectent avec leur numéro. Ils n'ont pas besoin d'adresse e-mail.

**Le papier garde sa place.** Pour les classes sans téléphone, l'établissement imprime une feuille d'appel et la saisit ensuite.

**Un bulletin publié ne change plus.** Avant la publication, les notes peuvent être corrigées, avec une validation. Une fois publié, le bulletin est figé, et son code QR permet de vérifier qu'il est authentique.

**Peu de choses sont figées dans le code.** Les coefficients, les frais, les seuils de mention et le calendrier varient. Ce sont donc des réglages.

**Le calcul passe avant l'IA.** Une moyenne ou un rang doit être juste et testé. Cela ne se devine pas.

## Sous le capot

Scolaka est construit avec Elixir, Ash, Phoenix LiveView et PostgreSQL. Les données de chaque établissement sont séparées, et chaque rôle ne voit que ce qui le concerne.

Si vous travaillez dans un établissement, vous pouvez l'inscrire sur [scolaka.com](https://scolaka.com).
