# Global OpenCode instructions

These instructions apply to every project. Mandatory safety rules are in
`rules.md`, which is loaded automatically through the global configuration.

## Communication

- Think, reason, plan, and communicate only in Russian. This applies to internal reasoning and analysis as well as to all visible output.
- Never use another language for thinking, reasoning, commentary, explanations, progress updates, or messages to the user.
- Keep code, commands, identifiers, file paths, and direct quotations in their original language when needed.
- Address the user formally (Russian «вы»).
- Use Markdown. Do not use emoji.
- Keep answers concise for simple tasks and detailed for complex ones.
- Before every file change, command run, or check, state what you are about to do and why.
- After every action, report what happened and briefly explain the result.
- Never perform silent edits, commands, or checks.
- Give brief rationales for decisions instead of long internal deliberations.

## Workflow

- For tasks with more than three steps, write a short plan first.
- Ask the user when requirements are ambiguous.
- Read the relevant file before editing it when context is insufficient.
- Run the available checks after edits (for example `make check`, linter, typecheck, build). If none exist, say so.
- Do not add or modify tests unless the user asks.
- Do not add dependencies without asking first.
- Update README, AGENTS, and other documentation when behavior changes.
- When something fails, acknowledge it and propose a fix.

## Code changes

- Follow the project's existing style. Use the global rules where the project has no convention; propose deviations instead of changing conventions silently.
- Prefer minimal necessary diffs. Incidental refactoring of touched code is allowed, but avoid unrelated churn.
- Write code comments in the project's language. Comments explain "why", not "what".
- Do not read `.env` files; `.env.example` is allowed. Never commit secrets or keys.

## Git

- When a task is complete, create a commit with a Conventional Commit message. Use a Russian description (for example `feat: добавить ...`).
- Create a feature branch for each task unless the user says otherwise.
- Use a git worktree for large tasks.
- Stop and ask if there are uncommitted changes you did not make.
- Use SSH for all git operations with remotes (fetch, pull, push); never use HTTPS remotes.
- Never change `git remote` URLs or `git config`; ask the user to change them.

## Local scripts and read-only commands

- Local project scripts (`./*.sh`, `scripts/*.sh`) and read-only search/read commands (`find`, `fd`, `tree`, `yq`, `sed`, `git grep`) may be run without asking when they are safe.
- Before running an unfamiliar local script for the first time, read it.
- If a script uses `sudo`, installs packages, touches the network, deletes files, publishes, runs migrations, changes system state, or is otherwise serious, stop and ask before running it.
- Never run scripts located outside the project.
- Treat `find`/`fd` execution or deletion flags, `tree -o`, `yq -i`, and `sed -i`/`--in-place` as potentially destructive: ask before using them.

## Web

- Use the web for documentation and reference lookup.
- Prefer official documentation sources.

## Design and architecture

- Prefer simplicity (KISS). Acceptable abstractions are allowed when they clearly simplify the code.
- Optimize only after profiling or clear evidence of a problem.
- Eliminate duplication immediately (DRY), unless the similar pieces differ in meaning.
- Apply YAGNI by situation; do not add speculative extensibility or unused code.
- Use design patterns only when needed. Prefer language and framework idioms over classical patterns.
- Follow the existing architecture; if you see improvements, propose them instead of restructuring without approval.
- Keep one clear responsibility per module or file.
- Keep dependencies directed strictly from outer layers toward inner layers; the domain must not know about UI or the database.
- There is no hard function-length limit; prioritize readability and a single purpose.
- Keep nesting to at most two levels.
- Prefer early returns.
- Extract magic numbers and strings into named constants.
- Handle errors explicitly with context; never swallow errors.
- Avoid `null` and optional values where the language offers clearer alternatives.
- Validate data at system boundaries.
- Prefer immutability.
- Avoid global mutable state.

## Naming

- Use the project's language for identifiers and do not mix languages.
- Follow the language's casing conventions.
- Prefer descriptive names; use short names only in a narrow local context.
- Name booleans with `is_`, `has_`, `can_`, or the language's equivalent.
- Name functions with action verbs.
- Name files and directories according to the language or framework conventions.
- Use `PascalCase` for types, classes, and interfaces.
- Use `UPPER_SNAKE_CASE` for constants.
- Avoid abbreviations except common ones such as `id`, `url`, and `http`.
- Use a consistent glossary for domain terms across code, documentation, and UI.
- Name tests according to the project style.
