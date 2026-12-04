#!/usr/bin/env bash
# PostToolUse hook (Edit | MultiEdit | Write): formats the Swift file Claude just changed, then lints it.
# Lint findings go back to Claude (exit code 2), so they are fixed in the same turn instead of in review.
# A missing tool is skipped rather than blocking the edit.
set -uo pipefail

file=$(jq -r '.tool_input.file_path // empty')
[[ "$file" == *.swift && -f "$file" ]] || exit 0

project_dir=${CLAUDE_PROJECT_DIR:-$PWD}
case "$file" in
    "$project_dir"/PremiumBricks/* | "$project_dir"/PremiumBricksTests/* | "$project_dir"/PremiumBricksUITests/* | \
        "$project_dir"/Packages/DesignSystem/Sources/* | "$project_dir"/Packages/DesignSystem/Tests/*) ;;
    *) exit 0 ;;
esac
cd "$project_dir" || exit 0

if command -v swiftformat >/dev/null 2>&1; then
    swiftformat --quiet "$file" >/dev/null 2>&1
fi

if command -v swiftlint >/dev/null 2>&1; then
    if ! findings=$(swiftlint lint --quiet --strict "$file" 2>&1); then
        printf 'SwiftLint found problems in %s:\n%s\n' "$file" "$findings" >&2
        exit 2
    fi
fi
exit 0
