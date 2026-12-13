
# Marketing A/B Test Lift, Funnel Performance & ROAS Analytics

An end-to-end marketing analytics project using **Python, Microsoft SQL Server and Power BI** to evaluate an A/B experiment, measure conversion lift, analyse funnel and campaign performance, and assess data quality before making a rollout decision.

> **Dataset:** Synthetic marketing experiment data. The business recommendations are illustrative and should not be treated as evidence from a live commercial experiment.

## Project Objectives

- Compare **Control** and **Treatment** using conversion rate, click-through rate (CTR), revenue and return on ad spend (ROAS).
- Quantify **absolute and relative conversion lift** and assess statistical significance.
- Explore differences by **marketing channel, campaign, customer segment, device type and country**.
- Examine daily trends and document validation and attribution limitations.
- Demonstrate a reproducible workflow from Python data preparation through SQL reporting to Power BI dashboards.

## Tools and Technologies

| Stage | Tools | Purpose |
|---|---|---|
| Data preparation and statistics | Python, Jupyter Notebook | Cleaning, validation, exploratory analysis, hypothesis testing and export |
| Data storage and reporting | SQL Server 2022, SQL Server Management Studio (SSMS), T-SQL | Staging, validation, controlled promotion, audit trail and reporting views |
| Dashboarding | Power BI Desktop, DAX | KPIs, A/B comparisons, channel and campaign insights, daily trends and data-quality reporting |
| Version control | GitHub | Source code and project documentation |

## Dataset and Validation

The source is a **synthetic** marketing A/B test dataset. Participants are assigned to either a Control group (existing approach) or Treatment group (alternative approach).

Records include experiment assignment, campaign/channel engagement, conversion outcomes, revenue, costs and segmentation attributes.

| Data Preparation Result | Count |
|---|---:|
| Original source records | 50,000 |
| Cleaned participant records | 49,531 |
| Rejected records | 330 |
| Records flagged for review | 139 |
| Control participants | 24,593 |
| Treatment participants | 24,938 |
| Columns in final participant dataset | 18 |

The cleaning process included field and data-type checks, missing-value and duplicate checks, experiment validity checks, and separation of records requiring rejection or review.

The final SQL-ready output is:

`processed/clean_marketing_ab.csv`

### Data Quality and Attribution

During validation, **330 records were rejected** and **139 records were flagged for review**.

Additionally, **2,070 recorded conversions did not have a corresponding recorded click**.

This represents an attribution and tracking limitation. Therefore, impression, click and conversion totals should not be interpreted as a confirmed sequential user journey for every participant.

## Experiment Results

### Control vs Treatment Performance

| KPI | Control | Treatment |
|---|---:|---:|
| Participants | 24,593 | 24,938 |
| Impressions | 110,911 | 112,063 |
| Clicks | 14,303 | 17,715 |
| Conversions | 1,834 | 2,116 |
| CTR | 12.90% | 15.81% |
| Conversion Rate | 7.46% | 8.49% |
| Revenue | £130,498.36 | £146,844.24 |
| Campaign Cost | £106,233.80 | £106,903.70 |
| ROAS | 1.23 | 1.37 |

### Overall KPIs

| KPI | Result |
|---|---:|
| Total Participants | 49,531 |
| Total Impressions | 222,974 |
| Total Clicks | 32,018 |
| Total Conversions | 3,950 |
| Click-Through Rate | 14.36% |
| Conversion Rate | 7.97% |
| Total Revenue | £277,342.60 |
| Total Campaign Cost | £213,137.50 |
| ROAS | 1.30 |

### Conversion Lift and Statistical Analysis

Statistical hypothesis testing was conducted to evaluate whether the observed conversion-rate difference between Control and Treatment was statistically significant.

The results were:

- **Absolute Conversion Lift:** +1.03 percentage points
- **Relative Conversion Lift:** +13.78%
- **P-value:** 0.000024
- **95% Confidence Interval:** +0.55 to +1.50 percentage points

The overall experiment result was statistically significant at the 5% significance level.

However, these results apply to the overall experiment and do not establish statistical significance for individual campaigns, channels, devices, countries or customer segments.

### Business Interpretation

Treatment achieved a higher conversion rate and ROAS compared with Control.

The results support considering a **controlled rollout**, subject to further validation, business approval, monitoring and investigation of attribution limitations.

Statistical significance alone does not justify an unconditional full rollout.

## Project Workflow

### Phase 1: Python — Data Cleaning, EDA and Statistical Analysis

Python was used for data preprocessing, validation, exploratory data analysis and statistical evaluation.

The workflow included:

1. Importing and inspecting the original dataset.
2. Checking column types, missing values and duplicate records.
3. Validating experiment assignments and participant records.
4. Separating accepted, rejected and review records.
5. Documenting data-quality assumptions and decisions.
6. Exporting the cleaned dataset for SQL Server.
7. Calculating marketing KPIs, including CTR, CVR, revenue, cost and ROAS.
8. Performing statistical analysis and calculating confidence intervals.
9. Testing the reproducibility of the Python workflow.

**Key Python Files**

- `python/Marketing_AB_Test_Project(3).ipynb` — Jupyter notebook containing the analysis.
- `python/marketing_ab_pipeline.py` — standalone data-processing pipeline.
- `python/requirements.txt` — Python dependencies.
- `processed/clean_marketing_ab.csv` — cleaned dataset used for SQL analysis.

The notebook and pipeline were validated during development.

File paths and local Python environment settings should be reviewed after moving or cloning the project.

### Phase 2: SQL Server — Data Validation and Reporting

SQL Server was used to store, validate and organise the cleaned data for business reporting.

The workflow included:

1. Creating the `Marketing_AB_Test` database.
2. Creating the staging table.
3. Importing 49,531 cleaned records into SQL Server using the SSMS Import Wizard.
4. Performing pre-promotion validation checks.
5. Creating the final participant table.
6. Implementing a controlled data-promotion procedure.
7. Recording load results in an audit table.
8. Creating analytical SQL views for Power BI.
9. Verifying data consistency and reporting outputs.

#### Main SQL Objects

| SQL Object | Purpose |
|---|---|
| `stg.MarketingABParticipants` | Staging table containing imported data |
| `dbo.MarketingABParticipants` | Final validated participant table |
| `dbo.usp_ControlledPromotion` | Transactional data-promotion procedure |
| `dbo.MarketingABLoadAudit` | Records data-loading audit information |
| `dbo.vw_ExperimentSummary` | Control vs Treatment KPI summary |
| `dbo.vw_FunnelChannel` | Channel and campaign performance |
| `dbo.vw_SegmentDeviceCountry` | Segment, device and country analysis |
| `dbo.vw_DailyTrendDataQuality` | Daily trends and data-quality monitoring |

#### SQL Reporting Views

Four SQL reporting views were created.

| View | Rows | Description |
|---|---:|---|
| `vw_ExperimentSummary` | 2 | Experiment-group performance |
| `vw_FunnelChannel` | 40 | Channel, campaign and group performance |
| `vw_SegmentDeviceCountry` | 22 | Segment, device and country performance |
| `vw_DailyTrendDataQuality` | 180 | Daily trends and audit context |

Fourteen SQL scripts were created, covering database setup, staging, validation, controlled promotion, reporting and final auditing.

The SQL scripts are available in the `sql/` folder.

The SQL environment and import procedure are documented in:

`documentation/sql_environment_and_loading.txt`

**Note:** The staging-table import was performed manually through the SSMS Import Wizard. The controlled promotion procedure was tested and verified separately.

### Phase 3: Power BI — Dashboard Development

Power BI Desktop was used to create a four-page analytical report connected to SQL Server.

The report uses the final participant dataset and four SQL reporting views.

The Power BI file is available at:

`powerbi/Marketing_AB_Test_Analytics.pbix`

#### Page 1 — Experiment Overview

This page provides an overall summary of the A/B test.

It includes:

- Total participants and conversions
- Overall conversion rate
- Absolute and relative conversion lift
- Revenue, campaign cost and ROAS
- Control vs Treatment conversion-rate comparison
- Control vs Treatment ROAS comparison
- Statistical significance results
- Business interpretation and rollout considerations

#### Page 2 — Funnel & Channel Performance

This page analyses marketing engagement and channel effectiveness.

It includes:

- Total impressions
- Total clicks
- Total conversions
- Click-through rate
- Conversion rate
- Conversions by marketing channel
- Clicks by marketing channel
- CTR by channel
- CVR by channel
- ROAS by channel

#### Page 3 — Campaign & Segment Performance

This page examines campaign and customer-group performance.

It includes:

- Conversions by campaign
- Conversion rate by campaign
- Conversion rate by customer segment
- Conversion rate by device type
- Conversion rate by country

The subgroup comparisons are exploratory and should not be interpreted as independent statistical significance findings.

#### Page 4 — Daily Trends & Data Quality

This page monitors experiment performance over time and highlights data-quality limitations.

It includes:

- Daily conversions by experiment group
- Daily clicks by experiment group
- Daily impressions by experiment group
- Rejected records
- Records flagged for review
- Conversions without recorded clicks
- Data-quality interpretation and recommendations

### Power BI DAX Measures

The following measures were created:

1. Total Participants
2. Total Conversions
3. Conversion Rate (%)
4. Total Revenue (GBP)
5. Total Campaign Cost (GBP)
6. ROAS
7. Click-Through Rate (%)
8. Absolute Conversion Lift (pp)
9. Relative Conversion Lift (%)
10. Revenue per Eligible Participant (GBP)
11. Total Impressions
12. Total Clicks

The SQL reporting views were kept independent within the Power BI data model.

Therefore, filters from one table do not automatically affect visuals based on other independent reporting views.

The fixed statistical findings and data-quality indicators refer to the full experiment rather than dynamically recalculating for report selections.

**Important:** Full-load rejected and review counts are repeated in the daily SQL reporting view. These values must not be summed across dates or experiment groups.

## Repository Structure

```text
Marketing_AB_Test_Project/
├── README.md
├── raw/
├── processed/
│   └── clean_marketing_ab.csv
├── rejected/
├── python/
│   ├── Marketing_AB_Test_Project(3).ipynb
│   ├── marketing_ab_pipeline.py
│   └── requirements.txt
├── sql/
│   ├── 01_create_database.sql
│   ├── 02_create_staging_table.sql
│   ├── 03_verify_staging_table.sql
│   ├── 04_validate_staging_data.sql
│   ├── 05_pre_promotion_validation.sql
│   ├── 06_create_final_table.sql
│   ├── 07_create_load_audit_table.sql
│   ├── 08_controlled_promotion.sql
│   ├── 09_experiment_summary_view.sql
│   ├── 10_funnel_channel_view.sql
│   ├── 11_segment_device_country_view.sql
│   ├── 12_daily_trend_data_quality_view.sql
│   ├── 13_verify_promotion_rerun.sql
│   └── 14_final_sql_audit.sql
├── powerbi/
│   └── Marketing_AB_Test_Analytics.pbix
└── documentation/
    ├── sql_environment_and_loading.txt
    └── Marketing_AB_Test_Project_Requirements.docx
```

The repository structure shows the main project folders and files. Additional generated quality-control and analytical outputs may also be present.

## How to Reproduce the Project

### 1. Python Setup

Clone or download the repository and install the required Python dependencies.

```bash
python -m pip install -r python/requirements.txt
```

Review the saved notebook and pipeline input/output paths before running them.

Run the Jupyter notebook or standalone pipeline with the synthetic source dataset available locally.

Verify that the cleaned data contains 49,531 participant records.

### 2. SQL Server Setup

1. Install or connect to Microsoft SQL Server.
2. Open SQL Server Management Studio.
3. Execute the SQL scripts in their documented order.
4. Import `processed/clean_marketing_ab.csv` into the SQL staging table.
5. Run the validation and controlled promotion procedures.
6. Verify the final table, audit records and reporting views.

Refer to the SQL environment documentation for additional setup notes.

### 3. Power BI Setup

1. Open `powerbi/Marketing_AB_Test_Analytics.pbix` in Power BI Desktop.
2. Configure the SQL Server connection for your local instance.
3. Connect to the `Marketing_AB_Test` database.
4. Refresh the imported tables.
5. Verify all four dashboard pages.
6. Compare the dashboard KPIs with the Python and SQL results.

## Validation and Quality Assurance

The following validations were performed during development:

- Python notebook executed successfully after restarting the kernel.
- Standalone Python pipeline was tested.
- Original, accepted, rejected and review record counts reconciled.
- SQL staging and final tables each contained 49,531 records.
- Controlled promotion and audit records were verified.
- Four SQL reporting views returned the expected number of rows.
- Power BI headline KPIs matched the Python and SQL analysis.
- Overall conversion lift and statistical results were checked.
- Four Power BI dashboard pages were developed.

Before publishing, the final saved files should be reopened and checked after any folder changes.

A locale-dependent currency grouping issue was observed in some Power BI cards. The underlying revenue and cost calculations were verified.

## Limitations

### Synthetic Dataset

The project uses synthetic marketing experiment data. Findings demonstrate the analytical methodology and should not be treated as actual business campaign outcomes.

### Conversion Attribution

A total of 2,070 conversions occurred without recorded clicks.

This limits the interpretation of the marketing funnel as a strictly sequential customer journey.

### Subgroup Analysis

Channel, campaign, device, country and customer-segment findings are exploratory.

The overall experiment's statistical significance does not establish statistical significance within each subgroup.

### Rollout Decision

No formal business-approved rollout threshold was available.

Any rollout decision should consider business objectives, tracking reliability, monitoring and further validation.

### Power BI Model

The reporting views are independent and do not automatically share filters across visuals.

### SQL Audit Metrics

Full-load data-quality counts appear repeatedly in the daily reporting view and must not be summed.

## GitHub Publishing Checklist

Before uploading the project to a public repository:

- [ ] Confirm permission to publish the synthetic dataset and project requirements document.
- [ ] Remove any passwords, tokens, credentials and sensitive personal information.
- [ ] Check notebook outputs for local or confidential information.
- [ ] Review rejected and flagged records before publication.
- [ ] Exclude temporary files, cache folders and virtual environments.
- [ ] Check the Power BI file size and any embedded data.
- [ ] Confirm filenames and folder paths match the repository.
- [ ] Verify the notebook, SQL scripts and Power BI file open correctly.
- [ ] Optionally include screenshots of the four Power BI dashboards.

## Project Status

The core Python analysis, SQL reporting workflow and four-page Power BI dashboard have been completed.

The project demonstrates an end-to-end analytics workflow, including data preparation, validation, statistical analysis, SQL reporting, data visualisation and business interpretation.

Final repository publishing checks and any remaining presentation refinements are separate from the completed analytical implementation.
