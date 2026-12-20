-- 1.
SELECT
    pp.papildomosPaslaugosPavadinimas,
    op.kaina
FROM OperatoriausPapildomaPaslauga AS op
INNER JOIN PapildomaPaslauga AS pp
    ON pp.papildomosPaslaugosID = op.papildomosPaslaugosID
INNER JOIN Operatorius AS o
    ON o.operatoriausID = op.operatoriausID
WHERE RTRIM(o.operatoriausPavadinimas) = N'Tele2'
ORDER BY pp.papildomosPaslaugosPavadinimas;

-- 2.
SELECT
    o.operatoriausPavadinimas,
    pp.papildomosPaslaugosPavadinimas,
    op.kaina
FROM Operatorius AS o
INNER JOIN OperatoriausPapildomaPaslauga AS op
    ON op.operatoriausID = o.operatoriausID
INNER JOIN PapildomaPaslauga AS pp
    ON pp.papildomosPaslaugosID = op.papildomosPaslaugosID
ORDER BY o.operatoriausPavadinimas, pp.papildomosPaslaugosPavadinimas;

-- 3.
SELECT
    z.zonosPavadinimas,
    COUNT(s.saliesKodas) AS valstybiuKiekis
FROM Zona AS z
LEFT JOIN Salis AS s
    ON s.zonosID = z.zonosID
GROUP BY z.zonosID, z.zonosPavadinimas
ORDER BY z.zonosID;

-- 4.
SELECT TOP (1) WITH TIES
    o.operatoriausPavadinimas
FROM Salis AS s
INNER JOIN PaslaugosKainaZonoje AS pkz
    ON pkz.zonosID = s.zonosID
INNER JOIN Paslauga AS p
    ON p.paslaugosID = pkz.paslaugosID
INNER JOIN Operatorius AS o
    ON o.operatoriausID = pkz.operatoriausID
WHERE s.saliesPavadinimas = N'Meksika'
  AND p.paslaugosPavadinimas = N'Skambučiai į užsienio tinklus, Eur/min.'
ORDER BY pkz.kaina DESC;

-- 5.
SELECT TOP (1) WITH TIES
    o.operatoriausPavadinimas,
    ip.intPlanoPavadinimas,
    CAST
    (
        CAST(ip.kaina AS decimal(18, 6)) / NULLIF(ip.kiekisMB, 0)
        AS decimal(18, 6)
    ) AS vienoMBKaina
FROM InternetoPlanas AS ip
INNER JOIN Operatorius AS o
    ON o.operatoriausID = ip.operatoriausID
WHERE NOT EXISTS
(
    SELECT 1
    FROM Planas AS p
    WHERE p.internetoPlanoID = ip.internetoPlanoID
)
ORDER BY
    CAST(ip.kaina AS decimal(18, 6)) / NULLIF(ip.kiekisMB, 0);

-- 6.
SELECT
    o.operatoriausPavadinimas,
    CAST
    (
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER ()
        AS decimal(5, 2)
    ) AS abonentuProcentas
FROM Abonentas AS a
INNER JOIN Planas AS p
    ON p.planoID = a.planoID
INNER JOIN Operatorius AS o
    ON o.operatoriausID = p.operatoriausID
GROUP BY o.operatoriausID, o.operatoriausPavadinimas
ORDER BY abonentuProcentas DESC;

-- 7.
SELECT TOP (3) WITH TIES
    p.planoPavadinimas,
    COUNT(a.abonentoID) AS abonentuKiekis
FROM Planas AS p
LEFT JOIN Abonentas AS a
    ON a.planoID = p.planoID
GROUP BY p.planoID, p.planoPavadinimas
ORDER BY COUNT(a.abonentoID) DESC;

-- 8.
SELECT TOP (10)
    CONCAT(a.vardas, N' ', a.pavarde) AS pilnasVardas,
    m.miestoPavadinimas,
    ab.numeris,
    ab.sutartiesPradzia,
    ab.sutartiesPabaiga,
    o.operatoriausPavadinimas,
    p.planoPavadinimas,
    CAST
    (
        CASE
            WHEN EXISTS
            (
                SELECT 1
                FROM UzsakytasInternetoPlanas AS uip
                WHERE uip.abonentoID = ab.abonentoID
            ) THEN 1
            ELSE 0
        END AS bit
    ) AS arUzsakytasPapildomasInternetoPlanas,
    CAST
    (
        CASE
            WHEN EXISTS
            (
                SELECT 1
                FROM UzsakytaPapildomaPaslauga AS upp
                WHERE upp.abonentoID = ab.abonentoID
            ) THEN 1
            ELSE 0
        END AS bit
    ) AS arUzsakytaPapildomuPaslaugu
FROM Abonentas AS ab
INNER JOIN Asmuo AS a
    ON a.asmensID = ab.asmensID
INNER JOIN Miestas AS m
    ON m.miestoID = a.miestoID
INNER JOIN Planas AS p
    ON p.planoID = ab.planoID
INNER JOIN Operatorius AS o
    ON o.operatoriausID = p.operatoriausID
ORDER BY NEWID();

-- 9.
SELECT TOP (5)
    CONCAT(a.vardas, N' ', a.pavarde) AS pilnasVardas,
    ab.numeris,
    COUNT_BIG(*) AS skambuciuKiekis
FROM RysysP2P AS r
INNER JOIN Abonentas AS ab
    ON ab.abonentoID = r.abonentoID
INNER JOIN Asmuo AS a
    ON a.asmensID = ab.asmensID
WHERE r.rysioPradzia >= '20251001'
  AND r.rysioPradzia < '20251101'
  AND r.rysioInicializavimoVieta IS NULL
  AND r.paslaugosID IN (1, 4, 6)
GROUP BY ab.abonentoID, a.vardas, a.pavarde, ab.numeris
ORDER BY COUNT_BIG(*) DESC;

-- 10.
SELECT TOP (1) WITH TIES
    s.saliesPavadinimas,
    COUNT_BIG(*) AS skambuciuKiekis
FROM RysysP2P AS r
INNER JOIN Salis AS s
    ON s.saliesKodas = r.adresatoSalis
INNER JOIN Paslauga AS p
    ON p.paslaugosID = r.paslaugosID
WHERE p.paslaugosPavadinimas = N'Skambučiai į užsienio tinklus, Eur/min.'
GROUP BY s.saliesKodas, s.saliesPavadinimas
ORDER BY COUNT_BIG(*) DESC;
