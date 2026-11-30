# atelier-ghcp-donnees

Gabarit d'atelier « GitHub Copilot (GHCP) pour l'ingénierie de données » sur un petit projet SQL Server + Flyway fictif.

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

## Ensuite

- [Atelier](docs/atelier.md) : les pièces GHCP à compléter et les branches de rattrapage.
- [Guide technique](docs/guide-technique.md) : CI GitHub Actions et Azure Pipelines, validation, tests, hook, dépannage.
- [Guide d'animation](docs/animation/guide-animateur.md) et [script de démo](docs/animation/script-demo.md).
