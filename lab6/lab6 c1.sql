--1
UPDATE produkty
SET ilosc_magazyn = ilosc_magazyn + 50
WHERE kategoria_id = 3;
--UPDATE 10
--Query returned successfully in 35 msec.


--2
DELETE FROM pozycje_zamowien WHERE ilosc = 1
AND zamowienie_id IN (
    SELECT id FROM zamowienia
    WHERE data_zamowienia < CURRENT_DATE - INTERVAL '180 days'
);
--DELETE 215
--Query returned successfully in 33 msec.


--3
SELECT MAX(id) FROM zamowienia;

BEGIN;
INSERT INTO zamowienia (klient_id, pracownik_id)
VALUES (1, 1);
INSERT INTO pozycje_zamowien (zamowienie_id, produkt_id, ilosc, cena_jednostkowa)
VALUES (1001, 1, 2, 199.99);
INSERT INTO pozycje_zamowien (zamowienie_id, produkt_id, ilosc, cena_jednostkowa)
VALUES (1001, 2, 1, 299.99);
COMMIT;
--COMMIT
--Query returned successfully in 33 msec.

/*
Transakcje zabezpieczają bazę przed błędami. 
Dzięki niej operacje wykonują się prawidłowo, 
baza danych nie pozwala na stworzenie błędnych powiązań między danymi.
/*