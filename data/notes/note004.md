## Reading a scatterplot without panic

Data analysis questions on the SAT look scarier than they are. Most students drop points here not because the math is hard but because the vocabulary trips them up.

Three things to check before picking an answer on any scatterplot question.

---

### What the SAT actually tests on scatterplots

- Reading a line of best fit (using its equation to predict)
- Calculating or interpreting residuals
- Understanding what a positive, negative, or weak correlation looks like
- Knowing that correlation ≠ causation
- Interpreting the slope and y-intercept of a linear model in context

---

### Check 1: What does the slope mean in context?

The slope of a line of best fit is not just a number. It has units and a real-world meaning.

:::formula
In a linear model y = mx + b:

slope m = change in y per unit increase in x

y-intercept b = predicted value of y when x = 0
:::

:::example
**Question:** A line of best fit for weight (kg) vs. height (cm) is: weight = 0.6 · height − 40.

What does the slope 0.6 mean in context?

**Step 1:** The slope is 0.6 kg per cm.

**Step 2:** For every 1 cm increase in height, weight increases by about 0.6 kg.

**Step 3:** The y-intercept (−40) is where the line crosses the y-axis, but it has no meaningful real-world interpretation here since no human has height 0.
:::

:::answer
For each additional 1 cm of height, the model predicts weight increases by 0.6 kg.
:::

---

### Check 2: Residual — positive means above, negative means below

This is the single most-tested concept in SAT scatterplot questions and the one students most often get backwards.

:::formula
Residual = Actual value − Predicted value

Positive residual → actual is ABOVE the line of best fit
Negative residual → actual is BELOW the line of best fit
:::

:::example
**Question:** A linear model predicts that a car with 50,000 km of mileage is worth $15,000. A car with 50,000 km actually sells for $13,500. What is the residual, and what does its sign mean?

**Step 1:** Residual = 13,500 − 15,000 = −1,500

**Step 2:** Negative residual means the actual value is below what the model predicted.

**Step 3:** This point lies below the line of best fit on the scatterplot.
:::

:::answer
Residual = −$1,500. The car sold for less than the model predicted (below the line).
:::

---

### Check 3: Correlation coefficient r

The correlation coefficient r always falls between −1 and +1.

:::formula
r = +1: perfect positive linear relationship
r close to +1 (e.g. 0.9): strong positive
r close to 0: weak or no linear relationship
r close to −1 (e.g. −0.9): strong negative
r = −1: perfect negative linear relationship
:::

The SAT will show you a scatterplot and ask you to identify which value of r it corresponds to, or vice versa.

:::callout
Strong means the points are tightly clustered around the line. Weak means the points are scattered widely. The sign tells you direction (slope going up = positive; slope going down = negative).
:::

:::example
**Question:** A scatterplot shows data points that fall very close to a straight line going from lower-left to upper-right. Which correlation coefficient best describes the data?

A) r = −0.95   B) r = 0.1   C) r = 0.9   D) r = 1.5

**Step 1:** Lower-left to upper-right means positive correlation.

**Step 2:** Points close to the line means strong correlation.

**Step 3:** r = 0.9 fits best. Note: r = 1.5 is impossible — r must be between −1 and 1.
:::

:::answer
r = 0.9 (C)
:::

---

### The causation trap (appears on almost every exam)

Even with a very strong correlation, the SAT will try to get you to say one variable *causes* the other. That is always wrong.

:::warn
Correlation shows association. It does not show causation. A third variable (called a confounding variable or lurking variable) may explain both.
:::

Example: ice cream sales and drowning rates are positively correlated. This doesn't mean ice cream causes drowning — hot weather is the confounding variable that drives both.

The SAT phrasing to watch for: "the researcher concludes that X causes Y." This is always an invalid conclusion from correlation alone.

---

### Two-way tables — a separate but related skill

Two-way frequency tables appear in the same question category. They test conditional probability.

:::example
**Question:** In a survey of 200 students:

|  | Likes Math | Doesn't like Math | Total |
|---|---|---|---|
| Studies daily | 60 | 20 | 80 |
| Doesn't study daily | 30 | 90 | 120 |
| Total | 90 | 110 | 200 |

What is the probability that a randomly chosen student likes Math, given that they study daily?

**Step 1:** We only look at the "Studies daily" row: 80 students total.

**Step 2:** Of those 80, 60 like Math.

**Step 3:** P(likes Math | studies daily) = 60/80 = 3/4 = 75%.
:::

:::answer
P = 60/80 = 75%
:::

The key is to restrict your denominator to the given condition (the row or column specified), not to the whole table.
