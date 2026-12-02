# Collatz Research & Visual Explorer

A first-principles exploration of the **Collatz Conjecture** starting from `1` and the `2^n` trunk—building interactive reverse-tree visualizers, an odd-only generative grammar, and an algebraic/measure-theoretic analysis of the dynamics.

## Core Ideas (Highlights)

1. **Odd-Only `$4c + 1$` Reverse Tree:**
   Every odd integer that reaches `1` belongs to a tree rooted at `1` where non-sink nodes ($p \not\equiv 0 \pmod 3$) sprout infinite odd stems via $c \mapsto 4c + 1$, while multiples of $3$ are **sinks** (dead ends with no odd preimages). The conjecture is equivalent to this tree covering all positive odd integers $\mathbb{O}^+$.

2. **The `$q$-Machine` (Base-2 $\leftrightarrow$ Base-3 Block-Exchange Operator):**
   Writing every odd $n \ne -1$ as $n = 2^a q - 1$ ($a = \nu_2(n+1) \ge 1$, $q$ odd) collapses $(a-1)$ climbing steps and the subsequent drop into a single step:
   $$E(2^a q - 1) = \frac{3^a q - 1}{2^b}, \qquad 2^{a_{k+1} + b_k}\, q_{k+1} = 3^{a_k}\, q_k + (2^{b_k} - 1).$$

3. **Cycle & Measure-Theoretic Results (Selected):**
   - **Peak-Valley Pairing Bound:** Sharpens the cycle gap upper bound to $(A+B)\ln 2 - A\ln 3 < \frac{4}{9}\frac{B}{n_{\min}}$ ($\approx 0.2600\, A / n_{\min}$), improving on the classical $\frac{A}{3n_{\min}}$ Syracuse bound by $22\%$.
   - **2-Adic & 3-Adic Structure:** $E$ preserves 2-adic Haar measure as an exact i.i.d. $\mathrm{Geom}(1/2) \times \mathrm{Geom}(1/2)$ process (giving exponential decay $\le 0.8641^N$ for stopping-time failure density), while acting as a strict 3-adic contraction IFS on $\mathbb{Z}_3$ with a skewed stationary measure.

*(See [RESEARCH_LOG.md](RESEARCH_LOG.md) for the full sequence of definitions, proofs, and numerical checks.)*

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
- **Documentation:**
  - [RESEARCH_LOG.md](RESEARCH_LOG.md) — Step-by-step research log and proofs.
  - [SPEC.md](SPEC.md) — Reference problem specification and literature framing.
