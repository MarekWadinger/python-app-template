# Changelog

This changelog is maintained automatically by [commitizen](https://commitizen-tools.github.io/commitizen/) on version bumps.

## v0.8.0 (2026-12-10)

### Feat

- release with a deploy key behind a main ruleset

## v0.7.3 (2026-12-10)

### Fix

- reject Python versions below the template floor in init

## v0.7.2 (2026-12-07)

### Fix

- **deps**: bump filelock and virtualenv for pip-audit advisories

## v0.7.1 (2026-11-19)

### Fix

- **coverage**: exclude only typing.Protocol classes (#36)

## v0.7.0 (2026-11-18)

### Feat

- let init defer to a global Python standard

### Fix

- install every dependency group by default
- let init defer to each global rule file separately
- point the project URLs at the real repo

### Refactor

- print the greeting with a named T201 exception

## v0.6.0 (2026-10-20)

### Feat

- add a worktree target for parallel sessions (#23)

## v0.5.0 (2026-10-20)

### Feat

- **validation**: validate public functions with pydantic, enforced by a contract test (#22)

## v0.4.5 (2026-10-20)

### Fix

- **ci**: stop Dependabot downgrading shellcheck-py (#21)

## v0.4.4 (2026-10-20)

### Fix

- **security**: make bandit read its config from pyproject.toml (#20)

## v0.4.3 (2026-10-20)

### Fix

- **ci**: run the 3.13 test leg on Python 3.13 (#19)

## v0.4.2 (2026-10-20)

### Fix

- **pre-commit**: run file-hygiene hooks on the pre-commit stage only (#16)

## v0.4.1 (2026-10-20)

### Fix

- **ci**: update stale pins and add Dependabot to keep them current (#17)

## v0.4.0 (2026-10-02)

### Feat

- **pre-commit**: add doc-checks hooks for markdown drift

## v0.3.0 (2026-06-12)

### Feat

- **init**: prompt for Codecov setup with option to skip (#13)

## v0.2.6 (2026-06-12)

### Refactor

- **ci**: invoke just recipes instead of raw uv commands (#12)

## v0.2.5 (2026-06-12)

### Fix

- **justfile**: regenerate lockfile and squeeze README blanks in init (#11)

## v0.2.4 (2026-06-12)

### Fix

- **pre-commit**: stop passing filenames to the ty pre-push hook (#10)

## v0.2.3 (2026-06-12)

### Fix

- replace safety with pip-audit and upgrade vulnerable lockfile pins (#9)

## v0.2.2 (2026-06-12)

### Fix

- make just init reset version/changelog and repair PyPI publish trigger (#8)

## v0.2.1 (2026-06-12)

### Fix

- pass uv dependency groups to tool invocations in justfile and Makefile (#7)

## v0.2.0 (2026-06-12)

### Feat

- add Makefile with auto-documented targets (#4)
- **justfile**: split lint/typecheck, add bump, changelog, clean recipes (#2)
- configure commitizen, ruff, and build system in pyproject (#5)
- commit initialization of project
- initial project structure with essentials

### Fix

- **tests**: update module name in test file to match application name
- **justfile**: wrong access to variables

### Refactor

- validate name and github user not empty
- update project template to python_app_template
