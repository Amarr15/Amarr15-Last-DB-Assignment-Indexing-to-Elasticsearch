-- Task 2.2 — Backup & Point-in-Time Restore
-- Recovery Model + Day 1 & Day 2 Backups

USE master;
GO

ALTER DATABASE LmsDev SET RECOVERY FULL;
GO

USE LmsDev;
GO

-- ==========================================
-- DAY 1
-- ==========================================

-- 1. Create a Full Backup
BACKUP DATABASE LmsDev
TO DISK = N'E:\SQL - 2025\MSSQL17.MSSQLSERVER\MSSQL\Backup\LmsDev_Full.bak'
WITH INIT, COMPRESSION, STATS = 25;
GO

-- 2. Insert new records
INSERT INTO dbo.Tickets (Title, Body, Status)
VALUES
    (N'BackupTest-Day1-Insert1', N'Day 1 initial ticket to be updated later', 1),
    (N'BackupTest-Day1-DeleteValid', N'Day 1 ticket to be legitimately deleted later', 1),
    (N'BackupTest-Important-1', N'Critical VIP student ticket 1', 1),
    (N'BackupTest-Important-2', N'Critical VIP student ticket 2', 1);
GO

-- 3. Create a Differential Backup
BACKUP DATABASE LmsDev
TO DISK = N'E:\SQL - 2025\MSSQL17.MSSQLSERVER\MSSQL\Backup\LmsDev_Diff.bak'
WITH DIFFERENTIAL, INIT, COMPRESSION;
GO

-- 4. Run more inserts, updates, and deletes
INSERT INTO dbo.Tickets (Title, Body, Status)
VALUES (N'BackupTest-Day1-AfterDiff', N'Day 1 ticket inserted after differential backup', 1);

UPDATE dbo.Tickets
SET Title = N'BackupTest-Day1-Insert1-Updated'
WHERE Title = N'BackupTest-Day1-Insert1';

DELETE FROM dbo.Tickets
WHERE Title = N'BackupTest-Day1-DeleteValid';
GO

-- 5. Create a Transaction Log Backup
BACKUP LOG LmsDev
TO DISK = N'E:\SQL - 2025\MSSQL17.MSSQLSERVER\MSSQL\Backup\LmsDev_Log1.trn'
WITH INIT, COMPRESSION;
GO

-- ==========================================
-- DAY 2 (or later)
-- ==========================================

-- 1. Modify more data, then create another Transaction Log Backup
INSERT INTO dbo.Tickets (Title, Body, Status)
VALUES (N'BackupTest-Day2-ValidInsert', N'Day 2 valid ticket before accidental delete', 1);

UPDATE dbo.Tickets
SET Status = 2
WHERE Title = N'BackupTest-Important-1';

BACKUP LOG LmsDev
TO DISK = N'E:\SQL - 2025\MSSQL17.MSSQLSERVER\MSSQL\Backup\LmsDev_Log2.trn'
WITH INIT, COMPRESSION;
GO

-- Capture exact time just before accidental deletion
WAITFOR DELAY '00:00:02';
DECLARE @TimeBeforeDelete datetime2(3) = SYSDATETIME();
SELECT CONVERT(varchar(30), @TimeBeforeDelete, 121) AS TimeBeforeDelete;
WAITFOR DELAY '00:00:02';

-- 2. Accidentally delete important records
DELETE FROM dbo.Tickets
WHERE Title LIKE N'BackupTest-Important-%';

-- Log Backup 3 captures the delete so STOPAT can recover right before it
BACKUP LOG LmsDev
TO DISK = N'E:\SQL - 2025\MSSQL17.MSSQLSERVER\MSSQL\Backup\LmsDev_Log3.trn'
WITH INIT, COMPRESSION;
GO
