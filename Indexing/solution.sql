-- Task 1.1

create index IX_Enrollments_StudentId
on delivery.Enrollments (StudentId)
INCLUDE (SectionId, EnrollmentStatusId, EnrolledAtUtc, FinalGrade)
WITH (DROP_EXISTING = ON);

-- Task 1.2

CREATE INDEX IX_Invoices_Due_Status
    ON finance.Invoices (Status, DueAtUtc)
    INCLUDE (InvoiceNumber, StudentId, TotalAmount)
    WITH (DROP_EXISTING = ON);
SELECT InvoiceNumber, StudentId, TotalAmount, DueAtUtc
FROM finance.Invoices
WHERE Status = 2 AND DueAtUtc < '2026-01-01';

-- Task 1.3

CREATE INDEX IX_Users_Email
    ON [identity].Users (Email, IsDeleted)
    INCLUDE (Id, PasswordHash, Status)
    WITH (DROP_EXISTING = ON);

DECLARE @Email nvarchar(640) = N'it.admin@northbridge.edu';
SELECT Id, PasswordHash, Status
FROM [identity].Users
WHERE Email = @Email AND IsDeleted = 0;

-- Task 1.4

CREATE INDEX IX_Payments_InvoiceId_Status
    ON finance.Payments (InvoiceId, Status)
    INCLUDE (Amount, PaidAtUtc);
SELECT Amount, PaidAtUtc FROM finance.Payments WHERE InvoiceId = 5000;
SELECT Amount, PaidAtUtc FROM finance.Payments WHERE InvoiceId = 5000 AND Status = 1;

-- Task 1.5

CREATE INDEX IX_AttendanceSessions_SectionId
    ON attendance.AttendanceSessions (SectionId)
    INCLUDE (Id, SessionDate);

CREATE INDEX IX_AttendanceRecords_AttendanceSessionId
    ON attendance.AttendanceRecords (AttendanceSessionId)
    INCLUDE (EnrollmentId, AttendanceStatusId, MinutesLate);

CREATE INDEX IX_Enrollments_Id
    ON delivery.Enrollments (Id)
    INCLUDE (StudentId);

SELECT s.SessionDate, r.EnrollmentId, r.AttendanceStatusId, r.MinutesLate, e.StudentId
FROM attendance.AttendanceSessions AS s
JOIN attendance.AttendanceRecords AS r ON r.AttendanceSessionId = s.Id
JOIN delivery.Enrollments        AS e ON e.Id = r.EnrollmentId
WHERE s.SectionId = 1200;

-- Task 1.6

select u.Id, u.Email, u.FirstName, u.LastName, u.Status, u.IsDeleted
from [identity].Users as u
where u.IsDeleted = 0
  and u.Email in (
      SELECT Email
      FROM [identity].Users
      WHERE IsDeleted = 0
      GROUP BY Email
      HAVING COUNT(*) > 1
  )
order by u.Email, u.Id;

CREATE UNIQUE INDEX UX_Users_Email_Active
    ON [identity].Users (Email)
    WHERE IsDeleted = 0;

-- Verification inside BEGIN TRAN ... ROLLBACK (leaves existing data untouched)
SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
SET XACT_ABORT OFF;
BEGIN TRAN;

    ;WITH Dups AS (
        SELECT Id, IsDeleted, ROW_NUMBER() OVER (PARTITION BY Email ORDER BY Id) AS rn
        FROM [identity].Users
        WHERE IsDeleted = 0
    )
    UPDATE Dups SET IsDeleted = 1 WHERE rn > 1;

    CREATE UNIQUE INDEX UX_Users_Email_Active
        ON [identity].Users (Email)
        WHERE IsDeleted = 0;

    -- 1st active user succeeds
    INSERT INTO [identity].Users (Email, PasswordHash, FirstName, LastName, IsDeleted)
    VALUES (N'test.task16@example.com', N'hash1', N'Test', N'One', 0);

    -- 2nd active user with same email fails
    BEGIN TRY
        INSERT INTO [identity].Users (Email, PasswordHash, FirstName, LastName, IsDeleted)
        VALUES (N'test.task16@example.com', N'hash2', N'Test', N'Two', 0);
    END TRY
    BEGIN CATCH
        PRINT N'Expected failure for 2nd active user: ' + ERROR_MESSAGE();
    END CATCH;

    -- Soft-delete 1st user, then reusing the same email succeeds
    UPDATE [identity].Users
    SET IsDeleted = 1
    WHERE Email = N'test.task16@example.com';

    INSERT INTO [identity].Users (Email, PasswordHash, FirstName, LastName, IsDeleted)
    VALUES (N'test.task16@example.com', N'hash2', N'Test', N'Two', 0);

    SELECT Id, Email, IsDeleted
    FROM [identity].Users
    WHERE Email = N'test.task16@example.com';

ROLLBACK;

-- the Verification inside BEGIN TRAN code from ai =><=

-- Task 1.7

CREATE INDEX IX_Enrollments_Waitlist
    ON delivery.Enrollments (SectionId, WaitlistPosition)
    INCLUDE (StudentId)
    WHERE WaitlistPosition IS NOT NULL;

-- Task 1.8

CREATE INDEX IX_InvoiceItems_InvoiceId
    ON finance.InvoiceItems (InvoiceId)
    INCLUDE (Description, LineAmount);

CREATE INDEX IX_Payments_PaymentMethodId_PaidAtUtc
    ON finance.Payments (PaymentMethodId, PaidAtUtc)
    INCLUDE (InvoiceId, Amount);

CREATE INDEX IX_AuditLogs_ActorUserId_OccurredAtUtc
    ON operations.AuditLogs (ActorUserId, OccurredAtUtc DESC)
    INCLUDE (ActionCode, EntityKey);

CREATE INDEX IX_AssessmentAttempts_EnrollmentId_Status
    ON assessment.AssessmentAttempts (EnrollmentId, Status)
    INCLUDE (AssessmentId, Score);

-- Task 1.9

CREATE UNIQUE INDEX UX_Announcements_Id ON communication.Announcements (Id);

CREATE FULLTEXT CATALOG ft_LmsCatalog AS DEFAULT;

CREATE FULLTEXT INDEX ON communication.Announcements (Title, Body)
    KEY INDEX UX_Announcements_Id
    ON ft_LmsCatalog;

GO

SET STATISTICS IO ON;
SET STATISTICS TIME ON;

-- (a) Any form of "exam"
SELECT Id, Title
FROM communication.Announcements
WHERE CONTAINS((Title, Body), N'FORMSOF(INFLECTIONAL, exam)');

-- (b) The phrase "final exam"
SELECT Id, Title
FROM communication.Announcements
WHERE CONTAINS((Title, Body), N'"final exam"');

-- (c) "lecture" within 5 words of "cancelled"
SELECT Id, Title
FROM communication.Announcements
WHERE CONTAINS((Title, Body), N'NEAR((class, cancelled), 5)');

-- (d) Top 10 for "exam schedule", most relevant first
SELECT TOP (10) a.Id, a.Title, ft.[RANK]
FROM communication.Announcements AS a
INNER JOIN FREETEXTTABLE(communication.Announcements, (Title, Body), N'exam schedule', 10) AS ft
    ON a.Id = ft.[KEY]
ORDER BY ft.[RANK] DESC;

-- Task 1.10

CREATE NONCLUSTERED COLUMNSTORE INDEX NCCI_AttendanceRecords_Dashboard
    ON attendance.AttendanceRecords (AttendanceSessionId, AttendanceStatusId, MinutesLate);

SELECT DATEFROMPARTS(YEAR(s.SessionDate), MONTH(s.SessionDate), 1) AS [Month],
       r.AttendanceStatusId,
       COUNT(*) AS Records,
       AVG(CAST(r.MinutesLate AS decimal(9, 2))) AS AvgMinutesLate
FROM attendance.AttendanceRecords AS r
JOIN attendance.AttendanceSessions AS s ON s.Id = r.AttendanceSessionId
GROUP BY DATEFROMPARTS(YEAR(s.SessionDate), MONTH(s.SessionDate), 1), r.AttendanceStatusId
ORDER BY [Month], r.AttendanceStatusId;

-- Task 1.11

CREATE TABLE dbo.Tickets (
    Id           uniqueidentifier NOT NULL DEFAULT NEWID()
                 CONSTRAINT PK_Tickets PRIMARY KEY,
    Title        nvarchar(200)    NOT NULL,
    Body         nvarchar(1000)   NOT NULL,
    Status       tinyint          NOT NULL,
    CreatedAtUtc datetime2        NOT NULL DEFAULT SYSUTCDATETIME()
);

-- 1. Insert 500 realistic tickets
;WITH Nums AS (
    SELECT TOP (500) ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS n
    FROM sys.all_objects
),
Templates AS (
    SELECT v.Title, v.Body
    FROM (VALUES
        (N'Cannot login to student portal', N'Student reports invalid session error after password reset on portal login page.'),
        (N'Course video playback buffering', N'Lecture recording stalls every few minutes on mobile and desktop browsers.'),
        (N'Invoice payment not reflected', N'Student paid tuition installment via card but invoice status still shows pending.'),
        (N'Missing midterm grade on dashboard', N'Instructor uploaded grades yesterday but final score column remains blank.'),
        (N'Enrollment waitlist position stuck', N'Student is first on waitlist despite available seats shown in section catalog.')
    ) AS v(Title, Body)
)
INSERT INTO dbo.Tickets (Title, Body, Status, CreatedAtUtc)
SELECT
    CONCAT(t.Title, N' #', n.n),
    CONCAT(t.Body, N' Reference ticket number ', n.n, '.'),
    CAST((n.n % 4) + 1 AS tinyint),
    DATEADD(SECOND, -n.n * 10, SYSUTCDATETIME())
FROM Nums AS n
CROSS APPLY (
    SELECT TOP (1) Title, Body
    FROM Templates
    ORDER BY CHECKSUM(n.n, Title)
) AS t;

-- 2. Check row count, page count, fragmentation, and page fullness (run after each round)
SELECT
    ips.record_count AS [RowCount],
    ips.page_count AS [PageCount],
    CAST(ips.avg_fragmentation_in_percent AS decimal(5,2)) AS FragmentationPct,
    CAST(ips.avg_page_space_used_in_percent AS decimal(5,2)) AS PageFullnessPct
FROM sys.dm_db_index_physical_stats(DB_ID(), OBJECT_ID('dbo.Tickets'), 1, NULL, 'DETAILED') AS ips
WHERE ips.index_level = 0;

-- Insert in rounds up to 200,000+ rows (4 rounds x 50,000)
DECLARE @round int = 1;
WHILE @round <= 4
BEGIN
    ;WITH Nums AS (
        SELECT TOP (50000) ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS n
        FROM sys.all_objects a CROSS JOIN sys.all_objects b
    )
    INSERT INTO dbo.Tickets (Title, Body, Status, CreatedAtUtc)
    SELECT
        CONCAT(N'Support Ticket R', @round, N'-', n),
        CONCAT(N'Automated batch support issue description for round ', @round, N' item ', n),
        CAST((n % 4) + 1 AS tinyint),
        DATEADD(SECOND, -((@round * 50000) + n), SYSUTCDATETIME())
    FROM Nums;

    SELECT
        @round AS RoundNumber,
        ips.record_count AS [RowCount],
        ips.page_count AS [PageCount],
        CAST(ips.avg_fragmentation_in_percent AS decimal(5,2)) AS FragmentationPct,
        CAST(ips.avg_page_space_used_in_percent AS decimal(5,2)) AS PageFullnessPct
    FROM sys.dm_db_index_physical_stats(DB_ID(), OBJECT_ID('dbo.Tickets'), 1, NULL, 'DETAILED') AS ips
    WHERE ips.index_level = 0;

    SET @round += 1;
END;

-- 3. Fix fragmentation: run both REORGANIZE and REBUILD
ALTER INDEX PK_Tickets ON dbo.Tickets REORGANIZE;
ALTER INDEX PK_Tickets ON dbo.Tickets REBUILD;

-- 4. Redesign: replace NEWID() with NEWSEQUENTIALID() so new inserts stop fragmenting
DECLARE @df sysname, @dropSql nvarchar(400);
SELECT @df = dc.name
FROM sys.default_constraints AS dc
JOIN sys.columns AS c
  ON dc.parent_object_id = c.object_id AND dc.parent_column_id = c.column_id
WHERE dc.parent_object_id = OBJECT_ID('dbo.Tickets') AND c.name = 'Id';

IF @df IS NOT NULL
BEGIN
    SET @dropSql = N'ALTER TABLE dbo.Tickets DROP CONSTRAINT ' + QUOTENAME(@df) + N';';
    EXEC sp_executesql @dropSql;
END;

ALTER TABLE dbo.Tickets
    ADD CONSTRAINT DF_Tickets_Id DEFAULT NEWSEQUENTIALID() FOR Id;

ALTER INDEX PK_Tickets ON dbo.Tickets REBUILD;

-- Verify with 50,000 more rows
;WITH Nums AS (
    SELECT TOP (50000) ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS n
    FROM sys.all_objects a CROSS JOIN sys.all_objects b
)
INSERT INTO dbo.Tickets (Title, Body, Status, CreatedAtUtc)
SELECT
    CONCAT(N'Sequential Ticket #', n),
    CONCAT(N'Ticket inserted after NEWSEQUENTIALID redesign #', n),
    CAST((n % 4) + 1 AS tinyint),
    DATEADD(MILLISECOND, n, SYSUTCDATETIME())
FROM Nums;

SELECT
    ips.record_count AS [RowCount],
    ips.page_count AS [PageCount],
    CAST(ips.avg_fragmentation_in_percent AS decimal(5,2)) AS FragmentationPct,
    CAST(ips.avg_page_space_used_in_percent AS decimal(5,2)) AS PageFullnessPct
FROM sys.dm_db_index_physical_stats(DB_ID(), OBJECT_ID('dbo.Tickets'), 1, NULL, 'DETAILED') AS ips
WHERE ips.index_level = 0;

-- Task 1.12

CREATE INDEX IX_Tickets_CreatedAtUtc_Id
    ON dbo.Tickets (CreatedAtUtc DESC, Id DESC)
    INCLUDE (Title, Body, Status);
GO

-- 1. Keyset pagination (newest first, 20 per page, no OFFSET)
-- Page 1
SELECT TOP (20) Id, Title, Body, Status, CreatedAtUtc
FROM dbo.Tickets
ORDER BY CreatedAtUtc DESC, Id DESC;

-- Next page (example: jumping to Page 5,000 and comparing reads with Page 1)
DECLARE @LastCreatedAtUtc datetime2, @LastId uniqueidentifier;
SELECT @LastCreatedAtUtc = CreatedAtUtc, @LastId = Id
FROM (
    SELECT CreatedAtUtc, Id, ROW_NUMBER() OVER (ORDER BY CreatedAtUtc DESC, Id DESC) AS rn
    FROM dbo.Tickets
) AS t
WHERE rn = 99980;

SET STATISTICS IO ON;
SELECT TOP (20) Id, Title, Body, Status, CreatedAtUtc
FROM dbo.Tickets
ORDER BY CreatedAtUtc DESC, Id DESC;

SELECT TOP (20) Id, Title, Body, Status, CreatedAtUtc
FROM dbo.Tickets
WHERE CreatedAtUtc <= @LastCreatedAtUtc
  AND (CreatedAtUtc < @LastCreatedAtUtc OR Id < @LastId)
ORDER BY CreatedAtUtc DESC, Id DESC;
SET STATISTICS IO OFF;

-- 2. Proof that walking all pages returns every ticket exactly once
CREATE TABLE #SeenTickets (Id uniqueidentifier NOT NULL);
DECLARE @CursorDate datetime2, @CursorId uniqueidentifier;
DECLARE @PageRows int;
DECLARE @Batch TABLE (Id uniqueidentifier, CreatedAtUtc datetime2);

INSERT INTO @Batch (Id, CreatedAtUtc)
SELECT TOP (20) Id, CreatedAtUtc
FROM dbo.Tickets
ORDER BY CreatedAtUtc DESC, Id DESC;

SET @PageRows = @@ROWCOUNT;
INSERT INTO #SeenTickets (Id) SELECT Id FROM @Batch;
SELECT TOP (1) @CursorDate = CreatedAtUtc, @CursorId = Id FROM @Batch ORDER BY CreatedAtUtc ASC, Id ASC;

WHILE @PageRows = 20
BEGIN
    DELETE FROM @Batch;

    INSERT INTO @Batch (Id, CreatedAtUtc)
    SELECT TOP (20) Id, CreatedAtUtc
    FROM dbo.Tickets
    WHERE CreatedAtUtc <= @CursorDate
      AND (CreatedAtUtc < @CursorDate OR Id < @CursorId)
    ORDER BY CreatedAtUtc DESC, Id DESC;

    SET @PageRows = @@ROWCOUNT;

    IF @PageRows > 0
    BEGIN
        INSERT INTO #SeenTickets (Id)
        SELECT Id FROM @Batch;

        SELECT TOP (1) @CursorDate = CreatedAtUtc, @CursorId = Id
        FROM @Batch
        ORDER BY CreatedAtUtc ASC, Id ASC;
    END
END;

SELECT
    (SELECT COUNT(*) FROM dbo.Tickets) AS TotalTicketsInTable,
    COUNT(*) AS TotalRowsReturnedAcrossAllPages,
    COUNT(DISTINCT Id) AS DistinctTicketsReturned
FROM #SeenTickets;

DROP TABLE #SeenTickets;

-- Task 1.13

DECLARE @i int = 0;
WHILE @i < 20
BEGIN
    UPDATE finance.Payments SET Status = Status WHERE InvoiceId = 5000;
    UPDATE delivery.Enrollments SET EnrollmentStatusId = EnrollmentStatusId WHERE StudentId = 15000;
    SELECT InvoiceNumber, TotalAmount FROM finance.Invoices WHERE StudentId = 15000;
    SET @i += 1;
END;

SELECT
    OBJECT_SCHEMA_NAME(i.object_id) + '.' + OBJECT_NAME(i.object_id) AS TableName,
    i.name AS IndexName,
    ISNULL(u.user_seeks, 0) AS user_seeks,
    ISNULL(u.user_scans, 0) AS user_scans,
    ISNULL(u.user_lookups, 0) AS user_lookups,
    ISNULL(u.user_updates, 0) AS user_updates
FROM sys.indexes AS i
LEFT JOIN sys.dm_db_index_usage_stats AS u
    ON i.object_id = u.object_id AND i.index_id = u.index_id AND u.database_id = DB_ID()
WHERE i.object_id IN (
    OBJECT_ID('finance.Invoices'),
    OBJECT_ID('finance.Payments'),
    OBJECT_ID('delivery.Enrollments')
)
  AND i.index_id > 0
ORDER BY TableName, i.name;
