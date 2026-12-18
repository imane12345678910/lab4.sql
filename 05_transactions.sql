-- ============================================================
-- Fichier 05 : Transactions, rollbacks et conflits de concurrence
-- ============================================================

-- 1) Transaction de base (atomicité) : tout réussit ou rien
BEGIN TRANSACTION;

INSERT INTO abonne (id, nom, email)
VALUES (2, 'Jean Dupont', 'jean.dupont@example.com');

INSERT INTO emprunt (ouvrage_id, abonne_id, date_emprunt, date_retour)
VALUES (3, 2, CURRENT_DATE, CURRENT_DATE + INTERVAL '14 days');

UPDATE ouvrage SET disponible = FALSE WHERE id = 3;

COMMIT;

-- 2) ROLLBACK : annuler les modifications
BEGIN;
UPDATE ouvrage SET disponible = FALSE WHERE id = 1;
SELECT id, disponible FROM ouvrage WHERE id = 1;   -- FALSE (visible dans cette session)
ROLLBACK;
SELECT id, disponible FROM ouvrage WHERE id = 1;   -- retour à la valeur initiale

-- 3) Niveaux d'isolation (PostgreSQL)
BEGIN;
SET TRANSACTION ISOLATION LEVEL READ COMMITTED;     -- défaut
-- SET TRANSACTION ISOLATION LEVEL REPEATABLE READ;
-- SET TRANSACTION ISOLATION LEVEL SERIALIZABLE;    -- le plus strict
SHOW transaction_isolation;
COMMIT;

-- 4) Exemple de DEADLOCK (nécessite DEUX sessions / deux onglets)
-- Session A :
--   BEGIN;
--   UPDATE ouvrage SET disponible = FALSE WHERE id = 1;
--   -- (puis, après la session B) :
--   UPDATE ouvrage SET disponible = FALSE WHERE id = 2;   -- attend le verrou sur id=2
--
-- Session B :
--   BEGIN;
--   UPDATE ouvrage SET disponible = FALSE WHERE id = 2;
--   UPDATE ouvrage SET disponible = FALSE WHERE id = 1;   -- attend le verrou sur id=1
--
-- => Le SGBDR détecte le deadlock et annule l'une des transactions.
-- Bonne pratique : accéder aux tables/lignes dans le même ordre, transactions courtes.
