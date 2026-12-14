-- Task 2.2 — Backup & Point-in-Time Restore
-- Restore to a separate database at the point just before deletion + verification

USE master;
GO

-- 1. Restore Full Backup into separate database with NORECOVERY
RESTORE DATABASE LmsDev_Restored
FROM DISK = N'E:\SQL - 2025\MSSQL17.MSSQLSERVER\MSSQL\Backup\LmsDev_Full.bak'
WITH
    MOVE N'LmsTrainingLab'     TO N'E:\SQL - 2025\MSSQL17.MSSQLSERVER\MSSQL\DATA\LmsDev_Restored.mdf',
    MOVE N'LmsTrainingLab_log' TO N'E:\SQL - 2025\MSSQL17.MSSQLSERVER\MSSQL\DATA\LmsDev_Restored_log.ldf',
    NORECOVERY,
    REPLACE,
    STATS = 25;
GO

-- 2. Restore Differential Backup with NORECOVERY
RESTORE DATABASE LmsDev_Restored
FROM DISK = N'E:\SQL - 2025\MSSQL17.MSSQLSERVER\MSSQL\Backup\LmsDev_Diff.bak'
WITH NORECOVERY;
GO

-- 3. Restore Transaction Log Backup 1 with NORECOVERY
RESTORE LOG LmsDev_Restored
FROM DISK = N'E:\SQL - 2025\MSSQL17.MSSQLSERVER\MSSQL\Backup\LmsDev_Log1.trn'
WITH NORECOVERY;
GO

-- 4. Restore Transaction Log Backup 2 with NORECOVERY
RESTORE LOG LmsDev_Restored
FROM DISK = N'E:\SQL - 2025\MSSQL17.MSSQLSERVER\MSSQL\Backup\LmsDev_Log2.trn'
WITH NORECOVERY;
GO

-- 5. Restore Transaction Log Backup 3 with STOPAT just before the accidental delete
RESTORE LOG LmsDev_Restored
FROM DISK = N'E:\SQL - 2025\MSSQL17.MSSQLSERVER\MSSQL\Backup\LmsDev_Log3.trn'
WITH STOPAT = '2026-12-12T12:58:49.047',
     RECOVERY;
GO

-- 6. Verification query: deleted rows are back and earlier valid changes are kept
SELECT N'LmsDev (after accidental delete)' AS SourceDb, Title, Status, Body
FROM LmsDev.dbo.Tickets
WHERE Title LIKE N'BackupTest-%'
UNION ALL
SELECT N'LmsDev_Restored (point-in-time before delete)' AS SourceDb, Title, Status, Body
FROM LmsDev_Restored.dbo.Tickets
WHERE Title LIKE N'BackupTest-%'
ORDER BY SourceDb, Title;
GO
