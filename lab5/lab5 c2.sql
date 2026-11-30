

-- 1. Utworzenie znormalizowanych tabel (z końcówką _norm, żeby nie gryzły się z tabelami sklepu)
CREATE TABLE klienci_norm (
    id          SERIAL PRIMARY KEY,
    imie        VARCHAR(50) NOT NULL,
    nazwisko    VARCHAR(50) NOT NULL,
    email       VARCHAR(150) UNIQUE NOT NULL,
    miasto      VARCHAR(100)
);

CREATE TABLE produkty_norm (
    id          SERIAL PRIMARY KEY,
    nazwa       VARCHAR(150) UNIQUE NOT NULL,
    kategoria   VARCHAR(100),
    cena        NUMERIC(10,2) NOT NULL
);

CREATE TABLE sprzedaz_norm (
    id              SERIAL PRIMARY KEY,
    klient_id       INTEGER NOT NULL REFERENCES klienci_norm(id),
    produkt_id      INTEGER NOT NULL REFERENCES produkty_norm(id),
    data_sprzedazy  DATE NOT NULL,
    ilosc           INTEGER NOT NULL
);

-- 2. Migracja unikalnych klientów i produktów
INSERT INTO klienci_norm (imie, nazwisko, email, miasto)
SELECT DISTINCT klient_imie, klient_nazwisko, klient_email, klient_miasto
FROM sprzedaz_flat;

INSERT INTO produkty_norm (nazwa, kategoria, cena)
SELECT DISTINCT produkt_nazwa, produkt_kategoria, produkt_cena
FROM sprzedaz_flat;

-- 3. Migracja faktów sprzedaży przez JOIN
INSERT INTO sprzedaz_norm (klient_id, produkt_id, data_sprzedazy, ilosc)
SELECT k.id, p.id, sf.data_sprzedazy, sf.ilosc
FROM sprzedaz_flat sf
JOIN klienci_norm k ON k.email = sf.klient_email
JOIN produkty_norm p ON p.nazwa = sf.produkt_nazwa;

-- 4. Weryfikacja (odpalaj pojedynczo dla sprawdzenia)
SELECT COUNT(*) AS wiersze_flat FROM sprzedaz_flat;
SELECT COUNT(*) AS wiersze_norm FROM sprzedaz_norm;
SELECT COUNT(*) AS unikalni_klienci FROM klienci_norm;
SELECT COUNT(*) AS unikalne_produkty FROM produkty_norm;

/*
UZASADNIENIE NORMALIZACJI:
Rozbicie tabeli sprzedaz_flat na trzy osobne tabele (klienci_norm, produkty_norm, sprzedaz_norm)
eliminuje redundancję danych oraz trzy główne anomalie. Po pierwsze, usuwa anomalię aktualizacji —
zmiana adresu e-mail lub miasta klienta czy ceny produktu wymaga teraz modyfikacji tylko jednego wiersza,
zamiast wielu rekordów sprzedaży. Po drugie, eliminuje anomalię wstawiania, ponieważ można dodać nowego
klienta lub produkt do bazy, zanim dojdzie do jakiejkolwiek transakcji. Po trzecie, zapobiega anomalii
usuwania — skasowanie rekordu sprzedaży nie powoduje bezpowrotnej utraty danych klienta ani produktu.
*/