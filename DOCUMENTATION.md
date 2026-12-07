# Java-to-Oracle Client-Server Connection — Student Guide

Welcome! Think of this guide as a walkthrough from zero to full understanding. By the end, you will understand **how the Java code works**, **how Java talks to Oracle Database**, **why each database table exists**, and **what every tool in the tech stack is doing**.

---

## 1. The Big Picture (What Does This Project Do?)

Imagine you have an **Oracle Database** running somewhere (like a warehouse full of filing cabinets), and you want to talk to it from your own **Java program** in the terminal.

This project is a **Client-Server application**:
- **The Server** = **Oracle Database** (stores tables and data, listens for requests).
- **The Client** = **Your Java Program** (connects to Oracle, sends SQL commands, and displays answers on your screen).

It comes with two Java programs:
1. **`SchemaInitializer.java`** — Reads a blueprint file ([SQL/schema.sql](SQL/schema.sql)) and automatically builds all **11 pharmacy database tables** in Oracle (skipping any table that already exists).
2. **`OracleCliClient.java`** — Opens an interactive SQL terminal where you can type SQL commands like `SELECT * FROM customer;` and see the results printed in a table.

---

## 2. The Tech Stack (Explained Simply)

Here is every technology used in this project and *why* it is there:

| Technology | What It Is (Simple Explanation) | Why We Use It Here |
| :--- | :--- | :--- |
| **Java (JDK 8+)** | A general-purpose programming language running on the JVM. | Runs our client logic, reads user input, reads config/SQL files, and displays results. Uses only built-in Java libraries (`java.io`, `java.sql`, `java.util`). |
| **Oracle Database** | A relational database management system (RDBMS) — e.g., Oracle 10g, 11g, or Oracle XE. | Stores all 11 tables safely on disk, checks data rules (like `Price > 0`), and answers SQL queries on port `1521`. |
| **JDBC (`java.sql.*`)** | **Java Database Connectivity** — Java's standard "universal remote" for databases. | Gives us standard Java classes (`Connection`, `Statement`, `PreparedStatement`, `ResultSet`) so our Java code looks clean and standard. |
| **Oracle Thin Driver (`ojdbc8.jar`)** | A pure-Java translator library (version `21.9.0.0`, class `oracle.jdbc.driver.OracleDriver`). | JDBC is just an interface; `ojdbc8.jar` is the actual engine that knows how to speak Oracle's network protocol over TCP/IP without needing extra Oracle software installed on your PC. |
| **`.properties` File** | A simple `key=value` text file ([config.properties](config.properties)). | Stores the DB host, port, SID, username, and password *outside* the Java code so you can change passwords without editing or recompiling `.java` files. |
| **Bash (`*.sh`) & Batch (`*.bat`)** | Shell scripts for Linux and Windows. | Automate setup: check if Java exists, download `ojdbc8.jar` automatically if missing, compile `.java` files into `bin/`, and launch the program. |

---

## 3. Folder & File Map

```text
java-Oracle-Client-Server-Connection/
├── config.properties          <- Your Oracle server address, SID, username & password
├── run.sh / run.bat           <- One-click scripts to build and start the SQL CLI
├── lib/
│   └── ojdbc8.jar             <- Oracle JDBC driver (auto-downloaded if missing)
├── src/
│   ├── OracleCliClient.java   <- Interactive SQL terminal (the Client)
│   └── SchemaInitializer.java <- Creates the 11 tables safely if they don't exist
├── SQL/
│   ├── schema.sql             <- The 11-table Pharmacy Database blueprint
│   └── create_schema.sh / .bat<- One-click scripts to run SchemaInitializer
├── .gitignore                 <- Tells Git not to upload bin/, *.class, or lib/*.jar
└── README.md                  <- Short quick-start guide
```

---

## 4. How Client and Server Connect

Look at [config.properties](config.properties):

```properties
database.host=localhost
database.port=1521
database.sid=XE
database.username=system
database.password=oracle
```

What do these 5 lines mean?
- **`host` (`localhost`)**: Which computer is running Oracle? `localhost` means "this same computer". If Oracle is on another machine, you put its IP address here.
- **`port` (`1521`)**: Think of an IP address as a building and a port as an apartment number. Oracle's listener waits at door `1521` by default.
- **`sid` (`XE`)**: **System Identifier** — the specific database instance name inside Oracle (for Oracle Express Edition, the default SID is `XE`).
- **`username` / `password`**: Your database login credentials.

Java combines the first three into a **JDBC Connection URL**:
```text
jdbc:oracle:thin:@localhost:1521:XE
```
- `jdbc` = using Java Database Connectivity
- `oracle:thin` = using the pure-Java Oracle Thin driver
- `@localhost:1521:XE` = connect to host `localhost`, port `1521`, database SID `XE`

```mermaid
flowchart LR
    U["You (Keyboard)"] --> CLI["Java App\n(OracleCliClient / SchemaInitializer)"]
    CFG["config.properties"] --> CLI
    CLI -->|"JDBC Calls"| JAR["ojdbc8.jar\n(Oracle Thin Driver)"]
    JAR -->|"TCP/IP Port 1521\njdbc:oracle:thin:@host:port:sid"| DB[("Oracle Database\n(SID: XE)")]
```

---

## 5. How the Java Code Works (Step-by-Step)

### Part A: `src/OracleCliClient.java` (Your Mini SQL Terminal)

Think of `OracleCliClient` as a loop: **Ask user for SQL -> Send to Oracle -> Print answer -> Repeat**.

#### 1. Read Settings (`main`)
- Uses `FileInputStream("config.properties")` and `Properties.load(...)` to read the host, port, SID, username, and password into memory.
- If `config.properties` is missing or unreadable, it prints an error and stops cleanly.

#### 2. Open the Database Connection (`main`)
- `Class.forName("oracle.jdbc.driver.OracleDriver")` loads the Oracle driver class from `lib/ojdbc8.jar`.
- `DriverManager.getConnection(connectionUrl, databaseUsername, databasePassword)` actually dials Oracle over the network and logs in.
- If `ojdbc8.jar` is missing, Java throws `ClassNotFoundException`. If Oracle is turned off or the password is wrong, Oracle throws `SQLException`.

#### 3. The Command Loop (`while (true)`)
- Prints `enter SQL : ` and waits for a line of text from `Scanner(System.in)`.
- Checks `hasNextLine()` first (prevents crashes if input ends unexpectedly, like `Ctrl+D`).
- Skips empty lines (`continue`).
- If you type `exit` or `quit` (upper or lower case), it `break`s out of the loop to shut down cleanly.
- **Important Trick — Removing the Trailing `;`**:
  In tools like SQL*Plus, you end commands with `;`. However, **Oracle JDBC throws an error if you leave `;` at the end of a single SQL statement**! So the code checks:
  ```java
  if (userSqlInput.endsWith(";")) {
      userSqlInput = userSqlInput.substring(0, userSqlInput.length() - 1).trim();
  }
  ```
  That way, whether you type `SELECT * FROM customer` or `SELECT * FROM customer;`, both work!

#### 4. Running *Any* Kind of SQL (`executeSqlStatement`)
In JDBC, there are three main ways to run SQL:
- `executeQuery()` — only for `SELECT`
- `executeUpdate()` — only for `INSERT` / `UPDATE` / `DELETE` / DDL
- **`execute()`** — works for **anything**!

Because the user might type a `SELECT`, an `INSERT`, or a `CREATE TABLE`, the program uses `sqlStatement.execute(sqlQuery)`:
- If `execute()` returns **`true`**, Oracle sent back a table of rows (`ResultSet`), so it calls `printResultSet(...)`.
- If `execute()` returns **`false`**, there are no rows to display. It checks `sqlStatement.getUpdateCount()`:
  - If `>= 0` (like `INSERT`, `UPDATE`, `DELETE`), it prints how many rows changed (`Rows affected: 3`).
  - If `< 0` (like `CREATE TABLE` or `DROP TABLE`), it prints `Statement executed successfully.`.
- If you make a SQL typo, `catch (SQLException)` prints `SQL Error: ...` and keeps the program running so you can try again!

#### 5. Printing Unknown Tables (`printResultSet`)
How does Java print columns when it doesn't know ahead of time which table you queried?
It uses **`ResultSetMetaData`** ("data about the data"):
1. `resultMetaData.getColumnCount()` tells Java how many columns came back.
2. A `for` loop (note: JDBC columns start at **`1`**, not `0`!) prints each column name (`getColumnName(i)`) separated by ` | `.
3. A `while (queryResultSet.next())` loop moves row by row. For each column, it calls `getString(i)`. If a cell is database `NULL`, it prints `"NULL"` instead of crashing or printing `null` weirdly.
4. At the end, it prints `(<totalRows> row(s) returned)`.

#### 6. Cleaning Up (`finally`)
The `finally` block *always* runs when the program finishes (even if an error happened). It closes the `Scanner` and calls `databaseConnection.close()` so you don't leave open connections hanging on the Oracle server.

> **Good to know:** `OracleCliClient` reads one line at a time (`nextLine()`), so type each SQL statement on one line. Also, JDBC uses auto-commit by default, meaning `INSERT`/`UPDATE`/`DELETE` changes are saved immediately.

---

### Part B: `src/SchemaInitializer.java` (The Smart Table Builder)

Imagine you run `SQL/schema.sql` twice. On the second run, Oracle would normally crash with *"ORA-00955: name is already used by an existing object"*. `SchemaInitializer` solves this by checking **before** creating each table.

#### How It Works Step-by-Step

1. **Connects to Oracle** using `config.properties`, inside a `try-with-resources` block (`try (Connection ...)`) which automatically closes the connection when finished.
2. **Reads `SQL/schema.sql` line by line (`createSchemaIfMissing`)**:
   - Skips blank lines and comment lines starting with `--`.
   - Glues lines together in a `StringBuilder` until it sees a line ending with `;`.
   - Removes the `;` and passes that single `CREATE TABLE ...` command to `executeCreateTableIfNotExists(...)`.
3. **Extracts the Table Name (`extractTableName`)**:
   - Splits the SQL command into words (`CREATE`, `TABLE`, `customer`, ...).
   - Grabs the 3rd word and removes any `(` just in case someone wrote `CREATE TABLE customer(`.
4. **Checks Oracle's Data Dictionary (`doesTableExist`)**:
   - Oracle keeps a built-in catalog of all your tables called **`user_tables`**.
   - Java runs a safe `PreparedStatement`:
     ```sql
     SELECT COUNT(*) FROM user_tables WHERE table_name = ?
     ```
   - **Why `.toUpperCase()`?** In Oracle, unless you wrap a table name in `"double quotes"`, Oracle automatically converts and stores the table name in **UPPERCASE** (so `customer` becomes `CUSTOMER`, and `Prescription` becomes `PRESCRIPTION`). Converting `tableName.toUpperCase()` ensures the search always matches!
   - If `COUNT(*) > 0`, it prints `[SKIP] Table already exists: ...`.
   - If `0`, it executes the `CREATE TABLE` statement and prints `[OK] Created table: ...`.

---

## 6. The Database Explained (`SQL/schema.sql`)

The database models a **Pharmacy & Medicine Delivery System** with **11 tables**. Think of the tables in 5 logical groups:

### Group 1: People & Stores
1. **`customer`** — Who buys medicine (`CustomerID`, `Name`, `Email` *(must be unique)*, `PhoneNumber`, `Address`, `DateOfBirth`).
2. **`pharmacy`** — Pharmacy branches (`PharmacyID`, `Name`, `Location`, `Contact`, `OpeningHours`).
3. **`pharmacist`** — Staff working at a pharmacy (`PharmacistID`, `PharmacyID` -> links to `pharmacy`, `FirstName`, `LastName`, `Email`, `PhoneNumber`, `Qualification`).

### Group 2: Prescriptions & Medicine Stock
4. **`Prescription`** — Prescription categories/types (`PrescriptionID`, `PresName`, `PrescType`, `Description`).
5. **`medicine`** — Medicines sold at a pharmacy (`MedicineID`, `PharmacyID` -> `pharmacy`, `PrescriptionID` -> `Prescription`, `MedicineName`, `MedicineDescription`, `Price`, `Stock`, `ExpiryDate`).
   - **Safety Rules (`CHECK` constraints)**: `Price > 0` (can't be free or negative) and `Stock >= 0` (can't have `-5` boxes on the shelf).

### Group 3: Orders & Billing
6. **`order_t`** — A customer's order (`OrderID`, `CustomerID`, `PharmacyID`, `PharmacistID` *(optional/nullable)*, `TotalCost`, `OrderDate`, `OrderStatus`).
   - **Why is it named `order_t` instead of `order`?** Because `ORDER` is a reserved SQL keyword (like `ORDER BY`)! Adding `_t` avoids syntax errors.
   - `OrderDate` has `DEFAULT SYSDATE`, meaning Oracle automatically fills in the current date/time if you don't provide one.
   - `TotalCost > 0`.
7. **`ordermedicine`** — **Junction (Bridge) Table** connecting `order_t` and `medicine` (`OrderID`, `MedicineID`, `Quantity`).
   - **Why do we need this table?** One order can contain *many* medicines, and one medicine can appear in *many* orders (a **Many-to-Many** relationship). Relational databases solve Many-to-Many relationships using a bridge table in the middle!
   - Its primary key is a **composite key** `(OrderID, MedicineID)` so the same medicine isn't listed twice as separate rows in the same order, and `Quantity >= 1`.
8. **`Invoice`** — Payment receipt for an order (`PaymentID`, `OrderID` *(UNIQUE)*, `Amount`, `PaymentMethod`, `PaymentDate DEFAULT SYSDATE`, `PaymentStatus`).
   - Putting `UNIQUE` on `OrderID` enforces a **1-to-1 relationship**: one order can have at most one invoice. `Amount > 0`.

### Group 4: Delivery
9. **`deliverydriver`** — Drivers (`DriverID`, `DriverName`, `PhoneNumber`, `Location`, `AvailabilityStatus`).
   - `AvailabilityStatus` can *only* be `'Available'`, `'Offline'`, or `'Busy'`.
10. **`delivery`** — A specific delivery trip (`DeliveryID`, `OrderID`, `DriverID`, `DeliveryStatus`, `DeliveryTime`, `DeliveryAddress`).
    - `DeliveryStatus` can *only* be `'Pending'`, `'On the way'`, `'Delivered'`, or `'Failed Delivery'`.

### Group 5: Customer Feedback
11. **`Evaluation`** — Customer ratings for a pharmacy (`EvaluationID`, `CustomerID`, `PharmacyID`, `Rating`, `fcomment`, `FeedbackDate DEFAULT SYSDATE`).
    - `Rating` must be `BETWEEN 1 AND 5`.
    - **Why `fcomment` instead of `comment`?** Just like `ORDER`, `COMMENT` is a reserved keyword in Oracle!

### Visual Map of All 11 Tables (ER Diagram)

```mermaid
erDiagram
    CUSTOMER ||--o{ ORDER_T : "places"
    CUSTOMER ||--o{ EVALUATION : "writes"
    PHARMACY ||--o{ PHARMACIST : "employs"
    PHARMACY ||--o{ MEDICINE : "stocks"
    PHARMACY ||--o{ ORDER_T : "receives"
    PHARMACY ||--o{ EVALUATION : "receives"
    PHARMACIST ||--o{ ORDER_T : "handles"
    PRESCRIPTION ||--o{ MEDICINE : "classifies"
    ORDER_T ||--|{ ORDERMEDICINE : "has items"
    MEDICINE ||--o{ ORDERMEDICINE : "in orders"
    ORDER_T ||--|| INVOICE : "paid by (1:1)"
    ORDER_T ||--o{ DELIVERY : "shipped via"
    DELIVERYDRIVER ||--o{ DELIVERY : "delivers"
```

> **Why Table Order in `schema.sql` Matters:** You cannot create `pharmacist` before `pharmacy`, because `pharmacist` has a Foreign Key pointing to `pharmacy`. `SQL/schema.sql` is carefully ordered from independent parent tables (`customer`, `pharmacy`, `Prescription`) down to dependent child tables (`ordermedicine`, `Invoice`, `delivery`, `Evaluation`).

---

## 7. How the Launcher Scripts Work (`run.sh` & `run.bat`)

Instead of forcing you to manually download `.jar` files and type long compilation commands, the scripts (`run.sh`, `run.bat`, `SQL/create_schema.sh`, `SQL/create_schema.bat`) do 4 steps automatically:

1. **Check Java**: Verifies `java` (and `javac` on Windows) is installed in your `PATH`.
2. **Download Driver if Missing**: Checks if `lib/ojdbc8.jar` exists. If not, downloads version `21.9.0.0` from Maven Central (using `curl` or `wget` on Linux; `curl` or PowerShell on Windows).
3. **Compile**: Creates a `bin/` folder and runs `javac` to compile `src/*.java` into `.class` bytecode files inside `bin/`. *(Bonus on Linux: if `javac` isn't installed, Java 11+ can run `.java` files directly with `java -cp "lib/*" src/OracleCliClient.java`!)*
4. **Run with Classpath (`-cp`)**: Launches Java telling it where to find **both** our compiled code (`bin`) and the Oracle driver (`lib/*`).
   - Notice the tiny OS difference: Linux separates classpath folders with a **colon (`:`)** (`bin:lib/*`), while Windows uses a **semicolon (`;`)** (`bin;lib\*`).

---

## 8. Quick Study Summary (Key Takeaways)

If someone asks you to explain this project in an interview or presentation, here are the 5 key points:
1. **Architecture**: It is a Client-Server Java CLI connecting to Oracle Database over TCP/IP port `1521` using the **Type 4 Oracle Thin JDBC Driver** (`ojdbc8.jar`).
2. **Separation of Config**: Database credentials live in `config.properties`, not hardcoded in Java.
3. **Dynamic SQL Execution**: `OracleCliClient` uses `Statement.execute()` + `ResultSetMetaData` so it can run any SQL command (`SELECT`, DML, DDL) and print any table shape dynamically.
4. **Idempotent Schema Setup**: `SchemaInitializer` queries Oracle's `user_tables` data dictionary via a `PreparedStatement` so re-running setup safely skips existing tables.
5. **Relational DB Design**: `SQL/schema.sql` implements an 11-table pharmacy database using Primary Keys, Foreign Keys, 1-to-1 constraints (`UNIQUE`), Many-to-Many junction tables (`ordermedicine`), `CHECK` constraints, `SYSDATE` defaults, and keyword-safe naming (`order_t`, `fcomment`).
