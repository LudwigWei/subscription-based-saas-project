/* 
=========================================================================
- TASK 1: The Revenue Engine (MRR)
- Business Goal: Calculate total Monthly Recurring Revenue by Plan Tier
========================================================================= 
*/

SELECT
	p.PlanName,
	p.MonthlyPrice,
	COUNT(s.CustomerID) AS Active_Subscribers,
	ROUND(SUM(p.MonthlyPrice), 2) AS Total_MRR
FROM
	subscriptions AS s
INNER JOIN plans AS p
	ON s.PlanID = p.PlanID
WHERE
	s.Status = 'Active'
GROUP BY
	p.PlanName,
	p.MonthlyPrice
ORDER BY
	Total_MRR DESC;

/* 
=======================================================================
QUERY RESULTS:
-----------------------------------------------------------------------
PlanName	MonthlyPrice	Active_Subscribers	Total_MRR
-----------------------------------------------------------------------
Elite		99.99			143					14298.57
Pro			49.99			161					8048.39
Basic		19.99			159					3178.41
=======================================================================
*/



/* 
=====================================================================================
- TASK 2: The "True Churn" vs. "Subscription Churn"
- Business Goal: Prove the raw 28.8% subscription churn rate is artificially inflated 
                 by plan changes, and calculate the True Customer Churn Rate (15.8)
========================================================================= ===========
*/

WITH
Cancelled_Users AS (
	SELECT CustomerID
	FROM subscriptions
	WHERE Status = 'Cancelled'
),
Active_Users AS (
	SELECT CustomerID
	FROM subscriptions
	WHERE Status = 'Active'
),
True_Churners AS (
	-- The EXCEPT removes anyone from the cancelled list
	-- if they also appear in the active list (plan changers)
	SELECT CustomerID FROM Cancelled_Users
	EXCEPT
	SELECT CustomerID FROM Active_Users
),
Metrics AS (
	SELECT
		COUNT(SubscriptionID) AS Total_Logs,
		SUM(CASE WHEN Status = 'Cancelled' THEN 1.0 ELSE 0.0 END) AS Cancelled_Logs,
		COUNT(DISTINCT CustomerID) AS Total_Unique_Customers
	FROM subscriptions
)

SELECT
	Total_Logs,
	Cancelled_Logs,
	ROUND((Cancelled_Logs / Total_Logs) * 100, 1) AS Raw_Churn_Rate_Percentage,
	Total_Unique_Customers,
	(SELECT COUNT(*) FROM True_Churners) AS True_Churners_Count,
	ROUND(((SELECT COUNT(*) FROM True_Churners) * 100.0) / Total_Unique_Customers, 1) AS True_Churn_Rate_Percentage
FROM Metrics;

/* 
===========================================================================================================================
QUERY RESULTS:
---------------------------------------------------------------------------------------------------------------------------
Total_Logs	  Cancelled_Logs	Raw_Churn_Rate_%	Total_Unique_Customers		True_Churners_Count		True_Churn_Rate_%		
---------------------------------------------------------------------------------------------------------------------------
650			  187.0				28.80				550							87						15.80
===========================================================================================================================
*/



/* 
=========================================================================
- TASK 3:Feature Popularity
- Business Goal:Count the access logs for each feature to identify the 
		   most frequently accessed modules.
========================================================================= 
*/

SELECT 
    TRIM(value) AS FeatureName,
    COUNT(*) AS Total_Accesses
FROM usage
CROSS APPLY STRING_SPLIT(FeaturesUsed, ',')
GROUP BY TRIM(value)
ORDER BY Total_Accesses DESC;

/* 
====================================
QUERY RESULTS:
------------------------------------
FeatureName			Total_Accesses	
------------------------------------
API Access			1626
Reporting			1595
Analytics			1572
Export				1568
User Management		1559
Dashboard			1553
Settings			1536
Unknown				195
====================================
*/



/* 
=========================================================================
- TASK 4: The "Zombie Account" Finder
- Business Goal: Identify paying customers who have ZERO usage logs
				 so the CS team can intervene.
========================================================================= 
*/

SELECT
	c.CustomerID,
	c.Name,
	c.Country,
	c.SignupDate,
	c.Segment
FROM 
	customers AS c
LEFT JOIN usage as u
	ON c.CustomerID = u.CustomerID
WHERE
	u.CustomerID IS NULL;

/* 
NOTE: This query returned exactly 53 rows, corresponding to the 53 zombie accounts.
	  Below are 5 examples.

===========================================================================================
QUERY RESULTS:
-------------------------------------------------------------------------------------------
CustomerID	  Name							Country			SignupDate		Segment	
-------------------------------------------------------------------------------------------
3608513		  Davis-Williams				United States	2025-02-04		Small Business
2714803		  Maddox-Valencia				States			2025-04-17		Small Business
5918715		  Marquez Group					United States	2025-08-20		Small Business
4514944		  Tucker-Lewis					Australia		2024-10-07		Small Business
6440561		  Mills, Donovan and Harris		United States	2025-05-30		Mid Market
===========================================================================================
*/



/* 
=========================================================================
- TASK 5: User Session Behavior by Segment
- Business Goal: Calculate the min, max, and avg session minutes to
				 to identify which business segment uses the most.
========================================================================= 
*/

SELECT DISTINCT
    c.Segment,
    MIN(u.MinutesActive) OVER (PARTITION BY c.Segment) AS Min_Session_Minutes,
    MAX(u.MinutesActive) OVER (PARTITION BY c.Segment) AS Max_Session_Minutes,
    PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY CAST(u.MinutesActive AS FLOAT)) 
        OVER (PARTITION BY c.Segment) AS Median_Session_Minutes,
    SUM(u.MinutesActive) OVER (PARTITION BY c.Segment) AS Total_Usage_Minutes
FROM customers AS c
INNER JOIN usage AS u
    ON c.CustomerID = u.CustomerID
ORDER BY Total_Usage_Minutes DESC;

/* 
================================================================================================================
QUERY RESULTS:
----------------------------------------------------------------------------------------------------------------
Segmenmt		Min_Session_Minutes		Max_Session_Minutes		Median_Session_Minutes		Total_Usage_Minutes
----------------------------------------------------------------------------------------------------------------
Small Business	1						371						12							69987
Mid Market		1						238						11							35021
Enterprise		1						131						12							11547
Unknown			1						187						12							9947
================================================================================================================
*/


/*
====================================================================
TASK 6: The Sign-up Anomaly Detector (Time-Series)
Business Goal: Count new signups by month and year to mathematically 
               prove that acquisition flatlined after March 2026.
====================================================================
*/

SELECT 
    FORMAT(CAST(SignupDate AS DATE), 'yyyy-MM') AS Signup_Month,
    COUNT(CustomerID) AS Total_New_Signups
FROM customers
GROUP BY FORMAT(CAST(SignupDate AS DATE), 'yyyy-MM')
ORDER BY Signup_Month ASC;

/*
=========================================
QUERY RESULTS:
-----------------------------------------
Signup_Month		Total_New_Signups
-----------------------------------------
2024-01				6
2024-02				1
2024-03				18
2024-04				24
2024-05				31
2024-06				19
2024-07				21
2024-08				18
2024-09				23
2024-10				25
2024-11				21
2024-12				27
2025-01				22
2025-02				20
2025-03				22
2025-04				21
2025-05				27
2025-06				25
2025-07				25
2025-08				22
2025-09				27
2025-10				22
2025-11				26
2025-12				17
2026-01				18
2026-02				16
2026-04				1
2026-05				1
2026-08				1
2026-09				2
2026-11				1
=========================================
*/



/*
=========================================================================
TASK 7: "Power User" Rankings
Business Goal: Find the top 3 most active users in each business segment 
               so the Marketing team can reach out for case studies.
========================================================================= 
*/

WITH Customer_Usage AS (
    SELECT 
        c.CustomerID,
        c.Name,
        c.Segment,
        SUM(u.MinutesActive) AS Total_Active_Minutes
    FROM customers AS c
    INNER JOIN usage AS u
        ON c.CustomerID = u.CustomerID
    GROUP BY 
        c.CustomerID,
        c.Name,
        c.Segment
),
Ranked_Users AS (
    SELECT 
        CustomerID,
        Name,
        Segment,
        Total_Active_Minutes,
        DENSE_RANK() OVER (PARTITION BY Segment ORDER BY Total_Active_Minutes DESC) AS Segment_Rank
    FROM Customer_Usage
)

SELECT * FROM Ranked_Users
WHERE Segment_Rank <= 3;

/* 
=====================================================================================================
QUERY RESULTS:
-----------------------------------------------------------------------------------------------------
CustomerID		Name						Segment			Total_Active_Minutes		Segment_Rank
-----------------------------------------------------------------------------------------------------
7120868			Taylor-White				Enterprise		851							1
8930103			Stewart Ltd					Enterprise		605							2
9508103			Sanders LLC					Enterprise		588							3
1463060			Hardin-Hughes				Mid Market		2122						1
2229110			Francis-Morgan				Mid Market		1606						2
2166941			Hall, Robinson and Jones	Mid Market		1275						3
7350753			Baker PLC					Small Business	1608						1
4731818			Hicks, Bullock and Bailey	Small Business	1231						2
5093379			Gonzalez-Taylor				Small Business	1200						3
9294272			Hughes, Hoffman and Green	Unknown			1382						1
6229731			Howell and Sons				Unknown			1237						2
6596150			Wagner-Jordan				Unknown			693							3
=====================================================================================================
*/

