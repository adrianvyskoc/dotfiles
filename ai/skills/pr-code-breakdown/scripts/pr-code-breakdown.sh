#!/usr/bin/env bash
# Lines a PR/MR adds and removes, split into client code (what ships to users) and
# developer code (tests, Storybook, mocks, tooling), as markdown for its description.
# usage: pr-code-breakdown.sh <base-ref> [head-ref]     (head defaults to HEAD)
# <base-ref> is the PR's own base (a stacked PR: its parent branch, not main). First match wins.
set -euo pipefail
base="${1:?usage: pr-code-breakdown.sh <base-ref> [head-ref]}"
head="${2:-HEAD}"
git diff --numstat -M "$base...$head" | awk -F'\t' '
function kind(p) {
  if (p ~ /(^|\/)(package-lock\.json|pnpm-lock\.yaml|yarn\.lock|bun\.lockb?|deno\.lock|composer\.lock|Cargo\.lock|Podfile\.lock|go\.sum)$/) return "Generated"
  if (p ~ /\.(gen|generated)\.[a-z]+$|\.snap$|\.min\.(js|css)$|(^|\/)(dist|build|__snapshots__)\//) return "Generated"
  if (p ~ /(^|\/)__mocks__\/|(^|\/)mocks?\/|(^|\/)fixtures?\/|(^|\/)fakes?\/|\.mock\.[a-z]+$|[Ff]ixtures?\.[a-z]+$|(^|\/)fake[^\/]*\.[a-z]+$/) return "Mocks & fixtures"
  if (p ~ /\.stories\.[a-z]+$|(^|\/)\.storybook\//) return "Storybook"
  if (p ~ /\.(test|spec|itest|e2e)\.[a-z]+$|_test\.[a-z]+$|Test\.(php|java|kt)$|(^|\/)(__tests__|tests?|e2e|cypress|playwright|\.maestro)\//) return "Tests"
  if (p ~ /\.mdx?$|(^|\/)docs?\/|(^|\/)\.(claude|agents|cursor)\/|(^|\/)(LICENSE|CHANGELOG)[^\/]*$/) return "Docs & AI rules"
  if (p ~ /(^|\/)migrations?\//) return "Migrations"
  if (p ~ /(^|\/)\.[^\/]+$|(^|\/)\.(github|gitlab|husky|vscode|devcontainer)\/|(^|\/)(scripts|tools|ci)\//) return "Tooling & config"
  if (p ~ /\.config\.[a-z]+$|(^|\/)(package\.json|composer\.json|tsconfig[^\/]*\.json|Dockerfile[^\/]*|docker-compose[^\/]*\.ya?ml|Makefile|CMakeLists\.txt)$/) return "Tooling & config"
  return "Source"
}
function row(c) { if (!f[c]) return
  printf "| %s | %d | %d | %d | %s |\n", c, f[c], a[c], d[c], pct(a[c]) }
function pct(n) { return counted ? int(100 * n / counted + 0.5) "%" : "—" }
function group(label, list,    i, n, names, ga, gd, gf) {
  n = split(list, names, "|")
  for (i = 1; i <= n; i++) { ga += a[names[i]]; gd += d[names[i]]; gf += f[names[i]] }
  if (!gf) return
  printf "| **%s** | **%d** | **%d** | **%d** | **%s** |\n", label, gf, ga, gd, pct(ga)
  for (i = 1; i <= n; i++) row(names[i])
}
{ if ($1 == "-") next; c = kind($3); a[c] += $1; d[c] += $2; f[c]++; ta += $1; td += $2; tf++ }
END {
  if (!tf) { print "No changed text files between the two refs."; exit }
  client = a["Source"] + a["Migrations"]
  dev = a["Tests"] + a["Storybook"] + a["Mocks & fixtures"] + a["Tooling & config"]
  counted = client + dev
  print "| Kind | Files | + | − | Share of + |"
  print "|---|---:|---:|---:|---:|"
  group("Client code", "Source|Migrations")
  group("Developer code", "Tests|Storybook|Mocks & fixtures|Tooling & config")
  n = split("Docs & AI rules|Generated", other, "|")
  for (i = 1; i <= n; i++) if (f[other[i]])
    printf "| %s (not counted) | %d | %d | %d | — |\n", other[i], f[other[i]], a[other[i]], d[other[i]]
  printf "| **Total** | **%d** | **%d** | **%d** | |\n", tf, ta, td
  if (counted)
    printf "\n**Client code %d lines (%s) · Developer code %d lines (%s)** of %d added code lines.\n", client, pct(client), dev, pct(dev), counted
  else
    print "\nNo code lines added: docs or generated files only."
}'
