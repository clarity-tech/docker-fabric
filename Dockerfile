# Fabric task runner for deploys, on Python 3 (via fab-classic).
#
# Replaces the end-of-life python:2 / Debian buster image, which could no longer
# be rebuilt (buster apt repos are archive-only, so `apt-get update` 404s). The
# deploy fabfiles keep the Fabric 1.x API and the `fab task:a,b` CLI unchanged.
FROM python:3.12-slim-bookworm

LABEL io.claritytech.image.authors="manash@claritytech.io"
LABEL org.opencontainers.image.source="https://github.com/clarity-tech/docker-fabric"
LABEL org.opencontainers.image.description="Fabric 1.x API (fab-classic) deploy task runner on Python 3"

# Tools the deploy jobs rely on. The slim base does NOT bundle openssh-client
# (the old python:2 buildpack-deps base did); ssh and ssh-agent come from it.
RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        openssh-client \
        gosu \
        curl \
        ca-certificates \
        zip \
        unzip \
        git \
    && apt-get -y autoremove \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

COPY requirements.txt /tmp/requirements.txt
RUN pip install --no-cache-dir -r /tmp/requirements.txt \
    && rm -f /tmp/requirements.txt \
    && fab --version

WORKDIR /app
VOLUME /app
