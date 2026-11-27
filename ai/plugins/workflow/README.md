# Agent workflow — phases

> **Audience: you (the human).** Agents never read this file. It's your map: which phase to invoke,
> where to go next, and where each rule actually lives. It **references** the other files rather than
> repeating them — so edit rules at their source, not here.

A loop for building features with a cheap-model implementer driven by an expensive-model planner,
using **durable files instead of long chat sessions** so each session stays short and context-free.
Knowledge lives in the artifacts; every session is fresh, single-purpose, and disposable.

## Invoke a phase

Open a **fresh** session (short = cheap) and invoke one phase skill. It reads its shared files from
`shared/`, resolves the artifacts, and does its one job.

| skill | what it is | invoke |
|---|---|---|
| `workflow-frame` | agree the **WHAT**; write SPEC + context | `/workflow:workflow-frame` |
| `workflow-plan` | turn the WHAT into **plans** + INDEX rows | `/workflow:workflow-plan` |
| `workflow-implement` | build **one plan**, verify, record what exists | `/workflow:workflow-implement` |
| `workflow-review` | check **done plans** for deviations from plan and SPEC, + the lane for each — writes only factual SPEC fixes and small SPEC changes you approve | `/workflow:workflow-review` |
| `workflow-status` | report what's available/blocked/stale — **anytime**, writes nothing | `/workflow:workflow-status` |
| `workflow-triage` | diagnose a *problem*: bug / spec wrong / not-a-defect, + a handoff brief — **anytime**, writes nothing | `/workflow:workflow-triage` |

Harnesses that don't namespace plugin skills take the bare name, as `/workflow-frame`.

Shared files, read from `shared/` by the phases that need them:

| file | what it is | read by |
|---|---|---|
| `shared/GROUND-RULES.md` | startup gate · git policy · what to read · stay in your lane | every phase |
| `shared/ARTIFACTS.md` | vocabulary · locating the feature · modes · layouts · context cascade | every phase |
| `shared/index.template.md` | INDEX schema · status model · the `reason` and `why not yet` forms (**canonical**) | every phase |
| `shared/manifest.template.md` | manifest skeleton | Frame, for a new feature |

Each rule has **exactly one home**. Phases reference rather than restate, so a convention change is
one edit. Recommended session model is noted at the top of each skill. `workflow-status` and
`workflow-triage` are **read-only utilities you invoke any time**, not steps in the loop.

## The loop

```
FRAME      (Opus)    problem + context  → SPEC (edited in place) + CONTEXT
PLAN       (Opus)    docs + INDEX       → plans/*.md + INDEX rows
IMPLEMENT  (Sonnet)  one plan + CONTEXT → code + verify → IMPLEMENTATION_NOTES + INDEX `done`
REVIEW     (Opus)    done plans + SPEC + NOTES + code → deviations + lane per finding + SPEC fixes

STATUS     (cheap, anytime)  read INDEX → available / blocked / stale + recommend next
TRIAGE     (cheap, anytime)  a problem  → verdict (bug / spec / not-a-defect) + handoff brief
```

Acceptance is the default — you give feedback *inline during Implement*, which fixes the code and
updates the docs. Implement never reads SPEC: the plan is its only WHAT. **`workflow-review`** is
where built work is checked against SPEC — run it after Implement to catch unrecorded deviations,
deviations that contradict the SPEC, and plans that contradict it.

### Routing — where you go next

- After **Implement**: **Review** the plan; another plan queued → **Implement**; wave empty →
  **Plan**; new problem → **Frame**.
- After **Review**: each finding names its lane — **outside the workflow**, **Plan** or **Frame**.
- **Correcting a mistake** depends on *how big* the fix is, not just which doc is wrong:
  - **Small — a plan slip caught mid-build → stay in Implement.** Fix inline; it writes the
    correction back into the plan. Don't fix only the code. A spec slip → **Review** when it is factual
    or a small behaviour change you approve there; otherwise **Frame**.
  - **Big / needs planner or framer judgment → switch:** plan wrong → **Plan**; spec wrong →
    **Frame**. Invalidating an *already-built* spec section is always **Frame**.
  - Implementation bugs are always **Implement**.
- **Found bad behaviour and don't know which lane?** That's the common case — you usually can't tell
  a bug from a bad spec by looking. Invoke **`workflow-triage`**: it reads the governing SPEC
  section, NOTES and CONTEXT and returns a verdict (**not-a-defect** — an accepted deviation, a
  documented follow-up, or a known trap · **bug** · **spec problem** · **spec gap**) plus one of four
  lanes: **none** · **outside the workflow** (a trivial bug — not a phase; the phases are for planned
  work) · **Plan** · **Frame**.
  - It also hands back a **handoff brief** to paste into whichever session fixes it — which is what
    makes "just fix it outside the workflow" safe. Without it, a fresh agent can't tell a deliberate
    deviation from a defect and will "correct" it, undoing a decision you made on purpose.
  - You can skip it and guess; both entry points self-correct (Plan bounces a spec problem back to
    Frame with a `draft` row; Frame tells you it's really a bug). Triage just saves the round-trip.
- **Status and Triage sit outside this chain** — both read-only, invoke either any time.

## Choosing a mode (the one decision per feature)

Set in the feature's `manifest.md`; the full model is in **`shared/ARTIFACTS.md`**.

- **`repo`** — SPEC, NOTES, `plans/`, `INDEX.md` and `context/` live **in the project repo**,
  branch-scoped, merging through git like the code they describe. For distributed/team work, or work
  already committing its docs.
- **`local`** — they live in the workspace, branch-agnostic; the project repo carries no workflow
  docs at all. For solo, sequential work.

**All-or-nothing** — never split that set across the two homes. A workspace `INDEX.md` claiming a
plan is `done` lies the moment you check out a branch without that work. (Rationale in
`shared/ARTIFACTS.md`.)

## Practical notes

- **Batching increases `stale` risk.** A plan can only go `stale` in the window between *planned*
  and *built*, so planning a wave and implementing it over days is exactly when a spec change
  strands a plan. That's not an argument against batching — it's why `covers:` must be accurate,
  since it's the only link from a spec edit to the work it invalidated.
- **Never skip the write-back.** Code moving forward while `IMPLEMENTATION_NOTES` lags is the main
  failure mode: every session is fresh and trusts those docs, so the next agent inherits a lie.
- **You own all git.** No phase ever stages, commits, merges, or switches branches — they write into
  the working tree and stop, so every commit is a deliberate act of yours.
- **Cold-read a skill after editing it.** Hand it to a fresh session with its shared files only and
  ask "what's unclear?" Most defects found this way were terms defined somewhere the agent couldn't
  see, or a new rule silently contradicting an older one. The full rules for editing these files are
  in the **`agent-authoring`** skill.

## Layout

```
workflow/
├── plugin.json                  Agent Plugins manifest (Goose, Cursor)
├── .claude-plugin/plugin.json   Claude Code manifest
├── shared/                      the four shared files — the only copies
└── skills/workflow-<phase>/
    ├── SKILL.md
    └── shared -> ../../shared   so every phase reads `shared/<file>.md`
```

The `shared` symlink exists because some harnesses hand a phase a symlinked skill folder, where a
`../../` path resolves outside the bundle. A downward `shared/` path always resolves.

## Where to edit what

| to change… | edit |
|---|---|
| the gate, git policy, conduct | `shared/GROUND-RULES.md` |
| artifact locations, modes, layouts, cascade | `shared/ARTIFACTS.md` |
| INDEX columns, status vocabulary/ownership, **`reason` and `why not yet` forms** | `shared/index.template.md` |
| **what Frame must hand off** (the coverage sweep) | `skills/workflow-frame/SKILL.md` |
| manifest fields | `shared/manifest.template.md` |
| a phase's job, inputs, or outputs | that phase's `SKILL.md` |
| how to write any of these files | the `agent-authoring` skill |
| this map | here |
