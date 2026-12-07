## make_bunmd_sample.R
##
## Draw the 20,000-person BUNMD sample used in the
## vignette. Needs the full BUNMD (bunmd_v2.csv) from
## the CenSoc Dataverse:
## https://doi.org/10.7910/DVN/TTWNK8
##
## Sample: complete-count cases (non-missing ccweight,
## i.e. deaths 1988-2005), born 1910-1919, with a ZIP
## code of residence that matches the 2005 SSA file.
## Names and SSNs are dropped.
##
## Usage (from the repo root):
##   Rscript data-raw/make_bunmd_sample.R path/to/bunmd_v2.csv

library(data.table)

args  <- commandArgs(trailingOnly = TRUE)
BUNMD <- if (length(args)) args[1] else
    "~/Data/bunmd/bunmd_v2/bunmd_v2.csv"

b <- fread(BUNMD,
           select = c("zip_residence", "byear", "bmonth",
                      "dyear", "dmonth", "death_age",
                      "sex", "ccweight"),
           colClasses = list(character = "zip_residence"))
b <- b[!is.na(ccweight) & byear %between% c(1910, 1919)]
b[, zip5 := substr(zip_residence, 1, 5)]

z <- fread("data/oasdi_zip05_combined_new.csv",
           colClasses = list(character = "zip"))
b <- b[zip5 %in% z[!is.na(zip_ben), zip]]

set.seed(2026)
s <- b[sample(.N, 20000)]
s <- s[order(byear, bmonth),
       .(byear, bmonth, dyear, dmonth, death_age, sex,
         zip5, ccweight)]
fwrite(s, "data/bunmd_vignette_sample.csv")
