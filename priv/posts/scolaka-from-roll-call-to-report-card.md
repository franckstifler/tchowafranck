-----
title: Scolaka, from roll call to report card
published: true
published_date: 2026-12-24 11:00:00
blurb: Scolaka helps secondary schools in Cameroon follow roll call, marks, report cards and fees from a phone. It began as something quite different.
language: en
translation_key: scolaka-case-study
tags: scolaka, case-study, education, elixir, ash, cameroon
-----

Hi all,

[Scolaka](https://scolaka.com) is a platform for secondary schools in Cameroon. It covers roll call, marks, report cards, timetables, discipline and fees, in French and in English. It is in its pilot phase for the 2026-2027 school year, and free during that time.

![The vice-principal's page in Scolaka, showing how far each teacher is with their marks](/images/products/scolaka.jpg){:width="960" height="504" fetchpriority="high"}

*The names and marks in these screenshots come from a demo school. They are not real people.*

## The problem

At the end of a marking period, a school has to collect the marks of every teacher, for every class and every subject. Then it applies the coefficients, calculates averages and ranks, holds the class councils and prints the report cards.

If one teacher is late, the whole class waits. And the vice-principal often finds out at the last moment.

In Scolaka, each person does their part once and the next person finds it ready. The teacher calls the roll and enters the marks on a phone. The vice-principal sees who is late, class by class. The principal holds the council, then prints the report cards.

![A class's results in Scolaka, with averages and ranks](/images/posts/scolaka-results.jpg){:width="960" height="504" loading="lazy"}

## What it does

- **Every day:** roll call, absences and their reasons, discipline, and lessons taught.
- **Marks:** entry on a phone, or quick entry of a teacher's paper sheet by the school.
- **Follow-up:** who has entered their marks, class by class, and who is late.
- **Report cards:** averages, ranks, class councils, honour roll, and printing with a QR code.
- **Timetables:** one for each class. If a teacher is in two places at once, it is shown in red with suggestions to fix it.
- **Fees:** instalments, payments, receipts and balances.
- **Pupils:** import of class lists, photos and ID cards.

## I started with the wrong user

The project was first called TeacherAssistant. It was made for a teacher working alone: plan the year, record the lessons, follow the programme.

In September 2026 I changed direction. The school became the product, and I removed the space for independent teachers. Deleting working code is not pleasant, but keeping two products in one application would have made both of them worse.

## Decisions that mattered

**A phone number is enough.** Teachers sign in with their phone number. They do not need an email address.

**Paper still has its place.** For classes where nobody has a phone, the school prints a roll call sheet and enters it afterwards.

**A published report card does not change.** This one needs its own section, just below.

**Few things are fixed in the code.** Coefficients, fees, mark thresholds and the calendar vary, so they are settings.

**Calculations come before AI.** An average or a rank must be correct and tested. It is not something to guess.

## Following one mark to the report card

A mark looks like a simple number. In a school, the important question is who may change it, and until when.

**Before the deadline, the teacher is free.** Each marking period has dates, and the state of the period is calculated from them:

```elixir
cond do
  locked?(period, today) -> :locked
  not_started?(period, today) -> :not_started
  entry_not_open?(period, today) -> :not_open
  true -> :open
end
```

Nobody has to remember to close the period. The day after the deadline, in Cameroon time, the marks are locked.

**After the deadline, the teacher asks.** They give the new mark and a reason, and the principal or vice-principal approves or refuses. But the mark may have changed between the request and the decision. So the request keeps the old value, and the approval checks it first:

```elixir
cond do
  correction.status != :pending -> {:error, :already_decided}
  current_mark != correction.mark_when_asked -> {:error, :stale}
  true -> approve(correction)
end
```

Without this check, an old request could quietly erase a newer correction.

**After publication, the card is a photograph.** Publishing does not put a "published" label on live calculations. It stores the complete result: marks, averages, ranks and the council's decision. If a coefficient changes next month, cards already printed stay true. If the school made a mistake, it can withdraw the publication and publish again, and the first one stays in the history.

**The QR code is signed.** It contains the identity of the card and a signature that only the server can produce. Changing one character makes it invalid. Whoever scans it sees the pupil's name, the school, the class, the period, and whether the report card is still valid.

## Under the hood

Scolaka is built with Elixir, Ash, Phoenix LiveView and PostgreSQL. Each school's data is separated from the others, and every role sees only what concerns it.

If you work in a school, you can register it at [scolaka.com](https://scolaka.com).
