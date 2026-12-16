## Equivalent expressions — rewriting without changing value

More questions in the Advanced Math domain are about rewriting an expression than about solving anything. The question gives you an expression and four alternatives, and asks which one is equivalent — or asks you to write it in a particular form.

There is nothing to "solve". The whole skill is controlled rewriting.

---

### The four moves that cover almost everything

**1. Factor out the greatest common factor**

6x³ + 9x² = 3x²(2x + 3)

**2. Recognise the three patterns**

:::formula
Difference of squares:  a² − b² = (a + b)(a − b)
Perfect square:         a² + 2ab + b² = (a + b)²
Perfect square:         a² − 2ab + b² = (a − b)²
:::

**3. Split or combine fractions**

**4. Cancel only common FACTORS, never common terms**

:::warn
(x + 3) / 3 does **not** simplify to x. The 3 on the bottom is a factor of the whole numerator, not of the x alone. You may only cancel something multiplying the entire top and the entire bottom.
:::

---

### Difference of squares is the SAT's favourite

It appears constantly, often disguised.

:::example
**Question:** Which expression is equivalent to (4x² − 25) / (2x − 5), for 2x ≠ 5?

**Step 1:** Recognise the numerator as a difference of squares: 4x² = (2x)², 25 = 5².

4x² − 25 = (2x + 5)(2x − 5)

**Step 2:** Now (2x − 5) is a genuine common factor:

(2x + 5)(2x − 5) / (2x − 5) = 2x + 5
:::

:::answer
2x + 5
:::

:::callout
Whenever you see a subtraction of two things that are each perfect squares — including terms like 49, x⁴, or 9y² — try difference of squares before anything else.
:::

---

### Completing the square, when they ask for vertex form

:::example
**Question:** Write y = x² + 6x + 2 in the form y = (x − h)² + k.

**Step 1:** Take half the coefficient of x: 6 / 2 = 3. Square it: 9.

**Step 2:** Add and subtract 9 so the value is unchanged:

y = (x² + 6x + 9) − 9 + 2

**Step 3:** The bracket is now a perfect square:

y = (x + 3)² − 7
:::

:::answer
y = (x + 3)² − 7, so the vertex is (−3, −7)
:::

:::warn
Watch the sign. The form is (x − h)², so (x + 3)² means h = −3, not +3. Students routinely report the vertex as (3, −7).
:::

---

### Combining rational expressions

Same rules as fractions with numbers: get a common denominator, then add the numerators only.

:::example
**Question:** Express 3/(x + 1) + 2/x as a single fraction.

**Step 1:** Common denominator is x(x + 1).

**Step 2:** Rewrite each fraction:

3x / [x(x+1)]  +  2(x+1) / [x(x+1)]

**Step 3:** Add numerators:

(3x + 2x + 2) / [x(x + 1)] = (5x + 2) / [x(x + 1)]
:::

:::answer
(5x + 2) / [x(x + 1)]
:::

---

### The trick that saves you when you are stuck

If you cannot see the algebra, **test a number**. Equivalent expressions agree at every legal value of x, so pick something easy like x = 2, evaluate the original, then evaluate each choice. Anything that disagrees is out.

:::example
**Question:** Which is equivalent to (x² + 5x + 6) / (x + 2)?

**Step 1:** Let x = 1. Original: (1 + 5 + 6) / 3 = 12 / 3 = 4.

**Step 2:** Test the choices at x = 1. Only x + 3 gives 1 + 3 = 4.

**Check the algebra:** x² + 5x + 6 = (x + 2)(x + 3), and (x + 2) cancels.
:::

:::answer
x + 3
:::

:::callout
Avoid x = 0 and x = 1 as your only tests — they make too many wrong choices accidentally correct. If two choices survive, test a second value like x = 3.
:::

---

### Four checks before you answer

1. Did you cancel a **factor**, or did you illegally cancel a term?
2. When completing the square, did you both add and subtract the same number?
3. In vertex form, did you read the sign of h correctly?
4. If unsure, did you substitute a value and compare against every choice?
