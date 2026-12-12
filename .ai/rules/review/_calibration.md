# Review calibration for every dimension

Owned by the maintainer; agents never edit it. This product's adjustments that apply to every review dimension, read
by every reviewer, the audit and `plugins/autopilot/scripts/local-review.sh` from the base branch, beside
`_common.md` (the plugin's `_common.md`, "Calibration"). Added only by `/autopilot:apply-audit` from an accepted audit
recommendation (id in parentheses). It holds no rule with an id, so no rule here carries the labels `_common.md`
defines ("Enforced by", "Backed by").

Moved here from the plugin's `_common.md` by backlog #0-351 step 8b (AC5): this product runs a copy of the plugin
pinned to a commit of `profitbuild/factory`, which no line of its own may change, and the plugin's core is the same for
every product.

## Calibration

- A claim the repository or the gate settles is not `unverified` (R-2026-12-08-02). What a tracked manifest,
  overlay or config file holds is read with `git grep` and cited as `file:line`: an overlay's patch is the
  render's input, and CI renders it. A CI result on an "Enforced by" rule is neither a finding nor
  `unverified`. Outside k8s, what the manifests render is one `outOfScope` line. A library's or framework's
  runtime behaviour stays `unverified`, as "Your limits" says, even when a test of the change asserts it: the
  verifier, or the owner, settles it, not the branch's own test. (R-2026-12-08-02, modified)
