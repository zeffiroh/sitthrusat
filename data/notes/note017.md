---
title: Polynomials: zeros, factors and graphs
date: 2026-09-02
category: Advanced Math
tags: advanced_math,polynomials,zeros
summary: The link between factors and zeros, the remainder theorem, how multiplicity shows on a graph, end behaviour, and finding an unknown coefficient.
---
## What you will learn

- move between factors, zeros and x-intercepts
- use the remainder theorem to find a remainder without dividing
- read multiplicity from a graph: crossing versus touching
- predict end behaviour from the degree and the leading coefficient

---

### 1. Factors and zeros are the same information

For a polynomial p(x), these four statements say the same thing:

- (x − a) is a factor of p(x)
- p(a) = 0
- a is a zero (root) of p
- the graph crosses or touches the x-axis at x = a

:::example
**Question:** p(x) = (x + 2)(x − 1)(x − 4). What are its zeros?

**Step 1:** Set each factor to zero.

**Step 2:** x + 2 = 0, x − 1 = 0, x − 4 = 0.
:::

:::answer
x = −2, 1 and 4
:::

Going the other way: a polynomial with zeros 3 and −5 has factors (x − 3) and (x + 5).

:::check
Q: The graph of a cubic crosses the x-axis at −1, 2 and 6. Write a possible equation.
A: y = (x + 1)(x − 2)(x − 6), or any nonzero multiple of it.
:::

---

### 2. The remainder theorem

When p(x) is divided by (x − a), the remainder is **p(a)**. So you can find a remainder by substituting instead of dividing.

:::example
**Question:** What is the remainder when p(x) = x³ − 2x² + 4 is divided by x − 3?

**Step 1:** Substitute x = 3: 27 − 18 + 4.

**Step 2:** p(3) = 13.
:::

:::answer
13
:::

A remainder of 0 means (x − a) is a factor.

:::check
Q: Is (x + 1) a factor of x³ + 3x² − x − 3?
A: Yes. p(−1) = −1 + 3 + 1 − 3 = 0.
:::

---

### 3. Multiplicity: cross or touch

A factor that appears once makes the graph **cross** the axis. A squared factor makes it **touch** the axis and turn back.

:::figure poly-multiplicity.svg | The single factors (x + 2) and (x − 3) give crossings. The squared factor (x − 1)² makes the graph touch the axis at 1 and turn back.
:::

:::formula
odd power of (x − a)   → graph crosses at a
even power of (x − a)  → graph touches at a
:::

:::check
Q: Where does y = x²(x − 5) cross the axis, and where does it only touch?
A: It touches at 0 (from x²) and crosses at 5.
:::

---

### 4. End behaviour

Far to the left and right, the highest-power term wins. Two things decide what the ends do: the **degree** (even or odd) and the **sign of the leading coefficient**.

:::figure end-behaviour.svg | Even degree: both ends point the same way. Odd degree: the ends point opposite ways. A negative leading coefficient flips the picture.
:::

:::example
**Question:** Describe the ends of y = −2x³ + x + 7.

**Step 1:** Degree 3 is odd, so the ends go opposite ways.

**Step 2:** The leading coefficient −2 is negative, so the graph rises on the left and falls on the right.
:::

:::answer
Up on the left, down on the right
:::

:::check
Q: A polynomial's graph falls on both ends. What do you know about its degree and leading coefficient?
A: The degree is even and the leading coefficient is negative.
:::

---

### 5. Finding an unknown coefficient

If you know a zero or a factor, substitute it and set the result to zero.

:::example
**Question:** (x − 2) is a factor of x³ + kx − 6. Find k.

**Step 1:** p(2) must be 0: 8 + 2k − 6 = 0.

**Step 2:** 2k = −2, so k = −1.
:::

:::answer
k = −1
:::

---

### Practice

:::check
Q: 1. What are the x-intercepts of y = (2x − 1)(x + 3)?
A: x = 1/2 and x = −3.
:::

:::check
Q: 2. Find the remainder when x⁴ − 3x + 2 is divided by x + 1.
A: 6. p(−1) = 1 + 3 + 2.
:::

:::check
Q: 3. p(4) = 0. Which must be a factor of p(x): x + 4 or x − 4?
A: x − 4.
:::

:::check
Q: 4. How does the graph of y = (x + 1)³ behave at x = −1?
A: It crosses, because the power 3 is odd (it flattens as it passes through).
:::

:::check
Q: 5. A polynomial of degree 4 has a positive leading coefficient. What do its ends do?
A: Both ends rise.
:::

---

### Summary

- (x − a) is a factor exactly when p(a) = 0.
- The remainder when dividing by (x − a) is p(a).
- Odd-power factors cross the axis; even-power factors touch it.
- Even degree: ends match. Odd degree: ends opposite. A negative leading coefficient flips both.
