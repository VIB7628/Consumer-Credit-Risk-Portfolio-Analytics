-- 1. Find all customers with a Credit Score above 700.
SELECT Customer_ID, Credit_Score 
FROM Credit_Portfolio 
WHERE Credit_Score > 700;

-- 2. List the unique purposes for which people are taking loans.
SELECT DISTINCT Purpose 
FROM Credit_Portfolio;

-- 3. Count how many people have a "Short Term" loan.
SELECT COUNT(*) AS Total_Short_Term_Loans
FROM Credit_Portfolio 
WHERE Term = 'Short Term';

-- 4. Find borrowers with a "Home Mortgage" and an "Annual Income" > 100,000.
SELECT * FROM Credit_Portfolio 
WHERE Home_Ownership = 'Home Mortgage' 
AND Annual_Income > 100000;

-- 5. Show the top 5 customers with the highest "Monthly Debt."
SELECT Customer_ID, Monthly_Debt 
FROM Credit_Portfolio 
ORDER BY Monthly_Debt DESC 
LIMIT 5;

-- 6. Average Credit Score for each "Home Ownership" category.
SELECT Home_Ownership, AVG(Credit_Score) AS Avg_Credit_Score
FROM Credit_Portfolio
GROUP BY Home_Ownership;

-- 7. Total Loan Amount issued for each "Loan Purpose."
SELECT Purpose, SUM(Current_Loan_Amount) AS Total_Loaned
FROM Credit_Portfolio
GROUP BY Purpose;

-- 8. Find the percentage of customers who have "Tax Liens."
SELECT (COUNT(CASE WHEN Tax_Liens > 0 THEN 1 END) * 100.0 / COUNT(*)) AS Lien_Percentage
FROM Credit_Portfolio;

-- 9. List "Years in current job" where average income is over 50,000.
SELECT Years_in_current_job, AVG(Annual_Income) AS Avg_Income
FROM Credit_Portfolio
GROUP BY Years_in_current_job
HAVING AVG(Annual_Income) > 50000;

-- 10. Categorize borrowers by "Risk_Level" based on Credit Score.
SELECT Customer_ID, Credit_Score,
CASE 
    WHEN Credit_Score > 750 THEN 'Excellent'
    WHEN Credit_Score > 650 THEN 'Good'
    ELSE 'Poor'
END AS Risk_Level
FROM Credit_Portfolio;

-- 11. Find "Credit Utilization Rate" (Balance/Limit) above 80%.
SELECT Customer_ID, (1.0 * Current_Credit_Balance / Maximum_Open_Credit) AS Utilization
FROM Credit_Portfolio
WHERE Maximum_Open_Credit > 0 
AND (1.0 * Current_Credit_Balance / Maximum_Open_Credit) > 0.8;

-- 12. Identify "High Risk Outliers" (Debt > 50% of Monthly Income).
SELECT Customer_ID, Annual_Income, Monthly_Debt
FROM Credit_Portfolio
WHERE Monthly_Debt > (Annual_Income / 12.0 * 0.5);

-- 13. Rank customers within each "Loan Purpose" by Credit Score.
SELECT Customer_ID, Purpose, Credit_Score,
RANK() OVER(PARTITION BY Purpose ORDER BY Credit_Score DESC) AS Rank_In_Category
FROM Credit_Portfolio;

-- 14. Running total in loan ID order (not a chronological series).
SELECT Loan_ID, Current_Loan_Amount,
SUM(Current_Loan_Amount) OVER (ORDER BY Loan_ID ROWS UNBOUNDED PRECEDING) AS Running_Total
FROM Credit_Portfolio ORDER BY Loan_ID;

-- 15. Find pairs of customers with same "Annual Income" but different "Credit Scores."
SELECT a.Customer_ID, b.Customer_ID, a.Annual_Income
FROM Credit_Portfolio a
JOIN Credit_Portfolio b ON a.Annual_Income = b.Annual_Income
WHERE a.Customer_ID <> b.Customer_ID 
AND a.Credit_Score > b.Credit_Score;

