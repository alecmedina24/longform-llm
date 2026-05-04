---
name: vault
description: "Write vault nodes for the longform-llm system. Four operations: write-council (after chairman synthesis, BEFORE showing verdict to user), write-decision (on explicit human approval only, updates index atomically), write-question (when user flags a question for cross-session tracking), supersede-decision (when a new decision replaces a prior committed one). TRIGGERS: 'vault write-council', 'vault write-decision', 'vault write-question', 'vault supersede-decision'. This skill is fully self-contained — all schema, paths, and conventions are embedded here. Never rely on CLAUDE.md being in context."
---

# Vault Skill

This skill is the single write authority for the longform-llm vault. It writes nodes and updates the decisions index. It does not read, search, or query — those are Claude's job with native tools.

---

## Embedded constants

These values are hardcoded in this skill. They never come from session context or CLAUDE.md.

- **Vault root:** `~/ideation/`
- **Index path:** `~/ideation/_decisions-index.md`
- **Active session file:** `~/.claude/.active-ideation`
- **Node subfolders** within each project: `councils/`, `decisions/`, `questions/`

---

## Step 0: Resolve project path (required before every operation)

Read `~/.claude/.active-ideation`. This file contains the full path to the active ideation project directory (e.g. `~/ideation/2026-05-02-my-project`).

Extract the project directory name from the path (e.g. `2026-05-02-my-project`).

Confirm with one line before writing: **"Writing to project: `2026-05-02-my-project` — correct?"**

Proceed immediately unless the user corrects it.

---

## Operation: write-council

**When:** Immediately after the council chairman synthesis is complete. Write the node **before** showing the verdict to the user. The durable record must exist before the session can be interrupted.

**Extract from the conversation:**
- `question` — the framed question the council received at Step 1 (verbatim)
- `verdict` — the full chairman synthesis text
- `slug` — derive from the question: lowercase, hyphenated, max 5 words (e.g. "vault-root-choice")
- `date` — today's date: YYYY-MM-DD

**Collision check:** Before writing, check if `<project-path>/councils/<date>-<slug>.md` already exists. If it does, append `-2` to the slug (then `-3`, etc.) until the path is clear.

**Write to:** `<project-path>/councils/<date>-<slug>.md`

**Node format:**
```
---
type: council
date: <date>
slug: <slug>
project: <project-directory-name>
question: "<question>"
linked-decision: ""
---

<verdict>
```

**After writing:** Output the confirmed write path on one line. Then show the verdict in chat.

---

## Operation: write-decision

**When:** The human explicitly approves a council verdict. Explicit approval signal required — "approved", "yes commit this", "go with that". Do **not** invoke on tentative responses, partial agreement, or "looks good" without clear commitment.

**Extract from the conversation:**
- `slug` — same slug used for the council node for this decision (shared)
- `date` — same date used for the council node
- `summary` — one-line plain text summary of what was decided. Must be self-contained: it will appear in the index without surrounding context. If unclear, ask: "What's the one-line summary for the index?"
- `project` — from Step 0

**Collision check:** Same as write-council.

**Write to:** `<project-path>/decisions/<date>-<slug>.md`

**Node format:**
```
---
type: decision
date: <date>
slug: <slug>
project: <project-directory-name>
status: committed
council-ref: "[[councils/<date>-<slug>]]"
summary: "<summary>"
---
```

**Back-fill council node:** Read `<project-path>/councils/<date>-<slug>.md`. Update the `linked-decision: ""` line to `linked-decision: "[[decisions/<date>-<slug>]]"`. Write the file back.

**Update index (atomic with node write):** Read `~/ideation/_decisions-index.md`. Find the `## <project-directory-name>` section. Append this line immediately after the section header:
```
- <date> · [[<project-dir>/decisions/<date>-<slug>|<summary>]] · committed
```
If the project section does not exist, create it before appending.

**After writing:** Confirm all three operations on separate lines:
1. Decision node: `<path>`
2. Council back-filled: `<path>`
3. Index updated: `_decisions-index.md`

---

## Operation: write-question

**When:** The user explicitly flags an open question for cross-session tracking (not every open question in a design file — only ones the user wants persisted in the vault).

**Extract from the conversation:**
- `question-text` — the full question
- `slug` — derived from question-text: lowercase, hyphenated, max 5 words
- `date` — today's date: YYYY-MM-DD
- `linked-to` — the design file or node where this question originated (e.g. `[[design.md]]`)
- `project` — from Step 0

**Write to:** `<project-path>/questions/<date>-<slug>.md`

**Node format:**
```
---
type: question
date: <date>
slug: <slug>
project: <project-directory-name>
status: open
linked-to: "<linked-to>"
resolution: ""
---

<question-text>
```

**After writing:** Confirm the write path.

---

## Operation: supersede-decision

**When:** A new decision replaces a previously committed decision.

**Extract from the conversation:**
- `old-date` + `old-slug` — identifies the decision being superseded
- All inputs needed for write-council and write-decision for the replacement

**Execute in this exact order:**

1. Run **write-council** for the new council session
2. Run **write-decision** for the replacement decision (this back-fills the new council node and updates the index)
3. Read `<project-path>/decisions/<old-date>-<old-slug>.md`. Make two changes:
   - `status: committed` → `status: superseded`
   - Add new line: `superseded-by: "[[decisions/<new-date>-<new-slug>]]"`
   Write the file back.
4. Read `~/ideation/_decisions-index.md`. Find the line for the old decision and append ` · superseded` to it. Write the file back.

**After writing:** Confirm all four operations:
1. New council node: `<path>`
2. New decision node: `<path>`
3. Old decision updated: `<path>` (now superseded)
4. Index updated: old entry marked superseded, new entry appended

---

## Important rules

- **Never delete vault nodes.** Superseded decisions stay in the graph permanently.
- **write-council always fires before the user sees the verdict.** No exceptions.
- **write-decision fires only on explicit human approval.** Tentative agreement is not approval.
- **The index is append-only.** Never rewrite it in full. Append or update individual lines only.
- **This skill is self-contained.** All paths, schema, and conventions live here. Do not consult CLAUDE.md for write-critical information — it may be degraded in long sessions.
- **Retroactive writes are valid.** If a write was missed earlier in the session, the skill can be invoked retroactively to write the node from conversation history.
