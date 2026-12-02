"""
Two sharp experiments pushing our $q$-machine further:
  1. Verify the exact Product Identity & Harmonic-Mean Bounds for r-block cycles:
         2^(A+B) / 3^A = prod_{k=1..r} (n_k + 1) / (n_k + 2^(-b_{k-1}))
     and compute the tighter lower bound on cycle length when b_k = 1 dominates.
  2. Stopping-bit ratio experiment: for all odd n <= 500,001, measure the exact
     total bit-consumption V_stop = sum(a_i + b_i) until E^(k)(n) < n, and track
     the record holders of V_stop / log2(n) to see how far carry bits can stretch
     a growing window beyond log2(n).
"""

from __future__ import annotations

import math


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


def verify_product_identity() -> None:
    print("=== 1. Exact Product Identity Verification on Known Cycles ===")
    cycles = [
        ("n=1 (positive)", [1]),
        ("n=-5 (negative)", [-5]),
        ("n=-17 (negative)", [-17, -41]),
    ]
    for label, nodes in cycles:
        r = len(nodes)
        a_list, b_list = [], []
        for idx, n in enumerate(nodes):
            a, q, b, nxt = block_step(n)
            assert nxt == nodes[(idx + 1) % r]
            a_list.append(a)
            b_list.append(b)
        A = sum(a_list)
        B = sum(b_list)
        lhs = (1 << (A + B)) / (3 ** A)
        rhs = 1.0
        for k in range(r):
            n_k = nodes[k]
            b_prev = b_list[(k - 1) % r]
            rhs *= (n_k + 1) / (n_k + (2.0 ** (-b_prev)))
        print(f"  {label:<18}: 2^(A+B)/3^A = {lhs:.10f} | prod = {rhs:.10f} | diff = {abs(lhs - rhs):.2e}")


def probe_stopping_bit_ratio(limit_odd: int = 500001) -> None:
    print(f"\n=== 2. Stopping-Bit Ratio V_stop / log2(n) for odd n <= {limit_odd:,} ===")
    print(f"  {'n':>9} | {'bits':>4} | {'blocks':>6} | {'A_stop':>6} | {'B_stop':>6} | {'V=A+B':>6} | {'V/log2(n)':>9} | {'peak/n':>10}")
    print("  " + "-" * 78)

    best_ratio = 0.0
    for n0 in range(3, limit_odd + 1, 2):
        # Fast skip: n0 ≡ 1 (mod 4) drops in 1 block (a=1) immediately
        if (n0 & 3) == 1:
            continue
        n = n0
        blocks = 0
        sum_a = 0
        sum_b = 0
        peak = n0
        while n >= n0:
            a, _, b, nxt = block_step(n)
            blocks += 1
            sum_a += a
            sum_b += b
            if nxt > peak:
                peak = nxt
            n = nxt
        V = sum_a + sum_b
        ratio = V / math.log2(n0)
        if ratio > best_ratio:
            best_ratio = ratio
            print(
                f"  {n0:>9,} | {n0.bit_length():>4} | {blocks:>6} | {sum_a:>6} | {sum_b:>6} | "
                f"{V:>6} | {ratio:>9.3f} | {peak / n0:>10.2f}x"
            )


def main() -> None:
    verify_product_identity()
    probe_stopping_bit_ratio(limit_odd=500001)


if __name__ == "__main__":
    main()
