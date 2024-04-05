# INFO 531 — Week 4 (Assignment 3): Incremental Refresh in Data Warehousing

**Course:** INFO 531 — Data Warehousing & Analytics in the Cloud  
**Program:** Master’s in MIS/ML, University of Arizona  
**Assignment Window:** Week 4 (Assignment 3) — Incremental refresh via stored procedures  
**Tooling:** MySQL Workbench only (per assignment instructions)  
**Data Sources:** `CustomerChurn1.csv`, `CustomerChurn2.csv`  
**Primary Objects:**  
- `Customer.CustomerChurn_Stage`  
- `Customer.CustomerChurn`  
- `Customer.PrCustomerChurn` (stored procedure)  
- `Customer.CustomerChurn_Version1`  

---

## Scope

This assignment introduces **incremental refresh techniques** in a data warehouse. The goal is to use SQL and stored procedures to demonstrate how deletes, updates, and inserts are handled between two snapshots of customer churn data.

**Steps covered:**
1. Create a staging table `Customer.CustomerChurn_Stage` with all columns from the CSVs; PK = `CustomerId`.  
2. Create a persistent table `Customer.CustomerChurn` with the same columns plus 5 audit fields:  
   - `SourceSystemNm NVARCHAR(20) NOT NULL`  
   - `CreateAgentId NVARCHAR(20) NOT NULL`  
   - `CreateDtm DATETIME NOT NULL`  
   - `ChangeAgentId NVARCHAR(20) NOT NULL`  
   - `ChangeDtm DATETIME NOT NULL`  
   PK = `CustomerId`.  
3. Implement stored procedure **`Customer.PrCustomerChurn`** (based on the provided template) with:  
   - **DELETE**: rows in target but not in stage (LEFT OUTER JOIN anti-match).  
   - **UPDATE**: rows where non-PK attributes changed (INNER JOIN + COALESCE comparisons).  
   - **INSERT**: rows in stage but not in target (LEFT JOIN anti-match).  
4. Load `CustomerChurn1.csv` into stage, run the stored procedure, and verify data in `Customer.CustomerChurn`.  
5. Snapshot the target table into `Customer.CustomerChurn_Version1`.  
6. Reload stage with `CustomerChurn2.csv`, re-run stored procedure, and verify deltas.  
7. Produce explicit queries to show:  
   - Rows **deleted** (Version1 minus current target).  
   - Rows **updated** (non-PK attributes changed).  
   - Rows **inserted** (current target minus Version1).  
8. All verification queries must use **explicit JOINs** and end with `ORDER BY CustomerId`.  

---

## Deliverables

- **Main Report (PDF/Word)**: Includes assignment header (student name, course, term, week, instructor, submission date) and screenshots for each step.  
- **Executable Stored Procedure**: Delivered separately as a `.txt` file.  
- **Repository Artifacts**:  
  - `Dataset/CustomerChurn1.csv`  
  - `Dataset/CustomerChurn2.csv`  
  - `scripts/` folder with SQL DDL, stored procedure, and verification queries.  
  - `docs/` folder with final submission PDF/Word.  
  - `README.md` (this file)  
  - `.gitignore`  

---

## Repro Steps (via MySQL Workbench)

1. **Create database**
   ```sql
   CREATE DATABASE IF NOT EXISTS Customer;
   USE Customer;
```

2. **Create tables**

   * `Customer.CustomerChurn_Stage`
   * `Customer.CustomerChurn` (includes audit columns)

3. **Load data**

   * Import `CustomerChurn1.csv` into stage.

4. **Run stored procedure**

   ```sql
   CALL Customer.PrCustomerChurn();
   ```

5. **Verify target table**

   ```sql
   SELECT * FROM Customer.CustomerChurn ORDER BY CustomerId;
   ```

6. **Snapshot**

   ```sql
   CREATE TABLE Customer.CustomerChurn_Version1 AS
   SELECT * FROM Customer.CustomerChurn;
   ```

7. **Refresh with second dataset**

   * Load `CustomerChurn2.csv` into stage.
   * Re-run `CALL Customer.PrCustomerChurn();`

8. **Verify deltas** (examples)

   * **Deletes**

     ```sql
     SELECT v.*
     FROM Customer.CustomerChurn_Version1 v
     LEFT JOIN Customer.CustomerChurn c
       ON v.CustomerId = c.CustomerId
     WHERE c.CustomerId IS NULL
     ORDER BY v.CustomerId;
     ```
   * **Updates**

     ```sql
     SELECT c.*, v.CreateDtm AS PrevCreateDtm, v.ChangeDtm AS PrevChangeDtm
     FROM Customer.CustomerChurn c
     INNER JOIN Customer.CustomerChurn_Version1 v
       ON c.CustomerId = v.CustomerId
     WHERE (c.Surname <> v.Surname OR c.CreditScore <> v.CreditScore OR
            c.Geography <> v.Geography OR c.Gender <> v.Gender OR
            c.Age <> v.Age OR c.Balance <> v.Balance OR c.Exited <> v.Exited)
     ORDER BY c.CustomerId;
     ```
   * **Inserts**

     ```sql
     SELECT c.*
     FROM Customer.CustomerChurn c
     LEFT JOIN Customer.CustomerChurn_Version1 v
       ON c.CustomerId = v.CustomerId
     WHERE v.CustomerId IS NULL
     ORDER BY c.CustomerId;
     ```

---

## Notes

* Only **explicit JOINs** allowed.
* Screenshots must be focused and legible.
* All queries must end with `ORDER BY CustomerId`.
* Repository kept clean with `.gitignore` and organized folders.

---
