
-- 1.
CREATE TABLE dostawcy (
    id      SERIAL PRIMARY KEY,
    nazwa   VARCHAR(150) NOT NULL,
    nip     VARCHAR(20) UNIQUE NOT NULL,
    email   VARCHAR(150),
    miasto  VARCHAR(100)
);

CREATE TABLE produkty_dostawcy (
    produkt_id          INTEGER NOT NULL REFERENCES produkty(id),
    dostawca_id         INTEGER NOT NULL REFERENCES dostawcy(id),
    cena_zakupu         NUMERIC(10,2) NOT NULL CHECK (cena_zakupu > 0),
    czas_dostawy_dni    INTEGER CHECK (czas_dostawy_dni >= 0),
    PRIMARY KEY (produkt_id, dostawca_id)
);

-- 2.
INSERT INTO dostawcy (nazwa, nip, email, miasto) VALUES
    ('TechHurt Sp. z o.o.', '5213456789', 'kontakt@techhurt.pl', 'Warszawa'),
    ('ElektroMax S.A.', '6129876543', 'zamowienia@elektromax.pl', 'Wroclaw'),
    ('GlobalSupply Polska', '7831122334', 'biuro@globalsupply.pl', 'Poznan'),
    ('MegaDystrybucja', '9456677889', NULL, 'Krakow'),
    ('FastLogistics', '1132244556', 'info@fastlogistics.pl', 'Gdansk'),
    ('NowyDostawca Bez Oferty', '8990011223', 'nowy@dostawca.pl', 'Legnica');

INSERT INTO produkty_dostawcy (produkt_id, dostawca_id, cena_zakupu, czas_dostawy_dni) VALUES
    (1, 1, 120.50, 2),
    (1, 2, 115.00, 3),
    (2, 1, 85.00, 2),
    (3, 1, 210.00, NULL),
    (3, 3, 199.99, 5),
    (4, 2, 45.00, 1),
    (5, 4, 310.00, 4),
    (6, 5, 19.50, 2);

-- 3.
INSERT INTO produkty_dostawcy (produkt_id, dostawca_id, cena_zakupu, czas_dostawy_dni)
VALUES (99999, 1, 50.00, 2);
/*   ERROR:  insert or update on table "produkty_dostawcy" violates foreign key constraint "produkty_dostawcy_produkt_id_fkey"
Key (produkt_id)=(99999) is not present in table "produkty". 

SQL state: 23503
Detail: Key (produkt_id)=(99999) is not present in table "produkty".   */

-- 4a.
SELECT 
    p.id AS produkt_id,
    p.nazwa AS produkt,
    p.cena AS cena_w_sklepie,
    d.nazwa AS dostawca,
    d.miasto,
    pd.cena_zakupu,
    (p.cena - pd.cena_zakupu) AS marza,
    pd.czas_dostawy_dni
FROM produkty_dostawcy pd
JOIN produkty p ON p.id = pd.produkt_id
JOIN dostawcy d ON d.id = pd.dostawca_id
ORDER BY p.id, pd.cena_zakupu ASC;

-- 4b.LEFT JOIN
SELECT 
    d.id,
    d.nazwa AS dostawca,
    d.miasto,
    COUNT(pd.produkt_id) AS liczba_produktow
FROM dostawcy d
LEFT JOIN produkty_dostawcy pd ON d.id = pd.dostawca_id
GROUP BY d.id, d.nazwa, d.miasto
ORDER BY liczba_produktow DESC;