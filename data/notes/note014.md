---
title: Two-way tables and probability
date: 2026-08-24
category: Data Analysis
tags: psda,probability,tables
summary: Reading a two-way table, choosing the right denominator for joint and conditional probabilities, basic probability rules, and percentages of a subgroup.
---
## What you will learn

- read row totals, column totals and the grand total of a two-way table
- tell a joint probability from a conditional one, and pick the right denominator
- use the complement and "or" rules
- find a percentage of a subgroup

---

### 1. Reading the table

A two-way table sorts one group by two categories at once. Each inner cell counts people in both categories; the totals are on the edges.

Throughout this note we use 100 students sorted by whether they studied and whether they passed:

:::formula
Group        Passed   Failed   Total
Studied        45       15       60
Did not        20       20       40
Total          65       35      100
:::

Before answering, check the totals add up: 45 + 15 = 60 and 60 + 40 = 100.

:::check
Q: How many students failed?
A: 35, the Failed column total.
:::

---

### 2. The denominator decides the answer

Every probability from a table is **cell ÷ total**. The skill is choosing which total.

:::figure two-way-denominators.svg | Same cell (45), different denominators. "Studied and passed" divides by everyone. "Studied given passed" divides only by those who passed.
:::

:::formula
P(A and B)  = cell ÷ grand total
P(A | B)    = cell ÷ total of group B     ("given B", "of those who are B")
:::

:::example
**Question:** A student is chosen at random from those who passed. What is the probability they studied?

**Step 1:** "From those who passed" restricts the group to the Passed column: 65 students.

**Step 2:** Of those, 45 studied.
:::

:::answer
45/65 = 9/13 ≈ 0.69
:::

:::warn
P(studied | passed) = 45/65 is not the same as P(passed | studied) = 45/60. Read which group comes after "given" or "of those".
:::

:::check
Q: What is the probability that a student who did not study passed?
A: 20/40 = 1/2. The group is the "Did not" row, total 40.
:::

---

### 3. Rewriting the question

Questions phrase the restriction in many ways. Translate each into "out of which total?":

- "If a student who studied is chosen…" → out of the Studied row (60).
- "What fraction of those who failed…" → out of the Failed column (35).
- "A student is chosen at random from the class…" → out of everyone (100).

:::check
Q: What fraction of students who failed had studied?
A: 15/35 = 3/7. The group is the Failed column.
:::

---

### 4. Probability rules worth knowing

:::formula
P(not A) = 1 − P(A)
P(A or B) = P(A) + P(B) − P(A and B)
:::

The subtraction in the "or" rule removes the people counted twice.

:::example
**Question:** From the table, what is P(studied or passed)?

**Step 1:** P(studied) = 60/100, P(passed) = 65/100, P(both) = 45/100.

**Step 2:** 60/100 + 65/100 − 45/100 = 80/100.
:::

:::answer
0.80. Check: only the 20 who neither studied nor passed are left out.
:::

:::check
Q: The probability of rain tomorrow is 0.35. What is the probability it does not rain?
A: 0.65.
:::

---

### Practice

:::check
Q: 1. In a survey of 100 people, 40 like tea and 15 like both tea and coffee. What is P(likes coffee | likes tea)?
A: 15/40 = 3/8.
:::

:::check
Q: 2. 30 of 120 students chose Math as their favourite subject. What fraction is that?
A: 1/4.
:::

:::check
Q: 3. Of 200 students, 80 study daily, and 50 of those pass. What fraction of daily studiers pass?
A: 50/80 = 5/8. The 200 is not needed.
:::

:::check
Q: 4. From the table, what percent of all students studied and failed?
A: 15%. 15 out of 100.
:::

:::check
Q: 5. From the table, is a student who studied more likely to pass than one who did not?
A: Yes: 45/60 = 75% against 20/40 = 50%.
:::

---

### Summary

- Every table probability is one cell divided by one total.
- "And" uses the grand total; "given" or "of those" uses that group's total.
- P(not A) = 1 − P(A); for "or", add and subtract the overlap.
- Check the table's totals before you calculate.
