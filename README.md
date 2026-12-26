# FX Stack

A set of agent skills that together cover a full development workflow: question the plan, build it with sane defaults, keep the build green, test what matters, verify what your agents write, check it in a real browser, review it, audit its security and commit it.

Each skill is a plain folder with a `SKILL.md` ([Agent Skills](https://agentskills.io) format), so it works in **Claude Code**, **Codex**, **OpenCode** and any agent that reads skills. No account, no server, no app required: install them and ask your agent in plain words.

## Install

```bash
git clone https://github.com/fxlab-org/fx-stack.git
cd fx-stack
./install.sh                 # macOS / Linux
```

```powershell
git clone https://github.com/fxlab-org/fx-stack.git
cd fx-stack
.\install.ps1                # Windows
```

The installer copies every skill into:

| Agent | Folder |
| --- | --- |
| Claude Code | `~/.claude/skills` |
| Codex and other agents that read `~/.agents/skills` | `~/.agents/skills` |
| OpenCode | `~/.config/opencode/skills` |

Options:

- Only some skills: `./install.sh fxreview fxtest`.
- `--link` (`-Link` on Windows): symlink instead of copy, so editing this repo updates your agents at once.
- It never replaces a folder it didn't install; `--force` (`-Force`) does.
- Update: `git pull` and run the installer again. Remove: `--uninstall` (`-Uninstall`), which only deletes what it installed.
- Other folders: `FX_STACK_DESTS=/path/one:/path/two ./install.sh`.

To use a skill in a single repository instead, copy its folder into the repo's `.claude/skills/` (or `.agents/skills/`, `.opencode/skills/`).

## The skills

In workflow order:

| Skill | Use it to | Say something like |
| --- | --- | --- |
| [`fxquestionme`](skills/fxquestionme/) | Stress-test a plan or design: the agent asks one question at a time until nothing is left ambiguous | "question me about this plan" |
| [`fxstyle`](skills/fxstyle/) | Build a web app with a fixed blueprint: auth pages, profile, command palette, CRUD pages with search, filters and pagination | "build the users admin page" |
| [`fxdocker`](skills/fxdocker/) | Write a docker compose for local development (free port, latest image, no volumes) | "give me a docker compose for Postgres" |
| [`fxbuild`](skills/fxbuild/) | Run the build and fix its errors and lint errors until it passes | "check the build" |
| [`fxtest`](skills/fxtest/) | Write only the essential tests per feature and run just the affected ones while working, so the suite doesn't grow out of control | "add tests for this endpoint" |
| [`fxverify`](skills/fxverify/) | Verify agent-written code as it comes instead of reading it line by line: a frontier model writes the contract and the tests, an everyday model codes until they pass and can't touch them, and you get the short list of what a person must review. In a rewrite, it compares the old and new versions | "verify what the agent writes" |
| [`fxbrowser`](skills/fxbrowser/) | Test the feature in a real browser (Chrome DevTools MCP or Playwright) | "test it in the browser" |
| [`fxreview`](skills/fxreview/) | Review the current diff, branch or PR with a fixed checklist; a report by severity, no code changes | "review my changes" |
| [`fxsecurity`](skills/fxsecurity/) | Audit a whole project before making it public or deploying it; a report by severity, no code changes | "is it safe to publish this?" |
| [`fxcommit`](skills/fxcommit/) | Stage, bump the version, commit with a short message and push | "commit and push" |
| [`fxskill-creator`](skills/fxskill-creator/) | Create or improve your own skills: short, one task each, with explicit limits and versioned | "turn what I just showed you into a skill" |

Some skills are written in Spanish and others in English; agents follow both, and they answer in your language.

## Works with FX Planner, doesn't need it

FX Stack stands on its own. If you also use **FX Planner** (a project and task planner built to work with coding agents), its own skills teach your agent to take tasks, report progress and finish them, and FX Stack covers the rest of the work in between. Neither requires the other.

## Contributing

Issues and pull requests are welcome, including AI-assisted ones. Read [AGENTS.md](AGENTS.md) first: one task per skill, generic steps, a version bump on every change.

## License

[MIT](LICENSE) © FX Lab
