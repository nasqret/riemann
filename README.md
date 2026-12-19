# The Riemann hypothesis in Lean

[Open the website](https://nasqret.github.io/riemann/) · [What remains unverified for each checker](https://nasqret.github.io/riemann/kernels.html#status) · [Download both pages and the audit kit](https://nasqret.github.io/riemann/downloads/riemann.zip)

**Scope of the evidence.** MIT reports acceptance of the compact proof by six configurations of five implementations on two machines. This project checks the records and explains what they mean. It has not rerun that proof or established end-to-end correctness of any checker executable.

**Can a zero of the Riemann zeta function, other than a negative even integer, lie off the line with real part ½?** The Riemann hypothesis says no.

This is the statement to show a reader. Here $\zeta$ is the Riemann zeta function, and `re` takes the real coordinate of a complex number.

```lean
∀ s : ℂ,
  ζ s = 0 →
  (¬ ∃ n : Nat, s = -2 * (n + 1)) →
  s ≠ 1 →
  re s = 1 / 2
```

Read each arrow as a condition. Choose any complex number $s=a+bi$. If it is a zero, lies outside $-2,-4,-6,\ldots$, and is different from the pole $1$, then $a=1/2$.

For example, $s=-4$ is a zero. Taking $n=1$ gives $-2(n+1)=-4$, so the second condition fails. A zero at $3/4+10i$ would satisfy all three conditions and violate the conclusion. One such zero would disprove RH. The pole requires a separate exclusion because Lean functions have values at every input.

## Open the audit page

Open [I don't trust anyone](index.html) directly in a modern browser. It works offline. To use a local URL with the complete ZIP download, run the following in this folder with Python 3.11 or later.

```sh
python3 scripts/build.py
python3 serve.py 8765
```

Open [the local page](http://127.0.0.1:8765/). The server binds to loopback and serves only the manifest files, the manifest itself and the generated ZIP. The page loads no external scripts or fonts. Its links to original sources require a connection.

The plot is a numerical illustration. Drag to rotate it, use the left and right arrows or press Home to reset. Expand the details in the argument for the proofs. In the explorer, tap a token or tab into the code and use left and right arrows. Escape closes the explanation. The explanations are written for readers. The source text itself comes from the files. There is no live Lean server in the browser.

## Who checks the checkers?

The [status table](https://nasqret.github.io/riemann/kernels.html#status) describes the 4.35.0 tools in the November 2026 run. The [source review of 19 December 2026](https://nasqret.github.io/riemann/kernels.html#today) separately compares 4.37.1 and development revisions. Lean default and paranoid share the C++ kernel. No complete implementation proof was identified for either build or nanoda. Lean4lean has partial verification with outstanding assumptions. Con-leche proves conditional model existence for its checking function. Con-ron links translated Rust stages to that model under assumptions. No proof here connects the exact historical machine executions to those theorems.

To inspect the source review, read the [35 revision URLs and digests](evidence/kernel-sources.sha256). Python 3.11+ and curl are sufficient. The first command downloads those texts into .build/kernel-sources/ without executing them. The second rechecks the saved copies with no network. Both should report 35 matches.

    python3 scripts/check-sources.py
    python3 scripts/check-sources.py --offline

The [guided kernel audit](kernels.html) covers the exact statements, where the six configurations share code, the scope of the model proofs, offline file comparisons, reproduction routes and what still has to be trusted. Only an actual execution of the checker can provide a new proof verdict.

Start with these small checks. The first uses Python alone. It verifies the ten records, their relationship to the source files and the expected rejection of six deliberate mutations. The second runs stock Lean 4.33.1 on the small definition and isolated examples, including an explicit false assumption to show why the axiom audit matters.

    python3 scripts/audit.py --self-test
    ./checks/kernel.sh

See [published logs and pins](evidence/README.md) for what was downloaded and [the replay guide](kernels.html#replay) for prerequisites, comparison commands and expected results. File comparison in the browser runs locally with Web Crypto. The page makes no network requests for selected files. The [guide test](scripts/test-kernels.js) exercises chapter navigation, file rejection and layout.

## Can we eliminate trust altogether?

[Chapter 9](https://nasqret.github.io/riemann/kernels.html#self-verification) separates checking one proof, verifying a program against its rules and proving a theory consistent. [Loeb.lean](checks/Loeb.lean) checks Löb’s argument and its consistency corollary from explicit derivability rules and a diagonal lemma. See the [printed hypotheses and replay](evidence/loeb.txt). Both proofs have empty axiom reports. They require the structure supplied as an argument. This example does not establish those premises for Lean or prove RH.

Run from the repository root or extracted kit with the pinned Lean 4.33.1 toolchain.

    set -e
    mkdir -p .build/checks
    export LEAN_PATH="$PWD/.build"
    lean --version
    lean -o .build/checks/Loeb.olean checks/Loeb.lean
    leanchecker --fresh --verbose checks.Loeb

## Read the evidence in order

| Question | File | Scope |
| --- | --- | --- |
| What does Mathlib say? | [RiemannZeta.lean, lines 185–186](evidence/compact/RiemannZeta.lean#L185-L186) | Source at the compact project's pin |
| Where does the published proof enter? | [Main.lean, line 4](evidence/compact/Main.lean#L4) | Unmodified 13-line entry point. Its imports supply the proof. |
| What passed six kernel configurations? | [MIT record](https://math.mit.edu/~drew/shortgrh/) and [saved log](evidence/mit-compact.log) | Upstream compact project, including Mathlib RH, Lean 4.35.0 |
| Why does that speak about the ordinary series? | [FromSeries.lean](FromSeries.lean) | New 60-line proof file for the compact project. Build pending. Its continuation argument adapts [Carlos Toledo's checked version](https://carlostoledo.co/grh-lean/). |
| Why does the explicit Hasse expansion work? | [Mathematical proof](EQUIVALENCE.md) and [interactive explanation](index.html#proof) | Convergence, agreement on the original half-plane and uniqueness, proved mathematically |
| What did stock Lean check locally? | [Full output](evidence/local.txt) and [negative control](evidence/control.txt) | Lean 4.33.1. Includes a comparison under three analytic inputs. The binder test re-elaborates the compact Mathlib proposition in each local environment. It does not import proof terms from the other Lean version. |

The large reference expands the definition and the definitions it calls. Its size mostly reflects general mathematics that Lean must know for the expression to make sense. The [compact proof archive](evidence/compact/grh-compact.tar.gz) contains all 794 upstream source modules and build files. Its own dependencies, notably Mathlib, must be fetched separately. The two artifacts serve different purposes.

## Recheck the published evidence

See [sources, hashes and toolchain pins](evidence/README.md). Read [the replay script](scripts/replay.sh) and the target files before executing third-party code. The optional preparation commands fetch an exact commit and compare every project file with the bundled copy. Each creates its own folder under `.build`. Use a fresh Linux environment with a working sandbox for large runs. Preliminary builds and dependency resolution execute third-party code outside the judge sandbox. Use a disposable machine without credentials. Allow hours and ample disk and RAM. Check [MIT's resource observations](https://math.mit.edu/~drew/shortgrh/) before choosing a machine.

```sh
shasum -a 256 -c SHA256SUMS     # or sha256sum -c SHA256SUMS
./scripts/replay.sh published --prepare
./scripts/replay.sh reader --prepare
./scripts/replay.sh series --prepare
elan toolchain install leanprover/lean4:v4.35.0
./scripts/replay.sh published    # replay only upstream's five targets
./scripts/replay.sh series       # separate run for the new reader-facing statements
```

All three source preparation paths were exercised here. The optional exports-only run uses `./scripts/exports.sh`. The extra RH-only challenge uses `./scripts/replay.sh reader --from-source`. The `--from-source` flag skips the explicit cache download, so start with an empty build environment and verify the build log. The proof builds and six-kernel replays were not run here. In the extended run inspect [the challenge](checks/SeriesChallenge.lean), [the configuration](checks/series.json) and [the new solution](FromSeries.lean). The placeholders in the challenges specify what the comparator demands. The solutions do not import the challenges. Even successful acceptance of this extended solution would leave the independent Hasse series identification as a mathematical argument.

To check the interface after building, [the browser test](scripts/browser-test.js) can run as an expression in a browser automation session on the page. It exercises the examples, compares visible Lean tokens against embedded source text, tests keyboard interaction, rotates the plot and checks page width with all disclosures expanded. Refresh to restore the initial state.

## Verify the website bundle

GitHub Pages serves the static files at the root of this public repository. Both pages use relative links. The ZIP is generated from the same files, and contains its own manifest. The ZIP omits the archive itself, Git history and hosting metadata. For an exact snapshot, record the Git commit and the ZIP digest before rebuilding. Compression can differ across zlib versions.

    python3 scripts/check-site.py
    python3 scripts/build.py
    python3 scripts/check-site.py

The site check compares the manifest against both the local files and the downloadable archive, and checks links between the two pages. For a ZIP-only copy, build once before running the site check. The [main page test](scripts/browser-test.js) and [guide test](scripts/test-kernels.js) exercise the interactive views separately.

## What to share

**For a formal explanation**, [Explain.lean](Explain.lean) is a 22-line file. Its types, arithmetic, zeta function and real-part map are parameters. [Two proofs by reflexivity](checks/Instances.lean) check that filling them in reproduces the exact statement of each concrete version.

**For a single file defining all the symbols**, send [RiemannHypothesis.lean](RiemannHypothesis.lean). It is 145 lines and works with stock Lean. Start at the last two definitions. The file constructs complex numbers from rational Cauchy sequences and defines ζ by Hasse's series.

**For the proof that the two constructions agree**, read [Why the definitions are equivalent](EQUIVALENCE.md). The mathematical proof is complete. The [Lean comparison](checks/Equivalence.lean) takes the logarithm, exponential and Hasse series identities as explicit hypotheses. It checks the rest of the argument, including the [number systems and limits](checks/Comparison.lean). Neither proof assumes RH.

The [large reference file](reference/RiemannHypothesis.lean) is for checking the original Mathlib definition. You can read and run the short files without it.

## A smaller, purely arithmetic alternative

[Arithmetic.lean](Arithmetic.lean) states an equivalent criterion in 31 lines using finite sums of rational numbers. It has no unspecified parameters. It is useful if the goal is to demonstrate how short a complete statement can be. The complex formulation above explains the meaning of RH more directly.

Let $\sigma(n)$ be the sum of the positive divisors of $n$, and $h=H_n=\sum_{j=1}^n1/j$. By [Lagarias, Theorem 1.1](https://arxiv.org/pdf/math/0008177#page=1), RH is equivalent to

$$
\sigma(n)<h+e^h\log h\qquad(n\ge2).
$$

The omitted case $n=1$ is equality. For $n\ge2$, $h>1$. Replace $e^h$ and $\log h$ by their [exponential](https://dlmf.nist.gov/4.2.E19) and [logarithmic](https://dlmf.nist.gov/4.6.E2) partial sums

$$
E_k=\sum_{j=0}^k\frac{h^j}{j!},\qquad
L_k=\sum_{j=1}^k \frac{((h-1)/h)^j}{j}.
$$

Both increase to their respective limits. Hence the strict inequality holds exactly when **some finite** $k$ satisfies $\sigma(n)<h+E_kL_k$. This is precisely `Lagarias.RH`. For example, [Lean checks](checks/Arithmetic.lean) that $\sigma(6)=12$, $H_6=49/20$, and $k=5$ works whereas $k=4$ does not. The general equivalence uses Lagarias's published theorem, which is not formalized here.

## Reproduce the checks

Use Lean 4.33.1 from this directory. The repository pins that toolchain. No Mathlib installation or Lake project is needed.

```sh
lean RiemannHypothesis.lean   # just the standalone complex formulation
./check.sh                   # short files and examples
./check.sh --full            # also replay the reference and check the comparison
./checks/control.sh         # expect rejection of the changed conclusion
```

The full check generates a copy of the short file under the namespace `Hasse` in `.build/`, making its notation local. This lets both versions coexist. It compiles this copy before loading the reference. All generated files stay in `.build/`. The output prints the three hypotheses of `Comparison.equivalent` alongside the axiom report.
