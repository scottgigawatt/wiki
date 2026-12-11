#
# Copyright 2025-2026 Scott Gigawatt
#
# SPDX-License-Identifier: Apache-2.0
#
# Dockerfile: Build the Celestial Codex live-reload toolchain.
#

ARG DOCS_PYTHON_TAG=3.15.3-slim-trixie@sha256:3d798c82cc312c95993cb79b1b22b02c838fc5fa6f43beb5cffe75d067cadc4e

FROM python:${DOCS_PYTHON_TAG}

#
# Install the same documentation tools as Pages and create an unprivileged workspace.
#
COPY requirements.txt /tmp/requirements.txt
RUN pip install --require-hashes --no-cache-dir --only-binary=:all: --requirement /tmp/requirements.txt && \
    rm /tmp/requirements.txt && \
    install -d -o 65532 -g 65532 /docs

#
# Serve bind-mounted content. The work directory holds only the generated preview.
#
COPY docker/zensical-entrypoint.sh /usr/local/bin/zensical-entrypoint
WORKDIR /docs
USER 65532:65532
EXPOSE 8000
ENTRYPOINT ["/usr/local/bin/zensical-entrypoint"]
CMD ["serve", "--dev-addr", "0.0.0.0:8000"]
