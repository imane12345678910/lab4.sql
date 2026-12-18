# Lab 4 : Opérations CRUD avancées (SQL)

Laboratoire pratique de la plateforme **MLIAEdu** sur la manipulation avancée des données
dans une base relationnelle : `INSERT`, `UPDATE`, `DELETE`, intégrité référentielle,
transactions, gestion de la concurrence et optimisation.

Le cas d'étude est un **système de bibliothèque**.

## Objectifs d'apprentissage

- Maîtriser `INSERT`, `UPDATE` et `DELETE` dans des contextes réels
- Comprendre et appliquer l'intégrité référentielle (clés étrangères)
- Gérer le cycle de vie des transactions : `COMMIT`, `ROLLBACK`, niveaux d'isolation
- Optimiser les opérations massives
- Diagnostiquer les conflits de concurrence (verrous, deadlocks)

## Modèle relationnel

| Table | Colonnes |
|-------|----------|
| `AUTEUR` | `id` (PK), `nom` |
| `OUVRAGE` | `id` (PK), `titre`, `disponible`, `auteur_id` (FK → AUTEUR) |
| `ABONNE` | `id` (PK), `nom`, `email` (UNIQUE) |
| `EMPRUNT` | `ouvrage_id` (FK), `abonne_id` (FK), `date_emprunt`, `date_retour` |

```
AUTEUR (1) ----< (N) OUVRAGE
OUVRAGE (1) ----< (N) EMPRUNT
ABONNE (1) ----< (N) EMPRUNT
```

Stratégies de suppression choisies : `AUTEUR → OUVRAGE` en `RESTRICT`,
`OUVRAGE → EMPRUNT` et `ABONNE → EMPRUNT` en `CASCADE`.

## Structure du dépôt

| Fichier | Contenu |
|---------|---------|
| `01_schema.sql` | Création des 4 tables et des contraintes |
| `02_insert.sql` | INSERT simple/multiple, clés auto-incrémentées, `RETURNING`, erreur de FK |
| `03_update.sql` | UPDATE ciblé, avec calculs/fonctions, avec sous-requête `EXISTS` |
| `04_delete.sql` | DELETE, RESTRICT, suppression conditionnelle et sûre |
| `05_transactions.sql` | `BEGIN`/`COMMIT`/`ROLLBACK`, niveaux d'isolation, exemple de deadlock |
| `06_optimisation.sql` | Insertions massives, index, mises à jour en lots |
| `07_exercice_emprunt.sql` | Exercice : emprunter un livre (bloc `DO $$`) |
| `08_exercice_retour.sql` | Exercice : retourner un livre + variante avec colonne `statut` |
| `09_contraintes_fk.sql` | `ON DELETE CASCADE`, `RESTRICT`, vérification des contraintes |

## Prérequis

- PostgreSQL 13 ou plus récent
- Un client SQL (psql, DBeaver ou pgAdmin)

## Utilisation

Créer une base puis exécuter les scripts **dans l'ordre numérique** :

```bash
createdb bibliotheque
for f in 0*.sql; do psql -d bibliotheque -f "$f"; done
```

> Certaines requêtes provoquent volontairement une erreur (violation de clé étrangère
> dans `02` et `04`) pour illustrer l'intégrité référentielle. Les erreurs attendues
> sont indiquées en commentaire.

## Remarques

- Dans un bloc `DO $$ ... $$` de PostgreSQL, les commandes `BEGIN TRANSACTION`, `COMMIT`
  et `ROLLBACK` ne sont pas autorisées : le bloc est atomique et ses modifications sont
  annulées automatiquement en cas d'exception. Les exercices 07 et 08 en tiennent compte.
- Le script de retour (08) cherche l'emprunt sans condition sur la date, afin qu'un livre
  rendu en retard puisse aussi être retourné.
- Toujours tester un `UPDATE`/`DELETE` avec un `SELECT` équivalent avant de l'exécuter.
