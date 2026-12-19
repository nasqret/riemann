# Why the two definitions say the same thing

**Theorem.** Under the canonical identification of the two complex number
systems, the zeta functions in [the short file](RiemannHypothesis.lean) and
[the reference](reference/RiemannHypothesis.lean) agree at every $s\ne 1$.
Consequently their Riemann hypotheses are equivalent.

This is a mathematical proof. Lean checks the change of number systems, the
handling of limits, and the deduction of the equivalence from three series
identities. Sections 3 and 4 prove those identities on paper. This distinction
matters because a theorem with hypotheses can pass Lean's axiom check while
its hypotheses still need proofs.

## 1. What needs to agree?

Write $\zeta_H$ for the short definition and $\zeta_R$ for the reference.
The proposition rules out a particular kind of counterexample. Such a number
$s$ would satisfy all four conditions

$$
\zeta(s)=0,\qquad s\notin\{-2,-4,-6,\ldots\},\qquad
s\ne1,\qquad \Re(s)\ne\tfrac12.
$$

We only have to show that a counterexample for one definition would be a
counterexample for the other. In particular we may ignore both functions'
values at the pole. The short file explicitly assigns $\zeta_H(1)=0$.
This is one reason the hypothesis $s\ne1$ is important.

## 2. The numbers and the limits

A real number in the short file is an equivalence class of rational Cauchy
sequences. Map it to the reference real determined by the **same sequence**.
The short Cauchy test compares every pair of terms far enough along the
sequence. The reference test compares each sufficiently late term with one
fixed term of the tail. The first implies the second by fixing one index.
Conversely apply the second with $\varepsilon/2$ and use the triangle inequality.
Both constructions identify precisely the sequences whose difference tends
to zero. This proves that the map is well-defined and bijective.

The map preserves rational constants and arithmetic by the pointwise formulas
for representatives. For division by a nonzero real, representatives of the
denominator are eventually bounded away from zero. The initial terms do not
affect the limit. Extend the map to complex numbers by applying it to each
coordinate. Denote the resulting bijection by $J$.

The subtlety in the short file is the diagonal approximation in
`Real.limit`. If $x_n\to x$, the rational $q_n$ chosen by `Real.approx`
lies in a tail of a representative of $x_n$ with oscillation less than
$1/(n+1)$. Passing to the limit along that tail gives

$$
|q_n-x|\le |q_n-x_n|+|x_n-x|\le \frac1{n+1}+|x_n-x|\to0.
$$

Thus the diagonal sequence is Cauchy and represents $x$. In particular,
the fallback for divergent rational sequences is never used in a convergent
series. For complex numbers use this argument on the two coordinates.

**Matching the Lean hypotheses.** The predicate `RatConverges u x` uses a
representative $a_j\to x$ and requires $|u_i-a_j|<\varepsilon$ for all large
$i,j$. This follows from ordinary convergence by splitting the tolerance in
half. The predicate `Converges u x` treats $u_i$ as a real. For all large
$i,j$ it asks that for every representative $b_k\to u_i$, eventually
$|b_k-a_j|<\varepsilon$. Use a third of the tolerance for each of
$|b_k-u_i|,|u_i-x|,|x-a_j|$. The threshold for $k$ may depend on the
representative. These arguments justify using ordinary convergence in the
next two sections. [Comparison.lean](checks/Comparison.lean) proves that
these precise hypotheses suffice for the short file's limits.

## 3. The first two series

For $k\ge0$, put $t=k/(k+1)$. Integrating the geometric series on $[0,t]$,
where it converges uniformly, gives

$$
\sum_{j=1}^\infty \frac{t^j}{j}=-\log(1-t)=\log(k+1).
$$

This proves `LogSeries`, including $k=0$.
See [DLMF 4.6.2](https://dlmf.nist.gov/4.6.E2).

The exponential terms start at $1$ and obey $a_{j+1}=a_j z/(j+1)$.
Induction gives $a_j=z^j/j!$. The series converges locally uniformly by the
ratio test on each closed disk. Its sum $E$ satisfies $E'=E$ and $E(0)=1$
by termwise differentiation. Hence $E(z)e^{-z}$ is constant and $E(z)=e^z$.
This proves `ExpSeries`. See [DLMF 4.2.19](https://dlmf.nist.gov/4.2.E19).

Consequently the expression in the short file has the value
$\exp((1-s)\log(k+1))=(k+1)^{1-s}$. The logarithm has positive real
argument, so there is no choice of branch.

## 4. Why Hasse's series gives the reference zeta function

This is the input `HasseSeries`. One can cite
[Guillera and Sondow, Theorem 2.2, equation (23)](https://arxiv.org/pdf/math/0506319#page=5)
with $u=1$. Here is a derivation that also justifies the order of summation.

Put $Df(k)=f(k)-f(k+1)$ and $f_s(k)=(k+1)^{1-s}$. Induction using Pascal's identity gives

$$
D_n(s)=(D^n f_s)(0)
=\sum_{k=0}^n(-1)^k\binom nk(k+1)^{1-s},
\qquad F(s)=\sum_{n=0}^{\infty}\frac{D_n(s)}{n+1}.
$$

**Step A. Each difference has an integral representation.**
For $\Re s>1$ apply
[Euler's integral for the gamma function](https://dlmf.nist.gov/5.2.E1)
to each term of the finite sum. With $u(t)=1-e^{-t}$ the binomial theorem gives

$$
D_n(s)=\frac1{\Gamma(s-1)}
\int_0^\infty t^{s-2}e^{-t}u(t)^n\,dt.
$$

The integral is holomorphic for $\Re s>1-n$. Indeed $u(t)\le t$ near zero,
and the exponential controls the tail, uniformly on compact subsets.
Since [the reciprocal gamma function is entire](https://dlmf.nist.gov/5.2#i)
and $D_n$ is a finite sum of entire functions, the identity theorem extends the
formula to this larger half-plane.

**Step B. The outer series converges locally uniformly on the whole plane.**
On any nonempty compact set $K$ take $a\le\Re s\le b$ and choose
$N\ge0$ with $a+N>1$. Step A applies to every $n\ge N$. The reciprocal
gamma factor is bounded on $K$. Sum the absolute integral bounds for the
tail, using these two estimates.

* For $0<t\le1$, we have
  $\sum_{n\ge N} u(t)^n/(n+1)\le u(t)^N/(1-u(t))\le e t^N$.
  The resulting bound is a constant times $t^{a+N-2}$, integrable at zero.
* For $t\ge1$, the full sum is
  $-\log(1-u(t))/u(t)=t/u(t)\le t/(1-e^{-1})$.
  The bound is a constant times $t^{b-1}e^{-t}$, integrable at infinity.

Thus $\sum_{n\ge N}\sup_{s\in K}|D_n(s)|/(n+1)<\infty$. The finitely
many omitted terms are entire, so $F$ is entire.

**Step C. Identify the function in the half-plane of absolute convergence.**
For $\Re s>1$ the same bounds work from $N=0$. They justify interchanging
the integral and sum. Substitution of the full sum from Step B gives

$$
F(s)=\frac1{\Gamma(s-1)}
\int_0^\infty\frac{t^{s-1}}{e^t-1}\,dt
=\frac{\Gamma(s)}{\Gamma(s-1)}\sum_{m=1}^\infty m^{-s}
=(s-1)\sum_{m=1}^\infty m^{-s}.
$$

The second equality expands $1/(e^t-1)=\sum_{m\ge1}e^{-mt}$.
Absolute integrability follows from
$\Gamma(\Re s)\sum_{m\ge1}m^{-\Re s}<\infty$.
The last equality uses the [gamma recurrence](https://dlmf.nist.gov/5.5.E1).

**Step D. Continue to every point under consideration.**
The reference function is holomorphic away from $1$ and equals this Dirichlet
series for $\Re s>1$. These are the Mathlib results
[analyticOn_riemannZeta](https://leanprover-community.github.io/mathlib4_docs/Mathlib/NumberTheory/LSeries/RiemannZeta.html#analyticOn_riemannZeta)
and [zeta_eq_tsum_one_div_nat_add_one_cpow](https://leanprover-community.github.io/mathlib4_docs/Mathlib/NumberTheory/LSeries/RiemannZeta.html#zeta_eq_tsum_one_div_nat_add_one_cpow).
The reference export contains the definition from
[the pinned source](https://github.com/leanprover-community/mathlib4/blob/0df444a360eaa60ab8c11dca51a86af692955474/Mathlib/NumberTheory/LSeries/RiemannZeta.lean).
The export does not include those two subsequent theorems.

Both $F(s)/(s-1)$ and $\zeta_R(s)$ are holomorphic on the connected domain
$\mathbb C\setminus\{1\}$. By Step C they agree on the nonempty open
half-plane $\Re s>1$. The identity theorem proves that they agree everywhere
on that domain. In particular, we have proved convergence of the series in
the order the code uses and identified its sum, as required by `HasseSeries`.

## 5. Transfer the statement

Combining the three series results with the arithmetic and limit maps gives

$$
J(\zeta_H(s))=\zeta_R(Js) \quad (s\ne1).
$$

The bijection $J$ preserves zero, the pole, each $-2(n+1)$, and the condition
$\Re s=1/2$. Therefore it sends every counterexample in Section 1 to a
counterexample in the reference system, and its inverse does the same in
the other direction. This proves the theorem. No assertion about whether
a counterexample exists has been used.

## What the proof checker verifies

[Instances.lean](checks/Instances.lean) checks separately, by reflexivity,
that the short teaching statement specializes to each definition.
[Equivalence.lean](checks/Equivalence.lean) additionally proves

```lean
theorem equivalent (hl : LogSeries) (he : ExpSeries) (hs : HasseSeries) :
    Hasse.RiemannHypothesis ↔ RiemannHypothesis
```

All three hypotheses are expressed using the reference numbers and functions.
They contain no mention of RH. They are explicit arguments, so they do
not appear in the output of `#print axioms`. To obtain an unconditional
Lean proof one must still formalize Sections 3 and 4 in these predicates.
