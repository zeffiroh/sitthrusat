## Absolute value and inequalities

Two topics that behave predictably once you know the two rules that govern them — and that punish guessing if you don't.

---

### The one rule for inequalities

Everything you do to an equation works on an inequality, with a single exception.

:::warn
Multiplying or dividing both sides by a **negative** number flips the inequality sign.

−2x < 6  →  x > −3   (not x < −3)
:::

That is the whole difference. Adding, subtracting, and multiplying or dividing by a positive all behave normally.

:::example
**Question:** Solve 7 − 3x ≥ 22.

**Step 1:** Subtract 7: −3x ≥ 15

**Step 2:** Divide by −3 and **flip**: x ≤ −5
:::

:::answer
x ≤ −5
:::

:::callout
Sanity-check by testing a value. Is x = −6 a solution? 7 − 3(−6) = 7 + 18 = 25, and 25 ≥ 22 ✓. The direction is right.
:::

---

### Absolute value means distance

|x| is how far x sits from zero, so it is never negative. That single fact generates both rules below.

**Equations split into two cases:**

:::formula
|expression| = k   (for k > 0)

means   expression = k   OR   expression = −k
:::

:::example
**Question:** Solve |2x − 3| = 11.

**Step 1:** Case one: 2x − 3 = 11 → 2x = 14 → x = 7

**Step 2:** Case two: 2x − 3 = −11 → 2x = −8 → x = −4
:::

:::answer
x = 7 or x = −4
:::

:::warn
|expression| = −5 has **no solution**. A distance cannot be negative. The SAT asks this occasionally and "no solution" is the correct choice, not zero.
:::

---

### Absolute value inequalities: less than is AND, greater than is OR

:::formula
|x| < k    →   −k < x < k        (a single band around zero)
|x| > k    →   x < −k  OR  x > k  (two pieces, going outward)
:::

The memory hook: **less th**AND**, great**OR.

:::example
**Question:** Solve |x + 2| ≤ 5.

**Step 1:** "Less than" gives a band: −5 ≤ x + 2 ≤ 5

**Step 2:** Subtract 2 from all three parts: −7 ≤ x ≤ 3
:::

:::answer
−7 ≤ x ≤ 3
:::

:::example
**Question:** Solve |3x − 6| > 9.

**Step 1:** "Greater than" gives two branches:

3x − 6 > 9   OR   3x − 6 < −9

**Step 2:** First: 3x > 15 → x > 5

**Step 3:** Second: 3x < −3 → x < −1
:::

:::answer
x < −1 or x > 5
:::

---

### Distance phrasing in word problems

The SAT often describes absolute value without the bars: "within", "differs by at most", "no more than … away from".

- "x is within 3 of 10" → |x − 10| ≤ 3 → 7 ≤ x ≤ 13
- "the temperature differs from 20° by more than 4°" → |t − 20| > 4

:::example
**Question:** A machine fills bottles to 500 ml with a tolerance of 8 ml. Which inequality describes the acceptable volume v?

**Step 1:** "Tolerance of 8" means the distance from 500 is at most 8.

**Step 2:** |v − 500| ≤ 8
:::

:::answer
|v − 500| ≤ 8, i.e. 492 ≤ v ≤ 508
:::

---

### Systems of inequalities

When a question gives two inequalities and asks which point works, do not graph anything. **Test the candidate points.** A point must satisfy *every* inequality to count.

:::example
**Question:** Which point satisfies both y > 2x − 1 and y ≤ −x + 6?

**Step 1:** Try (1, 3). First: 3 > 2(1) − 1 = 1 ✓

**Step 2:** Second: 3 ≤ −1 + 6 = 5 ✓

Both hold, so (1, 3) works.
:::

:::answer
(1, 3)
:::

---

### Four checks before you answer

1. Did you divide by a negative anywhere? If so, did the sign flip?
2. For an absolute value equation, did you write **both** cases?
3. Less than → one band. Greater than → two branches. Which is it?
4. For a system, does your point satisfy **all** the inequalities, not just the first?
