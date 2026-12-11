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

2. **Chaque participant** clone la copie interne, puis prépare son poste en deux étapes :

   1. Installez l'[application GitHub Copilot](https://docs.github.com/en/copilot/get-started/quickstart-copilot-app) et connectez-vous avec votre compte GitHub.
   2. Dans un terminal PowerShell 7 ouvert **en tant qu'administrateur**, à la racine du clone, lancez :

      ```powershell
      pwsh .\scripts\installer-local.ps1 -InstallerPrerequis
      ```

      Le script installe avec [Chocolatey](https://chocolatey.org/install) seulement les prérequis absents (`sql-server-express`, `sqlcmd`, `sqlserver-odbcdriver`, `python312`), puis les dépendances Python. Il crée ensuite la base `brulerie_demo` avec son schéma et ses données d'exemple, et lance les tests SQL et Python. `[OK] Environnement prêt` confirme que le poste est prêt.

      Si Git ou PowerShell 7 manquent : `choco install git powershell-core -y`. Si la base existe déjà, rien n'est modifié. Utilisez `-Base brulerie_<suffixe>` pour créer une autre base. Sans Chocolatey, installez les prérequis du tableau vous-même, puis omettez `-InstallerPrerequis`.

      **Poste sans droits administrateur :** `choco install` et l'installation de SQL Server exigent l'admin. Demandez aux TI d'exécuter une fois, en administrateur (ou l'équivalent par Intune) :

      ```powershell
      choco install sql-server-express sqlcmd sqlserver-odbcdriver python312 git powershell-core -y
      ```

      Ensuite, le participant lance `pwsh .\scripts\installer-local.ps1` **sans** `-InstallerPrerequis` : aucune élévation n'est demandée.

Ouvrez le clone dans l'application GitHub Copilot et démarrez une session sur **This computer**. Pour connecter la copie Azure Repos, suivez le [parcours de l'atelier](docs/atelier.md#installation-et-intégration-du-dépôt-azure-repos). Un nouveau worktree ne contient pas `.env` : créez-le dans le dossier de la session seulement si vous faites des appels réels. Utilisez une base `brulerie_*` distincte par session.

L'intégration Azure DevOps de l'application est en préversion publique et les sessions Cloud ne sont pas offertes pour ces dépôts; le clone local est le repli prévu.

## Utiliser Spec Kit (facultatif)

[Spec Kit v0.16.4](https://github.com/github/spec-kit/releases/tag/v0.16.4) est déjà configuré pour GitHub Copilot et PowerShell. Dans une nouvelle session sur votre branche de travail, lancez `/speckit-constitution` une seule fois pour établir les règles du projet à partir des [instructions du dépôt](.github/copilot-instructions.md).

Pour un changement précis, décrivez le résultat attendu avec `/speckit-specify`, puis utilisez `/speckit-plan` et `/speckit-tasks`. Relisez les documents générés dans `specs/` avant de lancer `/speckit-implement`. Aucun hook Spec Kit n'est activé et aucune branche n'est créée automatiquement.

## Ensuite

- [Atelier](docs/atelier.md) : horaire et exercice d'équipe.
- [Guide technique](docs/guide-technique.md) : CI GitHub Actions et Azure Pipelines, validation, tests, hook, dépannage.
- [Guide d'animation](docs/animation/guide-animateur.md) et [script de démo](docs/animation/script-demo.md).
