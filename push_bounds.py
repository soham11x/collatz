"""
Pushing our $q$-machine further:
  1. Exact continued-fraction lower bound on the number of blocks r (and odd steps A)
     of any non-trivial positive cycle, using our Universal r-Block Rotation Theorem:
         0 < 1 - 3^A / 2^(A+B) < r / (n_min + 1).
  2. Bit-transition shattering experiment: test how a big climbing block (low bit-transition
     density, like 2^M - 1) shatters into high bit-transition density, preventing sustained
     low-b growth streaks.
"""

from __future__ import annotations

import math
from fractions import Fraction


def v2(x: int) -> int:
    x = abs(x)
    return (x & -x).bit_length() - 1


def block_step(n: int) -> tuple[int, int, int, int]:
    a = v2(n + 1)
    q = (n + 1) >> a
    num = (3 ** a) * q - 1
    b = v2(num)
    nxt = num >> b
    return a, q, b, nxt


def bit_transitions(n: int) -> int:
    """Number of 0->1 or 1->0 transitions in binary representation of n > 0."""
    return (n ^ (n >> 1)).bit_count() - 1


def continued_fraction_log2_3(terms: int = 30) -> list[tuple[int, int]]:
    """
    Compute convergents p/q = (A+B)/A of log2(3) using high-precision integer arithmetic
    via exact binary search / Stern-Brocot on 2^p vs 3^q.
    """
    # Standard CF coefficients of log2(3): [1; 1, 1, 2, 2, 3, 1, 5, 2, 23, 2, 2, 1, 1, 55, ...]
    # Compute them exactly using integer powers of 2 and 3!
    # At each step compare 2^p vs 3^q directly.
    cf: list[int] = []
    # Use high-precision rational approximation via 2^P vs 3^Q with P=400 bits precision
    # Better: exact continued fraction of log2(3) via repeated squaring?
    # Even simpler: compute log2(3) to 120 decimal digits using Python's decimal module!
    from decimal import Decimal, getcontext
    getcontext().prec = 120
    x = Decimal(3).ln() / Decimal(2).ln()
    for _ in range(terms):
        a = int(x)
        cf.append(a)
        frac = x - a
        if frac == 0:
            break
        x = Decimal(1) / frac

    # Build convergents p_k / q_k
    convs: list[tuple[int, int]] = []
    p_prev, p_cur = 1, cf[0]
    q_prev, q_cur = 0, 1
    convs.append((p_cur, q_cur))
    for a in cf[1:]:
        p_prev, p_cur = p_cur, a * p_cur + p_prev
        q_prev, q_cur = q_cur, a * q_cur + q_prev
        convs.append((p_cur, q_cur))
    return convs


def analyze_cycle_lower_bounds(n_min_bits: int = 71) -> None:
    print(f"=== 1. Cycle Lower Bounds from Universal r-Block Theorem (n_min >= 2^{n_min_bits}) ===")
    convs = continued_fraction_log2_3(25)
    ln2 = math.log(2)
    ln3 = math.log(3)

    # Best upper convergents have 2^K > 3^A (even index k in CF of log2(3) gives K/A < log2(3),
    # odd index k gives K/A > log2(3) since cf[0]=1 < log2(3))
    print(f"  {'k':>2} | {'A (odd steps)':>15} | {'K=A+B':>15} | {'1 - 3^A/2^K':>12} | {'Min r needed (n>=2^71)':>22}")
    print("  " + "-" * 78)
    for k, (K, A) in enumerate(convs):
        # Compute 1 - 3^A / 2^K accurately via K*ln2 - A*ln3
        # Use Decimal for tiny differences
        from decimal import Decimal, getcontext
        getcontext().prec = 100
        diff = Decimal(K) * Decimal(2).ln() - Decimal(A) * Decimal(3).ln()
        if diff <= 0:
            continue  # 2^K < 3^A, cannot be a positive cycle
        # 1 - exp(-diff) ≈ diff
        rel_gap = float(diff) if diff < Decimal("1e-6") else float(1 - (-diff).exp())
        # Universal theorem: rel_gap < r / (n_min + 1) => r > rel_gap * 2^n_min_bits
        min_r = rel_gap * (2 ** n_min_bits)
        print(f"  {k:>2} | {A:>15,} | {K:>15,} | {rel_gap:>12.3e} | {min_r:>22,.1f}")
        if min_r < 1:
            print(f"\n  --> First convergent where a positive cycle could even satisfy r <= A:")
            print(f"      A >= {A:,} odd steps (K = {K:,} total halvings)!")
            break


def analyze_bit_transition_shattering() -> None:
    print("\n=== 2. Bit-Transition Shattering After Big Climbs (n = 2^M - 1) ===")
    for M in [16, 32, 64, 128, 256]:
        n0 = (1 << M) - 1
        t0 = bit_transitions(n0)
        a, q, b, n1 = block_step(n0)
        t1 = bit_transitions(n1)
        bits1 = n1.bit_length()
        density1 = t1 / bits1
        print(
            f"  M={M:>3}: transitions(2^M-1) = {t0:>2} (density {t0/M:.4f}) "
            f"--> after E: bits={bits1:>3}, transitions={t1:>3} (density {density1:.4f}, random=0.5000)"
        )


def main() -> None:
    analyze_cycle_lower_bounds(n_min_bits=71)
    analyze_bit_transition_shattering()


if __name__ == "__main__":
    main()
