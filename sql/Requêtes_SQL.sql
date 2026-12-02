-- ============================================================
-- Projet : Système de Surveillance ClearData
-- Auteur : Groupe B4  
-- CPI A1 CESI Lyon
-- ============================================================

-- ================================================
-- Requêtes SQL
-- ================================================

-- ------------------------------------
-- vérification des données   
-- ------------------------------------
SELECT count(*) from personnel;
SELECT count(*) from rapport;
SELECT count(*) from mesure;

-- ------------------------------------------------
-- Requête 1 : Liste de l'ensemble des agences
-- ------------------------------------------------
SELECT nom_agence, adresse_agence     -- Sélectionne les colonnes du nom et de l'adresse
FROM AGENCE;                          -- À partir de la table principale AGENCE

-- -------------------------------------------------------------------------------------
-- Requête 2 : Liste de l'ensemble du personnel technique de l'agence de Bordeaux
-- -------------------------------------------------------------------------------------
SELECT p.nom_personnel, p.prenom_personnel                  -- Affiche uniquement le nom et prénom de l'employé
FROM PERSONNEL p                                            -- Part de la table principale des employés (alias 'p')
JOIN AGENT_TECHNIQUE at ON p.id_personnel = at.id_personnel -- Valide que l'employé appartient à la classe technique
JOIN AGENCE a ON p.id_agence = a.id_agence                  -- Fait le lien avec l'agence dans laquelle il travaille
JOIN VILLE v ON a.id_ville = v.id_ville                     -- Fait le lien avec la ville où se situe cette agence
WHERE v.nom_ville = 'Bordeaux';                             -- Applique le filtre géographique sur Bordeaux

-- --------------------------------------------------
-- Requête 3 : Nombre total de capteurs déployés
-- --------------------------------------------------
SELECT COUNT(id_capteur) AS total_capteurs -- Compte le nombre d'identifiants et renomme l'affichage (AS)
FROM CAPTEUR;                              -- En cherchant directement dans la table capteur

-- -------------------------------------------------------------
-- Requête 4 : Liste des rapports publiés entre 2018 et 2022
-- -------------------------------------------------------------
SELECT titre_rapport, date_publication                        -- Extrait les informations de titre et de date
FROM RAPPORT                                                  -- Depuis la table rapport
WHERE date_publication BETWEEN '2018-01-01' AND '2022-12-31'; -- Filtre les dates incluses dans cet intervalle précis

-- -------------------------------------------------------------------------------
-- Requête 5 : CH4 en Île-de-France, Bretagne et Occitanie en mai et juin 2023
-- -------------------------------------------------------------------------------
SELECT m.valeur_ppm, m.date_mesure, r.nom_region                 -- Projette la valeur relevée, la date et la région
FROM MESURE m                                                    -- Démarre de la table des relevés scientifiques
JOIN CAPTEUR c ON m.id_capteur = c.id_capteur                    -- Identifie quel capteur physique a pris cette mesure
JOIN GAZ g ON c.id_gaz = g.id_gaz                                -- Trouve le type de gaz paramétré sur ce capteur
JOIN VILLE v ON c.id_ville = v.id_ville                          -- Identifie la ville d'installation du capteur
JOIN REGION r ON v.id_region = r.id_region                       -- Remonte jusqu'à la région rattachée à cette ville
WHERE g.formule_gaz = 'CH4'                                      -- 1er filtre : isole uniquement les relevés de méthane
  AND r.nom_region IN ('Ile-de-France', 'Bretagne', 'Occitanie') -- 2ème filtre : isole la liste spécifique de régions
  AND m.date_mesure BETWEEN '2023-05-01' AND '2023-06-30';       -- 3ème filtre : isole la période ciblée (mai-juin)

-- ----------------------------------------------------------------------------------------
-- Requête 6 : Noms des agents techniques maintenant des capteurs concernant les GESI
-- ----------------------------------------------------------------------------------------
SELECT DISTINCT p.nom_personnel                             -- Sélectionne le nom et supprime les doublons (DISTINCT)
FROM PERSONNEL p                                            -- Part de la table de base des ressources humaines
JOIN AGENT_TECHNIQUE at ON p.id_personnel = at.id_personnel -- Confirme le statut technique de l'agent
JOIN MAINTIENT mt ON at.id_personnel = mt.id_personnel      -- Interroge la table de liaison de maintenance (MLD)
JOIN CAPTEUR c ON mt.id_capteur = c.id_capteur              -- Cible le capteur spécifique qui a été réparé
JOIN GAZ g ON c.id_gaz = g.id_gaz                           -- Identifie la nature du gaz lu par ce capteur
WHERE g.type_gaz = 'GESI';                                  -- Filtre pour ne garder que la catégorie industrielle

-- ----------------------------------------------------------------------------------
-- Requête 7 : Titres et dates des rapports concernant des concentrations de NH3
-- ----------------------------------------------------------------------------------
SELECT DISTINCT r.titre_rapport, r.date_publication -- Affiche le rapport sans l'afficher 2 fois si le gaz y est répété
FROM RAPPORT r                                      -- Démarre la recherche depuis les documents publiés
JOIN CONTIENT ct ON r.id_rapport = ct.id_rapport    -- Traverse la table de liaison du contenu éditorial
JOIN MESURE m ON ct.id_mesure = m.id_mesure         -- Récupère la ligne de la mesure intégrée dans ce document
JOIN CAPTEUR c ON m.id_capteur = c.id_capteur       -- Retrouve le capteur physique à l'origine de la mesure
JOIN GAZ g ON c.id_gaz = g.id_gaz                   -- Remonte jusqu'au paramétrage du gaz du capteur
WHERE g.formule_gaz = 'NH3';                        -- Ne conserve que la chaîne de liens menant à l'ammoniac