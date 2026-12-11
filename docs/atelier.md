# Atelier : GitHub Copilot pour l'ingénierie de données

## Prérequis

Avant l'atelier, chaque participant suit les deux étapes du [README](../README.md#installer-le-dépôt) : installer l'application GitHub Copilot, puis préparer le poste SQL et Python et provisionner la base avec `installer-local.ps1`.

## Horaire

| Heure | Bloc |
| --- | --- |
| 9 h 30 | Présentation de GitHub Copilot et de l'application : sessions et personnalisations |
| 10 h 05 | Modèles, instructions, agents et skills |
| 10 h 45 | MCP, plugins, automatisations et agent de revue de code |
| 11 h 25 | Questions |
| 11 h 45 | Début de l'atelier interactif : intégration du dépôt cible dans l'application |
| 12 h | Pause dîner (1 h) |
| 13 h | Création ou complétion d'un fichier d'instructions SQL |
| 13 h 10 | Création du skill Azure Boards et lecture d'ATL-2 |
| 13 h 35 | Création des agents T-SQL et d'assurance qualité |
| 14 h | Connexion à un serveur MCP |
| 14 h 20 | Réalisation de la fonctionnalité ATL-2 |
| 14 h 45 | Création d'une PR dans Azure Repos |
| 15 h | Atelier d'optimisation de GitHub Copilot (1 h) |
| 16 h | Fin de l'atelier |

## Installation et intégration du dépôt Azure Repos

1. Vérifiez que les [prérequis](#prérequis) sont remplis. L'animateur prépare `main` et la stratégie de validation dans le dépôt Azure Repos de formation.
2. L'intégration Azure DevOps dans l'application est actuellement en **préversion publique**, se configure dans **Settings > Experimental**, et ne prend pas en charge les sessions Cloud pour les dépôts Azure DevOps. Si l'organisation l'autorise, connectez le compte Microsoft sous **Accounts** et choisissez **Add Azure DevOps repository**. Sinon, clonez le dépôt avec Git et choisissez **Open local folder**. Dans les deux cas, utilisez **This computer** et vérifiez que `git remote -v` pointe vers la **copie Azure Repos**, pas le gabarit public.
3. Créez une session locale (**This computer**) à partir de `main`, avec une branche par table. Commencez en mode **Plan** pour discuter du travail, puis passez en **Interactive** pour modifier les fichiers. Le compte Microsoft de l'intégration native et le PAT du skill Azure Boards sont deux accès distincts. Aucun PAT n'est nécessaire pour les exercices en simulation.

Faits documentés : la connexion est en préversion publique et les sessions Cloud ne sont pas disponibles pour Azure DevOps. Recommandation pour l'atelier : utiliser des sessions locales et préparer le clone Git comme solution de repli. Voir la [documentation de l'intégration Azure DevOps dans l'application](https://docs.github.com/en/copilot/how-tos/github-copilot-app/manage-azure-devops-work).

## Exercices

L'équipe suit un seul récit : [ATL-2](tickets/ATL-2.md). Lisez les critères dans l'élément Azure Boards indiqué par l'animateur ou dans le récit local. Reproduisez le défaut, planifiez le changement, corrigez la procédure, puis vérifiez le résultat avant la PR.

| Personnalisation | Travail demandé | Résultat observable |
| --- | --- | --- |
| Instructions SQL | Compléter les [instructions par chemin SQL](../.github/instructions/sql.instructions.md) tout en respectant les [instructions générales](../.github/copilot-instructions.md). | Demander une vue SQL et vérifier les conventions `rpt`, `R__`, `CREATE OR ALTER` et un test proposé. |
| Skill Azure Boards | Compléter le `SKILL.md` du [skill Azure Boards](../.github/skills/azure-devops-workitem/SKILL.md). Le script REST et ses tests sont fournis. | Lire ATL-2 et en extraire les critères; préparer un commentaire en `-Simulation`, puis lancer `pwsh .\tests\skills\azure-devops-workitem.Tests.ps1` pour vérifier le script et les instructions. |
| Agent spécialiste T-SQL | Compléter l'[agent spécialiste T-SQL](../.github/agents/specialiste-tsql.agent.md) pour implémenter une correction à partir des critères. | Corriger la procédure répétable et ajouter un test de non-régression sans modifier de migration versionnée existante. |
| Agent d'assurance qualité | Compléter l'[agent d'assurance qualité](../.github/agents/assurance-qualite.agent.md) pour vérifier le travail sans corriger le code. | Rapporter les critères couverts ou manquants, les commandes réellement exécutées et le verdict; comparer avec le [relecteur de code](../.github/agents/relecteur-sql.agent.md). |
| Connexion MCP | Configurer et approuver le serveur [Microsoft Learn MCP](https://learn.microsoft.com/en-us/training/support/mcp) selon les permissions disponibles. | Effectuer une recherche documentaire et vérifier le lien source; si la connexion n'est pas autorisée, examiner la configuration d'exemple dans [mcp.json](../.github/plugins/atelier-donnees/mcp.json). |
| Intégration | Terminer ATL-2 et préparer la PR de l'équipe. | Le premier appel charge les ventes et le second renvoie zéro insertion; consigner les vérifications réellement faites. |

L'élément 42 représente ATL-2 en simulation : il ne correspond pas à un numéro réel à utiliser dans Azure Boards. Pour lire un élément réel, omettez `-Simulation` et utilisez le numéro fourni par l'animateur. Le script lit lui-même les variables `ADO_*` : si nécessaire, copiez [`.env.example`](../.env.example) en `.env` dans le dossier de la session. Ne collez jamais de jeton dans le clavardage. Avant d'envoyer un commentaire réel, faites confirmer son texte et le numéro de l'élément.

```powershell
pwsh .\.github\skills\azure-devops-workitem\azure-devops-workitem.ps1 -Action Lire -Id 42 -Simulation
pwsh .\.github\skills\azure-devops-workitem\azure-devops-workitem.ps1 -Action Commenter -Id 42 -Commentaire 'Correction prête pour la revue.' -Simulation
```

Pour tester la correction sous Windows, utilisez une **nouvelle** base : `pwsh .\scripts\provisionner-local.ps1 -Serveur '.\SQLEXPRESS' -AuthentificationWindows -Base brulerie_essai_01`. Changez le suffixe après chaque modification SQL : le provisionnement ne réapplique pas les migrations sur une base existante. Pour ATL-2, [mettez aussi à jour le contrat de relance dans `pytest.ini`](guide-technique.md#tests-python-sur-sql-server-réel).

## Soumettre la PR dans Azure Repos

1. Relisez le diff et les résultats de l'agent d'assurance qualité. Committez les fichiers voulus sur la branche de l'équipe, puis poussez-la vers la copie Azure Repos, jamais directement vers `main`.
2. Ouvrez la PR de la branche de l'équipe vers `main` dans l'application GitHub Copilot si l'intégration est activée. Sinon, ouvrez la PR dans **Azure DevOps > Repos > Pull requests > New pull request**. Utilisez le [gabarit Azure Repos](../.azuredevops/pull_request_template.md), mettez `ATL-2` dans le titre et la description, et indiquez les commandes lancées et leurs résultats. Si l'animateur a créé un élément Azure Boards, liez-le à la PR sous **Work items to link** dans Azure Repos. Ne cochez pas une vérification qui n'a pas été faite.
3. Vérifiez que le build de PR apparaît grâce à la stratégie [Build validation](guide-technique.md#azure-pipelines-azure-repos). Si la stratégie n'est pas configurée, indiquez-le plutôt que de déclarer la CI verte. Laissez la PR ouverte pour la revue, sans fusion ni fusion automatique.

Voir [Créer une PR dans Azure Repos (Microsoft Learn)](https://learn.microsoft.com/fr-ca/azure/devops/repos/git/pull-requests?view=azure-devops) et la grille [Quand utiliser quoi](quand-utiliser-quoi.md).
