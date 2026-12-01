# Ken Wu Lab

Short papers on open problems, and small findings, from AI-assisted research.
Not yet reviewed by experts. Corrections are welcome as issues or pull requests.

Site: https://kenwu.is-a.dev/lab

The computations, proofs and text are produced by AI models (from Anthropic and
OpenAI) working under the author's direction.

## Layout

- `results/<slug>/` holds one result: `result.json`, `README.md`, `paper/paper.tex`,
  `paper/paper.pdf`, `checks/ci.sh`, and `lean/` when Lean checks the proof. `lean/`
  then holds one proof file, `Challenge.lean` (the main theorems with `sorry` proofs and
  every definition they use, copied word for word) and `comparator.json`.
- `lean/` is the shared Lean workspace (Lean v4.36.0, Mathlib v4.36.0).
- `site/` builds the website: notes in `site/entries/`, papers from `results/`.
  After a change to the kanji in `site/build.py` or `site/site.js`, run `python3 site/fonts/build.py`.
- `tools/check_result.py` checks a result folder. `tools/release.py` archives a new
  result version on Zenodo.

## How a result is published

1. A pull request adds or changes `results/<slug>/`.
2. The `Checks` workflow checks the folder, compiles its Lean files against Mathlib with
   an axiom audit (`tools/lean_audit.py`), and runs `checks/ci.sh`. A separate job runs
   `lake comparator` in a sandbox on a fresh runner. It checks that the proof file proves
   exactly the theorems of `Challenge.lean` with only `propext`, `Quot.sound` and
   `Classical.choice`. A reviewer must read `Challenge.lean`: it is the statement that
   the check trusts.
3. Merging the pull request starts `Release and deploy`. For each result whose tag
   `<slug>-v<version>` does not exist, it deposits the paper and the folder on Zenodo,
   writes the DOI into `result.json`, `README.md` and `CHANGELOG.md`, tags the commit,
   and pushes the built site to `KenWuqianghao/lab`, which GitHub Pages serves. The old
   Cloudflare address only redirects (`site/redirect/_redirects`).

The repository variable `ZENODO_MODE` selects `draft` (every step except publishing; the
draft is deleted) or `publish`. A Zenodo record cannot be deleted after publishing.

Code: Apache-2.0 (see `LICENSE`). Papers: CC BY 4.0. Third-party material is listed in
each result's `THIRD_PARTY.md`.
