# T10b — Plan de test Windows natif (PR 1, #53020)

> **Statut (2026-12-03)** : facultatif, non lancé. Décision d'Alexis : la PR 1 indique « Not tested on native Windows » au lieu de promettre le test. Le plan reste prêt, et son installation sert aussi au test Windows → WSL (PR 2), qui lui reste nécessaire.

But : vérifier sur Windows, avec Orca Dev lancé **côté Windows**, que la navigation PHP marche sur un projet du disque Windows (`C:\...`), et que rien ne régresse pour TypeScript et Ruby. Débloque la case « manually tested » Windows et la sortie de draft de #53020.

Hors périmètre : les projets WSL (`\\wsl.localhost\...`), testés en T09b avec le même Orca Dev Windows (à enchaîner après ce plan).

Durée estimée : 1 h la première fois (installation comprise), 20 min ensuite.

## 0. Ce qu'il faut savoir avant

| Point | Détail |
|---|---|
| Orca habituel | Pas touché : Orca Dev a ses propres réglages (`orca-dev`). Les deux peuvent tourner en même temps. |
| PHP sous Windows | **Non installé** (règle Docker). On teste donc avec **Intelephense** (Node seul) ; Phpactor n'est testé que pour ses messages d'interface. |
| Code | Clone Windows en lecture seule, sur `feat/lsp-php` (le code de la PR 1). Aucun commit depuis Windows. |
| Shell | Toutes les commandes : **PowerShell** (pas en administrateur, sauf mention). |

## 1. Installation (une fois, relançable)

### 1.1 Outils

```powershell
# Node 24 (même majeure que le repo ; WSL a 24.21.0)
if (-not (Get-Command node -ErrorAction SilentlyContinue)) { winget install OpenJS.NodeJS --version 24.21.0 }
node -v                     # attendu : v24.x

# pnpm (version fixée par package.json via corepack)
corepack enable
# bun (exigé par les tests) et Intelephense (serveur PHP sans PHP)
npm install -g bun@1.4.2 intelephense
intelephense --help | Select-Object -First 1   # présent ; pas de --version (cf. PR)

# Git for Windows (fournit aussi Git Bash pour le test 7)
git --version
```

Si `pnpm install` échoue plus bas sur `node-pty` / `electron-rebuild` (« MSBuild », « Visual Studio ») : installer les outils C++ **en administrateur**, puis relancer `pnpm install` :

```powershell
winget install Microsoft.VisualStudio.2022.BuildTools --override "--quiet --wait --add Microsoft.VisualStudio.Workload.VCTools --includeRecommended"
```

### 1.2 Clone du fork

```powershell
New-Item -ItemType Directory -Force C:\dev | Out-Null
if (-not (Test-Path C:\dev\orca-fork\.git)) {
  git clone -c core.autocrlf=input -b feat/lsp-php https://github.com/alexis-resses/orca.git C:\dev\orca-fork
} else {
  git -C C:\dev\orca-fork fetch origin feat/lsp-php
  git -C C:\dev\orca-fork checkout feat/lsp-php
  git -C C:\dev\orca-fork reset --hard origin/feat/lsp-php
}
git -C C:\dev\orca-fork log --oneline -1    # attendu : le dernier commit de feat/lsp-php (dcffeacc9f ou plus récent)
cd C:\dev\orca-fork
pnpm install
```

### 1.3 Projets de test (copiés hors du clone, chacun en dépôt git)

```powershell
$fixtures = 'C:\dev\orca-fork\src\main\lsp\__fixtures__'
foreach ($name in 'php-project','php-legacy-project','php-laravel-project') {
  $target = "C:\dev\lsp-tests\$name"
  if (-not (Test-Path $target)) {
    Copy-Item -Recurse "$fixtures\$name" $target
    git -C $target init -q -b main
    git -C $target add .
    git -C $target -c user.email=t@t -c user.name=t commit -q -m fixture
  }
}
# Variante chemin avec espace et accent (test 9)
if (-not (Test-Path 'C:\dev\lsp-tests\projet PHP été')) {
  Copy-Item -Recurse "$fixtures\php-project" 'C:\dev\lsp-tests\projet PHP été'
  git -C 'C:\dev\lsp-tests\projet PHP été' init -q -b main
  git -C 'C:\dev\lsp-tests\projet PHP été' add .
  git -C 'C:\dev\lsp-tests\projet PHP été' -c user.email=t@t -c user.name=t commit -q -m fixture
}
```

Un petit projet TypeScript Windows natif sert au test 10 (n'importe quel repo TS existant sur `C:\`, ou `C:\dev\orca-fork` lui-même).

### 1.4 Lancer Orca Dev

```powershell
cd C:\dev\orca-fork
pnpm dev
```

Fenêtre « Orca Dev ». Dans **Settings → General**, laisser le shell par défaut sur **PowerShell** (tests 1 à 6 et 8 à 11).

## 2. Tests

Pour chaque test : noter ✅ / ❌ et, si ❌, une capture + la ligne exacte. Ouvrir chaque projet par **Add project → dossier**.

### Test 1 — Réglages, Intelephense (`php-project`)

1. Settings → projet `php-project` → section Language Servers.
2. Attendu : lignes **TypeScript / JavaScript**, **Ruby**, **PHP**.
3. PHP → **Intelephense**. Attendu : badge **Installed** (sans numéro de version), bouton **Update**, champ Custom command `intelephense --stdio`.
4. Cliquer **Update** : un terminal PowerShell s'ouvre avec `npm update -g intelephense`, qui se termine sans erreur ; le badge reste Installed.

### Test 2 — Navigation (`php-project`, Intelephense)

Ouvrir `src/app.php`. Laisser 5 s d'indexation au premier usage.

| # | Geste | Attendu |
|---|---|---|
| 2a | F12 sur `Greeter` dans `new Greeter()` | Ouvre `src\Greeter.php`, ligne 7 (`final class Greeter`) |
| 2b | F12 sur `greet` dans `$greeter->greet('Orca')` | `Greeter.php`, ligne 15 |
| 2c | F12 sur `Mailer` dans `new Mailer($greeter)` | `src\Service\Mailer.php` ligne 9, **directement**, sans liste de 2 choix (classe + constructeur) |
| 2d | Ctrl+clic sur `greet` (mêmes lignes) | Même résultat que F12 |
| 2e | Shift+F12 sur `greet` | Panneau « References (3) » : `app.php`, `Greeter.php`, `Mailer.php` |
| 2f | Survol de `greet` | Bulle `App\Greeter::greet`, « Builds the greeting shown to a user. », `@param`, `@return` |
| 2g | F12 sur `Greeter` | **Pas** de résultat dans `var\cache\dev\Greeter.php` (copie leurre exclue) |
| 2h | Chemin de l'onglet ouvert | Chemin Windows `C:\dev\lsp-tests\php-project\src\...`, pas `/c/...` ni `file:///` |

### Test 3 — Un seul onglet par fichier

1. Ouvrir `src\Greeter.php` depuis l'explorateur de fichiers d'Orca.
2. Revenir sur `app.php`, F12 sur `new Greeter`.
3. Attendu : Orca bascule sur **l'onglet déjà ouvert**, pas un second onglet `Greeter.php` (bug de casse / séparateurs signalé par un autre contributeur sur Windows).

### Test 4 — PHP sans Composer (`php-legacy-project`, Intelephense)

Activer Intelephense sur ce projet, ouvrir `index.php`.

| # | Geste | Attendu |
|---|---|---|
| 4a | F12 sur `format_amount` | `lib\functions.php`, ligne 11 |
| 4b | F12 sur `Invoice` dans `new Invoice` | `classes\Invoice.php`, ligne 5 |
| 4c | F12 sur `TAX_RATE` | `lib\functions.php`, ligne 3 |
| 4d | F12 sur `name` dans `->undocumentedCustomer()->name` | `classes\Customer.php`, ligne 5 |

### Test 5 — Laravel (`php-laravel-project`, Intelephense)

Ouvrir `app\Http\Controllers\OrderController.php`.

| # | Geste | Attendu |
|---|---|---|
| 5a | F12 sur `OrderTotals` dans `new OrderTotals` | `app\Services\OrderTotals.php` **seul** (pas la copie de `storage\framework\views`) |
| 5b | F12 sur `Controller` dans `extends Controller` | `app\Http\Controllers\Controller.php` **seul** (pas `bootstrap\cache`) |

### Test 6 — Liens du terminal (PowerShell, dans `php-laravel-project`)

Dans un terminal Orca du projet, Intelephense actif :

```powershell
Write-Output 'App\Services\OrderTotals'
Write-Output 'App\Http\Controllers\OrderController@index'
Write-Output 'App\Services\OrderTotals->format()'
```

Attendu : Ctrl+clic ouvre `OrderTotals.php` (ligne 5) pour la 1ʳᵉ ligne, la méthode `index` d'`OrderController.php` (ligne 14) pour la 2ᵉ, la méthode `format` d'`OrderTotals.php` (ligne 11) pour la 3ᵉ. Rien ne se passe sur du texte ordinaire.

### Test 7 — Phpactor sans PHP

1. Projet `php-project`, PHP → **Phpactor**, shell par défaut **PowerShell**.
   Attendu : pas de bouton Install, mais le message « Install this server from a POSIX shell such as Git Bash or WSL. »
2. Settings → General → shell par défaut **Git Bash**, revenir au projet.
   Attendu : bouton **Install** visible. **Ne pas cliquer** (pas de PHP sous Windows).
3. Badge attendu dans les deux cas : **Not installed**. Remettre PowerShell et Intelephense ensuite.

### Test 8 — Arrêt propre

1. Avec Intelephense actif sur un projet, fermer Orca Dev (fermeture normale de la fenêtre).
2. Dans PowerShell :
   ```powershell
   Get-CimInstance Win32_Process -Filter "Name='node.exe'" | Where-Object CommandLine -match 'intelephense' | Select-Object ProcessId, CommandLine
   ```
3. Attendu : **aucune** ligne (avant de lancer Orca Dev, vérifier qu'aucun Intelephense ne tournait déjà, par ex. lancé par un autre éditeur).
4. Relancer `pnpm dev` pour la suite.

### Test 9 — Chemin avec espace et accent

Projet `C:\dev\lsp-tests\projet PHP été`, Intelephense : refaire 2a, 2e et 2f.
Attendu : mêmes résultats ; onglets et panneau de références affichent le chemin correctement (pas de `%20` ni `%C3%A9`).

### Test 10 — Non-régression TypeScript

Projet TypeScript Windows : activer TypeScript / JavaScript, F12 sur un import vers un autre fichier.
Attendu : ouvre le fichier importé, comme avant la PR. Le survol marche.

### Test 11 — Non-régression Ruby (affichage seulement)

Sur n'importe quel projet : la ligne **Ruby** propose Off / Ruby LSP / Solargraph comme avant ; sous PowerShell, son bouton Install reste visible (pas le message POSIX, réservé à Phpactor).

## 3. Résultats à renvoyer

| Test | Résultat | Remarque |
|---|---|---|
| 1 Réglages | | |
| 2a–2h Navigation | | |
| 3 Un seul onglet | | |
| 4a–4d Sans Composer | | |
| 5a–5b Laravel | | |
| 6 Terminal | | |
| 7 Phpactor sans PHP | | |
| 8 Arrêt propre | | |
| 9 Espace et accent | | |
| 10 TypeScript | | |
| 11 Ruby | | |

Version testée : sortie de `git -C C:\dev\orca-fork log --oneline -1`, `node -v`, version de Windows (`winver`).

Avec ces résultats : je complète la section Testing de #53020 (« Platforms: … Windows 11 … »), je coche « manually tested » pour Windows et je reporte tout dans `T10-resultats.md`.

## 4. Nettoyage (facultatif)

```powershell
Remove-Item -Recurse -Force C:\dev\lsp-tests
# garder C:\dev\orca-fork pour le test Windows → WSL (T09b)
```
