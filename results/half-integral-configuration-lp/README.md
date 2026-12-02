# Points of the configuration LP of restricted assignment can need arbitrarily large denominators and arbitrarily many machines per job

In the restricted assignment problem, each job has a size and a set of machines on which it can run, and the goal is to assign all jobs so that the most loaded machine has the smallest possible load (the makespan). The configuration LP is a strong linear relaxation of this problem: each machine chooses a fractional mix of job sets ("configurations") that fit within a makespan bound T. How far the LP value can be from the true optimum (the integrality gap) is a known open question.

In September 2026, Encz, Mastrolilli and Vercesi ([arXiv:2609.19967](https://arxiv.org/abs/2609.19967v1), page 23:10) stated Conjecture 10:

> For every instance P of the restricted assignment problem, the polyhedron CLP(P, LP(P)) contains a half-integral feasible solution; that is, a vector x such that x_{i,C} ∈ {0, 1/2, 1} for all i ∈ [m] and C ∈ 𝒞_i(P, LP(P)).

Here LP(P) is the smallest integer T for which CLP(P, T) is feasible. If the conjecture were true, the gap question would reduce to the graph balancing case (each job on at most two machines), where the bound 1.749 of Jansen and Rohwedder is known.

**Result.** The conjecture is false. For every integer q ≥ 2 there is an instance P_q with LP(P_q) = q in which **every** point of CLP(P_q, q) processes each job of size 1 on exactly q machines, with weight exactly 1/q on each. So:

- for every d there is an instance with no point in multiples of 1/d (Conjecture 10 is d = 2);
- for every k there is an instance in which every point uses more than k machines for some job. The reduction to graph balancing needs k = 2.

The instance P_q has q(q+1) machines (c,t), 0 ≤ c < q, 0 ≤ t ≤ q:

| Jobs | Size | Allowed machines |
|---|---|---|
| q(q+1) point jobs P(c,k), 0 ≤ c < q, 0 ≤ k ≤ q | 1 | the q machines (c,t) with t ≠ k |
| (q+1)(q−1) filler jobs F(t,f), 0 ≤ t ≤ q, 0 ≤ f < q−1 | q | the q machines (c,t), 0 ≤ c < q |

The total size is q²(q+1), which fills all machines exactly at T = q. So every configuration that a feasible point uses has load exactly q. It is one filler or all q point jobs of the machine. Let a_t be the weight of the point jobs on machine (c,t). Job P(c,k) is covered once, so the sum of a_t over t ≠ k is 1 for every k. All a_t are then equal, and each is 1/q.

P_3 has 12 machines and 20 jobs. The paper also gives a short proof modulo 3 for it, and a second counterexample to Conjecture 10 with 5 machines and 14 jobs, found by computer search.

The instances do not change the known bounds on the integrality gap: P_q has gap (q+1)/q. What the paper shows about the limits of the result:

- The failure does not need a small gap. A disjoint union of scaled copies of P_q and of an instance Q of gap at least (q+1)/q keeps the gap of Q and still forces q machines for some job.
- Slack does not help much. For q = 3, points with at most two machines per job can need T ≥ (4/3)·LP, and 4/3 · 1.749 is larger than the known bound 11/6 (even 4/3 · 3/2 = 2 is).
- Deletion of jobs helps. For q ≥ 3, delete q−2 fillers of P_q: the gap does not change, and a half-integral point exists. So P_q does not exclude a reduction that first deletes jobs. A 10-job instance in the paper does: the deletion of jobs alone, or of allowed machines alone, cannot keep its gap. The deletion of both together is not excluded.

Proved in Lean; not yet reviewed by experts.

[Read the paper](paper/paper.pdf) · [LaTeX source](paper/paper.tex)

## Abstract

Encz, Mastrolilli and Vercesi conjectured that for every instance P of the restricted assignment problem, the configuration LP CLP(P, LP(P)) at the smallest feasible integer makespan LP(P) contains a half-integral point (their Conjecture 10). If it were true, the integrality gap of the configuration LP would reduce to the graph balancing case, because a half-integral point uses at most two machines per job. We show that the conjecture is false. It stays false if 1/2 is replaced by 1/d for any fixed d, or if one only asks for a point with at most k machines per job, for any fixed k. For every integer q ≥ 2 we give an instance P_q with q(q+1) machines, processing times 1 and q, and LP(P_q) = q, in which every point of CLP(P_q, q) processes each job of size 1 on exactly q machines, with weight exactly 1/q on each. The case q=3 refutes Conjecture 10 with 12 machines and 20 jobs. Lean 4 with Mathlib checks, from the definitions and with only the standard axioms, the disproof and the statements for every d and every k. We also show limits. If some jobs of P_q, q ≥ 3, are deleted, the gap stays the same and a half-integral point exists, so the family does not refute a version of the conjecture that allows the deletion of jobs. A 10-job instance, checked by exact computation, refutes that version. A version that allows the deletion of jobs together with allowed machines is open. The instances do not change the known bounds on the integrality gap.

This work has not yet been reviewed by experts. The computations, the proofs and the text were produced by AI models (from Anthropic and OpenAI), working under the author's direction.

## Check it

The Lean proof, with [elan](https://github.com/leanprover/elan) and a Lean project on Mathlib tag v4.36.0 (Lean v4.36.0). Run it from the root of the Lean project, with the path to the file:

```sh
lake env lean lean/Solution.lean
```

It takes about 15 s after Mathlib is built (14 and 17 s measured). It prints `depends on axioms: [propext, Classical.choice, Quot.sound]` for each of `not_conjecture10`, `no_fixed_denominator` and `no_bounded_support`. `lake comparator` with `lean/Challenge.lean` and `lean/comparator.json` checks that the proof proves exactly the stated theorems (90 to 115 s measured).

The exact checks, from this folder, with Python 3.10 or later (standard library only):

```sh
python3 -I checks/family.py                                   # 8 s: the family P_q for q = 2..6
python3 -I checks/salvage.py                                  # 100 s: the limits, and the 10-job instance
python3 -I checks/check_certificate.py checks/instance.json   # < 0.1 s: the proof modulo 3 for P_3
python3 -I checks/vcheck.py main checks/instance.json          # 0.4 s: exact simplex and exhaustive search
python3 -I checks/vcheck.py file checks/instance_small.json    # 1.6 s: the 14-job counterexample
bash checks/ci.sh                                              # 2 min: all checks, and the numbers in the paper
```

Times are for one core of a Steam Deck (AMD Zen 2). The [checking guide](checks/README.md) explains each check. The Lean result does not depend on the Python checks.

## Credits

K. I. Encz, M. Mastrolilli and E. Vercesi stated the conjecture and its consequence for graph balancing ([arXiv:2609.19967](https://arxiv.org/abs/2609.19967v1)). The bounds on the integrality gap that the paper recalls come from O. Svensson ([doi:10.1145/1993636.1993718](https://doi.org/10.1145/1993636.1993718)), K. Jansen and L. Rohwedder ([arXiv:1611.01934](https://arxiv.org/abs/1611.01934)) and others cited in the source; the graph balancing bound 1.749 is by K. Jansen and L. Rohwedder ([arXiv:1811.00955](https://arxiv.org/abs/1811.00955)). The Lean proof uses [Lean](https://github.com/leanprover/lean4) and [Mathlib](https://github.com/leanprover-community/mathlib4). Apache-2.0 (see the repository's LICENSE); [THIRD_PARTY.md](THIRD_PARTY.md) lists the third-party material.

## Cite

```bibtex
@misc{WuHalfIntegralCLP2026,
  author       = {Wu, Qianghao},
  title        = {{Points of the configuration LP of restricted assignment can need arbitrarily large denominators and arbitrarily many machines per job}},
  year         = {2026},
  howpublished = {\url{https://github.com/KenWuqianghao/kenwu-lab/tree/main/results/half-integral-configuration-lp}}
}
```

Archived on Zenodo: [doi:10.5281/zenodo.24753325](https://doi.org/10.5281/zenodo.24753325)
