-- ============================================================
-- Fichier 03 : Opérations UPDATE complexes
-- ============================================================

-- Préparation : un abonné et un emprunt en retard (pour les exemples)
INSERT INTO abonne (id, nom, email) VALUES (1, 'Amine Test', 'amine.test@example.com')
ON CONFLICT (id) DO NOTHING;
SELECT setval(pg_get_serial_sequence('abonne', 'id'), (SELECT MAX(id) FROM abonne));

INSERT INTO emprunt (ouvrage_id, abonne_id, date_emprunt, date_retour)
VALUES (2, 1, CURRENT_DATE - 30, CURRENT_DATE - 16);

-- 1) Update simple et ciblée : marquer un ouvrage comme disponible
UPDATE ouvrage
SET disponible = TRUE
WHERE id = 3;

-- 2) Update avec calculs et fonctions : prolonger les emprunts en retard
-- Toujours tester avec un SELECT identique avant l'exécution
SELECT * FROM emprunt WHERE date_retour < CURRENT_DATE;

UPDATE emprunt
SET date_retour = CURRENT_DATE + INTERVAL '7 days'
WHERE date_retour < CURRENT_DATE;

-- 3) Update multi-tables (sous-requête) :
-- marquer comme indisponibles les ouvrages ayant un emprunt actif
SELECT o.id FROM ouvrage o
WHERE EXISTS (
    SELECT 1 FROM emprunt e
    WHERE e.ouvrage_id = o.id AND e.date_retour >= CURRENT_DATE
);

UPDATE ouvrage o
SET disponible = FALSE
WHERE EXISTS (
    SELECT 1 FROM emprunt e
    WHERE e.ouvrage_id = o.id
      AND e.date_retour >= CURRENT_DATE
);

-- Vérification
SELECT id, titre, disponible FROM ouvrage ORDER BY id;
