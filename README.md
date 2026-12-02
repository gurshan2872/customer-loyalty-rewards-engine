# Customer Loyalty Rewards Engine (JAVA-P018)

A Java 17 console application that lets a business **register customers, record purchases, calculate and redeem
reward points, keep a complete transaction ledger and produce customer-wise reward reports and statements**.
Data is stored in **SQLite through plain JDBC** and every money-like operation is protected by **JDBC
transactions (commit / rollback)**.

* 100 % of the application code is Java (SQL schema + one properties file are the only non-Java resources). There is no web front end.
* Layered architecture: `ui -> service -> repository -> database (JDBC)`, with `model` and `exception` shared by all layers.
* 40 main source files, 69 automated JUnit 5 tests (see `docs/TEST_REPORT.md`).

---

## 1. Requirements

| Tool | Version | Check with |
|------|---------|-----------|
| JDK | 17 or newer | `java -version` and `javac -version` |
| Apache Maven | 3.8 or newer | `mvn -version` |
| Internet (first build only) | to download JUnit + SQLite driver | - |

No database server is needed: SQLite lives in a single file (`data/loyalty.db`) created automatically.

## 2. Quick start (Windows)

```bat
run.bat                  REM start the application
run.bat --seed-demo      REM start with 3 ready-made demo customers (recommended for the faculty demo)
test.bat                 REM run all JUnit tests
```

Equivalent Maven commands (any OS):

```bash
mvn test                                              # run all tests
mvn -q compile exec:java                              # start the application
mvn -q compile exec:java "-Dexec.args=--seed-demo"    # start with demo data
```

### Running in VS Code
1. Install the **Extension Pack for Java** (Microsoft) and open the `Customer-Loyalty-Rewards-Engine` folder.
2. Wait until the Java/Maven project import finishes (status bar, bottom right).
3. Open **Terminal > New Terminal** and run `run.bat --seed-demo`
   (use the *terminal*; the Debug Console cannot read keyboard input).
4. Tests: run `test.bat` in the terminal, or open the **Testing** (beaker) view and press *Run All Tests*.

## 3. Database setup

* **Nothing to install.** On first start the application creates the `data/` folder, the file `data/loyalty.db`
  and all tables from `src/main/resources/schema.sql` (statements use `CREATE TABLE IF NOT EXISTS`, so restarting is safe).
* Configuration: `src/main/resources/database.properties` (`db.url=jdbc:sqlite:data/loyalty.db`).
  Override for one run with `run.bat --db other.db` or `-Dloyalty.db.url=jdbc:sqlite:other.db`.
* **Reset all data:** close the application and delete the `data` folder.
* **Look inside the database (optional):** open `data/loyalty.db` with *DB Browser for SQLite* or the VS Code extension *SQLite Viewer*.
* Tables: `customers`, `purchases`, `loyalty_transactions`, `settings`.
* Only SQLite is implemented and tested. MySQL is **not** supported by this version.

## 4. Using the menu

| # | Option | What it does |
|---|--------|--------------|
| 1 | Register Customer | Validates name/e-mail, generates a UUID-based ID such as `LYL-3F9A1C7B`, rejects duplicate e-mail/ID |
| 2 | Record Purchase | Stores the purchase and **automatically credits points** (amount x ratio x tier multiplier, rounded down) |
| 3 | Earn Reward Points | Credits **bonus / promotional points** that are not linked to a purchase (ledger type EARNED) |
| 4 | Redeem Points | Debits points; rejects insufficient balance and requests below the minimum |
| 5 | View Customer Details | Full reward statement (details, balance, ledger); can be saved to `exports/` |
| 6 | View Transaction History | Ledger table of one customer |
| 7 | Generate Customer Report | Customer-wise report, top customers, filter by points range, CSV export |
| 8 | Adjust Loyalty Points | (a) add/deduct points with a mandatory reason, (b) administrator: configure reward ratio and minimum redemption |
| 9 | Exit | |

**Reward rules (defaults, configurable in menu 8 > 2):** 0.10 points per 1.00 spent (1 point per 10), minimum redemption 100 points.
**Tiers (polymorphism):** Standard x1.00, Gold x1.25 (1,000+ lifetime points earned), Platinum x1.50 (5,000+).

Demo data (`--seed-demo`): `LYL-DEMO0001` Alice Johnson (Gold, 1200 pts), `LYL-DEMO0002` Bob Smith (250 pts), `LYL-DEMO0003` Carol White (0 pts).

## 5. Project structure

```
Customer-Loyalty-Rewards-Engine/
|-- pom.xml  run.bat  test.bat  README.md  .gitignore
|-- src/main/java/
|   |-- Main.java                      entry point, wires the layers together
|   |-- model/       Customer (abstract) + Standard/Gold/PlatinumCustomer, Purchase, LoyaltyTransaction,
|   |                TransactionType, RewardRule, PurchaseResult (record), CustomerReportEntry (record)
|   |-- service/     CustomerService, RewardService, ReportService, RewardCalculator (interface), TieredRewardCalculator
|   |-- repository/  4 interfaces + 4 Jdbc* implementations (PreparedStatement everywhere)
|   |-- database/    DatabaseConfig, DatabaseManager (connections + commit/rollback), TransactionalWork
|   |-- exception/   LoyaltyException and 6 subclasses
|   |-- utility/     ValidationUtil, MembershipIdGenerator (UUID), FileExporter, InputReader, DemoDataLoader
|   `-- ui/          ConsoleMenu   (extra package: keeps console code out of Main)
|-- src/main/resources/  schema.sql  database.properties
|-- src/test/java/       service/ repository/ utility/ ui/    (JUnit 5)
|-- samples/             scripted input files for demos and manual tests
`-- docs/                TEST_REPORT.md  DEMO_GUIDE.md  VIVA_QA.md
```

## 6. Where each mandatory Java concept is implemented

| Concept | Location |
|---------|----------|
| Classes, objects, **encapsulation** | `model/Customer` (private final fields, validation in constructor, getters only) |
| **Inheritance + polymorphism** | `Customer` -> `StandardCustomer` / `GoldCustomer` / `PlatinumCustomer`; `TieredRewardCalculator` calls `customer.getEarningMultiplier()` |
| **Interfaces + abstraction** | `CustomerRepository`, `TransactionRepository`, `PurchaseRepository`, `SettingsRepository`, `RewardCalculator`, `TransactionalWork` |
| **Collections** (`HashMap`, `ArrayList`, `List`, `Map`) | `ReportService.customerWiseReport()` (HashMap + groupingBy Map), repositories (ArrayList), `JdbcSettingsRepository` (HashMap) |
| **Custom exceptions + try/catch** | package `exception`; `ConsoleMenu.run()`, `DatabaseManager.inTransaction()`, repositories wrap `SQLException` |
| **JDBC + CRUD** | `JdbcCustomerRepository` (insert, find*, updateDetails, applyPointsChange, delete) and the other Jdbc repositories |
| **JDBC transactions (commit/rollback)** | `DatabaseManager.inTransaction()` - `setAutoCommit(false)`, `commit()`, `rollback()` |
| **Lambda expressions** | every `db.inTransaction(conn -> ...)`, `Supplier<String>` ID generator, comparators and filters |
| **Stream API** | `ReportService` (filter, sorted, limit, groupingBy, summaryStatistics, mapToLong) |
| **UUID** | `MembershipIdGenerator` |
| **File handling** | `DatabaseConfig` (properties), `DatabaseManager` (reads `schema.sql`), `FileExporter` (statements + CSV), `InputReader` |
| Java 17 **records** | `PurchaseResult`, `CustomerReportEntry` |

## 7. Data validation and security

* Names: 2-100 letters, no digits. E-mail: regex + length check, stored lower-case, unique (case-insensitive).
* Purchase amount must be > 0 (and <= 10,000,000); negative, zero, non-numeric values are rejected with a message.
* Balances can never be negative: guarded `UPDATE ... WHERE balance + ? >= 0`, service-level checks **and** a database `CHECK (loyalty_balance >= 0)`.
* Balance update + ledger entry (+ purchase row) are written in **one transaction**; a failure rolls everything back.
* All SQL uses `PreparedStatement`; foreign keys are enforced; invalid input produces a message, never a stack trace.

## 8. Troubleshooting

| Problem | Fix |
|---------|-----|
| `'mvn' is not recognized` | Install Maven and add its `bin` folder to PATH, then open a new terminal |
| `release version 17 not supported` | Your JDK is older than 17 - install JDK 17+ and check `JAVA_HOME` |
| First build is slow / fails offline | Maven must download dependencies once; connect to the internet |
| Keyboard input does not work in VS Code | Run from the integrated **terminal**, not the Debug Console |
| `database is locked` | Close other programs that have `loyalty.db` open (e.g. DB Browser in write mode) |

## 9. Known limitations
* SQLite only (single user / single machine). Reports load the full ledger into memory, which is fine for classroom-sized data.
* Console application only; no GUI or web interface.
