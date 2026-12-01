# Agent guidance

This is a personal dotfiles repository. Keep configuration simple and scripts readable so one person can maintain them.

## Keep changes small

- Prefer existing configuration options and direct code. Keep one-off logic local. Introduce abstractions or dependencies only when the current task needs them.
- Build for the environments this repository supports. Add portability, fallback behavior, and configurability only for a concrete requirement. Example: `dc55e50` removed a registry rollback journal and the Restore operations that used it.
- Keep tooling lightweight. Add automation or process only when requested or needed to solve a recurring problem.

## Documentation

- Keep READMEs short: purpose, setup entry point, essential cautions, and links. Put feature details and implementation notes in the relevant guide.
- Write instructions people can act on. Use short paragraphs, steps for procedures, and tables for shortcuts. Cut repetition, obvious explanations, and descriptions of unchanged behavior. Example: `108bcd2` cut repeated explanations from the Windows guides.
- Document each fact once. Update its owning guide and check links when moving content. Keep prerequisites and recovery instructions with the affected commands.
- Keep plans, questionnaires, progress reports, research reports, and session notes outside the repository. Example: `75c4142` deleted a 1,760-line optimization report. Delete completed plans. Keep current usage and maintenance guides.

## Validation

- Default to syntax checks, rendered diffs, and focused manual verification for dotfiles and scripts. Documentation-only edits need a diff review.
- Add a test only for a concrete regression that is difficult to check manually. Example: `aefbdbc` deleted 1,016 lines of setup tests. Keep machine interactions in tests mocked or isolated.

## Commit messages and PR titles

Use [Conventional Commits](https://www.conventionalcommits.org/en/v1.0.0/): `<type>[optional scope][!]: <description>`.

- Use `feat` for new behavior and `fix` for corrections. For other changes, use the matching type: `docs`, `refactor`, `perf`, `test`, `build`, `ci`, `style`, `chore`, or `revert`.
- Write a short, imperative description beginning with a lowercase word, without a trailing period. Add a scope only when it clarifies the affected area.
- Mark breaking changes with `!` and explain the required migration in a `BREAKING CHANGE:` footer.
- Example: `fix(bootstrap): correct package installation`.

## Branches and PR bodies

- Name new work branches `<type>/<short-kebab-case-description>`, where `<type>` is one of the commit types above. Example: `fix/launcher-shortcut`.
- Keep each PR focused on one coherent change. Its title follows the commit format above.
- Keep PR bodies proportional to the change: describe the result, report validation, and link relevant issues.
