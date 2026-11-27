-- ES02 Digital Twin: verifiche e interrogazioni SQL
USE digital_twin_completo;

-- 1. Controllo delle otto tabelle
SHOW TABLES;

-- 2. Struttura e chiavi delle tabelle coinvolte
DESCRIBE ponte;
DESCRIBE centralina;
DESCRIBE sensore;
DESCRIBE misurazione;
DESCRIBE allarme;
DESCRIBE manutenzione;
DESCRIBE intervento;
DESCRIBE tecnico;

-- 3. Centraline e relativi ponti
SELECT c.codice AS centralina, c.modello, p.nome AS ponte
FROM centralina AS c
JOIN ponte AS p ON c.id_ponte = p.id_ponte
ORDER BY p.id_ponte, c.codice;

-- 4. Sensori, centraline e ponti
SELECT s.id_sensore, s.tipo, c.codice AS centralina, p.nome AS ponte
FROM sensore AS s
JOIN centralina AS c ON s.id_centralina = c.id_centralina
JOIN ponte AS p ON s.id_ponte = p.id_ponte
ORDER BY s.id_sensore;

-- 5. Ultime misurazioni con tipo e unita' di misura
SELECT s.tipo, m.data_ora, m.valore, m.unita_misura
FROM misurazione AS m
JOIN sensore AS s ON m.id_sensore = s.id_sensore
ORDER BY m.data_ora DESC, s.tipo;

-- 6. Allarmi con origine (sensore, misura e ponte)
SELECT a.id_allarme, a.livello, a.stato, s.tipo,
       m.valore, m.unita_misura, p.nome AS ponte
FROM allarme AS a
JOIN misurazione AS m ON a.id_misurazione = m.id_misurazione
JOIN sensore AS s ON m.id_sensore = s.id_sensore
JOIN ponte AS p ON s.id_ponte = p.id_ponte
ORDER BY a.id_allarme;

-- 7. Interventi con tecnico, manutenzione e allarme eventuale
SELECT i.id_intervento, i.data_intervento, i.tipo_intervento,
       i.stato, t.nome, t.cognome,
       m.id_manutenzione, a.id_allarme
FROM intervento AS i
JOIN tecnico AS t ON i.id_tecnico = t.id_tecnico
JOIN manutenzione AS m ON i.id_manutenzione = m.id_manutenzione
LEFT JOIN allarme AS a ON i.id_allarme = a.id_allarme
ORDER BY i.data_intervento, i.id_intervento;

-- 8. Numero di sensori gestiti da ogni centralina
SELECT c.codice AS centralina, COUNT(s.id_sensore) AS numero_sensori
FROM centralina AS c
LEFT JOIN sensore AS s ON s.id_centralina = c.id_centralina
GROUP BY c.id_centralina, c.codice
ORDER BY c.codice;

-- 9. Quanti allarmi per ciascun livello
SELECT livello, COUNT(*) AS totale_allarmi
FROM allarme
GROUP BY livello
ORDER BY livello;

-- 10. Media misurazioni per tipo, tenendo separate le unita'
SELECT s.tipo, m.unita_misura, COUNT(*) AS numero_misure,
       ROUND(AVG(m.valore), 2) AS media_valore
FROM misurazione AS m
JOIN sensore AS s ON m.id_sensore = s.id_sensore
GROUP BY s.tipo, m.unita_misura
ORDER BY s.tipo;
