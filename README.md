# 📊 SaaS Churn & Revenue Analytics

This project analyzes customer churn behavior and revenue leakage for a SaaS business using SQL, Python, and Power BI.

The goal is simple: identify why customers churn, where revenue is lost, and what actions the business should take.

---

## 🚀 Business Problem

Churn is one of the biggest threats to SaaS growth. Not all churn is equal — losing high-value customers has a much bigger financial impact.

This project focuses on:

- Identifying churn drivers
- Measuring revenue loss
- Segmenting high-risk customers
- Recommending retention strategies

---

## 🗂️ Dataset Overview

The analysis is based on 5 relational tables:

| Table | Description |
|-------|-------------|
| **Accounts** | Customer attributes (industry, country, plan, signup source) |
| **Subscriptions** | Revenue, tenure, churn flags |
| **Churn Events** | Reasons for churn and refund amounts |
| **Feature Usage** | Product engagement metrics and errors |
| **Support Tickets** | Response times, satisfaction, escalations |

---

## 🧰 Tech Stack

- **SQL (MySQL):** Data modeling, joins, CTEs, window functions  
- **Python:** Data exploration & insight generation  
- **Power BI:** Dashboard & storytelling  

---

## 📈 Key Analysis Performed

- Monthly MRR and churn trends  
- Churn segmentation by plan, industry, geography  
- Revenue leakage analysis  
- Cohort retention analysis  
- Tenure-based churn patterns  
- Support impact on churn  
- Feature usage vs churn  
- High-value customer risk analysis  

---

## 🔍 Key Insights

- **Early churn is the biggest risk:** Most customers leave within the first 3–6 months → onboarding is critical  
- **High-value customers drive revenue loss:** Enterprise accounts contribute disproportionately to lost MRR  
- **Pricing is not the main issue:** Churn rates are similar across plans → product experience matters more  
- **Industry & geography matter:** Certain segments show significantly higher churn → targeted retention needed  
- **Support experience impacts retention:** Slow response times correlate with higher churn  
- **Usage ≠ retention:** High usage doesn’t guarantee customers see value  

---

## 📊 Power BI Dashboard

Interactive visuals include:

- KPI Cards: Customers, Churn Rate, MRR, Lost MRR  
- Churn by Plan & Industry  
- Revenue Leakage by Plan  
- Churn Reasons  
- Industry vs Geography Analysis  

**How to use the dashboard:**

1. Open the `PowerBI` folder and launch the `.pbix` file in Power BI Desktop.  
2. Connect the dashboard to the CSV files in the `/data` folder if needed.  
3. Use the slicers and filters to explore churn by plan, industry, geography, and time period.  
4. Hover over charts for tooltips with additional details.  
5. Update visuals dynamically by selecting different segments or KPIs.
---

## 💡 Business Recommendations

- Improve onboarding experience (first 90 days)  
- Focus retention efforts on high-MRR customers  
- Reduce support response delays  
- Build segment-specific retention strategies  
- Improve feature adoption quality, not just usage  

---

## 🙌 What This Project Demonstrates

- Strong SQL skills (CTEs, joins, window functions)  
- Business thinking beyond dashboards  
- Ability to translate data into actionable insights  
- End-to-end analytics workflow

## 📜 Dataset & Credits

- You can download the dataset used in this project from [Kaggle](https://www.kaggle.com/datasets/rivalytics/saas-subscription-and-churn-analytics-dataset).
- This project uses a synthetic SaaS dataset designed for analytics practice.
    - Dataset Author: River @ Rivalytics
    - License: MIT-like (permissive for learning and portfolio use)
- You are free to use, modify, and share this dataset for:
    - Learning
    - Research
    - Portfolio projects
- **Attribution is required.**
