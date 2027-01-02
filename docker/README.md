<!--
  Copyright 2026-2027 Scott Gigawatt

  SPDX-License-Identifier: Apache-2.0

  README.md: Container image design and local Docker examples.
-->

# Celestial Codex container

Celestial Codex publishes a static site image to [GitHub Container Registry](https://github.com/scottgigawatt/wiki/pkgs/container/wiki). Use `latest` for the current stable release or choose a [release version](https://github.com/scottgigawatt/wiki/releases) to keep the same version across updates. Use `edge` to try the most recent successful build from `main`.

## How the image is built

1. The [Dockerfile](Dockerfile) uses the pinned Python toolchain to render the site with Zensical. Run the build on an amd64 or arm64 builder.
2. The final Alpine image copies the generated files into Nginx and runs as UID 101 on port 8080. The published runtime supports amd64, arm64, and ARMv7. It contains the rendered files without the Python toolchain, Git history, or wiki source.

The [base Compose file](../docker-compose.yml) runs the published image with a read-only filesystem, a writable `/tmp`, and all Linux capabilities dropped. Its health check requests `/healthz`.

## Build and verify the local image

From the repository root, on an amd64 or arm64 host with Docker and Compose v2, run:

```sh
make build
docker run --rm --read-only --tmpfs /tmp \
    --cap-drop ALL --security-opt no-new-privileges:true \
    --publish 127.0.0.1:8800:8080 wiki:local
```

Open <http://localhost:8800/wiki/>. The health check returns HTTP 200 at <http://localhost:8800/healthz>. Stop the foreground container with Ctrl+C.

Use `make up-build` to start the same local image with Compose. Use `make build-platforms` to check all published architectures without pushing an image.

## Preview or export from source

The [build overlay](../docker-compose.build.yml) provides the live authoring and static export services. Run `make docs-serve` to preview at <http://localhost:8800/wiki/> or `make docs` to export the generated files to `site/`. Set `DOCS_AUTHOR_PORT` if the preview port is already in use. Run `make clean-artifacts` to remove files tracked by the export.

The Docker tools mount public source files without Git history. For author credits and revision dates, preview from a full checkout with `make docs-serve-python`.

See [the root README](../README.md#run-the-published-wiki) for published-image deployment and [the environment example](../example.env) for configurable build and runtime settings.
