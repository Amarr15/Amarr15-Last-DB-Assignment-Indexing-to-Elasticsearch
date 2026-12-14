# Part 3 — Table Partitioning Answers (Task 3.1)

## Q1: Your strategy, and the before/after numbers.
I chose yearly RANGE RIGHT partitioning on OccurredAtUtc with boundaries from 2022-01-01 through 2027-01-01 because 2020 and 2021 only had 97872 rows combined while 2022 through 2026 each hold between 1.77 million and 3.63 million rows
Before partitioning every query scanned the entire 13.85 million row heap reading 315272 logical pages
After partitioning the one partition query for 2023 read only Partition 3 with 44800 logical pages and 359 ms CPU down from 315272 pages and 1094 ms CPU The two partition query for 2023 and 2024 read 110181 pages and 922 ms CPU down from 315272 pages and 4500 ms CPU The whole table query read 319985 pages and 6813 ms CPU compared to 315272 pages and 5906 ms before

## Q2: Does partitioning always make queries faster?
No Partitioning mainly speeds up queries that trigger partition elimination by filtering on the partition key For queries that read the whole table or skip the partition key partitioning does not help and can add slight overhead as seen in our whole table query going from 315272 pages to 319985 pages

## Q3: What happens when a query doesn't filter by the partition key?
SQL Server cannot eliminate partitions so it must scan every partition in the table In our case without an OccurredAtUtc filter it checks all partitions which removes the read reduction benefit of partitioning

## Q4: How does partitioning help manage and archive old data?
Partitioning lets you manage data at the partition level instead of row by row You can instantly move an entire old year out to an archive table using ALTER TABLE SWITCH PARTITION as a metadata only operation in milliseconds or drop/truncate a single partition without generating huge transaction log growth or long table locks
