# Library Management System

Ett mindre biblioteksprogram med MySQL 8+, Python och MySQL Connector. DBeaver används för att köra SQL och inspektera databasen.

## Funktioner
- Medlemmar, böcker, författare, kategorier och fysiska exemplar.
- Sökning med WHERE/LIKE, sortering och paginering.
- Lån och återlämning med transaktioner, COMMIT och ROLLBACK.
- JOIN, GROUP BY, HAVING, aggregat, subqueries, CTE och window functions.
- VIEW, stored procedure och index.
- GRANT/REVOKE, least privilege, backup/restore och Data Warehouse-exempel.

## Python
From projektmappen, starta databasen:
```bash
docker compose -f database/docker-compose.yaml up -d
```
Ange `DB_PASSWORD` med samma lösenord som `MYSQL_PASSWORD` i `docker-compose.yaml`, och starta sedan programmet:
```bash
export DB_PASSWORD="your database password"
python app/main.py
```
På Windows PowerShell, använd `$env:DB_PASSWORD="your database password"` i stället för `export`. Konfigurationsvärden som värd och port finns i `app/config.json`. Publicera aldrig lösenord.

## Testa
- Sök på Harry eller Astrid.
- Lägg till en medlem.
- Hämta ID:n med `SELECT * FROM members;` och `SELECT * FROM book_copies;`.
- Låna ett ledigt exemplar. Försök låna samma exemplar igen; programmet ska neka.
- Återlämna med loan_id och visa försenade lån.

## Datamodell och säkerhet
`members` till `loans` är One-to-Many. `books` till `authors` och `categories` är Many-to-Many via kopplingstabeller. Primärnycklar, främmande nycklar, UNIQUE, NOT NULL och CHECK skyddar dataintegriteten. Python använder parametriserade frågor för att minska SQL-injektion. InnoDB ger transaktioner och referensintegritet.

## Drift och analys
Backup:
```bash
mysqldump -u root -p library_db > library_backup.sql
```
Återställ till en testdatabas:
```bash
mysql -u root -p library_db < library_backup.sql
```
Testa alltid återställning. `EXPLAIN ANALYZE` används för att undersöka index och frågeplan. Primary/replica-replikering kräver minst två MySQL-instanser och konfigureras på servernivå; den är därför en separat labb, inte en del av den lilla Python-applikationen.

`database/analytics.sql` visar ETL till ett stjärnschema med fact- och dimensionstabeller. Snöflingeschema beskrivs som en möjlig vidare normalisering av dimensioner.
