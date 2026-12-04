#!/usr/bin/env bash
# PostToolUse hook (Edit | MultiEdit | Write): app code must be styled through the design system.
# Raw colours, fonts and numeric layout values in feature code go back to Claude (exit code 2) with the
# offending lines. The design-system package itself is exempt: that is where tokens get their values.
set -uo pipefail

file=$(jq -r '.tool_input.file_path // empty')
[[ "$file" == *.swift && -f "$file" ]] || exit 0

project_dir=${CLAUDE_PROJECT_DIR:-$PWD}
case "$file" in
    "$project_dir"/PremiumBricks/Features/* | "$project_dir"/PremiumBricks/App/*) ;;
    *) exit 0 ;;
esac

pattern='Color\(|Color\.(red|blue|green|black|white|gray|orange|yellow|pink|purple|mint|teal|cyan|indigo|brown)\b'
pattern+='|\.font\(\.(system|custom)|Font\.(system|custom)|UIColor\('
pattern+='|\.padding\([0-9]|\.padding\(\.[a-z]+, [0-9]|cornerRadius: [0-9]|\.cornerRadius\([0-9]'
pattern+='|\.frame\((width|height|minHeight|maxWidth): [0-9]|\.opacity\(0\.[0-9]|\.shadow\('

if hits=$(grep -nE "$pattern" "$file"); then
    {
        echo "Design-system rule (.claude/rules/design-system.md): feature code uses DS tokens and components only."
        echo "Replace these with a token or a DS component, or add the missing one to Packages/DesignSystem first:"
        echo "$hits"
    } >&2
    exit 2
fi
exit 0
