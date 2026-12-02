# Collatz Research & Visual Explorer

A first-principles exploration of the **Collatz Conjecture** starting from `1` and the `2^n` trunk—building interactive reverse-tree visualizers, an odd-only generative grammar, and an algebraic/measure-theoretic analysis of the dynamics.

## Core Ideas (Highlights)

1. **Odd-Only `$4c + 1$` Reverse Tree:**
   Every odd integer that reaches `1` belongs to a tree rooted at `1` where non-sink nodes ($p \not\equiv 0 \pmod 3$) sprout infinite odd stems via $c \mapsto 4c + 1$, while multiples of $3$ are **sinks** (dead ends with no odd preimages). The conjecture is equivalent to this tree covering all positive odd integers $\mathbb{O}^+$.

2. **The `$q$-Machine` (Base-2 $\leftrightarrow$ Base-3 Block-Exchange Operator):**
   Writing every odd $n \ne -1$ as $n = 2^a q - 1$ ($a = \nu_2(n+1) \ge 1$, $q$ odd) collapses $(a-1)$ climbing steps and the subsequent drop into a single step:
   $$E(2^a q - 1) = \frac{3^a q - 1}{2^b}, \qquad 2^{a_{k+1} + b_k}\, q_{k+1} = 3^{a_k}\, q_k + (2^{b_k} - 1).$$

3. **Cycle Bounds, No-Go Obstruction & 2-Adic / 3-Adic Structure:**
   - **Cycle Gap & Run-Collapse (Theorems 1–7):** Sharpens the positive cycle gap bound to $(A+B)\ln 2 - A\ln 3 < \frac{4}{9}\frac{B}{n_{\min}}$ ($\approx 0.2600\, A/n_{\min}$, beating $\frac{A}{3n_{\min}}$ by $22\%$) and shows the gap depends only on run switches and $b \ge 2$ events, not run lengths.
   - **Adélic Measures, $L^p$ Phase Transition & Decoupling (Theorems 8–14, 18–20):** $E$ preserves 2-adic Haar measure as an exact i.i.d. $\mathrm{Geom}(1/2) \times \mathrm{Geom}(1/2)$ process, while contracting $\mathbb{Z}_3$ ($\lambda_3 = -2\ln 3$) with nilpotent mixing to a singular stationary measure $\nu_3 \notin L^2(\mathbb{Z}_3)$ whose $p$-fold collision kernel equals the 2-adic block MGF $M(p-1)$ (critical at $p_c = 2$). All cycles and divergent orbits are unconditionally confined to the measure-zero 6-adic Cantor product $\mathcal{B}_2 \times \mathcal{A}_3$ ($\dim_H \le 2 H_2(\log_3 2) \approx 1.89992 < 2$).
   - **$\mathbb{Q}_2 \times \mathbb{Q}_3$ Cycle No-Go Obstruction (Theorem 21):** Every finite cycle signature $\sigma$ with $2^{A+B} > 3^A$ is realized by an actual positive primitive odd cycle of $3n + d_\sigma$ for some odd $d_\sigma \perp 6$—proving that no argument living purely inside $(\mathbb{Q}_2, \mathbb{Q}_3, \text{positivity}, \text{Cantor dimension})$ can rule out non-trivial cycles without invoking primes $p \ge 5$ dividing $2^{A+B} - 3^A$ or $d = 1$ Archimedean scale.
   - **$s$-Run $\mathbb{F}_p$-Cocycle Collapse & Arbitrary-$r$ Two-Run Bounds (Theorem 25):** Telescoping and summing by parts collapses any $r$-block, $s$-run cycle equation into an $s$-term $\mathbb{F}_p$-cocycle modulo $p^e \mid\mid (2^{A+B} - 3^A)$, breaking past the $r = 2.71$ barrier to yield unconditional exponential bounds for **all** two-run cycle families of arbitrary length $r = L_1 + L_2$ (e.g. $< 0.6531^A$ for $(1,1)^{r-1}(a^*, b^*)$ and $< 0.422^A$ for all $(1,1)^{L_1}(2,1)^{L_2}$, unconditionally eliminating $(1,1)^{L_1}(2,1)^1$).

4. **Single-Orbit Deterministic Divergence Bounds (Theorems 15, 22–24):**
   - **No Eventually-Periodic Divergence (Theorem 15.2):** Any divergent orbit in $\mathbb{Z}^+$ must have a strictly aperiodic block sequence.
   - **Symbolic-Complexity Barrier (Theorem 22.1 & Corollaries):** Every divergent Terras orbit satisfies $p_{\mathbf{x}}(L(T)) \ge T$, unconditionally ruling out Sturmian parity sequences, all low-complexity ($\limsup p_{\mathbf{x}}(V)/V < 1.70951$) divergence, and all linear-complexity subexponential divergence.
   - **Universal Dwell-Count & Superlinear Escape (Theorem 24.1 & Corollary 24.2):** Every divergent orbit in $\mathbb{Z}^+$ (and for all odd $3n + d$, $d > 0$) visits at most $N(X) \le K\, X^{\alpha} / \sqrt{\log X}$ integers $\le X$ ($\alpha = H_2(\log_3 2) \approx 0.94996$, with an absolute constant $K$ independent of $m_0$), forcing $\max_{0 \le t < T} m_t \ge c\, T^{1/\alpha} (\log T)^{1/(2\alpha)} \approx c\, T^{1.05268} (\log T)^{0.526}$.

*(See [RESEARCH_LOG.md](RESEARCH_LOG.md) for the full sequence of definitions, proofs, and numerical checks—currently covering Sections 1–28, Theorems 1–25.)*

---

## Independence & Attribution

All formulations, derivations, and theorems in [RESEARCH_LOG.md](RESEARCH_LOG.md) were **arrived at independently from first principles**—the research itself **does not refer to any external theorems or papers**.

A post-hoc literature check showed that several core results independently rediscovered here parallel established theorems in the Collatz literature, which are credited below:

- **Block-exchange / `$q$-machine` cycle grouping:** Parallel to **Steiner (1977)** ("circuits") and **Simons & de Weger (2003, 2005)** ("$m$-cycles").
- **Telescoping cycle product & continued-fraction bounds:** Parallel to **Crandall (1978)**, **Eliahou (1993)**, and **Simons & de Weger (2005)**.
- **2-adic Haar measure preservation & exponential stopping-time decay:** Parallel to **Terras (1976)**, **Everett (1977)**, **Lagarias (1985)**, and **Bernstein (1994)**.
- **Skewed 3-adic stationary distributions on $\mathbb{Z}/3^n\mathbb{Z}$:** Parallel to **Tao (2019, 2022)** (`Syrac(ℤ/3ⁿℤ)` framework, studied there for the single-step Syracuse map rather than the block operator $E$).
- **External data used directly:** The empirical verification floor $n < 2^{71}$ from **Bařina (2025)** (cited in [SPEC.md](SPEC.md)) is used in [push_bounds.py](push_bounds.py) to evaluate numerical lower bounds on hypothetical cycle lengths.

---

## Project Files

- **Interactive Visualizers (HTML/Canvas):**
  - [collatz_tree_explorer.html](collatz_tree_explorer.html) — Reverse Collatz tree from `1` with the `2^n` trunk, collapsed `0 mod 3` sinks, and hover tooltips.
  - [collatz_odd_tree.html](collatz_odd_tree.html) — Odd-only (`4c+1`) Syracuse tree with automatic zero-collision layout.
- **Python Labs & Verification:**
  - [odd_tree_counts.py](odd_tree_counts.py) — Exact modular-DP counter for odd dots (`1 mod 3`, `2 mod 3`, and `0 mod 3` sinks) by layer.
  - [block_exchange_lab.py](block_exchange_lab.py), [block_deep_probe.py](block_deep_probe.py) — Block-exchange traces, negative-cycle comparisons, and 2-block cycle searches.
  - [shadow_and_cycles_lab.py](shadow_and_cycles_lab.py), [harmonic_and_stopping_lab.py](harmonic_and_stopping_lab.py), [push_bounds.py](push_bounds.py) — Shadow escape, exact product identity, stopping-bit ratios, and continued-fraction lower bounds.
- **Formalization:**
  - [CollatzBlockTheorems.lean](CollatzBlockTheorems.lean) — Lean 4 formalization (`v4.36.0`, zero Mathlib dependencies) of the block-exchange, adélic, symbolic-complexity, dwell-count, and $s$-run cocycle theorems.
- **Documentation:**
  - [RESEARCH_LOG.md](RESEARCH_LOG.md) — Step-by-step research log and proofs (Sections 1–28).
  - [SPEC.md](SPEC.md) — Reference problem specification and literature framing.
