## Circles — arcs, sectors, and chord theorems

Circle questions feel complex but almost always reduce to one of five formulas. The SAT tests arc length, sector area, tangent lines, inscribed angles, and chord intersections.

---

### The core circle formulas

:::formula
For a circle with radius r:
Area: A = πr²
Circumference: C = 2πr

For a sector with central angle θ (in degrees):
Arc length = (θ/360) · 2πr
Sector area = (θ/360) · πr²
:::

:::callout
The arc length and sector area formulas are just a fraction of the full circumference or area. The fraction is always θ/360 (degrees) or θ/(2π) (radians).
:::

:::example
**Question:** A circle has radius 9. An arc subtends a central angle of 80°. What is the arc length?

**Step 1:** Arc length = (80/360) · 2π(9)
= (2/9) · 18π
= 4π
:::

:::answer
Arc length = 4π
:::

---

### Tangent lines

A tangent to a circle is perpendicular to the radius at the point of tangency. This creates right triangles you can solve.

:::formula
Two tangent segments from the same external point are equal in length.

If two tangents from point P touch the circle at A and B:
PA = PB
:::

:::example
**Question:** From external point P, two tangents touch a circle at A and B. PA = 3x − 2 and PB = x + 8. What is the length of each tangent?

**Step 1:** PA = PB (tangents from same external point are equal).
3x − 2 = x + 8
2x = 10
x = 5

**Step 2:** Length = 3(5) − 2 = 13.
:::

:::answer
Each tangent has length 13.
:::

---

### Inscribed angles

An inscribed angle is formed by two chords that share an endpoint on the circle. Its measure is always half the central angle that intercepts the same arc.

:::formula
Inscribed angle = (1/2) · Central angle (same arc)

Special case: An inscribed angle that intercepts a semicircle (diameter) = 90°.
:::

:::example
**Question:** In circle O, arc BC (not containing A) has measure 140°. What is the inscribed angle BAC?

**Step 1:** The inscribed angle BAC intercepts arc BC.

**Step 2:** Inscribed angle = (1/2) · 140° = 70°.
:::

:::answer
Angle BAC = 70°
:::

---

### Intersecting chords inside a circle

:::formula
If two chords AC and BD intersect at point P inside a circle:
AP · PC = BP · PD
:::

:::example
**Question:** Chords AB and CD intersect at point E inside a circle. AE = 4, EB = 9, CE = 6. What is ED?

**Step 1:** AE · EB = CE · ED
4 · 9 = 6 · ED
36 = 6 · ED
ED = 6
:::

:::answer
ED = 6
:::

---

### Circles in coordinate geometry

The standard form of a circle is:

:::formula
(x − h)² + (y − k)² = r²

Center: (h, k)
Radius: r

To identify center and radius, complete the square if the equation is not in standard form.
:::

:::example
**Question:** What are the center and radius of the circle x² + y² − 6x + 4y − 3 = 0?

**Step 1:** Group x and y terms:
(x² − 6x) + (y² + 4y) = 3

**Step 2:** Complete the square for each:
(x² − 6x + 9) + (y² + 4y + 4) = 3 + 9 + 4
(x − 3)² + (y + 2)² = 16

**Step 3:** Center = (3, −2), radius = 4.
:::

:::answer
Center (3, −2), radius = 4
:::

---

### Arc measure vs. arc length

A common error is confusing these:

- **Arc measure** is the central angle in degrees (e.g., 80°). It is a dimensionless angle, not a length.
- **Arc length** is the actual distance along the circle in the same units as the radius.

The SAT will sometimes ask for one when you might compute the other. Read carefully.

:::example
**Question:** A circle has circumference 20π. An arc has measure 54°. What is the arc length?

**Step 1:** Find radius: 2πr = 20π → r = 10.

**Step 2:** Arc length = (54/360) · 20π = (3/20) · 20π = 3π.
:::

:::answer
Arc length = 3π
:::
