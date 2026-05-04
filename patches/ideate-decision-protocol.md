# Ideate Skill Patch — Decision Protocol

Add the following section to `~/.claude/skills/ideate/SKILL.md`.

**Where to insert:** After the `## On "approve design"` block and before `## Subsystem Design Mode`.

---

```markdown
## Decision Protocol — Council & Vault Integration

This section applies to both the main design flow and Subsystem Design Mode.

### When to invoke the council

Any time a significant design decision is ready to be finalized — meaning it would be logged as a new entry in the Decisions Log — pause before writing it to disk.

A decision is significant if it:
- Chooses between two or more real architectural options
- Commits to an approach that constrains other subsystems
- Cannot easily be reversed once implementation begins

A decision is NOT significant (log directly, no council needed) if it:
- Resolves a trivial open question with an obvious answer
- Is a clarification or naming choice with no architectural impact
- Was already deliberated earlier in the session and the user is simply confirming

### Protocol for significant decisions

1. **Invoke the llm-council skill** — frame the decision as the council question, including the relevant design context. The council reads `_decisions-index.md` at Step 1 (per CLAUDE.md conventions) for cross-session context.
2. **Invoke vault write-council** after the chairman synthesis completes — before showing the verdict to the user.
3. Present the verdict.
4. On explicit user approval:
   - **Invoke vault write-decision** to commit the decision node and update `_decisions-index.md`
   - Then add the entry to the Decisions Log table in design.md
5. On rejection or revision request: do not log the decision. Iterate on the design and return to step 1 when the revised decision is ready.

**Skip council:** The user can say "skip council" for any specific decision. Log it directly to the Decisions Log in that case without invoking the council or vault write-council. Still invoke vault write-decision if the decision warrants a vault node.

### In Subsystem Design Mode

The same protocol applies when a component-level decision is finalized during subsystem design. Council fires before the decision is logged; vault writes follow.
```

---

The install script (`install.sh`) applies this patch automatically if the ideate skill is present.
