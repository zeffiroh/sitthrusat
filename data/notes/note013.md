---
title: Area, surface area and volume
date: 2026-08-21
category: Geometry
tags: geometry,area,volume
summary: The area and volume formulas you need, what happens to area and volume when a shape is scaled, composite shapes, and multi-step volume problems.
---
## What you will learn

- use the area and volume formulas for common shapes and solids
- predict how area and volume change when lengths are scaled
- find the area of composite shapes by adding or subtracting
- handle volume questions that hide an extra step

---

### 1. The formulas

The test's reference sheet lists most of these, but knowing them saves time.

:::formula
rectangle  A = lw          triangle  A = ½bh
circle     A = πr²         trapezoid A = ½(b₁ + b₂)h
:::

:::figure solids.svg | Cylinder: base area times height. Cone: one third of the matching cylinder. Sphere: four thirds π r cubed.
:::

:::formula
rectangular box  V = lwh
cylinder         V = πr²h
cone             V = ⅓πr²h
sphere           V = ⁴⁄₃πr³
pyramid          V = ⅓ × base area × h
:::

Notice the pattern: prisms and cylinders are **base area × height**, and cones and pyramids are **one third** of that.

Surface area is the total area of every face. A box has six rectangles: SA = 2(lw + lh + wh).

:::example
**Question:** A cylinder has radius 3 and height 8. Find its volume.

**Step 1:** Base area = π(3²) = 9π.

**Step 2:** V = 9π × 8 = 72π.
:::

:::answer
72π
:::

:::check
Q: A cone has radius 3 and height 4. What is its volume?
A: 12π. ⅓ × π(9) × 4 = 12π.
:::

---

### 2. Scaling: k, k², k³

If every length of a shape is multiplied by k, then:

:::figure scaling.svg | Doubling the side of a square makes four copies of the original, and doubling the edge of a cube makes eight.
:::

:::formula
lengths × k   →   area × k²   →   volume × k³
:::

:::example
**Question:** A sphere's radius is tripled. By what factor does its volume change?

**Step 1:** k = 3.

**Step 2:** Volume scales by k³ = 27.
:::

:::answer
27 times larger
:::

:::check
Q: Two similar triangles have areas 20 and 45. What is the ratio of their corresponding sides?
A: 2 : 3. The area ratio 20 : 45 = 4 : 9 is k², so k = 2/3.
:::

---

### 3. Composite shapes

Split an unfamiliar shape into familiar ones. **Add** pieces that are joined; **subtract** pieces that are cut out.

:::example
**Question:** A 10 by 6 rectangle has a semicircle of diameter 6 cut out of one short side. Find the remaining area.

**Step 1:** Rectangle: 10 × 6 = 60.

**Step 2:** Semicircle with radius 3: ½ × π(3²) = 4.5π.

**Step 3:** Remaining area = 60 − 4.5π.
:::

:::answer
60 − 4.5π ≈ 45.9
:::

:::check
Q: A running track is a 100 m by 60 m rectangle with a semicircle on each 60 m end. What is the area enclosed?
A: 6,000 + 900π ≈ 8,827 m². The two semicircles make one circle of radius 30.
:::

---

### 4. Volume questions with an extra step

The common hidden steps are: converting units, finding a radius from a diameter, or working out how much fits.

:::example
**Question:** A cylindrical tank has diameter 4 m and height 5 m. Water flows in at 2 m³ per minute. About how long does it take to fill?

**Step 1:** Radius = 2 m (not 4).

**Step 2:** V = π(2²)(5) = 20π ≈ 62.8 m³.

**Step 3:** Time = 62.8 ÷ 2 ≈ 31.4 minutes.
:::

:::answer
About 31 minutes
:::

:::warn
Units multiply too: 1 m = 100 cm, so 1 m³ = 100³ = 1,000,000 cm³, not 100 cm³.
:::

:::check
Q: How many cubes with edge 2 cm fit exactly into a box 10 cm × 6 cm × 4 cm?
A: 30. Along each edge: 5 × 3 × 2 cubes. (Or 240 ÷ 8.)
:::

---

### Practice

:::check
Q: 1. A rectangle's length and width are both doubled. How does its area change?
A: It is multiplied by 4.
:::

:::check
Q: 2. A trapezoid has bases 6 and 10 and height 4. Find its area.
A: 32. ½(6 + 10)(4).
:::

:::check
Q: 3. A sphere has volume 36π. What is its radius?
A: 3. ⁴⁄₃πr³ = 36π gives r³ = 27.
:::

:::check
Q: 4. A cube has surface area 54. What is its volume?
A: 27. Each face is 54 ÷ 6 = 9, so the edge is 3.
:::

:::check
Q: 5. A cone and a cylinder have the same radius and height. The cylinder holds 60 L. How much does the cone hold?
A: 20 L. A cone is one third of the matching cylinder.
:::

---

### Summary

- Prisms and cylinders: base area × height. Cones and pyramids: one third of that.
- Scale lengths by k: area changes by k², volume by k³.
- Break composite shapes into pieces; add joined pieces and subtract removed ones.
- Check radius versus diameter, and convert units before multiplying.
