-----
title: MeNda, selling Wi-Fi by the hour
published: true
published_date: 2026-12-24 10:00:00
blurb: MeNda lets anyone with an internet connection sell Wi-Fi passes. The most important decision was to stop giving orders to the router.
language: en
translation_key: menda-case-study
tags: menda, case-study, wifi, elixir, ash, cameroon
-----

Hi all,

[MeNda](https://mendawifi.com) lets people who have an internet connection sell Wi-Fi passes to the people around them. A bar, a student residence or somebody with Starlink in a neighbourhood chooses the prices. The customer picks a pass on their phone and receives a code. Codes can also be printed and sold for cash.

![MeNda's banner with a one-day Wi-Fi pass](/images/products/menda.jpg)

## The problem

Selling Wi-Fi with paper tickets works, but somebody must be there to sell them, and somebody must count. Doing it properly means a server, a payment account, a login page and a router configuration. That is a lot for the owner of a small bar.

## Stop giving orders to the router

The first version of MeNda served one operator and one MikroTik router. Each time a code was sold, MeNda connected to the router and created a user there.

It worked, until I asked what happens when the router is offline. The sale exists in MeNda, but the router knows nothing about it. I needed a waiting list, then retries, then a tool to compare the two sides and repair the differences. All that code existed because the truth was in two places.

So I turned it around. Today the router asks the question. When a customer types a code, the router asks MeNda if this person may connect, at what speed and for how long. The protocol for that is called RADIUS. It is old, and many brands of router understand it.

This let me delete the router connection, the waiting list and the repair tool. It also opened the door to other brands. MikroTik is supported today, while TP-Link Omada and Ubiquiti UniFi are in beta.

## Decisions that mattered

**The router calls home.** Each router opens a WireGuard tunnel to MeNda. The owner needs no public address and no change at their internet provider.

**Two owners can never mix.** Every record belongs to one operator, and the database itself refuses a link between the records of two operators. A code bought at one place cannot open the Wi-Fi of another.

**An unknown payment is not a failed payment.** When the payment service does not answer, MeNda does not guess. It keeps asking, and shows the case to a person if it stays unclear.

**Suspending an owner does not punish their customers.** Sales stop, but people who already paid stay connected.

## Under the hood

MeNda is built with Elixir, Ash and Phoenix LiveView, with FreeRADIUS and WireGuard for the network, all on one server. The price of that simplicity is known: if the server stops, people already connected stay online, but new logins must wait.

If you have a connection to share, have a look at [mendawifi.com](https://mendawifi.com).
