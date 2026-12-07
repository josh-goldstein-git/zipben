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
| `data/bunmd_vignette_sample.csv` | 20,000 BUNMD deaths used by the vignette (no names or SSNs) |
| `data-raw/make_bunmd_sample.R` | Draws that sample from the full BUNMD |

To use the data:

```r
library(data.table)
z <- fread("data/oasdi_zip05_combined_new.csv",
           colClasses = list(character = "zip"))
z <- z[!is.na(zip_ben),
       .(state = .id, zip, retired_number,
         retired_benefits, zip_ben)]
head(z)
```

```
     state    zip retired_number retired_benefits   zip_ben
    <char> <char>          <int>            <int>     <num>
1: Alabama  35013             25               27 1.0800000
2: Alabama  35016           2035             1761 0.8653563
3: Alabama  35031            900              806 0.8955556
4: Alabama  35049            385              367 0.9532468
5: Alabama  35079            700              691 0.9871429
6: Alabama  35097            180              177 0.9833333
```

`retired_benefits` is in thousands of dollars per month.
Read `zip` as character so leading zeros survive. In
the BUNMD, the first five characters of `zip_residence`
are the ZIP code. Some ZIP codes have few retirees (35013
has 25), so `zip_ben` is noisy there; `retired_number`
can be used as a weight or a filter.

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

## Example: longevity

![Mean age at death by ZIP-code benefit](vignettes/figures/figure-1.png)

20,000 BUNMD deaths (born 1910-1919, died 1988-2005),
grouped into twentieths of `zip_ben`. Age at death is
adjusted for birth cohort; bars are 95% confidence
intervals. Code is in the
[vignette](vignettes/zipben_bunmd.md).

Regression of age at death on `zip_ben` with cohort and
sex fixed effects:

* 20,000-person sample: 3.0 years per $1,000 of monthly
  benefit (SE 0.3)
* full BUNMD, 6.7 million people: 2.8 years (SE 0.02)

Because deaths are observed only in 1988-2005, these
understate differences in life expectancy.

## Also used in

Goldstein and Stecklov (2026), PNAS 123(45), e2614209123,
<https://doi.org/10.1073/pnas.2614209123>. Its
replication package
(<https://doi.org/10.5281/zenodo.21285258>) includes the
same CSV.
