#!/usr/bin/env bash
# scripts/deploy.sh <tag>: ships a tag to Northhost, app tally-web.
set -eu
tag=${1:?usage: scripts/deploy.sh <tag>}
git archive "$tag" | northhost push tally-web --release "$tag"
northhost open tally-web --check /
