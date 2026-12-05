# Cyclistic Bike-Share Analysis | 2025

An end-to-end data analytics case study examining differences
in riding behavior between casual riders and annual members
to develop data-driven marketing recommendations.

**Tools:** PostgreSQL | SQL | DBeaver | Tableau Public

**Dataset:** 5.55 million original ride records

**Reporting period:** January–December 2025

[View Interactive Tableau Dashboard](https://public.tableau.com/app/profile/natallia.vidmant/viz/CyclisticBikeShareAnalysis2025_17946923950400/Dashboard1)

![Cyclistic Bike-Share Dashboard](Images/cyclistic_dashboard.png)

---

## 1. Executive Summary

This project analyzes historical bike-share trip data to
identify behavioral differences between casual riders and
annual members and recommend strategies to increase annual
membership conversions.

After cleaning and validating approximately 5.55 million
trip records, I analyzed 5.4 million rides using PostgreSQL
and visualized the findings in Tableau.

The analysis revealed that:

- Casual riders take longer trips than annual members.
- Casual riding activity is more concentrated on weekends.
- Casual rides are disproportionately represented at
  stations near popular lakefront attractions.
- Casual rides are approximately 3.7 times as likely to
  start and end at the same station, among trips with
  complete station information.

These patterns are consistent with recreational riding
behavior and suggest an opportunity to test targeted
membership promotions for repeat casual customers.

---

## 2. Business Problem

Cyclistic is a fictional bike-share company featured in
the Google Data Analytics Professional Certificate case
study.

The company's marketing team aims to increase annual
memberships by converting casual riders into long-term
subscribers.

### Business Objective

Identify differences in riding behavior between casual
riders and annual members to support the development of
targeted marketing strategies.

### Key Analytical Questions

1. How do average and median ride durations differ
   between casual riders and annual members?
2. How do weekday and weekend riding patterns differ
   between the two groups?
3. Which starting stations are disproportionately
   popular among casual riders?
4. How frequently do riders start and end their trips
   at the same station?

---

## 3. Dataset Overview

The analysis uses 12 months of publicly available
historical trip data from Divvy, Chicago's bike-sharing
system, covering January through December 2025.

**Data source:**
[Divvy Trip Data](https://divvy-tripdata.s3.amazonaws.com/index.html)

The dataset consisted of 12 monthly CSV files.

Each record represents an individual bike trip and
contains information such as:

- Unique ride ID
- Bike type
- Ride start and end timestamps
- Start and end station names and IDs
- Geographic coordinates
- Membership classification

### Tools and Technologies

| Tool | Purpose |
|---|---|
| PostgreSQL | Data storage, cleaning and analysis |
| SQL | Data transformation, validation and aggregation |
| DBeaver | Database management and query execution |
| Tableau Public | Data visualization and dashboard development |
| GitHub | Project documentation and portfolio publication |

---

## 4. Data Preparation, Cleaning and Validation

### Data Preparation

I downloaded the 12 monthly CSV files and imported them
individually into a PostgreSQL table named
`rides_2025_all`.

This consolidated the entire year's trip records into
a single dataset for analysis.

### Data Quality Assessment

I performed data quality checks to identify:

- Duplicate ride IDs
- Missing station information
- Invalid or unusually short ride durations
- Unusually long ride durations

No duplicate ride IDs were identified.

### Missing Values

Missing station names were standardized using
`NULLIF()` and `TRIM()` to ensure that empty strings
and whitespace-only values were treated as NULL.

Records with missing station information were retained
for analyses that did not require station data.

For station-specific analyses, records were filtered
based on the availability of the required station names.

This approach preserved usable data rather than
unnecessarily excluding entire trip records.

#### Missing Starting Station Names by Membership

To assess data completeness across membership groups,
I calculated the percentage of rides with missing
starting station names in the cleaned dataset.

| Membership | Total Rides | Missing Starting Stations | Percentage |
|---|---:|---:|---:|
| Casual | 1,915,769 | 378,955 | 19.78% |
| Member | 3,484,186 | 716,363 | 20.56% |

The missing-data rates were similar across both membership
groups, with a difference of only 0.78 percentage points.

However, similar missing-data rates do not guarantee
the absence of selection bias. Station-based findings
should therefore be interpreted with this limitation in mind.

### Ride Duration Filtering

To reduce the influence of potentially invalid or
extreme ride durations, I retained trips that met the
following criteria:

- Ride duration of at least one minute
- Ride duration of less than 24 hours

These thresholds were selected to reduce the influence
of potentially anomalous records on the analysis.

### Sensitivity Analysis

To evaluate the impact of ride duration filtering, I compared
the mean and median ride durations before and after applying
the duration thresholds.

| Metric | Before Filtering | After Filtering |
|---|---:|---:|
| Casual - Mean | 22.59 min | 19.91 min |
| Casual - Median | 11.41 min | 11.89 min |
| Member - Mean | 12.33 min | 12.18 min |
| Member - Median | 8.58 min | 8.74 min |

The average ride duration decreased by approximately 11.86%
for casual riders and 1.22% for annual members.

Despite these changes, casual riders continued to have longer
mean and median ride durations than annual members.
This indicates that the main analytical finding was not
solely driven by extreme ride durations.

### Derived Fields

Ride duration in minutes was calculated using:

    EXTRACT(EPOCH FROM (ended_at - started_at)) / 60

Rides were classified as weekday or weekend trips using:

    CASE
        WHEN EXTRACT(ISODOW FROM started_at) IN (6, 7)
            THEN 'Weekend'
        ELSE 'Weekday'
    END AS day_type

### Creation of the Clean Dataset

I created a PostgreSQL view named `rides_2025_clean`
to apply cleaning rules and provide derived fields
while preserving the original dataset.

Using a view allowed the cleaning logic to be reused
consistently without permanently modifying the source
records.

### Data Validation

I independently counted the records in the original table that satisfied both the reporting period and ride duration filtering criteria and compared the result with the record count in the clean view.

Both queries returned 5,399,955 records, confirming
that the clean view contained the expected number
of trips.

| Metric | Record Count |
|---|---:|
| Original dataset | 5,552,994 |
| Excluded records | 153,039 |
| Cleaned dataset | 5,399,955 |
| Percentage retained | 97.24% |

---

## 5. Data Analysis and Key Findings

### 5.1 Ride Duration Analysis

Both mean and median ride durations were calculated
because the mean is sensitive to extreme values,
whereas the median provides a more resistant measure
of a typical ride duration.

| Metric | Casual Riders | Annual Members |
|---|---:|---:|
| Average ride duration | 19.91 min | 12.18 min |
| Median ride duration | 11.89 min | 8.74 min |

**Key findings:**

- Casual rides were approximately 63.5% longer on
  average than member rides.
- Casual riders also recorded higher median ride
  durations.
- The mean exceeded the median in both groups,
  suggesting right-skewed ride duration distributions.
- The larger difference between the mean and median
  among casual riders suggests that longer trips may
  have a stronger influence on their average duration.

**Business interpretation:**

These findings are consistent with the hypothesis
that casual riders may use Cyclistic more frequently
for recreational purposes, while annual members may
rely more on the service for routine transportation.

### 5.2 Weekday vs. Weekend Riding Patterns

Because annual members accounted for substantially
more rides overall, percentages were calculated within
each membership group to allow meaningful comparisons.

| Day Type | Casual Riders | Annual Members |
|---|---:|---:|
| Weekday | 62.81% | 76.63% |
| Weekend | 37.19% | 23.37% |

Weekend rides accounted for a substantially higher
proportion of casual trips than member trips, with
a difference of 13.82 percentage points.

Because weekdays outnumber weekend days, average
daily ride volumes were also examined.

| Day Type | Casual Rides per Day | Member Rides per Day |
|---|---:|---:|
| Weekday | 4,610 | 10,229 |
| Weekend | 6,851 | 7,831 |

Casual riders recorded approximately 48.6% more rides
per day on weekends than on weekdays, while annual
members recorded approximately 23.4% fewer.

**Business interpretation:**

The stronger concentration of casual riding activity
on weekends provides additional evidence consistent
with recreational usage patterns.

### 5.3 Starting Station Preferences

To identify stations disproportionately popular among
casual riders, I calculated each station's share of
starting rides within each membership group.

I then calculated the difference between the casual
and member percentages and ranked stations by this
difference.

Only records with available starting station names
were included in this analysis.

| Starting Station | Casual Minus Member Share |
|---|---:|
| DuSable Lake Shore Dr & Monroe St | +1.7030 pp |
| Navy Pier | +1.4785 pp |
| Streeter Dr & Grand Ave | +1.2882 pp |
| Michigan Ave & Oak St | +0.9831 pp |
| Shedd Aquarium | +0.9456 pp |

*pp = percentage points*

**Business interpretation:**

Several stations disproportionately popular among
casual riders are located near Chicago's lakefront
and popular attractions.

This geographic pattern is consistent with
recreational and sightseeing activity, although
individual trip purposes and rider residency cannot
be established from the available data.

### 5.4 Same-Station Ride Analysis

I examined the percentage of rides that started
and ended at the same station.

Only trips with both starting and ending station
names available were included.

| Metric | Casual Riders | Annual Members |
|---|---:|---:|
| Eligible rides | 1,310,049 | 2,351,450 |
| Same-station rides | 106,713 | 51,825 |
| Same-station ride share | 8.15% | 2.20% |

Casual rides were approximately 3.7 times as likely
to start and end at the same station as member rides.

**Business interpretation:**

A higher proportion of same-station trips provides
additional evidence consistent with recreational
riding rather than exclusively point-to-point
transportation.

### Overall Analytical Conclusion

The four analyses reveal complementary behavioral
patterns:

- Longer ride durations
- Greater relative weekend activity
- Higher representation at lakefront stations
- More frequent same-station trips

Together, these findings support the hypothesis
that casual riders may use Cyclistic more frequently
for recreational purposes than annual members.

---

## 6. Tableau Dashboard

An interactive Tableau dashboard was developed to
communicate the key analytical findings.

The dashboard includes four visualizations:

- Weekday vs. weekend riding patterns
- Average and median ride durations
- Starting station preferences
- Same-station ride percentages

[Explore the Interactive Tableau Dashboard](https://public.tableau.com/app/profile/natallia.vidmant/viz/CyclisticBikeShareAnalysis2025_17946923950400/Dashboard1)

---

## 7. Business Recommendations

### 7.1 Test Targeted Introductory Membership Discounts

Cyclistic should consider testing discounted
introductory annual memberships targeted at eligible
casual customers who demonstrate recurring usage
patterns.

Rather than targeting all casual riders, the campaign
should prioritize customers who are more likely to
benefit from long-term membership.

Identifying these customers would require additional
customer-level data.

### 7.2 Leverage Weekend Activity

Given the stronger relative weekend activity among
casual riders, Cyclistic could test promotional
campaigns delivered around weekends and at locations
with high relative casual riding activity.

Campaign messaging could emphasize the value of
annual membership for frequent recreational riding.

### 7.3 Evaluate Campaign Effectiveness

A randomized controlled experiment should be used
to evaluate the effectiveness of membership
promotions.

Eligible customers could be assigned to:

- Treatment group: receives a membership promotion
- Control group: does not receive the promotion

Recommended performance metrics include:

- Membership conversion rate
- Incremental membership conversions
- Customer acquisition cost
- Incremental revenue
- Incremental profit
- Membership retention rate

The objective should be to increase annual
memberships while generating financially worthwhile
results.

### 7.4 Explore Alternative Membership Options

As a longer-term opportunity, Cyclistic could
evaluate demand for a weekend-focused membership
option.

Additional research would be required to assess
customer demand, pricing, profitability and the
potential risk of existing annual members switching
to a lower-priced membership.

---

## 8. Limitations and Future Analysis

### Limitations

- The dataset contains trip records rather than
  identifiable customer-level histories.
- Individual riding frequency and membership
  conversion potential cannot be directly measured.
- Rider residency and trip purpose are unknown.
- Missing station information reduces the number
  of records available for station-based analyses
  and may introduce selection bias.
- Starting and ending stations do not establish
  the actual routes traveled.
- Pricing, revenue and operating cost information
  are unavailable.
- Observed behavioral differences do not establish
  causation.
- Ride duration thresholds may exclude some
  legitimate trips, although sensitivity analysis
  showed that the main findings regarding ride
  duration remained consistent after filtering.

### Future Analysis

With additional data, Cyclistic could investigate:

- Customer-level riding frequency and segmentation
- Membership conversion and retention patterns
- Seasonal and weather-related riding behavior
- Customer price sensitivity
- Promotional campaign profitability
- Demand for alternative membership plans

---

## 9. Repository Structure

The repository includes SQL scripts for data
preparation, cleaning, validation, and analysis,
along with supporting dashboard materials.

```
cyclistic-bike-share-analysis/
├── README.md
├── Images/
│   └── cyclistic_dashboard.png
└── sql/
    ├── 01_data_preparation.sql
    ├── 02_data_cleaning.sql
    ├── 03_data_validation.sql
    └── 04_data_analysis.sql
```

The original CSV files are available through the
public Divvy data source linked above.

---

## 10. Project Background

This project was completed as part of the Google
Data Analytics Professional Certificate capstone.

It demonstrates practical skills in:

- Business problem definition
- Relational database management
- SQL-based data cleaning and transformation
- Data quality assessment and reconciliation
- Statistical and comparative analysis
- Data visualization
- Business recommendations
- Analytical communication
