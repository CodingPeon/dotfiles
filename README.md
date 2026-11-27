# Run the following commands in the current folder as needed
stow --no-folding kitty

stow --no-folding nvim

stow tig


# Oh My Bash
https://github.com/ohmybash/oh-my-bash
The installed bashrc script is to be renamed to ~/.oh-my-bash

Add the following to the .bashrc
```
# OhMyBash
. ~/dotfiles/.bashrc_omb
```


# Agents

Skills and plugin bundles live in `ai/`. Each harness loads them differently — run the parts you
need, from this directory.

```
ai/
├── plugins/                     marketplace root
│   ├── .claude-plugin/marketplace.json
│   └── workflow/                the phase workflow (5 skills + shared files)
├── skills/
│   └── agent-authoring/         how to write agent files
└── cursor-plugins.sh            Cursor workspaceOpen hook emitter
```

## Install

**1. Link skills and bundles — every harness needs this, and it is all Goose needs.**

```
./install-skills.sh
```

Creates, and keeps pruned:

| link | read by |
|---|---|
| `~/.agents/plugins/workflow` | Goose — loads the whole bundle, namespaced |
| `~/.agents/skills/agent-authoring` | Goose, Cursor |
| `~/.claude/skills/agent-authoring` | Claude |

Run it, don't source it — it sets `-euo pipefail`, which would then apply to your shell.

**2. Claude — the workflow plugin.** Claude doesn't read `~/.agents/`, so it installs from the
marketplace instead. Loads in place, so edits apply on `/reload-plugins`.

```
claude plugin validate ./ai/plugins
claude plugin marketplace add ./ai/plugins
claude plugin install workflow@calvin-plugins
```

**3. Cursor — the workflow plugin.** Cursor reads no marketplace and skips symlinks in its own
plugin store, so point it at the bundle with a `workspaceOpen` hook. Add to `~/.cursor/hooks.json`,
alongside any hooks already there:

```
"workspaceOpen": [
  { "command": "/home/calvin.ngan/dotfiles/ai/cursor-plugins.sh", "timeout": 15 }
]
```

Then **Developer: Reload Window**.

## Invoking

| harness | workflow phases | agent-authoring |
|---|---|---|
| Claude | `/workflow:workflow-frame` | `/agent-authoring` |
| Goose | `workflow:workflow-frame` | `agent-authoring` |
| Cursor | `/workflow-frame` | `/agent-authoring` |

OpenCode is not supported: its plugins are JavaScript modules and it has no `SKILL.md` mechanism.

## useful skills
https://github.com/mattpocock/skills
https://github.com/DietrichGebert/ponytail/tree/main
https://github.com/JuliusBrussee/caveman/blob/main/skills/caveman/SKILL.md
https://github.com/tt-a1i/archify
https://github.com/kunchenguid/lavish-axi
