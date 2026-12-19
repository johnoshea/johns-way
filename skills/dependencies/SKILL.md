---
name: dependencies
description: Adding or updating dependencies and editing CI. The 14-day cooldown, choosing versions, the Python version policy, and GitHub Actions. Consult before uv add, any lockfile update, or any change under .github/workflows.
---

# Dependencies

A dependency version is adopted only when it is at least 14 days old. This covers Python packages, GitHub Actions, and Docker images. The commit check enforces it for packages and Actions. Never work around it. A version that skips the cooldown exposes the project to supply-chain attacks.

## Choosing a version

Take the newest version that is past the cooldown. Look the release date up. Never answer from memory.

    johns-way-release-date pypi <name> <version>
    johns-way-release-date action <owner/repo> <ref>

If the command is not on PATH, use `../../bin/johns-way-release-date` relative to this skill's directory.

The first prints the release time of a package version. The candidate versions are on PyPI's release history page. The second prints the date of the commit that an Action's ref points at. Use that date, because maintainers move tags such as `v5` to newer commits.

## Python

Use the latest stable Python release that is past the cooldown. Do not stay on an older one because it is installed. CI runs the same Python version as `pyproject.toml`. Change both in the same commit.

## GitHub Actions

When touching a workflow, update every Action in it to its newest version that is past the cooldown. Look each version up.

## Tooling

`uv add`, `uv lock`, `uv sync`, and `uv tree`. Never pip. Never a direct venv binary.

Fix lint failures the tool reports. Never ignore a rule or exclude a file to make it pass.
