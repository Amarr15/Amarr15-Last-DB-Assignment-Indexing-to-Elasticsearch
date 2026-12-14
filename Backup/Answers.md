# Part 2 — Backup & Point-in-Time Restore Answers (Task 2.2)

## Q1: Why is the Full Backup alone not enough?
A Full Backup only captures the database at one moment in time so any inserts updates or deletes done after it would be lost without Differential and Transaction Log backups Also without Transaction Log backups under the Full recovery model you cannot do point-in-time recovery to stop right before an accidental delete

## Q2: What happens if one required Transaction Log Backup is missing?
The Transaction Log chain breaks at that missing file SQL Server requires an unbroken sequence of LSNs from one log backup to the next so you can only restore up to the last log backup before the gap and any changes inside or after the missing log backup cannot be recovered

## Q3: Can you skip an earlier Differential Backup when a newer one exists?
Yes because every Differential Backup is cumulative and contains all data pages changed since the last Full Backup You only restore the Full Backup followed by the newest Differential Backup and then apply the Transaction Log backups taken after that newest Differential Backup
