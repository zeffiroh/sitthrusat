## Quadratics — from factoring to vertex form

Quadratics appear on every SAT exam, and they show up across multiple question types: finding roots, identifying vertex form, solving by completing the square, interpreting the graph. Here is the complete method, from easy to hard.

---

### The three forms of a quadratic

:::formula
Standard form:  y = ax² + bx + c
Factored form:  y = a(x − r₁)(x − r₂)   [r₁, r₂ are roots]
Vertex form:    y = a(x − h)² + k         [vertex is (h, k)]
:::

The SAT moves between these forms frequently. You need to convert fluently in both directions.

---

### Factoring — when it works

Factoring works when the roots are rational. Look for two numbers that multiply to c and add to b (when a = 1).

:::example
**Question:** Factor x² − 7x + 12.

**Step 1:** Need two numbers that multiply to +12 and add to −7.

**Step 2:** Try: −3 and −4. Product: (−3)(−4) = 12. Sum: −3 + (−4) = −7. ✓

**Step 3:** x² − 7x + 12 = (x − 3)(x − 4)

**Roots:** x = 3 or x = 4
:::

:::answer
(x − 3)(x − 4) = 0; roots are x = 3, x = 4
:::

:::example
**Question:** Factor 2x² + 5x − 3.

**Step 1:** Since a ≠ 1, use the AC method. Multiply a·c = 2·(−3) = −6.

**Step 2:** Find two numbers that multiply to −6 and add to +5: 6 and −1.

**Step 3:** Rewrite the middle term:
2x² + 6x − x − 3
= 2x(x + 3) − 1(x + 3)
= (2x − 1)(x + 3)

**Roots:** x = 1/2 or x = −3
:::

:::answer
(2x − 1)(x + 3); roots x = 1/2 and x = −3
:::

---

### The quadratic formula — use when factoring fails

:::formula
For ax² + bx + c = 0:

x = (−b ± √(b² − 4ac)) / 2a

The discriminant D = b² − 4ac tells you:
- D > 0: two real roots
- D = 0: one real root (repeated)
- D < 0: no real roots (complex)
:::

:::example
**Question:** Solve x² + 4x + 1 = 0.

**Step 1:** a = 1, b = 4, c = 1.

**Step 2:** x = (−4 ± √(16 − 4)) / 2 = (−4 ± √12) / 2 = (−4 ± 2√3) / 2 = −2 ± √3

**Step 3:** Two roots: x = −2 + √3 ≈ −0.27 and x = −2 − √3 ≈ −3.73
:::

:::answer
x = −2 ± √3
:::

---

### Completing the square — how to reach vertex form

This is the method the SAT loves to test because it combines algebraic manipulation with interpretation.

:::formula
To convert y = x² + bx + c to vertex form:

Step 1: Group: y = (x² + bx) + c
Step 2: Add and subtract (b/2)²:
        y = (x² + bx + (b/2)²) − (b/2)² + c
Step 3: Factor the perfect square:
        y = (x + b/2)² + (c − (b/2)²)
:::

:::example
**Question:** Write y = x² − 8x + 3 in vertex form.

**Step 1:** Group x terms: y = (x² − 8x) + 3

**Step 2:** Half of −8 is −4. (−4)² = 16. Add and subtract 16:
y = (x² − 8x + 16) − 16 + 3
y = (x − 4)² − 13

**Vertex:** (4, −13)
:::

:::answer
y = (x − 4)² − 13; vertex at (4, −13)
:::

---

### The vertex and axis of symmetry

:::formula
For y = ax² + bx + c:

Axis of symmetry: x = −b/(2a)
Vertex x-coordinate: h = −b/(2a)
Vertex y-coordinate: k = f(h) = c − b²/(4a)
:::

:::example
**Question:** The graph of y = −2x² + 12x − 5 has a maximum. What is the maximum value of y?

**Step 1:** Axis of symmetry: x = −12 / (2·(−2)) = −12/(−4) = 3

**Step 2:** y at x = 3: y = −2(9) + 12(3) − 5 = −18 + 36 − 5 = 13

**Step 3:** Since a = −2 < 0, the parabola opens downward. Maximum = 13.
:::

:::answer
Maximum value is y = 13 at x = 3.
:::

---

### Vieta's formulas — sum and product of roots

The SAT sometimes asks for sum or product of roots without asking you to find the roots individually.

:::formula
For ax² + bx + c = 0 with roots r₁ and r₂:

Sum of roots: r₁ + r₂ = −b/a
Product of roots: r₁ · r₂ = c/a
:::

:::example
**Question:** The equation 3x² − 7x + k = 0 has roots r₁ and r₂. If r₁ · r₂ = 4, what is k?

**Step 1:** Product of roots = c/a = k/3.

**Step 2:** Set equal to 4: k/3 = 4 → k = 12.
:::

:::answer
k = 12
:::

---

### When a quadratic has no real solutions

The SAT tests this by asking about the discriminant or by setting up an equation that requires no real roots.

:::example
**Question:** For what values of k does x² + kx + 9 = 0 have no real solutions?

**Step 1:** No real solutions when D < 0.
D = k² − 4(1)(9) = k² − 36

**Step 2:** k² − 36 < 0 → k² < 36 → −6 < k < 6.
:::

:::answer
−6 < k < 6
:::
