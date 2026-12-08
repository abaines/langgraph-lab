# Instructions for coding agents

These apply to any coding agent working in this repo.
A human reviews every change in a pull request before it reaches `main`.

## Git and pull requests

- Work on a branch, never on `main`.
  A ruleset on `main` rejects direct pushes anyway.
- Commit and push your branch, then open a pull request with `gh pr create`.
  The pull request is where a human reviews your work,
  so you don't need to ask before committing or pushing your own branch.
- Never merge or approve a pull request: that's the human's decision.

## The dev container

- Don't change anything under `.devcontainer/` unless you're asked to.
