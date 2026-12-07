# zipben: Social Security benefits by ZIP code, 2005

`zipben` is a neighborhood measure of lifetime
earnings: the average monthly Social Security benefit
of retired workers living in each US ZIP code in
December 2005. It is meant for linking to mortality
records such as the
[BUNMD](https://censoc.berkeley.edu/), which give a ZIP
code of residence at death.

    zip_ben = retired_benefits / retired_number

in thousands of dollars per month. The median ZIP code
is about 1.0 ($1,000 a month).

## Files

| File | What it is |
|---|---|
| `data/oasdi_zip05_combined_new.csv` | The data. One row per ZIP code (37,479 with `zip_ben`), plus state and field-office total rows |
| `data/oasdi_zip05.xlsx` | Original SSA workbook, one sheet per state |
| `R/build_zipben.R` | Builds the CSV from the workbook |
| `vignettes/zipben_bunmd.md` | Example: link to BUNMD and estimate the longevity gradient |
| `data/bunmd_vignette_sample.csv` | 1,000 BUNMD deaths used by the vignette (no names or SSNs) |
| `data-raw/make_bunmd_sample.R` | Draws that sample from the full BUNMD |

To use the data:

```r
library(data.table)
z <- fread("data/oasdi_zip05_combined_new.csv",
           colClasses = list(character = "zip"))
z <- z[!is.na(zip_ben), .(zip, zip_ben)]
```

Read `zip` as character so leading zeros survive. In the
BUNMD, the first five characters of `zip_residence` are
the ZIP code.

## Source

Social Security Administration, *OASDI Beneficiaries by
State and ZIP Code, 2005*:
<https://www.ssa.gov/policy/docs/statcomps/oasdi_zip/2005/>

The workbook is
<https://www.ssa.gov/policy/docs/statcomps/oasdi_zip/2005/oasdi_zip05.xlsx>.
ssa.gov refuses scripted downloads, so
`R/build_zipben.R` fetches the
[Wayback Machine copy](https://web.archive.org/web/20261024082328/https://www.ssa.gov/policy/docs/statcomps/oasdi_zip/2005/oasdi_zip05.xlsx)
if `data/oasdi_zip05.xlsx` is missing. Built from either
copy, the CSV is byte-identical to the one here.

SSA data are a US government work in the public domain.
The BUNMD sample is from the CenSoc BUNMD v2
(Breen and Goldstein, Harvard Dataverse,
<https://doi.org/10.7910/DVN/TTWNK8>); the full file
should be downloaded from there.

## Example

From the vignette, born 1910-1919, cohort and sex fixed
effects, age at death on `zip_ben`:

* 1,000-person sample: 4.0 years per $1,000 (SE 1.5)
* full BUNMD, 6.7 million people: 2.8 years (SE 0.02)

## Also used in

Goldstein and Stecklov (2026), PNAS 123(45), e2614209123,
<https://doi.org/10.1073/pnas.2614209123>. Its
replication package
(<https://doi.org/10.5281/zenodo.21285258>) includes the
same CSV.
