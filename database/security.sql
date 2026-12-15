-- Run as administrator. Replace example passwords before use.
CREATE USER IF NOT EXISTS 'library_app'@'localhost' IDENTIFIED BY 'CHANGE_THIS_PASSWORD';
GRANT SELECT,INSERT,UPDATE,DELETE,EXECUTE ON library_db.* TO 'library_app'@'localhost';

CREATE USER IF NOT EXISTS 'library_report'@'localhost' IDENTIFIED BY 'CHANGE_THIS_REPORT_PASSWORD';
GRANT SELECT,SHOW VIEW ON library_db.* TO 'library_report'@'localhost';

SHOW GRANTS FOR 'library_app'@'localhost';
REVOKE DELETE ON library_db.* FROM 'library_app'@'localhost';
-- Re-grant DELETE only if the application genuinely needs it.
