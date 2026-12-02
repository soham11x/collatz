"""
Deep probe of the Base-2 <-> Base-3 Block-Exchange operator E:
    E(2^a * q - 1) = (3^a * q - 1) / 2^b

Investigates:
  1. Exact 2-block cycle equation (all integer solutions for small a1,b1,a2,b2).
  2. The 3-adic pinning identity: 3^a | (2^b * E(n) + 1), and how it interacts
     with consecutive blocks.
  3. Statistical distribution of (a, b), b/a, and longest growing streaks across
     100,000 odd integers.
"""

from __future__ import annotations

import math
from collections import Counter

THRESHOLD = math.log2(1.5)


def v2(x: int) -> int:
    x = abs(x)
    return (x & -x).bit_length() - 1


def v3(x: int) -> int:
    x = abs(x)
    c = 0
    while x > 0 and x % 3 == 0:
        x //= 3
        c += 1
    return c


def block_step(n: int) -> tuple[int, int, int, int]:
    a = v2(n + 1)
    q = (n + 1) >> a
    num = (3 ** a) * q - 1
    b = v2(num)
    nxt = num >> b
    return a, q, b, nxt


def search_two_block_cycles(max_ab: int = 12) -> None:
    """
    Derive and solve the exact 2-block cycle equation:
      Block 1: n1 = (3^a1 / 2^(a1+b1)) * n0 + (3^a1 - 2^a1) / 2^(a1+b1)
      Block 2: n0 = (3^a2 / 2^(a2+b2)) * n1 + (3^a2 - 2^a2) / 2^(a2+b2)
    Combining:
      (2^(A+B) - 3^A) * n0 = 3^a2 * (3^a1 - 2^a1) + 2^(a1+b1) * (3^a2 - 2^a2)
    where A = a1 + a2, B = b1 + b2.
    """
    print(f"=== 1. Exact 2-Block Cycle Search (1 <= a1,b1,a2,b2 <= {max_ab}) ===")
    found = set()
    for a1 in range(1, max_ab + 1):
        for b1 in range(1, max_ab + 1):
            for a2 in range(1, max_ab + 1):
                for b2 in range(1, max_ab + 1):
                    A = a1 + a2
                    B = b1 + b2
                    denom = (1 << (A + B)) - (3 ** A)
                    if denom == 0:
                        continue
                    rhs = (3 ** a2) * ((3 ** a1) - (1 << a1)) + (1 << (a1 + b1)) * ((3 ** a2) - (1 << a2))
                    if rhs % denom != 0:
                        continue
                    n0 = rhs // denom
                    if n0 % 2 == 0 or n0 == -1:
                        continue
                    # Verify that n0 actually realizes (a1, b1) then (a2, b2)
                    ra1, _, rb1, n1 = block_step(n0)
                    if ra1 != a1 or rb1 != b1 or n1 == -1:
                        continue
                    ra2, _, rb2, n2 = block_step(n1)
                    if ra2 == a2 and rb2 == b2 and n2 == n0:
                        key = tuple(sorted([n0, n1]))
                        if key not in found:
                            found.add(key)
                            sign = "POSITIVE" if n0 > 0 else "NEGATIVE"
                            print(
                                f"  [{sign}] n0={n0} ->({a1},{b1})-> n1={n1} ->({a2},{b2})-> n0 "
                                f"| B/A = {B}/{A} = {B/A:.4f}"
                            )


def probe_3adic_pinning_and_stats(limit_odd: int = 200001) -> None:
    print(f"\n=== 2. Block Statistics & 3-Adic Pinning over odd n in [3, {limit_odd}] ===")
    a_counts: Counter[int] = Counter()
    b_counts: Counter[int] = Counter()
    pair_counts: Counter[tuple[int, int]] = Counter()
    pinning_ok = 0
    total = 0
    sum_a = 0
    sum_b = 0
    sum_ab = 0
    sum_a2 = 0
    sum_b2 = 0

    for n in range(3, limit_odd + 1, 2):
        a, q, b, nxt = block_step(n)
        # Check 3-adic pinning: 3^a must divide (2^b * nxt + 1)
        if v3((1 << b) * nxt + 1) >= a:
            pinning_ok += 1
        total += 1
        a_counts[a] += 1
        b_counts[b] += 1
        if a <= 4 and b <= 4:
            pair_counts[(a, b)] += 1
        sum_a += a
        sum_b += b
        sum_ab += a * b
        sum_a2 += a * a
        sum_b2 += b * b

    mean_a = sum_a / total
    mean_b = sum_b / total
    var_a = sum_a2 / total - mean_a * mean_a
    var_b = sum_b2 / total - mean_b * mean_b
    corr = (sum_ab / total - mean_a * mean_b) / math.sqrt(var_a * var_b)

    print(f"  3-adic pinning 3^a | (2^b * E(n) + 1): {pinning_ok}/{total} (100% exact identity)")
    print(f"  Mean a = {mean_a:.4f} (theory: 2.0000), Mean b = {mean_b:.4f} (theory: 2.0000)")
    print(f"  Ratio E[b]/E[a] = {mean_b/mean_a:.4f} vs threshold log2(3/2) = {THRESHOLD:.4f}")
    print(f"  Corr(a, b) = {corr:+.5f}")
    print(f"  Expected drift per block E[a*log2(3/2) - b] = {mean_a * THRESHOLD - mean_b:+.4f} bits (shrinks ~0.83 bits/block)")


def probe_worst_growth_streaks(limit_odd: int = 50001) -> None:
    """Find the longest consecutive sequence of growing blocks (E(n) > n) in orbits."""
    print(f"\n=== 3. Worst Consecutive Growing-Block Streaks (odd n <= {limit_odd}) ===")
    best_streak = 0
    best_info = None
    best_ratio = 0.0
    best_ratio_info = None

    for start in range(3, limit_odd + 1, 2):
        n = start
        cur_streak = 0
        streak_start = n
        while n > 1:
            a, _, b, nxt = block_step(n)
            if nxt > n:
                if cur_streak == 0:
                    streak_start = n
                cur_streak += 1
                if cur_streak > best_streak:
                    best_streak = cur_streak
                    best_info = (start, streak_start, nxt)
                ratio = nxt / streak_start
                if ratio > best_ratio:
                    best_ratio = ratio
                    best_ratio_info = (start, streak_start, nxt, cur_streak)
            else:
                cur_streak = 0
            n = nxt

    print(f"  Longest growing-block streak: {best_streak} consecutive blocks (from n={best_info[1]} -> {best_info[2]}, in orbit of {best_info[0]})")
    print(f"  Largest single-streak multiplier: {best_ratio:.2f}x over {best_ratio_info[3]} blocks (n={best_ratio_info[1]} -> {best_ratio_info[2]}, orbit of {best_ratio_info[0]})")


def main() -> None:
    search_two_block_cycles(max_ab=10)
    probe_3adic_pinning_and_stats()
    probe_worst_growth_streaks()


if __name__ == "__main__":
    main()
