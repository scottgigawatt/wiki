#!/bin/sh

#
# Copyright 2025-2026 Scott Gigawatt
#
# SPDX-License-Identifier: Apache-2.0
#
# zensical-entrypoint.sh: Run Zensical against source-only mounts.
#

# Usage: zensical-entrypoint build|serve [Zensical options]

set -eu

command=$1
shift

#
# The preview accepts public source mounts. Full Git history is available in Pages.
#
sed '/^\[project\.plugins\.git-authors\]$/a\
enabled = false
/^\[project\.plugins\.git-revision-date-localized\]$/a\
enabled = false
' zensical.toml > .zensical-preview.toml

exec zensical "$command" --config-file .zensical-preview.toml "$@"
