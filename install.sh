#!/usr/bin/env bash
set -e

SKILLS_DIR="$HOME/.claude/skills"
VAULT_ROOT="$HOME/ideation"
ACTIVE_IDEATION="$HOME/.claude/.active-ideation"

echo ""
echo "longform-llm installer"
echo "======================"
echo ""
echo "This will install:"
echo "  - vault skill        → $SKILLS_DIR/vault/SKILL.md"
echo "  - llm-council skill  → $SKILLS_DIR/llm-council/SKILL.md (fetched from GitHub)"
echo "  - CLAUDE.md          → $VAULT_ROOT/CLAUDE.md"
echo "  - _decisions-index   → $VAULT_ROOT/_decisions-index.md"
echo "  - ideate patch       → appended to $SKILLS_DIR/ideate/SKILL.md (if present)"
echo ""
read -p "Vault root [$VAULT_ROOT]: " custom_vault
VAULT_ROOT="${custom_vault:-$VAULT_ROOT}"
echo ""

# Create directories
mkdir -p "$SKILLS_DIR/vault"
mkdir -p "$VAULT_ROOT"

# Install vault skill (substitute vault root path)
sed "s|~/ideation/|$VAULT_ROOT/|g" \
    "$(dirname "$0")/skills/vault/SKILL.md" \
    > "$SKILLS_DIR/vault/SKILL.md"
echo "✓ vault skill installed"

# Fetch llm-council skill from source
mkdir -p "$SKILLS_DIR/llm-council"
curl -sL "https://raw.githubusercontent.com/aiwithremy/claude-skills-llm-council/main/SKILL.md" \
    -o "$SKILLS_DIR/llm-council/SKILL.md"
echo "✓ llm-council skill installed"

# Install CLAUDE.md (substitute vault root path)
sed "s|~/ideation/|$VAULT_ROOT/|g" \
    "$(dirname "$0")/vault-template/CLAUDE.md" \
    > "$VAULT_ROOT/CLAUDE.md"
echo "✓ CLAUDE.md installed at $VAULT_ROOT"

# Install empty decisions index (only if not already present)
if [ ! -f "$VAULT_ROOT/_decisions-index.md" ]; then
    cp "$(dirname "$0")/vault-template/_decisions-index.md" "$VAULT_ROOT/_decisions-index.md"
    echo "✓ _decisions-index.md created"
else
    echo "- _decisions-index.md already exists, skipping"
fi

# Patch ideate skill if present
IDEATE_SKILL="$SKILLS_DIR/ideate/SKILL.md"
PATCH_MARKER="Decision Protocol"

if [ -f "$IDEATE_SKILL" ]; then
    if grep -q "$PATCH_MARKER" "$IDEATE_SKILL"; then
        echo "- ideate skill already patched, skipping"
    else
        # Insert the Decision Protocol section before Subsystem Design Mode
        PATCH_CONTENT=$(cat "$(dirname "$0")/patches/ideate-decision-protocol.md" \
            | sed -n '/^```markdown$/,/^```$/p' \
            | sed '1d;$d')
        sed -i "s|## Subsystem Design Mode|$PATCH_CONTENT\n\n---\n\n## Subsystem Design Mode|" \
            "$IDEATE_SKILL"
        echo "✓ ideate skill patched with Decision Protocol"
    fi
else
    echo "- ideate skill not found at $IDEATE_SKILL"
    echo "  Install the ideate skill first, then re-run this installer to apply the patch."
    echo "  Or apply manually: see patches/ideate-decision-protocol.md"
fi

echo ""
echo "Installation complete."
echo ""
echo "Next steps:"
echo "  1. Open $VAULT_ROOT as an Obsidian vault (optional but recommended)"
echo "  2. For each project, create node folders:"
echo "     mkdir -p \$VAULT_ROOT/<project>/{councils,decisions,questions}"
echo "  3. Start a session: /ideate <your-project>"
echo "  4. Major decisions will automatically go through council."
echo ""
