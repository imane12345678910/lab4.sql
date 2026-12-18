-- ============================================================
-- Fichier 04 : Opérations DELETE et intégrité référentielle
-- (on utilise un auteur de test pour ne pas casser les autres données)
-- ============================================================

-- Données de test
INSERT INTO auteur (id, nom) VALUES (100, 'Auteur Test');
INSERT INTO ouvrage (id, titre, disponible, auteur_id) VALUES (100, 'Livre Test', TRUE, 100);

-- Stratégies : RESTRICT (défaut) / CASCADE / SET NULL

-- Contrainte RESTRICT : la suppression est refusée
-- ERREUR attendue : update or delete on table "auteur" violates foreign key constraint
DELETE FROM auteur WHERE id = 100;

-- Solution 1 : supprimer d'abord les ouvrages liés, puis l'auteur
DELETE FROM ouvrage WHERE auteur_id = 100;
DELETE FROM auteur  WHERE id = 100;

-- Suppression conditionnelle et sûre
-- Règle d'or : un SELECT COUNT(*) avec la même condition avant de supprimer
SELECT COUNT(*) FROM emprunt
WHERE date_retour < CURRENT_DATE - INTERVAL '1 year';

DELETE FROM emprunt
WHERE date_retour < CURRENT_DATE - INTERVAL '1 year';

-- Vérification
SELECT * FROM auteur ORDER BY id;
