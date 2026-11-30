
-- 1. Utworzenie tabeli recenzje
CREATE TABLE recenzje (
    id          SERIAL PRIMARY KEY,
    produkt_id  INTEGER NOT NULL REFERENCES produkty(id),
    klient_id   INTEGER NOT NULL REFERENCES klienci(id),
    ocena       INTEGER NOT NULL,
    tresc       VARCHAR(255)
);

-- 2. Ograniczenie CHECK (ocena 1-5)
ALTER TABLE recenzje
ADD CONSTRAINT chk_ocena_zakres CHECK (ocena BETWEEN 1 AND 5);

-- 3. Ograniczenie UNIQUE (jeden klient = jedna recenzja na dany produkt)
ALTER TABLE recenzje
ADD CONSTRAINT uq_klient_produkt UNIQUE (klient_id, produkt_id);

-- 4. Trzy modyfikacje schematu przez ALTER TABLE
ALTER TABLE recenzje ADD COLUMN data_dodania DATE DEFAULT CURRENT_DATE;
ALTER TABLE recenzje ALTER COLUMN tresc TYPE TEXT;
ALTER TABLE recenzje RENAME COLUMN tresc TO komentarz;

-- 5. Testy ograniczeń (odpalaj pojedynczo!)
INSERT INTO recenzje (produkt_id, klient_id, ocena, komentarz)
VALUES (1, 1, 10, 'Za wysoka ocena');
-- Błąd: ERROR: new row for relation "recenzje" violates check constraint "chk_ocena_zakres"
-- Test CHECK (wywali błąd)
-- Poprawny wpis (przejdzie)
INSERT INTO recenzje (produkt_id, klient_id, ocena, komentarz)
VALUES (1, 1, 5, 'Super produkt, polecam!');


INSERT INTO recenzje (produkt_id, klient_id, ocena, komentarz)
VALUES (1, 1, 4, 'Druga recenzja tego samego produktu');
-- Błąd: ERROR: duplicate key value violates unique constraint "uq_klient_produkt"
-- Test UNIQUE (ten sam klient i ten sam produkt -> wywali błąd)