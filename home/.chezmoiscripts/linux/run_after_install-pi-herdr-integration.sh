#!/bin/bash
set -euo pipefail

# Herdr's Pi extension reports agent state to Herdr, which pi-subagents'
# Herdr metadata relies on. Runs on every apply because herdr is pinned to
# latest in mise, so the installed extension follows the current release.
# The name sorts after install-mise-tools so herdr is installed first.
mise exec -- herdr integration install pi
