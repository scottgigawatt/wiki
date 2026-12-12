# Celestial Codex

Celestial Codex is a reference for my Synology setup, Plex Media Server, and the tools I build and use.

<hr />

<p align="center">
  <em>🌌 Star this repo — unlock the cosmic codex and map the constellations of forbidden knowledge.</em>
</p>

<p align="center">
  <img src="https://img.shields.io/github/license/scottgigawatt/wiki?label=Celestial%20Charter&color=blue" alt="License" />
  <img src="https://img.shields.io/github/last-commit/scottgigawatt/wiki?label=Last%20Star%20Chart&logo=git&color=green" alt="Last Commit" />
  <img src="https://img.shields.io/github/repo-size/scottgigawatt/wiki?label=Archive%20Mass&color=orange" alt="Repo Size" />
</p>

<p align="center">─── ⛧ ───</p>

<p align="center">
    <em>⚡ Lost in the labyrinth or seeking the Oracle? Cross the River Styx and <strong>Enter 🔥HADES🔥</strong>.</em>
</p>

<p align="center">
  <a href="https://discord.gg/BpEGzWwGYf">
    <img src="https://img.shields.io/discord/1403601106315116626?label=%F0%9F%94%A5HADES%F0%9F%94%A5&logo=discord&logoColor=white&color=5865F2" alt="🔥HADES🔥 Discord" />
  </a>
</p>

<hr />

## Overview

The [public wiki](https://scottgigawatt.github.io/wiki/) uses [Zensical Modern](https://zensical.org/) and runs on GitHub Pages.

## Authoring and editing

### Editing content

Documents are stored in the `docs` directory of this repository. You can edit them via the GitHub web UI or locally.

- To edit documents using the GitHub web UI, click the pencil icon at the top right of the page, make your changes in Markdown, add a commit message, and click "Commit changes".
- If you use VS Code, install the workspace's recommended extensions for EditorConfig, Markdown linting, and spell checking.

Install [pre-commit](https://pre-commit.com/#install) and run the same checks used by pull request CI:

```sh
pre-commit install
pre-commit run --all-files
```

Add genuine project vocabulary to [cspell.json](cspell.json) so editors and CI use the same dictionary.

### Managing navigation

Edit `project.nav` in `zensical.toml` to add or move a navigation entry. Paths are relative to `docs/`.

## Local development

### Preview with Python

With Python 3.15 installed, run the following from the checkout. Open <http://localhost:8000/wiki/> to preview changes, or run `make docs-python` to validate and generate the static site in `site/`.

```sh
make docs-serve-python
```

### Preview with Docker or Synology

With Docker Compose v2 on an amd64 or arm64 host, run the following from the checkout. Open <http://localhost:8800/wiki/> after the server starts. Stop the foreground preview with Ctrl+C. Set `DOCS_AUTHOR_PORT` if this port is in use.

```sh
make docs-serve
```

For a Synology Container Manager project, clone the repository, include `docker-compose.yml` and `docker-compose.build.yml` when running the `authoring` service, and set `HOST_WIKI_PATH` to the checkout's absolute NAS path if needed. Use [`example.env`](example.env) for the available port and resource settings. The server live-reloads Markdown and reads the theme from the mounted public sources. Recreate the container after changing `zensical.toml`.

If you already run the previous Docker preview, stop that project from its existing checkout before starting the new service on the same port. Carry forward any custom host port or resource limits through the new Zensical settings in [`example.env`](example.env).

The Docker preview mounts public source files and omits Git author and revision metadata. Use a full checkout with `make docs-serve-python` to preview those fields.

## Run the published wiki

With Docker and Compose installed, copy `example.env` to `.env` if `.env` does not already exist. Choose the version and host port in `.env`, then start the published image:

```sh
make up
```

The Compose runtime pulls `ghcr.io/scottgigawatt/wiki:latest` by default and serves the site at <http://localhost:8800/wiki/>. Use `make up-build` to run a separate local image. Before the first stable release, use the local build or select `WIKI_TAG=edge` after GHCR publication. The runtime is unprivileged, uses a read-only filesystem with a temporary directory, and supports amd64, arm64, and ARMv7. Use an amd64 or arm64 builder for local rendering. Use `make docs` for a source-only static export.

See the [Docker guide](docker/README.md) for the image design, local run example, and authoring and export commands.

## Publishing

Main builds publish edge and commit-tagged GHCR images. An annotated stable tag on main publishes exact and minor version aliases plus latest. Publishing a stable GitHub release triggers Pages. The workflow picks the latest published release and waits for its matching GHCR manifest before deployment. Git history provides author credits and revision dates in the published builds.

### Secure access to Synology applications

Use DSM 7 Reverse Proxy to configure secure access to Synology applications. Follow the [Synology reverse proxy guide](https://mariushosting.com/synology-how-to-use-reverse-proxy-on-dsm-7/) for DSM 7.

> **Note**: If you encounter "Socket closed" errors when accessing the DSM UI via reverse proxy and trying to open terminals for running containers, enable WebSocket for the reverse proxy record:
>
> 1. Go to `Control Panel -> Application Portal -> Reverse Proxy`.
> 1. Select `Edit` for your reverse proxy record.
> 1. Navigate to the `Custom Header` tab.
> 1. From the `Create` dropdown, select `WebSocket`.
> 1. Save the changes to resolve the issue.

## License

This project is licensed under the Apache License 2.0. See [LICENSE](LICENSE) for details.

---
Contributions to improve the Synology Wiki are welcome. Please feel free to submit pull requests or provide feedback. Happy documenting!
