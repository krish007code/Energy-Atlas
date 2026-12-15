# Energy Atlas

Energy Atlas is an analytical project about energy use and greenhouse gas emissions in Seattle buildings. I built it after finishing my third semester and taking a Data Analytics course. I wanted to see whether I could take a public dataset from collection and cleaning through to something an assessor or an outreach coordinator could actually use.

I worked with Seattle's 2023 and 2024 benchmarking records. The project has two practical outputs. A Tableau dashboard helps an assessor review 15 priority properties. An Excel workbook helps an outreach coordinator plan how many multifamily properties the team can contact with its available staff hours.

## What I built

| Deliverable | What it helps someone do |
| --- | --- |
| [Q1 Tableau dashboard](deliverables/q1-audit-priorities.twbx) | Review the top 15 properties for an energy assessment and compare a property's energy use and emissions with its own history and its peers. The packaged workbook includes the data extracts. |
| [Q2 Excel outreach planner](deliverables/q2-multifamily-outreach-planner.xlsx) | Enter staff capacity, minutes per task, and planned contacts or follow-ups for each neighborhood and building-type cohort. The workbook shows whether the plan fits and how many qualifying properties are outside it. |
| [Exploratory analysis notebook](notebooks/Seattle_EDA.ipynb) | Follow the data-quality checks, descriptive statistics, distributions, visualizations, and decisions about missing values. |
| [Hypothesis testing notebook](notebooks/Hypothesis_tests.ipynb) | Read three statistical tests on matched properties, their results, and what those results mean for the analysis. |

![Q1 Tableau dashboard showing 15 priority properties, peer comparisons, and a Seattle neighborhood map](deliverables/q1-audit-priorities.png)

## How I built it

1. I pulled Seattle’s 2023 and 2024 records with Python and checked the API and database row counts against each other. The data has **one record per property per year**, so I could compare the same buildings over time. I saved dated snapshots and used DuckDB so dbt and Jupyter could work from the same local database.
2. I used dbt staging to cast numbers, clean labels, and prepare the published peer benchmarks. I checked for **duplicate property-year records** and reconciled the staged row counts with the raw data. Unusual values such as zero reported floors stayed visible as warnings.
3. Before finalizing the questions, I used pandas and NumPy to explore missing values, central tendency, spread, and skew. Charts in Matplotlib and seaborn helped me investigate unusual readings. I **tried selected estimates in a separate analysis copy** and kept the main analysis traceable to observed readings.
4. I used dbt to pair annual readings and calculate peer gaps. I then built **a property ranking for assessors and a cohort summary for outreach coordinators**. The first helps someone decide which buildings to assess. The second shows where qualifying multifamily buildings are concentrated.
5. I tested **whether energy use and emissions intensity moved together** with Pearson’s chi-square test. I used a paired Wilcoxon signed-rank test to assess changes in emissions intensity and a Mann–Whitney U test to compare EUI changes in older and newer multifamily properties.
6. I built **a Tableau dashboard for reviewing priority properties** and **an Excel workbook for planning outreach**. An assessor can compare a building with its peers and prior year. A coordinator can change the number of contacts and available staff hours and see whether the plan fits.

## How the data flows

```mermaid
flowchart TD
    A["Seattle property benchmarking API"] --> B["Python ingestion and saved snapshots"]
    B --> C["DuckDB raw building records"]
    C --> D["dbt staging and data tests"]
    S["Published peer benchmarks and category crosswalks"] --> D
    D --> E["Jupyter EDA and hypothesis tests"]
    D --> F["dbt intermediates for peer gaps and annual changes"]
    F --> G["Q1 property assessment mart"]
    F --> H["Q2 multifamily outreach cohort mart"]
    G --> I["Tableau dashboard"]
    H --> J["Excel outreach staffing planner"]
```

## Decisions and findings

**Q1. Which 15 properties should Seattle assess first?** I turned four signals into percentile scores so they could be compared on the same scale. The signals were the gap from published peer energy use intensity (EUI), a year-over-year increase in weather-normalized EUI, and greenhouse gas (GHG) intensity gaps by building type and floor-area band. I averaged the two GHG signals before combining them with the energy signals so GHG intensity had one combined contribution to the base score. Absolute peer gaps can surface unusually high or low readings. An assessor can review the direction and underlying values in Tableau.

**Q2. Which multifamily building-type and neighborhood cohorts should Seattle prioritize for retrofit-assessment outreach because their buildings have above-peer GHG intensity despite below-peer EUI?** I compared each building with its type's observed GHG intensity median and Seattle's published weather-normalized EUI median. The mart ranks cohorts by qualifying count and uses the median property score to break ties. Magnolia/Queen Anne low-rise ranked first, with **17 of 161 comparable properties (10.6%)** qualifying. Across the mart, **183 properties in 39 cohorts** met both conditions.

**What changed year over year?** Of the buildings whose weather-normalized EUI fell, **73.6%** also reported lower GHG intensity. The remaining **26.4%** had flat or rising GHG intensity, which gives outreach staff a reason to track both measures. The other two tests found insufficient evidence of an overall GHG-intensity decline or slower EUI improvement among older multifamily buildings. The comparisons cover two reporting years and can help prioritize follow-up. Identifying causes or selecting an upgrade would require additional building information.

## Data sources

| City of Seattle source | How I used it |
| --- | --- |
| [Building Energy Benchmarking Data, 2015–Present](https://data.seattle.gov/Built-Environment/Building-Energy-Benchmarking-Data-2015-Present/teqw-tu6e) | Python fetches selected property-level fields for 2023 and 2024. The analysis uses building IDs, categories, neighborhoods, floor area, and reported energy and emissions measures. |
| [Benchmarking Performance Ranges by Building Type](https://data.seattle.gov/Built-Environment/Benchmarking-Performance-Ranges-by-Building-Type-2/sfav-5thy/about_data) | The checked-in [dbt seeds](seeds/) include the 2023 and 2024 peer tables and the category mappings used to match properties with published medians. |

Seattle lists both datasets as **public domain**. The API can be revised, so a later rebuild may differ from the snapshots in the published workbooks.

## How to use the Excel outreach planner

I built the [Excel outreach planner](deliverables/q2-multifamily-outreach-planner.xlsx) for an outreach coordinator deciding how many buildings the team can contact in a week or month. I designed it keeping in mind that staff availability and call times can change from one period to the next. The goal was to increase productivity by making it quick to compare plans and see which work needs to move.

1. **Choose where to focus.** Open **Q2 Cohorts** to see the count and share of qualifying properties for each neighborhood and multifamily building type. For example, Magnolia/Queen Anne low-rise has 17 qualifying properties out of 161 with comparable readings.
2. **Set your capacity and time estimates.** In **Capacity Summary**, enter the staff hours available for the period in **C5**, minutes per initial contact in **C6**, and minutes per follow-up in **C7**. Replace the example values with estimates for your team.
3. **Enter the work you want to schedule.** In **Outreach Plan**, fill in **Initial contacts** and **Follow-ups** in columns **F** and **G** for the cohorts you’re targeting. An initial contact is the first call or email to a property’s owner or manager. A follow-up is a later task, such as sending a reminder, answering a question, or arranging an assessment. Excel flags invalid counts and initial contacts above the number of qualifying properties.
4. **Check what fits and adjust.** Read **Staff hours required**, **Staff hours remaining**, and **Capacity status** in **Capacity Summary**. A negative balance shows how many hours the plan exceeds capacity. The **Outside contact plan** column shows how many qualifying properties in each cohort are outside the initial-contact plan for this period.

The prefilled example schedules **12 initial contacts at 15 minutes each** and **6 follow-ups at 10 minutes each** for Magnolia/Queen Anne low-rise. That takes **4 staff hours** and leaves **5 qualifying properties** outside the initial-contact plan. If the team has only **3 hours**, it could keep all six follow-ups and reduce initial contacts to **8**. I included this example to show how a coordinator can make that trade-off in Excel and decide what to carry into the next period.

## Reproduce the project locally

https://github.com/user-attachments/assets/78252752-c706-4dd7-8a54-91bd89c63889

[Download the setup walkthrough (MP4)](deliverables/energy-atlas-setup.mp4)

To view the finished work, open the deliverable links above. To rebuild the analysis, install [uv](https://docs.astral.sh/uv/getting-started/installation/), clone the repository, and run the commands below from its root. The environment uses Python 3.12 and the checked-in lockfile. An internet connection is needed to install dependencies and fetch the Seattle records.

### 1. Install the environment and create the local database

```sh
uv sync --locked
uv run python -c "from pathlib import Path; import duckdb; path = Path('data/warehouse/database.duckdb'); path.parent.mkdir(parents=True, exist_ok=True); duckdb.connect(str(path)).close()"
```

The loader expects the database file to exist before it downloads records.

### 2. Configure dbt

Create `profiles.yml` beside `dbt_project.yml` with this content. The profile path points dbt at the same DuckDB file used by the Python loader and notebooks.

```yaml
energy_atlas:
  target: dev
  outputs:
    dev:
      type: duckdb
      path: data/warehouse/database.duckdb
      schema: main
      threads: 4
```

### 3. Load, build, and test

```sh
uv run dbt debug --profiles-dir .
uv run python scripts/ingest_seattle.py
uv run dbt build --profiles-dir .
```

The loader writes a dated raw snapshot. `dbt build` loads the seeds, builds staging views and intermediates, materializes the marts, and runs the tests. Local snapshots, the database, the profile, and dbt build output are Git-ignored. The checked snapshot returned **55 passing tests, three warnings, and zero errors**.

The warnings flagged **2 implausible construction years**, **18 records reporting zero occupiable floors**, and **169 records marked Not Compliant with no issue listed**. I kept these as warnings so the build can finish and the records remain visible for review. The counts reflect the snapshot used for this project.

### 4. Open the notebooks and dbt docs

```sh
uv run jupyter lab
```

Open the two notebooks under `notebooks/` and run them with the project's Python kernel.

```sh
uv run dbt docs generate --profiles-dir .
uv run dbt docs serve --profiles-dir .
```

Use the local documentation site to explore the model lineage, descriptions, and available test definitions. The generated site lives under `target/`.

## Decisions I made

**I revisited the exploratory analysis before settling on the business questions.**

I wanted the questions to come from what the data could actually tell me. I started by checking the quality of the full dataset. Then I revisited unusual readings, looked at distributions by year and building type, and used charts to see which patterns deserved a closer look. That changed what I chose to put in front of an assessor or an outreach coordinator.

**I kept columns with missing values when they still supported the analysis.**

A missing ENERGY STAR score still left a property with potentially useful energy or emissions readings. I checked where values were missing and used the records relevant to each comparison. I also tried selected estimates in a separate analysis copy. That let me explore what could be recovered while keeping the dashboard ranking traceable to reported measurements.

**I changed Q2 from building-size cutoffs to neighborhood outreach.**

The cutoff analysis could show how much reported emissions coverage changes as more buildings are included. The question I wanted to answer was who the outreach team could contact first. Grouping qualifying buildings by neighborhood and multifamily building type gave the team a clear audience and a count it could use to plan the work.

**I designed the dashboard and workbook around the decisions each person makes.**

An assessor can use Tableau to see why a property appears on the shortlist and compare its readings with its peers and prior year. An outreach coordinator can use Excel to enter the hours available and the number of calls, emails, or follow-ups the team plans to make. The workbook shows whether the plan fits. Both tools put the decision and the numbers behind it in the same place.

**I kept data-quality issues visible when they needed follow-up.**

I checked unusual records, such as buildings with zero reported floors, before deciding how to handle them. I kept warnings for issues worth investigating and treated duplicate property-year records as errors because they can distort comparisons. That helped me explain which figures readers can use and which records need a closer look.

**I used column operations for the analysis so the same code can handle more records.**

Pandas and NumPy filter readings, flag missing values, and summarize groups across whole columns. DuckDB handles joins and rankings in SQL. The notebook loops are for things like producing a chart or summary for each field. As more property records are added, those operations still run through the same code without a Python loop visiting each property.

**I used dbt’s staging, intermediate, and mart structure to keep business rules easy to trace.**

Staging standardizes names and types while keeping one row per property and reporting year. Intermediate models handle joins and reusable calculations, including pairing annual EUI readings in one place. The Q1 mart has one row per property. The Q2 mart has one row per neighborhood and building type. I used `ref()` to declare model dependencies and kept tests on keys, benchmark mappings, and other rules that can affect the results people see.
