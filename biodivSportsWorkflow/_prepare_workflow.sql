BEGIN;

-- Vue de travail, non utilisée par le workflow

DROP VIEW IF EXISTS pnao.v_json_view;
CREATE VIEW pnao.v_json_view
AS
SELECT
    payload ->> 'actif'::TEXT AS actif
    , payload ->> 'aire_historique'::TEXT AS aire_historique
    , payload ->> 'cd_nom'::TEXT AS cd_nom
    , payload ->> 'code_aire'::TEXT AS code_aire
    , payload ->> 'code_dep'::TEXT AS code_dep
    , payload ->> 'code_zsm'::TEXT AS code_zsm
    , payload ->> 'date_modif'::TEXT AS date_modif
    , payload ->> 'equivalence_code_reseau'::TEXT AS equivalence_code_reseau
    , payload ->> 'espece'::TEXT AS espece
    , st_setsrid(st_geomfromtext(payload ->> 'geom'), 2154) AS geom
    , payload ->> 'h_max'::TEXT AS h_max
    , payload ->> 'h_survol_ft'::TEXT AS h_survol_ft
    , payload ->> 'h_survol_m'::TEXT AS h_survol_m
    , payload ->> 'idcode_aire'::TEXT AS idcode_aire
    , payload ->> 'idespece'::TEXT AS idespece
    , payload ->> 'idsite'::TEXT AS idsite
    , payload ->> 'id_zsm_coeur'::TEXT AS id_zsm_coeur
    , payload ->> 'info_rap'::TEXT AS info_rap
    , payload ->> 'nom_aire'::TEXT AS nom_aire
    , payload ->> 'nom_latin'::TEXT AS nom_latin
    , payload ->> 'site'::TEXT AS site
    , payload ->> 'surface'::TEXT AS surface
    , payload ->> 'wkb_geometry'::TEXT AS wkb_geometry
    , updated_at AS pnao_update_at
    , created_at AS pnao_created_at
FROM pnao.raw_data;

-- Table de gestion des zonages

DROP TABLE IF EXISTS pnao.managed_areas;
CREATE TABLE pnao.managed_areas
(
    id SERIAL PRIMARY KEY,
    species_id INTEGER REFERENCES sensitivity_species,
    name VARCHAR,
    contact TEXT,
    description TEXT,
    description_en TEXT,
    description_it TEXT,
    description_fr TEXT,
    geom GEOMETRY (POLYGON, 2154),
    structure_id INTEGER REFERENCES authent_structure
);

CREATE INDEX ON pnao.managed_areas USING gist (geom);

--TRUNCATE pnao.managed_areas RESTART IDENTITY;

-- Intégration des zones géographiques à administrer

INSERT INTO pnao.managed_areas (species_id, name, geom)
SELECT sp.id, 'Alpes', st_buffer(st_union(geom), 10000) AS geom
FROM sensitivity_species sp
, ref_geo.l_areas la
WHERE
    category = 1
    AND sp.name = 'Gypaète barbu'
    AND la.area_code IN (
    -- PACA
        '04', '05', '06', '13', '83', '84',
        -- Rhône-Alpes (historique)
        '01', '07', '26', '38', '42', '43', '69', '73', '74'
    )
    AND la.id_type
    = (SELECT id_type FROM ref_geo.bib_areas_types WHERE type_code = 'DEP')
GROUP BY 1
;

UPDATE pnao.managed_areas
SET
    description
    = '<p>Le Gypaète barbu est une espèce très sensible au dérangement tout au long du cycle de reproduction.</p>
<p>Dans les Alpes, la population est en installation suite aux réintroductions débutées en 1987. Le nombre de couples présent est encore faible.</p>
<p>Les Zone de Sensibilité Majeure (ZSM) Gypaète barbu sont désignées avec les acteurs locaux.</p>
<p><b>Vous visualisez les Zones cœur, toutes les activités sont à proscrire pendant la période sensible (du 1/11 au 31/08).</b></p>
<p>Attention aux autres réglementations (Parcs nationaux, Réserves naturelles…) qui s’imposent aux zones Gypaètes.</p>'
    , description_fr
    = '<p>Le Gypaète barbu est une espèce très sensible au dérangement tout au long du cycle de reproduction.</p>
<p>Dans les Alpes, la population est en installation suite aux réintroductions débutées en 1987. Le nombre de couples présent est encore faible.</p>
<p>Les Zone de Sensibilité Majeure (ZSM) Gypaète barbu sont désignées avec les acteurs locaux.</p>
<p><b>Vous visualisez les Zones cœur, toutes les activités sont à proscrire pendant la période sensible (du 1/11 au 31/08).</b></p>
<p>Attention aux autres réglementations (Parcs nationaux, Réserves naturelles…) qui s’imposent aux zones Gypaètes.</p>'
    , description_en
    = '<p>The bearded vulture is a species that is highly sensitive to disturbance throughout its breeding cycle.</p>
<p>In the Alps, the population is becoming established following reintroductions that began in 1987. The number of pairs present is still low.</p>
<p>The bearded vulture High Sensitivity Zones (HSZs) are designated in consultation with local stakeholders. </p>
<p><b>You are viewing the core zones; all activities are prohibited during the sensitive period (from 1 November to 31 August).</b></p>
<p>Please be aware of other regulations (National Parks, Nature Reserves, etc.) that apply to Bearded Vulture zones.</p>'
    , description_it
    = '<p>Il gipeto barbuto è una specie molto sensibile ai disturbi durante l’intero ciclo riproduttivo.</p>
<p>Nelle Alpi, la popolazione si sta stabilizzando a seguito delle reintroduzioni avviate nel 1987. Il numero di coppie presenti è ancora esiguo.</p>
<p>Le Zone di Maggiore Sensibilità (ZSM) per il gipeto barbuto sono individuate in collaborazione con gli attori locali. </p>
<p><b>State visualizzando le zone centrali; tutte le attività sono vietate durante il periodo sensibile (dal 1° novembre al 31 agosto).</b></p>
<p>Prestare attenzione alle altre normative (Parchi nazionali, Riserve naturali…) applicabili alle zone del gipeto.</p>'
    , contact = '<p>Asters - CEN74<br>
gypaete.pna@cen-haute-savoie.org<br>
06.46.37.56.82</p>'
    , structure_id
    = (SELECT id FROM authent_structure WHERE name LIKE 'Asters-CEN74')
WHERE managed_areas.name LIKE 'Alpes';


INSERT INTO pnao.managed_areas (species_id, name, geom)
SELECT sp.id, 'Corse', st_buffer(st_union(geom), 10000) AS geom
FROM sensitivity_species sp
, ref_geo.l_areas la
WHERE
    category = 1
    AND sp.name = 'Gypaète barbu'
    AND la.area_code IN (
    -- Corse
        '2A', '2B'
    )
    AND la.id_type
    = (SELECT id_type FROM ref_geo.bib_areas_types WHERE type_code = 'DEP')
GROUP BY 1
;


UPDATE pnao.managed_areas
SET
    description
    = '<p>Le Gypaète barbu est une espèce menacée en Corse. Elle est sensible au dérangement en période de reproduction. Tous les acteurs locaux se mobilisent pour sauver le gypaète. Ils s’engagent à respecter les Zones de Sensibilité Majeure (ZSM).</p>
<p>Vous visualisez les zones cœur des ZSM, où toutes les activités sont à proscrire du 01/11 au 15/08. Merci de ne pas pénétrer dans ces zones durant cette période.<p>'
    , description_fr
    = '<p>Le Gypaète barbu est une espèce menacée en Corse. Elle est sensible au dérangement en période de reproduction. Tous les acteurs locaux se mobilisent pour sauver le gypaète. Ils s’engagent à respecter les Zones de Sensibilité Majeure (ZSM).</p>
<p>Vous visualisez les zones cœur des ZSM, où toutes les activités sont à proscrire du 01/11 au 15/08. Merci de ne pas pénétrer dans ces zones durant cette période.<p>'
    , description_en
    = '<p>The bearded vulture is an endangered species in Corsica. It is sensitive to disturbance during the breeding season. All local stakeholders are working together to save the bearded vulture. They are committed to respecting the High Sensitivity Zones (ZSM).</p>
<p>You are viewing the core areas of the ZSMs, where all activities are prohibited from 1 November to 15 August. Please do not enter these areas during this period.<p>'
    , description_it
    = '<p>Il gipeto barbuto è una specie minacciata in Corsica. È sensibile ai disturbi durante il periodo riproduttivo. Tutti gli attori locali si stanno mobilitando per salvare il gipeto. Si impegnano a rispettare le Zone di Maggiore Sensibilità (ZSM).</p>
<p>Qui potete visualizzare le zone centrali delle ZSM, dove tutte le attività sono vietate dal 1° novembre al 15 agosto. Si prega di non accedere a queste zone durante tale periodo.<p>'
    , contact = '<p>Jean-François SEGUIN - Parc Naturel Régional de Corse<br>
jfseguin@pnr.corsica</p>'
    , structure_id
    = (SELECT id FROM authent_structure WHERE name LIKE 'PNR de Corse')
WHERE managed_areas.name LIKE 'Corse';

COMMIT;
