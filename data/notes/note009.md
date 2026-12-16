## Statistics — mean, median, SD, and what the SAT actually tests

Statistics questions on the SAT are not about computation. They are about *reasoning* with data. You need to know what happens to mean, median, and standard deviation when you add data, remove data, or transform data.

---

### Mean, median, mode, and range — definitions

:::formula
Mean: sum of all values / number of values (arithmetic average)
Median: the middle value when data is ordered (resistant to outliers)
Mode: the value that appears most often
Range: maximum − minimum
:::

:::callout
The mean is the only measure that uses every value in the calculation, which is why it's pulled by outliers. The median only depends on the ordering, so extreme values don't affect it.
:::

---

### What happens to the mean when you add or remove a value

:::example
**Question:** A data set of 5 numbers has mean 40. A sixth number is added and the new mean is 44. What is the sixth number?

**Step 1:** Original sum = 5 × 40 = 200.

**Step 2:** New sum = 6 × 44 = 264.

**Step 3:** Sixth number = 264 − 200 = 64.
:::

:::answer
The sixth number is 64.
:::

---

### What happens when you add a constant to every value

:::formula
If you add k to every value in a data set:
- Mean increases by k
- Median increases by k
- Standard deviation is UNCHANGED (spread doesn't change)
- Range is UNCHANGED
:::

:::example
**Question:** A class takes a test. The mean score is 68 and the standard deviation is 12. The teacher adds 10 points to every score. What are the new mean and standard deviation?

New mean = 68 + 10 = 78.
Standard deviation stays at 12 (adding a constant shifts all values equally, spread unchanged).
:::

:::answer
New mean = 78. Standard deviation remains 12.
:::

---

### What happens when you multiply every value by a constant

:::formula
If you multiply every value by k:
- Mean is multiplied by k
- Median is multiplied by k
- Standard deviation is multiplied by |k|
- Range is multiplied by |k|
:::

---

### Standard deviation — what it actually measures

Standard deviation measures spread: how far values typically fall from the mean. The SAT doesn't ask you to calculate SD — it asks you to compare sets or predict the effect of changes.

:::callout
Higher SD = more spread out = values are further from the mean on average.
Lower SD = tighter cluster = values are closer to the mean.
:::

:::example
**Question:** Data set A: {48, 49, 50, 51, 52}. Data set B: {10, 30, 50, 70, 90}. Both have mean 50. Which has larger standard deviation?

Set A values cluster tightly around 50 (max distance = 2).
Set B values spread widely (max distance = 40).

Set B has larger standard deviation.
:::

:::answer
Set B has larger standard deviation.
:::

---

### Outliers and their effect

:::example
**Question:** Data: {3, 5, 7, 8, 9, 100}. Removing the outlier 100 will have what effect?

**Mean:** Original mean = (3+5+7+8+9+100)/6 = 132/6 = 22. New mean = (3+5+7+8+9)/5 = 32/5 = 6.4. Mean drops dramatically.

**Median:** Original: middle values are 7 and 8, median = 7.5. New median = 7. Barely changes.

**SD:** Variance is dominated by the outlier. Removing it decreases SD sharply.
:::

:::answer
Removing the outlier decreases the mean substantially and decreases SD substantially. The median changes only slightly.
:::

---

### Percentiles and z-scores

The SAT occasionally tests these concepts.

:::formula
Percentile: the value below which a given percent of the data falls.
If a score is in the 80th percentile, 80% of scores are below it.

Z-score: how many standard deviations a value is from the mean.
z = (value − mean) / standard deviation
:::

:::example
**Question:** Test scores have mean 70 and SD 8. Priya's score is 86. How many standard deviations above the mean is her score?

z = (86 − 70) / 8 = 16/8 = 2

Priya's score is 2 standard deviations above the mean.
:::

:::answer
z = 2 (2 standard deviations above the mean)
:::

---

### Sampling — what the SAT tests

The SAT includes questions about what you can and cannot conclude from a study.

Key rules:
1. A **random sample** allows you to generalize to the population the sample was drawn from.
2. A **randomized experiment** (with random assignment to treatment) allows you to conclude causation.
3. An **observational study** can only establish association, not causation.

:::example
**Question:** A researcher surveys 500 randomly selected students from a university and finds 60% prefer online classes. Which conclusion is valid?

**Valid:** "It is likely that approximately 60% of students at this university prefer online classes."

**Not valid:** "Preferring online classes causes better academic performance" (causation not established).

**Not valid:** "60% of all university students worldwide prefer online classes" (sample is from one university only).
:::
