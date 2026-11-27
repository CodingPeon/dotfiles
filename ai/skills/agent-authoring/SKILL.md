---
name: agent-authoring
description: >-
  Rules for writing and editing agent instruction files - SKILL.md files, the shared rules and templates they read, and the artifacts they exchange. Use when creating or changing a skill, a phase agent, or the files one agent writes for another to read.
---

# Agent authoring

This governs how an agent edits **agent files** and the **shared files**, **templates** and
**artifacts** they exchange. It is not part of any workflow, and no agent reads it while doing its
own job.

## Vocabulary

- **agent file** — one `SKILL.md`. It defines a single independent role. It operates only on the
  **context** it is given as input and may write **artifacts**.
- **artifact** — a durable file one agent writes and another reads as input context. It is the only
  channel between two agents.
- **shared files** — rules and templates that several agent files read, held in the bundle's
  `shared/` directory.

# Agent Writing Style Guidelines

## 1. Grammatical Voice & Structure
- Use the imperative for actions and prohibitions.
- Use the declarative for properties, definitions, and ownership — anything true independent of the current action. A property still answers the cases you didn't think to write down.
- Start every procedural instruction with a strong action verb (e.g., "Extract," "Verify," "Format").
- Use short, single-variable sentences to prevent LLM context drifting.
- Where a passage carries more than one point, write it as a list, not a paragraph.
    - One point per item. Never two points in one item.
    - Keep an item's conditions and exceptions inside that item; do not promote them to peer items.
    - Number a list only when the order is load-bearing. Bullet it when the items are alternatives or independent.

## 2. Word Choice & Precision
- Use absolute, deterministic language (e.g., "MUST," "SHALL," "ALWAYS," "NEVER").
- Ban ambiguous, passive, or suggestive verbs (e.g., avoid "should," "might," "try to," "ensure that").
- Eliminate qualitative descriptors (e.g., "efficiently," "carefully") in favor of quantitative limits.

## 3. Formatting & Visual Hygiene
- Use Markdown headers (#, ##, ###) to establish strict informational hierarchy.
- Wrap all code snippets, data payloads, and structural schemas in explicit triple-backtick blocks (```).
- Use distinct visual markers (e.g., XML tags <data></data> or JSON objects) to separate data from logic.

## 4. De-Bloating & Content Minimization
- Eradicate conversational filler, polite greetings, and introductory/concluding remarks.
- Keep the prompt token-dense; every sentence must introduce new, actionable operational logic.


# Editing agent files

## Reachability

Each agent reads only its own `SKILL.md` plus the shared files that file names.
**A fact an agent needs must be reachable from that set** — a rule stated only in another agent's
file is unreachable, however obvious it looks from here.

Refer to a shared file **by path relative to your own skill folder**, as `shared/<file>.md`. Never
write a path that starts with `..`: a harness may hand the agent a symlinked skill folder, where
`..` resolves outside the bundle and the file is not found.

## What a sentence has to earn

- **Never narrate another agent, the reader, or the user.** Not "Plan will open the SPEC", not "the
  next planner picks it up", not "the user carries nothing between sessions". State the rule; the
  other agent already has its own instructions.
- **Name the user only when the agent must act on them** — ask, confirm, wait, report. Never to
  describe what they will do, should do, or shouldn't have to do.
- **No design commentary and no anticipated excuses.** Why the system is shaped this way belongs in
  `README.md`, which agents never read.

## One home per rule

Do not repeat yourself.

- Information common to several agents belongs in a **shared file**, never restated in an agent file.

## Structure

Each agent file opens with YAML frontmatter, then these headers:

1. `name`: identical to the folder the file sits in. Some harnesses require the match and ignore the
   frontmatter when they differ.
2. `description`: what the agent does, when to invoke it, and what it refuses to do. It is the only
   text a harness matches on, so it MUST distinguish this agent from its siblings.
3. Summary: A few words that summarize what the agent does at a **high** level, in layman terms.
4. Inputs: what files it can read; if it expects input from the users.
5. Outputs: what files it may update; if it will hand off information to the users and what
   information.

Prefix every skill folder name with its bundle's name, as `<bundle>-<role>`. A harness that loads
skills without namespacing them resolves a collision silently, by discarding one.

## Before you finish

1. **Cold-read it.** Hand a fresh session the agent file plus its shared files *only*, and ask what's
   unclear and where it would have to guess. Its guesses are your defects; fix those, not its praise.
2. **Check reachability** of every fact you added — can the agent that needs it actually read it?
3. **Resolve every path you wrote** from the skill folder, as the agent will.
4. **Grep for what you cut.** A removed rule leaves dangling references to it.
