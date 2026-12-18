-- ============================================================
-- Fichier 06 : Optimisation des opérations CRUD
-- ============================================================

-- Insertions massives : une seule requête multi-lignes
INSERT INTO ouvrage (id, titre, disponible, auteur_id) VALUES
(101, 'Titre 1', TRUE,  1),
(102, 'Titre 2', TRUE,  2),
(103, 'Titre 3', FALSE, 1);
-- Pour de très gros volumes : COPY (PostgreSQL) ou LOAD DATA (MySQL)

-- Index et écritures : créer les index APRÈS le chargement massif
CREATE INDEX idx_ouvrage_auteur ON ouvrage(auteur_id);
CREATE INDEX idx_emprunt_abonne ON emprunt(abonne_id);

-- Mise à jour en lots (on annule avec ROLLBACK pour garder les données intactes)
BEGIN;
UPDATE ouvrage SET disponible = FALSE WHERE id BETWEEN 1 AND 1000;
UPDATE ouvrage SET disponible = FALSE WHERE id BETWEEN 1001 AND 2000;
SELECT COUNT(*) AS non_disponibles FROM ouvrage WHERE disponible = FALSE;
ROLLBACK;

-- Surveiller le plan d'exécution
EXPLAIN SELECT * FROM ouvrage WHERE auteur_id = 1;
