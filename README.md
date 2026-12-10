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

# Celestial Codex

Celestial Codex is a reference for my Synology setup, Plex Media Server, and the tools I build and use.

## Overview

The [public wiki](https://scottgigawatt.github.io/wiki/) uses [Zensical Modern](https://zensical.org/) and runs on GitHub Pages.

## Authoring and Editing

### Editing Content

Documents are stored in the `docs` directory of this repository. You can edit them via the GitHub web UI or locally.

- To edit documents using the GitHub web UI, click the pencil icon at the top right of the page, make your changes in Markdown, add a commit message, and click "Commit changes".
- For a better authoring experience, use Visual Studio Code with recommended plugins:
    - **[markdownlint](https://marketplace.visualstudio.com/items?itemName=DavidAnson.vscode-markdownlint)**: Checks for formatting issues.
    - **[Markdown All in One](https://marketplace.visualstudio.com/items?itemName=yzhang.markdown-all-in-one)**: Offers shortcuts, table of contents generation, and enhanced preview features.

### Managing Navigation

Edit `project.nav` in `zensical.toml` to add or move a navigation entry. Paths are relative to `docs/`.

## Local Development

### Preview with Python

With Python 3.15 installed, run the following from the checkout. Open <http://localhost:8000/wiki/> to preview changes, or run `make docs` to validate and generate the static site in `site/`.

```sh
make docs-serve
```

### Preview with Docker or Synology

With Docker Compose v2 on an amd64 or arm64 host, run the following from the checkout. Open <http://localhost:8800/wiki/> or use `make open` on macOS. Use `make logs` to follow the server and `make down` to stop it.

```sh
make start
```

For a Synology Container Manager project, clone the repository, create a project from its `docker-compose.yml`, and set `HOST_WIKI_PATH` to the checkout's absolute NAS path if needed. Use [`example.env`](example.env) for the available port and resource settings. The server live-reloads Markdown and reads the theme from the mounted public sources. Recreate the container after changing `zensical.toml`.

If you already run the previous Docker preview, stop that project from its existing checkout before starting the new service on the same port. Carry forward any custom host port or resource limits through the new Zensical settings in [`example.env`](example.env).

The Docker preview mounts public source files and omits Git author and revision metadata. Use a full checkout with `make docs-serve` to preview those fields.

## Publishing

1. In **Settings → Environments → github-pages**, add `main` to the allowed deployment branches.
2. In **Settings → Pages → Build and deployment**, set **Source** to **GitHub Actions**.
3. Use **Actions → Publish Celestial Codex → Run workflow** on `main` if the first deployment did not start after the migration merged.

The Pages workflow builds from full Git history and deploys only from `main`.

### Secure Access to Synology Applications

Use DSM 7 Reverse Proxy to configure secure access to Synology applications. Follow the guide [here](https://mariushosting.com/synology-how-to-use-reverse-proxy-on-dsm-7/) for DSM 7.

> **Note**: If you encounter "Socket closed" errors when accessing the DSM UI via reverse proxy and trying to open terminals for running containers, enable WebSocket for the reverse proxy record:
>
> 1. Go to `Control Panel -> Application Portal -> Reverse Proxy`.
> 1. Select `Edit` for your reverse proxy record.
> 1. Navigate to the `Custom Header` tab.
> 1. From the `Create` dropdown, select `WebSocket`.
> 1. Save the changes to resolve the issue.

## License

This project is licensed under the Apache 2 License - see the [LICENSE](LICENSE) file for details.

---
Contributions to improve the Synology Wiki are welcome. Please feel free to submit pull requests or provide feedback. Happy documenting!
