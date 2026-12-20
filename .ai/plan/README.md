# .ai/plan

The order in which the owner's sessions and the autopilot work through `BACKLOG.md`: one queue for both (backlog #0-402).
Rows the owner works on are `human-only`; the autopilot passes over them, and only a `**Depends on:**` makes it wait for
one. An optional `Group` column names the rows of one plan (the factory's packages), kept whole until its last row is
done.

- `queue.md` — the approved execution queue. Proposed by the `planner` agent through `/plan-backlog`,
  approved by the owner by merging that PR; human-owned (CODEOWNERS, and the autopilot's settings deny
  writing it). The format and the rules for order, `**Touches:**` and follow-ups are in
  `plugins/autopilot/rules/planning.md`; `plugins/autopilot/scripts/check-queue.sh` validates it (also in CI, "Factory guards").
- While `queue.md` does not exist, the autopilot takes `ready` items by priority. Once it exists, the
  autopilot follows it and nothing else but the two lanes below; when it is done, run `/plan-backlog` again.

Which item runs next is computed by `plugins/autopilot/scripts/next-item.sh` from the files on `main`: first a
`ready` follow-up whose parent is done, then a `ready` bug of Priority `High` (backlog #0-329: a bug found while
testing does not wait for the queue), then the first queue row that is neither done nor `human-only` — strictly in
order: when that row cannot start, nothing starts. One item at a time.
