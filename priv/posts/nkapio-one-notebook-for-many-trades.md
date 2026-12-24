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

![Nkapio's weekly appointment calendar, with demo data](/images/products/nkapio.jpg)

## The problem

Many businesses here run on a notebook. The notebook is cheap, it never crashes, and everybody knows how to use it. But it does not remind a customer about tomorrow's appointment. It does not tell you that the stock is almost finished. And when the evening count does not match, it cannot tell you why.

Nkapio replaces it with one place for appointments, sales, invoices, stock, staff and accounting. It works in the browser of a phone, so there is nothing to install.

## One product, many trades

The hard part is that no two notebooks look the same. A salon needs bookings and deposits. A drinks depot counts crates and empty bottles. A pharmacy follows batches and expiry dates. A clinic keeps patient records.

Building a separate application for each would mean fixing every bug many times. Building one application that shows everything to everybody would mean a hairdresser scrolling past lab results.

So Nkapio has one core that every business shares: customers, sales, payments, stock and accounts. On top of it, features are switched on depending on the trade and the plan. A garage sees quotes and repairs. A clinic sees consultations.

## Decisions that mattered

**Each business has its own space in the database.** Nkapio uses one PostgreSQL schema per business. A forgotten filter in a query should never show one company's invoices to another.

**The accounts are double-entry.** Sales, payments and expenses go through a ledger that follows SYSCOHADA, the accounting system used in our region. It is more work than adding up a column, but the numbers can be explained afterwards.

**We rewrote it piece by piece.** Nkapio started as a Phoenix and Vue.js application. Customers were already using it, so we moved to LiveView and Ash gradually while they kept working.

## What I take from it

The technology was not the hardest part. The hardest part was deciding what belongs to every business and what belongs to only one trade. Each time we got that line wrong, we paid for it later.

You can try it at [nkapio.com](https://nkapio.com). There is a 14-day free trial.
