---
title: Zensical authoring guide
description: Edit, preview, and validate the Celestial Codex.
icon: material/human-male-board-poll
---

[Zensical](https://zensical.org/) builds this wiki from Markdown and publishes it through GitHub Pages.

## ✏️ Authoring and Editing

### 📝 Editing Content

Documents are stored in the `docs` directory of this repository. You can edit them via the GitHub web UI or locally.

- To edit documents using the GitHub web UI, click the pencil icon at the top right of the page, make your changes in Markdown, add a commit message, and click "Commit changes".
- For a better authoring experience, use Visual Studio Code with recommended plugins:
    - **[markdownlint](https://marketplace.visualstudio.com/items?itemName=DavidAnson.vscode-markdownlint)**: Checks for formatting issues.
    - **[Markdown All in One](https://marketplace.visualstudio.com/items?itemName=yzhang.markdown-all-in-one)**: Offers shortcuts, table of contents generation, and enhanced preview features.

### 🗺️ Managing Navigation

Edit `project.nav` in `zensical.toml` to add or move a menu entry. Paths are relative to `docs/`.

## 💻 Local Development

### ⚙️ Using the Makefile

With Python 3.15 installed, run the following from your checkout and open <http://localhost:8000/wiki/>.

```sh
make docs-serve
```

With Docker Compose v2, run the following and open <http://localhost:8800/wiki/>.

```sh
make start
```

Run `make docs` before submitting a change to check internal links and render the static site in `site/`.

## 🛠️ Tips and Tricks

### 🖼️ Managing Images

To include images, paste them into a GitHub issue to get a URL, then use that URL in your Markdown document.

### 🔧 Code examples with braces { #mkdocs-macros }

Put commands and configuration samples in a fenced code block with a language label. Zensical preserves literal braces inside the block.
