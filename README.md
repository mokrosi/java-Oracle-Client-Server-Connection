# Java-to-Oracle Client-Server Connection (CLI)

A simple Java CLI application that connects to an Oracle Database over JDBC, lets you run SQL statements interactively from the terminal, and includes scripts to initialize the database schema.

---

## Project Structure

```text
java-Oracle-Client-Server-Connection/
├── lib/                   # Oracle JDBC driver (ojdbc8.jar, auto-downloaded on first run)
├── src/
│   ├── OracleCliClient.java   # Interactive SQL CLI client
│   └── SchemaInitializer.java # Checks and creates tables from SQL/schema.sql
├── SQL/
│   ├── schema.sql             # 11-table pharmacy database schema
│   ├── create_schema.bat      # Windows script to create missing tables
│   └── create_schema.sh       # Linux script to create missing tables
├── config.properties          # Database host, port, SID, username, and password
├── run.bat                    # Windows setup, compile, and launch script
├── run.sh                     # Linux setup, compile, and launch script
└── README.md
```

---

## 1. Prerequisites

- **Java:** JDK 8 or higher (`java` and `javac` in your `PATH`; on Linux with Java 11+, `java` alone also works).
- **Oracle Database:** A running Oracle Database server (e.g., Oracle 10g, 11g, or Oracle XE on port `1521`).

---

## 2. Configure Database Connection

Edit `config.properties` with your Oracle server details:

```properties
database.host=localhost
database.port=1521
database.sid=XE
database.username=system
database.password=your_password_here
```

---

## 3. Create the Database Schema (First-Time Setup)

Run the schema script for your OS. It connects to Oracle, checks `user_tables`, and creates only the tables from `SQL/schema.sql` that do not already exist.

- **Windows:**
  ```bat
  SQL\create_schema.bat
  ```
- **Linux:**
  ```bash
  ./SQL/create_schema.sh
  ```

---

## 4. Run the Interactive SQL CLI

Both scripts automatically check Java, download `lib/ojdbc8.jar` if missing, compile the source code, and start the CLI.

- **Windows:**
  ```bat
  run.bat
  ```
- **Linux:**
  ```bash
  ./run.sh
  ```

Once connected, you will see:

```text
Connection Opened Successfully
Type your SQL statement below, or type 'exit' / 'quit' to close.
enter SQL :
```

### Example Commands

```sql
SELECT table_name FROM user_tables;
SELECT * FROM customer;
exit
```

Type `exit` or `quit` at the `enter SQL : ` prompt to close the database connection and exit cleanly.
