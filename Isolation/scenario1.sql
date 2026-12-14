-- Task 4.1 — Unconfirmed Payment (Fixed)

-- SESSION 1
BEGIN TRANSACTION;

UPDATE finance.Invoices
SET PaidAmount = PaidAmount + 2000
WHERE Id = 100; -- (or Id = 15 if Id = 100 hits CK_Invoices_Amounts)

WAITFOR DELAY '00:00:15';

ROLLBACK;

-- SESSION 2 (Fixed with READ COMMITTED)

SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

SELECT PaidAmount
FROM finance.Invoices
WHERE Id = 100; -- (or Id = 15)
