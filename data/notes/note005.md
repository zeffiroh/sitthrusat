---
title: Linear equations and systems
date: 2026-07-28
category: Algebra
tags: algebra,linear,systems
summary: Solving linear equations, reading slope and intercept from a graph, and solving systems by substitution and elimination, including when a system has no solution or infinitely many.
---
## What you will learn

- solve a one-variable linear equation and turn a word problem into one
- read slope and y-intercept from an equation or a graph
- solve a system of two equations by substitution or elimination
- tell from the equations alone whether a system has one, none or infinitely many solutions

---

### 1. Solving a linear equation

A linear equation stays balanced: whatever you do to one side, you do to the other. The goal is to get x alone.

:::example
**Question:** Solve 4(x − 3) = 2(x + 5).

**Step 1:** Expand both sides: 4x − 12 = 2x + 10.

**Step 2:** Collect x on one side: 4x − 2x = 10 + 12, so 2x = 22.

**Step 3:** Divide: x = 11.
:::

:::answer
x = 11. Check: 4(8) = 32 and 2(16) = 32.
:::

Word problems become equations once you name the unknown and translate each phrase. "A flat fee of 2.50 plus 0.75 per mile, total 11.50" becomes 2.50 + 0.75m = 11.50.

:::check
Q: A gym charges a 40 sign-up fee plus 25 a month. After how many months has a member paid 240 in total?
A: 8 months. 40 + 25m = 240, so 25m = 200 and m = 8.
:::

---

### 2. Slope and intercept

In **y = mx + b**, b is where the line crosses the y-axis and m is the slope: how far y changes when x goes up by 1.

:::figure linear-slope.svg | y = 2x − 1 crosses the y-axis at −1. Each step of 1 to the right raises the line by 2, so the slope is 2.
:::

:::formula
slope m = (y₂ − y₁) / (x₂ − x₁)
y = mx + b   → slope m, y-intercept b
:::

In context, slope is a rate ("dollars per mile", "litres per minute") and the intercept is the starting amount, the value when x = 0.

If a line is written as Ax + By = C, rearrange it to y = mx + b before reading the slope. 3x − 6y = 12 becomes y = ½x − 2, so the slope is ½.

:::check
Q: A line passes through (2, 5) and (6, 17). What is its slope, and what is its y-intercept?
A: Slope = (17 − 5)/(6 − 2) = 3. Then 5 = 3(2) + b, so b = −1. The line is y = 3x − 1.
:::

---

### 3. Solving a system

A system asks for the point that makes both equations true at once. On a graph it is where the two lines cross.

**Substitution:** use it when one equation already says "y = …" or "x = …".

:::example
**Question:** y = 2x + 1 and 3x + y = 16. Find x and y.

**Step 1:** Replace y in the second equation: 3x + (2x + 1) = 16.

**Step 2:** 5x + 1 = 16, so x = 3.

**Step 3:** y = 2(3) + 1 = 7.
:::

:::answer
(3, 7)
:::

**Elimination:** use it when both equations are in the form Ax + By = C. Add or subtract the equations so one variable cancels.

:::example
**Question:** Pens cost 2 and notebooks cost 5. Mia buys 8 items for 25. How many pens did she buy?

**Step 1:** p + n = 8 and 2p + 5n = 25.

**Step 2:** Multiply the first by 2: 2p + 2n = 16. Subtract it from the second: 3n = 9, so n = 3.

**Step 3:** p = 8 − 3 = 5.
:::

:::answer
5 pens
:::

:::check
Q: Solve x + y = 10 and x − y = 4.
A: Add the equations: 2x = 14, so x = 7 and y = 3.
:::

---

### 4. One solution, none, or infinitely many

Two lines can meet once, never, or everywhere.

:::figure systems-three-cases.svg | Different slopes cross once. Same slope with different intercepts never meet. Identical lines meet at every point.
:::

:::formula
different slopes                     → one solution
same slope, different intercept   → no solution
same slope, same intercept        → infinitely many
:::

:::example
**Question:** For what value of k does the system 3x + 2y = 7 and 6x + ky = 10 have no solution?

**Step 1:** No solution needs equal slopes. Doubling the first equation gives 6x + 4y = 14.

**Step 2:** The second equation matches the left side when k = 4, but its right side is 10, not 14. The lines are parallel.
:::

:::answer
k = 4
:::

:::warn
If k = 4 and the right side were also 14, the equations would describe the same line and there would be infinitely many solutions.
:::

:::check
Q: The system ax + 2y = 12 and 2x + y = 6 has infinitely many solutions. What is a?
A: a = 4. Double the second equation: 4x + 2y = 12. That matches the first exactly when a = 4.
:::

---

### Practice

:::check
Q: 1. If 3x + 7 = 22, what is 6x − 4?
A: 26. 3x = 15, so x = 5 and 6x − 4 = 26. Or notice 6x = 2(3x) = 30 directly.
:::

:::check
Q: 2. A taxi charges 2.50 plus 0.75 per mile. A ride costs 11.50. How many miles was it?
A: 12 miles. 0.75m = 9, so m = 12.
:::

:::check
Q: 3. What is the slope of 4x + 2y = 9?
A: −2. Rearranged: y = −2x + 4.5.
:::

:::check
Q: 4. Adult tickets cost 12 and child tickets 7. A theatre sold 80 tickets for 780. How many adult tickets?
A: 44. With c = 80 − a: 12a + 7(80 − a) = 780, so 5a = 220 and a = 44.
:::

:::check
Q: 5. Does y = 3x + 2 and 6x − 2y = 8 have one solution, none, or infinitely many?
A: None. The second line is y = 3x − 4: same slope 3, different intercept, so the lines are parallel.
:::

---

### Summary

- Undo operations in reverse order, doing the same to both sides, and check by substituting back.
- In y = mx + b, m is the rate of change and b is the starting value.
- Use substitution when a variable is already isolated, elimination when both equations are in standard form.
- Compare slopes and intercepts to know how many solutions a system has before solving it.
