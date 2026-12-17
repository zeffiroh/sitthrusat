---
title: Circles: arcs, sectors, angles and equations
date: 2026-08-06
category: Geometry
tags: geometry,circles
summary: The parts of a circle, arc length and sector area as fractions of the whole circle, tangent lines, inscribed and central angles, and the equation of a circle in the coordinate plane.
---
## What you will learn

- name the parts of a circle and use the circumference and area formulas
- find arc length and sector area as a fraction of the whole circle
- use the tangent and inscribed-angle facts
- read the center and radius from a circle's equation, including by completing the square

---

### 1. Parts of a circle

:::figure circle-parts.svg | The radius goes from the center O to the circle. A chord joins two points on the circle. A tangent touches the circle at one point, at a right angle to the radius. A sector is a slice; its curved edge is an arc.
:::

:::formula
circumference C = 2πr
area A = πr²
diameter = 2r
:::

:::check
Q: A circle has circumference 14π. What is its area?
A: 49π. 2πr = 14π gives r = 7, and the area is π(7²).
:::

---

### 2. Arcs and sectors are fractions of the circle

A central angle of θ° takes θ/360 of the whole circle. So an arc is that fraction of the circumference, and a sector is that fraction of the area.

:::formula
arc length = (θ / 360) × 2πr
sector area = (θ / 360) × πr²
:::

:::example
**Question:** In a circle of radius 6, find the length of an arc with central angle 120°, and the area of that sector.

**Step 1:** Fraction of the circle: 120/360 = 1/3.

**Step 2:** Arc length = (1/3)(2π · 6) = 4π.

**Step 3:** Sector area = (1/3)(π · 36) = 12π.
:::

:::answer
Arc 4π, sector 12π
:::

If the question gives angles in radians, the fraction is θ / 2π, and arc length becomes simply **s = rθ**.

:::check
Q: A sector of a circle with radius 10 has area 25π. What is its central angle?
A: 90°. The full area is 100π, so the sector is 1/4 of the circle, and 1/4 of 360° is 90°.
:::

---

### 3. Tangents

A tangent line meets the circle at exactly one point and is **perpendicular to the radius** at that point. That right angle often turns a circle problem into a Pythagorean one.

Also, two tangent segments drawn from the same outside point to a circle are **equal in length**.

:::example
**Question:** Tangents from point P touch the circle at A and B. PA = 2x + 3 and PB = 5x − 9. Find PA.

**Step 1:** Tangent segments from one point are equal: 2x + 3 = 5x − 9.

**Step 2:** 12 = 3x, so x = 4.

**Step 3:** PA = 2(4) + 3 = 11.
:::

:::answer
PA = 11
:::

:::check
Q: A tangent from point P touches a circle of radius 5 at T. The distance from P to the center is 13. How long is PT?
A: 12. The radius is perpendicular to the tangent, so 5² + PT² = 13².
:::

---

### 4. Inscribed and central angles

A **central angle** has its vertex at the center. An **inscribed angle** has its vertex on the circle. When both open onto the same arc, the inscribed angle is half the central angle.

:::figure inscribed-central.svg | Both angles stand on arc AB. The central angle is 140°, so the inscribed angle is 70°.
:::

A useful special case: an inscribed angle that stands on a diameter is always 90°, because the central angle is a straight 180°.

:::check
Q: An inscribed angle measures 35°. What is the central angle on the same arc?
A: 70°.
:::

---

### 5. Circles in the coordinate plane

:::formula
(x − h)² + (y − k)² = r²   → center (h, k), radius r
:::

:::figure circle-equation.svg | Every point on this circle is 3 units from (2, −1).
:::

Watch the signs: (y + 1)² means k = −1.

Sometimes the equation is expanded, and you complete the square in both x and y to read it.

:::example
**Question:** Find the center and radius of x² + y² − 4x + 6y − 3 = 0.

**Step 1:** Group: (x² − 4x) + (y² + 6y) = 3.

**Step 2:** Complete each square: (x² − 4x + 4) + (y² + 6y + 9) = 3 + 4 + 9.

**Step 3:** (x − 2)² + (y + 3)² = 16.
:::

:::answer
Center (2, −3), radius 4
:::

:::check
Q: Does the point (5, 3) lie on the circle (x − 2)² + (y + 1)² = 25?
A: Yes. (5 − 2)² + (3 + 1)² = 9 + 16 = 25.
:::

---

### Practice

:::check
Q: 1. A circle has radius 5. What is the area of a sector with central angle 72°?
A: 5π. 72/360 = 1/5, and (1/5)(25π) = 5π.
:::

:::check
Q: 2. A chord 6 cm long is 4 cm from the center. What is the radius?
A: 5 cm. The perpendicular from the center bisects the chord: 3² + 4² = r².
:::

:::check
Q: 3. What fraction of the circumference is an arc with central angle 90°?
A: 1/4.
:::

:::check
Q: 4. Triangle ABC is inscribed in a circle with AB a diameter. What is angle C?
A: 90°. An inscribed angle on a diameter is a right angle.
:::

:::check
Q: 5. Find the radius of x² + y² + 8x = 9.
A: 5. (x + 4)² + y² = 9 + 16 = 25.
:::

---

### Summary

- C = 2πr and A = πr².
- Arcs and sectors are the fraction θ/360 of the circumference and the area.
- A tangent is perpendicular to the radius; tangents from one point are equal.
- An inscribed angle is half the central angle on the same arc.
- (x − h)² + (y − k)² = r² has center (h, k) and radius r.
