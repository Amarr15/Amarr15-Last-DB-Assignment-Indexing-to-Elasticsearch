# Part 2 — SQL Injection (Task 2.1)

## Problem

The code builds the SQL query by concatenating the email variable directly into the SQL string This mixes SQL syntax with untrusted user input so an attacker can pass a value like ' OR '1'='1' -- to alter the query logic bypass authentication read all users or run extra SQL commands

## Fixed Code

var sql = "SELECT Id, Role FROM Users WHERE Email = @Email";
using var cmd = new SqlCommand(sql, connection);
cmd.Parameters.Add("@Email", SqlDbType.NVarChar, 640).Value = email;
using var reader = cmd.ExecuteReader();

Using a parameterized query keeps @Email strictly as a data value so SQL Server never treats any characters inside it as executable SQL syntax


