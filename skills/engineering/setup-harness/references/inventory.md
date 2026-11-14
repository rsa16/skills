# Repo Inventory

Read this when exploring an unfamiliar stack, or when the repo is large enough that guessing which of these exists would miss something. Record each area as it is, not as it should be.

- **Language and runtime**: source file extensions, `go.mod`, `Cargo.toml`, `pyproject.toml`, `package.json`, `Gemfile`, `pom.xml`, and any version pin such as `.nvmrc`, `.tool-versions`, `.python-version`, `rust-toolchain.toml`, or `global.json`.
- **Package manager and lockfile**: `package-lock.json`, `pnpm-lock.yaml`, `yarn.lock`, or `bun.lockb`; `uv.lock`, `poetry.lock`, `Pipfile.lock`, or pinned requirements; `go.sum`, `Cargo.lock`, `Gemfile.lock`. Record which one is authoritative and whether more than one is present.
- **Existing scripts and task runners**: `package.json` scripts, `Makefile`, `justfile`, `Taskfile`, `tox.ini`, `noxfile.py`, `gradlew`, and any `bin/` or `scripts/` entry points. These are the raw material for the one-command surfaces.
- **Existing checks**: formatter, linter, typechecker, and test runner, with their config files. Note the command that runs a single test file, not only the whole suite.
- **CI**: every workflow under `.github/workflows/`, plus `.gitlab-ci.yml`, `circle.yml`, `azure-pipelines.yml`, or another provider. Record triggers, runtime versions, OS, cache use, and what actually runs.
- **Hooks**: any existing hook manager configuration, `core.hooksPath`, and non-sample files under `.git/hooks/`.
- **Security**: existing secret scanning, dependency audit, dependency update automation, and whether the CI provider offers native scanning.
- **Docs and conventions**: `README.md`, `CONTRIBUTING.md`, `AGENTS.md`, `CLAUDE.md`, `docs/agents/`, and any recorded build or release steps.
- **Repo shape**: default branch, remotes, monorepo signals (workspaces, multiple lockfiles, `packages/*`), supported OS matrix, and whether the current checkout has unrelated uncommitted changes.

The report is a short table: area, what exists, and the gap against the contract. Include what is already healthy, because this skill fills gaps rather than rewriting a working harness.
