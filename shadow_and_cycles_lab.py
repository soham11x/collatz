"""
Innovative probes into the Collatz Block-Exchange Operator E:
    E(2^a * q - 1) = (3^a * q - 1) / 2^b

Experiments:
  A. Negative-cycle shadow escape: track n = 2^M - c (c in {1, 5, 17}) as M grows
     to see how the 2^M buffer burns out and how fast the post-crash orbit collapses.
  B. Exact q-machine identity: 2^(a_{k+1} + b_k) * q_{k+1} = 3^(a_k) * q_k + (2^(b_k) - 1)
     and testing whether any 3-block positive cycle exists for small (a_i, b_i).
  C. Exact 2-adic / 3-adic coupled residue graph: find the worst-case (highest drift)
     cycles in Z / (2^M * 3^K) Z to see which shadows block a local Lyapunov function.
"""

from __future__ import annotations

import math

THRESHOLD = math.log2(1.5)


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


def experiment_shadow_escape() -> None:
    print("=== A. Negative-Cycle Shadow Escape (n = 2^M - c) ===")
    for c in [1, 5, 17]:
        print(f"\n--- Shadow of -{c} ---")
        for M in [12, 24, 40, 64, 100]:
            n0 = (1 << M) - c
            n = n0
            blocks = 0
            peak = n0
            peak_block = 0
            drop_below_block = None
            sum_a = 0
            sum_b = 0
            while n > 1:
                a, q, b, nxt = block_step(n)
                blocks += 1
                sum_a += a
                sum_b += b
                if nxt > peak:
                    peak = nxt
                    peak_block = blocks
                if drop_below_block is None and nxt < n0:
                    drop_below_block = blocks
                n = nxt
            peak_bits_gain = math.log2(peak) - math.log2(n0)
            print(
                f"  M={M:>3} | peak_gain=+{peak_bits_gain:>6.2f} bits (at block {peak_block:>2}) "
                f"| drop<n0 at block {str(drop_below_block):>3} | total={blocks:>3} blocks "
                f"| b/a={sum_b/sum_a:.4f}"
            )


def experiment_three_block_cycles(max_ab: int = 5) -> None:
    """
    Search all 3-block cycles (a1,b1)->(a2,b2)->(a3,b3) with 1 <= a_i, b_i <= max_ab.
    Exact equation:
      (2^(A+B) - 3^A) * n0 =
          3^(a2+a3)*(3^a1 - 2^a1)
        + 2^(a1+b1)*3^a3*(3^a2 - 2^a2)
        + 2^(a1+b1+a2+b2)*(3^a3 - 2^a3)
    """
    print(f"\n=== B. Exact 3-Block Cycle Search (1 <= a_i, b_i <= {max_ab}) ===")
    found = set()
    p2 = [1 << i for i in range(6 * max_ab + 2)]
    p3 = [3 ** i for i in range(3 * max_ab + 2)]

    for a1 in range(1, max_ab + 1):
        for b1 in range(1, max_ab + 1):
            for a2 in range(1, max_ab + 1):
                for b2 in range(1, max_ab + 1):
                    for a3 in range(1, max_ab + 1):
                        for b3 in range(1, max_ab + 1):
                            A = a1 + a2 + a3
                            B = b1 + b2 + b3
                            denom = p2[A + B] - p3[A]
                            if denom == 0:
                                continue
                            rhs = (
                                p3[a2 + a3] * (p3[a1] - p2[a1])
                                + p2[a1 + b1] * p3[a3] * (p3[a2] - p2[a2])
                                + p2[a1 + b1 + a2 + b2] * (p3[a3] - p2[a3])
                            )
                            if rhs % denom != 0:
                                continue
                            n0 = rhs // denom
                            if n0 % 2 == 0 or n0 == -1:
                                continue
                            ra1, _, rb1, n1 = block_step(n0)
                            if ra1 != a1 or rb1 != b1 or n1 == -1:
                                continue
                            ra2, _, rb2, n2 = block_step(n1)
                            if ra2 != a2 or rb2 != b2 or n2 == -1:
                                continue
                            ra3, _, rb3, n3 = block_step(n2)
                            if ra3 == a3 and rb3 == b3 and n3 == n0:
                                key = tuple(sorted([n0, n1, n2]))
                                if key not in found:
                                    found.add(key)
                                    sign = "POSITIVE" if n0 > 0 else "NEGATIVE"
                                    print(
                                        f"  [{sign}] ({n0}, {n1}, {n2}) "
                                        f"blocks=({a1},{b1})->({a2},{b2})->({a3},{b3}) "
                                        f"| B/A = {B}/{A} = {B/A:.4f}"
                                    )


def experiment_finite_quotient_obstructions() -> None:
    """
    On the odd residues mod 2^M, a single Syracuse step S is NOT well-defined
    (because dividing by 2^v loses v bits of precision), so we track the exact
    multi-valued / shift graph on odd residues mod 2^M for M = 6, 8, 10:
    Specifically, check how many odd residues mod 2^M have a guaranteed drop
    S^(k)(n) < n within k <= M steps!
    """
    print("\n=== C. Surviving Odd Residue Classes mod 2^M (Guaranteed Drop vs Open) ===")
    for M in [4, 6, 8, 10, 12, 14]:
        mod = 1 << M
        surviving = 0
        total_odds = mod // 2
        for r in range(1, mod, 2):
            # Track affine form: S^(k)(mod * t + r) = (3^m * mod * t + c) / 2^V
            # Valid as long as V <= M (so 2^V | mod)
            cur = r
            V = 0
            m = 0
            dropped = False
            while True:
                if cur % 2 == 1:
                    cur = 3 * cur + 1
                    m += 1
                v = v2(cur)
                if V + v > M:
                    break
                cur >>= v
                V += v
                # Leading coefficient is 3^m / 2^V; if 3^m < 2^V, drops for all large t!
                if (3 ** m) < (1 << V):
                    dropped = True
                    break
            if not dropped:
                surviving += 1
        frac = surviving / total_odds
        print(f"  mod 2^{M:<2} ({total_odds:>5} odd classes): {surviving:>5} survive ({frac*100:6.2f}%)")


def main() -> None:
    experiment_shadow_escape()
    experiment_three_block_cycles(max_ab=5)
    experiment_finite_quotient_obstructions()


if __name__ == "__main__":
    main()
