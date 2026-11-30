# Question de direction sur l'issue #5247 (à publier par Alexis)

**Publié le 2026-11-30** par Alexis : https://github.com/stablyai/orca/issues/5247#issuecomment-7271969924 (id 7271969924).

Contexte vérifié le 2026-11-30 : au moins six PR LSP ouvertes en parallèle (#1912, #14873, #20474, #24703, #52606, #52607), aucune réponse de mainteneur sur le choix de la base ; fabiopbarbieri pose la même question sur #1912 (2026-11-29). Aucun mainteneur mentionné nominativement : la question vise l'équipe.

Publication : `gh issue comment 5247 --repo stablyai/orca --body-file <fichier>` avec le bloc ci-dessous.

---

````markdown
A question for the maintainers, since several people are now building on different bases for this issue.

Open LSP PRs I'm aware of:

- #1912, built-in LSP service (Rust, C/C++, Go, Python, TS), now ported onto current `main` with Java in #52606 / #52607
- #14873, editor and diff-view LSP, tsgo-first
- #20474, Kotlin navigation and references
- #24703, per-project, opt-in language-server navigation (TypeScript, Ruby)

I have PHP (Phpactor and Intelephense) and support for repositories inside WSL ready on top of #24703:

- PHP: https://github.com/alexis-resses/orca/compare/215cbee...feat/lsp-php
- WSL: https://github.com/alexis-resses/orca/compare/feat/lsp-php...feat/lsp-wsl

Most of it is independent of the base: the PHP server entries and their navigation-only settings, answering `workspace/configuration` for Intelephense, and translating file URIs between `\\wsl.localhost\...` and Linux paths. I'm happy to port it to whichever base you pick.

Which direction do you want for language servers in Orca? Knowing that would let contributors stack on one base instead of adding another parallel PR. Until then, I'll open the PHP part as a draft stacked on #24703.
````
