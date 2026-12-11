---
name: azure-devops-workitem
description: Point de départ de l'atelier pour intégrer les éléments de travail Azure DevOps.
---

# Élément de travail Azure Boards

TODO-ATELIER : complétez la description pour déclencher le skill quand une demande cite un élément de travail Azure DevOps (p. ex. `AB#42`) ou demande d'y consigner un résultat. Le script `azure-devops-workitem.ps1` et ses tests sont fournis.

## Comportement à définir

- TODO-ATELIER : donnez un exemple `-Action Lire` et précisez quels champs résumer pour planifier le travail.
- TODO-ATELIER : donnez un exemple `-Action Commenter`. Faites valider le texte et obtenir une confirmation explicite avant tout envoi réel.
- TODO-ATELIER : documentez le mode `-Simulation` et les erreurs 401, 403 et 404. Vérifiez les deux actions avec l'élément fictif 42 (scénario ATL-2), sans appel réseau.

Seul le script lit `ADO_ORG_URL`, `ADO_PROJET` et `ADO_PAT` dans `.env`. N'ouvrez jamais `.env` et ne demandez jamais le jeton. Ce skill travaille sur les éléments de travail; il ne crée ni ne fusionne une PR.
