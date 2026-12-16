## Right triangles and trigonometry on the SAT

The SAT tests right triangle geometry in two ways: using the Pythagorean theorem and special triangles, and using SOH-CAH-TOA. Both appear on every exam.

---

### The Pythagorean theorem

:::formula
For a right triangle with legs a, b and hypotenuse c:
a² + b² = c²
:::

The most common Pythagorean triples on the SAT:
- **3-4-5** (and multiples: 6-8-10, 9-12-15, 15-20-25)
- **5-12-13**
- **8-15-17**

:::callout
Recognizing these triples saves significant time. When you see legs of 5 and 12, the hypotenuse is 13 immediately — no calculation needed.
:::

:::example
**Question:** A right triangle has one leg of 9 and hypotenuse of 15. What is the other leg?

**Step 1:** Recognize 9-?-15 is a 3-4-5 triple scaled by 3: 9 = 3·3, 15 = 3·5, so the missing leg = 3·4 = 12.

**Verify:** 9² + 12² = 81 + 144 = 225 = 15² ✓
:::

:::answer
Other leg = 12
:::

---

### Special right triangles

These are on the reference sheet in your test, but you need to be fast with them.

:::formula
30-60-90 triangle (sides in ratio 1 : √3 : 2):
- Short leg (opposite 30°) = x
- Long leg (opposite 60°) = x√3
- Hypotenuse (opposite 90°) = 2x

45-45-90 triangle (sides in ratio 1 : 1 : √2):
- Both legs = x
- Hypotenuse = x√2
:::

:::example
**Question:** An equilateral triangle has side length 8. What is its height?

**Step 1:** Drawing the height splits the equilateral triangle into two 30-60-90 triangles.

**Step 2:** The hypotenuse of each is 8, so the short leg = 4.

**Step 3:** The height is the long leg = 4√3.
:::

:::answer
Height = 4√3
:::

---

### SOH-CAH-TOA

:::formula
In a right triangle, for angle θ:

sin θ = opposite / hypotenuse
cos θ = adjacent / hypotenuse
tan θ = opposite / adjacent

Memory: **SOH-CAH-TOA**
:::

:::example
**Question:** In right triangle ABC with right angle at C, AC = 5 and BC = 12. What is tan(A)?

**Step 1:** Identify sides relative to angle A.
- Side opposite to A: BC = 12
- Side adjacent to A: AC = 5
- Hypotenuse: AB = √(25 + 144) = 13

**Step 2:** tan(A) = opposite/adjacent = BC/AC = 12/5
:::

:::answer
tan(A) = 12/5
:::

---

### The complementary angle identity

This appears on many exams and is not always obvious.

:::formula
For any angle θ where 0° < θ < 90°:

sin(θ) = cos(90° − θ)
cos(θ) = sin(90° − θ)

In a right triangle, if A + B = 90° (A and B are the non-right angles):
sin(A) = cos(B) and cos(A) = sin(B)
:::

:::example
**Question:** In right triangle PQR with right angle at R, sin(P) = 5/13. What is cos(Q)?

**Step 1:** In any right triangle, the two acute angles are complementary: P + Q = 90°.

**Step 2:** Therefore cos(Q) = sin(P) = 5/13.

(No need to find the triangle's sides.)
:::

:::answer
cos(Q) = 5/13
:::

---

### Angles of elevation and depression

These are applied trigonometry problems that appear as word problems.

:::example
**Question:** A person stands 30 meters from the base of a building and looks up at the top at an angle of elevation of 60°. How tall is the building?

**Step 1:** Draw a right triangle. The angle of elevation (60°) is at the observer's position.

**Step 2:** Adjacent side = 30 m (horizontal distance). We want the opposite side (height).

**Step 3:** tan(60°) = height/30
height = 30 · tan(60°) = 30√3 ≈ 52 meters
:::

:::answer
Height ≈ 30√3 meters
:::

---

### The distance formula (right triangles in coordinate geometry)

:::formula
Distance between (x₁, y₁) and (x₂, y₂):
d = √((x₂ − x₁)² + (y₂ − y₁)²)

This is just the Pythagorean theorem on a coordinate grid.
:::
