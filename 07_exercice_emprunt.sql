-- ============================================================
-- Fichier 07 : Exercice pratique - Gestion d'un emprunt complet
-- ============================================================
-- NB : dans un bloc DO de PostgreSQL, BEGIN TRANSACTION / COMMIT / ROLLBACK
-- ne sont pas autorisés. Le bloc entier est déjà atomique : en cas
-- d'exception, toutes ses modifications sont annulées automatiquement.

-- Préparation (remettre l'ouvrage 1 dans l'état initial)
DELETE FROM emprunt WHERE ouvrage_id = 1;
UPDATE ouvrage SET disponible = TRUE WHERE id = 1;

DO $$
DECLARE
    v_ouvrage_id INT := 1;
    v_abonne_id  INT := 1;
    v_disponible BOOLEAN;
    v_nb_emprunts INT;
BEGIN
    -- 1. Vérifier que l'ouvrage existe et est disponible (verrouillage de la ligne)
    SELECT disponible INTO v_disponible
    FROM ouvrage WHERE id = v_ouvrage_id FOR UPDATE;

    IF v_disponible IS NULL THEN
        RAISE EXCEPTION 'Ouvrage inexistant';
    END IF;
    IF NOT v_disponible THEN
        RAISE EXCEPTION 'Ouvrage non disponible';
    END IF;

    -- 2. Vérifier que l'abonné existe et n'a pas dépassé sa limite d'emprunts
    IF NOT EXISTS (SELECT 1 FROM abonne WHERE id = v_abonne_id) THEN
        RAISE EXCEPTION 'Abonné inexistant';
    END IF;

    SELECT COUNT(*) INTO v_nb_emprunts
    FROM emprunt
    WHERE abonne_id = v_abonne_id AND date_retour >= CURRENT_DATE;

    IF v_nb_emprunts >= 5 THEN
        RAISE EXCEPTION 'Limite de 5 emprunts atteinte';
    END IF;

    -- 3. Marquer l'ouvrage comme non disponible
    UPDATE ouvrage SET disponible = FALSE WHERE id = v_ouvrage_id;

    -- 4. Créer l'enregistrement d'emprunt
    INSERT INTO emprunt (ouvrage_id, abonne_id, date_emprunt, date_retour)
    VALUES (v_ouvrage_id, v_abonne_id, CURRENT_DATE, CURRENT_DATE + INTERVAL '14 days');

    -- 5. Fin du bloc = commit automatique
    RAISE NOTICE 'Emprunt réussi pour l''ouvrage %', v_ouvrage_id;
EXCEPTION
    WHEN OTHERS THEN
        -- Les modifications du bloc sont annulées automatiquement
        RAISE NOTICE 'Erreur : %', SQLERRM;
END;
$$;

-- ---------- Testez le scénario ----------
-- Test 1 : relancer le bloc DO ci-dessus => "Ouvrage non disponible"
--          (le livre est déjà emprunté)
--
-- Test 2 : abonné ayant déjà 5 emprunts actifs
--   INSERT INTO abonne (id, nom, email) VALUES (3, 'Abonne Cinq', 'cinq@example.com');
--   INSERT INTO emprunt (ouvrage_id, abonne_id, date_emprunt, date_retour)
--   SELECT id, 3, CURRENT_DATE, CURRENT_DATE + 14 FROM ouvrage WHERE id IN (2,3,101,102,103);
--   UPDATE ouvrage SET disponible = TRUE WHERE id = 1;
--   -- puis relancer le bloc DO avec  v_abonne_id INT := 3;  => "Limite de 5 emprunts atteinte"
--
-- Test 3 : vérifier que les données restent cohérentes après les erreurs
SELECT id, titre, disponible FROM ouvrage ORDER BY id;
SELECT * FROM emprunt ORDER BY id;
