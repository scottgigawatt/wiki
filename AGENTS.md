<!--
  Copyright 2026 Scott Gigawatt

  SPDX-License-Identifier: Apache-2.0

  AGENTS.md: Contributor and automation guidance for Celestial Codex.
  -->

# Repository instructions

## Configuration style

Follow the repository’s `.editorconfig` for whitespace. Use two spaces per YAML nesting level, including GitHub Actions workflows. Keep language-specific editor settings aligned with these rules.

Preserve the file header, explanatory comments, section order, and spacing when editing configuration. In `.editorconfig`, place a plain-English purpose comment immediately above `root = true` and each settings block. Frame it with a bare `#` line above and below, and leave one blank line between blocks. Group matching settings when the comment explains every file type or exception it covers. When consolidating sections, retain the reasons documented in the original comments and compare the result with the pre-change file.

## Repository scope

Celestial Codex is a public Zensical site published to GitHub Pages. Keep documentation in `docs/`, site configuration in `zensical.toml`, template overrides in `overrides/`, and preview tooling in `docker/`. Keep generated site files, caches, local environment files, credentials, and identifying diagnostic output out of commits.

## Documentation and formatting

Use sentence case in new headings. Keep one H1 per page, describe commands using fenced blocks with language labels, and use descriptive link text. Keep each ordinary paragraph on one physical line. Before changing published paths or headings, check navigation, inbound links, and heading anchors. Keep existing public routes stable when upgrading the site.

Use the checked-in Markdown rules and project spell-check dictionary. Add only real names, acronyms, or technical vocabulary to the dictionary. Preserve licenses, file headers, formatting-sensitive content, and upstream notices.

## Build and review

Run `pre-commit run --all-files` and `make docs` for site and tooling changes. For preview changes, inspect the Make or Compose command and validate with `docker compose --env-file example.env config --quiet` and a disposable preview build. Use full Git history to verify public author and revision metadata. Site and CI validation do not authorize publishing or changing repository settings.

Pin external GitHub Actions to commit SHAs with version comments. Keep default permissions read-only, isolate deployment privileges to the Pages deployment job, and keep pull request checks independent of secrets. Use Renovate for routine dependency updates and GitHub security advisories for security-only updates.
