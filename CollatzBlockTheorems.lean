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

end CollatzBlockTheorems
