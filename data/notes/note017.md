## Polynomials — zeros, factors and end behaviour

Once you accept that "zero", "root", "solution", "x-intercept" and "factor" are five words for the same idea, most polynomial questions collapse into one step.

---

### The factor–zero connection

:::formula
(x − a) is a factor of p(x)
   ⟺  p(a) = 0
   ⟺  a is a zero of p
   ⟺  the graph crosses or touches the x-axis at x = a
:::

Read that chain in both directions. The SAT tests it from every side.

:::example
**Question:** The polynomial p has zeros at x = −3, x = 1 and x = 4. Which could define p?

**Step 1:** Each zero a gives a factor (x − a).

**Step 2:** Zero at −3 → factor (x + 3). Zero at 1 → (x − 1). Zero at 4 → (x − 4).

**Step 3:** p(x) = a(x + 3)(x − 1)(x − 4) for any nonzero constant a.
:::

:::answer
p(x) = (x + 3)(x − 1)(x − 4), or any nonzero multiple
:::

:::warn
The sign flips. A zero at −3 gives the factor (x **+** 3). Choices with (x − 3) are there precisely for students who copy the sign across.
:::

---

### The remainder theorem, which saves real time

:::formula
The remainder when p(x) is divided by (x − a) equals p(a).
:::

You never need long division on the SAT. Just substitute.

:::example
**Question:** What is the remainder when p(x) = x³ − 2x² + 5x − 1 is divided by (x − 2)?

**Step 1:** Divisor is (x − 2), so a = 2.

**Step 2:** p(2) = 8 − 8 + 10 − 1 = 9
:::

:::answer
9
:::

:::callout
If the remainder comes out zero, then (x − a) is a factor. That is the fastest way to answer "which of these is a factor of p?" — substitute each candidate and look for zero.
:::

---

### Multiplicity: cross or touch

The power on a factor tells you what the graph does at that zero.

- **Odd power** (x − a), (x − a)³ → the graph **crosses** the axis
- **Even power** (x − a)², (x − a)⁴ → the graph **touches** and turns back

:::example
**Question:** p(x) = (x + 1)²(x − 3). Describe the graph at each zero.

**Step 1:** At x = −1 the factor is squared — even — so the graph touches the axis and turns around.

**Step 2:** At x = 3 the factor is to the first power — odd — so the graph crosses.
:::

:::answer
Touches at x = −1, crosses at x = 3
:::

---

### End behaviour from two numbers

Only the degree and the leading coefficient matter.

:::formula
Even degree, positive leading coefficient:  both ends up
Even degree, negative:                      both ends down
Odd degree, positive:                       down on the left, up on the right
Odd degree, negative:                       up on the left, down on the right
:::

:::callout
To find the degree of a factored polynomial, add the exponents. (x + 1)²(x − 3) has degree 2 + 1 = 3 — odd. Multiplying out is unnecessary.
:::

---

### Counting zeros from a graph

A degree-n polynomial has at most n real zeros. If a graph shows fewer x-intercepts than the degree allows, the remaining zeros are either repeated or non-real.

:::example
**Question:** A cubic crosses the x-axis at exactly one point. What can you say about its other zeros?

**Step 1:** Degree 3 means three zeros counted with multiplicity.

**Step 2:** Only one crossing is visible, so the other two are a pair of complex conjugates.
:::

:::answer
The other two zeros are non-real (a complex conjugate pair)
:::

---

### Finding an unknown coefficient

A single known point pins down the constant.

:::example
**Question:** p(x) = a(x − 1)(x + 2) and p(0) = 8. Find a.

**Step 1:** Substitute x = 0: p(0) = a(0 − 1)(0 + 2) = a(−1)(2) = −2a

**Step 2:** Set equal to 8: −2a = 8

**Step 3:** a = −4
:::

:::answer
a = −4
:::

---

### Four checks before you answer

1. Did you flip the sign turning each zero into a factor?
2. For a remainder or factor question, did you substitute rather than divide?
3. Even multiplicity touches, odd crosses — which does the graph show?
4. For end behaviour, did you add the exponents to get the degree?
