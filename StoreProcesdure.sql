USE DWH;
GO

CREATE PROCEDURE DailyTransaction
    @start_date DATE,
    @end_date DATE
AS
BEGIN
    SELECT 
        CAST(TransactionDate AS DATE) AS Date,
        COUNT(*) AS TotalTransactions,
        SUM(Amount) AS TotalAmount
    FROM FactTransaction
    WHERE CAST(TransactionDate AS DATE) BETWEEN @start_date AND @end_date
    GROUP BY CAST(TransactionDate AS DATE)
    ORDER BY Date;
END;
GO

USE DWH;
GO

CREATE PROCEDURE BalancePerCustomer
    @name VARCHAR(100)
AS
BEGIN
    WITH TransactionSummary AS (
        SELECT 
            a.AccountID,
            a.AccountType,
            a.Balance,
            SUM(
                CASE 
                    WHEN t.TransactionType = 'Deposit' THEN t.Amount
                    ELSE -t.Amount
                END
            ) AS NetAmount
        FROM DimAccount a
        LEFT JOIN FactTransaction t ON a.AccountID = t.AccountID
        WHERE a.Status = 'active'
        GROUP BY a.AccountID, a.AccountType, a.Balance
    )
    SELECT 
        c.CustomerName,
        ts.AccountType,
        ts.Balance,
        (ts.Balance + ISNULL(ts.NetAmount, 0)) AS CurrentBalance
    FROM DimCustomer c
    JOIN DimAccount a ON c.CustomerID = a.CustomerID
    JOIN TransactionSummary ts ON a.AccountID = ts.AccountID
    WHERE c.CustomerName LIKE '%' + @name + '%'
    ORDER BY c.CustomerName, ts.AccountType;
END;
GO