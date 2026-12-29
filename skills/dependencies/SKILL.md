---
name: dependencies
description: Adding or updating dependencies and editing CI. The 14-day cooldown, choosing versions, the Python version policy, and GitHub Actions. Consult before uv add, any lockfile update, or any change under .github/workflows.
---

# Dependencies

Adopt a dependency version only once it is at least 14 days old. This covers Python packages, GitHub Actions, and Docker images. The commit check enforces it for Python packages and GitHub Actions. Never work around it: skipping the cooldown exposes the project to supply-chain attacks.

## Choosing a version

Pick the newest version that is past the cooldown. Always look up the release date; never rely on memory.

    johns-way-release-date pypi <name> <version>
    johns-way-release-date action <owner/repo> <ref>

If the command is not on `PATH`, run `../../bin/johns-way-release-date` relative to this skill's directory.

The first command prints a package version's release time (candidate versions are on PyPI's release history page). The second prints the commit date that a GitHub Action ref points to — use that date, because maintainers move tags such as `v5` to newer commits.

## Python

Use the latest stable Python release that is past the cooldown. Do not stay on an older version just because it is already installed. CI runs the same Python version as `pyproject.toml`; update both in the same commit.

## GitHub Actions

When editing a workflow, update every Action in it to the newest version past the cooldown, looking up each version's release date.

## Tooling

Use `uv add`, `uv lock`, `uv sync`, and `uv tree`. Never use `pip`, and never invoke a virtual environment binary directly.

Fix lint failures reported by the tool. Never silence a rule or exclude a file just to make lint pass.
