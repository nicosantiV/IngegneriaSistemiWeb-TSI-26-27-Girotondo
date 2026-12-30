-- Girotondo: struttura del database e dati di prova
-- Si puo' importare piu' volte: cancella e ricrea tutte le tabelle.
-- Tutte le persone sono inventate.

CREATE DATABASE IF NOT EXISTS girotondo CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE girotondo;

SET FOREIGN_KEY_CHECKS = 0;
DROP TABLE IF EXISTS messages, notes, absence_justifications, daily_menus,
  daily_records, child_parent, children, users, sections;
SET FOREIGN_KEY_CHECKS = 1;

-- ---------- TABELLE ----------

-- Sezioni dell'asilo
CREATE TABLE sections (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(50) NOT NULL UNIQUE
);

-- Docenti e genitori. section_id si usa solo per i docenti
CREATE TABLE users (
  id INT AUTO_INCREMENT PRIMARY KEY,
  first_name VARCHAR(50) NOT NULL,
  last_name VARCHAR(50) NOT NULL,
  email VARCHAR(100) NOT NULL UNIQUE,
  password_hash VARCHAR(255) NOT NULL,
  role ENUM('teacher', 'parent') NOT NULL,
  section_id INT NULL,
  FOREIGN KEY (section_id) REFERENCES sections(id)
);

-- Bambini. invite_code e' il codice che il docente da' ai genitori
CREATE TABLE children (
  id INT AUTO_INCREMENT PRIMARY KEY,
  first_name VARCHAR(50) NOT NULL,
  last_name VARCHAR(50) NOT NULL,
  birth_date DATE NOT NULL,
  allergies VARCHAR(255) NULL,
  invite_code CHAR(6) NOT NULL UNIQUE,
  section_id INT NOT NULL,
  FOREIGN KEY (section_id) REFERENCES sections(id)
);

-- Quale genitore e' collegato a quale bambino (molti a molti)
CREATE TABLE child_parent (
  child_id INT NOT NULL,
  parent_id INT NOT NULL,
  PRIMARY KEY (child_id, parent_id),
  FOREIGN KEY (child_id) REFERENCES children(id) ON DELETE CASCADE,
  FOREIGN KEY (parent_id) REFERENCES users(id) ON DELETE CASCADE
);

-- La giornata di un bambino: una riga per bambino e per giorno
-- NULL = il docente non ha ancora compilato quel campo
CREATE TABLE daily_records (
  id INT AUTO_INCREMENT PRIMARY KEY,
  child_id INT NOT NULL,
  date DATE NOT NULL,
  absent BOOLEAN NOT NULL DEFAULT FALSE,
  health ENUM('well', 'fever', 'vomit', 'digestive') NULL,
  nap BOOLEAN NULL,
  ate_first BOOLEAN NULL,
  ate_second BOOLEAN NULL,
  ate_fruit BOOLEAN NULL,
  UNIQUE (child_id, date),
  FOREIGN KEY (child_id) REFERENCES children(id) ON DELETE CASCADE
);

-- Il menu del giorno di una sezione
CREATE TABLE daily_menus (
  id INT AUTO_INCREMENT PRIMARY KEY,
  section_id INT NOT NULL,
  date DATE NOT NULL,
  first_course VARCHAR(100) NOT NULL,
  second_course VARCHAR(100) NOT NULL,
  fruit VARCHAR(100) NOT NULL,
  UNIQUE (section_id, date),
  FOREIGN KEY (section_id) REFERENCES sections(id)
);

-- Giustificazioni delle assenze: una per bambino e per giorno
CREATE TABLE absence_justifications (
  id INT AUTO_INCREMENT PRIMARY KEY,
  child_id INT NOT NULL,
  parent_id INT NOT NULL,
  date DATE NOT NULL,
  reason ENUM('health', 'family', 'medical_visit', 'holiday', 'other') NOT NULL,
  UNIQUE (child_id, date),
  FOREIGN KEY (child_id) REFERENCES children(id) ON DELETE CASCADE,
  FOREIGN KEY (parent_id) REFERENCES users(id) ON DELETE CASCADE
);

-- Note. child_id vuoto (NULL) = nota per tutta la sezione
CREATE TABLE notes (
  id INT AUTO_INCREMENT PRIMARY KEY,
  section_id INT NOT NULL,
  child_id INT NULL,
  date DATE NOT NULL,
  content TEXT NOT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (section_id) REFERENCES sections(id),
  FOREIGN KEY (child_id) REFERENCES children(id) ON DELETE CASCADE
);

-- Messaggi della chat tra docente e genitore
CREATE TABLE messages (
  id INT AUTO_INCREMENT PRIMARY KEY,
  sender_id INT NOT NULL,
  receiver_id INT NOT NULL,
  content TEXT NOT NULL,
  sent_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (sender_id) REFERENCES users(id) ON DELETE CASCADE,
  FOREIGN KEY (receiver_id) REFERENCES users(id) ON DELETE CASCADE
);

-- ---------- DATI DI PROVA ----------

INSERT INTO sections (id, name) VALUES
  (1, 'Girasoli'),
  (2, 'Tulipani');

-- La password di tutti gli utenti di prova e': password123
INSERT INTO users (id, first_name, last_name, email, password_hash, role, section_id) VALUES
  (1, 'Elena', 'Riva', 'elena@example.com', '$2b$10$KLm/kTGrPh8nfkXrTrB5../Z2Xu1oyGA/3De4..MIbHSLb0VQSdBG', 'teacher', 1),
  (2, 'Marta', 'Longo', 'marta@example.com', '$2b$10$KLm/kTGrPh8nfkXrTrB5../Z2Xu1oyGA/3De4..MIbHSLb0VQSdBG', 'teacher', 2),
  (3, 'Anna', 'Neri', 'anna@example.com', '$2b$10$KLm/kTGrPh8nfkXrTrB5../Z2Xu1oyGA/3De4..MIbHSLb0VQSdBG', 'parent', NULL),
  (4, 'Marco', 'Galli', 'marco@example.com', '$2b$10$KLm/kTGrPh8nfkXrTrB5../Z2Xu1oyGA/3De4..MIbHSLb0VQSdBG', 'parent', NULL),
  (5, 'Paolo', 'Rossi', 'paolo@example.com', '$2b$10$KLm/kTGrPh8nfkXrTrB5../Z2Xu1oyGA/3De4..MIbHSLb0VQSdBG', 'parent', NULL);

INSERT INTO children (id, first_name, last_name, birth_date, allergies, invite_code, section_id) VALUES
  (1, 'Luca', 'Bianchi', '2022-09-02', 'Pesce', 'B4N8QT', 1),
  (2, 'Giulia', 'Ferrari', '2022-11-07', 'Uova', 'F7R3WD', 1),
  (3, 'Emma', 'Galli', '2022-01-25', NULL, 'G9L5XC', 1),
  (4, 'Matilde', 'Rossi', '2022-05-14', NULL, 'K7P2XM', 1),
  (5, 'Davide', 'Fontana', '2022-03-08', 'Latte', 'D3H6VY', 2),
  (6, 'Alice', 'Moretti', '2022-10-21', NULL, 'M8T4ZR', 2);

-- Emma ha due genitori registrati, Matilde uno
INSERT INTO child_parent (child_id, parent_id) VALUES
  (3, 3),
  (3, 4),
  (4, 5);

-- CURDATE() e' la data in cui importate il file
INSERT INTO daily_records (child_id, date, absent, health, nap, ate_first, ate_second, ate_fruit) VALUES
  (2, CURDATE(), FALSE, 'well', TRUE, TRUE, FALSE, TRUE),
  (3, CURDATE(), TRUE, NULL, NULL, NULL, NULL, NULL),
  (4, CURDATE(), FALSE, 'well', TRUE, TRUE, TRUE, FALSE);

INSERT INTO daily_menus (section_id, date, first_course, second_course, fruit) VALUES
  (1, CURDATE(), 'Pasta al pomodoro', 'Merluzzo al forno', 'Mela');

INSERT INTO notes (section_id, child_id, date, content) VALUES
  (1, NULL, CURDATE(), 'Abbiamo dipinto con le dita e giocato in giardino.'),
  (1, 4, CURDATE(), 'Domani portare il ciuccio.'),
  (1, NULL, CURDATE() + INTERVAL 7 DAY, 'Portare zainetto e stivali da pioggia.');

INSERT INTO messages (sender_id, receiver_id, content) VALUES
  (3, 1, 'Buongiorno, oggi Emma resta a casa.'),
  (1, 3, 'Grazie per avermi avvisata.');
