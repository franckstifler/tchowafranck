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

![MeNda's banner with a one-day Wi-Fi pass](/images/products/menda.jpg){:width="960" height="504" fetchpriority="high"}

## The problem

Selling Wi-Fi with paper tickets works, but somebody must be there to sell them, and somebody must count. Doing it properly means a server, a payment account, a login page and a router configuration. That is a lot for the owner of a small bar.

## What it does

**For the customer**

- Choose a pass on a phone, pay with Mobile Money, and receive a code.
- Come back on the same device without typing the code again.
- See on a status page when the pass ends and how much data is left.

**For the owner**

- Set prices, durations, speeds and data limits.
- Print a batch of codes to sell for cash.
- Let resellers sell codes from a prepaid balance and keep a commission on each one.
- See who is connected now, and cut a session if needed.
- Receive an email when a router goes offline.
- Receive the money from online sales on a Mobile Money number, with an automatic payout every morning.

Somebody has already paid for a pass with their own money. For me that is worth more than any demo.

## Stop giving orders to the router

The first version of MeNda served one operator and one MikroTik router. Each time a code was sold, MeNda connected to the router and created a user there.

It worked, until I asked what happens when the router is offline. The sale exists in MeNda, but the router knows nothing about it. I needed a waiting list, then retries, then a tool to compare the two sides and repair the differences. All that code existed because the truth was in two places.

So I turned it around. Today the router asks the question. When a customer types a code, the router asks MeNda if this person may connect, at what speed and for how long. The protocol for that is called RADIUS. It is old, and many brands of router understand it.

This let me delete the router connection, the waiting list and the repair tool. It also opened the door to other brands. MikroTik is supported today, while TP-Link Omada and Ubiquiti UniFi are in beta.

## What happens when you type a code

FreeRADIUS speaks the protocol with the router. The decision itself is taken in Elixir. Here it is, a little simplified:

```elixir
def authorize(request) do
  with {:ok, router} <- router_for(request.nas_ip),
       {:ok, code} <- find_code(router, request.username),
       :ok <- allowed?(code),
       :ok <- not_in_use(router, code, request.device) do
    {:accept, speed_and_time_left(router, code)}
  else
    {:error, reason} -> {:reject, reason}
  end
end
```

Each line can say no, and each no has its own reason: unknown router, unknown code, code expired, data finished, code already used on another device. The login page can then explain the problem, instead of only saying "invalid code".

The code is only searched among those of the router's owner. A code bought elsewhere is not refused by a special rule. It simply does not exist there.

One detail is easy to get wrong. When should the clock of a one-hour pass start? Not at the sale, because the customer may connect tomorrow. Not when the router asks its question either, because FreeRADIUS checks the password after MeNda has answered, so the login can still fail. The clock starts at the first message saying that the session is really open.

## Decisions that mattered

**The router calls home.** Each router opens a WireGuard tunnel to MeNda. The owner needs no public address and no change at their internet provider.

**Two owners can never mix.** Every record belongs to one operator, and the database itself refuses a link between the records of two operators. In Ash, it takes one option on each reference:

```elixir
references do
  reference :plan, match_with: [operator_id: :operator_id]
  reference :batch, match_with: [operator_id: :operator_id]
end
```

A printed code can only point to a plan of the same operator. If I make a mistake in the code one day, PostgreSQL will stop it.

**An unknown payment is not a failed payment.** The confirmation from the payment service can be late, or never arrive. So MeNda also asks by itself, waiting a little longer each time:

```elixir
# Seconds before each question, about ten minutes in all
@delays [10, 20, 40, 80, 160, 290]
```

After that, the payment is marked as timed out, which is not the same as refused. If the confirmation arrives later, the customer still gets their code.

**A balance cannot be paid twice.** Before paying an owner, MeNda takes a lock in PostgreSQL for that owner. Two clicks on "Withdraw now" open one payout, not two.

**Suspending an owner does not punish their customers.** Sales stop, but people who already paid stay connected.

## Under the hood

MeNda is built with Elixir, Ash and Phoenix LiveView, with FreeRADIUS and WireGuard for the network, all on one server. The price of that simplicity is known: if the server stops, people already connected stay online, but new logins must wait.

If you have a connection to share, have a look at [mendawifi.com](https://mendawifi.com).
