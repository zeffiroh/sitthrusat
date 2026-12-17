---
title: Absolute value and inequalities
date: 2026-08-30
category: Algebra
tags: algebra,inequalities,absolute-value
summary: Solving inequalities, reading absolute value as distance, the AND and OR cases of absolute value inequalities, and finding points that satisfy a system of inequalities.
---
## What you will learn

- solve a linear inequality, including when to flip the sign
- read |x − a| as the distance between x and a
- solve absolute value equations and inequalities
- decide whether a point satisfies a system of inequalities

---

### 1. Inequalities: one extra rule

Solve an inequality exactly like an equation, with one exception:

:::warn
When you multiply or divide both sides by a **negative** number, flip the inequality sign.
:::

Why? Multiplying by −1 reverses order on the number line: 2 < 5, but −2 > −5.

:::example
**Question:** Solve 7 − 3x > 19.

**Step 1:** Subtract 7: −3x > 12.

**Step 2:** Divide by −3 and flip: x < −4.
:::

:::answer
x < −4. Check with x = −5: 7 + 15 = 22, which is greater than 19.
:::

:::check
Q: Solve −2x + 5 ≤ 11.
A: x ≥ −3. −2x ≤ 6, then divide by −2 and flip.
:::

---

### 2. Absolute value is distance

|x| is how far x is from 0, so it is never negative. More usefully, **|x − a| is the distance between x and a** on the number line.

That turns equations into a picture. |x − 4| = 3 asks: which numbers are 3 away from 4? Count 3 each way: x = 1 or x = 7.

:::formula
|x − a| = d   →  x = a − d  or  x = a + d   (d ≥ 0)
|x − a| = negative number  →  no solution
:::

:::example
**Question:** Solve |2x + 1| = 9.

**Step 1:** The inside is either 9 or −9.

**Step 2:** 2x + 1 = 9 gives x = 4. 2x + 1 = −9 gives x = −5.
:::

:::answer
x = 4 or x = −5
:::

:::check
Q: How many solutions does |x + 3| + 5 = 2 have?
A: None. It means |x + 3| = −3, and a distance cannot be negative.
:::

---

### 3. Absolute value inequalities: AND or OR

**Less than** means "closer than", which is one stretch of the number line between two values.

:::figure abs-distance.svg | |x − 4| < 3: the numbers less than 3 away from 4 lie between 1 and 7. Open circles: 1 and 7 themselves are not included.
:::

**Greater than** means "farther than", which is two separate pieces going outward.

:::figure abs-or.svg | |x − 4| ≥ 3: the numbers at least 3 away from 4 are 1 and below, or 7 and above. Filled dots: 1 and 7 are included.
:::

:::formula
|x − a| < d   →  a − d < x < a + d      (one interval, AND)
|x − a| > d   →  x < a − d  or  x > a + d   (two pieces, OR)
:::

:::check
Q: Solve |x − 10| ≤ 2.
A: 8 ≤ x ≤ 12: every number within 2 of 10.
:::

Word problems often hide this. "The temperature must stay within 5 degrees of 70" is |T − 70| ≤ 5. "A part's length may differ from 12 cm by at most 0.3 cm" is |L − 12| ≤ 0.3.

:::check
Q: A machine fills bags with 500 g, and a bag is rejected if it is off by more than 8 g. Write the rejection condition.
A: |w − 500| > 8, which means w < 492 or w > 508.
:::

---

### 4. Systems of inequalities

A system of inequalities is satisfied by a whole region: every point that is in all the shaded areas at once.

:::figure inequality-system.svg | y ≤ x + 1 is the region on or below the solid line. y > 6 − x is above the dashed line (the dashes show the line itself is excluded). The solutions are where both shadings overlap, such as (4, 3).
:::

To test a point, substitute it into every inequality. It is a solution only if all of them are true.

:::example
**Question:** Is (4, 3) a solution of y ≤ x + 1 and y > 6 − x?

**Step 1:** 3 ≤ 4 + 1 = 5. True.

**Step 2:** 3 > 6 − 4 = 2. True.
:::

:::answer
Yes, (4, 3) satisfies both.
:::

:::check
Q: Is (1, 1) a solution of the same system?
A: No. 1 ≤ 2 is true, but 1 > 5 is false. One failure is enough.
:::

---

### Practice

:::check
Q: 1. Solve 4 − x ≥ 9.
A: x ≤ −5. −x ≥ 5, then multiply by −1 and flip.
:::

:::check
Q: 2. Solve |x + 2| = 6.
A: x = 4 or x = −8. The numbers 6 away from −2.
:::

:::check
Q: 3. Which inequality describes all x within 4 of −1?
A: |x + 1| ≤ 4, which is −5 ≤ x ≤ 3.
:::

:::check
Q: 4. Solve |3x − 6| > 9.
A: x < −1 or x > 5. 3x − 6 < −9 gives x < −1; 3x − 6 > 9 gives x > 5.
:::

:::check
Q: 5. A phone plan costs 20 plus 0.10 per text, and the budget is at most 35. What is the greatest number of texts?
A: 150. 20 + 0.10t ≤ 35, so t ≤ 150.
:::

---

### Summary

- Flip the inequality sign whenever you multiply or divide by a negative.
- |x − a| is the distance from x to a, and it is never negative.
- Less than gives one interval (AND); greater than gives two pieces (OR).
- A point solves a system of inequalities only if it makes every inequality true.
