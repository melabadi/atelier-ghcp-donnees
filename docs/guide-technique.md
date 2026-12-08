# Guide technique

Référence pour les personnes qui préparent les postes et la CI. Le [README](../README.md) couvre l'installation; le [guide de l'atelier](atelier.md) donne l'horaire et les exercices.

## Validation et CI

### Le script unique

```powershell
pwsh ./scripts/valider.ps1                      # Docker : SQL Server jetable dans un conteneur
pwsh ./scripts/valider.ps1 -Mode Local          # instance existante, paramètres dans .env
pwsh ./scripts/valider.ps1 -Mode LintSeulement  # étapes 1 à 4, sans base de données
```

| Étape | Contenu |
| --- | --- |
| 1 | Lint SQL avec sqlfluff (dialecte tsql) |
| 2 | Personnalisations GHCP : en-têtes des skills et des agents, JSON des hooks, aucun `*.prompt.md` |
| 3 | Tests du hook par fixtures (`tests/hooks/`) |
| 4 | Tests des scripts de skills en `-Simulation` (`tests/skills/`) |
| 5 | `flyway migrate` sur une base jetable |
| 6 | Tests SQL (`tests/sql/`) |
| 7 | Tests Python (`tests/python/`), sur la même base jetable réelle |

Le mot de passe SQL Server du conteneur est généré à chaque exécution et n'est jamais affiché. Un outil absent donne `[IGNORE]` sur un poste et `[ECHEC]` en CI. Le code de sortie vaut 1 dès qu'une étape échoue.

Paramètres : `-ImageSqlServer` (par défaut `mcr.microsoft.com/mssql/server:2022-latest`, à aligner sur la version de production), `-ImageFlyway` (par défaut `redgate/flyway:13`), `-DelaiAttenteSec` (par défaut 180).

En `-Mode Local`, remplissez `SQL_SERVEUR` dans `.env`. Si `SQL_AUTHENTIFICATION` reste vide, le script choisit `sql` quand `SQL_UTILISATEUR` est rempli, sinon `windows`. Flyway se connecte par TCP : l'instance doit accepter les connexions TCP.

### Tests Python sur SQL Server réel

Aucune réponse SQL n'est simulée : pytest appelle `etl.usp_charger_ventes` sur un vrai SQL Server. Chaque test prépare ses propres lignes (`PY-...`) dans une transaction **annulée** à la fin; la base visée n'est donc pas modifiée. Installation et lancement, en trois étapes :

```powershell
# 1. Dépendances : sqlfluff, pytest, pyodbc. Installer aussi Microsoft ODBC Driver 18
#    for SQL Server (le pilote 17 fonctionne; le plus récent est détecté automatiquement).
python -m pip install -r requirements-dev.txt

# 2. Base de démo locale (sqlcmd seulement; ni Flyway, ni Java, ni TCP requis).
pwsh .\scripts\provisionner-local.ps1 -Serveur '.\SQLEXPRESS'

# 3. Tests.
$env:SQL_SERVEUR = '.\SQLEXPRESS'
python -m pytest
```

Connexion : variables `SQL_SERVEUR`, `SQL_BASE` (défaut `brulerie_demo`), `SQL_UTILISATEUR`, `SQL_MOT_DE_PASSE` et `SQL_AUTHENTIFICATION`, lues dans l'environnement puis dans `.env`. Sans utilisateur, l'authentification Windows est utilisée. `valider.ps1` lance aussi ces tests (étape 7) sur sa base jetable.

Cas vérifiés : conversions et montants, résolution client/produit, paramètre `OUTPUT`, source vide, exclusion des lignes invalides ou inconnues, erreur de contrainte avec annulation complète, contrat de relance.

**ATL-2 :** sur `main`, un deuxième appel insère encore les mêmes ventes. Pour reproduire le défaut sur la base de départ, lancez `python -m pytest --contrat-relance=idempotent`. Quand vous corrigez la procédure, remplacez `--contrat-relance=doublons` par `--contrat-relance=idempotent` dans `pytest.ini`. L'installateur Windows et la CI vérifieront alors le nouveau contrat sans option supplémentaire.

### Latence et plan réel (facultatifs)

```powershell
python -m pytest -m performance -s                    # mesure seulement
python -m pytest -m performance -s --p95-max-ms=500   # avec un budget établi par l'équipe
```

Le test génère 10 000 ventes, charge 2 fois à vide pour réchauffer, puis chronomètre 20 chargements côté client (médiane et p95). Il capture ensuite le plan réel avec `SET STATISTICS XML ON` et écrit `resultats-python/mesures.json` ainsi que `chargement-N.sqlplan`, ouvrables dans SSMS. Le résumé compare lignes estimées et réelles par opérateur. Sans `--p95-max-ms`, aucun verdict de latence n'est rendu. Aucun `Index Seek` n'est imposé : un scan peut être raisonnable selon les données.

**Fait documenté** : `SET STATISTICS XML ON` exécute réellement la requête et retourne le plan avec ses compteurs; il exige la permission `SHOWPLAN` ([Microsoft Learn](https://learn.microsoft.com/sql/t-sql/statements/set-statistics-xml-transact-sql?view=sql-server-ver17)). **Recommandation** : ces mesures (petites données, cache chaud, connexion réutilisée, transaction annulée) ne prouvent pas la performance de production; ajustez volume et budget sur un environnement représentatif.

### Provisionner une base locale pour MSSQL/SSMS

```powershell
pwsh .\scripts\provisionner-local.ps1 -Serveur '.\SQLEXPRESS'                       # base brulerie_demo
pwsh .\scripts\provisionner-local.ps1 -Serveur '.\SQLEXPRESS' -Base brulerie_essai  # autre nom
```

Le script crée la base, puis exécute avec `sqlcmd` les migrations `V<n>` dans l'ordre numérique, les objets `R__` et les données d'exemple. **Une base existante n'est jamais modifiée** : le script l'indique et s'arrête. Si un fichier échoue, seule la base créée par ce lancement est supprimée. Pour repartir de zéro, supprimez vous-même la base dans SSMS. `-Serveur` peut venir de `SQL_SERVEUR` dans `.env`; les identifiants SQL sont lus par le script, jamais affichés.

Dans l'extension MSSQL de VS Code ou SSMS, connectez-vous à `.\SQLEXPRESS`, base `brulerie_demo`. Pour charger `dw.vente`, exécutez **une seule fois** `EXEC etl.usp_charger_ventes;` : sur `main`, une relance double les ventes (ATL-2).

### GitHub Actions

La validation s'exécute sur les PR et sur chaque poussée vers `main`, avec la seule permission `contents: read`. Docker publie un port aléatoire sur `127.0.0.1`; pytest utilise ce port même lorsque Flyway s'exécute dans son image Docker. Aucun secret externe ni déploiement.

### Installer les tests locaux sous Windows sans Docker

Installez d'abord les [prérequis du poste participant](../README.md#prérequis). Avec `-InstallerPrerequis` (terminal administrateur), le script installe d'abord avec Chocolatey les prérequis absents : `sql-server-express` (si l'instance visée est `.\SQLEXPRESS`), `sqlcmd`, `sqlserver-odbcdriver` et `python312`. Il installe ensuite les dépendances Python, crée `brulerie_demo` si elle n'existe pas, puis exécute les tests SQL et Python sur cette base avec l'authentification Windows :

```powershell
pwsh .\scripts\installer-local.ps1 -InstallerPrerequis
# prérequis déjà installés, ou préciser l'instance et le nom de base :
pwsh .\scripts\installer-local.ps1 -Serveur '.\SQLEXPRESS' -Base brulerie_demo
```

Sans droits administrateur, `-InstallerPrerequis` s'arrête et liste les paquets manquants : les TI les installent une fois (voir le [README](../README.md#installer-le-dépôt)), puis le script s'exécute sans élévation. Le moteur SQL Server (Express ou LocalDB) exige l'admin pour l'installation; LocalDB s'exécute ensuite sous l'identité de l'utilisateur ([Microsoft Learn](https://learn.microsoft.com/sql/database-engine/configure-windows/sql-server-express-localdb?view=sql-server-ver17#permissions)).

Le provisionnement ne remplace jamais une base existante. Si elle ne porte pas la marque de cet installateur (y compris une ancienne base de démonstration), il refuse de lancer les tests : choisissez un nouveau nom avec `-Base`. Les tests annulent leurs écritures. Le script n'active pas TCP et ne redémarre pas de service. Pour valider les migrations via Flyway, utilisez la CI ou `valider.ps1 -Mode Local` avec Flyway CLI et une instance accessible par TCP.

### Azure Pipelines (Azure Repos)

[`azure-pipelines.yml`](../azure-pipelines.yml) est l'équivalent de [`.github/workflows/validation.yml`](../.github/workflows/validation.yml) : sur `ubuntu-24.04`, Python 3.12, ODBC Driver 18, `pip install -r requirements-dev.txt`, puis `pwsh ./scripts/valider.ps1 -Mode Docker`. La stratégie **Build validation** lance le pipeline pour chaque PR ciblant `main`.

1. **Pipelines** > **New pipeline** > **Azure Repos Git** > choisissez le dépôt > **Existing Azure Pipelines YAML file** > `/azure-pipelines.yml`.
2. Pour valider les PR : **Repos** > **Branches** > `main` > **Branch policies** > **Build validation** > ajoutez ce pipeline et choisissez le déclenchement automatique. Dans Azure Repos, c'est cette [stratégie de branche (Microsoft Learn)](https://learn.microsoft.com/en-us/azure/devops/repos/git/branch-policies?view=azure-devops#build-validation) qui déclenche la validation de PR, pas la clé YAML `pr`.
3. Ouvrez une PR de formation pour confirmer que le résultat apparaît dans Azure Repos. Si vous adaptez le YAML à un agent auto-hébergé sans Docker, utilisez le pool et les outils de ce poste et passez `modeValidation` à `LintSeulement`; ce mode n'exécute ni Flyway ni les tests SQL et Python.

### Gabarits de PR

`.github/pull_request_template.md` (GitHub) et `.azuredevops/pull_request_template.md` (Azure Repos) ont le même contenu : clé du billet, résumé, cases migration, test et `valider.ps1` vert.

## Hook de garde-fous

Le hook `preToolUse` refuse de façon déterministe la lecture de `.env` (mais pas de `.env.example`), ainsi que `flyway clean` et `DROP DATABASE` dans une commande. Dans tous les autres cas, il rend `{}` : aucune décision, les confirmations habituelles s'appliquent.

- **Livré désactivé** (`.github/hooks/garde-fous.json.disabled`) : sous Windows, il exige PowerShell 7 (`pwsh`), et un hook qui ne peut pas s'exécuter peut faire refuser tous les outils.
- **Activer** (démo, poste avec PowerShell 7) : renommez le fichier en `.github/hooks/garde-fous.json`, puis ouvrez une nouvelle session. Ce nom est ignoré par Git : le hook activé n'est pas versionné par erreur.
- **Désactiver** : renommez-le en `garde-fous.json.disabled`.
- **Tester sans l'activer** : `pwsh ./scripts/valider.ps1 -Mode LintSeulement` (étape 3).

Les hooks sont en préversion dans VS Code; GitHub Copilot CLI sert de surface de repli pour la démo du hook. Un hook est un garde-fou, pas une frontière de sécurité : il ne remplace ni les permissions du poste ni la gestion des secrets.

## Dépannage

| Symptôme | Cause probable | Solution |
| --- | --- | --- |
| `Docker absent` ou démon arrêté | Docker non installé, non démarré ou interdit | Utilisez l'installateur local Windows (section ci-dessus), `-Mode Local` ou `-Mode LintSeulement` |
| Téléchargement d'image très long ou refusé | Proxy ou registre bloqué | Pré-téléchargez la veille (`docker pull mcr.microsoft.com/mssql/server:2022-latest`, `docker pull redgate/flyway:13`); configurez le proxy de Docker Desktop |
| `pip install` ou appels d'API en délai dépassé | Proxy d'entreprise | Définissez `HTTPS_PROXY` dans la session; utilisez `-Simulation` pour les skills |
| Erreur 401 du skill `jira-ticket` | Jeton expiré ou mal copié, courriel absent (Cloud), mauvais `JIRA_DEPLOIEMENT` | Recréez le jeton et vérifiez `.env`. Cloud : courriel + jeton d'API; Data Center : PAT |
| Le hook ne se déclenche pas | Fichier encore en `.disabled`, harness Local sélectionné, ancienne session, hooks bloqués par une politique | Renommez en `garde-fous.json`, choisissez le Copilot harness dans **Session Target**, ouvrez une nouvelle session; sinon faites la démo dans GitHub Copilot CLI |
| Skills, agent ou hook absents dans VS Code | Harness Local encore sélectionné | Choisissez le Copilot harness dans le sélecteur **Session Target** de la vue Chat |
| Tous les outils sont refusés | Hook actif sans PowerShell 7 (`pwsh` introuvable) | Renommez le hook en `.disabled`; installez PowerShell 7 avant de le réactiver |
| `-Mode Local` : Flyway ne se connecte pas | Instance nommée sans TCP/IP ni SQL Server Browser | Faire configurer TCP/port par l'administrateur; sinon `provisionner-local.ps1` (sqlcmd) puis `python -m pytest`, ou Docker |
| `Aucun « ODBC Driver NN for SQL Server »` dans pytest | pyodbc installé, mais pilote ODBC absent | Installer Microsoft ODBC Driver 18 for SQL Server |
| Budget p95 dépassé | Volume, charge de l'instance ou budget inadapté | Consulter les échantillons et le plan conservés; ne pas conclure à une régression de production sur ce seul scénario |
| `[IGNORE]` pour le skill `jira-ticket` | Attendu avant l'atelier : le script contient des `TODO-ATELIER` | Complétez-les pendant l'atelier |
| Exécution de script refusée | Politique d'exécution du poste | Utilisez PowerShell 7 (`pwsh`) et faites approuver les scripts de formation selon la politique de votre organisation. |

## Réinitialiser pour une nouvelle cohorte

1. Repartez d'une nouvelle copie du gabarit ou [copie interne](../README.md#installer-le-dépôt) plutôt que de nettoyer l'ancienne.
2. Supprimez les branches et les PR des participants dans l'ancienne copie, ou archivez-la.
3. Révoquez les jetons Jira et les PAT Azure DevOps créés pour la journée.
4. Videz l'espace Jira de formation, puis réimportez [docs/tickets/import-jira.csv](tickets/import-jira.csv).
5. Vérifiez que le hook est revenu en `.disabled` et qu'aucun `.env` n'est versionné (`git ls-files .env` ne rend rien).
6. Relancez la CI sur `main` et ouvrez une PR de vérification avant la prochaine cohorte.

## Sources

- [Retrait du harness Local de VS Code](https://github.blog/changelog/2026-11-16-vs-code-retires-the-local-harness-in-february-2027/) et [passer au Copilot harness](https://code.visualstudio.com/docs/agents/run/move-to-copilot)
- [Aide-mémoire des personnalisations GHCP](https://docs.github.com/en/copilot/reference/customization-cheat-sheet)
- [Agents personnalisés](https://docs.github.com/en/copilot/reference/custom-agents-configuration)
- [Hooks : référence](https://docs.github.com/en/copilot/reference/hooks-reference), [hooks dans GitHub Copilot CLI](https://docs.github.com/en/copilot/how-tos/copilot-cli/customize-copilot/use-hooks) et [hooks dans VS Code](https://code.visualstudio.com/docs/agent-customization/hooks)
- [Installer GitHub Copilot CLI](https://docs.github.com/en/copilot/how-tos/copilot-cli/set-up-copilot-cli/install-copilot-cli)
- [Commentaires d'éléments de travail Azure DevOps](https://learn.microsoft.com/rest/api/azure/devops/wit/comments/add-work-item-comment?view=azure-devops-rest-7.1)
- [API REST Jira Cloud v3](https://developer.atlassian.com/cloud/jira/platform/rest/v3/)
- [Environnements Flyway](https://documentation.red-gate.com/flyway/reference/configuration/environments-namespace)
- [Installer Microsoft ODBC Driver sur Linux](https://learn.microsoft.com/sql/connect/odbc/linux-mac/installing-the-microsoft-odbc-driver-for-sql-server?view=sql-server-ver17)
- [Plans réels avec STATISTICS XML et permissions](https://learn.microsoft.com/sql/t-sql/statements/set-statistics-xml-transact-sql?view=sql-server-ver17)
- [Enregistrer et ouvrir un plan XML dans SSMS](https://learn.microsoft.com/sql/relational-databases/performance/save-an-execution-plan-in-xml-format?view=sql-server-ver17)
