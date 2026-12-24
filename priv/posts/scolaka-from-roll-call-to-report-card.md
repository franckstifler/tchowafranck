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

![The vice-principal's page in Scolaka, showing how far each teacher is with their marks](/images/products/scolaka.jpg)

*The names and marks in these screenshots come from a demo school. They are not real people.*

## The problem

At the end of a marking period, a school has to collect the marks of every teacher, for every class and every subject. Then it applies the coefficients, calculates averages and ranks, holds the class councils and prints the report cards.

If one teacher is late, the whole class waits. And the vice-principal often finds out at the last moment.

In Scolaka, each person does their part once and the next person finds it ready. The teacher calls the roll and enters the marks on a phone. The vice-principal sees who is late, class by class. The principal holds the council, then prints the report cards.

![A class's results in Scolaka, with averages and ranks](/images/posts/scolaka-results.jpg)

## I started with the wrong user

The project was first called TeacherAssistant. It was made for a teacher working alone: plan the year, record the lessons, follow the programme.

In September 2026 I changed direction. The school became the product, and I removed the space for independent teachers. Deleting working code is not pleasant, but keeping two products in one application would have made both of them worse.

## Decisions that mattered

**A phone number is enough.** Teachers sign in with their phone number. They do not need an email address.

**Paper still has its place.** For classes where nobody has a phone, the school prints a roll call sheet and enters it afterwards.

**A published report card does not change.** Marks can be corrected before publication, with approval. Once the report card is published it is frozen, and its QR code lets anyone check that it is genuine.

**Few things are fixed in the code.** Coefficients, fees, mark thresholds and the calendar vary, so they are settings.

**Calculations come before AI.** An average or a rank must be correct and tested. It is not something to guess.

## Under the hood

Scolaka is built with Elixir, Ash, Phoenix LiveView and PostgreSQL. Each school's data is separated from the others, and every role sees only what concerns it.

If you work in a school, you can register it at [scolaka.com](https://scolaka.com).
