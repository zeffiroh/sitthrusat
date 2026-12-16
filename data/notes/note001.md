## Why students miss nonlinear function questions

Most students who score well on algebra questions still drop points on nonlinear functions. The algebra isn't the problem — the *framing* is.

Here is what actually goes wrong, and three things you can check before picking an answer.

---

### What counts as a nonlinear function on the SAT?

The SAT's Advanced Math domain tests these types of nonlinear functions:

- Quadratic: **y = ax² + bx + c**
- Exponential: **y = a · b^x**
- Polynomial: degree 3 or higher
- Radical: **y = √(ax + b)**
- Rational: **y = p(x) / q(x)**

:::callout
Nonlinear function questions make up roughly 9 of the 44 math questions across both modules. They almost always appear in the harder second half of Module 2.
:::

---

### The three framing traps

#### Trap 1: Confusing f(x+a) with f(x) + a

The SAT regularly asks about transformations using function notation. These are not the same:

- **f(x + 3)**: shift the graph left 3 units (input changes)
- **f(x) + 3**: shift the graph up 3 units (output changes)

:::example
**Question:** If f(x) = x² − 4 and g(x) = f(x − 2), what is g(5)?

**Step 1:** g(x) = f(x − 2) means substitute (x−2) wherever you see x in f.

**Step 2:** g(5) = f(5 − 2) = f(3)

**Step 3:** f(3) = 3² − 4 = 9 − 4 = 5
:::

:::answer
g(5) = 5
:::

---

#### Trap 2: Reading exponential growth vs. decay

:::formula
y = a · b^x

If b > 1: growth (function increases as x increases)
If 0 < b < 1: decay (function decreases as x increases)
a is the initial value when x = 0
:::

:::example
**Question:** A population of 400 bacteria doubles every hour. Which equation gives the population after t hours?

**Step 1:** Doubling means multiplying by 2. Base b = 2.

**Step 2:** Initial value (at t = 0) is 400.

**Step 3:** P = 400 · 2^t. At t = 3: P = 400 · 8 = 3,200.
:::

:::answer
P = 400 · 2^t
:::

---

#### Trap 3: Forgetting composition goes inside-out

Composition f(g(x)) means: first apply g, then apply f to that result.

:::example
**Question:** f(x) = 2x + 1 and g(x) = x². What is f(g(3))?

**Step 1:** Inner function first: g(3) = 3² = 9

**Step 2:** Apply f: f(9) = 2(9) + 1 = 19
:::

:::answer
f(g(3)) = 19
:::

:::warn
Common mistake: computing g(f(3)) instead of f(g(3)). Always work inside-out with composition notation.
:::

---

### Three checks before picking an answer

1. Is the question asking for f(x+a) or f(x) + a? Read the parentheses.
2. Is the base of the exponential greater or less than 1? That tells you growth vs. decay immediately.
3. Does the question say "the value of f at x = k" or "the value of x when f(x) = k"? These require completely different approaches.
