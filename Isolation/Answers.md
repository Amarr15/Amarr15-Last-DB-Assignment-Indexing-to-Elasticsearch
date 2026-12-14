# Part 4 — Transaction Isolation Levels Answers

## Task 4.1
The returned value was a dirty read because Session 2 read uncommitted data while Session 1 was still inside an open transaction After Session 1 rolled back the 2000 EGP payment never actually existed in the database

How did I fix it?
I changed Session 2 to READ COMMITTED which is the isolation level with the least locking that prevents dirty reads Under READ COMMITTED Session 2 waits until Session 1 finishes its rollback and only reads committed data

## Task 4.2
The two SELECTs returned different values because of a non repeatable read Under READ COMMITTED SQL Server releases the shared lock right after the first SELECT finishes so Session 2 was able to update and commit PaidAmount + 1000 before Session 1 ran its second SELECT

How did I fix it?
I changed Session 1 to REPEATABLE READ which holds shared locks on the read rows until the transaction commits This blocks Session 2 from running its UPDATE until Session 1 finishes so both SELECTs return the exact same value

## Task 4.3
The capacity was exceeded to 31 students because under READ COMMITTED both sessions ran COUNT at the same time before either inserted so both read 29 and released their shared locks immediately Then after the delay both saw 29 < 30 and inserted 501 and 502

How did I fix it?
I changed both sessions to SERIALIZABLE which keeps range/table shared locks until commit When both sessions read 29 and then tried to insert each session needed an exclusive lock while blocked by the other session shared lock This caused blocking and a conversion deadlock (Msg 1205) so SQL Server rolled back one session as the deadlock victim and allowed the other to commit leaving exactly 30 students
