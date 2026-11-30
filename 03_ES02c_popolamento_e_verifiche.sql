-- ES02c Digital Twin - popolamento e verifica delle tabelle
-- Da eseguire DOPO lo script 01 di creazione delle 8 tabelle.
-- Nel file 01 ci sono gia dati dimostrativi: INSERT IGNORE evita duplicati
-- quando questo script viene eseguito piu volte.
USE digital_twin_completo;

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

-- ES02c - collaudo: elenco delle tabelle
SHOW TABLES;

-- Struttura delle tabelle e verifica delle chiavi PK/FK
DESCRIBE ponte;
DESCRIBE centralina;
DESCRIBE sensore;
DESCRIBE misurazione;
DESCRIBE allarme;
DESCRIBE manutenzione;
DESCRIBE intervento;
DESCRIBE tecnico;

-- Verifica che ci siano dati in tutte le tabelle
SELECT 'ponte' AS tabella, COUNT(*) AS righe FROM ponte
UNION ALL SELECT 'centralina', COUNT(*) FROM centralina
UNION ALL SELECT 'sensore', COUNT(*) FROM sensore
UNION ALL SELECT 'misurazione', COUNT(*) FROM misurazione
UNION ALL SELECT 'allarme', COUNT(*) FROM allarme
UNION ALL SELECT 'manutenzione', COUNT(*) FROM manutenzione
UNION ALL SELECT 'intervento', COUNT(*) FROM intervento
UNION ALL SELECT 'tecnico', COUNT(*) FROM tecnico;

-- Esempi di contenuto delle tabelle
SELECT * FROM ponte;
SELECT * FROM centralina;
SELECT * FROM sensore;
SELECT * FROM misurazione;
SELECT * FROM allarme;
SELECT * FROM manutenzione;
SELECT * FROM intervento;
SELECT * FROM tecnico;

-- Controllo dei collegamenti: ogni misurazione con il sensore e il ponte
SELECT m.id_misurazione, s.tipo, p.nome AS ponte, m.valore, m.unita_misura, m.data_ora
FROM misurazione m
JOIN sensore s ON m.id_sensore=s.id_sensore
JOIN ponte p ON s.id_ponte=p.id_ponte
ORDER BY m.id_misurazione;

-- Interventi con i nomi dei tecnici e gli allarmi collegati (se presenti)
SELECT i.id_intervento, i.descrizione, i.stato, t.nome, t.cognome, i.id_allarme
FROM intervento i
JOIN tecnico t ON i.id_tecnico=t.id_tecnico
ORDER BY i.id_intervento;
