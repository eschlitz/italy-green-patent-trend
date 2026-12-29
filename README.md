# Italian Green Patent Trends

Is Italy filing more green patents than ten years ago? In which fields? And do a handful of
applicants account for most of them? This project looks for answers in the public database of the
Italian Patent and Trademark Office (UIBM), using R.

It covers only the main technology classes linked to green innovation, not all Italian patents. It
follows two kinds of protection, *patents* and *utility models*, from 2015 onwards. Results are
broken down by class of the International Patent Classification (IPC), such as `B65F` for refuse
collection or `G01R` for measuring electric variables.

## Questions

1. How has the number of applications changed in each green class since 2015?
2. What share of the applications comes from the main applicants?

## Contents

| Path | What it does |
|---|---|
| `R/functions.R` | Settings and data import |
| `R/01_applications_by_year.R` | Counts applications by year and writes `output/applications_by_year.csv`; prints the growth rate for 2015-2024 |
| `R/02_applicant_concentration.R` | Writes `output/top3_applicants_by_class.csv`; prints the joint share of the top 10, top 20 and top 10% of applicants |
| `data/raw/` | Original files, one for each of the main green IPC classes |
| `data/DATA_SOURCES.txt` | Source, file names and variables |

## Method

- Applications that were annulled, archived, lapsed, rejected or seized are left out.
- The year is the year of filing. The IPC class comes from the name of each file.
- Shares are calculated on applications filed since 2015. Patents and utility models are counted together.
- `top3_applicants_by_class.csv` reports the rank and share of each applicant, not the name.
- If a class has no applications in 2024, the growth rate uses 2023 and says so in brackets.

## Usage

Install the packages, then run the two scripts from the repository root (R 4.1 or later):

```r
install.packages(c("dplyr", "purrr", "readr", "stringr", "tidyr"))
source("R/01_applications_by_year.R")
source("R/02_applicant_concentration.R")
```

Years and excluded statuses can be changed at the top of `R/functions.R`. To add a class, place its
file in `data/raw/`.

## Source

Italian Patent and Trademark Office (UIBM), Ministry of Enterprises and Made in Italy.
See `data/DATA_SOURCES.txt`.
