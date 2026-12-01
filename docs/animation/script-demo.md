# Script de la démo du matin

Suivez l'[horaire de l'atelier](../atelier.md#horaire). Le fil conducteur est le récit fictif [ATL-2](../tickets/ATL-2.md) : après une relance, le chargement double les ventes.

## Avant de commencer

- Dans l'application GitHub Copilot pour Windows, préparez une session locale sur `main` et une branche de démonstration isolée. Gardez les personnalisations de l'atelier dans la branche de chaque équipe.
- Vérifiez les modèles disponibles, le serveur MCP approuvé et un plugin installé par l'équipe. Préparez un exemple d'automatisation locale à exécuter manuellement, sans écriture ni échéancier actif.
- Vérifiez `pwsh .\scripts\installer-local.ps1` et gardez un résultat de validation ainsi qu'une PR Azure Repos de formation à montrer si le réseau bloque. Préparez les appels des skills en `-Simulation`, sans afficher `.env`.

## Application et sessions

1. À **9 h 30**, ouvrez le dépôt dans l'application GitHub Copilot. Dans **Customize > Installed**, distinguez les personnalisations du dépôt de celles du compte ou gérées par l'organisation. Ouvrez `.github` pour montrer le fichier d'instructions, les skills et les agents.
2. Créez une session locale en **Plan** sur `main`. Demandez : « Explique pourquoi `etl.usp_charger_ventes` double les ventes et propose un test, sans éditer de fichier. » Montrez le contexte de la session, puis le passage à **Interactive** pour autoriser des modifications et les relire dans **Changes**.
3. Ouvrez une deuxième session sur une branche de démonstration distincte : montrez sa branche et son dossier de travail. Résultat attendu : les travaux des deux sessions ne se retrouvent pas mélangés.

Références : [premiers pas dans l'application](https://docs.github.com/en/copilot/get-started/quickstart-copilot-app) et [sessions d'agent](https://docs.github.com/en/copilot/how-tos/github-copilot-app/agent-sessions).

## Modèles, instructions, agents et skills

| À 10 h | Démo | À observer |
| --- | --- | --- |
| Modèles | Posez la même question sur la procédure à deux modèles autorisés, ou à **Auto** et un modèle choisi, dans deux nouvelles sessions sur la même branche. | Comparez le temps de réponse et les références aux fichiers, sans conclure qu'un modèle est toujours meilleur. Si un seul choix est offert, faites la comparaison des réponses préparées. |
| Instructions | Comparez `.github/copilot-instructions.md` et `sql.instructions.md`. Demandez une vue des clients sans vente, puis examinez le squelette `TODO-ATELIER`. | Distinguez les règles générales de celles visant `**/*.sql`; montrez comment les compléter et vérifier `rpt`, `CREATE OR ALTER` et un test. |
| Agents | Ouvrez le sélecteur d'agents et comparez [`specialiste-tsql`](../../.github/agents/specialiste-tsql.agent.md) et [`assurance-qualite`](../../.github/agents/assurance-qualite.agent.md) : rôle, outils et livrable. | Le spécialiste prépare le changement; l'assurance qualité vérifie les critères et les résultats sans corriger le code. |
| Skills | Montrez `/nouvelle-migration`, puis lisez le récit de formation ATL-1 au moyen de `jira-ticket` avec `-Simulation`. | Le premier applique une procédure explicite de numérotation; le second interprète un récit Jira avec le script et une réponse enregistrée. |

Pour le skill de migration, montrez la prochaine version calculée sans créer de fichier :

```powershell
pwsh .\.github\skills\nouvelle-migration\nouvelle-migration.ps1 -Description ajouter_est_actif_produit
```

Le [parcours de l'après-midi](../atelier.md#exercices) donne les commandes de simulation pour Jira et pour Azure DevOps.

## MCP, plugins, automatisations et revue

| À 11 h | Démo | À observer ou plan B |
| --- | --- | --- |
| MCP | Inspectez le fichier `mcp.json` du plugin d'exemple. Si autorisé, installez le marketplace et approuvez le serveur [Microsoft Learn MCP](https://learn.microsoft.com/en-us/training/support/mcp); demandez la documentation de `SET STATISTICS XML` et une citation. N'envoyez ni code client ni secret. | Montrez l'appel d'un outil et son lien source. L'endpoint public est `https://learn.microsoft.com/api/mcp`; sans accès MCP, comparez le [résultat Microsoft Learn](https://learn.microsoft.com/en-us/sql/t-sql/statements/set-statistics-xml-transact-sql) avec une réponse sans appel MCP. |
| Plugins | Ajoutez le marketplace du dépôt de formation dans **Customize**, puis recherchez `atelier-donnees`. Son catalogue et son manifeste sont dans [`.github/plugin/`](../../.github/plugin/marketplace.json) et [`.github/plugins/atelier-donnees/`](../../.github/plugins/atelier-donnees/plugin.json). | Installez et activez le plugin uniquement si la politique, l'authentification Git et l'accès au dépôt le permettent. Sinon, montrez le [catalogue](../../.github/plugin/marketplace.json), le [manifeste](../../.github/plugins/atelier-donnees/plugin.json), son [skill](../../.github/plugins/atelier-donnees/skills/synthese-atelier/SKILL.md) et son [MCP en lecture de documentation](../../.github/plugins/atelier-donnees/mcp.json); rien n'est installé par le simple fait de cloner le dépôt. |
| Automatisations | Dans **Automations**, créez une automation **locale et manuelle** de formation avec la consigne ci-dessous. Lancez-la une seule fois; montrez où se réglerait l'horaire, sans l'activer. | Le résultat est une synthèse dans une nouvelle session, sans publication. Si la fonction est indisponible, exécutez la même consigne dans une session normale et signalez la différence. |
| Agent de revue de code | Choisissez `relecteur-sql`. Demandez une revue de `migrations/R__etl_usp_charger_ventes.sql` au regard d'ATL-2, sans modification ni commande. | Examinez le format de réponse défini dans l'agent; un constat de l'agent ne constitue pas une approbation de PR. |

**Consigne pour l'automatisation :** « Lis uniquement `docs/atelier.md`. Résume la préparation de 13 h 30 et les exercices de 14 h en une courte liste. N'exécute aucune commande, ne modifie aucun fichier et ne publie rien. »

Références : [personnaliser l'application](https://docs.github.com/en/copilot/how-tos/github-copilot-app/customize-github-copilot-app), [créer un marketplace de plugins](https://docs.github.com/en/copilot/how-tos/copilot-on-github/customize-copilot/create-and-share-plugin-marketplaces) et [automatisations dans l'application](https://docs.github.com/en/copilot/how-tos/github-copilot-app/using-automations).

## Transition vers l'atelier

- Revenez sur `main` et ouvrez le [tableau des personnalisations](../atelier.md#exercices). Montrez le parcours intégré et les squelettes à compléter.
- Rappelez la différence entre le skill `azure-devops-workitem` (lecture et commentaire d'un élément de travail) et l'intégration Azure Repos (dépôt et PR). Pour le second, montrez le [parcours de PR de 15 h](../atelier.md#soumettre-la-pr-dans-azure-repos), sans fusionner.
- Supprimez l'automatisation de démo si vous l'avez créée. Pour une démo bonus du hook, utilisez la [procédure du guide technique](../guide-technique.md#hook-de-garde-fous) et désactivez-le ensuite.
