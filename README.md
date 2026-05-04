# longform-llm

> A Claude Code workflow stack for thinking before you build — structured ideation, council deliberation, and a persistent decision vault.

---

## The problem

AI tools optimize for speed. Ask a question, get an answer, ship it. This works for trivial things. For complex architecture and design decisions, it produces shallow work — assumptions go unchallenged, prior commitments get forgotten between sessions, and you can't tell if the answer you got was actually good.

## What this does

longform-llm is a set of Claude Code skills that make rushing structurally impossible:

- **Structured ideation** — every project goes through design → proposal → implement phases, with explicit human approval at each gate. Nothing advances without a sign-off.
- **Council deliberation** — major decisions go through a council of 5 AI advisors (Contrarian, First Principles, Expansionist, Outsider, Executor) who deliberate independently, peer-review each other anonymously, and produce a synthesized verdict.
- **Persistent decision vault** — every council verdict and committed decision is written to disk as a linked Obsidian-compatible node. Prior decisions are injected into every future council session, giving Claude full cross-session memory.

The result: an AI workflow that cannot skip the hard thinking.

---

## How it works

Three layers:

```
┌─────────────────────────────────────────┐
│             GATE LAYER                  │
│  /ideate: design → proposal → implement │
│  Human approval required at every gate  │
└──────────────────┬──────────────────────┘
                   │ council fires on decisions
┌──────────────────▼──────────────────────┐
│          DELIBERATION LAYER             │
│  llm-council: 5 advisors + peer review  │
│  Reads _decisions-index.md for context  │
│  Default on — "skip council" to opt out │
└──────────────────┬──────────────────────┘
                   │ vault skill writes
┌──────────────────▼──────────────────────┐
│          PERSISTENCE LAYER              │
│  ~/ideation/ as Obsidian vault          │
│  Decision nodes linked to council nodes │
│  _decisions-index.md: global flat index │
└─────────────────────────────────────────┘
```

**Flow for a major decision:**
1. Decision comes up during `/ideate` session
2. Council fires automatically (5 advisors deliberate in parallel)
3. Vault skill writes the verdict as a `council` node before you see it
4. You review and approve (or send back)
5. Vault skill writes a `decision` node and updates the global index
6. Next council session reads the index — it knows what was already decided

---

## Dependencies

- [Claude Code](https://claude.ai/code)
- [llm-council](https://github.com/aiwithremy/claude-skills-llm-council) by @aiwithremy — fetched automatically by the installer
- The [ideate skill](https://github.com/anthropics/claude-code) — install separately, then run this installer to patch it

---

## Install

```bash
git clone https://github.com/alecmedina24/longform-llm
cd longform-llm
chmod +x install.sh
./install.sh
```

The installer:
- Installs the `vault` skill to `~/.claude/skills/vault/`
- Fetches `llm-council` from source and installs it to `~/.claude/skills/llm-council/`
- Creates `CLAUDE.md` at your vault root (`~/ideation/` by default)
- Creates an empty `_decisions-index.md`
- Patches your ideate skill with the Decision Protocol (if installed)

After install, for each project create node folders:
```bash
mkdir -p ~/ideation/<your-project>/{councils,decisions,questions}
```

---

## Usage

**Start a project:**
```
/ideate my-project
```
Council fires automatically when significant decisions arise. Say "skip council" to bypass per decision.

**Standalone deliberation (outside of ideation):**
```
council this: [your question or decision]
```

**Write a verdict to the vault (after council):**
```
vault write-council
```

**Commit a decision (after you approve the verdict):**
```
vault write-decision
```

**Track an open question:**
```
vault write-question
```

**Open your vault in Obsidian:**
Open `~/ideation/` as an Obsidian vault. Council and decision nodes appear as linked graph nodes automatically.

---

## Vault structure

```
~/ideation/
├── CLAUDE.md                         ← session-start orientation
├── _decisions-index.md               ← global decisions index
└── <your-project>/
    ├── design.md                     ← ideation design file
    ├── councils/
    │   └── YYYY-MM-DD-<slug>.md      ← council verdict node
    ├── decisions/
    │   └── YYYY-MM-DD-<slug>.md      ← committed decision node
    └── questions/
        └── YYYY-MM-DD-<slug>.md      ← open question node
```

---

## Skills included

| Skill | File | Purpose |
|---|---|---|
| `vault` | `skills/vault/SKILL.md` | Writes council/decision/question nodes to vault |
| `llm-council` | fetched from aiwithremy | Multi-agent deliberation (5 advisors + peer review) |
| ideate patch | `patches/ideate-decision-protocol.md` | Wires council + vault into the ideate skill |

---

## Credits

- Council methodology: [Andrej Karpathy's LLM Council](https://github.com/karpathy/llm-council)
- llm-council skill: [@aiwithremy](https://github.com/aiwithremy/claude-skills-llm-council)
