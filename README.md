# NuIIX Organization & Profile Defaults (`.github`)

This repository serves as the **Layer 0** global configuration and **Layer 2** reusable workflow hub for all repositories owned by **`@NuIIX`**.

---

## Architecture Overview

| Layer | Repository / Location | Purpose |
| :--- | :--- | :--- |
| **Layer 0** | `NuIIX-org/.github` (root & `.github/`) | Default `SECURITY.md`, `CONTRIBUTING.md`, `CODE_OF_CONDUCT.md`, Issue forms, PR template |
| **Layer 1** | [`NuIIX-org/template-python-ml`](https://github.com/NuIIX-org/template-python-ml) | Python ML / Data Science / FastAPI template (`uv`, `ruff`, `mypy --strict`, `pytest`, `gitleaks`) |
| **Layer 1** | [`NuIIX-org/template-flutter-app`](https://github.com/NuIIX-org/template-flutter-app) | Flutter / Dart Clean Architecture template (`flutter analyze`, `dart format`, `release-please`) |
| **Layer 1** | [`NuIIX-org/template-cpp-systems`](https://github.com/NuIIX-org/template-cpp-systems) | C++20/23 CMake + Ninja + GoogleTest + `.clang-format` / `.clang-tidy` template |
| **Layer 1** | [`NuIIX-org/template-rust-flutter`](https://github.com/NuIIX-org/template-rust-flutter) | Rust Core (`core_domain`, C-ABI `core_ffi`, WASM `core_wasm`) + Flutter UI (Android, iOS, Web, Desktop) |
| **Layer 1** | [`NuIIX-org/template-base-research`](https://github.com/NuIIX-org/template-base-research) | Lightweight R&D, scripts, parsers, and documentation template |
| **Layer 2** | `.github/labels.yml` & `.github/workflows/` | Canonical 29-label taxonomy and reusable workflows (`pr_compliance.yml`, `milestone_closer.yml`, `sync_labels.yml`, `route_runner.yml`) |
| **Layer 3** | `scripts/new-repo.ps1`, `bootstrap.yml`, `runner/` | Automated repo creation, label/milestone initialization, merge rules, `main` protection, and ephemeral Docker Self-Hosted Runner |

---

## Reusable Workflows

Call from any `NuIIX-org` repository:

```yaml
# .github/workflows/pr_compliance.yml
uses: NuIIX-org/.github/.github/workflows/pr_compliance.yml@main
```

```yaml
# .github/workflows/milestone_closer.yml
uses: NuIIX-org/.github/.github/workflows/milestone_closer.yml@main
```

```yaml
# .github/workflows/sync_labels.yml
uses: NuIIX-org/.github/.github/workflows/sync_labels.yml@main
```

```yaml
# Smart routing: self-hosted when private, NuIIX author, non-fork & online; else ubuntu-latest
route-runner:
  uses: NuIIX-org/.github/.github/workflows/route_runner.yml@main
  secrets:
    RUNNER_READ_TOKEN: ${{ secrets.RUNNER_READ_TOKEN || secrets.REPO_ADMIN_TOKEN }}
```

See [runner/README.md](runner/README.md) for the ephemeral Docker + `dind` (+ GPU) runner setup.

---

## Quick Start: Create a New Repository (Windows PowerShell)

```powershell
$env:GH_TOKEN = "<your-github-pat>"
.\scripts\new-repo.ps1 -Name "my-service" -Template "template-python-ml" -Visibility "private"
```
