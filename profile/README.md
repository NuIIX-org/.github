# NuIIX.org

> Engineering templates, CI/CD standards, security baselines, and reusable GitHub Actions workflows maintained by [@NuIIX](https://github.com/NuIIX).

---

## Stack Templates (Layer 1)

| Template | Primary Stack | Quality Gates & Tooling |
| :--- | :--- | :--- |
| [template-python-ml](https://github.com/NuIIX-org/template-python-ml) | Python 3.12+ (ML / Data / FastAPI) | `uv`, `ruff`, `mypy --strict`, `pytest` (>= 85% coverage), `bandit`, `gitleaks`, `CodeQL`, non-root Docker / GHCR, DevContainer |
| [template-flutter-app](https://github.com/NuIIX-org/template-flutter-app) | Flutter & Dart (Clean Architecture) | `dart format`, `flutter analyze`, `flutter test`, Material 3 design tokens, `release-please`, `gitleaks`, `CodeQL` |
| [template-cpp-systems](https://github.com/NuIIX-org/template-cpp-systems) | Modern C++20 Systems | `CMake`, `Ninja`, `GoogleTest`, `.clang-format`, `.clang-tidy`, `-Wall -Wextra -Wpedantic -Werror`, `CodeQL`, DevContainer |
| [template-base-research](https://github.com/NuIIX-org/template-base-research) | R&D, Parsers, Scripts & Prototypes | `AGENTS.md`, `docs/DESIGN.md`, ADR scaffolding, JSON/YAML validation, `gitleaks`, `CodeQL` |

---

## Organization Architecture (Layers 0–3)

| Layer | Location | Purpose |
| :--- | :--- | :--- |
| **Layer 0** | [NuIIX-org/.github](https://github.com/NuIIX-org/.github) | Org-wide [SECURITY.md](https://github.com/NuIIX-org/.github/blob/main/SECURITY.md), [CONTRIBUTING.md](https://github.com/NuIIX-org/.github/blob/main/CONTRIBUTING.md), [CODE_OF_CONDUCT.md](https://github.com/NuIIX-org/.github/blob/main/CODE_OF_CONDUCT.md), Issue forms, PR template, and canonical [standards/](https://github.com/NuIIX-org/.github/tree/main/standards) |
| **Layer 1** | `NuIIX-org/template-*` | Production-ready stack templates inheriting all universal engineering and security invariants |
| **Layer 2** | [.github/labels.yml](https://github.com/NuIIX-org/.github/blob/main/.github/labels.yml) & [.github/workflows/](https://github.com/NuIIX-org/.github/tree/main/.github/workflows) | Canonical 29-label taxonomy and reusable workflows (`pr_compliance.yml`, `milestone_closer.yml`, `sync_labels.yml`, `route_runner.yml`) |
| **Layer 3** | [scripts/new-repo.ps1](https://github.com/NuIIX-org/.github/blob/main/scripts/new-repo.ps1) & [runner/](https://github.com/NuIIX-org/.github/tree/main/runner) | Automated repository provisioning (rulesets, environments, autolinks, milestones, labels) and ephemeral Docker + DinD (+ GPU) self-hosted runner |

---

## Engineering Standards & Invariants

1. **Trunk-Based Development & Linear History:**
   - Protected `main` branch (`Protect main` ruleset enforcing signed commits, linear history, and status checks).
   - Short-lived task branches (`<type>/issue-<N>-<slug>` or `<type>/<slug>`), **Conventional Commits**, `Squash and merge` only, and `1 Issue = 1 Branch = 1 PR`.
2. **Architecture & AI Coding Invariants:**
   - Every repository ships [`AGENTS.md`](https://github.com/NuIIX-org/.github/blob/main/standards/AGENTS.md) and [`copilot-instructions.md`](https://github.com/NuIIX-org/.github/blob/main/standards/copilot-instructions.md) enforcing clean separation of concerns, strict typing, formatting/linting gates, and ADRs (`docs/adr/NNNN-title.md`).
3. **BYOK & Dynamic Provider Model Sync (Mandatory):**
   - Whenever a project uses **BYOK (Bring Your Own Key)** or integrates external AI/LLM/API providers, the application/device must query every integrated provider's live model-listing endpoint during pre-load/startup (and on key/provider changes) to actualize available models dynamically and expose the **full, unfiltered model catalog** per provider for user selection.
4. **Security & Secret Hygiene:**
   - Zero secrets in Git (`gitleaks`, GitHub Secret Scanning + Push Protection, Dependabot alerts & security updates, `CodeQL`, and minimal workflow `permissions:`).

---

## Quick Start: Provision a New Repository

```powershell
$env:GH_TOKEN = "<your-github-pat>"
.\scripts\new-repo.ps1 -Name "my-service" -Template "template-python-ml" -Visibility "private"
```

For security reports, see [SECURITY.md](https://github.com/NuIIX-org/.github/blob/main/SECURITY.md) or contact [maksimabramov858@gmail.com](mailto:maksimabramov858@gmail.com).
