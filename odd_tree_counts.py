"""
Exact counter for the odd-only (Syracuse) Collatz reverse tree.

Counts odd dots by layer and residue modulo 3:
  - Total odd dots
  - 1 (mod 3) branching dots
  - 2 (mod 3) branching dots
  - 0 (mod 3) sinks (dead ends for odd branching)

Uses exact modular arithmetic mod 3^(layers + 1) with state grouping so even
trees with billions of nodes are counted in milliseconds.
"""

from __future__ import annotations

import argparse
from collections import defaultdict


def count_odd_tree(layers: int, trunk_odds: int, branch_odds: int) -> list[dict[str, int]]:
    """
    Return per-layer counts for layers 0..layers.

    Layer 0: root {1}.
    Layer 1: trunk of `trunk_odds` odd numbers (4^j - 1)/3 for j = 2..trunk_odds+1.
    Layer l >= 2: each non-sink odd dot in layer l-1 sprouts `branch_odds` odd children
                  via c_0 = (4p - 1)/3 (if p ≡ 1 mod 3) or (2p - 1)/3 (if p ≡ 2 mod 3),
                  followed by c_{k+1} = 4*c_k + 1.
    """
    if layers < 1:
        raise ValueError("layers must be >= 1")
    if trunk_odds < 1:
        raise ValueError("trunk_odds must be >= 1")
    if branch_odds < 1:
        raise ValueError("branch_odds must be >= 1")

    mod = 3 ** (layers + 1)
    results: list[dict[str, int]] = []

    # Layer 0: root = 1
    results.append({"layer": 0, "total": 1, "mod1": 1, "mod2": 0, "sinks": 0})
    if layers == 0:
        return results

    # Layer 1: trunk starting from 5 = (2^4 - 1)/3, stepping by 4c + 1
    mod //= 3
    cur_states: dict[int, int] = defaultdict(int)
    c = 5 % mod
    for _ in range(trunk_odds):
        cur_states[c] += 1
        c = (4 * c + 1) % mod

    results.append(_summarize_layer(1, cur_states))

    # Layers 2..layers
    for layer in range(2, layers + 1):
        next_mod = mod // 3
        next_states: dict[int, int] = defaultdict(int)

        for p_res, mult in cur_states.items():
            r3 = p_res % 3
            if r3 == 0:
                continue  # sink: no odd children

            # First odd child mod next_mod
            if r3 == 1:
                child = ((4 * p_res - 1) // 3) % next_mod
            else:  # r3 == 2
                child = ((2 * p_res - 1) // 3) % next_mod

            for _ in range(branch_odds):
                next_states[child] += mult
                child = (4 * child + 1) % next_mod

        mod = next_mod
        cur_states = next_states
        results.append(_summarize_layer(layer, cur_states))

    return results


def _summarize_layer(layer: int, states: dict[int, int]) -> dict[str, int]:
    mod1 = 0
    mod2 = 0
    sinks = 0
    for res, mult in states.items():
        r3 = res % 3
        if r3 == 0:
            sinks += mult
        elif r3 == 1:
            mod1 += mult
        else:
            mod2 += mult
    return {
        "layer": layer,
        "total": mod1 + mod2 + sinks,
        "mod1": mod1,
        "mod2": mod2,
        "sinks": sinks,
    }


def _bruteforce_count(layers: int, trunk_odds: int, branch_odds: int) -> list[dict[str, int]]:
    """Direct integer tree traversal for small-tree verification."""
    per_layer: list[list[int]] = [[1]]
    trunk: list[int] = []
    c = 5
    for _ in range(trunk_odds):
        trunk.append(c)
        c = 4 * c + 1
    per_layer.append(trunk)

    for _ in range(2, layers + 1):
        nxt: list[int] = []
        for p in per_layer[-1]:
            r3 = p % 3
            if r3 == 0:
                continue
            child = (4 * p - 1) // 3 if r3 == 1 else (2 * p - 1) // 3
            for _ in range(branch_odds):
                nxt.append(child)
                child = 4 * child + 1
        per_layer.append(nxt)

    out = []
    for layer, vals in enumerate(per_layer):
        m0 = sum(1 for v in vals if v % 3 == 0)
        m1 = sum(1 for v in vals if v % 3 == 1)
        m2 = sum(1 for v in vals if v % 3 == 2)
        out.append({"layer": layer, "total": len(vals), "mod1": m1, "mod2": m2, "sinks": m0})
    return out


def main() -> None:
    parser = argparse.ArgumentParser(
        description="Count odd dots (total, 1 mod 3, 2 mod 3, and 0 mod 3 sinks) in the Collatz odd tree."
    )
    parser.add_argument("-l", "--layers", type=int, default=3, help="Number of layers (default: 3)")
    parser.add_argument("-t", "--trunk", type=int, default=8, help="Trunk length in odds (default: 8)")
    parser.add_argument("-b", "--branch", type=int, default=5, help="Branch length in odds (default: 5)")
    parser.add_argument("--verify", action="store_true", help="Cross-check against direct BigInt traversal")
    args = parser.parse_args()

    rows = count_odd_tree(args.layers, args.trunk, args.branch)

    if args.verify:
        bf = _bruteforce_count(args.layers, args.trunk, args.branch)
        assert rows == bf, f"Mismatch!\nDP: {rows}\nBF: {bf}"
        print("[verified against direct BigInt traversal]")

    print(f"Parameters: layers={args.layers}, trunk_odds={args.trunk}, branch_odds={args.branch}\n")
    header = f"{'Layer':>6} | {'Total':>14} | {'1 mod 3':>14} | {'2 mod 3':>14} | {'Sinks (0 mod 3)':>15}"
    print(header)
    print("-" * len(header))

    tot_all = tot_m1 = tot_m2 = tot_sinks = 0
    for r in rows:
        tot_all += r["total"]
        tot_m1 += r["mod1"]
        tot_m2 += r["mod2"]
        tot_sinks += r["sinks"]
        print(
            f"{('L' + str(r['layer'])):>6} | "
            f"{r['total']:>14,} | "
            f"{r['mod1']:>14,} | "
            f"{r['mod2']:>14,} | "
            f"{r['sinks']:>15,}"
        )

    print("-" * len(header))
    print(
        f"{'TOTAL':>6} | "
        f"{tot_all:>14,} | "
        f"{tot_m1:>14,} | "
        f"{tot_m2:>14,} | "
        f"{tot_sinks:>15,}"
    )


if __name__ == "__main__":
    main()
