---
title: Scatterplots, lines of best fit and residuals
date: 2026-07-25
category: Data Analysis
tags: psda,scatterplots,data
summary: Reading a scatterplot, interpreting the slope and intercept of a line of best fit in context, residuals, the correlation coefficient, and why correlation does not show causation.
---
## What you will learn

- describe a scatterplot's direction and strength
- interpret the slope and y-intercept of a line of best fit in words
- calculate and interpret a residual
- match a correlation coefficient r to a plot, and avoid the causation trap

---

### 1. Direction and strength

A scatterplot shows pairs of values. Read it in two ways:

- **Direction:** do the points rise from left to right (positive) or fall (negative)?
- **Strength:** do they hug a straight line (strong) or form a loose cloud (weak)?

The **correlation coefficient r** puts both into one number between −1 and 1. Its sign is the direction; its closeness to 1 or −1 is the strength.

:::figure correlation-panels.svg | Points close to a rising line: r near 1. No pattern: r near 0. Points close to a falling line: r near −1.
:::

:::check
Q: A plot shows points falling gently from left to right with a lot of scatter. Which is most likely: r = 0.8, r = −0.3, or r = −0.95?
A: r = −0.3. Falling means negative; a lot of scatter means weak, so it is closer to 0.
:::

---

### 2. The line of best fit in context

A line of best fit ŷ = mx + b predicts y from x. The questions usually ask what m or b **means**.

:::figure scatter-residual.svg | Score against hours studied, with the line ŷ = 0.9x + 1.5. The red point lies above the line, so its residual is positive.
:::

- **Slope m:** for each extra 1 unit of x, the predicted y changes by m. Here, each extra hour of study predicts 0.9 more points.
- **Intercept b:** the predicted y when x = 0. Here, a student who studies 0 hours is predicted to score 1.5.

:::warn
Always say "predicted". The line describes the trend, not any one student.
:::

:::check
Q: A line of best fit for a car's value is V = 24,000 − 1,800t, where t is age in years. What does 1,800 mean?
A: The car's predicted value falls by 1,800 for each additional year of age.
:::

---

### 3. Residuals

A residual measures how far a real point is from the line's prediction.

:::formula
residual = actual − predicted
:::

- **Positive:** the point is above the line (the line under-predicted).
- **Negative:** the point is below the line (the line over-predicted).

:::example
**Question:** Using ŷ = 0.9x + 1.5, a student who studied 5.5 hours scored 8.6. What is the residual?

**Step 1:** Predicted = 0.9(5.5) + 1.5 = 6.45.

**Step 2:** Residual = 8.6 − 6.45 = 2.15.
:::

:::answer
+2.15: the student scored 2.15 above the prediction.
:::

:::check
Q: The line predicts a weight of 55 kg for a height of 170 cm. The actual weight is 60 kg. What is the residual?
A: +5 kg. 60 − 55.
:::

---

### 4. Correlation is not causation

A strong correlation shows two variables move together. It does not show that one causes the other. A third factor may drive both, or the link may be coincidence.

Ice cream sales and drowning numbers both rise in summer. Hot weather drives both; ice cream does not cause drowning.

Only a **randomised experiment**, where the researcher assigns the treatment by chance, supports a cause-and-effect conclusion. The note on samples and margin of error covers this in more detail.

:::check
Q: A study of 500 cities finds that cities with more libraries have lower crime. Can you conclude that building libraries reduces crime?
A: No. This is observational data. Wealthier cities might have both more libraries and less crime.
:::

---

### Practice

:::check
Q: 1. Using ŷ = 0.9x + 1.5, predict the score for 7 hours of study.
A: 7.8. 0.9(7) + 1.5.
:::

:::check
Q: 2. A point lies below the line of best fit. Is its residual positive or negative?
A: Negative. The actual value is less than the predicted value.
:::

:::check
Q: 3. Which r describes the strongest relationship: 0.6, −0.85, or 0.2?
A: −0.85. Strength depends on how close |r| is to 1; the sign only gives direction.
:::

:::check
Q: 4. A plant's height is modelled by h = 2.5w + 4, with w in weeks. What does 4 represent?
A: The predicted height (in the same units as h) at week 0, when measurement began.
:::

:::check
Q: 5. A line of best fit passes through (2, 8) and (6, 20). What is its slope?
A: 3. (20 − 8) / (6 − 2) = 12 / 4.
:::

---

### Summary

- r between −1 and 1: the sign is the direction, the size is the strength.
- Slope: change in predicted y per one unit of x. Intercept: predicted y at x = 0.
- Residual = actual − predicted; positive means above the line.
- Correlation alone never proves causation.
