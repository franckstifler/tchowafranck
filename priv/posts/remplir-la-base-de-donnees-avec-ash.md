-----
title: Remplir la base de données avec Ash
slug: remplir-la-base-de-donnees-avec-ash
published: true
published_date: 2026-12-27 12:00:00
blurb: Ash propose deux façons de mettre des données dans votre base. L'une respecte vos règles, l'autre les ignore. Voici comment je choisis.
language: fr
translation_key: seeding-with-ash
tags: elixir, ash, ecto
-----

Bonjour à tous,

Quand on construit une application avec Elixir ou Ash, il faut presque toujours remplir la base avec quelques données. C'est ce qu'on appelle les seeds. Un premier utilisateur, quelques catégories, une boutique de démonstration, bref, de quoi ouvrir l'application et voir autre chose qu'une page vide.

Dans une application Phoenix classique, on utilise `Repo.insert!(%SomeSchema{})`, qui lève une exception à la moindre erreur de la base. Vous remarquerez qu'on lui donne une struct, pas un changeset. Ma première question en passant à Ash a donc été : quel est l'équivalent ?

J'ai d'abord cru que c'était `Ash.create!`. Mais mais mais, ce n'est pas exactement ça.

## Deux portes vers la même table

`Ash.create!` appelle une action définie sur votre ressource. Les validations, les changements, les policies et les hooks (avant, après) sont donc tous exécutés. C'est la porte d'entrée, celle que prennent vos utilisateurs.

```elixir
Ash.create!(Vehicle, %{registration: "LT 234 AB", make: "Toyota"}, actor: owner)
```

Le vrai cousin de `Repo.insert!`, c'est `Ash.Seed.seed!`. Il va directement à la couche de données :

```elixir
Ash.Seed.seed!(Vehicle, %{registration: "LT 234 AB", make: "Toyota", owner_id: owner.id})
```

Pas d'action, pas de validation, pas de policy. Il vérifie les types, met les valeurs par défaut de vos attributs, et laisse la base appliquer ses propres contraintes. Aucune des règles écrites dans vos actions n'est exécutée. La documentation le dit clairement, et il vaut mieux la lire avant la première surprise.

## La surprise

La plus classique, c'est le premier utilisateur. Avec AshAuthentication, l'action d'inscription reçoit un mot de passe et enregistre son hash. Avec `Ash.Seed`, personne ne le fait pour vous, il faut donc le faire à la main :

```elixir
Ash.Seed.seed!(User, %{
  email: "demo@example.com",
  hashed_password: Bcrypt.hash_pwd_salt("a-local-password"),
  confirmed_at: DateTime.utc_now(),
  role: :owner
})
```

On dirait un inconvénient, mais regardez `confirmed_at`. En passant par l'inscription, cet utilisateur attendrait un e-mail de confirmation envoyé à une adresse qui n'existe pas. Ici, j'ai besoin d'un utilisateur déjà confirmé, et aucune action de mon application ne devrait permettre cela. C'est exactement à cela que sert la porte de derrière.

## Alors, laquelle choisir ?

Les seeds sont le point de départ de la plupart des applications, et la façon dont on les insère ne reflète généralement pas la façon dont les données sont vraiment créées. C'est là le danger. Avec `Ash.Seed`, vous pouvez créer une facture sans lignes, un paiement plus gros que sa facture, ou une voiture louée à deux chauffeurs en même temps. Votre application vous montrera alors des bugs qu'aucun utilisateur ne pourra jamais rencontrer.

Ma règle est simple :

- **Le premier utilisateur, et tout ce qui doit exister avant que les règles puissent fonctionner :** `Ash.Seed`.
- **Tout le reste :** les vraies actions, avec un vrai acteur.

Dans PatronRide, mon application de gestion de taxis et de voitures de location, le propriétaire de démonstration est créé avec `Ash.Seed`. Ensuite, les véhicules, les contrats et les versements passent tous par les fonctions normales, avec ce propriétaire comme acteur :

```elixir
Fleet.create_vehicle!(%{registration: "LT 234 AB", make: "Toyota", model: "Vitz"}, actor: owner)
```

Il y a un bonus. Si je casse une action ou une policy, mes seeds cassent aussi, et je le sais avant mes utilisateurs.

## Les lancer deux fois

Tôt ou tard, vous lancerez vos seeds deux fois. Avec `seed!`, le deuxième passage vous donne des doublons, ou une erreur si vous avez un index unique. Il y a deux solutions.

Vous pouvez regarder avant de créer :

```elixir
if Fleet.list_vehicles!(actor: owner) == [] do
  # créer les véhicules
end
```

Ou utiliser `Ash.Seed.upsert!` avec une identité de votre ressource :

```elixir
Ash.Seed.upsert!(Favorite, %{user_id: marie.id, listing_id: listing.id},
  identity: :unique_favorite
)
```

Si le favori existe, il est mis à jour. Sinon, il est créé.

## Quand les seeds deviennent un programme

Sur [Nkapio](https://nkapio.com), un seul fichier ne suffisait plus. Chaque entreprise a son propre espace dans la base, et chacune a besoin de ses rôles, de ses permissions, de ses taxes et de ses paramètres dès la première minute. Et pour montrer le produit à un garage, il faut un garage : des clients, des réparations, des factures, et quelques mois d'historique.

Nous avons donc séparé les seeds en couches :

1. **Ce que reçoit chaque nouvelle entreprise.** Rôles, permissions, devises, taxes. Cela se lance tout seul à la création de l'entreprise. Ce ne sont pas des données de démonstration, cela fait partie du produit.
2. **Ce dont la plateforme a besoin une seule fois,** comme les formules d'abonnement.
3. **Les données de démonstration par domaine :** rendez-vous, stock, personnel, banque.
4. **Les données de démonstration par métier :** « donne-moi un salon », « donne-moi une clinique ». Cette couche appelle seulement les morceaux de la troisième, dans le bon ordre.

Un problème que je n'avais pas prévu, ce sont les dates. Des seeds qui créent trois mois de ventes les écrivent toutes aujourd'hui. La facture dit septembre, mais `inserted_at` dit aujourd'hui, et certains rapports lisent l'une pendant que d'autres lisent l'autre. Nous avons fini par ajouter une étape à la fin, qui ramène chaque ligne à la date qu'elle prétend avoir. Si vos graphiques de démonstration ont une énorme barre sur le jour en cours, vous savez où chercher.

## Une dernière chose

Protégez vos seeds. Un compte de démonstration, avec un mot de passe que tout le monde peut lire dans votre dépôt, ne doit jamais arriver en production. Les miens refusent de s'y lancer :

```elixir
unless Mix.env() in [:dev, :test] or System.get_env("SEED_DEMO") == "1" do
  Mix.raise("Ces seeds créent un compte de démonstration. Refusé en #{Mix.env()}.")
end
```

Trois lignes, et cela coûte moins cher que l'explication que vous devriez donner plus tard.

Un détail : `Mix` n'existe que lorsque vous lancez vos seeds avec `mix run`. Dans une release, il n'y a pas de Mix, vérifiez donc plutôt une variable d'environnement à vous.

Et vous, comment remplissez-vous la base de vos projets Ash ? Vous passez par vos actions, ou à côté ? J'aimerais bien le savoir.
