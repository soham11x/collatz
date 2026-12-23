# Arithmetic Tensor Geometry (ATG) — Technical Reference & Collatz Application Guide

> **Purpose:** Permanent working reference on **Arithmetic Tensor Geometry (ATG)** (late 2026) and how its core machinery—Euclidean tensor pricing, the Two-Error Theorem, Witt-coordinate multi-graded polynomials, and characteristic-$0$/characteristic-$p$ decoders—maps onto our Collatz `$q$-machine` research in [RESEARCH_LOG.md](RESEARCH_LOG.md).

---

## 1. Origin, Scope & Epistemic Status

**Arithmetic Tensor Geometry (ATG)** is a mathematical framework released publicly in late 2026 via preprints and Lean 4 formalizations in OpenAI's mathematics repository (`openai/math`, notably `preprints/Arithmetic-tensor-geometry-December-11-2026/` and Lean documentation families `379.md` and `382.md`), alongside concurrent AI-assisted mathematical workflows across the ecosystem (including Anthropic's Claude-assisted verification and number-theory tooling).

ATG synthesizes three historically separate fields:
1. **Multilinear Algebra & Complexity Theory** (Strassen's asymptotic spectrum of tensors, tensor flattenings, cut rank, matrix multiplication complexity).
2. **Integral & Convex Euclidean Geometry** (Crofton's formula, mean width, convex-hull half-perimeter).
3. **Arithmetic & Diophantine Geometry** (adelic height theory, $p$-typical Witt vectors, characteristic-$0$ vs. characteristic-$p$ comparisons).

**Major conjectures targeted via ATG preprints / Lean formalizations:**
- The **$abc$ conjecture** (explicit bounds and number-field extensions)
- The **Riemann Hypothesis / Extended Riemann Hypothesis (ERH)**
- **Schanuel's conjecture** (and $p$-adic analogues, odd zeta values, periods)
- **Birch and Swinnerton-Dyer**, **Vojta**, **Leopoldt**, **Mumford–Tate**, and **effective Zilber–Pink** conjectures

> **Epistemic Note:** Because the ATG preprints and multi-million-line Lean formalizations are recent (December 2026) and actively undergoing independent human verification and scrutiny, any result in our Collatz work that invokes an ATG theorem (such as effective $abc$) is explicitly marked as **conditional on ATG**, while results proved using ATG-inspired constructions directly (or classical Baker bounds) are marked **unconditional**.

---

## 2. Pillar I — Euclidean Tensor Geometry (`379.md`)

### 2.1 Tensors Placed at Spatial Sites
View an order-$k$ tensor $T \in V_1 \otimes V_2 \otimes \dots \otimes V_k$ as an information network whose legs (indices) are placed at distinct spatial points (sites) $\Omega = \{s_1, \dots, s_k\} \subset \mathbb{R}^d$ (typically the plane $\mathbb{R}^2$).

- A **shared index** taking $q$ values across a subset of sites $S \subseteq \Omega$ is modeled as a physical "wire" connecting the points of $S$.
- **Local linear maps** (tensor restrictions $T \mapsto (A_1 \otimes \dots \otimes A_k) T$) act independently at each site and **cannot increase** the geometric cost of $T$.

### 2.2 Flattenings, Cut Rank & Crofton's Formula
Any hyperplane (or line in $\mathbb{R}^2$) $H$ not passing through $\Omega$ partitions $\Omega$ into two disjoint subsets $(S_H^+, S_H^-)$, inducing a **flattening** of $T$ into a matrix $T_H$ whose rank $\mathrm{rk}(T_H)$ is the **cut rank** across $H$.

By **Crofton's formula** from integral geometry, averaging $\log_2 \mathrm{rk}(T_H)$ over all random lines $H$ in $\mathbb{R}^2$ measures how many lines separate the sites sharing an index—which equals the **mean width** of the convex hull $\mathrm{conv}(S)$:
$$\text{Geometric Cost}(S,\; q) \;=\; \underbrace{\frac{1}{2}\,\mathrm{Perim}\bigl(\mathrm{conv}(S)\bigr)}_{\text{normalized mean width in }\mathbb{R}^2} \cdot \log_2 q.$$

- **2 sites ($|S| = 2$):** $\mathrm{conv}(S)$ is a line segment; half-perimeter = Euclidean distance $\|s_1 - s_2\|$.
- **3 sites on a unit equilateral triangle:** half-perimeter = $\frac{3}{2}$, so sharing a $q$-state index across all 3 vertices costs $\frac{3}{2} \log_2 q$.

### 2.3 Axioms of the Tensor Pricing Functional ($\mathrm{Price}_\Omega$)
Raw cut-rank averages fail subadditivity under direct sums, so ATG passes to a Strassen-style **asymptotic spectral functional** $\mathrm{Price}_\Omega(T) \in \mathbb{R}_{\ge 0}$ satisfying:
1. **Additivity on tensor products:** $\mathrm{Price}_\Omega(T_1 \otimes T_2) = \mathrm{Price}_\Omega(T_1) + \mathrm{Price}_\Omega(T_2)$.
2. **Subadditivity on direct sums:** $\mathrm{Price}_\Omega(T_1 \oplus T_2) \le \max/\text{sum bound}$ controlling asymptotic tensor powers $T^{\otimes N}$.
3. **Monotonicity under local linear maps (restriction):** If $T' \le T$ via local linear maps, then $\mathrm{Price}_\Omega(T') \le \mathrm{Price}_\Omega(T)$.
4. **Geometric normalization:** On unit shared-index tensors supported on $S \subseteq \Omega$, $\mathrm{Price}_\Omega$ recovers the convex-hull mean width $\frac{1}{2}\mathrm{Perim}(\mathrm{conv}(S)) \log_2 q$.

---

## 3. Pillar II — The Two-Error Theorem (Adelic Rigidity)

The central bridge from Euclidean geometry to number theory is ATG's **Two-Error Theorem**. It asks:

> *Can a low-cost tensor reproduce a high-cost shared index if we allow **two simultaneous errors**:*
> 1. **Archimedean (continuous) error:** a small perturbation in relative Euclidean norm ($\varepsilon \to 0$), **and**
> 2. **Non-Archimedean (arithmetic) error:** a discrete perturbation whose entries are divisible by a large prime power (e.g., $2^q$ or $p^q$)?

**The Two-Error Theorem** proves that **no**: even when continuous Euclidean rounding errors and large $p$-adic divisibility errors work together, they **cannot bypass** the asymptotic geometric cost lower bound.

Structurally, this forces rigidity whenever an arithmetic object simultaneously approximates a low-rank structure across **both** Archimedean ($\mathbb{R}/\mathbb{C}$) and non-Archimedean ($\mathbb{Q}_p$) places—matching local norms $\|\cdot\|_v$ across all places $v$ of a number field $K$.

---

## 4. Pillar III — Witt Coordinates, Multi-Graded Polynomials & Char-$0$ / Char-$p$ Decoders (`382.md`)

ATG's proof architecture for Diophantine conjectures (paradigmatically the **$abc$ conjecture** for coprime $a + b = c$) operates in five phases:

1. **Witt-Coordinate Encoding:** Lift integer arithmetic into **$p$-typical Witt vectors** to track carries and prime-power divisibility algebraically across characteristics. Construct an auxiliary polynomial with **multi-directional grading** along the three directions $X$, $Y$, and $X + Y$ (a characteristic-$0$ / Witt analogue of Mason–Stothers for polynomials).
2. **Tensor Amplification (Hidden-Position Probe):** Suppose an exceptional triple $(a, b, c)$ violates the desired radical bound ($c \gg \mathrm{rad}(abc)^{1+\varepsilon}$). By forming high tensor powers, the excessive prime multiplicities of $a, b, c$ are encoded as a **hidden position** inside a tensor product.
3. **Characteristic-$0$ Cost Control:** In characteristic $0$ (Archimedean/global side), tracking the tensor encoding incurs a **strictly bounded geometric cost** under the additive, monotone pricing functional $\mathrm{Price}_\Omega$.
4. **Characteristic-$p$ Decoder Profit:** In characteristic $p$ (modular side), an explicit algebraic **decoder** detects the hidden index position using the high prime-power vanishing, extracting a **logarithmic information profit**.
5. **Adelic Contradiction:** Combining the characteristic-$0$ cost ceiling with the characteristic-$p$ decoder profit via the Two-Error / Adelic Comparison Theorem violates the fundamental geometric lower bound of $\mathrm{Price}_\Omega$—forcing a contradiction for all triples above an explicit threshold.

---

## 5. Direct Translation Map to Our Collatz `$q$-Machine`

Comparing ATG's machinery against our Collatz research in [RESEARCH_LOG.md](RESEARCH_LOG.md) (§1–§28) reveals a remarkably sharp alignment—both where ATG gives **immediate breakthroughs** and where Collatz presents a **new structural challenge beyond 3-term `abc`**:

| Collatz `$q$-Machine` Structure (`RESEARCH_LOG.md`) | ATG Counterpart | Concrete Consequence |
| :--- | :--- | :--- |
| **3 active places $\mathbb{R} \times \mathbb{Q}_2 \times \mathbb{Q}_3$** with $\lambda_\infty + \lambda_2 + \lambda_3 = 0$ (Thm 10) | **3-site Euclidean triangle** $\Omega = \{v_\infty, v_2, v_3\}$ (half-perimeter $= 3/2$) | Exact geometric stage for coupling Archimedean size, 2-adic cylinders, and 3-adic pinning |
| **Two-run & 1-defect cycles** ($3^A + D = 2^{A+B}$ with $D / 2^{A+B} < \theta^A$, Thm 25.2) | **3-term $abc$ triple** $(3^A,\; D,\; 2^{A+B})$ with $\mathrm{rad} \le 6D$ | $(1,1)^{L_1}(2,1)^{L_2}$ forces $q_{abc} \ge 4.65$; $(1,1)^{r-1}(a^*,b^*)$ forces $q_{abc} \ge 1.634$ — **finitely bounded** (by ATG $abc$ *and* unconditionally by Baker) |
| **General $r$-block cycles** ($0 < D/2^{A+B} < \frac{4B}{9 n_{\min}}$, Thm 6) | **ATG effective $abc$** on $3^A + D = 2^{A+B}$ ($D \gg_\varepsilon 2^{(1-\varepsilon)(A+B)}$) | **Kills ALL general $s \ge 3$ cycles with $\log_2 n_{\min} \ge \varepsilon (A+B)$** (all exponential-height cycles, for arbitrary $r$ and $s$!) |
| **Subexponential-height $s \ge 3$ cycles** ($\log_2 n_{\min} = o(A)$, $r \sim 10^{11}$) | **Gap beyond 3-term $abc$:** $\mathrm{rad}(3^A D 2^{A+B}) \approx 2^{(1-o(1))(A+B)}$ ($q_{abc} \to 1$) | Requires an **$s$-site / ring Witt-tensor** encoding the multi-term sum $R_0(\sigma) = \sum_{j=1}^s \beta_j(\phi_j - \phi_{j+1})$, not just the 3-term relation $3^A + D = 2^{A+B}$ |
| **Exponential divergence** $2^{A_N+B_N}(n_N+1) = \kappa(n_0) 3^{A_N} - 2^{A_N+B_N} S_\infty(n_N)$ (Prop 15.1) | **ATG Two-Error Approximation** ($2^{A_N+B_N+a_N}$ divisibility error + vanishing relative Euclidean error $S_\infty(n_N)/(n_N+1) \to 0$) | Directly reframes exponential divergence as a Two-Error rigidity problem on the rank-1 sequence $\kappa(n_0) 3^{A_N}$ |

---

## 6. Key Takeaway for Next Steps

1. **Immediate Win on Cycles:** ATG's $abc$ bound immediately kills **every** positive cycle of arbitrary run count $s \ge 3$ whose minimum element grows exponentially with cycle length ($\log_2 n_{\min} \ge \varepsilon(A+B)$), and reduces **every** Theorem 25.2 two-run / one-defect family to finitely many $(L_1, L_2)$ (which also follows unconditionally via Baker).
2. **Where New ATG Machinery Is Needed for Collatz:**
   - **Cycles ($s \ge 3$, $\log_2 n_{\min} = o(A)$):** Extend ATG's 3-site triangle decoder ($X + Y = Z$) to an **$s$-site cyclic Witt-tensor** directly encoding $D \mid \sum_{j=1}^s \beta_j(\phi_j - \phi_{j+1})$.
   - **Divergence:** Apply the **Two-Error Theorem** directly to the sequence of Hankel/Vandermonde tensors formed from $2^{A_N + B_N + a_N} q_N \approx \kappa(n_0) 3^{A_N}$ to force a geometric cost contradiction on $\kappa(n_0)$!
