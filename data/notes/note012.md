---
title: Equivalent expressions
date: 2026-08-18
category: Advanced Math
tags: advanced_math,expressions,factoring
summary: Expanding, factoring, the difference of squares, combining rational expressions, and checking whether two expressions are equivalent by substituting a number.
---
## What you will learn

- expand a product of two binomials and explain why it works
- factor out a common factor and recognise a difference of squares
- add and subtract rational expressions using a common denominator
- test whether two expressions are equivalent

---

### 1. Expanding: every term times every term

Two expressions are **equivalent** if they give the same value for every x. Expanding is the most common way to show it.

An area model shows why expanding works: each term of one bracket multiplies each term of the other.

:::figure area-model.svg | A rectangle with sides x + 3 and x + 5 splits into four pieces: x², 3x, 5x and 15. Their total is x² + 8x + 15.
:::

:::example
**Question:** Expand (2x − 3)(x + 4).

**Step 1:** 2x · x = 2x², 2x · 4 = 8x, −3 · x = −3x, −3 · 4 = −12.

**Step 2:** Combine like terms: 2x² + 5x − 12.
:::

:::answer
2x² + 5x − 12
:::

:::check
Q: Expand (x − 6)².
A: x² − 12x + 36. Squaring a bracket means multiplying it by itself; it is not x² + 36.
:::

---

### 2. Factoring: expanding backwards

**Common factor first.** 6x³ − 9x² = 3x²(2x − 3).

**Two numbers** for x² + bx + c: find a pair that multiplies to c and adds to b. x² − x − 12 = (x − 4)(x + 3).

**Difference of squares** is the pattern the test uses most:

:::figure diff-squares.svg | Cut a b-by-b square from an a-by-a square, then move piece Q: the same area forms an (a + b)-by-(a − b) rectangle.
:::

:::formula
a² − b² = (a + b)(a − b)
:::

:::example
**Question:** Factor 4x² − 25.

**Step 1:** 4x² = (2x)² and 25 = 5².

**Step 2:** (2x + 5)(2x − 5).
:::

:::answer
(2x + 5)(2x − 5)
:::

:::warn
a² + b² does not factor this way. x² + 9 has no real factors.
:::

:::check
Q: Factor 3x² − 12 completely.
A: 3(x + 2)(x − 2). Take out 3 first, leaving x² − 4.
:::

---

### 3. Rational expressions

Add or subtract fractions with algebra exactly as with numbers: find a common denominator first.

:::example
**Question:** Write 2/x + 3/(x + 1) as a single fraction.

**Step 1:** Common denominator: x(x + 1).

**Step 2:** 2(x + 1)/[x(x + 1)] + 3x/[x(x + 1)].

**Step 3:** Add the numerators: (2x + 2 + 3x) / [x(x + 1)].
:::

:::answer
(5x + 2) / (x² + x)
:::

To simplify, factor first and cancel only whole factors: (x² − 9)/(x − 3) = (x + 3)(x − 3)/(x − 3) = x + 3. You cannot cancel the x in (x + 2)/x.

:::check
Q: Simplify (x² + 5x + 6)/(x + 2).
A: x + 3. The numerator factors as (x + 2)(x + 3).
:::

---

### 4. Testing equivalence with a number

When the algebra is slow, substitute a simple value such as x = 2 into the original and every answer choice. Equivalent expressions must give the same number. Avoid 0 and 1, which make too many expressions agree.

:::example
**Question:** Which is equivalent to (x + 3)² − 9: x² + 6x or x² + 9?

**Step 1:** At x = 2, the original gives 25 − 9 = 16.

**Step 2:** x² + 6x gives 4 + 12 = 16. x² + 9 gives 13.
:::

:::answer
x² + 6x
:::

:::check
Q: Is (x + 2)(x − 2) + 4 equivalent to x²?
A: Yes. (x² − 4) + 4 = x².
:::

---

### Practice

:::check
Q: 1. Expand (3x + 1)(x − 2).
A: 3x² − 5x − 2.
:::

:::check
Q: 2. Factor x² − 9x + 20.
A: (x − 4)(x − 5).
:::

:::check
Q: 3. Factor 9x² − 16.
A: (3x + 4)(3x − 4).
:::

:::check
Q: 4. Write 1/x − 1/(x + 2) as one fraction.
A: 2 / (x² + 2x). The numerator is (x + 2) − x = 2.
:::

:::check
Q: 5. If (x + k)² = x² + 10x + 25, what is k?
A: 5. The middle term 2kx = 10x.
:::

---

### Summary

- Expand by multiplying every term by every term, then combine like terms.
- Factor out a common factor first; look for a² − b² = (a + b)(a − b).
- Add rational expressions over a common denominator; cancel only whole factors.
- To test equivalence, substitute a simple number other than 0 or 1.
