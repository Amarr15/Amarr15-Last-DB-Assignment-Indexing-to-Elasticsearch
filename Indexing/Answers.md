# Part 1 — Indexing Answers

## Task 1.2

The Index Seek was slow because the index key order put the range column (DueAtUtc) before the equality column (Status) Since the B-tree was sorted by DueAtUtc first SQL Server could only seek on DueAtUtc < 2026-01-01 (reading hundreds of thousands of rows / 3,845 pages) and had to check Status = 2 afterward as a residual Predicate on every row it read even though 0 rows actually matched 

How did I fix it?
I changed the index key order to (Status, DueAtUtc) putting the equality condition first and the range condition second This allows SQL Server to seek directly for Status = 2 then apply the date range within those matching entries After the change both conditions are used as Seek Predicates the residual Predicate is empty and Rows Read matches Actual Rows.

## Task 1.3

The index IX_Users_Email was ignored because wrapping the Email column in LOWER(Email) made the condition non SARGable SQL Server could not jump directly in the B-tree and had to scan the entire index across all rows to evaluate LOWER on every value even though the column collation SQL_Latin1_General_CP1_CI_AS is already case insensitive

How did I fix it? 
I removed LOWER from the Email column so the condition stays case insensitive via the collation and updated IX_Users_Email to include IsDeleted in the key and Id PasswordHash Status in INCLUDE Now the query uses an Index Seek on IX_Users_Email with 3 logical reads instead of 2130

## Task 1.4

We have two indexes on the (finance.Payments) table and both start with the same column (InvoiceId) When I tested the two queries I found that SQL Server used IX_Payments_InvoiceId_Status for both queries and did not use IX_Payments_InvoiceId This is because of the Leftmost Prefix Rule which means that a composite index on (InvoiceId, Status) can also support queries that search using (InvoiceId) alone Keeping both indexes is redundant because the second index can already handle both queries It also wastes disk space and memory and slows down INSERT UPDATE and DELETE operations because SQL Server has to maintain both indexes whenever data changes

How did I fix it?
I dropped (IX_Payments_InvoiceId ) and kept (IX_Payments_InvoiceId_Status) the second index because (InvoiceId) is the first key column so it can support both queries and (Amount and PaidAtUtc ) are included in the index This makes the index cover both queries and allows SQL Server to use an Index Seek without RID Lookups

## Task 1.5

The query needed only 505 rows for one section but SQL Server performed full Table Scans across AttendanceSessions AttendanceRecords and Enrollments reading 248929 logical pages total and spending 6733 ms CPU time with Hash Match joins

How did I fix it?
I created three covering non-clustered indexes IX_AttendanceSessions_SectionId IX_AttendanceRecords_AttendanceSessionId and IX_Enrollments_Id with the needed columns in INCLUDE This turns all three Table Scans into pure Index Seeks with no scans or lookups anywhere in the plan

## Task 1.8

1- finance.InvoiceItems Create as is
The suggested index on InvoiceId with Description and LineAmount in INCLUDE matches the query filter and output columns so it gives a covering Index Seek with no lookups

2- finance.Payments Create as is
The suggested index puts the equality column PaymentMethodId first and the range column PaidAtUtc second with InvoiceId and Amount in INCLUDE which gives an Index Seek without lookups

3- operations.AuditLogs Create a changed version
The missing index suggestion put OccurredAtUtc in INCLUDE because DMVs ignore ORDER BY so creating it as suggested would still force a Sort operator Moving OccurredAtUtc DESC into the index key right after ActorUserId gives an ordered Index Seek with no Sort for TOP 50

4- assessment.AssessmentAttempts Create a changed version
The missing index suggestion had no INCLUDE columns which would force RID Lookups back to the 9.4 million row table for AssessmentId and Score Adding INCLUDE for AssessmentId and Score turns it into a covering Index Seek with zero lookups

## Task 1.9

Comparing query a with LIKE both returned 68908 rows and read 6470 logical pages from Announcements because 60 percent of the table matched so SQL Server chose to scan the table to fetch Title after getting matching IDs from the Full-Text index However CPU time dropped from 750 ms with LIKE to 217 ms with Full-Text since text matching used the inverted full-text index instead of scanning every character in Title and Body

Why each returns rows the other misses Full-Text FORMSOF INFLECTIONAL matches word forms and inflections that LIKE misses for example searching study with FORMSOF INFLECTIONAL finds studies and studied while LIKE study misses them On the other hand LIKE exam matches substrings inside unrelated words like example or examination while Full-Text searches whole word tokens and inflections of exam so it ignores example and examination

## Task 1.11

With NEWID as the clustered primary key fragmentation jumped to around 99 percent and page fullness dropped to 67 percent after inserting 200500 rows because random GUIDs insert into random pages and trigger constant page splits Use REORGANIZE when fragmentation is between 5 and 30 percent because it defragments leaf pages online with low overhead and use REBUILD when fragmentation exceeds 30 percent because it recreates the index cleanly and restores page fullness to 98 percent

How did I fix it?
I changed the default constraint from NEWID to NEWSEQUENTIALID and rebuilt PK_Tickets Because NEWSEQUENTIALID generates monotonically increasing GUIDs new rows always append at the end of the clustered B-tree instead of splitting middle pages After inserting 50000 additional rows fragmentation stayed at 0.04 percent and page fullness stayed at 98.44 percent

## Task 1.13

After running the three workload statements 20 times alongside the earlier task queries I checked sys.dm_db_index_usage_stats for finance.Invoices finance.Payments and delivery.Enrollments

The only redundant index IX_Payments_InvoiceId was already dropped in Task 1.4 The remaining six indexes all showed active seeks and are required to keep earlier tasks fast
delivery.Enrollments IX_Enrollments_Id had 2 user_seeks 0 scans 0 updates needed for Task 1.5
delivery.Enrollments IX_Enrollments_StudentId had 21 user_seeks 0 scans 20 updates needed for Task 1.1 and 1.13
delivery.Enrollments IX_Enrollments_Waitlist had 1 user_seek 0 scans 0 updates needed for Task 1.7
finance.Invoices IX_Invoices_Due_Status had 2 user_seeks 20 scans 0 updates needed for Task 1.2
finance.Payments IX_Payments_InvoiceId_Status had 22 user_seeks 0 scans 20 updates needed for Task 1.4 and 1.13
finance.Payments IX_Payments_PaymentMethodId_PaidAtUtc had 1 user_seek 0 scans 0 updates needed for Task 1.8

Because dropping any of these six indexes would break earlier task performance I kept all six and dropped no additional indexes here
