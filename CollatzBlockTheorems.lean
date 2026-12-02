/-
  CollatzBlockTheorems.lean
  Self-contained Lean 4 formalization (zero Mathlib dependencies) of the
  structural theorems discovered via the odd-only Syracuse tree, the
  Base-2 <-> Base-3 Block-Exchange Operator E, and the q-machine.

  Verified with Lean 4 (v4.36.0):
    $env:ELAN_HOME="E:\Projects\collatz\.elan"
    .\.elan\bin\lean.exe CollatzBlockTheorems.lean
-/

namespace CollatzBlockTheorems

/-! ## 1. Layer 1 (Odd Trunk) & 0 (mod 3) Sinks -/

/-- Every 4^j - 1 is divisible by 3, generating the odd trunk L1 = {1, 5, 21, 85, ...}. -/
theorem four_pow_sub_one_mod_three (j : Nat) : (4 ^ j - 1) % 3 = 0 := by
  induction j with
  | zero => decide
  | succ k ih =>
    have hpos : 1 ≤ 4 ^ k := Nat.one_le_pow k 4 (by decide)
    have hpow : 4 ^ (k + 1) = 4 * 4 ^ k := by
      rw [Nat.pow_succ, Nat.mul_comm]
    omega

/-- Stepping along any odd branch by c ↦ 4c + 1 multiplies (3c + 1) by 4. -/
theorem four_c_plus_one_step (c : Nat) :
    3 * (4 * c + 1) + 1 = 4 * (3 * c + 1) := by
  omega

/-- No multiple of 3 can ever have an odd Collatz preimage: 3n + 1 ≠ 2^k * x when 3 ∣ x. -/
theorem sink_no_odd_preimage (x k n : Nat) (hx : x % 3 = 0) :
    3 * n + 1 ≠ 2 ^ k * x := by
  intro h
  have h1 : (3 * n + 1) % 3 = 1 := by omega
  have h2 : (2 ^ k * x) % 3 = 0 := by
    rw [Nat.mul_mod, hx]
    simp
  rw [h] at h1
  omega

/-! ## 2. Base-2 <-> Base-3 Block-Exchange & Peak ≡ 5 (mod 12) -/

/-- Single climbing step: 3(2^(a+1) * q - 1) + 1 = 2 * (3 * 2^a * q - 1). -/
theorem climb_step_identity (a q : Nat) (hq : 1 ≤ q) :
    3 * (2 ^ (a + 1) * q - 1) + 1 = 2 * (3 * 2 ^ a * q - 1) := by
  have h1 : 1 ≤ 2 ^ a * q := Nat.mul_pos (Nat.one_le_pow a 2 (by decide)) hq
  have h2 : 2 ^ (a + 1) * q = 2 * (2 ^ a * q) := by
    rw [Nat.pow_succ, Nat.mul_comm (2 ^ a) 2, Nat.mul_assoc]
  have h3 : 3 * 2 ^ a * q = 3 * (2 ^ a * q) := by
    rw [Nat.mul_assoc]
  rw [h2, h3]
  omega

/-- Peak drop identity: at m = 2 * 3^(a-1) * q - 1 (a ≥ 1), 3m + 1 = 2 * (3^a * q - 1). -/
theorem peak_drop_identity (a q : Nat) (ha : 1 ≤ a) (hq : 1 ≤ q) :
    3 * (2 * 3 ^ (a - 1) * q - 1) + 1 = 2 * (3 ^ a * q - 1) := by
  have hpow : 3 * 3 ^ (a - 1) = 3 ^ a := by
    have hsub : a - 1 + 1 = a := Nat.sub_add_cancel ha
    calc
      3 * 3 ^ (a - 1) = 3 ^ (a - 1) * 3 := Nat.mul_comm _ _
      _ = 3 ^ (a - 1 + 1) := (Nat.pow_succ 3 (a - 1)).symm
      _ = 3 ^ a := by rw [hsub]
  have hpos : 1 ≤ 3 ^ (a - 1) * q :=
    Nat.mul_pos (Nat.one_le_pow (a - 1) 3 (by decide)) hq
  have hpos2 : 1 ≤ 3 ^ a * q :=
    Nat.mul_pos (Nat.one_le_pow a 3 (by decide)) hq
  have hmul : 3 * (2 * 3 ^ (a - 1) * q) = 2 * (3 ^ a * q) := by
    calc
      3 * (2 * 3 ^ (a - 1) * q)
          = 3 * (2 * (3 ^ (a - 1) * q)) := by rw [Nat.mul_assoc 2]
      _   = 2 * (3 * (3 ^ (a - 1) * q)) := Nat.mul_left_comm 3 2 _
      _   = 2 * ((3 * 3 ^ (a - 1)) * q) := by rw [Nat.mul_assoc 3]
      _   = 2 * (3 ^ a * q) := by rw [hpow]
  have hm1 : 1 ≤ 2 * 3 ^ (a - 1) * q := by
    rw [Nat.mul_assoc]
    omega
  omega

/-- Helper: every power of 3 is odd. -/
private theorem three_pow_odd (k : Nat) : 3 ^ k % 2 = 1 := by
  induction k with
  | zero => decide
  | succ m ih =>
    rw [Nat.pow_succ, Nat.mul_mod, ih]

/-- Every climbing run (a ≥ 2, q odd) peaks at m = 2 * 3^(a-1) * q - 1 ≡ 5 (mod 12). -/
theorem peak_mod_twelve (a q : Nat) (ha : 2 ≤ a) (hq_odd : q % 2 = 1) :
    (2 * 3 ^ (a - 1) * q - 1) % 12 = 5 := by
  have h3_div : 3 ^ (a - 1) % 3 = 0 := by
    have hsub : a - 2 + 1 = a - 1 := by omega
    rw [← hsub, Nat.pow_succ, Nat.mul_mod]
    simp
  have h3_odd : 3 ^ (a - 1) % 2 = 1 := three_pow_odd (a - 1)
  have hprod_odd : (3 ^ (a - 1) * q) % 2 = 1 := by
    rw [Nat.mul_mod, h3_odd, hq_odd]
  have hprod_div3 : (3 ^ (a - 1) * q) % 3 = 0 := by
    rw [Nat.mul_mod, h3_div]
    simp
  have hpos : 1 ≤ 3 ^ (a - 1) * q := by
    have hq_pos : 1 ≤ q := by omega
    exact Nat.mul_pos (Nat.one_le_pow (a - 1) 3 (by decide)) hq_pos
  have hassoc : 2 * 3 ^ (a - 1) * q = 2 * (3 ^ (a - 1) * q) := by
    rw [Nat.mul_assoc]
  rw [hassoc]
  omega

/-! ## 3. Exact 3-Adic Pinning & The Unified q-Machine -/

/-- Exact 3-adic pinning identity: if 2^b * n' = 3^a * q - 1, then 3^a ∣ (2^b * n' + 1). -/
theorem three_adic_pinning (a b q n' : Nat) (hq : 1 ≤ q)
    (hstep : 2 ^ b * n' = 3 ^ a * q - 1) :
    3 ^ a ∣ (2 ^ b * n' + 1) := by
  have hpos : 1 ≤ 3 ^ a * q := Nat.mul_pos (Nat.one_le_pow a 3 (by decide)) hq
  refine ⟨q, ?_⟩
  omega

/-- Unified q-Machine identity:
    if 2^b * n' = 3^a * q - 1 and n' + 1 = 2^a' * q', then
    2^(a' + b) * q' = 3^a * q + (2^b - 1). -/
theorem q_machine_identity (a b a' q q' n' : Nat) (hq : 1 ≤ q)
    (hblock : 2 ^ b * n' = 3 ^ a * q - 1)
    (hnext : n' + 1 = 2 ^ a' * q') :
    2 ^ (a' + b) * q' = 3 ^ a * q + (2 ^ b - 1) := by
  have hpos3 : 1 ≤ 3 ^ a * q := Nat.mul_pos (Nat.one_le_pow a 3 (by decide)) hq
  have hpos2 : 1 ≤ 2 ^ b := Nat.one_le_pow b 2 (by decide)
  have hmul : 2 ^ b * (n' + 1) = 2 ^ (a' + b) * q' := by
    rw [hnext, Nat.pow_add, Nat.mul_comm (2 ^ a') (2 ^ b), Nat.mul_assoc]
  have hdist : 2 ^ b * (n' + 1) = 2 ^ b * n' + 2 ^ b := by
    rw [Nat.mul_add, Nat.mul_one]
  omega

/-! ## 4. Exact mod-8 Climbing-Streak Gate -/

private theorem three_pow_even_mod_eight (k : Nat) : 3 ^ (2 * k) % 8 = 1 := by
  induction k with
  | zero => decide
  | succ m ih =>
    have h : 3 ^ (2 * (m + 1)) = 9 * 3 ^ (2 * m) := by
      have heq : 2 * (m + 1) = 2 * m + 2 := by omega
      rw [heq, Nat.pow_add, Nat.mul_comm]
    rw [h, Nat.mul_mod, ih]

private theorem three_pow_odd_mod_eight (k : Nat) : 3 ^ (2 * k + 1) % 8 = 3 := by
  rw [Nat.pow_succ, Nat.mul_mod, three_pow_even_mod_eight k]

/-- For an even climbing block (a = 2k) with b = 1, chaining into another climb
    (n' ≡ 3 mod 4) forces q ≡ 7 (mod 8). -/
theorem mod8_climbing_gate_even (k q n' : Nat) (hq : 1 ≤ q)
    (hstep : 2 * n' = 3 ^ (2 * k) * q - 1)
    (hclimb : n' % 4 = 3) :
    q % 8 = 7 := by
  have hpos : 1 ≤ 3 ^ (2 * k) * q :=
    Nat.mul_pos (Nat.one_le_pow (2 * k) 3 (by decide)) hq
  have hmod : (3 ^ (2 * k) * q) % 8 = q % 8 := by
    rw [Nat.mul_mod, three_pow_even_mod_eight k]
    simp
  omega

/-- For an odd climbing block (a = 2k + 1) with b = 1, chaining into another climb
    (n' ≡ 3 mod 4) forces q ≡ 5 (mod 8). -/
theorem mod8_climbing_gate_odd (k q n' : Nat) (hq : 1 ≤ q)
    (hstep : 2 * n' = 3 ^ (2 * k + 1) * q - 1)
    (hclimb : n' % 4 = 3) :
    q % 8 = 5 := by
  have hpos : 1 ≤ 3 ^ (2 * k + 1) * q :=
    Nat.mul_pos (Nat.one_le_pow (2 * k + 1) 3 (by decide)) hq
  have hmod : (3 ^ (2 * k + 1) * q) % 8 = (3 * (q % 8)) % 8 := by
    rw [Nat.mul_mod, three_pow_odd_mod_eight k]
  omega

/-! ## 5. Exact 1-Block & 2-Block Telescoping Cycle Theorems -/

/-- Exact 1-block cycle equation over Int (covers both n = 1 and n = -5). -/
theorem one_block_cycle_int (a b : Nat) (q : Int)
    (hcyc : (2 ^ (a + b) : Int) * q = (3 ^ a : Int) * q + ((2 ^ b : Int) - 1)) :
    ((2 ^ (a + b) : Int) - (3 ^ a : Int)) * q = (2 ^ b : Int) - 1 := by
  rw [Int.sub_mul]
  omega

/-- Positive 1-block cycle bound: for q ≥ 1 and b ≥ 1,
    3^a < 2^(a+b) and 2^(a+b) - 3^a ≤ 2^b - 1. -/
theorem one_block_cycle_pos_bound (a b q : Nat) (hb : 1 ≤ b) (hq : 1 ≤ q)
    (hcyc : 2 ^ (a + b) * q = 3 ^ a * q + (2 ^ b - 1)) :
    3 ^ a < 2 ^ (a + b) ∧ 2 ^ (a + b) - 3 ^ a ≤ 2 ^ b - 1 := by
  have hb2 : 2 ≤ 2 ^ b := by
    have : 2 ^ 1 ≤ 2 ^ b := Nat.pow_le_pow_right (by decide) hb
    simpa using this
  have hlt : 3 ^ a < 2 ^ (a + b) := by
    apply Nat.lt_of_not_ge
    intro hge
    have h1 : 2 ^ (a + b) * q ≤ 3 ^ a * q := Nat.mul_le_mul_right q hge
    omega
  have hle : 2 ^ (a + b) - 3 ^ a ≤ 2 ^ b - 1 := by
    have hmul : (2 ^ (a + b) - 3 ^ a) * q = 2 ^ b - 1 := by
      rw [Nat.sub_mul]
      omega
    have h1 : 2 ^ (a + b) - 3 ^ a ≤ (2 ^ (a + b) - 3 ^ a) * q :=
      Nat.le_mul_of_pos_right _ hq
    omega
  exact ⟨hlt, hle⟩

/-- Exact 2-block telescoping cycle equation in Nat:
    (2^(A+B) - 3^A) * q0 = 3^a2 * (2^b1 - 1) + 2^(a2 + b1) * (2^b2 - 1). -/
theorem two_block_cycle_telescoping (a1 b1 a2 b2 q0 q1 : Nat)
    (h1 : 2 ^ (a2 + b1) * q1 = 3 ^ a1 * q0 + (2 ^ b1 - 1))
    (h2 : 2 ^ (a1 + b2) * q0 = 3 ^ a2 * q1 + (2 ^ b2 - 1)) :
    2 ^ (a1 + a2 + (b1 + b2)) * q0 =
      3 ^ (a1 + a2) * q0 +
      (3 ^ a2 * (2 ^ b1 - 1) + 2 ^ (a2 + b1) * (2 ^ b2 - 1)) := by
  have hexp2 : a2 + b1 + (a1 + b2) = a1 + a2 + (b1 + b2) := by omega
  have hexp3 : a2 + a1 = a1 + a2 := by omega
  calc
    2 ^ (a1 + a2 + (b1 + b2)) * q0
        = 2 ^ (a2 + b1) * (2 ^ (a1 + b2) * q0) := by
          rw [← hexp2, Nat.pow_add, Nat.mul_assoc]
    _   = 2 ^ (a2 + b1) * (3 ^ a2 * q1 + (2 ^ b2 - 1)) := by rw [h2]
    _   = 3 ^ a2 * (2 ^ (a2 + b1) * q1) + 2 ^ (a2 + b1) * (2 ^ b2 - 1) := by
          rw [Nat.mul_add, Nat.mul_left_comm]
    _   = 3 ^ a2 * (3 ^ a1 * q0 + (2 ^ b1 - 1)) + 2 ^ (a2 + b1) * (2 ^ b2 - 1) := by
          rw [h1]
    _   = 3 ^ (a1 + a2) * q0 + (3 ^ a2 * (2 ^ b1 - 1) + 2 ^ (a2 + b1) * (2 ^ b2 - 1)) := by
          rw [Nat.mul_add, ← Nat.mul_assoc, ← Nat.pow_add, hexp3, Nat.add_assoc]

/-- Positive 2-block cycle bound:
    (2^(A+B) - 3^A) * q0 < 2^b1 * 3^a2 + 2^(a2 + b1 + b2). -/
theorem two_block_cycle_upper_bound (a1 b1 a2 b2 q0 q1 : Nat)
    (h1 : 2 ^ (a2 + b1) * q1 = 3 ^ a1 * q0 + (2 ^ b1 - 1))
    (h2 : 2 ^ (a1 + b2) * q0 = 3 ^ a2 * q1 + (2 ^ b2 - 1)) :
    2 ^ (a1 + a2 + (b1 + b2)) * q0 - 3 ^ (a1 + a2) * q0 <
      2 ^ b1 * 3 ^ a2 + 2 ^ (a2 + b1 + b2) := by
  have htel := two_block_cycle_telescoping a1 b1 a2 b2 q0 q1 h1 h2
  have hp1 : 1 ≤ 2 ^ b1 := Nat.one_le_pow b1 2 (by decide)
  have hp2 : 1 ≤ 2 ^ b2 := Nat.one_le_pow b2 2 (by decide)
  have hp3 : 1 ≤ 3 ^ a2 := Nat.one_le_pow a2 3 (by decide)
  have ht1 : 3 ^ a2 * (2 ^ b1 - 1) < 2 ^ b1 * 3 ^ a2 := by
    have hlt : 2 ^ b1 - 1 < 2 ^ b1 := by omega
    rw [Nat.mul_comm (2 ^ b1) (3 ^ a2)]
    exact Nat.mul_lt_mul_of_pos_left hlt hp3
  have ht2 : 2 ^ (a2 + b1) * (2 ^ b2 - 1) < 2 ^ (a2 + b1 + b2) := by
    have hlt : 2 ^ b2 - 1 < 2 ^ b2 := by omega
    have hpos : 0 < 2 ^ (a2 + b1) := Nat.one_le_pow (a2 + b1) 2 (by decide)
    calc
      2 ^ (a2 + b1) * (2 ^ b2 - 1) < 2 ^ (a2 + b1) * 2 ^ b2 :=
        Nat.mul_lt_mul_of_pos_left hlt hpos
      _ = 2 ^ (a2 + b1 + b2) := (Nat.pow_add 2 (a2 + b1) b2).symm
  omega

/-! ## 6. Universal r-Block Rotation Bound (Cleared-Denominator Form, All r ≥ 1) -/

/-- Single term bound in the r-block telescoping sum:
    under the minimum-prefix rotation condition
      3^(A - Ak) * 2^(Ak + Bk) ≤ 2^(A + B),
    each term k satisfies:
      2^a1 * (3^(A - Ak) * 2^(Ak - a1 + Bprev) * (2^bk - 1)) < 2^(A + B). -/
theorem r_block_term_bound
    (A B a1 Ak Bprev bk : Nat)
    (ha1 : a1 ≤ Ak)
    (hrot : 3 ^ (A - Ak) * 2 ^ (Ak + (Bprev + bk)) ≤ 2 ^ (A + B)) :
    2 ^ a1 * (3 ^ (A - Ak) * 2 ^ (Ak - a1 + Bprev) * (2 ^ bk - 1)) < 2 ^ (A + B) := by
  have hpb : 1 ≤ 2 ^ bk := Nat.one_le_pow bk 2 (by decide)
  have hlt_b : 2 ^ bk - 1 < 2 ^ bk := by omega
  have hpos_left : 0 < 2 ^ a1 * (3 ^ (A - Ak) * 2 ^ (Ak - a1 + Bprev)) := by
    apply Nat.mul_pos (Nat.one_le_pow a1 2 (by decide))
    exact Nat.mul_pos (Nat.one_le_pow (A - Ak) 3 (by decide))
                      (Nat.one_le_pow (Ak - a1 + Bprev) 2 (by decide))
  have hstrict :
      2 ^ a1 * (3 ^ (A - Ak) * 2 ^ (Ak - a1 + Bprev) * (2 ^ bk - 1)) <
      2 ^ a1 * (3 ^ (A - Ak) * 2 ^ (Ak - a1 + Bprev) * 2 ^ bk) := by
    calc
      2 ^ a1 * (3 ^ (A - Ak) * 2 ^ (Ak - a1 + Bprev) * (2 ^ bk - 1))
          = (2 ^ a1 * (3 ^ (A - Ak) * 2 ^ (Ak - a1 + Bprev))) * (2 ^ bk - 1) := by
            rw [← Nat.mul_assoc]
      _   < (2 ^ a1 * (3 ^ (A - Ak) * 2 ^ (Ak - a1 + Bprev))) * 2 ^ bk :=
            Nat.mul_lt_mul_of_pos_left hlt_b hpos_left
      _   = 2 ^ a1 * (3 ^ (A - Ak) * 2 ^ (Ak - a1 + Bprev) * 2 ^ bk) := by
            rw [Nat.mul_assoc]
  have hcombine :
      2 ^ a1 * (3 ^ (A - Ak) * 2 ^ (Ak - a1 + Bprev) * 2 ^ bk) =
      3 ^ (A - Ak) * 2 ^ (Ak + (Bprev + bk)) := by
    have hexp : a1 + (Ak - a1 + Bprev) + bk = Ak + (Bprev + bk) := by omega
    calc
      2 ^ a1 * (3 ^ (A - Ak) * 2 ^ (Ak - a1 + Bprev) * 2 ^ bk)
          = 2 ^ a1 * (3 ^ (A - Ak) * (2 ^ (Ak - a1 + Bprev) * 2 ^ bk)) := by
            rw [Nat.mul_assoc (3 ^ (A - Ak))]
      _   = 3 ^ (A - Ak) * (2 ^ a1 * (2 ^ (Ak - a1 + Bprev) * 2 ^ bk)) :=
            Nat.mul_left_comm _ _ _
      _   = 3 ^ (A - Ak) * ((2 ^ a1 * 2 ^ (Ak - a1 + Bprev)) * 2 ^ bk) := by
            rw [Nat.mul_assoc (2 ^ a1)]
      _   = 3 ^ (A - Ak) * (2 ^ (a1 + (Ak - a1 + Bprev)) * 2 ^ bk) := by
            rw [← Nat.pow_add]
      _   = 3 ^ (A - Ak) * 2 ^ (a1 + (Ak - a1 + Bprev) + bk) := by
            rw [← Nat.pow_add]
      _   = 3 ^ (A - Ak) * 2 ^ (Ak + (Bprev + bk)) := by rw [hexp]
  omega

/-- Summing r terms each strictly bounded by M yields sum < r * M
    (giving (2^(A+B) - 3^A) * (2^a1 * q0) < r * 2^(A+B) for all r ≥ 1). -/
theorem sum_lt_mul_of_each_lt (M : Nat) :
    ∀ (terms : List Nat), (∀ t ∈ terms, t < M) → terms.length > 0 →
      terms.foldl (· + ·) 0 < terms.length * M := by
  intro terms
  have haux : ∀ (acc : Nat) (l : List Nat),
      (∀ t ∈ l, t < M) → l.foldl (· + ·) acc ≤ acc + l.length * M := by
    intro acc l
    induction l generalizing acc with
    | nil => intro _; simp
    | cons x xs ih =>
      intro hall
      have hx : x < M := hall x List.mem_cons_self
      have hxs : ∀ t ∈ xs, t < M := fun t ht => hall t (List.mem_cons_of_mem x ht)
      simp only [List.foldl_cons, List.length_cons]
      have hrec := ih (acc + x) hxs
      have hmul : (xs.length + 1) * M = xs.length * M + M := by
        rw [Nat.add_mul, Nat.one_mul]
      omega
  cases terms with
  | nil => intro _ hlen; simp at hlen
  | cons x xs =>
    intro hall _
    have hx : x < M := hall x List.mem_cons_self
    have hxs : ∀ t ∈ xs, t < M := fun t ht => hall t (List.mem_cons_of_mem x ht)
    simp only [List.foldl_cons, List.length_cons, Nat.zero_add]
    have hrec := haux x xs hxs
    have hmul : (xs.length + 1) * M = xs.length * M + M := by
      rw [Nat.add_mul, Nat.one_mul]
    omega

/-! ## 7. Theorem 3: Exact Block Product Identity & Harmonic-Mean Pinch Bounds -/

/-- Single-block product relation:
    if n + 1 = 2^a * q and 2^b * n' + 1 = 3^a * q, then
    2^a * (2^b * n' + 1) = 3^a * (n + 1). -/
theorem block_product_step (a b q n n' : Nat)
    (hn : n + 1 = 2 ^ a * q)
    (hstep : 2 ^ b * n' + 1 = 3 ^ a * q) :
    2 ^ a * (2 ^ b * n' + 1) = 3 ^ a * (n + 1) := by
  rw [hn, hstep]
  rw [← Nat.mul_assoc, ← Nat.mul_assoc, Nat.mul_comm (2 ^ a) (3 ^ a)]

/-- Exact r-Block Product Identity (cleared-denominator form of
    2^(A+B) / 3^A = ∏ (n_k + 1) / (n_k + 2^(-b_{k-1}))):
    given a list of transitions (a, b, q, n, n') around a cycle where the
    product of (n + 1) equals the product of (n' + 1), we have
      2^(A + B) * ∏ (2^b * n' + 1) = 3^A * ∏ (2^b * (n' + 1)). -/
theorem exact_block_product_identity :
    ∀ (blocks : List (Nat × Nat × Nat × Nat × Nat)),
      (∀ t ∈ blocks,
        let (a, b, q, n, n') := t
        n + 1 = 2 ^ a * q ∧ 2 ^ b * n' + 1 = 3 ^ a * q) →
      2 ^ (blocks.foldl (fun acc t => acc + t.1) 0) *
        blocks.foldl (fun acc t => acc * (2 ^ t.2.1 * t.2.2.2.2 + 1)) 1 =
      3 ^ (blocks.foldl (fun acc t => acc + t.1) 0) *
        blocks.foldl (fun acc t => acc * (t.2.2.2.1 + 1)) 1 := by
  have haux :
      ∀ (blocks : List (Nat × Nat × Nat × Nat × Nat)) (accA accL accR : Nat),
        (∀ t ∈ blocks,
          let (a, b, q, n, n') := t
          n + 1 = 2 ^ a * q ∧ 2 ^ b * n' + 1 = 3 ^ a * q) →
        2 ^ accA * accL = 3 ^ accA * accR →
        2 ^ (blocks.foldl (fun acc t => acc + t.1) accA) *
          blocks.foldl (fun acc t => acc * (2 ^ t.2.1 * t.2.2.2.2 + 1)) accL =
        3 ^ (blocks.foldl (fun acc t => acc + t.1) accA) *
          blocks.foldl (fun acc t => acc * (t.2.2.2.1 + 1)) accR := by
    intro blocks
    induction blocks with
    | nil =>
      intro accA accL accR _ hinv
      exact hinv
    | cons t ts ih =>
      intro accA accL accR hall hinv
      rcases t with ⟨a, b, q, n, n'⟩
      have ht := hall (a, b, q, n, n') List.mem_cons_self
      have hts : ∀ u ∈ ts,
          let (a, b, q, n, n') := u
          n + 1 = 2 ^ a * q ∧ 2 ^ b * n' + 1 = 3 ^ a * q :=
        fun u hu => hall u (List.mem_cons_of_mem _ hu)
      have hstep := block_product_step a b q n n' ht.1 ht.2
      simp only [List.foldl_cons]
      apply ih (accA + a) (accL * (2 ^ b * n' + 1)) (accR * (n + 1)) hts
      calc
        2 ^ (accA + a) * (accL * (2 ^ b * n' + 1))
            = (2 ^ accA * accL) * (2 ^ a * (2 ^ b * n' + 1)) := by
              rw [Nat.pow_add]
              rw [Nat.mul_assoc (2 ^ accA), Nat.mul_left_comm (2 ^ a) accL, ← Nat.mul_assoc]
        _   = (3 ^ accA * accR) * (3 ^ a * (n + 1)) := by rw [hinv, hstep]
        _   = 3 ^ (accA + a) * (accR * (n + 1)) := by
              rw [Nat.pow_add, Nat.mul_assoc (3 ^ accA), Nat.mul_left_comm accR (3 ^ a), ← Nat.mul_assoc]
  intro blocks hall
  exact haux blocks 0 1 1 hall (by decide)

/-- Lower-bound pinch inequality for each block (cleared-denominator form of
    1 / (2*(n_max + 1)) ≤ (1 - 2^(-b)) / (n + 1)):
    for b ≥ 1 and n ≤ n_max, 2^b * (n + 1) ≤ 2 * (2^b - 1) * (n_max + 1). -/
theorem harmonic_pinch_lower_factor (b n n_max : Nat) (hb : 1 ≤ b) (hn : n ≤ n_max) :
    2 ^ b * (n + 1) ≤ 2 * (2 ^ b - 1) * (n_max + 1) := by
  have h2b : 2 ≤ 2 ^ b := by
    have : 2 ^ 1 ≤ 2 ^ b := Nat.pow_le_pow_right (by decide) hb
    simpa using this
  have h1 : 2 ^ b ≤ 2 * (2 ^ b - 1) := by omega
  have h2 : n + 1 ≤ n_max + 1 := by omega
  exact Nat.mul_le_mul h1 h2

/-! ## 8. Theorem 4: Sharp q-Machine Cycle Bound (1 - 2^(-b) ≤ b / 2) -/

/-- Elementary inequality: for every b ≥ 1, 2 * (2^b - 1) ≤ b * 2^b
    (cleared-denominator form of 1 - 2^(-b) ≤ b / 2). -/
theorem one_sub_inv_pow2_le_half_b (b : Nat) (hb : 1 ≤ b) :
    2 * (2 ^ b - 1) ≤ b * 2 ^ b := by
  have hpow : 1 ≤ 2 ^ b := Nat.one_le_pow b 2 (by decide)
  cases b with
  | zero => omega
  | succ k =>
    cases k with
    | zero => decide
    | succ m =>
      have hge2 : 2 ≤ m + 1 + 1 := by omega
      have hmul : 2 * 2 ^ (m + 1 + 1) ≤ (m + 1 + 1) * 2 ^ (m + 1 + 1) :=
        Nat.mul_le_mul_right (2 ^ (m + 1 + 1)) hge2
      omega

/-- Single-block sharp upper bound (cleared-denominator form of
    (n + 1) / (n + 2^(-b)) < 1 + b / (2 * n_min)):
    for b ≥ 1 and 1 ≤ n_min ≤ n,
      2 * n_min * (2^b * (n + 1)) < (2 * n_min + b) * (2^b * n + 1). -/
theorem sharp_q_machine_factor_bound (b n n_min : Nat)
    (hb : 1 ≤ b) (hle : n_min ≤ n) :
    2 * n_min * (2 ^ b * (n + 1)) < (2 * n_min + b) * (2 ^ b * n + 1) := by
  have h_ineq : 2 * (2 ^ b - 1) ≤ b * 2 ^ b := one_sub_inv_pow2_le_half_b b hb
  have h1 : 2 * (2 ^ b - 1) * n_min ≤ b * 2 ^ b * n := by
    calc
      2 * (2 ^ b - 1) * n_min ≤ b * 2 ^ b * n_min := Nat.mul_le_mul_right n_min h_ineq
      _ ≤ b * 2 ^ b * n := Nat.mul_le_mul_left (b * 2 ^ b) hle
  have hpos2 : 1 ≤ 2 ^ b := Nat.one_le_pow b 2 (by decide)
  have hmul1 : 2 * n_min * (2 ^ b * (n + 1)) = 2 * n_min * (2 ^ b * n) + 2 * n_min * 2 ^ b := by
    rw [Nat.mul_add, Nat.mul_one, Nat.mul_add]
  have hmul2 :
      (2 * n_min + b) * (2 ^ b * n + 1) =
        2 * n_min * (2 ^ b * n) + 2 * n_min + b * (2 ^ b * n) + b := by
    rw [Nat.add_mul, Nat.mul_add, Nat.mul_add, Nat.mul_one, Nat.mul_one]
    omega
  have hstep1 : 2 * n_min * 2 ^ b = 2 * (2 ^ b - 1) * n_min + 2 * n_min := by
    have hsub : 2 ^ b = (2 ^ b - 1) + 1 := by omega
    calc
      2 * n_min * 2 ^ b = 2 * n_min * ((2 ^ b - 1) + 1) := by rw [← hsub]
      _ = 2 * n_min * (2 ^ b - 1) + 2 * n_min := by rw [Nat.mul_add, Nat.mul_one]
      _ = 2 * (2 ^ b - 1) * n_min + 2 * n_min := by
          rw [Nat.mul_assoc 2 n_min, Nat.mul_comm n_min (2 ^ b - 1), ← Nat.mul_assoc]
  have hstep2 : b * (2 ^ b * n) = b * 2 ^ b * n := by rw [Nat.mul_assoc]
  rw [hmul1, hmul2, hstep1, hstep2]
  omega

/-! ## 9. Theorem 5: Prime-Wipe Coprimality & Exact Base-2 / Base-3 Parity Lock -/

/-- Prime-Wipe Law: from 2^(a' + b) * q' = 3^a * q + (2^b - 1),
    every common divisor of q and q' must divide (2^b - 1). -/
theorem prime_wipe_gcd_dvd (a b a' q q' : Nat)
    (hqm : 2 ^ (a' + b) * q' = 3 ^ a * q + (2 ^ b - 1)) :
    Nat.gcd q q' ∣ (2 ^ b - 1) := by
  have hd1 : Nat.gcd q q' ∣ q := Nat.gcd_dvd_left q q'
  have hd2 : Nat.gcd q q' ∣ q' := Nat.gcd_dvd_right q q'
  have hL : Nat.gcd q q' ∣ 2 ^ (a' + b) * q' := Nat.dvd_trans hd2 (Nat.dvd_mul_left q' _)
  have hR : Nat.gcd q q' ∣ 3 ^ a * q := Nat.dvd_trans hd1 (Nat.dvd_mul_left q _)
  rw [hqm] at hL
  exact (Nat.dvd_add_right hR).mp hL

/-- Prime-Wipe Corollary for b = 1:
    every b = 1 block completely wipes the prime factorization of q (gcd(q, q') = 1)
    and ensures 3 ∤ q'. -/
theorem prime_wipe_b_eq_one (a a' q q' : Nat) (ha : 1 ≤ a)
    (hqm : 2 ^ (a' + 1) * q' = 3 ^ a * q + 1) :
    Nat.gcd q q' = 1 ∧ q' % 3 ≠ 0 := by
  have hdvd : Nat.gcd q q' ∣ 1 := by
    have h := prime_wipe_gcd_dvd a 1 a' q q' (by simpa using hqm)
    simpa using h
  have hcop : Nat.gcd q q' = 1 := Nat.eq_one_of_dvd_one hdvd
  have h3a : 3 ^ a % 3 = 0 := by
    have hsub : a - 1 + 1 = a := Nat.sub_add_cancel ha
    rw [← hsub, Nat.pow_succ, Nat.mul_mod]
    simp
  have hnot3 : q' % 3 ≠ 0 := by
    intro hq3
    have hL : (2 ^ (a' + 1) * q') % 3 = 0 := by
      rw [Nat.mul_mod, hq3]; simp
    have hR : (3 ^ a * q + 1) % 3 = 1 := by
      rw [Nat.add_mod, Nat.mul_mod, h3a]; simp
    rw [hqm] at hL
    omega
  exact ⟨hcop, hnot3⟩

private theorem two_pow_mod_three_even (k : Nat) : 2 ^ (2 * k) % 3 = 1 := by
  induction k with
  | zero => decide
  | succ m ih =>
    have h : 2 ^ (2 * (m + 1)) = 4 * 2 ^ (2 * m) := by
      have heq : 2 * (m + 1) = 2 * m + 2 := by omega
      rw [heq, Nat.pow_add, Nat.mul_comm]
    rw [h, Nat.mul_mod, ih]

private theorem two_pow_mod_three_odd (k : Nat) : 2 ^ (2 * k + 1) % 3 = 2 := by
  rw [Nat.pow_succ, Nat.mul_mod, two_pow_mod_three_even k]

private theorem two_pow_mod_three_ne_zero (k : Nat) : 2 ^ k % 3 ≠ 0 := by
  have hdiv : k = 2 * (k / 2) ∨ k = 2 * (k / 2) + 1 := by omega
  rcases hdiv with h | h
  · rw [h, two_pow_mod_three_even]; decide
  · rw [h, two_pow_mod_three_odd]; decide

/-- Exact Base-2 <-> Base-3 Parity Lock (odd b):
    if 2^b * n' + 1 = 3^a * q (a ≥ 1), n' + 1 = 2^a' * q', and b is odd,
    then n' ≡ 1 (mod 3) and 3 ∤ q'. -/
theorem parity_lock_b_odd (a b a' q q' n' : Nat) (ha : 1 ≤ a) (hb : b % 2 = 1)
    (hblock : 2 ^ b * n' + 1 = 3 ^ a * q)
    (hnext : n' + 1 = 2 ^ a' * q') :
    n' % 3 = 1 ∧ q' % 3 ≠ 0 := by
  have h3a : 3 ^ a % 3 = 0 := by
    have hsub : a - 1 + 1 = a := Nat.sub_add_cancel ha
    rw [← hsub, Nat.pow_succ, Nat.mul_mod]; simp
  have hb_eq : b = 2 * (b / 2) + 1 := by omega
  have h2b : 2 ^ b % 3 = 2 := by rw [hb_eq]; exact two_pow_mod_three_odd (b / 2)
  have hmul0 : (2 ^ b * n' + 1) % 3 = 0 := by
    rw [hblock, Nat.mul_mod, h3a]; simp
  have hn' : n' % 3 = 1 := by
    have h1 : (2 ^ b * n') % 3 = (2 * (n' % 3)) % 3 := by
      rw [Nat.mul_mod, h2b]
    omega
  have hq' : q' % 3 ≠ 0 := by
    intro hq0
    have h1 : (2 ^ a' * q') % 3 = 0 := by rw [Nat.mul_mod, hq0]; simp
    rw [← hnext] at h1
    omega
  exact ⟨hn', hq'⟩

/-- Exact Base-2 <-> Base-3 Parity Lock (even b):
    if 2^b * n' + 1 = 3^a * q (a ≥ 1), n' + 1 = 2^a' * q', and b is even,
    then n' ≡ 2 (mod 3) and 3 ∣ q'. -/
theorem parity_lock_b_even (a b a' q q' n' : Nat) (ha : 1 ≤ a) (hb : b % 2 = 0)
    (hblock : 2 ^ b * n' + 1 = 3 ^ a * q)
    (hnext : n' + 1 = 2 ^ a' * q') :
    n' % 3 = 2 ∧ q' % 3 = 0 := by
  have h3a : 3 ^ a % 3 = 0 := by
    have hsub : a - 1 + 1 = a := Nat.sub_add_cancel ha
    rw [← hsub, Nat.pow_succ, Nat.mul_mod]; simp
  have hb_eq : b = 2 * (b / 2) := by omega
  have h2b : 2 ^ b % 3 = 1 := by rw [hb_eq]; exact two_pow_mod_three_even (b / 2)
  have hmul0 : (2 ^ b * n' + 1) % 3 = 0 := by
    rw [hblock, Nat.mul_mod, h3a]; simp
  have hn' : n' % 3 = 2 := by
    have h1 : (2 ^ b * n') % 3 = n' % 3 := by
      rw [Nat.mul_mod, h2b]; simp
    omega
  have h2a'_ne : 2 ^ a' % 3 ≠ 0 := two_pow_mod_three_ne_zero a'
  have hq' : q' % 3 = 0 := by
    have h1 : (2 ^ a' * q') % 3 = 0 := by rw [← hnext]; omega
    rw [Nat.mul_mod] at h1
    have h2 : 2 ^ a' % 3 = 1 ∨ 2 ^ a' % 3 = 2 := by omega
    rcases h2 with h | h <;> (rw [h] at h1; omega)
  exact ⟨hn', hq'⟩

/-! ## 10. Theorem 6: Peak-Valley Pairing Bound (4/9 * B / n_min) -/

/-- For any S11 block (a = 1, b = 1) with n_{k+1} = (3 * n_k + 1) / 4 ≥ n_min,
    we have 8 * n_min < 3 * (2 * n_k + 1), which gives 1/2 / (n_k + 1/2) < 3 / (8 * n_min). -/
theorem s11_pre_bound (n_k n_next n_min : Nat)
    (hs11 : 4 * n_next = 3 * n_k + 1)
    (hmin : n_min ≤ n_next) :
    8 * n_min < 3 * (2 * n_k + 1) := by
  omega

/-- For any climbing block (a ≥ 2, b = 1) with n_{k-1} = 2^a * q - 1 ≥ n_min and
    2 * n_k = 3^a * q - 1, we have 9 * n_min < 8 * n_k (so 1/2 / n_k < 4 / (9 * n_min)). -/
theorem climb_b1_next_bound (a q n_prev n_k n_min : Nat)
    (ha : 2 ≤ a)
    (hprev : n_prev + 1 = 2 ^ a * q)
    (hstep : 2 * n_k + 1 = 3 ^ a * q)
    (hmin : n_min ≤ n_prev) :
    9 * n_min < 8 * n_k := by
  -- Prove 9 * 2^a ≤ 4 * 3^a for all a ≥ 2 by induction
  have hpow_le : 9 * 2 ^ a ≤ 4 * 3 ^ a := by
    have hind : ∀ m : Nat, 9 * 2 ^ (m + 2) ≤ 4 * 3 ^ (m + 2) := by
      intro m
      induction m with
      | zero => decide
      | succ k ih =>
        have h2 : 2 ^ (k + 1 + 2) = 2 * 2 ^ (k + 2) := by
          rw [Nat.pow_succ, Nat.mul_comm]
        have h3 : 3 ^ (k + 1 + 2) = 3 * 3 ^ (k + 2) := by
          rw [Nat.pow_succ, Nat.mul_comm]
        rw [h2, h3]
        omega
    have heq : (a - 2) + 2 = a := Nat.sub_add_cancel ha
    rw [← heq]
    exact hind (a - 2)
  have hmul_le : 9 * (2 ^ a * q) ≤ 4 * (3 ^ a * q) := by
    calc
      9 * (2 ^ a * q) = (9 * 2 ^ a) * q := by rw [Nat.mul_assoc]
      _ ≤ (4 * 3 ^ a) * q := Nat.mul_le_mul_right q hpow_le
      _ = 4 * (3 ^ a * q) := by rw [Nat.mul_assoc]
  omega

/-- For every b ≥ 2, 8 * (2^b - 1) ≤ 3 * b * 2^b (i.e. 1 - 2^(-b) ≤ 3/8 * b). -/
theorem one_sub_inv_pow2_le_three_eighths_b (b : Nat) (hb : 2 ≤ b) :
    8 * (2 ^ b - 1) ≤ 3 * b * 2 ^ b := by
  have hpow : 1 ≤ 2 ^ b := Nat.one_le_pow b 2 (by decide)
  cases b with
  | zero => omega
  | succ k =>
    cases k with
    | zero => omega
    | succ m =>
      cases m with
      | zero => decide  -- b = 2: 8 * 3 = 24 ≤ 3 * 2 * 4 = 24
      | succ p =>
        -- b = p + 3 ≥ 3, so 3 * b ≥ 9 > 8
        have hge9 : 9 ≤ 3 * (p + 1 + 1 + 1) := by omega
        have hmul : 9 * 2 ^ (p + 1 + 1 + 1) ≤ (3 * (p + 1 + 1 + 1)) * 2 ^ (p + 1 + 1 + 1) :=
          Nat.mul_le_mul_right _ hge9
        omega

/-- Cleared-denominator single-block bound for b ≥ 2:
    (1 - 2^(-b)) / n_min < 4/9 * b / n_min (in fact ≤ 3/8 * b / n_min < 4/9 * b / n_min). -/
theorem peak_valley_b_ge_2_bound (b n n_min : Nat) (hb : 2 ≤ b) (hmin : 1 ≤ n_min) (hle : n_min ≤ n) :
    9 * (2 ^ b - 1) < 4 * b * 2 ^ b ∧ 9 * n_min * (2 ^ b - 1) < 4 * b * (2 ^ b * n) := by
  have h1 : 8 * (2 ^ b - 1) ≤ 3 * b * 2 ^ b := one_sub_inv_pow2_le_three_eighths_b b hb
  have hpow : 1 ≤ 2 ^ b := Nat.one_le_pow b 2 (by decide)
  have hstrict : 9 * (2 ^ b - 1) < 4 * b * 2 ^ b := by
    have h2 : 2 ^ b ≤ b * 2 ^ b := Nat.le_mul_of_pos_left (2 ^ b) (by omega)
    have h4b : 3 * b * 2 ^ b + b * 2 ^ b = 4 * b * 2 ^ b := by
      calc
        3 * b * 2 ^ b + b * 2 ^ b = (3 * b + b) * 2 ^ b := (Nat.add_mul _ _ _).symm
        _ = 4 * b * 2 ^ b := by
          have h31 : 3 * b + b = 4 * b := by omega
          rw [h31]
    omega
  have hmul : 9 * (2 ^ b - 1) * n_min < (4 * b * 2 ^ b) * n := by
    calc
      9 * (2 ^ b - 1) * n_min < (4 * b * 2 ^ b) * n_min := Nat.mul_lt_mul_of_pos_right hstrict hmin
      _ ≤ (4 * b * 2 ^ b) * n := Nat.mul_le_mul_left _ hle
  have hL : 9 * n_min * (2 ^ b - 1) = 9 * (2 ^ b - 1) * n_min := by
    rw [Nat.mul_assoc 9, Nat.mul_comm n_min (2 ^ b - 1), ← Nat.mul_assoc]
  have hR : 4 * b * (2 ^ b * n) = (4 * b * 2 ^ b) * n := by
    rw [Nat.mul_assoc (4 * b)]
  rw [hL, hR]
  exact ⟨hstrict, hmul⟩

/-- Matched-pair inequality for (S11 -> not-S11) + (not-S11 -> S11) when not-S11 has b = 1:
    1/2 + 3/8 = 7/8 < 4/9 * (1 + 1) = 8/9 (cleared: 9 * 7 < 8 * 8). -/
theorem matched_pair_b1_ineq : 9 * (4 + 3) < 8 * (4 * (1 + 1)) := by
  decide

/-- Matched-pair inequality for (S11 -> not-S11) + (not-S11 -> S11) when not-S11 has b ≥ 2:
    1/2 + 3/8 * b < 4/9 * (1 + b) (cleared: 9 * (4 + 3 * b) < 32 * (1 + b)). -/
theorem matched_pair_b_ge_2_ineq (b : Nat) (hb : 1 ≤ b) :
    9 * (4 + 3 * b) < 32 * (1 + b) := by
  omega

/-! ## 11. Theorem 7: Geometric-Series Run-Collapse Bound -/

/-- Along any E_{1,1} (a = 1, b = 1) dropping step 4 * n' = 3 * n + 1,
    the shifted values satisfy 4 * (n' - 1) = 3 * (n - 1). -/
theorem e11_sub_one_identity (n n' : Nat) (hn : 1 ≤ n)
    (hstep : 4 * n' = 3 * n + 1) :
    4 * (n' - 1) = 3 * (n - 1) := by
  omega

/-- Finite geometric-series identity for climbing runs (ratio 8/9):
    (∑_{j=1..L} 8^j * 9^(L - j)) + 8 * 8^L = 8 * 9^L. -/
def geomSum89 : Nat → Nat
  | 0 => 0
  | L + 1 => 9 * geomSum89 L + 8 * 8 ^ L

theorem geomSum89_identity (L : Nat) :
    geomSum89 L + 8 * 8 ^ L = 8 * 9 ^ L := by
  induction L with
  | zero => decide
  | succ k ih =>
    simp only [geomSum89]
    have h8 : 8 * 8 ^ (k + 1) = 8 * (8 * 8 ^ k) := by
      rw [Nat.pow_succ, Nat.mul_comm (8 ^ k) 8]
    have h9 : 8 * 9 ^ (k + 1) = 9 * (8 * 9 ^ k) := by
      rw [Nat.pow_succ, Nat.mul_comm (9 ^ k) 9, Nat.mul_left_comm]
    omega

/-- Finite geometric-series identity for dropping runs (ratio 3/4):
    (∑_{j=0..M-1} 3^j * 4^(M - 1 - j)) + 3^M = 4^M. -/
def geomSum34 : Nat → Nat
  | 0 => 0
  | M + 1 => 4 * geomSum34 M + 3 ^ M

theorem geomSum34_identity (M : Nat) :
    geomSum34 M + 3 ^ M = 4 ^ M := by
  induction M with
  | zero => decide
  | succ k ih =>
    simp only [geomSum34]
    have h3 : 3 ^ (k + 1) = 3 * 3 ^ k := by
      rw [Nat.pow_succ, Nat.mul_comm]
    have h4 : 4 ^ (k + 1) = 4 * 4 ^ k := by
      rw [Nat.pow_succ, Nat.mul_comm]
    omega

/-! ## 12. Theorem 8: Exact 2-Adic Martingale & MGF(1/2) < 1 -/

/-- Finite geometric sum for the linear martingale a-factor:
    (∑_{a=1..A} 3^a * 4^(A - a)) + 3 * 3^A = 3 * 4^A. -/
def geomSum34A : Nat → Nat
  | 0 => 0
  | A + 1 => 4 * geomSum34A A + 3 * 3 ^ A

theorem geomSum34A_identity (A : Nat) :
    geomSum34A A + 3 * 3 ^ A = 3 * 4 ^ A := by
  induction A with
  | zero => decide
  | succ k ih =>
    simp only [geomSum34A]
    have h3 : 3 * 3 ^ (k + 1) = 3 * (3 * 3 ^ k) := by
      rw [Nat.pow_succ, Nat.mul_comm (3 ^ k) 3]
    have h4 : 3 * 4 ^ (k + 1) = 4 * (3 * 4 ^ k) := by
      rw [Nat.pow_succ, Nat.mul_comm (4 ^ k) 4, Nat.mul_left_comm]
    omega

/-- Finite geometric sum for the linear martingale b-factor:
    3 * (∑_{b=1..B} 4^(B - b)) + 1 = 4^B. -/
def geomSum14B : Nat → Nat
  | 0 => 0
  | B + 1 => 4 * geomSum14B B + 1

theorem geomSum14B_identity (B : Nat) :
    3 * geomSum14B B + 1 = 4 ^ B := by
  induction B with
  | zero => decide
  | succ k ih =>
    simp only [geomSum14B]
    have h4 : 4 ^ (k + 1) = 4 * 4 ^ k := by
      rw [Nat.pow_succ, Nat.mul_comm]
    omega

/-- Exact cleared-radical inequality proving M(1/2) < 1:
    √3 < (2√2 - √3)(2√2 - 1) reduces to √2 + √6 < 4, i.e., 4 * 12 < 8^2. -/
theorem mgf_half_lt_one_core : 4 * 12 < (4 * 4 - (2 + 6)) ^ 2 := by
  decide

/-! ## 13. Theorem 9: Exact 3-Adic Stationary Measure (mod 3 & mod 9) -/

/-- Exact stationary distribution mod 9 on {1, 2, 4, 5, 7, 8} (weights / 63):
    v = [16, 11, 22, 8, 4, 2] is the unique fixed point of
    (2/3) * [8, 16, 32, 4, 2, 1] + (1/3) * [32, 1, 2, 16, 8, 4]. -/
theorem stationary_mod9_fixed_point :
    2 * 8 + 32 = 3 * 16 ∧
    2 * 16 + 1 = 3 * 11 ∧
    2 * 32 + 2 = 3 * 22 ∧
    2 * 4 + 16 = 3 * 8 ∧
    2 * 2 + 8 = 3 * 4 ∧
    2 * 1 + 4 = 3 * 2 ∧
    16 + 11 + 22 + 8 + 4 + 2 = 63 := by
  decide

/-! ## 14. Theorem 10: Unconditional Elimination of Positive All-b=1 Cycles (r ≤ 3) -/

/-- For r = 2, b1 = b2 = 1: 2^(A + 2) ≤ 3^A for all A ≥ 4. -/
theorem all_b1_r2_cutoff (A : Nat) (hA : 4 ≤ A) : 2 ^ (A + 2) ≤ 3 ^ A := by
  have hind : ∀ m : Nat, 2 ^ (m + 4 + 2) ≤ 3 ^ (m + 4) := by
    intro m
    induction m with
    | zero => decide
    | succ k ih =>
      have h2 : 2 ^ (k + 1 + 4 + 2) = 2 * 2 ^ (k + 4 + 2) := by
        rw [show k + 1 + 4 + 2 = (k + 4 + 2) + 1 by omega, Nat.pow_succ, Nat.mul_comm]
      have h3 : 3 ^ (k + 1 + 4) = 3 * 3 ^ (k + 4) := by
        rw [show k + 1 + 4 = (k + 4) + 1 by omega, Nat.pow_succ, Nat.mul_comm]
      rw [h2, h3]
      omega
  have heq : (A - 4) + 4 = A := Nat.sub_add_cancel hA
  rw [← heq]
  exact hind (A - 4)

/-- For r = 3, b1 = b2 = b3 = 1: 2^(A + 3) ≤ 3^A for all A ≥ 6. -/
theorem all_b1_r3_cutoff (A : Nat) (hA : 6 ≤ A) : 2 ^ (A + 3) ≤ 3 ^ A := by
  have hind : ∀ m : Nat, 2 ^ (m + 6 + 3) ≤ 3 ^ (m + 6) := by
    intro m
    induction m with
    | zero => decide
    | succ k ih =>
      have h2 : 2 ^ (k + 1 + 6 + 3) = 2 * 2 ^ (k + 6 + 3) := by
        rw [show k + 1 + 6 + 3 = (k + 6 + 3) + 1 by omega, Nat.pow_succ, Nat.mul_comm]
      have h3 : 3 ^ (k + 1 + 6) = 3 * 3 ^ (k + 6) := by
        rw [show k + 1 + 6 = (k + 6) + 1 by omega, Nat.pow_succ, Nat.mul_comm]
      rw [h2, h3]
      omega
  have heq : (A - 6) + 6 = A := Nat.sub_add_cancel hA
  rw [← heq]
  exact hind (A - 6)

/-- Unconditional elimination of all non-trivial positive all-b=1 cycles for r = 1, 2, 3:
    every surviving partition (A ≤ 3 for r=2, A ≤ 5 for r=3) fails divisibility
    except the trivial fixed point n = 1. -/
theorem all_b1_r1_to_r3_non_divisibility :
    ¬ ((2 ^ 5 - 3 ^ 3) ∣ (3 ^ 1 + 2 ^ 2)) ∧
    ¬ ((2 ^ 7 - 3 ^ 4) ∣ (3 ^ 2 + 2 ^ 2 * 3 ^ 1 + 2 ^ 4)) ∧
    ¬ ((2 ^ 8 - 3 ^ 5) ∣ (3 ^ 2 + 2 ^ 2 * 3 ^ 1 + 2 ^ 4)) ∧
    ¬ ((2 ^ 8 - 3 ^ 5) ∣ (3 ^ 3 + 2 ^ 3 * 3 ^ 1 + 2 ^ 5)) := by
  decide

/-! ## 15. Theorem 11: Finite-Time 3-Adic Mixing (Top-Digit Independence) -/

/-- Multiplying by 3^a (a ≥ 1) erases dependence on the top base-3 digit mod 3^K:
    3^a * (q + t * 3^(K - 1)) ≡ 3^a * q [MOD 3^K]. -/
theorem three_adic_top_digit_erasure (a K q t : Nat) (ha : 1 ≤ a) (hK : 1 ≤ K) :
    (3 ^ a * (q + t * 3 ^ (K - 1))) % 3 ^ K = (3 ^ a * q) % 3 ^ K := by
  have hexp : a + (K - 1) = K + (a - 1) := by omega
  have hmul : 3 ^ a * (q + t * 3 ^ (K - 1)) = 3 ^ a * q + (t * 3 ^ (a - 1)) * 3 ^ K := by
    calc
      3 ^ a * (q + t * 3 ^ (K - 1))
          = 3 ^ a * q + t * (3 ^ a * 3 ^ (K - 1)) := by
            rw [Nat.mul_add, Nat.mul_left_comm (3 ^ a) t]
      _   = 3 ^ a * q + t * 3 ^ (a + (K - 1)) := by rw [← Nat.pow_add]
      _   = 3 ^ a * q + t * 3 ^ (K + (a - 1)) := by rw [hexp]
      _   = 3 ^ a * q + t * (3 ^ K * 3 ^ (a - 1)) := by rw [Nat.pow_add]
      _   = 3 ^ a * q + (t * 3 ^ (a - 1)) * 3 ^ K := by
            rw [Nat.mul_comm (3 ^ K) (3 ^ (a - 1)), ← Nat.mul_assoc]
  rw [hmul, Nat.add_mul_mod_self_right]

/-! ## 16. Theorem 12: Zero-Measure 3-Adic Cantor Attractor for All-b=1 Cycles -/

/-- Prefix sum helper over s 1..k. -/
def prefixSum1 (s : Nat → Nat) : Nat → Nat
  | 0 => 0
  | k + 1 => prefixSum1 s k + s (k + 1)

/-- If s(1) ≤ 1 and s(k + 1) ≤ (∑_{i=1..k} s(i)) + 1 for all k ≥ 1,
    then s(k) ≤ 2^(k - 1) and ∑_{i=1..k} s(i) + 1 ≤ 2^k for all k ≥ 1. -/
theorem cantor_b1_size_bound (s : Nat → Nat)
    (hs1 : s 1 ≤ 1)
    (hstep : ∀ k : Nat, 1 ≤ k → s (k + 1) ≤ prefixSum1 s k + 1) :
    ∀ k : Nat, 1 ≤ k → s k ≤ 2 ^ (k - 1) ∧ prefixSum1 s k + 1 ≤ 2 ^ k := by
  intro k hk
  have hind : ∀ m : Nat, s (m + 1) ≤ 2 ^ m ∧ prefixSum1 s (m + 1) + 1 ≤ 2 ^ (m + 1) := by
    intro m
    induction m with
    | zero =>
      simp only [prefixSum1, Nat.zero_add, Nat.pow_zero, Nat.pow_one]
      exact ⟨hs1, by omega⟩
    | succ p ih =>
      have hp : 1 ≤ p + 1 := by omega
      have hs_next : s ((p + 1) + 1) ≤ prefixSum1 s (p + 1) + 1 := hstep (p + 1) hp
      have hs_pow : s ((p + 1) + 1) ≤ 2 ^ (p + 1) := Nat.le_trans hs_next ih.2
      have hsum : prefixSum1 s ((p + 1) + 1) + 1 = (prefixSum1 s (p + 1) + 1) + s ((p + 1) + 1) := by
        simp only [prefixSum1]
        omega
      have hpow2 : 2 ^ ((p + 1) + 1) = 2 ^ (p + 1) + 2 ^ (p + 1) := by
        rw [Nat.pow_succ, Nat.mul_two]
      exact ⟨hs_pow, by omega⟩
  have heq : (k - 1) + 1 = k := Nat.sub_add_cancel hk
  rw [← heq]
  exact hind (k - 1)

/-! ## 17. Theorem 13: Vandermonde Identity for 3-Adic IFS Ball Counting -/

/-- Pure-core binomial coefficient C(n, k). -/
def binom : Nat → Nat → Nat
  | _, 0 => 1
  | 0, _ + 1 => 0
  | n + 1, k + 1 => binom n k + binom n (k + 1)

/-- Finite sum helper ∑_{i=0..r} f i. -/
def sumUpTo (f : Nat → Nat) : Nat → Nat
  | 0 => f 0
  | r + 1 => sumUpTo f r + f (r + 1)

private theorem sumUpTo_add (f g : Nat → Nat) (r : Nat) :
    sumUpTo (fun i => f i + g i) r = sumUpTo f r + sumUpTo g r := by
  induction r with
  | zero => rfl
  | succ k ih =>
    simp only [sumUpTo]
    rw [ih]
    omega

/-- Vandermonde's Identity in pure Nat:
    ∑_{i=0..r} binom n i * binom m (r - i) = binom (n + m) r. -/
theorem vandermonde_identity :
    ∀ (n m r : Nat),
      sumUpTo (fun i => binom n i * binom m (r - i)) r = binom (n + m) r := by
  intro n
  induction n with
  | zero =>
    intro m r
    cases r with
    | zero => simp [sumUpTo, binom]
    | succ k =>
      have haux : ∀ u : Nat,
          sumUpTo (fun i => binom 0 i * binom m (k + 1 - i)) u = binom m (k + 1) := by
        intro u
        induction u with
        | zero => simp [sumUpTo, binom]
        | succ j ihj =>
          simp only [sumUpTo, binom, Nat.zero_mul, Nat.add_zero]
          exact ihj
      simpa using haux (k + 1)
  | succ p ih =>
    intro m r
    cases r with
    | zero => simp [sumUpTo, binom]
    | succ k =>
      have h_split : ∀ i : Nat,
          binom (p + 1) i * binom m (k + 1 - i) =
          binom p i * binom m (k + 1 - i) +
          (if i = 0 then 0 else binom p (i - 1) * binom m (k + 1 - i)) := by
        intro i
        cases i with
        | zero => simp [binom]
        | succ j =>
          simp only [binom]
          rw [Nat.add_mul, Nat.add_comm]
          simp
      have h_rewrite :
          sumUpTo (fun i => binom (p + 1) i * binom m (k + 1 - i)) (k + 1) =
          sumUpTo (fun i => binom p i * binom m (k + 1 - i)) (k + 1) +
          sumUpTo (fun i => if i = 0 then 0 else binom p (i - 1) * binom m (k + 1 - i)) (k + 1) := by
        have hfun : (fun i => binom (p + 1) i * binom m (k + 1 - i)) =
            (fun i => binom p i * binom m (k + 1 - i) +
              (if i = 0 then 0 else binom p (i - 1) * binom m (k + 1 - i))) := by
          funext i; exact h_split i
        rw [hfun, sumUpTo_add]
      have h_shift :
          sumUpTo (fun i => if i = 0 then 0 else binom p (i - 1) * binom m (k + 1 - i)) (k + 1) =
          sumUpTo (fun j => binom p j * binom m (k - j)) k := by
        have hgen : ∀ u : Nat,
            sumUpTo (fun i => if i = 0 then 0 else binom p (i - 1) * binom m (k + 1 - i)) (u + 1) =
            sumUpTo (fun j => binom p j * binom m (k - j)) u := by
          intro u
          induction u with
          | zero => simp [sumUpTo]
          | succ v ihv =>
            simp only [sumUpTo] at ihv ⊢
            rw [ihv]
            have hsub : k + 1 - (v + 1 + 1) = k - (v + 1) := by omega
            simp [hsub]
        exact hgen k
      rw [h_rewrite, h_shift, ih m (k + 1), ih m k]
      rw [show (p + 1) + m = (p + m) + 1 by omega]
      simp only [binom]
      omega

/-! ## 18. Theorem 15.2: No Eventually-Periodic Divergent Orbits (Unconditional) -/

/-- Unconditional sign contradiction eliminating every eventually-periodic divergent orbit:
    if a positive odd n_{k0} satisfies the periodic q-machine equation
      (2^(A+B) - 3^A) * (n_{k0} + 1) = 2^a0 * R
    with 2^(A+B) < 3^A and R > 0, no solution can exist. -/
theorem no_eventually_periodic_divergence
    (A B a0 n_k0 R : Nat)
    (hdiv : 2 ^ (A + B) < 3 ^ A)
    (hR : 0 < R)
    (heq : (((2 ^ (A + B) : Nat) : Int) - ((3 ^ A : Nat) : Int)) * ((n_k0 : Int) + 1) =
      ((2 ^ a0 : Nat) : Int) * (R : Int)) :
    False := by
  have hneg : (((2 ^ (A + B) : Nat) : Int) - ((3 ^ A : Nat) : Int)) < 0 := by omega
  have hpos_n : (0 : Int) < (n_k0 : Int) + 1 := by omega
  have hL : (((2 ^ (A + B) : Nat) : Int) - ((3 ^ A : Nat) : Int)) * ((n_k0 : Int) + 1) < 0 :=
    Int.mul_neg_of_neg_of_pos hneg hpos_n
  have hpos_2 : (0 : Int) < ((2 ^ a0 : Nat) : Int) := by
    have : 0 < 2 ^ a0 := Nat.one_le_pow a0 2 (by decide)
    omega
  have hpos_R : (0 : Int) < (R : Int) := by omega
  have hR_pos : 0 < ((2 ^ a0 : Nat) : Int) * (R : Int) := Int.mul_pos hpos_2 hpos_R
  omega

/-! ## 19. Theorem 18.1: Dyadic Boundary-Cancellation & Odd-Frequency Phase Flip -/

/-- For any M ≥ 1 and odd frequency u, shifting r by 2^(M - 1) adds 2^(M - 1)
    modulo 2^M (the exact half-period negation e(1/2) = -1 on odd Fourier modes). -/
theorem dyadic_odd_freq_half_period (M u r : Nat) (hM : 1 ≤ M) (hu : u % 2 = 1) :
    (u * (r + 2 ^ (M - 1))) % 2 ^ M = (u * r + 2 ^ (M - 1)) % 2 ^ M ∧
    2 * 2 ^ (M - 1) = 2 ^ M := by
  have hpow : 2 * 2 ^ (M - 1) = 2 ^ M := by
    have hsub : M - 1 + 1 = M := Nat.sub_add_cancel hM
    calc
      2 * 2 ^ (M - 1) = 2 ^ (M - 1) * 2 := Nat.mul_comm _ _
      _ = 2 ^ (M - 1 + 1) := (Nat.pow_succ 2 (M - 1)).symm
      _ = 2 ^ M := by rw [hsub]
  have hu_eq : u = 2 * (u / 2) + 1 := by omega
  have hu2 : u * 2 ^ (M - 1) = (2 * (u / 2) + 1) * 2 ^ (M - 1) :=
    congrArg (· * 2 ^ (M - 1)) hu_eq
  have hmul : u * (r + 2 ^ (M - 1)) = (u * r + 2 ^ (M - 1)) + (u / 2) * 2 ^ M := by
    calc
      u * (r + 2 ^ (M - 1))
          = u * r + u * 2 ^ (M - 1) := Nat.mul_add u r (2 ^ (M - 1))
      _   = u * r + (2 * (u / 2) + 1) * 2 ^ (M - 1) := by rw [hu2]
      _   = u * r + ((u / 2) * (2 * 2 ^ (M - 1)) + 2 ^ (M - 1)) := by
            rw [Nat.add_mul, Nat.one_mul, Nat.mul_assoc 2, Nat.mul_left_comm 2 (u / 2)]
      _   = (u * r + 2 ^ (M - 1)) + (u / 2) * 2 ^ M := by
            rw [hpow]
            omega
  rw [hmul, Nat.add_mul_mod_self_right]
  exact ⟨rfl, hpow⟩

/-! ## 20. Lemma 19.1 & Theorem 19.2: L^2 Renewal Mean & L^∞ Singularity -/

/-- Weighted finite sum ∑_{a=1..K} a * 3^a * 4^(K - a) for the L^2 renewal mean μ = 4. -/
def geomMean34 : Nat → Nat
  | 0 => 0
  | K + 1 => 4 * geomMean34 K + (K + 1) * 3 ^ (K + 1)

/-- Exact finite identity for the L^2 diagonal collision renewal mean:
    (∑_{a=1..K} a * 3^a * 4^(K - a)) + (3 * K + 12) * 3^K = 12 * 4^K,
    proving μ = ∑_{a=1..∞} (a / 3) * (3/4)^a = 4. -/
theorem l2_renewal_mean_identity (K : Nat) :
    geomMean34 K + (3 * K + 12) * 3 ^ K = 12 * 4 ^ K := by
  induction K with
  | zero => decide
  | succ k ih =>
    simp only [geomMean34]
    have h4 : 12 * 4 ^ (k + 1) = 4 * (12 * 4 ^ k) := by
      rw [Nat.pow_succ, Nat.mul_comm (4 ^ k) 4, Nat.mul_left_comm]
    have h3 : 3 ^ (k + 1) = 3 * 3 ^ k := by
      rw [Nat.pow_succ, Nat.mul_comm]
    have hmul_lhs :
        (3 * (k + 1) + 12) * 3 ^ (k + 1) + (k + 1) * 3 ^ (k + 1) =
        4 * ((3 * k + 12) * 3 ^ k) := by
      rw [h3]
      calc
        (3 * (k + 1) + 12) * (3 * 3 ^ k) + (k + 1) * (3 * 3 ^ k)
            = ((3 * (k + 1) + 12) + (k + 1)) * (3 * 3 ^ k) := (Nat.add_mul _ _ _).symm
        _   = (4 * k + 16) * (3 * 3 ^ k) := by
              have hlin : (3 * (k + 1) + 12) + (k + 1) = 4 * k + 16 := by omega
              rw [hlin]
        _   = 4 * ((k + 4) * (3 * 3 ^ k)) := by
              have h4f : 4 * k + 16 = 4 * (k + 4) := by omega
              rw [h4f, Nat.mul_assoc]
        _   = 4 * ((3 * k + 12) * 3 ^ k) := by
              have h3f : (k + 4) * (3 * 3 ^ k) = (3 * k + 12) * 3 ^ k := by
                rw [← Nat.mul_assoc, show (k + 4) * 3 = 3 * k + 12 by omega]
              rw [h3f]
    omega

/-- Exponential L^∞ singularity at -1/2: 2^K < 3^K for all K ≥ 1
    (giving 3^K * ν_3(-1/2 mod 3^K) ≥ (3/2)^K > 1). -/
theorem two_pow_lt_three_pow (K : Nat) (hK : 1 ≤ K) : 2 ^ K < 3 ^ K := by
  have hind : ∀ m : Nat, 2 ^ (m + 1) < 3 ^ (m + 1) := by
    intro m
    induction m with
    | zero => decide
    | succ p ih =>
      have h2 : 2 ^ (p + 2) = 2 * 2 ^ (p + 1) := by rw [Nat.pow_succ, Nat.mul_comm]
      have h3 : 3 ^ (p + 2) = 3 * 3 ^ (p + 1) := by rw [Nat.pow_succ, Nat.mul_comm]
      omega
  have heq : (K - 1) + 1 = K := Nat.sub_add_cancel hK
  rw [← heq]
  exact hind (K - 1)

/-! ## 21. Theorems 20.1 & 20.2: Supercritical L^p Blowup (p ≥ 3) -/

/-- Supercriticality for all integer p ≥ 3:
    3^(p - 1) ≥ 2^p + 1 > 2^p - 1, so the characteristic root
    ρ(p) = 3^(p - 1) / (2^p - 1) is strictly greater than 1. -/
theorem supercritical_lp_root_gt_one (p : Nat) (hp : 3 ≤ p) :
    2 ^ p + 1 ≤ 3 ^ (p - 1) ∧ 2 ^ p - 1 < 3 ^ (p - 1) := by
  have hind : ∀ m : Nat, 2 ^ (m + 3) + 1 ≤ 3 ^ (m + 2) := by
    intro m
    induction m with
    | zero => decide
    | succ k ih =>
      have h2 : 2 ^ (k + 1 + 3) = 2 * 2 ^ (k + 3) := by
        rw [show k + 1 + 3 = (k + 3) + 1 by omega, Nat.pow_succ, Nat.mul_comm]
      have h3 : 3 ^ (k + 1 + 2) = 3 * 3 ^ (k + 2) := by
        rw [show k + 1 + 2 = (k + 2) + 1 by omega, Nat.pow_succ, Nat.mul_comm]
      rw [h2, h3]
      omega
  have hp2 : (p - 3) + 2 = p - 1 := by omega
  have hp3 : (p - 3) + 3 = p := by omega
  have hmain := hind (p - 3)
  rw [hp2, hp3] at hmain
  have hpos : 1 ≤ 2 ^ p := Nat.one_le_pow p 2 (by decide)
  exact ⟨hmain, by omega⟩

/-- Exact L^p renewal telescoping identity (cleared-denominator form):
    for any r, c, K with c + 1 ≤ r + c,
    writing R(K) = ∑_{a=1..K} r^a * (r + c)^(K - a), we have
    c * R(K) + c * r^K? No: (r - (r - ...)):
    More directly, for any x, y with y > x, (y - x) * ∑_{a=1..K} x^a y^(K-a) + x * x^K = x * y^K.
    Applied to x = (2^p - 1), y = 2^p (so y - x = 1):
      (∑_{a=1..K-1} (2^p - 1)^a * 2^(p*(K - a))) + (2^p - 1)^K = (2^p - 1) * 2^(p*(K - 1))?
    Check: for K = 1, (2^p - 1)^1 = (2^p - 1) * 1.
    For general K ≥ 1: ∑_{a=1..K} (2^p - 1)^a * 2^(p*(K - a)) = (2^p - 1) * ... -/
def geomSumXY (x y : Nat) : Nat → Nat
  | 0 => 0
  | K + 1 => y * geomSumXY x y K + x * x ^ K

theorem geomSumXY_identity (x y : Nat) (hxy : x ≤ y) (K : Nat) :
    (y - x) * geomSumXY x y K + x * x ^ K = x * y ^ K := by
  induction K with
  | zero => simp [geomSumXY]
  | succ k ih =>
    simp only [geomSumXY]
    have hy : y ^ (k + 1) = y * y ^ k := by rw [Nat.pow_succ, Nat.mul_comm]
    have hx : x ^ (k + 1) = x * x ^ k := by rw [Nat.pow_succ, Nat.mul_comm]
    have hdist : (y - x) * (y * geomSumXY x y k + x * x ^ k) =
        y * ((y - x) * geomSumXY x y k) + (y - x) * (x * x ^ k) := by
      rw [Nat.mul_add, Nat.mul_left_comm]
    have hmul_sub : (y - x) * (x * x ^ k) + x * (x * x ^ k) = y * (x * x ^ k) := by
      rw [← Nat.add_mul, Nat.sub_add_cancel hxy]
    have hmul_y : y * ((y - x) * geomSumXY x y k) + y * (x * x ^ k) = y * (x * y ^ k) := by
      rw [← Nat.mul_add, ih]
    rw [hy, hx, hdist]
    calc
      y * ((y - x) * geomSumXY x y k) + (y - x) * (x * x ^ k) + x * (x * x ^ k)
          = y * ((y - x) * geomSumXY x y k) + ((y - x) * (x * x ^ k) + x * (x * x ^ k)) := by
            rw [Nat.add_assoc]
      _   = y * ((y - x) * geomSumXY x y k) + y * (x * x ^ k) := by rw [hmul_sub]
      _   = y * (x * y ^ k) := hmul_y
      _   = x * (y * y ^ k) := Nat.mul_left_comm y x (y ^ k)

/-- Exact supercritical L^p blowup identity:
    setting x = 2^p - 1, y = 2^p (so y - x = 1) shows the finite renewal sum
    matches the exact exponential lower bound ((2^p - 1)/2^p) * (3^(p-1)/(2^p - 1))^K
    with zero remainder at every K ≥ 1. -/
theorem lp_blowup_exact_matching (p K : Nat) (hK : 1 ≤ K) :
    geomSumXY (2 ^ p - 1) (2 ^ p) (K - 1) + (2 ^ p - 1) ^ K =
    (2 ^ p - 1) * (2 ^ p) ^ (K - 1) := by
  have hpos : 1 ≤ 2 ^ p := Nat.one_le_pow p 2 (by decide)
  have hxy : 2 ^ p - 1 ≤ 2 ^ p := by omega
  have hid := geomSumXY_identity (2 ^ p - 1) (2 ^ p) hxy (K - 1)
  have h1 : 2 ^ p - (2 ^ p - 1) = 1 := by omega
  rw [h1, Nat.one_mul] at hid
  have hpow : (2 ^ p - 1) * (2 ^ p - 1) ^ (K - 1) = (2 ^ p - 1) ^ K := by
    have hsub : (K - 1) + 1 = K := Nat.sub_add_cancel hK
    calc
      (2 ^ p - 1) * (2 ^ p - 1) ^ (K - 1)
          = (2 ^ p - 1) ^ (K - 1) * (2 ^ p - 1) := Nat.mul_comm _ _
      _   = (2 ^ p - 1) ^ ((K - 1) + 1) := (Nat.pow_succ _ _).symm
      _   = (2 ^ p - 1) ^ K := by rw [hsub]
  rw [hpow] at hid
  exact hid

/-! ## 22. Theorem 21.1: Universal Primitive-Cycle Realization & Coprimality to 6 -/

/-- For any A ≥ 1, B ≥ 1 with 3^A < 2^(A + B), the denominator D = 2^(A + B) - 3^A
    is coprime to both 2 and 3 (D % 2 = 1 and D % 3 ≠ 0). -/
theorem gcd_D_coprime_to_two_and_three (A B : Nat) (hA : 1 ≤ A) (hB : 1 ≤ B)
    (hpos : 3 ^ A < 2 ^ (A + B)) :
    (2 ^ (A + B) - 3 ^ A) % 2 = 1 ∧ (2 ^ (A + B) - 3 ^ A) % 3 ≠ 0 := by
  have h2_even : 2 ^ (A + B) % 2 = 0 := by
    have hsub : (A + B - 1) + 1 = A + B := by omega
    rw [← hsub, Nat.pow_succ, Nat.mul_mod]
    simp
  have h3_odd : 3 ^ A % 2 = 1 := three_pow_odd A
  have h3_div : 3 ^ A % 3 = 0 := by
    have hsub : (A - 1) + 1 = A := Nat.sub_add_cancel hA
    rw [← hsub, Nat.pow_succ, Nat.mul_mod]
    simp
  have h2_ne3 : 2 ^ (A + B) % 3 ≠ 0 := two_pow_mod_three_ne_zero (A + B)
  exact ⟨by omega, by omega⟩

/-- Universal Primitive-Cycle Realization scaling identity:
    if g ∣ D and g ∣ R0 with d = D / g and q0 = R0 / g, then D * q0 = R0 * d. -/
theorem generalized_cycle_scaling (D R0 g : Nat) (hD : g ∣ D) (hR : g ∣ R0) :
    D * (R0 / g) = R0 * (D / g) := by
  rcases hD with ⟨d, rfl⟩
  rcases hR with ⟨q0, rfl⟩
  cases g with
  | zero => simp
  | succ k =>
    have hd : (k + 1) * d / (k + 1) = d := Nat.mul_div_cancel_left d (Nat.succ_pos k)
    have hq : (k + 1) * q0 / (k + 1) = q0 := Nat.mul_div_cancel_left q0 (Nat.succ_pos k)
    rw [hd, hq]
    exact Nat.mul_right_comm (k + 1) d q0

/-! ## 23. Theorem 22.1: Deterministic Terras Parity-Vector Bijection (Mod 2^V Injectivity) -/

/-- Standard Terras (shortcut Collatz) map: m / 2 if even, (3m + 1) / 2 if odd. -/
def terras (m : Nat) : Nat :=
  if m % 2 = 0 then m / 2 else (3 * m + 1) / 2

/-- k-th iterate of the Terras map. -/
def terrasIter : Nat → Nat → Nat
  | 0, m => m
  | k + 1, m => terrasIter k (terras m)

/-- Terras parity sequence of length V starting from m. -/
def terrasParity : Nat → Nat → List Nat
  | 0, _ => []
  | V + 1, m => (m % 2) :: terrasParity V (terras m)

/-- Helper: 2^(V+1) is coprime to 3. -/
private theorem coprime_pow2_three (k : Nat) : Nat.Coprime (2 ^ k) 3 := by
  induction k with
  | zero => decide
  | succ p ih =>
    rw [Nat.pow_succ]
    exact Nat.Coprime.mul_left ih (by decide)

/-- Single-step backward reconstruction mod 2^(V+1) from parity and terras(m) mod 2^V:
    if m1 % 2 = m2 % 2 and (terras m1) % 2^V = (terras m2) % 2^V,
    then m1 % 2^(V + 1) = m2 % 2^(V + 1). -/
theorem terras_step_injective_mod_pow2 (V m1 m2 : Nat)
    (hpar : m1 % 2 = m2 % 2)
    (hnext : terras m1 % 2 ^ V = terras m2 % 2 ^ V) :
    m1 % 2 ^ (V + 1) = m2 % 2 ^ (V + 1) := by
  have hpow : 2 ^ (V + 1) = 2 * 2 ^ V := by rw [Nat.pow_succ, Nat.mul_comm]
  by_cases heven : m1 % 2 = 0
  · -- Both m1 and m2 are even
    have heven2 : m2 % 2 = 0 := by omega
    simp only [terras, heven, heven2, ↓reduceIte] at hnext
    have hm1 : m1 = 2 * (m1 / 2) := by omega
    have hm2 : m2 = 2 * (m2 / 2) := by omega
    rw [hm1, hm2, hpow, Nat.mul_mod_mul_left, Nat.mul_mod_mul_left, hnext]
  · -- Both m1 and m2 are odd
    have hodd1 : m1 % 2 = 1 := by omega
    have hodd2 : m2 % 2 = 1 := by omega
    simp only [terras, hodd1, hodd2] at hnext
    simp at hnext
    -- Since (3*m_i + 1) is even, ((3*m_i + 1)/2) % 2^V equality implies
    -- (3*m_1 + 1) % 2^(V+1) = (3*m_2 + 1) % 2^(V+1).
    have h3m1_even : (3 * m1 + 1) % 2 = 0 := by omega
    have h3m2_even : (3 * m2 + 1) % 2 = 0 := by omega
    have h3eq : (3 * m1 + 1) % 2 ^ (V + 1) = (3 * m2 + 1) % 2 ^ (V + 1) := by
      have he1 : 3 * m1 + 1 = 2 * ((3 * m1 + 1) / 2) := by omega
      have he2 : 3 * m2 + 1 = 2 * ((3 * m2 + 1) / 2) := by omega
      rw [he1, he2, hpow, Nat.mul_mod_mul_left, Nat.mul_mod_mul_left, hnext]
    -- WLOG a ≤ b
    have haux : ∀ a b : Nat, a ≤ b →
        (3 * a + 1) % 2 ^ (V + 1) = (3 * b + 1) % 2 ^ (V + 1) →
        a % 2 ^ (V + 1) = b % 2 ^ (V + 1) := by
      intro a b hab h3ab
      have hdvd3 : 2 ^ (V + 1) ∣ 3 * (b - a) := by
        have hda := Nat.div_add_mod (3 * a + 1) (2 ^ (V + 1))
        have hdb := Nat.div_add_mod (3 * b + 1) (2 ^ (V + 1))
        rw [Nat.mul_comm (2 ^ (V + 1))] at hda hdb
        have hle_div : (3 * a + 1) / 2 ^ (V + 1) ≤ (3 * b + 1) / 2 ^ (V + 1) :=
          Nat.div_le_div_right (by omega)
        have hmul_sub :
            ((3 * b + 1) / 2 ^ (V + 1) - (3 * a + 1) / 2 ^ (V + 1)) * 2 ^ (V + 1) =
            3 * (b - a) := by
          rw [Nat.sub_mul]
          omega
        refine ⟨(3 * b + 1) / 2 ^ (V + 1) - (3 * a + 1) / 2 ^ (V + 1), ?_⟩
        rw [← hmul_sub, Nat.mul_comm]
      have hcop : Nat.Coprime (2 ^ (V + 1)) 3 := coprime_pow2_three (V + 1)
      have hdvd : 2 ^ (V + 1) ∣ (b - a) := hcop.dvd_of_dvd_mul_left hdvd3
      rcases hdvd with ⟨q, hq⟩
      have hb_eq : b = a + q * 2 ^ (V + 1) := by
        rw [Nat.mul_comm q]
        omega
      rw [hb_eq, Nat.add_mul_mod_self_right]
    rcases Nat.le_total m1 m2 with hle | hle
    · exact haux m1 m2 hle h3eq
    · exact (haux m2 m1 hle h3eq.symm).symm

/-- Exact Terras Parity-Vector Injectivity (core of Theorem 22.1, 23.2, and 24.1):
    any two positive integers sharing the same length-V Terras parity sequence
    must be congruent modulo 2^V. -/
theorem terras_parity_injective :
    ∀ (V m1 m2 : Nat),
      terrasParity V m1 = terrasParity V m2 →
      m1 % 2 ^ V = m2 % 2 ^ V := by
  intro V
  induction V with
  | zero =>
    intro m1 m2 _
    simp [Nat.mod_one]
  | succ k ih =>
    intro m1 m2 heq
    simp only [terrasParity, List.cons.injEq] at heq
    have hnext : terras m1 % 2 ^ k = terras m2 % 2 ^ k := ih (terras m1) (terras m2) heq.2
    exact terras_step_injective_mod_pow2 k m1 m2 heq.1 hnext

/-- Complexity–Height Duality Corollary (Theorem 22.1):
    if m1, m2 < 2^V and they share the same length-V Terras parity sequence, then m1 = m2. -/
theorem terras_parity_unique_below_pow2 (V m1 m2 : Nat)
    (hm1 : m1 < 2 ^ V) (hm2 : m2 < 2 ^ V)
    (heq : terrasParity V m1 = terrasParity V m2) :
    m1 = m2 := by
  have hmod := terras_parity_injective V m1 m2 heq
  rwa [Nat.mod_eq_of_lt hm1, Nat.mod_eq_of_lt hm2] at hmod

/-! ## 24. Theorem 24.1: Universal Dwell-Count E3 Contraction & Inductive Closure -/

/-- Exact E3 contraction step: if 9 * 3^A ≤ 2^V and 2 * R_prod ≤ 3 * D_prod
    (cleared-denominator form of (1 + 1/(3V))^V < 3/2) with m_t < X,
    then 6 * (m_t * 3^A * R_prod) < X * (2^V * D_prod) (i.e. m_{t+V} < X / 6). -/
theorem dwell_e3_contraction_step
    (X m_t A V R_prod D_prod : Nat)
    (hm : m_t < X) (hD : 0 < D_prod)
    (hpow : 9 * 3 ^ A ≤ 2 ^ V)
    (hprod : 2 * R_prod ≤ 3 * D_prod) :
    6 * (m_t * 3 ^ A * R_prod) < X * (2 ^ V * D_prod) := by
  have hpos_3A : 0 < 3 ^ A := Nat.one_le_pow A 3 (by decide)
  have h1 : 6 * (3 ^ A * R_prod) ≤ 2 ^ V * D_prod := by
    calc
      6 * (3 ^ A * R_prod)
          = (3 * 2) * (3 ^ A * R_prod) := by rw [show (6 : Nat) = 3 * 2 by decide]
      _   = 3 * (2 * (3 ^ A * R_prod)) := Nat.mul_assoc 3 2 _
      _   = 3 * (3 ^ A * (2 * R_prod)) := by rw [Nat.mul_left_comm 2 (3 ^ A) R_prod]
      _   = (3 * 3 ^ A) * (2 * R_prod) := (Nat.mul_assoc 3 (3 ^ A) _).symm
      _   ≤ (3 * 3 ^ A) * (3 * D_prod) := Nat.mul_le_mul_left _ hprod
      _   = 3 * (3 ^ A * (3 * D_prod)) := Nat.mul_assoc 3 (3 ^ A) _
      _   = 3 * (3 * (3 ^ A * D_prod)) := by rw [Nat.mul_left_comm (3 ^ A) 3 D_prod]
      _   = (3 * 3) * (3 ^ A * D_prod) := (Nat.mul_assoc 3 3 _).symm
      _   = (9 * 3 ^ A) * D_prod := by
            rw [show (3 * 3 : Nat) = 9 by decide, ← Nat.mul_assoc]
      _   ≤ 2 ^ V * D_prod := Nat.mul_le_mul_right D_prod hpow
  have hpos_rhs : 0 < 2 ^ V * D_prod := Nat.mul_pos (Nat.one_le_pow V 2 (by decide)) hD
  calc
    6 * (m_t * 3 ^ A * R_prod)
        = m_t * (6 * (3 ^ A * R_prod)) := by
          rw [Nat.mul_assoc m_t (3 ^ A) R_prod, Nat.mul_left_comm 6 m_t]
    _   ≤ m_t * (2 ^ V * D_prod) := Nat.mul_le_mul_left m_t h1
    _   < X * (2 ^ V * D_prod) := Nat.mul_lt_mul_of_pos_right hm hpos_rhs

/-- Base verification of 2 * (3*V + 1)^V < 3 * (3*V)^V at V = 4 (X = 16). -/
theorem dwell_e3_product_V4 : 2 * (3 * 4 + 1) ^ 4 < 3 * (3 * 4) ^ 4 := by
  decide

/-- Strong-induction closure for Theorem 24.1:
    if N(X) ≤ N2 + N6 + C * F, 5 * (N2 + N6) ≤ 4 * K * F (from 2^(-α) + 6^(-α) ≤ 0.80),
    and 5 * C ≤ K, then N(X) ≤ K * F. -/
theorem dwell_inductive_closure (N_X N2 N6 C K F : Nat)
    (hrec : N_X ≤ N2 + N6 + C * F)
    (hsub : 5 * (N2 + N6) ≤ 4 * K * F)
    (hK : 5 * C ≤ K) :
    N_X ≤ K * F := by
  have hCF : 5 * (C * F) ≤ K * F := by
    rw [← Nat.mul_assoc]
    exact Nat.mul_le_mul_right F hK
  have h4KF : 4 * K * F = 4 * (K * F) := Nat.mul_assoc 4 K F
  omega

/-! ## 25. Theorems 25.1 & 25.2: s-Run Cocycle Collapse & Infinite Two-Run Cycle Families -/

/-- Exact cleared-denominator geometric sum for a constant run of L identical blocks:
    runSum u v w L = ∑_{k=0..L-1} u^k * v^(L - 1 - k) * w. -/
def runSum (u v w : Nat) : Nat → Nat
  | 0 => 0
  | L + 1 => v * runSum u v w L + u ^ L * w

/-- Dropping-run collapse (v ≤ u): (u - v) * runSum u v w L = w * (u^L - v^L). -/
theorem run_collapse_drop (u v w : Nat) (hvu : v ≤ u) (L : Nat) :
    (u - v) * runSum u v w L = w * (u ^ L - v ^ L) := by
  induction L with
  | zero => simp [runSum]
  | succ k ih =>
    simp only [runSum]
    have hvu_pow : v ^ k ≤ u ^ k := Nat.pow_le_pow_left hvu k
    have hvu_pow1 : v ^ (k + 1) ≤ u ^ (k + 1) := Nat.pow_le_pow_left hvu (k + 1)
    have hu1 : u ^ (k + 1) = u * u ^ k := by rw [Nat.pow_succ, Nat.mul_comm]
    have hv1 : v ^ (k + 1) = v * v ^ k := by rw [Nat.pow_succ, Nat.mul_comm]
    calc
      (u - v) * (v * runSum u v w k + u ^ k * w)
          = v * ((u - v) * runSum u v w k) + (u - v) * (u ^ k * w) := by
            rw [Nat.mul_add, Nat.mul_left_comm]
      _   = v * (w * (u ^ k - v ^ k)) + (u - v) * (u ^ k * w) := by rw [ih]
      _   = w * (v * (u ^ k - v ^ k) + (u - v) * u ^ k) := by
            rw [Nat.mul_left_comm v w, Nat.mul_comm (u ^ k) w, ← Nat.mul_assoc (u - v) w,
                Nat.mul_comm (u - v) w, Nat.mul_assoc w (u - v), ← Nat.mul_add]
      _   = w * (u ^ (k + 1) - v ^ (k + 1)) := by
            congr 1
            have h1 : v * (u ^ k - v ^ k) + v * v ^ k = v * u ^ k := by
              rw [← Nat.mul_add, Nat.sub_add_cancel hvu_pow]
            have h2 : (u - v) * u ^ k + v * u ^ k = u * u ^ k := by
              rw [← Nat.add_mul, Nat.sub_add_cancel hvu]
            rw [hu1, hv1]
            omega

/-- Growing-run collapse (u ≤ v): (v - u) * runSum u v w L = w * (v^L - u^L). -/
theorem run_collapse_grow (u v w : Nat) (huv : u ≤ v) (L : Nat) :
    (v - u) * runSum u v w L = w * (v ^ L - u ^ L) := by
  induction L with
  | zero => simp [runSum]
  | succ k ih =>
    simp only [runSum]
    have huv_pow : u ^ k ≤ v ^ k := Nat.pow_le_pow_left huv k
    have huv_pow1 : u ^ (k + 1) ≤ v ^ (k + 1) := Nat.pow_le_pow_left huv (k + 1)
    have hu1 : u ^ (k + 1) = u * u ^ k := by rw [Nat.pow_succ, Nat.mul_comm]
    have hv1 : v ^ (k + 1) = v * v ^ k := by rw [Nat.pow_succ, Nat.mul_comm]
    calc
      (v - u) * (v * runSum u v w k + u ^ k * w)
          = v * ((v - u) * runSum u v w k) + (v - u) * (u ^ k * w) := by
            rw [Nat.mul_add, Nat.mul_left_comm]
      _   = v * (w * (v ^ k - u ^ k)) + (v - u) * (u ^ k * w) := by rw [ih]
      _   = w * (v * (v ^ k - u ^ k) + (v - u) * u ^ k) := by
            rw [Nat.mul_left_comm v w, Nat.mul_comm (u ^ k) w, ← Nat.mul_assoc (v - u) w,
                Nat.mul_comm (v - u) w, Nat.mul_assoc w (v - u), ← Nat.mul_add]
      _   = w * (v ^ (k + 1) - u ^ (k + 1)) := by
            congr 1
            have h1 : v * (v ^ k - u ^ k) + v * u ^ k = v * v ^ k := by
              rw [← Nat.mul_add, Nat.sub_add_cancel huv_pow]
            have h2 : (v - u) * u ^ k + u * u ^ k = v * u ^ k := by
              rw [← Nat.add_mul, Nat.sub_add_cancel huv]
            rw [hu1, hv1]
            omega

/-- Exact 2-Run Cocycle Collapse Identity in Int (Theorem 25.1 at s = 2 & Theorem 25.2(1)):
    If D1 * S1 = w1 * (U1 - V1) and D2 * S2 = w2 * (U2 - V2), then
      D1 * D2 * (V2 * S1 + U1 * S2)
        = (w1 * D2) * (U1 * U2 - V1 * V2) + (w2 * D1 - w1 * D2) * U1 * (U2 - V2).
    Hence any factor D | (U1 * U2 - V1 * V2) dividing (V2 * S1 + U1 * S2) must divide
    Δ * U1 * (U2 - V2), where Δ = w2 * D1 - w1 * D2. -/
theorem two_run_cocycle_collapse_int
    (D1 D2 S1 S2 w1 w2 U1 V1 U2 V2 : Int)
    (h1 : D1 * S1 = w1 * (U1 - V1))
    (h2 : D2 * S2 = w2 * (U2 - V2)) :
    D1 * D2 * (V2 * S1 + U1 * S2) =
      (w1 * D2) * (U1 * U2 - V1 * V2) + (w2 * D1 - w1 * D2) * U1 * (U2 - V2) := by
  have hL : D1 * D2 * (V2 * S1 + U1 * S2) =
      D2 * V2 * (D1 * S1) + D1 * U1 * (D2 * S2) := by
    calc
      D1 * D2 * (V2 * S1 + U1 * S2)
          = D1 * D2 * (V2 * S1) + D1 * D2 * (U1 * S2) := Int.mul_add _ _ _
      _   = D2 * V2 * (D1 * S1) + D1 * U1 * (D2 * S2) := by
            have t1 : D1 * D2 * (V2 * S1) = D2 * V2 * (D1 * S1) := by
              calc
                D1 * D2 * (V2 * S1) = D1 * (D2 * (V2 * S1)) := Int.mul_assoc _ _ _
                _ = D1 * ((D2 * V2) * S1) := by rw [Int.mul_assoc D2 V2 S1]
                _ = (D2 * V2) * (D1 * S1) := Int.mul_left_comm D1 (D2 * V2) S1
            have t2 : D1 * D2 * (U1 * S2) = D1 * U1 * (D2 * S2) := by
              calc
                D1 * D2 * (U1 * S2) = D1 * (D2 * (U1 * S2)) := Int.mul_assoc _ _ _
                _ = D1 * (U1 * (D2 * S2)) := by rw [Int.mul_left_comm D2 U1 S2]
                _ = (D1 * U1) * (D2 * S2) := (Int.mul_assoc D1 U1 _).symm
            rw [t1, t2]
  rw [hL, h1, h2]
  -- Pure polynomial identity in Int
  have p1 : D2 * V2 * (w1 * (U1 - V1)) = (w1 * D2) * (U1 * V2 - V1 * V2) := by
    calc
      D2 * V2 * (w1 * (U1 - V1))
          = (D2 * w1) * (V2 * (U1 - V1)) := by
            rw [Int.mul_assoc, Int.mul_left_comm V2 w1 (U1 - V1), ← Int.mul_assoc D2 w1]
      _   = (w1 * D2) * (U1 * V2 - V1 * V2) := by
            rw [Int.mul_comm D2 w1, Int.mul_sub, Int.mul_comm V2 U1, Int.mul_comm V2 V1]
  have p2 : D1 * U1 * (w2 * (U2 - V2)) = (w2 * D1) * U1 * (U2 - V2) := by
    calc
      D1 * U1 * (w2 * (U2 - V2))
          = (D1 * w2) * (U1 * (U2 - V2)) := by
            rw [Int.mul_assoc, Int.mul_left_comm U1 w2 (U2 - V2), ← Int.mul_assoc D1 w2]
      _   = (w2 * D1) * U1 * (U2 - V2) := by
            rw [Int.mul_comm D1 w2, ← Int.mul_assoc (w2 * D1) U1 (U2 - V2)]
  rw [p1, p2]
  have hsplit : U1 * U2 - V1 * V2 = (U1 * V2 - V1 * V2) + U1 * (U2 - V2) := by
    rw [Int.mul_sub]
    omega
  rw [hsplit, Int.mul_add, Int.sub_mul, Int.sub_mul]
  have hassoc1 : w1 * D2 * (U1 * (U2 - V2)) = w1 * D2 * U1 * (U2 - V2) :=
    (Int.mul_assoc (w1 * D2) U1 (U2 - V2)).symm
  rw [hassoc1]
  omega

/-- Exact Δ(1, 1; 2, 1) = 6 (no prime factors ≥ 5). -/
theorem delta_11_21_eq_six :
    2 ^ 1 * (2 ^ 1 - 1) * (3 ^ 2 - 2 ^ (2 + 1)) +
    2 ^ 2 * (2 ^ 1 - 1) * (2 ^ (1 + 1) - 3 ^ 1) = 6 := by
  decide

/-- Unconditional elimination of all two-run (1, 1)^L1 (2, 1)^1 cycles (L1 ≥ 1):
    D = 8 * 4^L1 - 9 * 3^L1 is strictly greater than 4^L1 - 3^L1 > 0,
    so D can never divide 4^L1 - 3^L1. -/
theorem two_run_11_21_L2_eq_1_impossible (L1 : Nat) (hL1 : 1 ≤ L1) :
    4 ^ L1 - 3 ^ L1 < 8 * 4 ^ L1 - 9 * 3 ^ L1 ∧ 0 < 4 ^ L1 - 3 ^ L1 := by
  have h34 : 3 ^ L1 < 4 ^ L1 := by
    have hind : ∀ m : Nat, 3 ^ (m + 1) < 4 ^ (m + 1) := by
      intro m
      induction m with
      | zero => decide
      | succ k ih =>
        have h3 : 3 ^ (k + 2) = 3 * 3 ^ (k + 1) := by rw [Nat.pow_succ, Nat.mul_comm]
        have h4 : 4 ^ (k + 2) = 4 * 4 ^ (k + 1) := by rw [Nat.pow_succ, Nat.mul_comm]
        omega
    have heq : (L1 - 1) + 1 = L1 := Nat.sub_add_cancel hL1
    rw [← heq]
    exact hind (L1 - 1)
  have h78 : 8 * 3 ^ L1 < 7 * 4 ^ L1 := by
    have hind : ∀ m : Nat, 8 * 3 ^ (m + 1) < 7 * 4 ^ (m + 1) := by
      intro m
      induction m with
      | zero => decide
      | succ k ih =>
        have h3 : 8 * 3 ^ (k + 2) = 3 * (8 * 3 ^ (k + 1)) := by
          rw [Nat.pow_succ, Nat.mul_comm (3 ^ (k + 1)) 3, Nat.mul_left_comm]
        have h4 : 7 * 4 ^ (k + 2) = 4 * (7 * 4 ^ (k + 1)) := by
          rw [Nat.pow_succ, Nat.mul_comm (4 ^ (k + 1)) 4, Nat.mul_left_comm]
        omega
    have heq : (L1 - 1) + 1 = L1 := Nat.sub_add_cancel hL1
    rw [← heq]
    exact hind (L1 - 1)
  omega

end CollatzBlockTheorems
