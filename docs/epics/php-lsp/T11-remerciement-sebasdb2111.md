# Remerciement à sebasdb2111 (à publier par Alexis)

**Publié le 2026-12-01** par Alexis : https://github.com/stablyai/orca/pull/53020#issuecomment-7305724572 (id 7305724572).

Réponse à son commentaire sur #53020 (7285843674, 2026-11-30) et à sa PR alexis-resses/orca#1, fusionnée le 2026-12-01 dans `feat/lsp-php` avec un commit en plus (`f46ce739ad`, regroupement des définitions limité à PHP).

Publication : `gh pr comment 53020 --repo stablyai/orca --body-file <fichier>` avec le bloc ci-dessous.

---

````markdown
Thanks a lot @sebasdb2111, both for testing this on a real Laravel app and for the follow-ups. I merged alexis-resses/orca#1 into this branch as is, so all 8 commits are part of this PR now. Your typed request params also clear the lint failure inherited from #24703.

One change on top (f46ce739ad): the same-file definition collapse now applies to PHP only. In the shared provider it also turned TypeScript overloads declared in one file into a direct jump, where the peek list is the expected result. PHP keeps your behaviour, and a unit test covers both cases.

I also carried everything over to the WSL branch, where the probe inside the distro keeps its own path for now.

The Laravel roadmap (`view()`, `config()`, `route()`, `__()`, Blade, ide-helper) sounds great as follow-ups once the base for language servers is settled (see my question on #5247).
````
