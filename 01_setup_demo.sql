-- ================================================================
--  DEMO SECURITE POSTGRESQL
--  Ce script est à exécuter sur CHAQUE conteneur
--  (non_securite_demo port 5416  ET  securite_demo port 5415)
-- ================================================================

-- ──────────────────────────────────────────────
-- 1. CRÉATION DE LA BASE DE DONNÉES
-- ──────────────────────────────────────────────

-- Se connecter d'abord sur la base postgres (défaut), puis créer
CREATE DATABASE demo_securite
    WITH ENCODING = 'UTF8'
    LC_COLLATE = 'en_US.utf8'
    LC_CTYPE   = 'en_US.utf8';

-- ================================================================
-- !! IMPORTANT !!
-- Après cette commande, se reconnecter sur demo_securite :
--   \c demo_securite
-- puis exécuter la suite
-- ================================================================

\c demo_securite

-- ──────────────────────────────────────────────
-- 2. CRÉATION DES TABLES
-- ──────────────────────────────────────────────

CREATE TABLE clients (
    id        SERIAL PRIMARY KEY,
    nom       VARCHAR(100)   NOT NULL,
    email     TEXT           NOT NULL,
    salaire   NUMERIC(10,2),
    ville     VARCHAR(100)
);

CREATE TABLE commandes (
    id          SERIAL PRIMARY KEY,
    client_id   INT REFERENCES clients(id) ON DELETE CASCADE,
    produit     VARCHAR(150),
    montant     NUMERIC(10,2),
    date_cmd    DATE DEFAULT CURRENT_DATE
);

CREATE TABLE employes (
    id                 SERIAL PRIMARY KEY,
    nom                VARCHAR(100) NOT NULL,
    poste              VARCHAR(100),
    salaire            NUMERIC(10,2),
    mot_de_passe_hash  TEXT
);

CREATE TABLE cartes_bancaires (
    id           SERIAL PRIMARY KEY,
    client_id    INT REFERENCES clients(id) ON DELETE CASCADE,
    numero_carte TEXT NOT NULL,
    cvv          TEXT NOT NULL,
    expiration   VARCHAR(7)
);

-- ──────────────────────────────────────────────
-- 3. DONNÉES : CLIENTS
-- ──────────────────────────────────────────────

INSERT INTO clients (nom, email, salaire, ville) VALUES
  ('Ali Ould Ahmed',      'ali.ould@gmail.com',        55000.00, 'Nouakchott'),
  ('Fatima Mint Salem',   'fatima.salem@yahoo.com',    48000.00, 'Nouakchott'),
  ('Mohamed Lemine',      'mlemine@outlook.com',       62000.00, 'Nouadhibou'),
  ('Mariem Bint Cheikh',  'mariem.cheikh@gmail.com',   39500.00, 'Rosso'),
  ('Ahmed Vall',          'ahmed.vall@entreprise.mr',  71000.00, 'Nouakchott'),
  ('Khadija Mint Bah',    'khadija.bah@gmail.com',     44000.00, 'Kiffa'),
  ('Ismail Ould Dah',     'ismail.dah@gmail.com',      58000.00, 'Nouakchott'),
  ('Aissata Diallo',      'aissata.diallo@gmail.com',  33000.00, 'Kaédi'),
  ('Sidi Mohamed',        'sidi.med@yahoo.fr',         80000.00, 'Nouakchott'),
  ('Zeinabou Traore',     'zeinabou.t@outlook.com',    29000.00, 'Sélibaby');

-- ──────────────────────────────────────────────
-- 4. DONNÉES : COMMANDES
-- ──────────────────────────────────────────────

INSERT INTO commandes (client_id, produit, montant, date_cmd) VALUES
  (1,  'Laptop Dell XPS 15',       1200.00, '2026-01-10'),
  (1,  'Souris Logitech MX',         45.00, '2026-01-15'),
  (2,  'iPhone 15 Pro',            1350.00, '2026-02-03'),
  (3,  'Serveur HP ProLiant',       4500.00, '2026-02-20'),
  (4,  'Clavier mécanique',          89.00, '2026-03-01'),
  (5,  'Switch Cisco 24 ports',      780.00, '2026-03-05'),
  (5,  'Câbles réseau Cat6 x20',      35.00, '2026-03-05'),
  (6,  'Écran Samsung 27"',          320.00, '2026-03-12'),
  (7,  'Disque SSD 2To',             145.00, '2026-03-18'),
  (8,  'Webcam HD',                   65.00, '2026-04-02'),
  (9,  'Firewall Fortinet 60F',     2200.00, '2026-04-10'),
  (10, 'Tablette Lenovo Tab P12',    299.00, '2026-04-14');

-- ──────────────────────────────────────────────
-- 5. DONNÉES : EMPLOYÉS (mots de passe EN CLAIR pour la démo pgcrypto)
-- ──────────────────────────────────────────────

INSERT INTO employes (nom, poste, salaire, mot_de_passe_hash) VALUES
  ('Admin Sys',      'Administrateur Système',   95000.00, 'Admin@123'),
  ('Dev Backend',    'Développeur PostgreSQL',   75000.00, 'DevPass456'),
  ('DBA Principal',  'DBA Senior',              110000.00, 'DBA$ecure789'),
  ('Auditeur Sec',   'Sécurité & Conformité',    82000.00, 'Audit2026!');

-- ──────────────────────────────────────────────
-- 6. DONNÉES : CARTES BANCAIRES (très sensibles !)
-- ──────────────────────────────────────────────

INSERT INTO cartes_bancaires (client_id, numero_carte, cvv, expiration) VALUES
  (1, '4539 1488 0343 6467', '123', '09/27'),
  (2, '5425 2334 3010 9903', '456', '03/28'),
  (3, '3714 496353 98431',   '789', '11/26'),
  (4, '4916 3384 0533 0225', '321', '07/27'),
  (5, '5500 0055 5555 4444', '654', '12/28');

-- ──────────────────────────────────────────────
-- 7. RÔLE LECTURE SEULE : analyste
-- ──────────────────────────────────────────────

DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'analyste') THEN
        CREATE ROLE analyste LOGIN PASSWORD 'analyste2026';
    END IF;
END
$$;

GRANT CONNECT ON DATABASE demo_securite TO analyste;
GRANT USAGE  ON SCHEMA public TO analyste;
GRANT SELECT ON ALL TABLES IN SCHEMA public TO analyste;

-- ──────────────────────────────────────────────
-- VÉRIFICATION FINALE
-- ──────────────────────────────────────────────

SELECT 'clients'         AS table_name, COUNT(*) AS nb_lignes FROM clients
UNION ALL
SELECT 'commandes',                      COUNT(*)             FROM commandes
UNION ALL
SELECT 'employes',                       COUNT(*)             FROM employes
UNION ALL
SELECT 'cartes_bancaires',               COUNT(*)             FROM cartes_bancaires;