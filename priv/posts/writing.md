-----
title: Seeding the database with Ash
published: false
published_date: 2025-11-10 12:00:00
blurb: A beginning to a new and hopefully long journey.
language: en
tags: elixir, ash, ecto
-----

Hi all. I did not want to start this Ash series with this article, but finally though it.

When building apps with Elixir or Ash, we most times need to setup the database using what is called seeds.

In a traditionnal Elixir app, we tend to use `Repo.insert!(%SomeSchema{})` which raises in case of any error on the
database. If you notice it takes a struct not a changeset. This would be an equivalent of an `Ash.create!` in the Ash world.

But but but, it's not exactly an `Ash.create!` because `Ash.create!` calls an action defined on your resource. This means `validations`, actions hooks (before, after, )

Seeds are a starting point for most apps, and the way the could be inserted don't usually reflect 



Welcome once more, I'm very excited on this new challenge awaiting me, but it's something I always dreamed of: blogging. I've been blogging here [franckstifler.blogspot.com](https://www.franckstifler.blogpot.com), but I decided to build a new blog by myself and put in the efforts to maintain a community.

## Development
I build this blog using Elixir and Phoenix, that we will talk so much about on this blog, inspired by other great people works: [jackmarchant.com](https://www.jackmarchant.com).
The blog code is very simple and works at follows:
- I write articles in markdown
- At each deploy, a task (we will talk about in a comming article) navigates in the folder of the markdown files, and converts it article to a valid html code using the [Earmark](https://github.com/pragdave/earmark/blob/master/README.md) library.
- The html code from the markdown is stored in the database, and it's content displayed using the `raw` function of Phoenix.

The frontend part is just made of CSS that I wrote, no other library was used. The Phoenix web server renders the EEx templates and sends them to the browser. We will discuss about some of the animations on the links, and other CSS features.

## Hosting
The website is hosted on Gigalixir, and I'm planning to purchase a custom domain name as soon as possible. I was planning to go for Heroku, but my during my previous experiences with Heroku, I noticed the app sleeps frequently on free tier. There are other limitations with Heroku, that are available on Gigalixir. You can read more about it <a href="https://hexdocs.pm/phoenix/heroku.html#limitations">here</a>.

## Code
The source code of the blog is on my GitHub account: [blog source code](https://github.com/franckstifler/tchowafranck)

## Future Goals
- Improve the mobile user interface
- Publish content frequently
- Include (email) subscriptions

Stay tuned!
