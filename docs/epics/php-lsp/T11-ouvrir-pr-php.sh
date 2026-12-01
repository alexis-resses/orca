#!/usr/bin/env bash
# Opens the PHP issue, then PR 1 as a draft on stablyai/orca. Rerunnable: reuses an existing issue or PR.
# Usage: T11-ouvrir-pr-php.sh                -> preview only
#        T11-ouvrir-pr-php.sh --publish      -> create on GitHub
#        T11-ouvrir-pr-php.sh --update-body  -> replace the open PR's description with T11-pr-php.md
set -euo pipefail

readonly UPSTREAM=stablyai/orca
readonly HEAD_BRANCH=feat/lsp-php
readonly FORK_OWNER=alexis-resses
readonly DIR="$(cd "$(dirname "$0")" && pwd)"
readonly ISSUES_MD="$DIR/T11-issues.md"
readonly PR_MD="$DIR/T11-pr-php.md"

publish=false
update_body=false
[[ "${1:-}" == "--publish" ]] && publish=true
[[ "${1:-}" == "--update-body" ]] && update_body=true

work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

issue_block() {
  awk '/^## Issue 1 — PHP/{f=1;next} f&&/^---$/{exit} f' "$ISSUES_MD"
}

issue_title="$(issue_block | sed -n 's/^\*\*Title:\*\* `\(.*\)`$/\1/p')"
issue_block | sed '/^\*\*Title:\*\*/d' | sed -E 's/^\*\*([^*]+)\*\*$/### \1/' | sed '/./,$!d' > "$work/issue.md"

pr_title="$(awk '/^---$/{f=1;next} f' "$PR_MD" | sed -n 's/^\*\*Title:\*\* `\(.*\)`$/\1/p')"
awk '/^---$/{f=1;next} f' "$PR_MD" | sed '/^\*\*Title:\*\*/d' | sed '/./,$!d' > "$work/pr.md"

[[ -n "$issue_title" && -n "$pr_title" ]] || { echo "Titre introuvable dans les fichiers md" >&2; exit 1; }

existing_pr="$(gh pr list --repo "$UPSTREAM" --author @me --head "$HEAD_BRANCH" --state all --json url --jq '.[0].url // ""')"
issue_number="$(gh issue list --repo "$UPSTREAM" --author @me --state all --search "\"$issue_title\" in:title" --json number --jq '.[0].number // ""')"

if $update_body; then
  [[ -n "$existing_pr" && -n "$issue_number" ]] || { echo "PR ou issue introuvable" >&2; exit 1; }
  sed "s/#PHP_ISSUE/#$issue_number/" "$work/pr.md" > "$work/pr-final.md"
  gh pr edit "$existing_pr" --body-file "$work/pr-final.md"
  exit 0
fi

if [[ -n "$existing_pr" ]]; then
  echo "PR déjà ouverte : $existing_pr"
  exit 0
fi

if ! $publish; then
  echo "=== Issue : $issue_title"
  [[ -n "$issue_number" ]] && echo "(existe déjà : #$issue_number, sera réutilisée)"
  cat "$work/issue.md"
  echo
  echo "=== PR draft : $pr_title  ($FORK_OWNER:$HEAD_BRANCH -> $UPSTREAM:main)"
  sed "s/#PHP_ISSUE/#${issue_number:-NUMERO_ISSUE}/" "$work/pr.md"
  echo
  echo "Aperçu seulement. Relancer avec --publish pour créer."
  exit 0
fi

if [[ -z "$issue_number" ]]; then
  issue_url="$(gh issue create --repo "$UPSTREAM" --title "$issue_title" --body-file "$work/issue.md")"
  issue_number="${issue_url##*/}"
  echo "Issue créée : $issue_url"
else
  echo "Issue réutilisée : #$issue_number"
fi

sed "s/#PHP_ISSUE/#$issue_number/" "$work/pr.md" > "$work/pr-final.md"
gh pr create --repo "$UPSTREAM" --base main --head "$FORK_OWNER:$HEAD_BRANCH" --draft \
  --title "$pr_title" --body-file "$work/pr-final.md"
