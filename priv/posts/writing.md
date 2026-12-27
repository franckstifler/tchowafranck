-----
title: Seeding the database with Ash
published: true
published_date: 2026-12-27 12:00:00
blurb: Ash gives you two ways to put data in your database. One respects your rules, the other ignores them. Here is how I choose.
language: en
translation_key: seeding-with-ash
tags: elixir, ash, ecto
-----

Hi all,

When building apps with Elixir or Ash, we almost always need to fill the database with some data using what is called seeds. A first user, some categories, a demo shop, whatever lets you open the app and see something other than an empty page.

In a traditional Phoenix app, we tend to use `Repo.insert!(%SomeSchema{})`, which raises in case of any error on the database. If you notice, we give it a struct, not a changeset. So my first question when I moved to Ash was: what is the equivalent?

I first thought it was `Ash.create!`. But but but, it's not exactly that.

## Two doors into the same table

`Ash.create!` calls an action defined on your resource. This means validations, changes, policies and hooks (before, after) all run. It is the front door, the one your users go through.

```elixir
Ash.create!(Vehicle, %{registration: "LT 234 AB", make: "Toyota"}, actor: owner)
```

The real cousin of `Repo.insert!` is `Ash.Seed.seed!`. It goes straight to the data layer:

```elixir
Ash.Seed.seed!(Vehicle, %{registration: "LT 234 AB", make: "Toyota", owner_id: owner.id})
```

No action, no validation, no policy. It checks the types, sets the default values of your attributes, and lets the database enforce its own constraints. None of the rules you wrote in your actions will run. The documentation says it clearly, and it's worth reading before the first surprise.

## The surprise

The classic one is the first user. With AshAuthentication, the register action receives a password and stores a hash. With `Ash.Seed`, nobody does that for you, so you have to do it by hand:

```elixir
Ash.Seed.seed!(User, %{
  email: "demo@example.com",
  hashed_password: Bcrypt.hash_pwd_salt("a-local-password"),
  confirmed_at: DateTime.utc_now(),
  role: :owner
})
```

It looks like a disadvantage, but look at `confirmed_at`. Through the register action, this user would wait for a confirmation email sent to an address which does not exist. Here I need a user who is already confirmed, and no action in my app should allow that. This is exactly what the back door is for.

## So, which one?

Seeds are a starting point for most apps, and the way they are inserted doesn't usually reflect how the data is really created. That is the danger. With `Ash.Seed`, you can create an invoice without lines, a payment bigger than its invoice, or a car rented to two drivers at the same time. Your app will then show you bugs that no user can ever meet.

My rule is simple:

- **The first user, and anything that must exist before the rules can work:** `Ash.Seed`.
- **Everything else:** the real actions, with a real actor.

In PatronRide, my app for managing taxis and rental cars, the demo owner is created with `Ash.Seed`. Then the vehicles, the contracts and the payments all go through the normal functions, with that owner as the actor:

```elixir
Fleet.create_vehicle!(%{registration: "LT 234 AB", make: "Toyota", model: "Vitz"}, actor: owner)
```

There is a bonus. If I break an action or a policy, my seeds break too, and I know about it before my users do.

## Running it twice

Sooner or later, you will run your seeds twice. With `seed!`, the second run gives you duplicates, or an error if you have a unique index. There are two ways out.

You can look before you create:

```elixir
if Fleet.list_vehicles!(actor: owner) == [] do
  # create the vehicles
end
```

Or you can use `Ash.Seed.upsert!` with an identity of your resource:

```elixir
Ash.Seed.upsert!(Favorite, %{user_id: marie.id, listing_id: listing.id},
  identity: :unique_favorite
)
```

If the favorite exists, it is updated. If not, it is created.

## When seeds become a program

On [Nkapio](https://nkapio.com), a seed file was not enough anymore. Each business has its own space in the database, and each one needs its roles, permissions, taxes and settings from the first minute. And to show the product to a garage, you need a garage: clients, repairs, invoices, and some months of history.

So we separated the seeds into layers:

1. **What every new business receives.** Roles, permissions, currencies, taxes. It runs automatically when the business is created. This is not demo data, it's part of the product.
2. **What the platform needs once,** such as the plans.
3. **Demo data by domain:** bookings, stock, staff, banking.
4. **Demo data by trade:** "give me a salon", "give me a clinic". This one only calls the pieces of layer 3 in the right order.

One problem I did not expect was the dates. A seed that creates three months of sales writes them all today. The invoice says September, but `inserted_at` says today, and some reports read one while others read the other. We ended up with a step at the end that moves every row back to the date it claims to have. If your demo charts have one huge bar on the current day, you know where to look.

## One last thing

Protect your seeds. A demo account with a password that everybody can read in your repository should never reach production. Mine refuse to run there:

```elixir
unless Mix.env() in [:dev, :test] or System.get_env("SEED_DEMO") == "1" do
  Mix.raise("These seeds create a demo account. Refused in #{Mix.env()}.")
end
```

It's three lines, and it costs less than the explanation you would have to give later.

One detail: `Mix` only exists when you run your seeds with `mix run`. In a release there is no Mix, so check an environment variable of your own instead.

How do you seed your Ash projects? Do you go through your actions or around them? I would like to know.
