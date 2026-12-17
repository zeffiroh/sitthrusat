---
title: Mean, median, spread and outliers
date: 2026-08-09
category: Data Analysis
tags: psda,statistics,data
summary: Mean, median, mode and range, how each changes when values are added, removed, shifted or scaled, what standard deviation measures, and how outliers affect each measure.
---
## What you will learn

- calculate mean, median, mode and range
- predict how the mean and median change when a value is added or removed
- say what adding a constant or multiplying by a constant does to centre and spread
- compare standard deviations from a picture, and judge the effect of an outlier

---

### 1. Four basic measures

:::formula
mean    = sum of values ÷ number of values
median  = middle value when sorted (average the two middle values if the count is even)
mode    = most frequent value
range   = largest − smallest
:::

:::example
**Question:** Find the mean and median of 10, 12, 13, 15, 16, 18, 20, 90.

**Step 1:** Sum = 194, count = 8, so mean = 194 ÷ 8 = 24.25.

**Step 2:** Already sorted; the two middle values are 15 and 16, so median = 15.5.
:::

:::answer
Mean 24.25, median 15.5
:::

:::figure mean-median-outlier.svg | The single value 90 pulls the mean up to about 24, far from most of the data. The median stays at 15.5.
:::

That picture is the main idea: **the mean is sensitive to outliers; the median is resistant.** When a data set is skewed or has an outlier, the median describes a typical value better.

:::check
Q: The value 90 is removed from the data set above. What happens to the mean and to the median?
A: The mean drops a lot, to 104 ÷ 7 ≈ 14.9. The median moves only slightly, to 15.
:::

---

### 2. Adding or removing one value

Work with the **sum**, not the mean.

:::example
**Question:** Five numbers have a mean of 20. One number is removed and the mean of the rest is 18. What was removed?

**Step 1:** Original sum = 5 × 20 = 100.

**Step 2:** New sum = 4 × 18 = 72.

**Step 3:** Removed value = 100 − 72 = 28.
:::

:::answer
28
:::

A quick check: adding a value above the mean raises the mean; adding one below lowers it; adding one equal to the mean leaves it unchanged.

:::check
Q: A class of 10 has a mean score of 70. A new student scores 92. What is the new mean?
A: 72. New sum = 700 + 92 = 792, and 792 ÷ 11 = 72.
:::

---

### 3. Shifting and scaling every value

:::formula
add k to every value      → mean and median + k,  spread unchanged
multiply every value by k → mean, median and spread all × k
:::

Adding 5 to every test score slides the whole data set right; the gaps between scores do not change, so the range and standard deviation stay the same.

:::check
Q: Every value in a data set is doubled. The original standard deviation was 4. What is the new one?
A: 8. Multiplying by 2 doubles every gap between values.
:::

---

### 4. Standard deviation

Standard deviation (SD) measures how far values typically are from the mean. You will not need to compute it, only compare.

:::figure sd-compare.svg | Two data sets with the same mean. The tall narrow one has a small SD; the wide one has a large SD.
:::

- Values bunched close to the mean: small SD.
- Values spread far from the mean: large SD.
- Removing an extreme value usually **decreases** the SD; adding a value equal to the mean also decreases it slightly.

:::check
Q: Set A is {48, 49, 50, 51, 52}. Set B is {30, 40, 50, 60, 70}. Which has the larger standard deviation?
A: Set B. Both have mean 50, but B's values are much farther from it.
:::

---

### Practice

:::check
Q: 1. What is the median of {3, 7, 8, 10, 15}?
A: 8, the third of five sorted values.
:::

:::check
Q: 2. Which measure is most affected by an extreme outlier: mean, median, mode, or interquartile range?
A: The mean.
:::

:::check
Q: 3. Scores 60, 70, 80, 90, 100 each get 5 bonus points. How does the mean change? How does the range change?
A: The mean rises by 5. The range stays 40.
:::

:::check
Q: 4. The mean of 4 numbers is 15. A fifth number makes the mean 17. What is it?
A: 25. 5 × 17 − 4 × 15 = 85 − 60.
:::

:::check
Q: 5. A data set has mean 40 and median 32. Is it more likely skewed right or left?
A: Skewed right. A few large values pull the mean above the median.
:::

---

### Summary

- Mean uses every value and is pulled by outliers; median is resistant.
- For added or removed values, work with sums: sum = mean × count.
- Adding a constant shifts centre only; multiplying scales centre and spread.
- Standard deviation is the typical distance from the mean: tight data, small SD.
