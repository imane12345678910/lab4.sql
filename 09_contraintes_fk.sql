-- ============================================================
-- Fichier 09 : Gestion des contraintes et dépendances (clés étrangères)
-- ============================================================

-- Exemple de définition avec CASCADE (table de démonstration)
DROP TABLE IF EXISTS ouvrage_demo;
CREATE TABLE ouvrage_demo (
    id         INT PRIMARY KEY,
    titre      VARCHAR(255),
    disponible BOOLEAN,
    auteur_id  INT,
    CONSTRAINT fk_auteur_demo FOREIGN KEY (auteur_id)
        REFERENCES auteur(id) ON DELETE CASCADE ON UPDATE CASCADE
);

-- Démonstration de ON DELETE CASCADE : supprimer l'auteur supprime ses livres
INSERT INTO auteur (id, nom) VALUES (200, 'Auteur Cascade');
INSERT INTO ouvrage_demo VALUES (1, 'Livre A', TRUE, 200), (2, 'Livre B', TRUE, 200);

SELECT * FROM ouvrage_demo;
DELETE FROM auteur WHERE id = 200;       -- Solution 2 : les ouvrages sont supprimés automatiquement
SELECT * FROM ouvrage_demo;              -- vide

DROP TABLE ouvrage_demo;

-- Résumé des stratégies choisies pour la bibliothèque :
--   AUTEUR  -> OUVRAGE : ON DELETE RESTRICT (on ne supprime pas un auteur qui a des livres)
--   OUVRAGE -> EMPRUNT : ON DELETE CASCADE  (livre retiré => emprunts annulés)
--   ABONNE  -> EMPRUNT : ON DELETE CASCADE  (abonné résilié => emprunts annulés)

-- Vérifier les contraintes existantes
SELECT conname, conrelid::regclass AS table_source, confrelid::regclass AS table_cible,
       confdeltype AS on_delete  -- a = no action, r = restrict, c = cascade, n = set null
FROM pg_constraint
WHERE contype = 'f' AND connamespace = 'public'::regnamespace;
