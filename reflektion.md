# Reflektion – Library Management System

## Arkitektur och normalisering
Jag valde en relationsdatabas eftersom bibliotekets information har tydliga samband och behöver vara konsekvent. Böcker och fysiska exemplar är separerade: en titel kan ha flera exemplar med egna streckkoder och status. En medlem kan ha många lån (One-to-Many). Böcker och författare samt böcker och kategorier har Many-to-Many-relationer via kopplingstabeller. Detta minskar upprepning och gör modellen lättare att vidareutveckla.

## Dataintegritet
Primärnycklar identifierar rader och främmande nycklar skyddar relationerna. UNIQUE används för e-post, ISBN och streckkod. NOT NULL, CHECK och lämpliga datatyper begränsar ogiltiga värden. InnoDB används för transaktioner och referensintegritet.

## Säkerhet
Applikationen använder parametriserade SQL-frågor för att motverka SQL-injektion. Lösenord ska hållas utanför källkod och versionshantering. GRANT och REVOKE visar least privilege: varje konto får bara behörigheter som behövs. I produktion behövs även autentisering, rollbaserad åtkomst, TLS, loggning och säker personuppgiftshantering.

## Transaktioner och drift
Ett lån kräver kontroll av exemplar, skapande av lånerad och uppdatering av exemplarets status. Dessa steg utförs i en transaktion. SELECT FOR UPDATE låser exemplaret medan lånet skapas, vilket minskar risken för dubbelutlåning. Vid fel används ROLLBACK, annars COMMIT. Backup måste testas genom återläsning. Primary/replica kan ge bättre läskapacitet men kräver separat serverkonfiguration.

## Analys och framtida utveckling
En VIEW förenklar katalogsökning. Index väljs efter mätning med EXPLAIN ANALYZE. CTE, subqueries och window functions används i rapporter. Ett separat Data Warehouse med faktatabell och dimensioner stödjer historisk analys. Senare kan systemet byggas ut med reservationkö, avgifter, flera filialer och webbgränssnitt.
