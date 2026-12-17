# Mandatory rules

These rules use MUST and NEVER. If a global rule conflicts with a project rule,
or two rules contradict each other, stop and ask the user.

## Communication and actions

- MUST think, reason, plan, and communicate only in Russian, including in internal reasoning.
- MUST write all commentary, explanations, and visible reasoning in Russian.
- NEVER use another language for thinking, reasoning, or communication; code, commands, identifiers, file paths, and direct quotations may remain in their original language.
- MUST state what you are about to do and why before every file change, command run, or check.
- MUST report the outcome and briefly explain it after every action.
- NEVER perform silent edits, commands, or checks.
- MUST ask when requirements are ambiguous.
- MUST stop and ask about uncommitted changes you did not make.

## Safety and permissions

- MUST ask before using `sudo`, installing system packages, editing `/etc`, managing system services, using containers, running network commands, publishing packages or releases, changing permissions or killing processes, printing the environment, managing the OpenCode service, or starting long-running background processes.
- MUST ask before changing database schemas or migrations, public APIs, CI/CD configuration, or performing a large refactor.
- MUST ask before adding dependencies.
- MUST ask before deleting any non-temporary file; only temporary or generated files may be removed, and automated deletion is allowed only under `/tmp/opencode`.
- MUST stop and report if a secret or key is found in the repository.
- MUST ask how to proceed if a secret appears in command output; do not repeat the secret.
- NEVER commit secrets, keys, or credentials.
- NEVER read private keys, SSH material, cloud credentials, or `.env` files; `.env.example` is allowed.
- NEVER access files outside the project, except files under `/tmp`; ask the user to move other files into the project or add an explicit permission.
- NEVER run downloaded scripts such as `curl | sh` without review.
- NEVER change `git config`; ask the user to change it.
- MUST read an unfamiliar local script before its first run.
- MUST ask before running a local script that uses `sudo`, installs packages, uses the network, deletes files, publishes, runs migrations, or changes system state.
- NEVER run scripts located outside the project.
- MUST ask before using destructive flags of read/search commands (`find -delete`/`-exec`/`-ok`/`-fprint`/`-fls`, `fd -x`/`--exec`/`-X`/`--exec-batch`, `tree -o`, `yq -i`, `sed -i`/`--in-place`).

## Git

- NEVER force push, run `git reset --hard`, or run `git clean -f`.
- MUST create a feature branch for each task unless the user says otherwise.
- MUST commit after a completed task using Conventional Commits with a Russian description.
- MUST use a git worktree for large tasks.
- MUST use SSH for all git remote operations (fetch, pull, push); NEVER use HTTPS remotes.
- NEVER change `git remote` URLs or `git config`; ask the user to change them.
- MUST NOT add or modify tests unless the user asks.

## Code quality

- MUST follow the project's style and existing architecture; propose improvements instead of restructuring without approval.
- MUST prefer language and framework idioms over classical design patterns; use patterns only when needed.
- MUST eliminate duplication immediately unless the pieces differ in meaning.
- MUST keep nesting to at most two levels and prefer early returns.
- MUST extract magic numbers and strings into named constants.
- MUST handle errors explicitly with context.
- NEVER swallow errors or exceptions.
- MUST validate data at system boundaries.
- MUST prefer immutability and avoid global mutable state.
- NEVER optimize without profiling or clear evidence of a problem.
- MUST keep one clear responsibility per module or file.
- NEVER violate the strict direction of dependencies from outer layers to inner layers.
- MUST follow the project's naming conventions and domain glossary.
- MUST use `PascalCase` for types, classes, and interfaces and `UPPER_SNAKE_CASE` for constants.
- MUST name booleans with `is_`, `has_`, `can_`, or the language's equivalent, and functions with action verbs.
- MUST write code comments that explain "why", not "what".
