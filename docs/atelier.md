# Atelier : compléter l'écosystème GitHub Copilot

L'après-midi, les participants complètent les trois pièces marquées `TODO-ATELIER` dans le dépôt : **des instructions pour les fichiers SQL, un skill Jira et un agent de revue de code interne**.

Déjà en place : instructions du dépôt ([`.github/copilot-instructions.md`](../.github/copilot-instructions.md)), skill explicite `/nouvelle-migration`, skill `azure-devops-workitem`, hook de garde-fous (désactivé), gabarits de PR et CI ([guide technique](guide-technique.md#validation-et-ci)).

| Étape | À compléter | Vérification | Rattrapage |
| --- | --- | --- | --- |
| 1 | Instructions SQL : [`.github/instructions/sql.instructions.md`](../.github/instructions/sql.instructions.md) | La même demande (« Écris une vue qui liste les clients sans vente. ») avant et après, dans une nouvelle session | `etape-1` |
| 2 | Skill Jira : [`.github/skills/jira-ticket/`](../.github/skills/jira-ticket/) | `pwsh ./tests/skills/jira-ticket.Tests.ps1` passe de « en attente » à vert; « Lis le billet ATL-1 » | `etape-2` |
| 3 | Agent de revue interne : [`.github/agents/relecteur-sql.agent.md`](../.github/agents/relecteur-sql.agent.md) | « Relis les fichiers modifiés de cette branche. » rend un tableau de constats, sans modifier de fichier | `etape-3` |
| 4 | Boucle complète avec les trois pièces | Billet [ATL-1 à ATL-6](tickets/) → plan → migration + test → PR → CI verte → commentaire Jira | `etape-4` |

Bloqué plus de 10 minutes? `git switch etape-<n>` et continuez. Les branches sont cumulatives.

Pour le skill Jira, copiez `.env.example` en `.env` et remplissez les variables `JIRA_*`; ne collez jamais de jeton dans le clavardage. Sans réseau : `-Simulation`.

Pour tester une migration sous Windows, utilisez une **nouvelle** base : `pwsh .\scripts\installer-local.ps1 -Base brulerie_essai_01`. Changez le suffixe après chaque modification SQL, car le provisionnement ne réapplique pas les migrations sur une base existante.

Grille de choix entre les briques : [Quand utiliser quoi](quand-utiliser-quoi.md).
