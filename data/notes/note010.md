## Rational exponents and radical expressions

Rational exponents are one of the few topics where students have a clear mechanical procedure — but the procedure is confused often enough that a clean version is worth writing out.

---

### The connection between exponents and radicals

:::formula
x^(m/n) = (x^(1/n))^m = (ⁿ√x)^m

The denominator is the root. The numerator is the power.

x^(1/2) = √x
x^(1/3) = ∛x
x^(2/3) = (∛x)²
x^(3/4) = (⁴√x)³
:::

:::callout
Always take the root first before raising to the power. This keeps the numbers smaller and avoids arithmetic errors.
:::

---

### Evaluating rational exponents

:::example
**Question:** What is 64^(2/3)?

**Step 1:** Denominator is 3 → take the cube root first.
∛64 = 4 (because 4³ = 64)

**Step 2:** Numerator is 2 → square the result.
4² = 16
:::

:::answer
64^(2/3) = 16
:::

:::example
**Question:** What is 81^(3/4)?

**Step 1:** Fourth root of 81: ⁴√81 = 3 (because 3⁴ = 81)

**Step 2:** Cube the result: 3³ = 27
:::

:::answer
81^(3/4) = 27
:::

---

### Negative exponents

:::formula
x^(−n) = 1 / x^n

x^(−1/2) = 1/√x
x^(−2/3) = 1/x^(2/3)
:::

:::example
**Question:** Simplify 8^(−2/3).

**Step 1:** Take the cube root of 8: ∛8 = 2

**Step 2:** Square: 2² = 4

**Step 3:** Negative exponent → take reciprocal: 1/4
:::

:::answer
8^(−2/3) = 1/4
:::

---

### Laws of exponents — with rational exponents

The same rules apply as with integer exponents:

:::formula
Product rule:   x^a · x^b = x^(a+b)
Quotient rule:  x^a / x^b = x^(a−b)
Power rule:     (x^a)^b  = x^(ab)
:::

:::example
**Question:** Simplify x^(1/2) · x^(2/3).

**Step 1:** Add the exponents: 1/2 + 2/3 = 3/6 + 4/6 = 7/6.

**Step 2:** Result: x^(7/6).
:::

:::answer
x^(7/6)
:::

:::example
**Question:** Simplify (x^6)^(1/3).

**Step 1:** Multiply exponents: 6 · (1/3) = 2.

**Step 2:** Result: x².
:::

:::answer
x²
:::

---

### Simplifying radical expressions

:::formula
√(a · b) = √a · √b   (product rule for radicals)
√(a/b) = √a / √b     (quotient rule)
ⁿ√(x^m) = x^(m/n)
:::

:::example
**Question:** Simplify √(75x³y⁴).

**Step 1:** Factor 75: 75 = 25 · 3. √75 = √25 · √3 = 5√3.

**Step 2:** Factor x³: x³ = x² · x. √(x³) = x√x.

**Step 3:** Factor y⁴: y⁴ = (y²)². √(y⁴) = y².

**Step 4:** Combine: 5√3 · x√x · y² = 5xy²√(3x).
:::

:::answer
√(75x³y⁴) = 5xy²√(3x)
:::

---

### Common SAT setups

The SAT typically presents rational exponents in one of these forms:

1. **Evaluate:** "What is 32^(3/5)?" → root first, then power
2. **Simplify:** "Which expression is equivalent to x^(1/3) · x^(1/6)?" → add exponents
3. **Rewrite:** "Which is equivalent to ∛(x²)?" → convert to x^(2/3)
4. **Equation:** "If x^(1/2) = 7, what is x³?" → x = 49, then x³ = 49³ = 117649. Often they ask for x^(1/2) first then a power, so look for what they actually want before computing.

:::example
**Question:** If x^(1/3) = 4, what is x^(2/3)?

**Shortcut:** x^(2/3) = (x^(1/3))² = 4² = 16. (No need to find x itself.)
:::

:::answer
x^(2/3) = 16
:::

---

### Rationalizing the denominator

If a denominator contains a radical, multiply numerator and denominator by the radical to eliminate it.

:::example
**Question:** Simplify 6/√3.

**Step 1:** Multiply by √3/√3:
6/√3 · √3/√3 = 6√3/3 = 2√3
:::

:::answer
6/√3 = 2√3
:::
