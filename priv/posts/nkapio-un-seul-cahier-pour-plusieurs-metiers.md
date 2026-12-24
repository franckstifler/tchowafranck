-----
title: Nkapio, un seul cahier pour plusieurs métiers
slug: nkapio-un-seul-cahier-pour-plusieurs-metiers
published: true
published_date: 2026-12-24 12:00:00
blurb: Un salon, une clinique, un garage et un dépôt de boissons ne travaillent pas de la même façon. Voici comment Nkapio les sert tous avec une seule application.
language: fr
translation_key: nkapio-case-study
tags: nkapio, case-study, elixir, ash, saas, cameroon
-----

Bonjour à tous,

J'ai déjà parlé de Nkapio, mais toujours de l'intérieur : [pourquoi nous sommes passés à Ash](/posts/my-road-to-ash-framework), et [les problèmes de compilation](/posts/how-i-fixed-my-compilations-issues-in-my-ash-project) rencontrés en chemin (deux articles en anglais). Cette fois, je veux parler du produit.

[Nkapio](https://nkapio.com) est un logiciel de gestion pour les petites et moyennes entreprises au Cameroun. C'est un produit d'équipe, dont je dirige la réécriture.

![Le calendrier hebdomadaire de Nkapio, avec des données de démonstration](/images/products/nkapio.jpg){:width="960" height="504" fetchpriority="high"}

## Le problème

Chez nous, beaucoup d'entreprises tournent avec un cahier. Il ne coûte pas cher, il ne tombe jamais en panne et tout le monde sait s'en servir. Mais il ne rappelle pas au client son rendez-vous de demain. Il ne prévient pas quand le stock est presque fini. Et quand le compte du soir n'est pas bon, il ne peut pas dire pourquoi.

Nkapio réunit au même endroit les rendez-vous, les ventes, les factures, le stock, le personnel et la comptabilité. Il fonctionne dans le navigateur du téléphone : il n'y a rien à installer.

## Ce que fait Nkapio

- **Rendez-vous :** un calendrier, la réservation en ligne, les rappels et les acomptes.
- **Ventes :** devis, factures, promotions, cartes cadeaux, abonnements et retours.
- **Caisse :** l'ouverture, la fermeture, et l'écart entre le compte et les ventes en fin de journée.
- **Stock :** fournisseurs, commandes, inventaires, transferts, lots et dates de péremption.
- **Personnel :** temps de travail, congés, commissions, prêts et paie.
- **Comptes :** banque, rapports, et une vraie comptabilité pour ceux qui en ont besoin.
- **Cliniques :** dossiers de patients, consultations et laboratoire.

Personne ne voit tout cela en même temps. C'est le sujet de la partie suivante.

## Un produit, plusieurs métiers

Le plus difficile, c'est que deux cahiers ne se ressemblent jamais. Un salon a besoin de réservations et d'acomptes. Un dépôt de boissons compte ses casiers et ses bouteilles vides. Une pharmacie suit les lots et les dates de péremption. Une clinique tient des dossiers de patients.

Faire une application par métier obligerait à corriger chaque bug plusieurs fois. Tout montrer à tout le monde obligerait une coiffeuse à passer devant des résultats de laboratoire.

Nkapio a donc un socle commun à toutes les entreprises : clients, ventes, paiements, stock et comptes. Au-dessus, les fonctionnalités s'activent selon le métier et la formule. Un garage voit les devis et les réparations. Une clinique voit les consultations.

## Les décisions qui ont compté

**Chaque entreprise a son propre espace dans la base de données.** Nkapio utilise un schéma PostgreSQL par entreprise. Un filtre oublié dans une requête ne doit jamais montrer les factures d'une société à une autre. À l'inscription, Ash crée le schéma de l'entreprise :

```elixir
postgres do
  table "companies"
  repo Mc.Repo

  manage_tenant do
    template [:slug]
  end
end
```

Le prix se paie à chaque déploiement, car un changement dans les tables doit être appliqué à toutes les entreprises, un schéma après l'autre.

**Une fonctionnalité est un réglage, pas une condition dans le code.** À l'inscription, l'entreprise choisit son métier, et Nkapio active les bonnes fonctionnalités. Pour savoir ce qu'une entreprise peut utiliser, on part des valeurs par défaut, on ajoute sa formule, puis ses exceptions :

```elixir
defaults()
|> Map.merge(plan_features(business))
|> Map.merge(exceptions(business))
|> switch_off_children_of_disabled_features()
```

La dernière ligne paraît petite, mais elle compte. Si le stock est désactivé, les lots et les codes-barres le sont aussi, quel que soit leur propre réglage. Sans elle, on verrait des boutons vers des pages qui n'existent pas pour cette entreprise.

**La comptabilité est en partie double.** Quand la comptabilité est activée, les ventes, les paiements et les dépenses passent par un grand livre qui suit le SYSCOHADA. Chaque écriture garde sa source, par exemple « cette facture, au moment du paiement ». Si le même événement est envoyé deux fois, l'écriture est mise à jour au lieu d'être comptée deux fois. Nous pouvons donc reconstruire les comptes depuis le début sans crainte.

**La réécriture s'est faite morceau par morceau.** Nkapio a commencé avec Phoenix et Vue.js. Des clients l'utilisaient déjà. Nous sommes donc passés à LiveView et Ash progressivement, pendant qu'ils continuaient à travailler.

## Ce que j'en retiens

La technique n'était pas le plus difficile. Le plus difficile était de décider ce qui appartient à toutes les entreprises et ce qui n'appartient qu'à un seul métier. Chaque fois que nous avons mal placé cette limite, nous l'avons payé plus tard.

Vous pouvez l'essayer sur [nkapio.com](https://nkapio.com), gratuitement pendant 14 jours.
