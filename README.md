# atelier-ghcp-donnees

Gabarit d'atelier « GitHub Copilot (GHCP) pour l'ingénierie de données » sur un petit projet SQL Server + Flyway fictif. Le matin, une démo; l'après-midi, les participants complètent l'écosystème GHCP du dépôt : **un skill Jira, des instructions pour les fichiers SQL et un agent de revue de code interne**.

> Contenu communautaire non officiel, publié ni par Microsoft ni par GitHub. Toutes les données sont fictives.

## Prérequis

| Outil | Statut |
| --- | --- |
| VS Code + extension GitHub Copilot Chat, licence GitHub Copilot | Requis |
| Git, PowerShell 7 (`pwsh`) | Requis |
| SQL Server local (Express suffit, `.\SQLEXPRESS` par défaut) et `sqlcmd` | Requis |
| Python 3.12 avec `pip` (accès à PyPI ou à un miroir interne) | Requis |
| Microsoft ODBC Driver 18 for SQL Server (le 17 convient) | Requis |
| Espace Jira de formation + jeton d'API | Requis l'après-midi |
| SSMS, GitHub Copilot CLI, GitHub CLI ou Azure CLI | Facultatif |

Ni Docker, ni WSL, ni Flyway, ni TCP/IP ne sont requis sur le poste.

## Installer le dépôt

1. **Copie interne** (une seule personne, dans un dépôt vide Azure Repos ou GitHub d'entreprise) :

   ```powershell
   git clone --bare https://github.com/melabadi/atelier-ghcp-donnees.git
   cd atelier-ghcp-donnees.git
   git push <URL-du-dépôt-interne-vide> main etape-1 etape-2 etape-3 etape-4
   ```

2. **Chaque participant** clone la copie interne, ouvre le dossier dans VS Code et accepte les extensions recommandées.
3. **Installation et vérification** :

   ```powershell
   pwsh .\scripts\installer-local.ps1
   # autre instance ou autre base (toujours brulerie_*) :
   pwsh .\scripts\installer-local.ps1 -Serveur '.\SQLEXPRESS' -Base brulerie_demo
   ```

   Le script installe les dépendances Python, crée la base `brulerie_demo` si elle est absente, puis lance les tests SQL et Python. `[OK] Environnement prêt` confirme que le poste est prêt. Il ne modifie jamais une base qu'il n'a pas créée.

Avec l'app GitHub Copilot, ouvrez le clone sur **This computer**. Un nouveau worktree ne contient pas `.env` : recréez-le dans le dossier de la session et utilisez une base `brulerie_*` distincte par session.

## Intégration continue

Les deux pipelines font la même chose sur `ubuntu-24.04` : Python 3.12, ODBC Driver 18, `pip install -r requirements-dev.txt`, puis `pwsh ./scripts/valider.ps1 -Mode Docker` (lint, personnalisations GHCP, hook, skills, migrations Flyway, tests SQL et Python sur SQL Server dans un conteneur).

| Plateforme | Fichier | Mise en place |
| --- | --- | --- |
| GitHub Actions | [`.github/workflows/validation.yml`](.github/workflows/validation.yml) | Automatique sur les PR et les poussées vers `main` et `etape-*` |
| Azure Pipelines | [`azure-pipelines.yml`](azure-pipelines.yml) | **Pipelines** > **New pipeline** > **Azure Repos Git** > **Existing Azure Pipelines YAML file**, puis **Branch policies** > **Build validation** sur `main` |

Agent Azure auto-hébergé sans Docker : mettez la variable `modeValidation` à `LintSeulement`. Lancez la CI sur `main` et sur chaque `etape-*` avant l'atelier.

## Atelier : compléter l'écosystème GHCP

Déjà en place : instructions du dépôt ([`.github/copilot-instructions.md`](.github/copilot-instructions.md)), skill explicite `/nouvelle-migration`, skill `azure-devops-workitem`, hook de garde-fous (désactivé), gabarits de PR et CI. Les participants complètent les marqueurs `TODO-ATELIER` :

| Étape | À compléter | Vérification | Rattrapage |
| --- | --- | --- | --- |
| 1 | Instructions SQL : [`.github/instructions/sql.instructions.md`](.github/instructions/sql.instructions.md) | La même demande (« Écris une vue qui liste les clients sans vente. ») avant et après, dans une nouvelle session | `etape-1` |
| 2 | Skill Jira : [`.github/skills/jira-ticket/`](.github/skills/jira-ticket/) | `pwsh ./tests/skills/jira-ticket.Tests.ps1` passe de « en attente » à vert; « Lis le billet ATL-1 » | `etape-2` |
| 3 | Agent de revue interne : [`.github/agents/relecteur-sql.agent.md`](.github/agents/relecteur-sql.agent.md) | « Relis les fichiers modifiés de cette branche. » rend un tableau de constats, sans modifier de fichier | `etape-3` |
| 4 | Boucle complète avec les trois pièces | Billet [ATL-1 à ATL-6](docs/tickets/) → plan → migration + test → PR → CI verte → commentaire Jira | `etape-4` |

Bloqué plus de 10 minutes? `git switch etape-<n>` et continuez. Pour le skill Jira, copiez `.env.example` en `.env` et remplissez les variables `JIRA_*`; ne collez jamais de jeton dans le clavardage. Sans réseau : `-Simulation`.

## Pour aller plus loin

- [Quand utiliser quoi](docs/quand-utiliser-quoi.md) : grille des briques GHCP.
- [Guide technique](docs/guide-technique.md) : validation, tests Python, latence et plans, provisionnement, hook, dépannage, réinitialisation.
- [Guide d'animation](docs/animation/guide-animateur.md) et [script de démo](docs/animation/script-demo.md).