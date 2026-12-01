# atelier-ghcp-donnees

Gabarit d'atelier « GitHub Copilot (GHCP) pour l'ingénierie de données » sur un petit projet SQL Server + Flyway fictif.

> Contenu communautaire non officiel, publié ni par Microsoft ni par GitHub. Toutes les données sont fictives.

## Prérequis

| Outil | Statut |
| --- | --- |
| [Application GitHub Copilot pour Windows](https://docs.github.com/en/copilot/get-started/quickstart-copilot-app), compte GitHub et accès à GitHub Copilot | Requis |
| Git, PowerShell 7 (`pwsh`) | Requis |
| SQL Server local (Express suffit, `.\SQLEXPRESS` par défaut) et `sqlcmd` | Requis |
| Python 3.12 avec `pip` (accès à PyPI ou à un miroir interne) | Requis |
| Microsoft ODBC Driver 18 for SQL Server (le 17 convient) | Requis |
| Compte autorisé à contribuer au dépôt Azure Repos de formation | Requis pour la PR |
| Espace Jira de formation + jeton d'API | Facultatif en mode simulation |
| VS Code avec les extensions recommandées, SSMS, GitHub Copilot CLI ou Azure CLI | Facultatif |

Ni Docker, ni WSL, ni Flyway, ni TCP/IP ne sont requis sur le poste.

## Installer le dépôt

1. **Copie interne** (une seule personne, dans un dépôt vide Azure Repos ou GitHub d'entreprise) :

   ```powershell
   git clone --bare https://github.com/melabadi/atelier-ghcp-donnees.git
   cd atelier-ghcp-donnees.git
   git push <URL-du-dépôt-interne-vide> main
   ```

2. **Chaque participant** clone la copie interne, installe l'application GitHub Copilot et se connecte avec son compte GitHub.
3. **Installation et vérification** :

   ```powershell
   pwsh .\scripts\installer-local.ps1
   # autre instance ou autre base (toujours brulerie_*) :
   pwsh .\scripts\installer-local.ps1 -Serveur '.\SQLEXPRESS' -Base brulerie_demo
   ```

   Le script installe les dépendances Python, crée la base `brulerie_demo` si elle est absente, puis lance les tests SQL et Python. `[OK] Environnement prêt` confirme que le poste est prêt. Il ne modifie jamais une base qu'il n'a pas créée.

Ouvrez le clone dans l'application GitHub Copilot et démarrez une session sur **This computer**. Pour connecter la copie Azure Repos, suivez le [parcours de l'atelier](docs/atelier.md#installation-et-intégration-du-dépôt-azure-repos). Un nouveau worktree ne contient pas `.env` : créez-le dans le dossier de la session seulement si vous faites des appels réels. Utilisez une base `brulerie_*` distincte par session.

L'intégration Azure DevOps de l'application est en préversion publique et les sessions Cloud ne sont pas offertes pour ces dépôts; le clone local est le repli prévu.

## Ensuite

- [Atelier](docs/atelier.md) : horaire et exercice d'équipe.
- [Guide technique](docs/guide-technique.md) : CI GitHub Actions et Azure Pipelines, validation, tests, hook, dépannage.
- [Guide d'animation](docs/animation/guide-animateur.md) et [script de démo](docs/animation/script-demo.md).
