## Docker container for the Fabric task runner

A small image for running [Fabric](https://www.fabfile.org) `fabfile.py` deploy
tasks in CI (GitLab) or locally.

It runs the **Fabric 1.x API on Python 3** via
[`fab-classic`](https://pypi.org/project/fab-classic/), a Python 3 fork of
Fabric 1.14. That keeps the classic `fabric.api` / `fabric.decorators` /
`fabric.contrib.files` imports and the `fab task:arg1,arg2` CLI, so existing
Fabric-1.x fabfiles run unchanged — while getting off the end-of-life
Python 2 / Debian buster base (which could no longer be rebuilt).

### What's inside

Base image: `python:3.12-slim-bookworm`. Pinned Python packages (see
`requirements.txt`):

| Package      | Version |
|--------------|---------|
| fab-classic  | 1.19.2  |
| paramiko-ng  | 2.9.0   |
| cryptography | 51.0.1  |
| bcrypt       | 5.1.0   |

System tools: `openssh-client` (ssh, ssh-agent), `gosu`, `curl`,
`ca-certificates`, `zip`, `unzip`, `git`.

### Usage

List the Fabric tasks in any project that has a `fabfile.py`:

```sh
docker run --rm -it -v "$PWD:/app" ghcr.io/clarity-tech/docker-fabric:py3 fab -l
```

Show the Fabric version:

```sh
docker run --rm -it -v "$PWD:/app" ghcr.io/clarity-tech/docker-fabric:py3 fab --version
```

As a shell alias:

```sh
alias fab='docker run --rm -it -v "$PWD:/app" ghcr.io/clarity-tech/docker-fabric:py3'
```

### Tags and pinning

The GitHub Actions workflow publishes:

| Tag                | When                         | Mutable?                    |
|--------------------|------------------------------|-----------------------------|
| `sha-<sha>`        | every build                  | no (immutable)              |
| `py3`              | push to `master`             | yes (tracks `master`)       |
| `X.Y.Z` / `X.Y`/`X`| git tag `vX.Y.Z`             | `X.Y.Z` no; `X`, `X.Y` move |
| `latest`           | git tag `vX.Y.Z` **only**    | yes (moves on release)      |
| `py2`              | legacy image, retagged once  | frozen; never republished   |

`latest` moves **only** on a release tag, not on every `master` push, so
consumers that reference a tag don't get swapped under them.

**Pin deployments.** For production, pin by **digest**
(`...@sha256:<digest>`) — a tag is a movable pointer. `py3` / `latest` are
conveniences for local and non-production use.

`py2` is the frozen end-of-life Python 2 image (`Fabric 1.15.0`,
`paramiko 2.12.0`, Debian buster), kept only so older pipelines can pin to a
readable, stable tag during migration. It is not built by this repo anymore.

### CI

A smoke step builds the image and runs `fab -l` against `test-fabfile/` before
anything is pushed, so an image that can't import the Fabric API is never
published.
