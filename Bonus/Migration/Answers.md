# Bonus 2 — Migration Answers

## Q1 Which data types or features needed changes?

SQL Server `tinyint`, `bit`, `nvarchar`, `datetime2`, `uniqueidentifier`, and `rowversion` need PostgreSQL type mappings. T-SQL defaults, `ISJSON`, bracket quoting, `TOP`, and computed columns also need PostgreSQL equivalents. Identity sequences must be synchronized after bulk loading.

## Q2 What if new rows were inserted into SQL Server while the migration ran?

The source was kept read-only for this lab. In a live migration, changes made during the initial copy must be captured with CDC or transaction-log replication and replayed to PostgreSQL before cutover; otherwise rows can be missed.

## Q3 How would you do this in production with minimal downtime?

Take a consistent initial snapshot, continuously replicate changes with CDC/logical replication, validate the target while changes keep flowing, briefly pause writes, apply the final change backlog, then switch the application connection and monitor. Keep a tested rollback route to SQL Server.

## Q4 How would you prove no data was lost?

Compare exact per-table row counts from a consistent snapshot, verify schema and constraint inventories, compare key ranges and deterministic checksums by table/chunk, and reconcile CDC offsets through the cutover point. Test representative reads and writes on the target.

## Q5 The migration worked, but the app fails on PostgreSQL. What do you do?

Capture the failing query and application error, check provider and connection settings, then identify SQL Server-specific SQL, type assumptions, identity handling, and transaction differences. Fix and test the compatibility issue against PostgreSQL before retrying cutover.
