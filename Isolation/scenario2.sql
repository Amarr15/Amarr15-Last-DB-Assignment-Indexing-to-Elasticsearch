
-- SESSION 1 (Fixed with REPEATABLE READ)

SET TRANSACTION ISOLATION LEVEL REPEATABLE READ;

BEGIN TRANSACTION;

SELECT PaidAmount
FROM finance.Invoices WHERE Id = 100; -- (or Id = 15)

WAITFOR DELAY '00:00:15';

SELECT PaidAmount
FROM finance.Invoices WHERE Id = 100; -- (or Id = 15)

COMMIT;


-- SESSION 2

UPDATE finance.Invoices
SET PaidAmount = PaidAmount + 1000
WHERE Id = 100; -- (or Id = 15)
