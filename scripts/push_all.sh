#!/usr/bin/env bash
set -euo pipefail
CSV_PATH="/Users/xinyuwang/Desktop/github_accounts.csv"
if [[ ! -f "$CSV_PATH" ]]; then echo "missing accounts CSV" >&2; exit 1; fi
line=$(sed -n "2p" "$CSV_PATH")
username=$(printf "%s" "$line" | cut -d, -f1)
email=$(printf "%s" "$line" | cut -d, -f2)
token=$(printf "%s" "$line" | cut -d, -f3)
if [[ -z "$token" ]]; then echo "missing token" >&2; exit 1; fi

git config user.name "$username"
git config user.email "$email"
repo_url="https://$username:$token@github.com/zhangsan-12113/EclipseTip.git"
(git remote remove origin 2>/dev/null || true)
git remote add origin "$repo_url"
git push -u origin master
