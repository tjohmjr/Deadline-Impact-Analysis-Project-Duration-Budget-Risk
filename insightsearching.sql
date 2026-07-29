USE Revised_Insight_Edge_Consulting;

-- QUERY 1: Top 20 Projects by Duration

SELECT
    Name,
    StartDate,
    EndDate,
    CASE
        WHEN EndDate IS NULL
            THEN DATEDIFF('2025-01-01', StartDate)
        ELSE DATEDIFF(EndDate, StartDate)
    END AS days,
    CASE WHEN EndDate IS NOT NULL THEN 1 ELSE 0 END AS has_due
FROM project
ORDER BY days DESC
LIMIT 20;

-- QUERY 2: Average Duration by Due Date Group

SELECT
    CASE
        WHEN EndDate IS NOT NULL THEN 'Has Due Date'
        ELSE 'No Due Date'
    END AS grp,
    AVG(
        CASE
            WHEN EndDate IS NULL
                THEN DATEDIFF('2025-01-01', StartDate)
            ELSE DATEDIFF(EndDate, StartDate)
        END
    ) AS avg_days,
    COUNT(*) AS cnt
FROM project
GROUP BY grp;

-- QUERY 3: Top 10 Open Projects by Budget

SELECT
    Name,
    BudgetAmount
FROM project
WHERE EndDate IS NULL
ORDER BY BudgetAmount DESC
LIMIT 10;

-- QUERY 4: Top 10 Closed Projects by Budget

SELECT
    Name,
    BudgetAmount
FROM project
WHERE EndDate IS NOT NULL
ORDER BY BudgetAmount DESC
LIMIT 10;