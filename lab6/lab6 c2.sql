--5
CREATE TABLE dzialy (
    id SERIAL PRIMARY KEY,
    nazwa VARCHAR(100)
);


INSERT INTO dzialy (id, nazwa) VALUES (1, 'IT');
INSERT INTO pracownicy (imie,id) VALUES ('Jakub', 1), ('Dariusz', 1);

DELETE FROM dzialy WHERE id = 1;


--ON DELETE SET NULL
CREATE TABLE dzialy2 (
    id SERIAL PRIMARY KEY,
    nazwa VARCHAR(100)
);

CREATE TABLE pracownicy2    (
    id SERIAL PRIMARY KEY,
    imie VARCHAR(100),
    dzial_id INTEGER REFERENCES dzialy2(id)
    ON DELETE SET NULL
);

INSERT INTO dzialy2 (id, nazwa) VALUES (1, 'IT');
INSERT INTO pracownicy2 (imie, dzial_id) VALUES ('Jakub', 1), ('Dariusz', 1);

DELETE FROM dzialy2 WHERE id = 1;
--Po usunięciu działu pracownicy też zostali usunięci.(ON DELETE CASCADE) 
--ale dając ON DELETE SET NULL po usunięciu działu pracownicy zostali zostali, mimo że nie byli już przypisani.

--6
UPDATE zamowienia SET status = 'w realizacji' WHERE status = 'nowe' 
AND data_zamowienia < CURRENT_DATE - INTERVAL '7 days';

--7
DELETE FROM pozycje_zamowien WHERE produkt_id IN (
    SELECT id FROM produkty
    WHERE ilosc_magazyn < 5
);

--nie jest to dobre stosowanie kwerendy, ponieważ stan magazynu sie zmienia. 
--Usuwając pozycje z magazyny, możemy na stałe stracić informacje o zamówieniach i sprzedaży produktów które tam były.

--8
--A
SELECT MAX(id) FROM zamowienia;

BEGIN;
INSERT INTO zamowienia (klient_id, pracownik_id) VALUES (1, 1);
INSERT INTO pozycje_zamowien (zamowienie_id, produkt_id, ilosc, cena_jednostkowa) VALUES (1001, 1, 2, 199.99), (1001, 2, 1, 299.99);
COMMIT;

--B
BEGIN;
INSERT INTO zamowienia (klient_id, pracownik_id) VALUES (1, 1);
INSERT INTO pozycje_zamowien (zamowienie_id, produkt_id, ilosc, cena_jednostkowa) VALUES (1002, 1, 2, 199.99), (1002, -111, 1, 299.99);
--ERROR:  insert or update on table "pozycje_zamowien" violates foreign key constraint "pozycje_zamowien_produkt_id_fkey"
--Key (produkt_id)=(-111) is not present in table "produkty". 
--SQL state: 23503
--Detail: Key (produkt_id)=(-111) is not present in table "produkty".

ROLLBACK;
--ROLLBACK
--Query returned successfully in 33 msec.

/*W pierwszym przypadku zamówienie oraz dwie pozycje zostały zapisane poprzez COMMIT.
W drugiej kwerendzie wyskoczył ERROR, bo produkt nie istniał, po użyciu ROLLBACK zmiany są cofniete. /*