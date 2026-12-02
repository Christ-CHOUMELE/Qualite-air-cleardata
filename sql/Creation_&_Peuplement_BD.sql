-- ============================================================
-- Projet : Système de Surveillance ClearData
-- Auteur : Groupe B4  
-- CPI A1 CESI Lyon
-- ============================================================

-- ===========================================
-- Réinitialisation de la base pour les tests
-- ===========================================
DROP DATABASE IF EXISTS QualiteAir_ClearData;
CREATE DATABASE QualiteAir_ClearData;
USE QualiteAir_ClearData;

-- ==========================================
-- 1. MODULE GÉOGRAPHIQUE
-- ==========================================
CREATE TABLE REGION (
    id_region INT AUTO_INCREMENT PRIMARY KEY,
    nom_region VARCHAR(100) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE VILLE (
    id_ville INT AUTO_INCREMENT PRIMARY KEY,
    nom_ville VARCHAR(100) NOT NULL,
    id_region INT NOT NULL,
    FOREIGN KEY (id_region) REFERENCES REGION(id_region)
) ENGINE=InnoDB;

-- ==========================================
-- 2. STRUCTURE ORGANISATIONNELLE
-- ==========================================
CREATE TABLE AGENCE (
    id_agence INT AUTO_INCREMENT PRIMARY KEY,
    nom_agence VARCHAR(100) NOT NULL,
    adresse_agence VARCHAR(255) NOT NULL,
    id_ville INT NOT NULL,
    FOREIGN KEY (id_ville) REFERENCES VILLE(id_ville)
) ENGINE=InnoDB;

-- ==========================================
-- 3. MODULE RESSOURCES HUMAINES (Héritage)
-- ==========================================
-- Table mère : Attributs communs à tous les employés
CREATE TABLE PERSONNEL (
    id_personnel INT AUTO_INCREMENT PRIMARY KEY,
    nom_personnel VARCHAR(100) NOT NULL,
    prenom_personnel VARCHAR(100) NOT NULL,
    date_naissance DATE NOT NULL,
    date_embauche DATE NOT NULL,
    adresse_personnel VARCHAR(255) NOT NULL,
    id_agence INT NOT NULL, -- Relation (1,1) "Emploie"
    FOREIGN KEY (id_agence) REFERENCES AGENCE(id_agence)
) ENGINE=InnoDB;

-- Table fille 1 : Chef d'agence
CREATE TABLE CHEF_AGENCE (
    id_personnel INT PRIMARY KEY,
    dernier_diplome VARCHAR(255) NOT NULL,
    id_agence_dirigee INT NOT NULL UNIQUE, -- Relation "Dirige" (1,1)
    FOREIGN KEY (id_personnel) REFERENCES PERSONNEL(id_personnel) ON DELETE CASCADE,
    FOREIGN KEY (id_agence_dirigee) REFERENCES AGENCE(id_agence)
) ENGINE=InnoDB;

-- Table fille 2 : Agent Technique
CREATE TABLE AGENT_TECHNIQUE (
    id_personnel INT PRIMARY KEY,
    FOREIGN KEY (id_personnel) REFERENCES PERSONNEL(id_personnel) ON DELETE CASCADE
) ENGINE=InnoDB;

-- Table fille 3 : Agent Administratif
CREATE TABLE AGENT_ADMINISTRATIF (
    id_personnel INT PRIMARY KEY,
    FOREIGN KEY (id_personnel) REFERENCES PERSONNEL(id_personnel) ON DELETE CASCADE
) ENGINE=InnoDB;

-- ==========================================
-- 4. MODULE MATÉRIEL ET GAZ
-- ==========================================
CREATE TABLE GAZ (
    id_gaz INT AUTO_INCREMENT PRIMARY KEY,
    nom_gaz VARCHAR(100) NOT NULL,
    formule_gaz VARCHAR(20) NOT NULL,
    type_gaz ENUM('GES', 'GESI') NOT NULL
) ENGINE=InnoDB;

CREATE TABLE CAPTEUR (
    id_capteur INT AUTO_INCREMENT PRIMARY KEY,
    statut_capteur BOOLEAN NOT NULL DEFAULT TRUE,
    id_agence INT NOT NULL,
    id_ville INT NOT NULL,
    id_gaz INT NOT NULL,
    FOREIGN KEY (id_agence) REFERENCES AGENCE(id_agence),
    FOREIGN KEY (id_ville) REFERENCES VILLE(id_ville),
    FOREIGN KEY (id_gaz) REFERENCES GAZ(id_gaz)
) ENGINE=InnoDB;

-- Table de liaison (1,n) issue de ton MLD pour la maintenance
CREATE TABLE MAINTIENT (
    id_personnel INT NOT NULL,
    id_capteur INT NOT NULL,
    PRIMARY KEY (id_personnel, id_capteur),
    FOREIGN KEY (id_personnel) REFERENCES AGENT_TECHNIQUE(id_personnel) ON DELETE CASCADE,
    FOREIGN KEY (id_capteur) REFERENCES CAPTEUR(id_capteur) ON DELETE CASCADE
) ENGINE=InnoDB;

-- ==========================================
-- 5. MODULE MESURES SCIENTIFIQUES
-- ==========================================
CREATE TABLE MESURE (
    id_mesure INT AUTO_INCREMENT PRIMARY KEY,
    date_mesure DATE NOT NULL,
    valeur_ppm DECIMAL(6,2) NOT NULL,
    id_capteur INT NOT NULL,
    FOREIGN KEY (id_capteur) REFERENCES CAPTEUR(id_capteur),
    CONSTRAINT CHK_PPM CHECK (valeur_ppm >= 0.01 AND valeur_ppm <= 500.00)
) ENGINE=InnoDB;

-- ==========================================
-- 6. MODULE ÉDITION ET RAPPORTS
-- ==========================================
CREATE TABLE RAPPORT (
    id_rapport INT AUTO_INCREMENT PRIMARY KEY,
    titre_rapport VARCHAR(255) NOT NULL,
    date_publication DATE NOT NULL
) ENGINE=InnoDB;

-- Table de liaison (n,m) pour la rédaction
CREATE TABLE REDIGE (
    id_personnel INT NOT NULL,
    id_rapport INT NOT NULL,
    PRIMARY KEY (id_personnel, id_rapport),
    FOREIGN KEY (id_personnel) REFERENCES AGENT_ADMINISTRATIF(id_personnel) ON DELETE CASCADE,
    FOREIGN KEY (id_rapport) REFERENCES RAPPORT(id_rapport) ON DELETE CASCADE
) ENGINE=InnoDB;

-- Table de liaison (n,m) pour le contenu des rapports
CREATE TABLE CONTIENT (
    id_rapport INT NOT NULL,
    id_mesure INT NOT NULL,
    PRIMARY KEY (id_rapport, id_mesure),
    FOREIGN KEY (id_rapport) REFERENCES RAPPORT(id_rapport) ON DELETE CASCADE,
    FOREIGN KEY (id_mesure) REFERENCES MESURE(id_mesure) ON DELETE CASCADE
) ENGINE=InnoDB;





-- =========================================================================
-- Peuplement de la base de données
-- =========================================================================

-- ---------------------------------------------------------
-- 1. DONNÉES GÉOGRAPHIQUES
-- ---------------------------------------------------------
INSERT INTO REGION (nom_region) VALUES 
('Nouvelle-Aquitaine'), ('Auvergne-Rhône-Alpes'), ('Ile-de-France'), ('Bretagne'), ('Occitanie');

INSERT INTO VILLE (id_ville, nom_ville, id_region) VALUES 
(1, 'Bordeaux', 1), (2, 'Périgueux', 1), (3, 'Lyon', 2), (4, 'Paris', 3), (5, 'Rennes', 4), (6, 'Toulouse', 5);   

-- ---------------------------------------------------------
-- 2. CRÉATION DES AGENCES
-- ---------------------------------------------------------
INSERT INTO AGENCE (id_agence, nom_agence, adresse_agence, id_ville) VALUES 
(1, 'Agence Gironde', '15 Rue des Capucins, Bordeaux', 1),        
(2, 'Agence Dordogne', '8 Avenue d Aquitaine, Périgueux', 2),     
(3, 'Agence Rhône', '102 Rue de la République, Lyon', 3),         
(4, 'Agence Paris-Centre', '45 Boulevard Haussmann, Paris', 4),   
(5, 'Agence Bretagne', '12 Place de la Mairie, Rennes', 5),       
(6, 'Agence Haute-Garonne', '9 Rue du Capitole, Toulouse', 6);    

-- ---------------------------------------------------------
-- 3. RESSOURCES HUMAINES (HÉRITAGE) - 20 Employés
-- ---------------------------------------------------------
INSERT INTO PERSONNEL (id_personnel, nom_personnel, prenom_personnel, date_naissance, date_embauche, adresse_personnel, id_agence) VALUES 
-- Chefs
(1, 'Dubois', 'Jean', '1980-05-14', '2015-01-10', '1 Rue A', 1),
(2, 'Martin', 'Sophie', '1985-08-22', '2018-03-15', '2 Rue B', 2),
(3, 'Lefebvre', 'Marc', '1975-11-02', '2010-09-01', '3 Rue C', 3),
(4, 'Moreau', 'Claire', '1982-04-18', '2016-02-20', '4 Rue D', 4),
(5, 'Simon', 'Paul', '1979-12-30', '2014-06-01', '5 Rue E', 5),
(6, 'Laurent', 'Julie', '1988-07-12', '2019-11-05', '6 Rue F', 6),
-- Agents Techniques
(7, 'Bernard', 'Luc', '1990-11-02', '2020-09-01', '7 Rue G', 1),
(8, 'Petit', 'Emma', '1992-04-18', '2021-02-20', '8 Rue H', 1),
(9, 'Garnier', 'Hugo', '1995-01-10', '2022-03-01', '9 Rue I', 1),
(10, 'Roux', 'Alice', '1991-12-30', '2020-06-01', '10 Rue J', 2),
(11, 'Faure', 'Thomas', '1989-08-14', '2019-01-15', '11 Rue K', 4),
(12, 'Blanc', 'Marie', '1993-05-22', '2021-07-10', '12 Rue L', 5),
(13, 'Perrin', 'Nicolas', '1987-03-08', '2018-10-01', '13 Rue M', 6),
(14, 'Marchand', 'Lucas', '1994-02-11', '2022-05-15', '14 Rue N', 2),
(15, 'Gauthier', 'Camille', '1996-09-05', '2023-01-10', '15 Rue O', 3),
(16, 'Benoit', 'Louis', '1988-11-25', '2017-08-20', '16 Rue P', 4),
-- Agents Administratifs
(17, 'Colin', 'Sarah', '1994-09-15', '2022-01-05', '17 Rue Q', 1),
(18, 'Vidal', 'Antoine', '1986-02-28', '2017-04-12', '18 Rue R', 4),
(19, 'Brun', 'Chloé', '1996-11-20', '2023-02-01', '19 Rue S', 6),
(20, 'Dumas', 'Léa', '1990-07-14', '2021-11-01', '20 Rue T', 2);

-- Peuplement des tables filles
INSERT INTO CHEF_AGENCE (id_personnel, dernier_diplome, id_agence_dirigee) VALUES 
(1, 'Master', 1), (2, 'Ingénieur', 2), (3, 'Master', 3), (4, 'Doctorat', 4), (5, 'Ingénieur', 5), (6, 'Master', 6);
INSERT INTO AGENT_TECHNIQUE (id_personnel) VALUES (7), (8), (9), (10), (11), (12), (13), (14), (15), (16);
INSERT INTO AGENT_ADMINISTRATIF (id_personnel) VALUES (17), (18), (19), (20);

-- ---------------------------------------------------------
-- 4. PARAMÉTRAGE DES GAZ (Conforme Excel + NH3)
-- ---------------------------------------------------------
INSERT INTO GAZ (id_gaz, nom_gaz, formule_gaz, type_gaz) VALUES 
(1, 'Protoxyde d azote', 'N2O', 'GES'), (2, 'Ozone troposphérique', 'O3', 'GES'),
(3, 'Méthane', 'CH4', 'GES'), (4, 'Hydrofluorocarbures', 'HFC', 'GESI'),
(5, 'Hexafluorure de soufre', 'SF6', 'GESI'), (6, 'Dioxyde de carbone', 'CO2', 'GES'),
(7, 'Ammoniac', 'NH3', 'GESI'); 

-- ---------------------------------------------------------
-- 5. DÉPLOIEMENT ET MAINTENANCE DES CAPTEURS
-- ---------------------------------------------------------
INSERT INTO CAPTEUR (id_capteur, statut_capteur, id_agence, id_ville, id_gaz) VALUES 
(1, TRUE, 1, 1, 6), (2, TRUE, 1, 1, 3), (3, TRUE, 3, 3, 1), (4, TRUE, 4, 4, 3), 
(5, TRUE, 5, 5, 3), (6, TRUE, 6, 6, 3), (7, TRUE, 1, 1, 5), (8, TRUE, 3, 3, 2), 
(9, TRUE, 6, 6, 2), (10, TRUE, 4, 4, 4), (11, TRUE, 2, 2, 5), (12, FALSE, 5, 5, 6),
(13, TRUE, 1, 1, 1), (14, TRUE, 3, 3, 4), (15, TRUE, 4, 4, 5), (16, TRUE, 5, 5, 1),
(17, TRUE, 6, 6, 4), (18, TRUE, 1, 1, 2), (19, TRUE, 3, 3, 6), (20, TRUE, 4, 4, 1),
(21, TRUE, 5, 5, 4), (22, TRUE, 6, 6, 5), (23, TRUE, 1, 1, 4), (24, TRUE, 3, 3, 5),
-- Bloc Périgueux (Cahier des charges Excel)
(25, TRUE, 2, 2, 1), (26, TRUE, 2, 2, 2), (27, TRUE, 2, 2, 3), (28, TRUE, 2, 2, 4), (29, TRUE, 2, 2, 5), (30, TRUE, 2, 2, 6),
-- Bloc NH3 (Requête 7)
(31, TRUE, 3, 3, 7), (32, TRUE, 6, 6, 7);

INSERT INTO MAINTIENT (id_personnel, id_capteur) VALUES 
(7, 1), (7, 2), (8, 7), (9, 10), (10, 25), (10, 26), (10, 27), (10, 28), (10, 29), (10, 30), (15, 31), (13, 32);

-- ---------------------------------------------------------
-- 6. MESURES SCIENTIFIQUES (Objectif : > 218 mesures)
-- ---------------------------------------------------------
-- BLOC A : Génération de 200 mesures pour la volumétrie (IDs auto-générés 1 à 200)
INSERT INTO MESURE (date_mesure, valeur_ppm, id_capteur) VALUES 
('2023-01-01', 400.1, 1), ('2023-01-01', 1.8, 2), ('2023-01-01', 0.5, 3), ('2023-01-01', 1.9, 4), ('2023-01-01', 1.8, 5), ('2023-01-01', 2.0, 6), ('2023-01-01', 0.1, 7), ('2023-01-01', 45.0, 8), ('2023-01-01', 42.0, 9), ('2023-01-01', 0.8, 10), ('2023-01-01', 0.2, 11), ('2023-01-01', 410.0, 12), ('2023-01-01', 0.3, 13), ('2023-01-01', 0.7, 14), ('2023-01-01', 0.1, 15), ('2023-01-01', 0.4, 16), ('2023-01-01', 0.9, 17), ('2023-01-01', 48.0, 18), ('2023-01-01', 415.0, 19), ('2023-01-01', 0.5, 20),
('2023-01-02', 402.1, 1), ('2023-01-02', 1.9, 2), ('2023-01-02', 0.6, 3), ('2023-01-02', 2.0, 4), ('2023-01-02', 1.9, 5), ('2023-01-02', 2.1, 6), ('2023-01-02', 0.1, 7), ('2023-01-02', 46.0, 8), ('2023-01-02', 43.0, 9), ('2023-01-02', 0.9, 10), ('2023-01-02', 0.2, 11), ('2023-01-02', 411.0, 12), ('2023-01-02', 0.3, 13), ('2023-01-02', 0.8, 14), ('2023-01-02', 0.1, 15), ('2023-01-02', 0.5, 16), ('2023-01-02', 1.0, 17), ('2023-01-02', 49.0, 18), ('2023-01-02', 416.0, 19), ('2023-01-02', 0.6, 20),
('2023-01-03', 405.1, 1), ('2023-01-03', 1.8, 2), ('2023-01-03', 0.5, 3), ('2023-01-03', 1.9, 4), ('2023-01-03', 1.8, 5), ('2023-01-03', 2.0, 6), ('2023-01-03', 0.1, 7), ('2023-01-03', 47.0, 8), ('2023-01-03', 44.0, 9), ('2023-01-03', 0.8, 10), ('2023-01-03', 0.2, 11), ('2023-01-03', 412.0, 12), ('2023-01-03', 0.3, 13), ('2023-01-03', 0.7, 14), ('2023-01-03', 0.1, 15), ('2023-01-03', 0.4, 16), ('2023-01-03', 0.9, 17), ('2023-01-03', 50.0, 18), ('2023-01-03', 417.0, 19), ('2023-01-03', 0.5, 20),
('2023-01-04', 408.1, 1), ('2023-01-04', 1.7, 2), ('2023-01-04', 0.4, 3), ('2023-01-04', 1.8, 4), ('2023-01-04', 1.7, 5), ('2023-01-04', 1.9, 6), ('2023-01-04', 0.1, 7), ('2023-01-04', 45.0, 8), ('2023-01-04', 42.0, 9), ('2023-01-04', 0.7, 10), ('2023-01-04', 0.2, 11), ('2023-01-04', 409.0, 12), ('2023-01-04', 0.3, 13), ('2023-01-04', 0.6, 14), ('2023-01-04', 0.1, 15), ('2023-01-04', 0.4, 16), ('2023-01-04', 0.8, 17), ('2023-01-04', 47.0, 18), ('2023-01-04', 414.0, 19), ('2023-01-04', 0.4, 20),
('2023-01-05', 410.1, 1), ('2023-01-05', 1.8, 2), ('2023-01-05', 0.5, 3), ('2023-01-05', 1.9, 4), ('2023-01-05', 1.8, 5), ('2023-01-05', 2.0, 6), ('2023-01-05', 0.1, 7), ('2023-01-05', 46.0, 8), ('2023-01-05', 43.0, 9), ('2023-01-05', 0.8, 10), ('2023-01-05', 0.2, 11), ('2023-01-05', 411.0, 12), ('2023-01-05', 0.3, 13), ('2023-01-05', 0.7, 14), ('2023-01-05', 0.1, 15), ('2023-01-05', 0.4, 16), ('2023-01-05', 0.9, 17), ('2023-01-05', 48.0, 18), ('2023-01-05', 415.0, 19), ('2023-01-05', 0.5, 20),
('2023-01-06', 412.1, 1), ('2023-01-06', 1.9, 2), ('2023-01-06', 0.6, 3), ('2023-01-06', 2.0, 4), ('2023-01-06', 1.9, 5), ('2023-01-06', 2.1, 6), ('2023-01-06', 0.1, 7), ('2023-01-06', 47.0, 8), ('2023-01-06', 44.0, 9), ('2023-01-06', 0.9, 10), ('2023-01-06', 0.2, 11), ('2023-01-06', 413.0, 12), ('2023-01-06', 0.3, 13), ('2023-01-06', 0.8, 14), ('2023-01-06', 0.1, 15), ('2023-01-06', 0.5, 16), ('2023-01-06', 1.0, 17), ('2023-01-06', 49.0, 18), ('2023-01-06', 417.0, 19), ('2023-01-06', 0.6, 20),
('2023-01-07', 409.1, 1), ('2023-01-07', 1.8, 2), ('2023-01-07', 0.5, 3), ('2023-01-07', 1.9, 4), ('2023-01-07', 1.8, 5), ('2023-01-07', 2.0, 6), ('2023-01-07', 0.1, 7), ('2023-01-07', 45.0, 8), ('2023-01-07', 42.0, 9), ('2023-01-07', 0.8, 10), ('2023-01-07', 0.2, 11), ('2023-01-07', 410.0, 12), ('2023-01-07', 0.3, 13), ('2023-01-07', 0.7, 14), ('2023-01-07', 0.1, 15), ('2023-01-07', 0.4, 16), ('2023-01-07', 0.9, 17), ('2023-01-07', 48.0, 18), ('2023-01-07', 415.0, 19), ('2023-01-07', 0.5, 20),
('2023-01-08', 411.1, 1), ('2023-01-08', 1.9, 2), ('2023-01-08', 0.6, 3), ('2023-01-08', 2.0, 4), ('2023-01-08', 1.9, 5), ('2023-01-08', 2.1, 6), ('2023-01-08', 0.1, 7), ('2023-01-08', 46.0, 8), ('2023-01-08', 43.0, 9), ('2023-01-08', 0.9, 10), ('2023-01-08', 0.2, 11), ('2023-01-08', 412.0, 12), ('2023-01-08', 0.3, 13), ('2023-01-08', 0.8, 14), ('2023-01-08', 0.1, 15), ('2023-01-08', 0.5, 16), ('2023-01-08', 1.0, 17), ('2023-01-08', 49.0, 18), ('2023-01-08', 416.0, 19), ('2023-01-08', 0.6, 20),
('2023-01-09', 413.1, 1), ('2023-01-09', 1.8, 2), ('2023-01-09', 0.5, 3), ('2023-01-09', 1.9, 4), ('2023-01-09', 1.8, 5), ('2023-01-09', 2.0, 6), ('2023-01-09', 0.1, 7), ('2023-01-09', 47.0, 8), ('2023-01-09', 44.0, 9), ('2023-01-09', 0.8, 10), ('2023-01-09', 0.2, 11), ('2023-01-09', 414.0, 12), ('2023-01-09', 0.3, 13), ('2023-01-09', 0.7, 14), ('2023-01-09', 0.1, 15), ('2023-01-09', 0.4, 16), ('2023-01-09', 0.9, 17), ('2023-01-09', 50.0, 18), ('2023-01-09', 418.0, 19), ('2023-01-09', 0.5, 20),
('2023-01-10', 414.1, 1), ('2023-01-10', 1.7, 2), ('2023-01-10', 0.4, 3), ('2023-01-10', 1.8, 4), ('2023-01-10', 1.7, 5), ('2023-01-10', 1.9, 6), ('2023-01-10', 0.1, 7), ('2023-01-10', 45.0, 8), ('2023-01-10', 42.0, 9), ('2023-01-10', 0.7, 10), ('2023-01-10', 0.2, 11), ('2023-01-10', 410.0, 12), ('2023-01-10', 0.3, 13), ('2023-01-10', 0.6, 14), ('2023-01-10', 0.1, 15), ('2023-01-10', 0.4, 16), ('2023-01-10', 0.8, 17), ('2023-01-10', 47.0, 18), ('2023-01-10', 414.0, 19), ('2023-01-10', 0.4, 20);

-- BLOC B : Mesures Périgueux (Excel) avec IDs forcés dans les 1000
INSERT INTO MESURE (id_mesure, date_mesure, valeur_ppm, id_capteur) VALUES 
(1001, '2024-03-01', 107.00, 25), (1002, '2024-03-01', 196.80, 26), (1003, '2024-03-01', 133.00, 27),
(1004, '2024-03-01', 51.70, 28),  (1005, '2024-03-01', 433.00, 29), (1006, '2024-03-01', 234.00, 30),
(1007, '2024-04-01', 471.00, 25), (1008, '2024-04-01', 334.60, 26), (1009, '2024-04-01', 488.00, 27),
(1010, '2024-04-01', 402.00, 28), (1011, '2024-04-01', 182.50, 29), (1012, '2024-04-01', 144.00, 30),
(1013, '2024-05-01', 162.00, 25), (1014, '2024-05-01', 7.64, 26),   (1015, '2024-05-01', 259.00, 27),
(1016, '2024-05-01', 168.90, 28), (1017, '2024-05-01', 395.00, 29), (1018, '2024-05-01', 425.20, 30);

-- BLOC C : Mesures NH3 (Pour la Requête 7) avec IDs forcés dans les 2000
INSERT INTO MESURE (id_mesure, date_mesure, valeur_ppm, id_capteur) VALUES 
(2001, '2020-03-10', 25.00, 31), (2002, '2020-04-10', 26.50, 31), 
(2003, '2021-08-22', 30.50, 32), (2004, '2021-09-22', 31.00, 32); 

-- BLOC D : Mesures CH4 Mai/Juin 2023 (Pour la Requête 5) avec IDs forcés dans les 3000
INSERT INTO MESURE (id_mesure, date_mesure, valeur_ppm, id_capteur) VALUES 
(3001, '2023-05-12', 1.92, 4), -- CH4 Paris (Île-de-France)
(3002, '2023-06-05', 1.95, 4), -- CH4 Paris
(3003, '2023-05-20', 1.88, 5), -- CH4 Rennes (Bretagne)
(3004, '2023-06-15', 1.90, 6); -- CH4 Toulouse (Occitanie)

-- ---------------------------------------------------------
-- 7. RAPPORTS ET ÉDITION (Objectif : 12 rapports)
-- ---------------------------------------------------------
INSERT INTO RAPPORT (id_rapport, titre_rapport, date_publication) VALUES 
(1, 'Bilan GES 2017', '2018-02-15'), (2, 'Analyse globale N2O', '2020-05-10'), 
(3, 'Rapport Annuel 2021', '2022-01-20'), (4, 'Bilan Industriel Sud', '2021-09-05'),
(5, 'Etude CH4 Printemps 2023', '2023-07-01'), (6, 'Alerte Qualité Air Périgueux', '2024-06-10'),
(7, 'Impact trafic urbain CO2', '2019-11-12'), (8, 'Rapport trimestriel Q1 2020', '2020-04-05'),
(9, 'Analyse des fuites SF6', '2022-10-30'), (10, 'Bilan national HFC', '2023-12-15'),
(11, 'Analyse agricole NH3', '2020-05-10'), (12, 'Bilan Industriel Sud NH3', '2021-09-05');

INSERT INTO REDIGE (id_personnel, id_rapport) VALUES 
(17, 1), (18, 2), (19, 3), (20, 4), (17, 5), (18, 6), (19, 7), (20, 8), (17, 9), (18, 10), (17, 11), (19, 12); 

INSERT INTO CONTIENT (id_rapport, id_mesure) VALUES 
-- Liens basiques
(1, 1), (2, 2), (3, 3), (4, 4), 
-- Lien vers les données du CH4 (Bloc D) pour justifier l'Etude CH4
(5, 3001), (5, 3002), (5, 3003), (5, 3004),
-- Lien vers le fichier Excel (Périgueux)
(6, 1015), 
(7, 10), (8, 20), (9, 30), (10, 40),
-- Liens stricts vers le NH3 (Bloc C) pour la requête 7
(11, 2001), (11, 2002), (12, 2003), (12, 2004);

