-- Fonction qui englobe les requêtes de peuplement de sensitivity_sensitivearea
-- à partir des données PNAO (pnao.raw_data + pnao.managed_areas)
--
-- Usage SQL :
--   SELECT populate_sensitive_areas_from_pnao();
--   -- ou avec transaction explicite :
--   BEGIN; SELECT populate_sensitive_areas_from_pnao(); COMMIT;

CREATE OR REPLACE FUNCTION pnao.populate_sensitive_areas_from_pnao()
RETURNS VOID
LANGUAGE plpgsql
AS $$
BEGIN
    -- 1. Marquer comme supprimées les zones sensibles existantes
    --    qui intersectent les aires gérées PNAO pour la même espèce
    UPDATE sensitivity_sensitivearea
    SET deleted = TRUE, date_update = NOW()
    FROM pnao.managed_areas
    WHERE st_intersects(sensitivity_sensitivearea.geom, managed_areas.geom)
      AND sensitivity_sensitivearea.species_id = managed_areas.species_id;

    -- 2. Insérer les nouvelles zones sensibles depuis les données brutes PNAO actives
    WITH areas AS (
        SELECT payload ->> 'actif'::TEXT                             AS actif
             , payload ->> 'aire_historique'::TEXT                   AS aire_historique
             , payload ->> 'cd_nom'::TEXT                            AS cd_nom
             , payload ->> 'code_aire'::TEXT                         AS code_aire
             , payload ->> 'code_dep'::TEXT                          AS code_dep
             , payload ->> 'code_zsm'::TEXT                          AS code_zsm
             , payload ->> 'date_modif'::TEXT                        AS date_modif
             , payload ->> 'equivalence_code_reseau'::TEXT           AS equivalence_code_reseau
             , payload ->> 'espece'::TEXT                            AS espece
             , st_setsrid(st_geomfromtext(payload ->> 'geom'), 2154) AS geom
             , payload ->> 'h_max'::TEXT                             AS h_max
             , payload ->> 'h_survol_ft'::TEXT                       AS h_survol_ft
             , payload ->> 'h_survol_m'::TEXT                        AS h_survol_m
             , payload ->> 'idcode_aire'::TEXT                       AS idcode_aire
             , payload ->> 'idespece'::TEXT                          AS idespece
             , payload ->> 'idsite'::TEXT                            AS idsite
             , payload ->> 'id_zsm_coeur'::TEXT                      AS id_zsm_coeur
             , payload ->> 'info_rap'::TEXT                          AS info_rap
             , payload ->> 'nom_aire'::TEXT                          AS nom_aire
             , payload ->> 'nom_latin'::TEXT                         AS nom_latin
             , payload ->> 'site'::TEXT                              AS site
             , payload ->> 'surface'::TEXT                           AS surface
             , payload ->> 'wkb_geometry'::TEXT                      AS wkb_geometry
             , updated_at                                            AS pnao_update_at
             , created_at                                            AS pnao_created_at
        FROM pnao.raw_data
        WHERE payload ->> 'actif'::TEXT = '1'
    )
    , compiled_areas AS (
        SELECT ROW_NUMBER() OVER () AS id, (st_dump(st_union(geom))).geom
        FROM areas
    )
    , data AS (
        SELECT NOW()               AS date_insert
             , NOW()               AS date_update
             , FALSE               AS deleted
             , TRUE                AS published
             , NOW()               AS publication_date
             , compiled_areas.geom  AS geom
             , species_id          AS species_id
             , structure_id        AS structure_id
             , description         AS description
             , contact             AS contact
             , ''                  AS eid
             , description_fr      AS description_fr
             , description_en      AS description_en
             , description_it      AS description_it
             , compiled_areas.geom  AS geom_buffered
        FROM compiled_areas
        JOIN pnao.managed_areas
          ON st_intersects(compiled_areas.geom, managed_areas.geom)
    )
    INSERT INTO sensitivity_sensitivearea (
        date_insert, date_update, deleted, published, publication_date, geom,
        species_id, structure_id, description, contact, eid, description_fr,
        description_en, description_it, geom_buffered
    )
    SELECT date_insert
         , date_update
         , deleted
         , published
         , publication_date
         , geom
         , species_id
         , structure_id
         , description
         , contact
         , eid
         , description_fr
         , description_en
         , description_it
         , geom_buffered
    FROM data;
END;
$$;

COMMENT ON FUNCTION pnao.populate_sensitive_areas_from_pnao() IS 'Function to disable (deleted =TRUE) areas and import up to date areas';
