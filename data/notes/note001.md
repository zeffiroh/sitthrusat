---
title: Nonlinear functions: shifts, growth and decay, composition
date: 2026-07-16
category: Advanced Math
tags: advanced_math,functions,exponentials
summary: How function notation moves a graph, how to tell exponential growth from decay, and how to evaluate f(g(x)). With diagrams, worked examples and practice.
---
## What you will learn

By the end of this note you should be able to:

- move a graph left, right, up or down from its function notation
- tell exponential growth from exponential decay by looking at one number
- evaluate a composition such as f(g(3)) in the correct order

---

### 1. Shifting a graph: inside versus outside

A function is a rule: it takes an input x and gives an output f(x). There are two places you can change that rule.

**Change the output** by adding after the function: f(x) + 3. Every output becomes 3 bigger, so every point on the graph moves **up 3**.

**Change the input** by adding inside the brackets: f(x − 2). Now the function gets x − 2 instead of x. To feed it the value it used to get at x = 0, you need x = 2. Everything happens 2 units later, so the graph moves **right 2**.

That is why the inside works "backwards": a minus sign inside moves the graph right.

:::figure shift-right.svg | f(x) = x² − 4 has its vertex at (0, −4). g(x) = f(x − 2) is the same curve moved 2 to the right, vertex (2, −4).
:::

:::formula
f(x) + k   → up k
f(x) − k   → down k
f(x − h)   → right h
f(x + h)   → left h
:::

:::example
**Question:** f(x) = x² − 4 and g(x) = f(x − 2). What is g(5)?

**Step 1:** g(5) = f(5 − 2) = f(3). Replace the input first.

**Step 2:** f(3) = 3² − 4 = 5.
:::

:::answer
g(5) = 5
:::

:::check
Q: The graph of y = f(x) has a point at (1, 6). Where is that point on the graph of y = f(x + 4)?
A: (−3, 6). Adding 4 inside moves the graph 4 to the left, so x goes from 1 to −3. The y-value does not change.
:::

---

### 2. Exponential growth and decay

An exponential function multiplies by the same number every time x goes up by 1:

:::formula
y = a · bˣ
a = starting value (the y-value when x = 0)
b = the multiplier for each step
:::

Only b decides the direction:

- **b greater than 1:** each step makes y bigger. This is growth.
- **b between 0 and 1:** each step makes y smaller. This is decay.

Both curves in the figure pass through (0, 1), because any base raised to the power 0 is 1. After that they separate: one rises, the other falls toward zero without ever reaching it.

:::figure growth-decay.svg | y = 2ˣ doubles at each step to the right. y = (½)ˣ halves at each step. Both start at (0, 1).
:::

Percent changes are exponential too. Growing by 6% means multiplying by 1.06 each step. Losing 6% means keeping 94%, so the multiplier is 0.94.

:::example
**Question:** A colony starts with 400 bacteria and doubles every hour. Write the population P after t hours, and find P after 3 hours.

**Step 1:** Starting value a = 400.

**Step 2:** Doubling means multiplying by 2, so b = 2. P = 400 · 2ᵗ.

**Step 3:** P(3) = 400 · 2³ = 400 · 8 = 3,200.
:::

:::answer
P = 400 · 2ᵗ, and P(3) = 3,200
:::

:::check
Q: A car worth 20,000 loses 15% of its value each year. Which is the multiplier b, and is this growth or decay?
A: b = 0.85, because the car keeps 85% of its value each year. 0.85 is between 0 and 1, so this is decay: V = 20,000 · 0.85ᵗ.
:::

---

### 3. Composition: the inside acts first

f(g(x)) means "do g, then do f to the result". Think of two machines in a line: the number goes through the inner machine first.

:::figure composition.svg | With g(x) = x² and f(x) = 2x + 1: 3 goes into g and comes out as 9, then 9 goes into f and comes out as 19.
:::

:::example
**Question:** f(x) = 2x + 1 and g(x) = x². Find f(g(3)) and g(f(3)).

**Step 1:** f(g(3)): first g(3) = 9, then f(9) = 19.

**Step 2:** g(f(3)): first f(3) = 7, then g(7) = 49.
:::

:::answer
f(g(3)) = 19 but g(f(3)) = 49. The order changes the answer.
:::

:::warn
Read compositions from the inside out. The function written on the left is applied last.
:::

:::check
Q: f(x) = x − 5 and g(x) = 3x. What is g(f(2))?
A: −9. Inside first: f(2) = 2 − 5 = −3. Then g(−3) = 3 · (−3) = −9.
:::

---

### Practice

Try each one before opening the answer.

:::check
Q: 1. f(x) = x² + 1. The graph of y = f(x) − 6 has its vertex where?
A: (0, −5). The vertex of f is (0, 1). Subtracting 6 outside moves it down 6.
:::

:::check
Q: 2. Which function shows decay: y = 5(1.3)ˣ, y = 5(0.7)ˣ, or y = 0.7(5)ˣ?
A: y = 5(0.7)ˣ. Look only at the base b: 0.7 is between 0 and 1. In y = 0.7(5)ˣ the base is 5, so that one grows.
:::

:::check
Q: 3. h(x) = f(x + 1), and f(4) = 10. For which x is h(x) = 10?
A: x = 3, because h(3) = f(3 + 1) = f(4) = 10.
:::

:::check
Q: 4. A town of 12,000 people grows by 2% a year. Write the population after t years.
A: P = 12,000 · 1.02ᵗ. Growing by 2% means multiplying by 1.02 each year.
:::

:::check
Q: 5. f(x) = 4x and g(x) = x + 3. Find f(g(1)) and g(f(1)).
A: f(g(1)) = f(4) = 16. g(f(1)) = g(4) = 7.
:::

---

### Summary

- Changes outside the brackets move the graph up or down, in the direction you expect.
- Changes inside the brackets move it left or right, in the opposite direction to the sign.
- In y = a · bˣ, a is the starting value and b decides growth (b > 1) or decay (0 < b < 1).
- In f(g(x)), apply g first.
