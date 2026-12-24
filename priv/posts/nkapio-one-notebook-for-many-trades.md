-----
title: Nkapio, one notebook for many trades
published: true
published_date: 2026-12-24 12:00:00
blurb: A salon, a clinic, a garage and a drinks depot do not work the same way. Here is how Nkapio serves them all from one application.
language: en
translation_key: nkapio-case-study
tags: nkapio, case-study, elixir, ash, saas, cameroon
-----

Hi all,

I have written about Nkapio before, but always from the inside: [why we moved to Ash](/posts/my-road-to-ash-framework), and [the compilation problems](/posts/how-i-fixed-my-compilations-issues-in-my-ash-project) I met on the way. This post is about the product itself.

[Nkapio](https://nkapio.com) is management software for small and medium businesses in Cameroon. It is a team product, and I lead its rewrite.

![Nkapio's weekly appointment calendar, with demo data](/images/products/nkapio.jpg){:width="960" height="504" fetchpriority="high"}

## The problem

Many businesses here run on a notebook. The notebook is cheap, it never crashes, and everybody knows how to use it. But it does not remind a customer about tomorrow's appointment. It does not tell you that the stock is almost finished. And when the evening count does not match, it cannot tell you why.

Nkapio replaces it with one place for appointments, sales, invoices, stock, staff and accounting. It works in the browser of a phone, so there is nothing to install.

## What it does

- **Appointments:** a calendar, online booking, reminders and deposits.
- **Sales:** quotes, invoices, promotions, gift cards, subscriptions and returns.
- **The till:** opening, closing, and the difference between the count and the sales at the end of the day.
- **Stock:** suppliers, orders, stock counts, transfers, batches and expiry dates.
- **Staff:** working time, leave, commissions, loans and payroll.
- **Accounts:** banking, reports, and full accounting for those who need it.
- **Clinics:** patient files, consultations and laboratory work.

Nobody sees all of this. That is the point of the next section.

## One product, many trades

The hard part is that no two notebooks look the same. A salon needs bookings and deposits. A drinks depot counts crates and empty bottles. A pharmacy follows batches and expiry dates. A clinic keeps patient records.

Building a separate application for each would mean fixing every bug many times. Building one application that shows everything to everybody would mean a hairdresser scrolling past lab results.

So Nkapio has one core that every business shares: customers, sales, payments, stock and accounts. On top of it, features are switched on depending on the trade and the plan. A garage sees quotes and repairs. A clinic sees consultations.

## Decisions that mattered

**Each business has its own space in the database.** Nkapio uses one PostgreSQL schema per business. A forgotten filter in a query should never show one company's invoices to another. When a business signs up, Ash creates its schema:

```elixir
postgres do
  table "companies"
  repo Mc.Repo

  manage_tenant do
    template [:slug]
  end
end
```

The price is paid at each deployment, because a change to the tables must be applied to every business, one schema after the other.

**A feature is a setting, not a condition in the code.** At sign-up, the business chooses its trade, and Nkapio switches on the right features. To know what a business can use, we start from the defaults, then add its plan, then its exceptions:

```elixir
defaults()
|> Map.merge(plan_features(business))
|> Map.merge(exceptions(business))
|> switch_off_children_of_disabled_features()
```

The last line looks small, but it matters. If stock is off, then batches and barcodes are off too, whatever their own setting says. Without it, we would see buttons that lead to pages which do not exist for that business.

**The accounts are double-entry.** When accounting is switched on, sales, payments and expenses go through a ledger that follows SYSCOHADA, the accounting system used in our region. Each entry remembers its source, for example "this invoice, when it was paid". If the same event is sent twice, the entry is updated instead of counted twice. This lets us rebuild the books from the beginning without fear.

**We rewrote it piece by piece.** Nkapio started as a Phoenix and Vue.js application. Customers were already using it, so we moved to LiveView and Ash gradually while they kept working.

## What I take from it

The technology was not the hardest part. The hardest part was deciding what belongs to every business and what belongs to only one trade. Each time we got that line wrong, we paid for it later.

You can try it at [nkapio.com](https://nkapio.com). There is a 14-day free trial.
