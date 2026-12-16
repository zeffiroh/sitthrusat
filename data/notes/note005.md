## Linear equations and systems — complete guide

Linear equations are the single highest-frequency topic on SAT Math. Between one-variable equations, two-variable linear equations, systems of equations, and word problems that reduce to any of these, you'll see 10–14 linear equation questions across the 44-question math section.

---

### One-variable linear equations

The structure is always ax + b = c or a variation of it. The goal is always to isolate x.

:::formula
General form: ax + b = c
Solution: x = (c − b) / a
:::

:::example
**Question:** If 4(2x − 3) = 5(x + 1) − 2, what is x?

**Step 1:** Expand both sides.
8x − 12 = 5x + 5 − 2
8x − 12 = 5x + 3

**Step 2:** Collect x terms on one side.
3x = 15

**Step 3:** Solve.
x = 5
:::

:::answer
x = 5
:::

---

### Word problems that become linear equations

The SAT always wraps linear equations in a context. The strategy is to define your variable precisely, then translate each sentence.

:::example
**Question:** A plumber charges a flat fee of $75 plus $50 per hour. A second plumber charges $125 per hour with no flat fee. For how many hours is the total cost the same for both?

**Step 1:** Let h = number of hours.

**Step 2:** Write equations.
Plumber 1: Cost = 75 + 50h
Plumber 2: Cost = 125h

**Step 3:** Set them equal.
75 + 50h = 125h
75 = 75h
h = 1

**Step 4:** Check: at h = 1, Plumber 1 = $125, Plumber 2 = $125. ✓
:::

:::answer
They cost the same after 1 hour.
:::

---

### Two-variable linear equations and their graphs

The equation y = mx + b describes a line. The SAT tests:

- Finding the slope from two points or from the equation
- Finding the y-intercept
- Writing the equation of a line given conditions
- Identifying parallel and perpendicular lines

:::formula
Slope: m = (y₂ − y₁) / (x₂ − x₁)
y-intercept form: y = mx + b
Point-slope form: y − y₁ = m(x − x₁)

Parallel lines: same slope (m₁ = m₂)
Perpendicular lines: slopes are negative reciprocals (m₁ · m₂ = −1)
:::

:::example
**Question:** Line ℓ passes through (−1, 4) and is perpendicular to y = (2/3)x − 5. What is the y-intercept of ℓ?

**Step 1:** Slope of given line = 2/3.

**Step 2:** Perpendicular slope = −3/2 (negative reciprocal).

**Step 3:** Use point-slope form with (−1, 4):
y − 4 = −(3/2)(x − (−1))
y − 4 = −(3/2)(x + 1)
y = −(3/2)x − 3/2 + 4
y = −(3/2)x + 5/2

**Step 4:** y-intercept = 5/2 = 2.5
:::

:::answer
y-intercept = 5/2
:::

---

### Systems of two equations

#### Method 1: Substitution

Best when one equation already isolates a variable (like y = ...).

:::example
**Question:** Solve the system: y = 3x − 1 and 2x + y = 14.

**Step 1:** Substitute the first equation into the second:
2x + (3x − 1) = 14
5x − 1 = 14
5x = 15
x = 3

**Step 2:** Back-substitute:
y = 3(3) − 1 = 8

**Check:** 2(3) + 8 = 14 ✓
:::

:::answer
x = 3, y = 8
:::

#### Method 2: Elimination

Best when both equations are in standard form (ax + by = c).

:::example
**Question:** Solve: 3x + 2y = 16 and 5x − 2y = 8.

**Step 1:** Add the equations (the y-terms cancel):
8x = 24
x = 3

**Step 2:** Substitute x = 3 into the first equation:
9 + 2y = 16
2y = 7
y = 3.5

**Check:** 5(3) − 2(3.5) = 15 − 7 = 8 ✓
:::

:::answer
x = 3, y = 3.5
:::

---

### The infinite solutions / no solution trap

This appears on almost every SAT and consistently trips students up.

:::formula
For the system ax + by = c and dx + ey = f:

Infinitely many solutions: a/d = b/e = c/f (equations describe the same line)
No solution: a/d = b/e but a/d ≠ c/f (parallel lines)
One solution: a/d ≠ b/e (lines intersect at one point)
:::

:::example
**Question:** The system kx + 4y = 8 and 3x + 12y = 24 has infinitely many solutions. What is k?

**Step 1:** For infinite solutions, the equations must be proportional (same line).

**Step 2:** Look at the second equation: 3x + 12y = 24. Divide by 3: x + 4y = 8.

**Step 3:** The first equation kx + 4y = 8 must match. So k = 1.
:::

:::answer
k = 1
:::

:::callout
SAT shortcut: if the problem says "infinitely many solutions," write the equations as fractions coefficient/coefficient = constant/constant and solve for the unknown parameter.
:::

---

### Inequalities in one variable

The only trick: **flip the inequality sign when you multiply or divide by a negative number**.

:::example
**Question:** Solve −3x + 7 > 1.

**Step 1:** Subtract 7: −3x > −6

**Step 2:** Divide by −3 (flip the sign!): x < 2

**Step 3:** The solution is all x less than 2.
:::

:::answer
x < 2
:::

### Absolute value equations

|ax + b| = c splits into two cases.

:::example
**Question:** Solve |2x − 3| = 7.

**Case 1:** 2x − 3 = 7 → x = 5

**Case 2:** 2x − 3 = −7 → 2x = −4 → x = −2

**Check both:** |2(5)−3| = |7| = 7 ✓ and |2(−2)−3| = |−7| = 7 ✓
:::

:::answer
x = 5 or x = −2
:::
