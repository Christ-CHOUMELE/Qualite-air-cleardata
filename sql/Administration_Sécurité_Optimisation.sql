-- ============================================================
-- Projet : Système de Surveillance ClearData
-- Auteur : Groupe B4  
-- CPI A1 CESI Lyon
-- ============================================================

-- ===============================================================================
-- Administration, Sécurité et Optimisation
-- ===============================================================================

-- ------------------------------------------------------------
-- Comptes utilisateurs et gestion des droits (DCL)
-- ------------------------------------------------------------

-- Création et attribution des droits pour l'administrateur
CREATE USER IF NOT EXISTS 'admin'@'localhost' IDENTIFIED BY 'AdminClearData2026!'; -- Crée l'utilisateur 'admin' en local avec son mot de passe, s'il n'existe pas déjà
GRANT ALL PRIVILEGES ON QualiteAir_ClearData.* TO 'admin'@'localhost';             -- Accorde tous les droits (lecture, écriture, modif, suppression) sur toutes les tables de la base

-- Création et attribution des droits pour l'utilisateur standard
CREATE USER IF NOT EXISTS 'user'@'localhost' IDENTIFIED BY 'UserLectureSeule!';    -- Crée l'utilisateur 'user' restreint avec son mot de passe dédié
GRANT SELECT ON QualiteAir_ClearData.* TO 'user'@'localhost';                      -- Autorise uniquement la lecture (SELECT) sur la base pour éviter toute altération des données

FLUSH PRIVILEGES;                                                                  -- Recharge les tables de droits internes de MySQL pour appliquer ces accès immédiatement


-- -----------------------------------------------------------
-- Optimisation des performances (Indexation)
-- ----------------------------------------------------------- 

-- Indexation pour accélérer les recherches temporelles
CREATE INDEX idx_date_mesure ON MESURE(date_mesure);                               -- Crée un index sur la colonne 'date_mesure' pour accélérer les requêtes de filtrage par date

-- Indexation pour accélérer le filtrage par type de polluant
CREATE INDEX idx_formule_gaz ON GAZ(formule_gaz);                                  -- Crée un index sur 'formule_gaz' pour accélérer les recherches et jointures ciblant un gaz spécifique


-- -------------------------------------------------------------
-- Manipulation courante des données (DML)
-- -------------------------------------------------------------

-- Exemple de MODIFICATION : Déclarer un capteur défaillant
UPDATE CAPTEUR                                                                     -- Indique que l'on va modifier des données existantes dans la table CAPTEUR
SET statut_capteur = FALSE                                                         -- Change la valeur de la colonne statut_capteur à FAUX (0) pour simuler une panne
WHERE id_capteur = 12;                                                             -- Filtre de sécurité : applique cette modification uniquement au capteur ayant l'ID 12

-- Exemple de SUPPRESSION : Nettoyage d'une mesure aberrante (valeur négative impossible)
DELETE FROM MESURE                                                                 -- Indique que l'on va supprimer une ou plusieurs lignes entières dans la table MESURE
WHERE valeur_ppm < 0;                                                              -- Filtre de nettoyage : cible uniquement les lignes où la concentration enregistrée est négative