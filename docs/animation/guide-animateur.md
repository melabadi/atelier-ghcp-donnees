# Guide de l'animateur et des coachs

Pour une vingtaine de participants, un animateur et deux ou trois coachs.

## Organisation de la salle

- **Tables mixtes** : quatre ou cinq personnes par table, en mélangeant profils (ingénierie de données, analyse, plateforme) et niveaux d'aisance avec GitHub Copilot (GHCP). Chacun travaille sur son poste, mais la table s'entraide d'abord.
- **Un coach pour deux tables**, au plus.
- **Un écran partagé** reste sur le tableau de l'atelier du [README](../../README.md#atelier--compléter-lécosystème-ghcp).

## Rôle des coachs

- Faire verbaliser avant de corriger : « Qu'as-tu demandé? Qu'a répondu GHCP? Qu'attendais-tu? »
- Aider à reformuler la demande (contexte, fichier visé, résultat attendu), plutôt que de taper à la place du participant.
- Repérer les blocages d'environnement (Docker, proxy, jeton, harness) et les régler vite avec la section [Dépannage](../guide-technique.md#dépannage).
- Faire respecter la règle des 10 minutes.
- Noter les questions récurrentes pour le retour de fin d'atelier.
- Ne jamais demander un jeton, ni le regarder à l'écran.

## Règle de rattrapage

Bloqué plus de 10 minutes sur une étape : on passe sur la branche de cette étape et on continue.

```powershell
git stash push -u -m "mon travail"   # facultatif : garder ses essais
git switch etape-<n>
pwsh ./scripts/valider.ps1 -Mode LintSeulement
pwsh .\scripts\installer-local.ps1 -Base brulerie_rattrapage_01   # nom neuf pour cette étape
```

| Étape | Branche | Contenu |
| --- | --- | --- |
| 1. Instructions SQL | `etape-1` | `sql.instructions.md` complet |
| 2. Skill Jira | `etape-2` | En plus : skill `jira-ticket` complet, tests de simulation activés |
| 3. Agent de revue | `etape-3` | En plus : agent `relecteur-sql` complet |
| 4. Boucle complète | `etape-4` | En plus : ATL-1 et ATL-2 réalisés (vue mensuelle, correction idempotente, tests, exemple de description de PR, commentaire Jira simulé) |

Rattraper n'est pas un échec : l'objectif est de vivre toute la boucle.

## Défis bonus

Pour les tables en avance :

1. **ATL-5** : créer un skill `confluence-page` en lecture seule, sur le modèle de `jira-ticket` (script, `-Simulation`, fixtures, test).
2. **ATL-6** : faire générer par GHCP un diagramme Mermaid du modèle de données à partir des migrations, et le vérifier contre `migrations/`.
3. Créer son propre agent personnalisé (p. ex. rédacteur de description de PR, outils en lecture seule).
4. Écrire un test de non-régression pour un billet qu'une autre table a terminé.
5. Activer le hook sur un poste avec PowerShell 7 et ajouter une règle (p. ex. refuser `TRUNCATE TABLE dw.`), avec sa fixture dans `tests/hooks/`.

## Liste de vérification de la veille

- [ ] CI verte sur `main` et sur chaque branche `etape-*` dans la copie interne.
- [ ] Billets ATL-1 à ATL-6 importés dans l'espace Jira de formation ([import-jira.csv](../tickets/import-jira.csv)).
- [ ] Chaque participant a accès à l'espace Jira de formation et sait créer son jeton (ou jetons créés à l'avance selon la politique).
- [ ] Élément de travail de démo préparé dans Azure DevOps; PAT de l'animateur valide (portée Work Items).
- [ ] Poste Windows type : `pwsh .\scripts\installer-local.ps1` affiche `[OK] Environnement prêt` sur SQL Express; Docker n'est requis que sur l'agent de CI du parcours standard.
- [ ] Accès réseau et VPN testés depuis la salle : dépôt interne, Jira, Azure DevOps, registres d'images, PyPI.
- [ ] La CI de la copie interne valide une PR de formation avec Flyway et les tests SQL et Python.
- [ ] Politiques GHCP vérifiées : Copilot harness, hooks, GitHub Copilot CLI, modèles offerts.
- [ ] Hook désactivé dans la copie interne (`.github/hooks/garde-fous.json.disabled`).

## Liste de vérification du jour J

- [ ] Salle : prises, projecteur, Wi-Fi ou réseau filaire, tables mixtes formées.
- [ ] Poste de démo : [préparation du script de démo](script-demo.md#avant-de-commencer) faite.
- [ ] Coachs présentés, répartis par table.
- [ ] Début d'atelier : chaque table confirme que les tests SQL et Python de `installer-local.ps1` passent avant l'étape 1.
- [ ] Avant l'étape 2 : rappel « ne collez jamais un jeton dans le clavardage ».
- [ ] Avant l'étape 4 : chaque table a choisi un billet.
- [ ] Fin d'atelier : retour par table (ce qui a marché, ce qui a bloqué, ce qu'on adopte dès lundi).
- [ ] Fin de journée : rappeler de révoquer les jetons et de supprimer les `.env` locaux.
