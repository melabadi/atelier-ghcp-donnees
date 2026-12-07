# Guide de l'animateur et des coachs

Pour une vingtaine de participants, un animateur et deux ou trois coachs.

## Organisation de la salle

- **Tables mixtes** : quatre ou cinq personnes par table, en mélangeant profils (ingénierie de données, analyse, plateforme) et niveaux d'aisance avec GitHub Copilot (GHCP). Chacun travaille sur son poste, mais la table s'entraide d'abord.
- **Un coach pour deux tables**, au plus.
- **Un écran partagé** reste sur l'[horaire de l'atelier](../atelier.md#horaire).

## Rôle des coachs

- Faire verbaliser avant de corriger : « Qu'as-tu demandé? Qu'a répondu GHCP? Qu'attendais-tu? »
- Aider à reformuler la demande (contexte, fichier visé, résultat attendu), plutôt que de taper à la place du participant.
- Repérer les blocages d'environnement (compte, proxy, jeton, SQL Server local) et les régler vite avec la section [Dépannage](../guide-technique.md#dépannage).
- Faire respecter la règle des 10 minutes.
- Noter les questions récurrentes pour le retour de fin d'atelier.
- Ne jamais demander un jeton, ni le regarder à l'écran.

## Accompagnement

Tout le monde suit le même exercice d'équipe, sans parcours numéroté ni branches de rattrapage. Si une table bloque, le coach l'aide à réduire la tâche, à lancer le test de simulation pertinent ou à reprendre dans une session de travail distincte. Préservez le travail déjà fait; ne remplacez pas la branche partagée par une solution complète.

## Défis bonus

Pour les tables en avance :

1. **ATL-5** : créer un skill `confluence-page` en lecture seule, sur le modèle de `jira-ticket` (script, `-Simulation`, fixtures, test).
2. **ATL-6** : faire générer par GHCP un diagramme Mermaid du modèle de données à partir des migrations, et le vérifier contre `migrations/`.
3. Créer son propre agent personnalisé (p. ex. rédacteur de description de PR, outils en lecture seule).
4. Écrire un test de non-régression pour un billet qu'une autre table a terminé.
5. Activer le hook sur un poste avec PowerShell 7 et ajouter une règle (p. ex. refuser `TRUNCATE TABLE dw.`), avec sa fixture dans `tests/hooks/`.

## Liste de vérification de la veille

- [ ] `main` est importée dans la copie Azure Repos de formation; les participants peuvent créer et pousser une branche de travail puis ouvrir une PR.
- [ ] Billets [ATL-1 à ATL-6](../tickets/) importés dans l'espace Jira de formation si utilisé. Notez les clés réelles si elles diffèrent du gabarit; sinon, préparez la simulation.
- [ ] Si démonstration réelle du skill ADO : élément de travail fictif prêt, PAT de formation avec la portée Work Items nécessaire. Sinon, utilisez l'élément 42 en simulation.
- [ ] Poste Windows type : `pwsh .\scripts\installer-local.ps1` affiche `[OK] Environnement prêt` sur SQL Express; Docker n'est requis que sur l'agent de CI du parcours standard.
- [ ] Accès réseau et VPN testés depuis la salle : dépôt interne, Jira, Azure DevOps, registres d'images, PyPI.
- [ ] La stratégie **Build validation** lance `azure-pipelines.yml` sur une PR de formation; le build exécute Flyway et les tests SQL et Python.
- [ ] Application GitHub Copilot installée et autorisée sur un poste type : accès GitHub, intégration Azure DevOps ou repli par le portail web, modèles offerts, MCP, plugins et automatisations.
- [ ] Hook désactivé dans la copie interne (`.github/hooks/garde-fous.json.disabled`).

## Liste de vérification du jour J

- [ ] Salle : prises, projecteur, Wi-Fi ou réseau filaire, tables mixtes formées.
- [ ] Poste de démo : [préparation du script de démo](script-demo.md#avant-de-commencer) faite.
- [ ] Coachs présentés, répartis par table.
- [ ] **11 h 45** : chaque table ouvre la copie Azure Repos et confirme que la base `brulerie_demo` a été créée par `provisionner-local.ps1`.
- [ ] **14 h** : répartissez les exercices par table et rappelez de ne jamais coller un jeton dans le clavardage.
- [ ] **15 h** : chaque table soumet sa PR Azure Repos, confirme le résultat de **Build validation** et laisse la PR ouverte pour la revue, sans fusionner.
- [ ] **15 h 30** : retour par table (ce qui a marché, ce qui a bloqué, ce qu'on adopte dès lundi).
- [ ] **16 h** : rappelez de révoquer les jetons de formation et de supprimer les `.env` locaux. Retirez les automatisations de démo.
