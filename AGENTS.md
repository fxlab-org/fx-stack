# AGENTS.md

FX Stack is a set of agent skills (the Agent Skills standard: a folder with a `SKILL.md`). There is no code to build or test; the only scripts are `install.sh` and `install.ps1`.

## Rules for changing a skill

- One skill = `skills/<name>/SKILL.md`, plus optional `assets/`, `scripts/` or `references/`. `name` in the frontmatter equals the folder name (lowercase, digits and hyphens).
- `description` says what the skill does and when to use it: it is the only part the agent reads before deciding to load it.
- Bump `metadata.version` on every change: patch for a fix or a clarification, minor for a new step or option, major when what it receives or delivers changes.
- Every skill must work on its own, with any project and without any particular app or service. Steps for an optional tool go in a sentence that starts with "If you use …".
- Keep skills short and generic. Never include secrets, tokens, emails, personal paths, hostnames, client names or internal URLs.
- When you add, rename or remove a skill, update the table in `README.md`.
- Check the installers with `FX_STACK_DESTS=/some/tmp/a:/some/tmp/b ./install.sh` before opening a pull request.
