#!/usr/bin/env bash
# Lines a PR adds and removes, by kind of code, as a markdown table for its description.
# usage: ~/.ai/projects/reelsinary/scripts/pr-code-breakdown.sh <base-ref>   (run on the PR branch)
# <base-ref> is the PR's own base (a stacked PR: its parent branch, not master). First match wins.
base="${1:?base ref}"
git diff --numstat -M "$base"...HEAD | awk -F'\t' '
function cat(p) {
  if (p ~ /\.gen\.ts$|(^|\/)deno\.lock$|(^|\/)package-lock\.json$|^static\/startup\//) return "Generated"
  if (p ~ /(^|\/)__mocks__\/|(^|\/)mocks?\/|(^|\/)fixtures?\/|fixtures?\.[jt]s$|(^|\/)test-admin\.ts$|(^|\/)fake[^\/]*\.[jt]s$/) return "Mocks & fixtures"
  if (p ~ /\.stories\.(svelte|[jt]s)$|^\.storybook\//) return "Storybook"
  if (p ~ /\.(test|spec)\.[jt]s$|\.itest\.ts$|^supabase\/itests\/|^tests\//) return "Tests"
  if (p ~ /^docs\/|\.md$|^\.claude\//) return "Docs & AI rules"
  if (p ~ /^supabase\/migrations\//) return "Migrations"
  if (p ~ /^src\/|^static\//) return "Client code (src/)"
  if (p ~ /^supabase\/functions\/|^workers\//) return "Server code (edge fns, workers)"
  return "Scripts & config"
}
{ if ($1 == "-") next; c = cat($3); a[c] += $1; d[c] += $2; f[c]++; ta += $1; td += $2; tf++ }
END {
  n = split("Client code (src/)|Server code (edge fns, workers)|Migrations|Tests|Storybook|Mocks & fixtures|Docs & AI rules|Scripts & config|Generated", order, "|")
  print "| Kind | Files | + | − | Share of + |"
  print "|---|---:|---:|---:|---:|"
  for (i = 1; i <= n; i++) { c = order[i]; if (!f[c]) continue
    printf "| %s | %d | %d | %d | %d%% |\n", c, f[c], a[c], d[c], (ta ? int(100 * a[c] / ta + 0.5) : 0) }
  printf "| **Total** | **%d** | **%d** | **%d** | |\n", tf, ta, td
  prod = a["Client code (src/)"] + a["Server code (edge fns, workers)"] + a["Migrations"]
  verify = a["Tests"] + a["Storybook"] + a["Mocks & fixtures"]
  if (prod) printf "\nTests, stories and mocks: %.1f lines per line of production code.\n", verify / prod
}'
