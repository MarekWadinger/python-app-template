#!/usr/bin/env bash
# One-time release setup for the GitHub repo this runs in. Safe to re-run.
# - a write deploy key, whose private half is the RELEASE_DEPLOY_KEY secret bump.yml pushes with
# - the `main` ruleset from .github/rulesets/main.json, replacing classic branch protection
# - removal of the old COMMITIZEN_TOKEN secret
# Needs `gh` logged in as a repo admin, and `ssh-keygen`.
set -euo pipefail

repo="$(gh repo view --json nameWithOwner --jq .nameWithOwner)"
ruleset_file="$(git rev-parse --show-toplevel)/.github/rulesets/main.json"
key_title="release workflow (bump.yml)"

echo "• Repository: $repo"

key_ids="$(gh repo deploy-key list --repo "$repo" --json id,title \
    --jq ".[] | select(.title == \"$key_title\") | .id")"
secrets="$(gh secret list --repo "$repo" --json name --jq '.[].name')"

if [[ -n "$key_ids" ]] && grep -Fxq RELEASE_DEPLOY_KEY <<<"$secrets"; then
    echo "• Deploy key '$key_title' and RELEASE_DEPLOY_KEY exist; skipping (delete the key to rotate it)."
else
    # A key without its secret is useless: the private half is gone, so replace the key.
    for id in $key_ids; do
        gh repo deploy-key delete "$id" --repo "$repo"
        echo "• Deleted deploy key $id, which had no RELEASE_DEPLOY_KEY secret."
    done
    tmp="$(mktemp -d)"
    trap 'rm -rf "$tmp"' EXIT
    ssh-keygen -q -t ed25519 -N "" -C "$key_title" -f "$tmp/key"
    gh repo deploy-key add "$tmp/key.pub" --repo "$repo" --title "$key_title" --allow-write >/dev/null
    gh secret set RELEASE_DEPLOY_KEY --repo "$repo" <"$tmp/key"
    echo "• Added write deploy key '$key_title' and the RELEASE_DEPLOY_KEY secret."
fi

if grep -Fxq main <<<"$(gh api --paginate "repos/$repo/rulesets" --jq '.[].name')"; then
    echo "• Ruleset 'main' exists; skipping."
else
    gh api -X POST "repos/$repo/rulesets" --input "$ruleset_file" >/dev/null
    echo "• Created ruleset 'main' from .github/rulesets/main.json."
fi

# GET answers 404 when main has no classic protection; any other error stops the script.
if protection_error="$(gh api "repos/$repo/branches/main/protection" --silent 2>&1)"; then
    gh api -X DELETE "repos/$repo/branches/main/protection" --silent
    echo "• Deleted classic branch protection on main (the ruleset replaces it)."
elif [[ "$protection_error" == *"HTTP 404"* ]]; then
    echo "• No classic branch protection on main."
else
    echo "$protection_error" >&2
    exit 1
fi

if grep -Fxq COMMITIZEN_TOKEN <<<"$secrets"; then
    gh secret delete COMMITIZEN_TOKEN --repo "$repo"
    echo "• Deleted the COMMITIZEN_TOKEN secret."
else
    echo "• No COMMITIZEN_TOKEN secret."
fi

echo "✅ Releases push with the deploy key; main accepts changes only through pull requests."
