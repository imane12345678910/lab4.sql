-- ============================================================
-- Fichier 08 : Exercice pratique - Retour d'un livre
-- ============================================================

DO $$
DECLARE
    v_ouvrage_id INT := 1;
    v_abonne_id  INT := 1;
    v_emprunt_id INT;
    v_date_retour DATE;
BEGIN
    -- 1. Trouver l'emprunt actif
    --    (sans filtre sur la date : un livre en retard doit pouvoir être retourné)
    SELECT id, date_retour INTO v_emprunt_id, v_date_retour
    FROM emprunt
    WHERE ouvrage_id = v_ouvrage_id AND abonne_id = v_abonne_id
    ORDER BY date_emprunt DESC
    LIMIT 1;

    IF v_emprunt_id IS NULL THEN
        RAISE EXCEPTION 'Aucun emprunt actif trouvé';
    END IF;

    -- 2. Gérer le retard (on pourrait insérer dans une table AMENDE)
    IF CURRENT_DATE > v_date_retour THEN
        RAISE NOTICE 'Retour en retard de % jours', CURRENT_DATE - v_date_retour;
    END IF;

    -- 3. Supprimer l'emprunt (ou mettre à jour un statut)
    DELETE FROM emprunt WHERE id = v_emprunt_id;

    -- 4. Remettre l'ouvrage en disponibilité
    UPDATE ouvrage SET disponible = TRUE WHERE id = v_ouvrage_id;

    -- 5. Fin du bloc = commit automatique
    RAISE NOTICE 'Retour enregistré pour l''ouvrage %', v_ouvrage_id;
EXCEPTION
    WHEN OTHERS THEN
        RAISE NOTICE 'Erreur lors du retour : %', SQLERRM;
END;
$$;

SELECT id, titre, disponible FROM ouvrage WHERE id = 1;

-- ============================================================
-- Réflexion du cours : garder un historique avec une colonne "statut"
-- plutôt que de supprimer l'emprunt
-- ============================================================
ALTER TABLE emprunt ADD COLUMN IF NOT EXISTS statut VARCHAR(10) NOT NULL DEFAULT 'EN_COURS';

-- Version avec statut (à tester après avoir ré-emprunté l'ouvrage 1 via le fichier 07)
-- DO $$
-- DECLARE
--     v_ouvrage_id INT := 1;
--     v_abonne_id  INT := 1;
-- BEGIN
--     UPDATE emprunt SET statut = 'RETURNED'
--     WHERE ouvrage_id = v_ouvrage_id AND abonne_id = v_abonne_id AND statut = 'EN_COURS';
--     IF NOT FOUND THEN
--         RAISE EXCEPTION 'Aucun emprunt actif trouvé';
--     END IF;
--     UPDATE ouvrage SET disponible = TRUE WHERE id = v_ouvrage_id;
--     RAISE NOTICE 'Retour enregistré pour l''ouvrage %', v_ouvrage_id;
-- END;
-- $$;
