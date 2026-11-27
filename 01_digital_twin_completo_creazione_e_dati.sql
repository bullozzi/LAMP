-- ES02 Digital Twin: modello logico aggiornato a 8 entita'
-- Dati inventati esclusivamente per l'esercitazione.
-- Si usa un NUOVO database per non modificare il precedente digital_twin.
CREATE DATABASE IF NOT EXISTS digital_twin_completo
  CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE digital_twin_completo;

CREATE TABLE IF NOT EXISTS ponte (
    id_ponte INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    localita VARCHAR(100) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS centralina (
    id_centralina INT AUTO_INCREMENT PRIMARY KEY,
    codice VARCHAR(30) NOT NULL UNIQUE,
    modello VARCHAR(60) NOT NULL,
    posizione VARCHAR(100) NOT NULL,
    stato VARCHAR(30) NOT NULL,
    id_ponte INT NOT NULL,
    CONSTRAINT fk_centralina_ponte FOREIGN KEY (id_ponte)
        REFERENCES ponte(id_ponte),
    -- Consente di verificare che sensore e centralina appartengano allo stesso ponte.
    UNIQUE KEY uk_centralina_ponte (id_centralina, id_ponte)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS sensore (
    id_sensore INT AUTO_INCREMENT PRIMARY KEY,
    tipo VARCHAR(30) NOT NULL,
    posizione VARCHAR(100) NOT NULL,
    data_installazione DATE NOT NULL,
    stato VARCHAR(30) NOT NULL,
    id_ponte INT NOT NULL,
    id_centralina INT NOT NULL,
    CONSTRAINT fk_sensore_ponte FOREIGN KEY (id_ponte)
        REFERENCES ponte(id_ponte),
    CONSTRAINT fk_sensore_centralina_ponte FOREIGN KEY (id_centralina, id_ponte)
        REFERENCES centralina(id_centralina, id_ponte)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS misurazione (
    id_misurazione INT AUTO_INCREMENT PRIMARY KEY,
    valore DECIMAL(12,4) NOT NULL,
    data_ora DATETIME NOT NULL,
    unita_misura VARCHAR(20) NOT NULL,
    id_sensore INT NOT NULL,
    CONSTRAINT fk_misurazione_sensore FOREIGN KEY (id_sensore)
        REFERENCES sensore(id_sensore)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS allarme (
    id_allarme INT AUTO_INCREMENT PRIMARY KEY,
    tipo_allarme VARCHAR(80) NOT NULL,
    livello VARCHAR(30) NOT NULL,
    data_ora DATETIME NOT NULL,
    stato VARCHAR(30) NOT NULL,
    id_misurazione INT NOT NULL,
    CONSTRAINT fk_allarme_misurazione FOREIGN KEY (id_misurazione)
        REFERENCES misurazione(id_misurazione)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS manutenzione (
    id_manutenzione INT AUTO_INCREMENT PRIMARY KEY,
    data_intervento DATE NOT NULL,
    descrizione TEXT NOT NULL,
    esito VARCHAR(100) NOT NULL,
    id_ponte INT NOT NULL,
    CONSTRAINT fk_manutenzione_ponte FOREIGN KEY (id_ponte)
        REFERENCES ponte(id_ponte)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS tecnico (
    id_tecnico INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(50) NOT NULL,
    cognome VARCHAR(50) NOT NULL,
    specializzazione VARCHAR(100) NOT NULL,
    telefono VARCHAR(25)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS intervento (
    id_intervento INT AUTO_INCREMENT PRIMARY KEY,
    data_intervento DATE NOT NULL,
    descrizione TEXT NOT NULL,
    tipo_intervento VARCHAR(40) NOT NULL,
    stato VARCHAR(30) NOT NULL,
    id_manutenzione INT NOT NULL,
    id_allarme INT NULL,
    id_tecnico INT NOT NULL,
    CONSTRAINT fk_intervento_manutenzione FOREIGN KEY (id_manutenzione)
        REFERENCES manutenzione(id_manutenzione),
    CONSTRAINT fk_intervento_allarme FOREIGN KEY (id_allarme)
        REFERENCES allarme(id_allarme),
    CONSTRAINT fk_intervento_tecnico FOREIGN KEY (id_tecnico)
        REFERENCES tecnico(id_tecnico)
) ENGINE=InnoDB;

-- Le righe sono dati dimostrativi; INSERT IGNORE evita duplicati al secondo avvio.
INSERT IGNORE INTO ponte (id_ponte, nome, localita) VALUES
(1, 'Ponte Ferroviario Rho', 'Rho (MI)'),
(2, 'Ponte Ferroviario Novara', 'Novara (NO)');

INSERT IGNORE INTO centralina (id_centralina, codice, modello, posizione, stato, id_ponte) VALUES
(11, 'RH-C01', 'CT-200', 'Lato ovest', 'attiva', 1),
(12, 'RH-C02', 'CT-200', 'Lato est', 'attiva', 1),
(21, 'NO-C01', 'CT-150', 'Pilone 2', 'attiva', 2);

INSERT IGNORE INTO sensore (id_sensore, tipo, posizione, data_installazione, stato, id_ponte, id_centralina) VALUES
(101, 'accelerometro', 'Pilone 1', '2026-09-10', 'attivo', 1, 11),
(102, 'estensimetro', 'Trave centrale', '2026-09-11', 'attivo', 1, 11),
(103, 'temperatura', 'Impalcato', '2026-09-11', 'attivo', 1, 12),
(104, 'accelerometro', 'Pilone 2', '2026-09-20', 'attivo', 2, 21),
(105, 'temperatura', 'Impalcato', '2026-09-20', 'attivo', 2, 21);

INSERT IGNORE INTO misurazione (id_misurazione, valore, data_ora, unita_misura, id_sensore) VALUES
(1001, 0.3500, '2026-11-20 08:00:00', 'm/s2', 101),
(1002, 0.4200, '2026-11-20 12:00:00', 'm/s2', 101),
(1003, 0.1800, '2026-11-20 08:00:00', 'mm', 102),
(1004, 0.2100, '2026-11-20 12:00:00', 'mm', 102),
(1005, 12.5000, '2026-11-20 08:00:00', 'C', 103),
(1006, 14.1000, '2026-11-20 12:00:00', 'C', 103),
(1007, 0.3100, '2026-11-20 08:00:00', 'm/s2', 104),
(1008, 11.9000, '2026-11-20 08:00:00', 'C', 105);

INSERT IGNORE INTO allarme (id_allarme, tipo_allarme, livello, data_ora, stato, id_misurazione) VALUES
(701, 'Verifica vibrazioni', 'alto', '2026-11-20 12:02:00', 'in gestione', 1002),
(702, 'Controllo deformazione', 'medio', '2026-11-20 12:02:00', 'chiuso', 1004),
(703, 'Variazione termica', 'basso', '2026-11-20 12:05:00', 'aperto', 1006);

INSERT IGNORE INTO manutenzione (id_manutenzione, data_intervento, descrizione, esito, id_ponte) VALUES
(501, '2026-11-21', 'Controllo vibrazioni e centralina', 'in corso', 1),
(502, '2026-11-22', 'Verifica strutturale trave centrale', 'completato', 1),
(503, '2026-11-25', 'Ispezione periodica pilone 2', 'programmato', 2);

INSERT IGNORE INTO tecnico (id_tecnico, nome, cognome, specializzazione, telefono) VALUES
(901, 'Luca', 'Riva', 'Sensori e vibrazioni', '020000001'),
(902, 'Sara', 'Fontana', 'Strutture ferroviarie', '020000002'),
(903, 'Marco', 'Greco', 'Manutenzione generale', '020000003');

INSERT IGNORE INTO intervento (id_intervento, data_intervento, descrizione, tipo_intervento, stato, id_manutenzione, id_allarme, id_tecnico) VALUES
(801, '2026-11-21', 'Verifica accelerometro pilone 1', 'straordinaria', 'in corso', 501, 701, 901),
(802, '2026-11-22', 'Controllo estensimetro trave', 'straordinaria', 'completato', 502, 702, 902),
(803, '2026-11-25', 'Ispezione programmata pilone 2', 'ordinaria', 'programmato', 503, NULL, 903),
(804, '2026-11-21', 'Controllo collegamento centralina', 'predittiva', 'completato', 501, 701, 902);
