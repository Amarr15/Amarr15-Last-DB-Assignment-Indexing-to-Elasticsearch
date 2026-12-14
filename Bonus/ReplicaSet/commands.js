// Bonus 1 — MongoDB Replica Set (every command, in order, incl. failover)

// 1. Start 3 nodes (Terminal)

// docker compose up -d
// docker exec -it mongo1 mongosh


// 2. Join them into a replica set (mongosh on mongo1)

rs.initiate({
  _id: "rs0",
  members: [
    { _id: 0, host: "mongo1:27017" },
    { _id: 1, host: "mongo2:27017" },
    { _id: 2, host: "mongo3:27017" }
  ]
});

rs.status();


// 3. Connect to the whole set, write, then read

// Terminal:
// docker exec -it mongo1 mongosh "mongodb://mongo1:27017,mongo2:27017,mongo3:27017/?replicaSet=rs0"

use academy;

db.students.insertOne({ name: "Ahmed", course: "Backend .NET", balance: 5000 });

db.getMongo().setReadPref("primary");
db.students.find();

db.getMongo().setReadPref("secondary");
db.students.find(); 

db.getMongo().setReadPref("secondaryPreferred");
db.students.find(); 


// 4. Failover test

// Terminal (stop current Primary mongo1):
// docker stop mongo1

// Connect to surviving node (e.g. mongo2) and check new Primary:
// docker exec -it mongo2 mongosh "mongodb://mongo1:27017,mongo2:27017,mongo3:27017/?replicaSet=rs0"
rs.status(); 

use academy;
db.students.insertOne({ name: "Sara", course: "Backend .NET", balance: 4500 });
db.getMongo().setReadPref("primaryPreferred");
db.students.find();

// Terminal (restart mongo1 and check its new role):
// docker start mongo1
rs.status(); 