# Ephemeral Self-Hosted Runner (`runner/`)

Isolated, single-job (`--ephemeral`) Docker + Docker-in-Docker (`dind`) GitHub Actions runner designed to pair with `.github/workflows/route_runner.yml`.

---

## Architecture & 3-Layer Security

1. **Ephemeral Isolation (`--ephemeral` + `docker:dind`):**
   - Each container instance handles **exactly 1 job**, then exits so Docker recreates a clean container (`_work` is discarded; only `/opt/hostedtoolcache`, `uv`, and `pip` caches persist in named volumes).
   - Docker builds inside CI jobs talk to an isolated `dind` TLS sidecar (`tcp://docker:2376`), never mounting the host `/var/run/docker.sock`.
2. **Platform Enforcement (`NuIIX-org` Runner Group):**
   - `NuIIX-org` Runner Group `Default` has `allows_public_repositories: false`. Switching a repo from **Private -> Public** physically blocks fork PRs from reaching self-hosted runners even if a fork modifies workflow YAML.
3. **Smart Routing (`route_runner.yml`):**
   - Routes heavy jobs to `self-hosted` **only when** `repository.private == true`, `fork == false`, `actor`/`author` is in `allowed_actors` (`NuIIX`), and an online runner with matching labels exists.
   - Falls back cleanly to `["ubuntu-latest"]` when offline, on external PRs, or after making the repository public.

---

## Quick Start (Windows / Linux)

> **Prerequisite:** Start Docker Desktop (with WSL2 / NVIDIA Container Toolkit if using `-Gpu`).

```powershell
# 1. Organization-wide ephemeral runner for all NuIIX-org private repos
.\manage-runner.ps1 -Action start -Scope org -Target NuIIX-org

# 2. Or GPU-enabled runner (adds label "gpu" for ML workloads)
.\manage-runner.ps1 -Action start -Scope org -Target NuIIX-org -Gpu

# 3. Or personal private repo (e.g. NuIIX/T-QuantTFT; personal accounts have no org runner groups)
.\manage-runner.ps1 -Action start -Scope repo -Target NuIIX/T-QuantTFT -Gpu
```

---

## Recommended Least-Privilege Tokens

1. **`RUNNER_READ_TOKEN` (used by `route_runner.yml` inside Actions):**
   - Fine-Grained PAT with **Read-only** `Organization -> Self-hosted runners` (for `NuIIX-org` org secret) or `Repository -> Administration: Read` (for personal repos like `NuIIX/T-QuantTFT`).
2. **`RUNNER_PAT` (used locally in `.env` by `manage-runner.ps1` / `entrypoint.sh`):**
   - Fine-Grained PAT with `Organization -> Self-hosted runners: Read & write` (or `Repository -> Administration: Read & write` for personal repo runners) to request short-lived 1-hour registration tokens at container boot.
