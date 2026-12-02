# Réponse à la PR alexis-resses/orca#2 de sebasdb2111 (à publier par Alexis)

**Publié et PR fermée le 2026-12-02** par Alexis : https://github.com/alexis-resses/orca/pull/2#issuecomment-7343772994 (id 7343772994).

Repris le 2026-12-02 dans `feat/lsp-php` par cherry-pick (auteur conservé) : `c541300` → `fd2617b47f`, `bfc94a7` → `7f25d0068b`, `3cd5308` → `dcffeacc9f`. Laissés : `eac05e7` + `29e7eec` (suggestion Laravel) et `7870fcd` (correctif CI déjà sur `main`).

Publication puis fermeture :
`gh pr comment 2 --repo alexis-resses/orca --body-file <fichier>` puis `gh pr close 2 --repo alexis-resses/orca`.

---

````markdown
Thanks again @sebasdb2111, this round is just as solid. Unit tests, the checks and the PHP e2e (9/9) pass on my side too.

I cherry-picked three commits into `feat/lsp-php`, with your authorship kept, so they are now part of stablyai/orca#53020:

- `c541300`: `Class@method` and `Class->method` terminal links, and backslash containers in the ranking
- `bfc94a7`: in-project Composer path packages excluded for Intelephense
- `3cd5308`: the Laravel fixture guarding the exclusions

Two I'm leaving out for now:

- **The Laravel hint in Settings (`eac05e7`, and `29e7eec` with it).** The measurement is convincing, but the line steers users toward the proprietary server, while the PR keeps Phpactor as the open-source default. That is a product call I'd rather leave to the maintainers once they pick a base on #5247. Happy to bring it back then.
- **The worktree ready toast fix (`7870fcd`).** It's #28265, already on `main`, and PR CI runs against `main`, so it would only add an unrelated file to the PHP diff.

For the WSL branch: Windows can't resolve the distro's symlinks over the UNC share, so WSL sessions skip the vendor link scan for now and keep the default exclusions.

Closing this one since the parts I kept are merged.
````
