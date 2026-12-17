---
title: Samples, margin of error and valid conclusions
date: 2026-09-05
category: Data Analysis
tags: psda,statistics,inference
summary: When a sample result can be applied to a population, what a margin of error means, what makes it smaller, and when a study supports a cause-and-effect conclusion.
---
## What you will learn

- decide which population a sample's results can be applied to
- turn an estimate and margin of error into a range of plausible values
- say what makes a margin of error smaller
- decide whether a study supports a cause-and-effect conclusion

---

### 1. Who does the result describe?

A sample tells you about the population it was **randomly drawn from**, and no wider.

- A random sample of students at one school describes that school, not all students in the country.
- A sample of volunteers, or of people who chose to answer an online poll, is not random. Its results may be biased in either direction.

:::example
**Question:** A researcher randomly surveys 300 members of a city's gyms and finds 62% exercise daily. To which group can the 62% be generalised?

**Step 1:** The sample was random, so the result can be generalised.

**Step 2:** It was drawn only from gym members in that city.
:::

:::answer
Gym members in that city, not all residents of the city.
:::

:::check
Q: A website asks visitors to rate a new film, and 90% give it top marks. Is 90% a good estimate for all viewers?
A: No. People choose whether to respond, so the sample is not random and is likely biased toward strong opinions.
:::

---

### 2. Margin of error is a range

An estimate with a margin of error gives an interval of plausible values for the population.

:::figure margin-interval.svg | A sample estimate of 52% with a 3% margin of error: the true population value is plausibly anywhere from 49% to 55%.
:::

:::formula
plausible range = estimate − margin   to   estimate + margin
:::

Three statements you can and cannot make:

- **Can:** "The true percentage is plausibly between 49% and 55%."
- **Cannot:** "The true percentage is exactly 52%."
- **Cannot:** "The true percentage is definitely above 50%", because values from 49% to 50% are still plausible.

:::check
Q: A poll finds 44% support with a margin of error of 4%. Is it reasonable to conclude that fewer than half of all voters support the measure?
A: Yes. The plausible range is 40% to 48%, which lies entirely below 50%.
:::

---

### 3. What makes the margin of error smaller

A **larger random sample** gives a smaller margin of error. The effect is gradual: to halve the margin you need about four times as many people.

:::figure moe-sample-size.svg | Each step quadruples the sample size and halves the margin of error.
:::

Things that do **not** fix a margin of error: a bigger but non-random sample, or a sample from the wrong population. Size cannot cure bias.

:::check
Q: Survey A used 400 random people; survey B used 1,600 from the same population. Which has the smaller margin of error, and by roughly how much?
A: Survey B, about half of A's margin, because it has four times the sample size.
:::

---

### 4. Can we say "causes"?

A cause-and-effect conclusion needs a **randomised experiment**: the researcher randomly assigns subjects to a treatment group and a control group.

- **Observational study** (the researcher only records what people already do): can show an association, not causation.
- **Randomised experiment**: can show causation, for the kind of subjects in the study.

:::example
**Question:** 200 volunteers are randomly assigned to sleep 6 or 8 hours, then take a memory test. The 8-hour group scores higher. What can be concluded?

**Step 1:** Treatment was randomly assigned, so causation is supported.

**Step 2:** The subjects were volunteers, not a random sample of a population, so the result applies to people like these volunteers.
:::

:::answer
More sleep caused better memory scores for subjects like those in the study.
:::

:::check
Q: A survey finds that people who drink green tea report fewer colds. Can you conclude that green tea prevents colds?
A: No. It is observational: tea drinkers may differ in other ways, such as diet or exercise.
:::

---

### Practice

:::check
Q: 1. An estimate is 61% with a margin of error of 5%. What is the plausible range?
A: 56% to 66%.
:::

:::check
Q: 2. Which reduces the margin of error: a larger random sample, or a larger sample of volunteers?
A: A larger random sample. Volunteer samples may be biased however large they are.
:::

:::check
Q: 3. A study randomly assigns patients to a new drug or a placebo. Can it support "the drug causes improvement"?
A: Yes, because treatment was randomly assigned.
:::

:::check
Q: 4. Support is 47% ± 4%. Can you conclude support is below 50%?
A: No. The range 43% to 51% includes values above 50%.
:::

:::check
Q: 5. A random sample of 10th graders at one school is surveyed. To whom can the results be generalised?
A: 10th graders at that school.
:::

---

### Summary

- Generalise only to the population the random sample came from.
- Estimate ± margin of error gives the plausible range; avoid "exactly" and "definitely".
- Bigger random samples shrink the margin; four times the sample, half the margin.
- Only randomised experiments support cause-and-effect conclusions.
