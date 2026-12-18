-- ============================================================
-- Fichier 02 : Opérations INSERT avancées
-- ============================================================

-- Insertion simple d'un nouvel auteur
INSERT INTO auteur (id, nom) VALUES (1, 'Victor Hugo');

-- Insertion multiple d'ouvrages (plus performant qu'une requête par ligne)
INSERT INTO ouvrage (id, titre, disponible, auteur_id) VALUES
(1, 'Les Misérables', TRUE, 1),
(2, 'Le Dernier Jour d''un Condamné', TRUE, 1),
(3, 'Notre-Dame de Paris', FALSE, 1);

-- Resynchroniser les séquences après des insertions avec ID explicite
SELECT setval(pg_get_serial_sequence('auteur',  'id'), (SELECT MAX(id) FROM auteur));
SELECT setval(pg_get_serial_sequence('ouvrage', 'id'), (SELECT MAX(id) FROM ouvrage));

-- Clés primaires auto-incrémentées (PostgreSQL IDENTITY) : on n'indique pas l'ID
INSERT INTO auteur (nom) VALUES ('Albert Camus');

-- Récupération de l'ID généré
INSERT INTO auteur (nom) VALUES ('Jean-Paul Sartre') RETURNING id;

-- Contraintes et erreurs courantes
-- Cette requête échoue car l'auteur_id 99 n'existe pas
-- ERREUR attendue : insert or update on table "ouvrage" violates foreign key constraint
INSERT INTO ouvrage (id, titre, disponible, auteur_id)
VALUES (4, 'Livre Orphelin', TRUE, 99);

-- Vérification
SELECT * FROM auteur ORDER BY id;
SELECT * FROM ouvrage ORDER BY id;
