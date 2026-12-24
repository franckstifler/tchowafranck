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

![La page du censeur dans Scolaka, avec l'avancement de la saisie de chaque enseignant](/images/products/scolaka.jpg){:width="960" height="504" fetchpriority="high"}

*Les noms et les notes de ces captures viennent d'un établissement de démonstration. Ce ne sont pas de vraies personnes.*

## Le problème

À la fin d'une séquence, il faut réunir les notes de chaque enseignant, pour chaque classe et chaque matière. Il faut ensuite appliquer les coefficients, calculer les moyennes et les rangs, tenir les conseils de classe et imprimer les bulletins.

Si un seul enseignant est en retard, toute la classe attend. Et le censeur l'apprend souvent au dernier moment.

Dans Scolaka, chacun fait sa part une fois et la personne suivante la trouve prête. L'enseignant fait l'appel et saisit les notes sur son téléphone. Le censeur voit qui est en retard, classe par classe. Le proviseur tient le conseil, puis imprime les bulletins.

![Les résultats d'une classe dans Scolaka, avec les moyennes et les rangs](/images/posts/scolaka-results.jpg){:width="960" height="504" loading="lazy"}

## Ce que fait Scolaka

- **Chaque jour :** l'appel, les absences et leurs motifs, la discipline et les leçons faites.
- **Les notes :** la saisie au téléphone, ou la saisie rapide par l'établissement de la feuille d'un enseignant.
- **Le suivi :** qui a saisi ses notes, classe par classe, et qui est en retard.
- **Les bulletins :** moyennes, rangs, conseils de classe, tableau d'honneur, et impression avec un code QR.
- **Les emplois du temps :** un par classe. Si un enseignant est attendu à deux endroits, c'est affiché en rouge avec des solutions.
- **Les frais :** tranches, paiements, reçus et soldes.
- **Les élèves :** import des listes, photos et cartes scolaires.

## J'avais commencé par le mauvais utilisateur

Le projet s'appelait d'abord TeacherAssistant. Il était fait pour un enseignant seul : préparer l'année, noter les leçons faites, suivre le programme.

En septembre 2026, j'ai changé de direction. L'établissement est devenu le produit, et j'ai supprimé l'espace de l'enseignant indépendant. Effacer du code qui marche n'est pas agréable, mais garder deux produits dans une seule application aurait rendu les deux moins bons.

## Les décisions qui ont compté

**Un numéro de téléphone suffit.** Les enseignants se connectent avec leur numéro. Ils n'ont pas besoin d'adresse e-mail.

**Le papier garde sa place.** Pour les classes sans téléphone, l'établissement imprime une feuille d'appel et la saisit ensuite.

**Un bulletin publié ne change plus.** Ce point mérite sa propre partie, juste en dessous.

**Peu de choses sont figées dans le code.** Les coefficients, les frais, les seuils de mention et le calendrier varient. Ce sont donc des réglages.

**Le calcul passe avant l'IA.** Une moyenne ou un rang doit être juste et testé. Cela ne se devine pas.

## Suivre une note jusqu'au bulletin

Une note semble être un simple nombre. Dans un établissement, la vraie question est de savoir qui peut la changer, et jusqu'à quand.

**Avant la date limite, l'enseignant est libre.** Chaque séquence a ses dates, et son état se calcule à partir d'elles :

```elixir
cond do
  locked?(period, today) -> :locked
  not_started?(period, today) -> :not_started
  entry_not_open?(period, today) -> :not_open
  true -> :open
end
```

Personne ne doit penser à fermer la séquence. Le lendemain de la date limite, à l'heure du Cameroun, les notes sont verrouillées.

**Après la date limite, l'enseignant demande.** Il donne la nouvelle note et un motif, puis le proviseur ou le censeur accepte ou refuse. Mais la note a pu changer entre la demande et la décision. La demande garde donc l'ancienne valeur, et la validation la vérifie d'abord :

```elixir
cond do
  correction.status != :pending -> {:error, :already_decided}
  current_mark != correction.mark_when_asked -> {:error, :stale}
  true -> approve(correction)
end
```

Sans cette vérification, une vieille demande pourrait effacer en silence une correction plus récente.

**Après la publication, le bulletin est une photographie.** Publier ne pose pas une étiquette « publié » sur des calculs en direct. Scolaka enregistre le résultat complet : notes, moyennes, rangs et décision du conseil. Si un coefficient change le mois suivant, les bulletins déjà imprimés restent vrais. En cas d'erreur, l'établissement peut retirer la publication et publier de nouveau, et la première reste dans l'historique.

**Le code QR est signé.** Il contient l'identité du bulletin et une signature que seul le serveur peut produire. Changer un seul caractère le rend invalide. La personne qui le scanne voit le nom de l'élève, l'établissement, la classe, la période, et si le bulletin est toujours valable.

## Sous le capot

Scolaka est construit avec Elixir, Ash, Phoenix LiveView et PostgreSQL. Les données de chaque établissement sont séparées, et chaque rôle ne voit que ce qui le concerne.

Si vous travaillez dans un établissement, vous pouvez l'inscrire sur [scolaka.com](https://scolaka.com).
