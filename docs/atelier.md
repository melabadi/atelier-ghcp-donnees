# Atelier : GitHub Copilot pour l'ingénierie de données

## Horaire

| Heure | Bloc | Support |
| --- | --- | --- |
| 9 h 30 | Présentation de GitHub Copilot et de l'application : sessions et personnalisations | [Application et sessions](animation/script-demo.md#application-et-sessions) |
| 10 h 05 | Modèles, instructions, agents et skills | [Modèles, instructions, agents et skills](animation/script-demo.md#modèles-instructions-agents-et-skills) |
| 10 h 45 | MCP, plugins, automatisations et agent de revue de code | [MCP, plugins, automatisations et revue](animation/script-demo.md#mcp-plugins-automatisations-et-revue) |
| 11 h 25 | Questions | |
| 11 h 45 | Début de l'atelier interactif : installation de l'application et intégration du dépôt cible | [Installation et intégration](#installation-et-intégration-du-dépôt-azure-repos) |
| 12 h | Pause dîner (1 h) | |
| 13 h | Création ou complétion d'un fichier d'instructions SQL | [Exercices](#exercices) |
| 13 h 10 | Création des skills Jira et Azure DevOps | [Exercices](#exercices) |
| 13 h 35 | Création des agents T-SQL et d'assurance qualité | [Exercices](#exercices) |
| 14 h | Connexion à un serveur MCP | [Exercices](#exercices) |
| 14 h 20 | Réalisation de la fonctionnalité ATL-2 | [Exercices](#exercices) |
| 14 h 45 | Création d'une PR dans Azure Repos | [Soumettre la PR](#soumettre-la-pr-dans-azure-repos) |
| 15 h | Atelier d'optimisation de GitHub Copilot (1 h) | |
| 16 h | Fin de l'atelier | [Clôture et révocation des jetons](animation/guide-animateur.md#liste-de-vérification-du-jour-j) |

## Installation et intégration du dépôt Azure Repos

1. Suivez le [README](../README.md#installer-le-dépôt) pour installer l'application GitHub Copilot, vous connecter à GitHub et valider le poste Windows. L'animateur importe la branche `main` dans le dépôt Azure Repos de formation.
2. L'intégration Azure DevOps dans l'application est actuellement en **préversion publique**, se configure dans **Settings > Experimental**, et ne prend pas en charge les sessions Cloud pour les dépôts Azure DevOps. Si l'organisation l'autorise, connectez le compte Microsoft sous **Accounts** et choisissez **Add Azure DevOps repository**. Sinon, clonez le dépôt avec Git et choisissez **Open local folder**. Dans les deux cas, utilisez **This computer** et vérifiez que `git remote -v` pointe vers la **copie Azure Repos**, pas le gabarit public.
3. Créez une session locale (**This computer**) à partir de `main`, avec une branche par table. Commencez en mode **Plan** pour discuter du travail, puis passez en **Interactive** pour modifier les fichiers. Le compte Microsoft de l'intégration native et le PAT du skill Azure DevOps sont deux accès distincts. Aucun PAT n'est nécessaire pour les exercices en simulation.

Faits documentés : la connexion est en préversion publique et les sessions Cloud ne sont pas disponibles pour Azure DevOps. Recommandation pour l'atelier : utiliser des sessions locales et préparer le clone Git comme solution de repli. Voir la [documentation de l'intégration Azure DevOps dans l'application](https://docs.github.com/en/copilot/how-tos/github-copilot-app/manage-azure-devops-work).

## Exercices

L'équipe travaille ensemble dans un seul parcours, sans étapes prédéfinies ni branches de rattrapage. Utilisez [ATL-2](tickets/ATL-2.md) comme récit fil conducteur : lire les critères, planifier le changement, tester la relance, corriger la procédure, puis vérifier le résultat avant la PR.

| Personnalisation | Travail demandé | Résultat observable |
| --- | --- | --- |
| Instructions SQL | Compléter les [instructions par chemin SQL](../.github/instructions/sql.instructions.md) tout en respectant les [instructions générales](../.github/copilot-instructions.md). | Demander une vue SQL et vérifier les conventions `rpt`, `R__`, `CREATE OR ALTER` et un test proposé. |
| Skill Jira | Compléter le [skill de lecture Jira](../.github/skills/jira-ticket/) à partir du script fourni. | `pwsh .\tests\skills\jira-ticket.Tests.ps1` passe; lire un récit Jira et en extraire les critères. Sans réseau, utiliser la simulation ATL-1 et le [récit ATL-2 local](tickets/ATL-2.md). |
| Skill Azure DevOps | Compléter le `SKILL.md` du [skill Azure DevOps](../.github/skills/azure-devops-workitem/SKILL.md). Le script REST et ses tests sont fournis. | Lire l'élément de démo 42 et préparer un commentaire en `-Simulation`; vérifier le texte sans le publier. |
| Agent spécialiste T-SQL | Compléter l'[agent spécialiste T-SQL](../.github/agents/specialiste-tsql.agent.md) pour implémenter une correction à partir des critères. | Corriger la procédure répétable et ajouter un test de non-régression sans modifier de migration versionnée existante. |
| Agent d'assurance qualité | Compléter l'[agent d'assurance qualité](../.github/agents/assurance-qualite.agent.md) pour vérifier le travail sans corriger le code. | Rapporter les critères couverts ou manquants, les commandes réellement exécutées et le verdict; comparer avec le [relecteur de code](../.github/agents/relecteur-sql.agent.md). |
| Connexion MCP | Configurer et approuver le serveur [Microsoft Learn MCP](https://learn.microsoft.com/en-us/training/support/mcp) selon les permissions disponibles. | Effectuer une recherche documentaire et vérifier le lien source; si la connexion n'est pas autorisée, examiner la configuration d'exemple dans [mcp.json](../.github/plugins/atelier-donnees/mcp.json). |
| Intégration | Terminer ATL-2 et préparer la PR de l'équipe. | Le premier appel charge les ventes et le second renvoie zéro insertion; consigner les vérifications réellement faites. |

Les scripts lisent eux-mêmes `.env`. Pour les appels réels, copiez [`.env.example`](../.env.example) en `.env` dans le dossier de la session et renseignez les variables `JIRA_*` ou `ADO_*` selon le service. Ne collez jamais de jeton dans le clavardage. L'élément Azure DevOps 42 et le billet Jira ATL-1 sont distincts et les identifiants réels peuvent différer des exemples.

```powershell
pwsh .\.github\skills\jira-ticket\jira-ticket.ps1 -Action Lire -Cle ATL-1 -Simulation
pwsh .\.github\skills\azure-devops-workitem\azure-devops-workitem.ps1 -Action Lire -Id 42 -Simulation
pwsh .\.github\skills\azure-devops-workitem\azure-devops-workitem.ps1 -Action Commenter -Id 42 -Commentaire 'Correction prête pour la revue.' -Simulation
```

Pour tester la correction sous Windows, utilisez une **nouvelle** base : `pwsh .\scripts\installer-local.ps1 -Base brulerie_essai_01`. Changez le suffixe après chaque modification SQL : le provisionnement ne réapplique pas les migrations sur une base existante. Pour ATL-2, [mettez aussi à jour le contrat de relance dans `pytest.ini`](guide-technique.md#tests-python-sur-sql-server-réel).

## Soumettre la PR dans Azure Repos

1. Relisez le diff et les résultats de l'agent d'assurance qualité. Committez les fichiers voulus sur la branche de l'équipe, puis poussez-la vers la copie Azure Repos, jamais directement vers `main`.
2. Ouvrez la PR de la branche de l'équipe vers `main` dans l'application GitHub Copilot si l'intégration est activée. Sinon, ouvrez la PR dans **Azure DevOps > Repos > Pull requests > New pull request**. Utilisez le [gabarit Azure Repos](../.azuredevops/pull_request_template.md), mettez `ATL-2` dans le titre et la description, et indiquez les commandes lancées et leurs résultats. Ne cochez pas une vérification qui n'a pas été faite.
3. Vérifiez que le build de PR apparaît grâce à la stratégie [Build validation](guide-technique.md#azure-pipelines-azure-repos). Si la stratégie n'est pas configurée, indiquez-le plutôt que de déclarer la CI verte. Laissez la PR ouverte pour la revue, sans fusion ni fusion automatique.

Voir [Créer une PR dans Azure Repos (Microsoft Learn)](https://learn.microsoft.com/fr-ca/azure/devops/repos/git/pull-requests?view=azure-devops) et la grille [Quand utiliser quoi](quand-utiliser-quoi.md).
