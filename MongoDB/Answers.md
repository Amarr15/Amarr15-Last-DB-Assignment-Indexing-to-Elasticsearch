# Part 5 — MongoDB Answers

## Task 5.8
Before creating the index searching for a product by Name used the COLLSCAN stage and examined all 36 documents in the collection to return 1 matching document

After creating the index on Name the query plan changed to IXSCAN (with FETCH to read the document) and examined only 1 index key and 1 document to return the 1 matching document
