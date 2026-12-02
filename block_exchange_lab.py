"""
Base-2 <-> Base-3 Block-Exchange Lab for the Collatz (Syracuse) map.

Every odd integer n != -1 can be written uniquely as:
    n = 2^a * q - 1,   where a = v2(n + 1) >= 1 and q is odd.

Applying (a - 1) climbing steps (v = 1) followed by 1 peak-drop step yields
the exact unified block-exchange map E:
    E(2^a * q - 1) = (3^a * q - 1) / 2^b,   where b = v2(3^a * q - 1) >= 1.

  - For a = 1 (n ≡ 1 mod 4): 0 climbing steps + 1 drop step (S(n) directly).
  - For a >= 2 (n ≡ 3 mod 4): (a - 1) climbs to peak 2*3^(a-1)*q - 1 ≡ 5 (mod 12),
    followed by 1 drop step of valuation (1 + b).

The growth factor of a block is roughly 3^a / 2^(a + b) = (3/2)^a / 2^b,
so a block shrinks when b / a > log2(3/2) ≈ 0.5849625.
"""

from __future__ import annotations

import math

THRESHOLD = math.log2(1.5)  # ≈ 0.5849625007211562


def v2(x: int) -> int:
    """2-adic valuation of nonzero integer x."""
    if x == 0:
        raise ValueError("v2(0) is infinite")
    x = abs(x)
    return (x & -x).bit_length() - 1


def block_step(n: int) -> tuple[int, int, int, int, int]:
    """
    Perform one block-exchange step on odd integer n != -1.
    Returns (a, q, peak, b, next_n).
    """
    assert n % 2 != 0 and n != -1
    a = v2(n + 1)
    q = (n + 1) >> a
    peak = 2 * (3 ** (a - 1)) * q - 1  # equals n when a == 1
    num = (3 ** a) * q - 1
    b = v2(num)
    next_n = num >> b
    return a, q, peak, b, next_n


def trace_blocks(start: int, max_blocks: int = 200, verbose: bool = False) -> None:
    """Trace block-exchange steps from odd start until reaching 1 or a cycle."""
    n = start
    seen: dict[int, int] = {}
    sum_a = 0
    sum_b = 0
    history: list[tuple[int, int, int, int, int]] = []

    for step in range(max_blocks):
        if n in seen:
            cycle_start = seen[n]
            cycle_blocks = history[cycle_start:]
            cyc_a = sum(x[1] for x in cycle_blocks)
            cyc_b = sum(x[3] for x in cycle_blocks)
            print(
                f"start={start:>7} | CYCLE len={len(cycle_blocks)} blocks "
                f"(entry at {n}) | cycle sum_a={cyc_a}, sum_b={cyc_b}, "
                f"b/a={cyc_b / cyc_a:.4f} (threshold {THRESHOLD:.4f})"
            )
            if verbose:
                for idx, (cur, a, peak, b, nxt) in enumerate(cycle_blocks):
                    print(f"    [{idx}] n={cur:>6} (a={a}, peak={peak:>6}, b={b}) -> {nxt}")
            return
        seen[n] = step

        a, q, peak, b, nxt = block_step(n)
        sum_a += a
        sum_b += b
        history.append((n, a, peak, b, nxt))

        if nxt == 1 and start > 0:
            print(
                f"start={start:>7} | REACHED 1 in {step + 1:>3} blocks "
                f"({sum_a:>3} odd steps) | sum_a={sum_a:>3}, sum_b={sum_b:>3}, "
                f"b/a={sum_b / sum_a:.4f} (threshold {THRESHOLD:.4f})"
            )
            if verbose:
                for idx, (cur, a_i, pk, b_i, nx) in enumerate(history):
                    print(
                        f"    [{idx:>2}] n={cur:>6} (a={a_i}, peak={pk:>6} ≡ {pk % 12:>2} mod 12, b={b_i}) -> {nx}"
                    )
            return
        n = nxt

    print(f"start={start:>7} | did not finish in {max_blocks} blocks (now at {n})")


def check_one_block_cycles(max_a: int = 30, max_b: int = 30) -> None:
    """
    Search for integer solutions to the 1-block cycle equation:
        (2^(a+b) - 3^a) * q = 2^b - 1   (q odd)
    """
    print("\n1-block cycle solutions (2^(a+b) - 3^a) * q = 2^b - 1 (for 1 <= a,b <= 30):")
    for a in range(1, max_a + 1):
        for b in range(1, max_b + 1):
            denom = (1 << (a + b)) - (3 ** a)
            num = (1 << b) - 1
            if denom != 0 and num % denom == 0:
                q = num // denom
                if q % 2 != 0:
                    n = (1 << a) * q - 1
                    print(f"  a={a}, b={b} => q={q}, n={n} (sign: {'POSITIVE' if n > 0 else 'NEGATIVE'})")


def main() -> None:
    print("=== Positive Orbits (Block-Exchange Summary) ===")
    for start in [27, 31, 63, 127, 703, (1 << 15) - 1]:
        trace_blocks(start, verbose=(start == 27))

    print("\n=== Negative Cycles (Same Formula, Opposite Sign) ===")
    for start in [-5, -17]:
        trace_blocks(start, verbose=True)

    check_one_block_cycles()


if __name__ == "__main__":
    main()
