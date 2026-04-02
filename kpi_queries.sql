CREATE DATABASE SAAS_KPI;

Use SAAS_KPI;

-- Accounts table cretion
CREATE TABLE accounts (
    account_id VARCHAR(20) PRIMARY KEY,
    account_name VARCHAR(20),
    industry VARCHAR(20),
    country CHAR(2),
    signup_date DATE,
    referral_source VARCHAR(20),
    plan_tier VARCHAR(20),
    seats INT,
    is_trial BOOLEAN,
    churn_flag BOOLEAN
);

-- Subscription Table Creation
CREATE TABLE subscriptions (
    subscription_id VARCHAR(20) PRIMARY KEY,
    account_id VARCHAR(20),
    start_date DATE,
    end_date VARCHAR(20),
    plan_tier VARCHAR(20),
    seats INT,
    mrr_amount DECIMAL(10,2),
    arr_amount DECIMAL(10,2),
    is_trial BOOLEAN,
    upgrade_flag BOOLEAN,
    downgrade_flag BOOLEAN,
    churn_flag BOOLEAN,
    billing_frequency VARCHAR(20),
    auto_renew_flag BOOLEAN,
    tenure_days INT,
    start_month CHAR(7), 
    is_paying_customer BOOLEAN,
    FOREIGN KEY (account_id) REFERENCES accounts(account_id)
);

-- Feature Usage Table Creation
CREATE TABLE feature_usage (
    usage_id VARCHAR(20),
    subscription_id VARCHAR(20),
    usage_date DATE,
    feature_name VARCHAR(20),
    usage_count INT,
    usage_duration_secs INT,
    error_count INT,
    is_beta_feature BOOLEAN,
    PRIMARY KEY (usage_id, feature_name, usage_date),
    FOREIGN KEY (subscription_id) REFERENCES subscriptions(subscription_id)
);

-- Churn Events Table Creation
CREATE TABLE churn_events (
    churn_event_id VARCHAR(20) PRIMARY KEY,
    account_id VARCHAR(20),
    churn_date DATE,
    reason_code VARCHAR(20),
    refund_amount_usd DECIMAL(10,2),
    preceding_upgrade_flag BOOLEAN,
    preceding_downgrade_flag BOOLEAN,
    is_reactivation BOOLEAN,
    feedback_text VARCHAR(50),
    FOREIGN KEY (account_id) REFERENCES accounts(account_id)
);

-- Support Tickets Table Creation
CREATE TABLE support_tickets (
    ticket_id VARCHAR(20) PRIMARY KEY,
    account_id VARCHAR(20),
    submitted_at DATETIME,
    closed_at DATETIME,
    resolution_time_hours INT,
    priority VARCHAR(20),
    first_response_time_minutes INT,
    satisfaction_score INT,
    escalation_flag BOOLEAN,
    response_delay_flag BOOLEAN,
    no_feedback_flag BOOLEAN,
    FOREIGN KEY (account_id) REFERENCES accounts(account_id)
);

-- Check which directory MySQL allows for file imports, since it restricts paths for security.

SHOW VARIABLES LIKE 'secure_file_priv';

-- Place your CSV file in the directory returned above before using LOAD DATA INFILE.

-- Load data from clean_accounts.csv file to table accounts
LOAD DATA INFILE 'C:\\ProgramData\\MySQL\\MySQL Server 8.0\\Uploads\\clean_accounts.csv'
INTO TABLE accounts
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
IGNORE 1 ROWS;

-- Load data from clean_subscriptions.csv file to table subscriptions
LOAD DATA INFILE 'C:\\ProgramData\\MySQL\\MySQL Server 8.0\\Uploads\\clean_subscriptions.csv'
INTO TABLE subscriptions
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
IGNORE 1 ROWS;

-- We initially load 'end_date' as text (VARCHAR) because the CSV has missing values
-- or placeholders like 'NaT'. MySQL DATE columns cannot accept invalid dates,
-- so importing directly would fail with Error 1292. 
-- After loading, we clean the column by converting empty strings or 'NaT' to NULL,
-- then convert the column to DATE so it can be used in date calculations safely.

SET SQL_SAFE_UPDATES = 0;

UPDATE subscriptions
SET end_date = NULL
WHERE end_date = '' OR end_date = 'NaT';

ALTER TABLE subscriptions
MODIFY end_date DATE;

UPDATE subscriptions
SET end_date = STR_TO_DATE(end_date, '%Y-%m-%d')
WHERE end_date IS NOT NULL;

SET SQL_SAFE_UPDATES = 1;

-- Load data from clean_usage.csv file to table feature_usage
LOAD DATA INFILE 'C:\\ProgramData\\MySQL\\MySQL Server 8.0\\Uploads\\clean_usage.csv'
INTO TABLE feature_usage
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
IGNORE 1 ROWS;

-- Load data from clean_churn.csv file to table churn_events
LOAD DATA INFILE 'C:\\ProgramData\\MySQL\\MySQL Server 8.0\\Uploads\\clean_churn.csv'
INTO TABLE churn_events
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
IGNORE 1 ROWS;

-- Load data from clean_tickets.csv file to table support_tickets
LOAD DATA INFILE 'C:\\ProgramData\\MySQL\\MySQL Server 8.0\\Uploads\\clean_tickets.csv'
INTO TABLE support_tickets
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
IGNORE 1 ROWS;


-- 1️. Total MRR per month
-- Shows how much subscription revenue the company makes each month, highlighting growth or decline trends.

SELECT 
    DATE_FORMAT(start_date, '%Y-%m') AS month,
    SUM(mrr_amount) AS total_mrr
FROM subscriptions
GROUP BY month
ORDER BY month;

-- 2. Churn rate per month
-- Shows the monthly percentage of customers leaving, highlighting churn trends or spikes.
SELECT 
    DATE_FORMAT(start_date, '%Y-%m') AS month,
    COUNT(CASE WHEN churn_flag = 1 THEN 1 END) / COUNT(*) AS churn_rate
FROM subscriptions
GROUP BY month
ORDER BY month;

-- 3. Revenue by Plan Tier
-- Shows revenue and customer count by plan, highlighting top and low-performing tiers.
SELECT 
    plan_tier,
    SUM(mrr_amount) AS total_mrr,
    SUM(arr_amount) AS total_arr,
    COUNT(*) AS total_subscriptions
FROM subscriptions
GROUP BY plan_tier
ORDER BY total_mrr DESC;

-- 4. Customer retention (basic cohort) using CTE
-- Shows customer retention over time by signup month, highlighting strong and weak cohorts.

WITH monthly_customers AS (
    SELECT 
        account_id,
        DATE_FORMAT(start_date, '%Y-%m') AS start_month,
        churn_flag
    FROM subscriptions
)
SELECT 
    start_month,
    COUNT(account_id) AS total_customers,
    SUM(CASE WHEN churn_flag = 0 THEN 1 ELSE 0 END) AS retained_customers,
    ROUND(SUM(CASE WHEN churn_flag = 0 THEN 1 ELSE 0 END) / COUNT(account_id), 2) AS retention_rate
FROM monthly_customers
GROUP BY start_month
ORDER BY start_month;

-- 5. Churn by Plan Tier with CASE for high-value vs low-value
-- Shows churn by plan and revenue segment, flagging high-risk and high-value customers.
SELECT 
    plan_tier,
    CASE 
        WHEN mrr_amount >= 1000 THEN 'High Value'
        ELSE 'Low Value'
    END AS value_segment,
    COUNT(*) AS churned_customers
FROM subscriptions
WHERE churn_flag = 1
GROUP BY plan_tier, value_segment
ORDER BY plan_tier, value_segment;

-- 6. Churn by Tenure Buckets
--  Groups churn by customer tenure, highlighting when cancellations are most likely.
WITH tenure_cte AS (
    SELECT 
        account_id,
        DATEDIFF(end_date, start_date) AS tenure_days,
        churn_flag
    FROM subscriptions
    WHERE churn_flag = 1
)
SELECT 
    CASE 
        WHEN tenure_days <= 30 THEN '0-30 days'
        WHEN tenure_days <= 90 THEN '31-90 days'
        WHEN tenure_days <= 180 THEN '91-180 days'
        ELSE '180+ days'
    END AS tenure_bucket,
    COUNT(*) AS churned_count
FROM tenure_cte
GROUP BY tenure_bucket
ORDER BY tenure_bucket;

-- 7. Revenue lost due to churn per month (join with accounts)
--  Shows monthly revenue lost from churned accounts, highlighting periods of revenue leakage.
SELECT 
    DATE_FORMAT(s.start_date, '%Y-%m') AS month,
    SUM(s.mrr_amount) AS lost_mrr
FROM subscriptions s
JOIN accounts a ON s.account_id = a.account_id
WHERE s.churn_flag = 1
GROUP BY month
ORDER BY month;


-- 8. Support tickets impact on churn
--   Links support metrics to churn, showing tickets, response delays, and churn by plan.

WITH tickets_summary AS (
    SELECT 
        account_id,
        COUNT(*) AS total_tickets,
        SUM(CASE WHEN first_response_time_minutes > 60 THEN 1 ELSE 0 END) AS delayed_responses
    FROM support_tickets
    GROUP BY account_id
)
SELECT 
    s.plan_tier,
    AVG(ts.total_tickets) AS avg_tickets_per_account,
    AVG(ts.delayed_responses) AS avg_delayed_responses,
    SUM(s.churn_flag) AS churned_accounts
FROM subscriptions s
JOIN tickets_summary ts ON s.account_id = ts.account_id
GROUP BY s.plan_tier
ORDER BY churned_accounts DESC;

-- 9.  Feature usage vs churn
--   Shows feature usage and errors by subscription, linking low usage or issues to churn.

WITH feature_summary AS (
    SELECT 
        subscription_id,
        SUM(usage_count) AS total_usage,
        SUM(error_count) AS total_errors
    FROM feature_usage
    GROUP BY subscription_id
)
SELECT 
    s.plan_tier,
    AVG(fs.total_usage) AS avg_feature_usage,
    AVG(fs.total_errors) AS avg_errors,
    SUM(s.churn_flag) AS churned_subscriptions
FROM subscriptions s
LEFT JOIN feature_summary fs ON s.subscription_id = fs.subscription_id
GROUP BY s.plan_tier
ORDER BY churned_subscriptions DESC;


-- 10. Churn reasons analysis
-- Shows top churn reasons and average refunds, highlighting areas to improve retention.

SELECT 
    reason_code,
    COUNT(*) AS churn_count,
    ROUND(AVG(refund_amount_usd), 2) AS avg_refund
FROM churn_events
GROUP BY reason_code
ORDER BY churn_count DESC;

-- 11. Revenue at Risk by Plan + High-Value Customers
-- Shows financial impact per plan and high-value vs low-value using window functions:


WITH value_flag AS (
    SELECT *,
           CASE WHEN mrr_amount >= 1000 THEN 'High Value' ELSE 'Low Value' END AS value_segment
    FROM subscriptions
)
SELECT plan_tier,
       value_segment,
       SUM(mrr_amount) AS total_mrr,
       SUM(churn_flag * mrr_amount) AS lost_mrr,
       ROUND(SUM(churn_flag * mrr_amount)/SUM(mrr_amount),2) AS revenue_loss_pct,
       COUNT(account_id) AS total_accounts,
       SUM(churn_flag) AS churned_accounts,
       ROUND(SUM(churn_flag)/COUNT(account_id),2) AS churn_rate
FROM value_flag
GROUP BY plan_tier, value_segment
ORDER BY lost_mrr DESC;

-- 12. Top Churned Industries and Countries
-- Combines accounts + subscriptions for segmentation with window function ranking:
SELECT 
    a.industry,
    a.country,
    COUNT(s.account_id) AS total_accounts,
    SUM(s.churn_flag) AS churned_accounts,
    ROUND(SUM(s.churn_flag)/COUNT(s.account_id),2) AS churn_rate,
    RANK() OVER(PARTITION BY a.industry ORDER BY SUM(s.churn_flag)/COUNT(s.account_id) DESC) AS churn_rank
FROM subscriptions s
JOIN accounts a ON s.account_id = a.account_id
GROUP BY a.industry, a.country
ORDER BY churn_rate DESC;

-- 13. Cohort Retention With Window Functions
-- Tracks retention month over month per signup cohort:

WITH cohort AS (
    SELECT account_id,
           DATE_FORMAT(start_date, '%Y-%m') AS signup_month,
           DATE_FORMAT(COALESCE(end_date, CURDATE()), '%Y-%m') AS churn_month,
           churn_flag
    FROM subscriptions
)
SELECT signup_month,
       churn_month,
       COUNT(account_id) AS cohort_size,
       SUM(CASE WHEN churn_flag=0 THEN 1 ELSE 0 END) AS retained_count,
       ROUND(SUM(CASE WHEN churn_flag=0 THEN 1 ELSE 0 END)/COUNT(account_id),2) AS retention_rate,
       ROW_NUMBER() OVER(PARTITION BY signup_month ORDER BY churn_month) AS month_number
FROM cohort
GROUP BY signup_month, churn_month
ORDER BY signup_month, month_number;

-- 14. Support Response Impact Using CASE + Window Functions
-- Advanced version of support vs churn:

WITH ticket_flags AS (
    SELECT s.account_id,
           s.plan_tier,
           SUM(CASE WHEN st.first_response_time_minutes > 60 THEN 1 ELSE 0 END) AS delayed_responses,
           COUNT(st.ticket_id) AS total_tickets,
           SUM(s.churn_flag) AS churned_flag
    FROM subscriptions s
    LEFT JOIN support_tickets st ON s.account_id = st.account_id
    GROUP BY s.account_id, s.plan_tier
)
SELECT plan_tier,
       AVG(total_tickets) AS avg_tickets,
       AVG(delayed_responses) AS avg_delays,
       SUM(churned_flag) AS total_churned,
       ROUND(SUM(churned_flag)/COUNT(account_id),2) AS churn_rate
FROM ticket_flags
GROUP BY plan_tier;

-- 15. Feature Engagement by Subscription & Churn
-- Include beta vs non-beta features:

WITH feature_engagement AS (
    SELECT subscription_id,
           SUM(usage_count) AS total_usage,
           SUM(error_count) AS total_errors,
           SUM(CASE WHEN is_beta_feature THEN usage_count ELSE 0 END) AS beta_usage
    FROM feature_usage
    GROUP BY subscription_id
)
SELECT s.plan_tier,
       AVG(fe.total_usage) AS avg_usage,
       AVG(fe.total_errors) AS avg_errors,
       AVG(fe.beta_usage) AS avg_beta_usage,
       SUM(s.churn_flag) AS churned_accounts
FROM subscriptions s
LEFT JOIN feature_engagement fe ON s.subscription_id = fe.subscription_id
GROUP BY s.plan_tier;
