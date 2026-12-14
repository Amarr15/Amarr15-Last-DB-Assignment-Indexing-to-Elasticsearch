
-- SETUP — RUN ONCE (and to reset to 29 rows)

IF OBJECT_ID('dbo.CourseRegistrations') IS NOT NULL
    DROP TABLE dbo.CourseRegistrations;

CREATE TABLE dbo.CourseRegistrations (
    CourseId  int NOT NULL,
    StudentId int NOT NULL
);

INSERT INTO dbo.CourseRegistrations (CourseId, StudentId) -- 29 students in course 10
SELECT 10, 1000 + n
FROM (SELECT TOP (29) n = ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) FROM sys.all_objects) AS x;


-- RUN IN BOTH SESSIONS AT THE SAME TIME (Fixed with SERIALIZABLE)

SET TRANSACTION ISOLATION LEVEL SERIALIZABLE;
BEGIN TRANSACTION;

DECLARE @Count INT;
SELECT @Count = COUNT(*) FROM dbo.CourseRegistrations WHERE CourseId = 10;

WAITFOR DELAY '00:00:10';

IF @Count < 30
    INSERT INTO dbo.CourseRegistrations (CourseId, StudentId)
    VALUES (10, 501); -- use 502 in Session 2

COMMIT;

-- Verify final count (30 or less)
SELECT COUNT(*) AS Course10Count
FROM dbo.CourseRegistrations
WHERE CourseId = 10;
