# 📊 Subscription-Based SaaS Analytics: End-to-End Data Engineering & Business Intelligence

## 🎯 Executive Summary

In the subscription economy, sustainable growth and aggressive churn are often hidden within messy, unstructured user telemetry. This project executes a full-stack analytics workflow—from raw data pipeline engineering to SQL-driven business intelligence and Power BI visualization. By transforming over 6,000 raw usage logs into a governed analytical layer, this project diagnoses artificial churn inflation, isolates immediate flight risks, and identifies the exact product features driving enterprise value, demonstrating how rigorous data strategy directly influences SaaS operations.

---

## 🔍 Business Problem
| Problem | Impact | Question |
|---------|--------|----------|
| **Churn Ambiguity** | Revenue Risk | Is the 28.8% cancellation rate representing true customer loss, or just internal plan changes? |
| **Hidden Flight Risks** | Retention Risk | Are active, paying customers quietly disengaging and preparing to churn? |
| **Product Misalignment** | GTM Risk | Which features actually drive platform usage? Is marketing aligned with user behavior? |
| **Revenue Concentration** | Business Risk | Which subscription tiers are true engines of MRR vs. vanity metrics? |

---

## 🗄️ DATA ARCHITECTURE
To support the business objectives, a robust relational data model was designed. Below is the Entity-Relationship schema defining the core tables and their cardinality.

![Data Model](images/data_model.PNG)

### Data Dictionary
| Table | Primary Key | Foreign Keys | Key Attributes |
| :--- | :--- | :--- | :--- |
| **Customers** | `CustomerID` | None | `Name`, `Country`, `SignupDate`, `Segment` |
| **Plans** | `PlanID` | None | `PlanName`, `MonthlyPrice` |
| **Subscriptions** | `SubscriptionID` | `CustomerID`, `PlanID` | `Status` (Active/Cancelled) |
| **Usage Logs** | `LogID` | `CustomerID` | `Date`, `MinutesActive`, `FeaturesUsed` |

---

## 📋 Methodology

The project was executed through a rigorous, five-phase analytics engineering pipeline.

### Phase I: 🤖 Synthetic Data Engineering & ETL

**Files:** [scripts/generate_saas_data.py](scripts/generate_saas_data.py) → [data/01_raw/](data/01_raw/)

Rather than relying on textbook data, synthetic datasets were generated with **intentional, realistic anomalies** to test the downstream cleaning pipeline:

- **550 Customers** with segmentation (Small Business, Mid-Market, Enterprise)
- **650 Subscriptions** including historical and duplicate records
- **3 Pricing Tiers** (Basic $19.99, Pro $49.99, Elite $99.99)
- **6,500 Usage Logs** tracking feature interactions

**Injected Data Imperfections:**
- 🗓️ **Temporal Noise:** Mixed date formats (`YYYY-MM-DD`, `MM/DD/YYYY`, `DD-MM-YYYY`)
- 🌍 **Geographical Fracturing:** Country name variations ("US", "USA", "United States")
- 📊 **Telemetry Errors:** 2% of usage minutes forced negative (simulating bad tracking)
- 🔁 **Structural Duplication:** 15 exact duplicate subscription rows

---

### Phase II: 🧹 Data Governance & Sanitation Pipeline

**Files:** [docs/01_cleaning_plan.md](docs/01_cleaning_plan.md) | [notebooks/01_data_cleaning.ipynb](notebooks/01_data_cleaning.ipynb)

A reliable BI layer requires absolute data trust. The raw data underwent rigorous sanitation to enforce schema integrity:

**Key Transformations:**
- ✅ **Type Casting & Formatting:** Stripped financial constraints (`$19.99` → `19.99`); parsed all date strings into ISO-compliant `datetime` format
- ✅ **Categorical Normalization:** Imputed nulls with business-safe `"Unknown"` flags; standardized country permutations
- ✅ **Sanitizing Logical Impossibilities:** Corrected negative session minutes using absolute value transformations
- ✅ **Deduplication:** Applied exact-match deduplication to prevent artificially inflated counts
- ✅ **Export:** Validated tables saved to [data/02_processed/](data/02_processed/)

---

### Phase III: 📈 Exploratory Data Analysis (EDA)

**File:** [notebooks/02_eda.ipynb](notebooks/02_eda.ipynb)

Before executing complex SQL logic, the processed data was profiled to establish baseline distributions:

**Analysis Highlights:**
- 📊 Customer segment mix (60% Small Business skew identified)
- 🎯 Outlier analysis on `MinutesActive` telemetry using box plots
- 💡 Power user long-tail distribution patterns
- 🔍 Feature adoption heatmaps and temporal trends

---

### Phase IV: 🔗 Advanced SQL Business Intelligence

**Files:** [scripts/load_to_sql.py](scripts/load_to_sql.py) | [queries/analysis.sql](queries/analysis.sql)

Raw rows were translated into strategic business metrics using advanced T-SQL techniques:

**Advanced SQL Techniques:**

| Technique | Purpose | SQL Example |
|-----------|---------|-------------|
| **Cohort Isolation** | Separate churners from plan-switchers | `EXCEPT` operator for True Churn calculation |
| **Risk Identification** | Find customers with zero usage | `LEFT JOIN ... WHERE IS NULL` for Zombie Accounts |
| **Non-Parametric Statistics** | Prevent power-user skew in averages | `PERCENTILE_CONT(0.5) WITHIN GROUP` for median |
| **String Parsing** | Unpack comma-separated features | `CROSS APPLY STRING_SPLIT()` for feature ranking |
| **Window Functions** | Segment-level aggregations | `RANK() OVER (PARTITION BY Segment)` |

---

### Phase V: 📊 Visualization & Executive Dashboarding

**File:** [dashboards/dashboard.pbix](dashboards/dashboard.pbix)

The resulting analytical tables were materialized into an interactive presentation layer:

**Power BI Data Model:**
- ⭐ **Star Schema:** Customers/Plans as dimensions; Subscriptions/Usage as facts
- 📐 **DAX Measures:** See [docs/02_dax_reference.md](docs/02_dax_reference.md) for complete measure reference
- 🎯 **KPI Tracking:** MRR, True Churn Rate, Active Subscribers, Power Users

---

## 🛠️ Technical Stack

| Phase | Tools | Skills |
|:------|:------|:-------|
| **1. Data Engineering** | Python, Faker, NumPy | Synthetic Generation, Schema Design, Anomaly Injection |
| **2. Data Governance** | Python, Pandas | Data Cleaning, Type Casting, Deduplication, Imputation |
| **3. Exploratory Analysis** | Jupyter, Pandas, Matplotlib, Seaborn | Statistical Profiling, Distribution Analysis, Outlier Detection |
| **4. Business Intelligence** | SQL Server, T-SQL | Advanced Joins, Window Functions, CTEs, Cohort Analysis |
| **5. Visualization** | Power BI, DAX | Executive Dashboards, KPI Tracking, Data Storytelling |

---

## 📈 EXECUTIVE DASHBOARD
The final Power BI reporting layer was designed to provide stakeholders with an interactive, high-level view of MRR, Churn dynamics, and platform telemetry.

*Executive Overview)*
![Dashboard Page 1](images/dashboard_page_1.PNG)

*(Product Features and User Behavior)*
![Dashboard Page 2](images/dashboard_page_2.PNG)

## 🎯 Key Results & Business Recommendations

The SQL analysis surfaced high-impact insights that directly address core business problems:

### 📉 Result 1: The Churn Illusion

**Finding:** Raw cancellation rate (28.8%) was artificially inflated by users switching tiers.

**True Customer Churn Rate:** **15.8%** *(fundamentally healthier)*

**Recommendation:** Overhaul executive KPI reporting to distinguish "True Churn" from "Subscription Churn" to prevent operational panic over standard plan migrations.

---

### 💰 Result 2: The Revenue Engine

**Finding:** Elite tier generates **$14,298.57 MRR**—drastically outpacing Pro ($8,048) and Basic ($3,178) combined.

**Revenue Concentration:** 62% of MRR from single tier

**Recommendation:** Realign Q3 sales incentives to focus entirely on identifying high-usage Mid-Market clients and upselling them into Elite tier.

---

### ⚠️ Result 3: Zombie Accounts

**Finding:** **53 active, paying customers with zero usage logs** identified via `LEFT JOIN` telemetry analysis.

**Churn Risk:** ~9.6% of customer base at immediate risk

**Recommendation:** Trigger automated alert to Customer Success team for immediate, targeted re-onboarding intervention prior to next billing cycle.

---

### 🔧 Result 4: Technical Feature Focus

**Finding:** Platform utilization heavily skews toward data extraction over visualization:
- API Access: **1,626 hits**
- Reporting: **1,595 hits**
- Analytics: **1,572 hits**

**Implication:** Developer-centric vs. business-user adoption

**Recommendation:** Product Marketing must pivot ad messaging and feature highlights to target developers and technical leads.

---

### 📊 Result 5: Acquisition Stagnation

**Finding:** New user signups flatlined to 1–2 per month after March 2026.

**Growth Impact:** No meaningful acquisition growth in final 2 months

**Recommendation:** Launch urgent cross-functional audit of marketing spend, website analytics, and sales funnels from April 2026 onward.

---

## 📚 Documentation

- [Data Cleaning Plan](docs/01_cleaning_plan.md) — Detailed data quality assessment and remediation strategy
- [DAX Reference Dictionary](docs/02_dax_reference.md) — Complete technical reference for all Power BI measures

---

## 🔗 Quick Links

| Asset | Purpose |
|-------|---------|
| [Data Generation Script](scripts/generate_saas_data.py) | Create synthetic SaaS dataset with realistic anomalies |
| [Cleaning Notebook](notebooks/01_data_cleaning.ipynb) | Data profiling, transformation, and validation |
| [EDA Notebook](notebooks/02_eda.ipynb) | Statistical analysis and distribution mapping |
| [SQL Queries](queries/analysis.sql) | 7 strategic business intelligence questions |
| [Power BI Dashboard](dashboards/dashboard.pbix) | Interactive executive reporting layer |
