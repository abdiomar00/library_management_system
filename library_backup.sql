mysqldump -u root -p library_db > library_backup.sql
mysql -u root -p library_db < library_backup.sql