---
title: Quadratics: factoring, the formula and vertex form
date: 2026-07-31
category: Advanced Math
tags: advanced_math,quadratics
summary: The three forms of a quadratic and what each one shows, factoring, the quadratic formula, completing the square, and using the discriminant to count solutions.
---
## What you will learn

- read zeros, vertex and y-intercept from the right form of a quadratic
- solve by factoring, and by the quadratic formula when factoring fails
- complete the square to reach vertex form
- use the discriminant to say how many real solutions there are

---

### 1. One parabola, three forms

Every quadratic graphs as a parabola. The same parabola can be written three ways, and each way puts a different feature in plain sight.

:::figure parabola-parts.svg | y = x² − 4x + 3 crosses the x-axis at 1 and 3, has its vertex at (2, −1) on the axis of symmetry x = 2, and crosses the y-axis at 3.
:::

:::formula
standard   y = ax² + bx + c       → y-intercept c
factored   y = a(x − p)(x − q)    → zeros p and q
vertex     y = a(x − h)² + k      → vertex (h, k)
:::

For the parabola above: x² − 4x + 3 = (x − 1)(x − 3) = (x − 2)² − 1. All three describe the same curve.

The sign of a tells you which way it opens: a > 0 opens up (a minimum), a < 0 opens down (a maximum).

:::check
Q: y = −2(x + 1)² + 7. What is the vertex, and is it a maximum or a minimum?
A: Vertex (−1, 7). Note the sign: x + 1 = x − (−1), so h = −1. Since a = −2 < 0, the parabola opens down and the vertex is a maximum.
:::

---

### 2. Solving by factoring

If a product is zero, one of the factors must be zero. So once a quadratic is factored, its solutions are immediate.

To factor x² + bx + c, look for two numbers that **multiply to c** and **add to b**.

:::example
**Question:** Solve x² − 9x + 20 = 0.

**Step 1:** Two numbers with product 20 and sum −9: −4 and −5.

**Step 2:** (x − 4)(x − 5) = 0.

**Step 3:** x − 4 = 0 or x − 5 = 0.
:::

:::answer
x = 4 or x = 5
:::

:::warn
First get zero on one side. x² − 5x = 6 must become x² − 5x − 6 = 0 before you factor: (x − 6)(x + 1) = 0.
:::

:::check
Q: Solve x² + 2x − 15 = 0.
A: (x + 5)(x − 3) = 0, so x = −5 or x = 3. Check the pair: (+5)(−3) = −15 and 5 + (−3) = 2.
:::

---

### 3. The quadratic formula

When no whole-number pair works, use the formula. It always works.

:::formula
x = ( −b ± √(b² − 4ac) ) / 2a
:::

:::example
**Question:** Solve 2x² − 4x − 3 = 0.

**Step 1:** a = 2, b = −4, c = −3.

**Step 2:** b² − 4ac = 16 + 24 = 40, and √40 = 2√10.

**Step 3:** x = (4 ± 2√10) / 4 = (2 ± √10) / 2.
:::

:::answer
x = (2 + √10)/2 or x = (2 − √10)/2
:::

---

### 4. Completing the square

Vertex form comes from building a perfect square. Take half of b, square it, add it and subtract it.

:::example
**Question:** Write y = x² + 6x + 2 in vertex form.

**Step 1:** Half of 6 is 3, and 3² = 9.

**Step 2:** y = (x² + 6x + 9) − 9 + 2.

**Step 3:** y = (x + 3)² − 7.
:::

:::answer
Vertex (−3, −7)
:::

Shortcut for the vertex alone: the x-coordinate is **x = −b / 2a**. Substitute it to get y. For y = x² + 6x + 2: x = −6/2 = −3 and y = 9 − 18 + 2 = −7.

:::check
Q: A ball's height is h = −16t² + 64t. When does it reach its highest point, and how high is it?
A: t = −64 / (2 · −16) = 2 seconds. h = −16(4) + 64(2) = 64 feet.
:::

---

### 5. How many solutions? The discriminant

The part under the square root, b² − 4ac, decides how many real solutions there are, without solving.

:::figure discriminant-cases.svg | Positive: the parabola crosses the x-axis twice. Zero: it just touches. Negative: it never reaches the axis.
:::

:::example
**Question:** For what value of k does x² − 6x + k = 0 have exactly one solution?

**Step 1:** One solution means b² − 4ac = 0.

**Step 2:** 36 − 4k = 0, so k = 9.
:::

:::answer
k = 9, and the equation becomes (x − 3)² = 0.
:::

The sum and product of the solutions can also be read straight from the coefficients: **sum = −b/a** and **product = c/a**. For x² − 5x + 6 = 0, the solutions 2 and 3 add to 5 and multiply to 6.

:::check
Q: How many real solutions does 3x² + 2x + 5 = 0 have?
A: None. b² − 4ac = 4 − 60 = −56, which is negative.
:::

---

### Practice

:::check
Q: 1. Which is equivalent to x² − 49?
A: (x − 7)(x + 7). It is a difference of squares.
:::

:::check
Q: 2. y = x² − 8x + 15. Where does the graph cross the x-axis?
A: At x = 3 and x = 5, from (x − 3)(x − 5).
:::

:::check
Q: 3. The parabola y = a(x − 2)² − 3 passes through (0, 5). What is a?
A: a = 2. 5 = a(4) − 3, so 4a = 8.
:::

:::check
Q: 4. What is the minimum value of y = x² − 10x + 31?
A: 6. Vertex at x = 10/2 = 5, and y = 25 − 50 + 31 = 6.
:::

:::check
Q: 5. What is the product of the solutions of 2x² − 7x − 4 = 0?
A: −2. Product = c/a = −4/2.
:::

---

### Summary

- Standard form shows the y-intercept, factored form the zeros, vertex form the vertex.
- Factor when two whole numbers multiply to c and add to b; otherwise use the formula.
- The vertex is at x = −b/2a.
- b² − 4ac > 0: two solutions; = 0: one; < 0: none.
