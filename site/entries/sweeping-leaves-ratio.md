---
title: sweepingLeaves is not a 1.5-approximation for tree inspection
date: 2026-12-10
tags: maths, optimization
status: Audited
summary: On a 40-node tree with autonomy p = 48, sweepingLeaves needs 118 steps for every DFS order and the optimum needs 78, a ratio of 59/39 > 1.5.
---

S. Bereg, L. E. Caraballo and J. M. Díaz-Báñez, "Efficient inspection of underground galleries using k robots with limited energy", arXiv:2209.10400 (2022), also ROBOT 2017, write in Section 6:

> "Conjecture 1 The algorithm sweepingLeaves is an 1.5-approximation algorithm for Min-Distance."

The tree is rooted and unweighted, with height h and autonomy p ≥ 2h. An immersion is a tour from the root back to the root. Its cost is its number of steps, and it must be at most p. An immersion that visits a set of leaves must use every edge on the root paths to those leaves. Its least cost is twice the number of edges in the union of these root paths, and a depth-first tour has exactly this cost. Below, each immersion has this least cost. Min-Distance covers the tree with immersions of least total cost. Algorithm 1 takes the leaves "in deep-first traversal order" and adds each leaf to the current immersion while it stays feasible. Otherwise it starts a new immersion.

## The certificate

The root has 3 arms. Each arm is a path of 10 edges to a node w_i with 3 leaf children. The tree has 40 nodes, 39 edges, h = 11 and p = 48. All children of each node are isomorphic, so every DFS order gives the same run.

- sweepingLeaves: arm a plus one leaf of arm b covers 13 + 11 = 24 edges (cost 48). Then the rest of arm b plus two leaves of arm c covers 11 + 1 + 11 + 1 = 24 edges (cost 48). The last leaf costs 22. The total is 118.
- Optimum: one immersion per arm, 13 edges each (cost 26), total 78. This equals 2|E|, a lower bound for every cover.

The ratio is 59/39 ≈ 1.513.

If the child order is part of the input, 8 nodes are enough. The root has two children in this order: a leaf x, then a path of 4 edges to v. The node v has leaves y and z. With p = 12, sweepingLeaves gives {x, y} (cost 12) and {z} (cost 10). The optimum is {x} (cost 2) and {y, z} (cost 12). The ratio is 22/14 = 11/7.

## How it was checked

Two independent AI verifiers, one Opus and one Fable model run, confirmed the 8-node tree and a 20-node tree with p = 2h and ratio 59/39, with their own code and exact optima. The Fable verifier found the 40-node tree in its own search. We then checked it by hand and in our script. Before publication, a second fresh AI referee re-ran the 40-node tree with its own code: 118 for all 1,296 DFS child orders, and optimum 78.

## Limits and prior art

The paper does not fix the child order. An exhaustive search found no counterexample with 7 or fewer nodes. We did not read the ROBOT 2017 chapter or the one citing paper (IPL 2025), and we did not check Google Scholar or OpenAlex. Searches of arXiv, GitHub and local indexes of AI-generated results found no counterexample.

*Code: available on request.*
