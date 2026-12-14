-- Part 3: Table Partitioning (Task 3.1)
-- Partition operations.AuditLogs on OccurredAtUtc

SET NOCOUNT ON;
SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
GO

-- 1. Check the date distribution of rows to choose a partitioning strategy
SELECT YEAR(OccurredAtUtc) AS Yr, COUNT(*) AS Cnt
FROM operations.AuditLogs
GROUP BY YEAR(OccurredAtUtc)
ORDER BY Yr;
GO

-- 2. Create partition function, partition scheme, and partitioned clustered index on OccurredAtUtc
CREATE PARTITION FUNCTION pf_AuditLogs_Year (datetime2(0))
AS RANGE RIGHT FOR VALUES (
    '2022-01-01',
    '2023-01-01',
    '2024-01-01',
    '2025-01-01',
    '2026-01-01',
    '2027-01-01'
);
GO

CREATE PARTITION SCHEME ps_AuditLogs_Year
AS PARTITION pf_AuditLogs_Year
ALL TO ([PRIMARY]);
GO

CREATE CLUSTERED INDEX CIX_AuditLogs_OccurredAtUtc
    ON operations.AuditLogs (OccurredAtUtc, Id)
    ON ps_AuditLogs_Year (OccurredAtUtc);
GO

-- 3. Show rows and storage size per partition
SELECT
    p.partition_number,
    prv.value AS BoundaryStart,
    p.rows AS [RowCount],
    CAST(SUM(au.total_pages) * 8.0 / 1024 AS decimal(10, 2)) AS TotalSizeMB,
    CAST(SUM(au.used_pages) * 8.0 / 1024 AS decimal(10, 2)) AS UsedSizeMB
FROM sys.partitions AS p
JOIN sys.indexes AS i
    ON p.object_id = i.object_id AND p.index_id = i.index_id
JOIN sys.allocation_units AS au
    ON p.partition_id = au.container_id
LEFT JOIN sys.partition_schemes AS ps
    ON i.data_space_id = ps.data_space_id
LEFT JOIN sys.partition_range_values AS prv
    ON ps.function_id = prv.function_id AND prv.boundary_id = p.partition_number - 1
WHERE p.object_id = OBJECT_ID('operations.AuditLogs')
  AND i.index_id = 1
GROUP BY p.partition_number, prv.value, p.rows
ORDER BY p.partition_number;
GO

-- 4. Compare queries hitting one partition, several partitions, and the whole table
SET STATISTICS IO, TIME ON;

-- One partition (Year 2023 -> Partition 3 only)
SELECT COUNT(ClientIpAddress) AS Year2023
FROM operations.AuditLogs
WHERE OccurredAtUtc >= CAST('2023-01-01' AS datetime2(0))
  AND OccurredAtUtc <  CAST('2024-01-01' AS datetime2(0));

-- Several partitions (Years 2023-2024 -> Partitions 3 and 4)
SELECT COUNT(ClientIpAddress) AS Years2023_2024
FROM operations.AuditLogs
WHERE OccurredAtUtc >= CAST('2023-01-01' AS datetime2(0))
  AND OccurredAtUtc <  CAST('2025-01-01' AS datetime2(0));

-- Whole table (all partitions)
SELECT COUNT(ClientIpAddress) AS WholeTable
FROM operations.AuditLogs;

SET STATISTICS IO, TIME OFF;
GO

-- 5. Add a new partition for future records (2028+)
ALTER PARTITION SCHEME ps_AuditLogs_Year NEXT USED [PRIMARY];
ALTER PARTITION FUNCTION pf_AuditLogs_Year() SPLIT RANGE ('2028-01-01');
GO

-- Verify new partition list
SELECT
    p.partition_number,
    prv.value AS BoundaryStart,
    p.rows AS [RowCount]
FROM sys.partitions AS p
JOIN sys.indexes AS i
    ON p.object_id = i.object_id AND p.index_id = i.index_id
LEFT JOIN sys.partition_schemes AS ps
    ON i.data_space_id = ps.data_space_id
LEFT JOIN sys.partition_range_values AS prv
    ON ps.function_id = prv.function_id AND prv.boundary_id = p.partition_number - 1
WHERE p.object_id = OBJECT_ID('operations.AuditLogs')
  AND i.index_id = 1
ORDER BY p.partition_number;
GO
