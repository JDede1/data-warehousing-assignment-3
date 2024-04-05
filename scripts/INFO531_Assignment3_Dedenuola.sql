-- Q2. 
CREATE TABLE Customer.CustomerChurn_Stage (
    CustomerId INT PRIMARY KEY,
    Surname VARCHAR(255),
    CreditScore INT,
    Geography VARCHAR(255),
    Gender VARCHAR(255),
    Age INT,
    Balance DECIMAL(10, 2),
    Exited INT
);

CREATE TABLE Customer.CustomerChurn (
    CustomerId INT PRIMARY KEY,
    Surname VARCHAR(255),
    CreditScore INT,
    Geography VARCHAR(255),
    Gender VARCHAR(255),
    Age INT,
    Balance DECIMAL(10, 2),
    Exited INT,
    SourceSystemNm NVARCHAR(20) NOT NULL,
    CreateAgentId NVARCHAR(20) NOT NULL,
    CreateDtm DATETIME NOT NULL,
    ChangeAgentId NVARCHAR(20) NOT NULL,
    ChangeDtm DATETIME NOT NULL
);

-- Q3. 
SELECT * FROM Customer.CustomerChurn_Stage ORDER BY CustomerId DESC LIMIT 5;  -- Selects the last 10 rows, adjust as needed

-- Q5A. 
-- Verify data by comparing the row counts between the staging table and the persistent table
SELECT COUNT(*) AS StagingRowCount FROM Customer.CustomerChurn_Stage;

-- Count rows in persistent table
SELECT COUNT(*) AS PersistentRowCount FROM Customer.CustomerChurn;

-- Q5B. 
-- Count last few rows using the SELECT statement
SELECT * FROM Customer.CustomerChurn_Stage ORDER BY CustomerId DESC LIMIT 5;

-- Q6. Create Customer.CustomerChurn_Version1 table
CREATE TABLE Customer.CustomerChurn_Version1 AS SELECT * FROM Customer.CustomerChurn;

-- Show table definition
SHOW CREATE TABLE Customer.CustomerChurn_Version1;

-- Show row count
SELECT COUNT(*) AS RowCount FROM Customer.CustomerChurn_Version1;

-- Last few rows from Customer.CustomerChurn_Version1
SELECT * FROM Customer.CustomerChurn_Version1 ORDER BY CustomerId DESC LIMIT 5;

TRUNCATE TABLE Customer.CustomerChurn_Stage;

-- -- Verify row count after loading data
SELECT COUNT(*) AS RowCount FROM Customer.CustomerChurn_Stage;

-- Show last few rows from Customer.CustomerChurn_Stage
SELECT * FROM Customer.CustomerChurn_Stage ORDER BY CustomerId DESC LIMIT 5;

-- Q7. 
-- Row count for Customer.CustomerChurn_Version1
SELECT COUNT(*) AS RowCount_Version1 FROM Customer.CustomerChurn_Version1;

-- Row count for Customer.CustomerChurn
SELECT COUNT(*) AS RowCount_Churn FROM Customer.CustomerChurn;

-- Show rows available in Customer.CustomerChurn_Version1 but not in Customer.CustomerChurn
SELECT *
FROM Customer.CustomerChurn_Version1 AS Version1
LEFT JOIN Customer.CustomerChurn AS Churn
ON Version1.CustomerId = Churn.CustomerId
WHERE Churn.CustomerId IS NULL;

-- Q8. 
-- Show rows in Customer.CustomerChurn that have changed non-PK columns compared to Customer.CustomerChurn_Version1
SELECT 
    Churn.*,
    Version1.CreateDtm AS PreviousCreateDtm,
    Version1.ChangeDtm AS PreviousChangeDtm
FROM 
    Customer.CustomerChurn AS Churn
JOIN 
    Customer.CustomerChurn_Version1 AS Version1
ON 
    Churn.CustomerId = Version1.CustomerId
WHERE 
    (
        Churn.Surname <> Version1.Surname
        OR Churn.CreditScore <> Version1.CreditScore
        OR Churn.Geography <> Version1.Geography
        OR Churn.Gender <> Version1.Gender
        OR Churn.Age <> Version1.Age
        OR Churn.Balance <> Version1.Balance
        OR Churn.Exited <> Version1.Exited
    )
ORDER BY 
    Churn.CustomerId;

-- Q9.     
    SELECT * FROM Customer.CustomerChurn ORDER BY CustomerId DESC LIMIT 5; 
    
    SELECT *
FROM Customer.CustomerChurn
WHERE CustomerId NOT IN (
    SELECT CustomerId
    FROM Customer.CustomerChurn_Version1
)
ORDER BY CustomerId;
