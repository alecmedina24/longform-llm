# Ideation Vault

This directory is the root of a longform-llm workflow system.
Vault root: ~/ideation/

## Node types

All nodes have a `type:` frontmatter field. Three types exist alongside
existing ideation project files:

- `decision` — a committed architectural or design choice
- `council`  — a council session verdict that produced a decision
- `question` — a tracked open question, open or resolved

## Folder structure

Each ideation project directory contains three subfolders for its nodes:

  <project>/councils/    — council verdict nodes
  <project>/decisions/   — committed decision nodes
  <project>/questions/   — open question nodes

Existing files (design.md, index.md, proposal.md, log.md) are untouched.

## Cross-session memory

_decisions-index.md at this vault root is the global decisions index.
It contains one line per committed decision across all projects.
The council reads this file at Step 1 before every session.

## Workflow conventions

- Council deliberation is ON by default for every major decision.
  Say "skip council" to opt out per decision.
- All vault writes are handled by the vault skill — invoke it explicitly.
  Do not write council, decision, or question nodes ad hoc.
- Reads use native Claude Code tools: Read, Glob, Grep.
  No MCP or plugin required for core traversal.

## Council integration

When the council skill runs its Step 1 context scan, it MUST read
_decisions-index.md before framing the question. This gives the council
full cross-session awareness of prior committed decisions.

  Always inject at Step 1: Read("~/ideation/_decisions-index.md")

Include the index contents in the framed question as "Prior committed
decisions across all projects:" so every advisor has the full history.

## Traversal patterns

  All decisions for a project:  Glob("<project>/decisions/*.md")
  All councils for a project:   Glob("<project>/councils/*.md")
  Find by type across vault:    Grep("^type: decision")
  Global decisions index:       Read("_decisions-index.md")

## Role boundary

This file is orientation only. It degrades in long sessions.
All write-critical schema and conventions live in the vault skill,
which is always invoked fresh regardless of context window state.
