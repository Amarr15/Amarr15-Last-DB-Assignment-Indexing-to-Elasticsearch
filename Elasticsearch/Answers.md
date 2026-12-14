# Part 6 — Elasticsearch Answers

## Task 6.4
Elasticsearch did not pick up the title change automatically because it is a completely separate search engine and data store with no built-in connection or trigger watching SQL Server tables After importing the initial snapshot via Bulk API Elasticsearch keeps its own copy of the documents so future updates in SQL Server must be synced explicitly through application dual-writes an Outbox/background sync job or a Change Data Capture pipeline
