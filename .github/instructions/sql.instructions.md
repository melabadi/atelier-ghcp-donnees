---
applyTo: "**/*.sql"
---

# Conventions T-SQL

<!--
TODO-ATELIER (étape 1) : complétez ce fichier avec GitHub Copilot.
Il est chargé automatiquement dès qu'un fichier .sql est lu ou modifié.
Les conventions générales du dépôt sont déjà dans .github/copilot-instructions.md : ne les répétez pas.
Solution de référence : branche etape-1.
-->

## Nommage

- Identifiants en français, sans accents, en snake_case : `dw.vente`, `date_vente`, `id_client`.
- Toujours qualifier par le schéma (`dw.client`, jamais `client`).
- TODO-ATELIER : préfixes des contraintes (clé primaire, étrangère, unicité, vérification, défaut), des index, des vues et des procédures. Inspirez-vous de `migrations/V3__creer_tables_dw.sql`.

## En-tête de fichier

- TODO-ATELIER : quelles lignes chaque fichier SQL doit-il porter en tête (nom, objet, billet)? Donnez un exemple.

## Migrations Flyway

- TODO-ATELIER : quand utiliser `V<n>__` plutôt que `R__`, avec `CREATE OR ALTER`; usage de `GO`.

## Idempotence et transactions

- TODO-ATELIER : comment éviter les doublons à la relance d'un chargement; gabarit `XACT_ABORT`, `TRY/CATCH`, `ROLLBACK`, `THROW`; conversions avec `TRY_CONVERT`.

## Style

- TODO-ATELIER : `SELECT *`, casse des mots-clés, jointures, littéraux Unicode `N'...'`.

## Tests

- TODO-ATELIER : emplacement et nom des tests, `THROW 50xxx`, transaction annulée, déterminisme.
