## build_zipben.R
##
## Build data/oasdi_zip05_combined_new.csv from the SSA
## release "OASDI Beneficiaries by State and ZIP Code,
## 2005" (one Excel workbook, one sheet per state).
##
## zip_ben = retired_benefits / retired_number
##
## i.e. the average monthly benefit of retired-worker
## beneficiaries living in the ZIP code in Dec 2005, in
## thousands of dollars.
##
## Source:
## https://www.ssa.gov/policy/docs/statcomps/oasdi_zip/2005/
##
## www.ssa.gov refuses scripted downloads (HTTP 403), so
## by default we fetch the Wayback Machine's copy. A copy
## downloaded by hand in a browser works too: put it at
## data/oasdi_zip05.xlsx.
##
## Usage (from the repo root):
##   Rscript R/build_zipben.R

library(readxl)
library(data.table)

XLSX <- "data/oasdi_zip05.xlsx"
OUT  <- "data/oasdi_zip05_combined_new.csv"
SSA  <- paste0("https://www.ssa.gov/policy/docs/statcomps/",
               "oasdi_zip/2005/oasdi_zip05.xlsx")
WAYBACK <- paste0("https://web.archive.org/web/",
                  "20261024082328id_/", SSA)

if (!file.exists(XLSX)) {
    tmp <- tempfile(fileext = ".xlsx")
    download.file(WAYBACK, tmp, mode = "wb")
    ## The Wayback Machine sometimes serves the file
    ## gzip-compressed; unwrap it if so.
    con <- gzfile(tmp, "rb")
    bytes <- readBin(con, "raw", 1e8)
    close(con)
    writeBin(bytes, XLSX)
}

## Each sheet: three title rows, then the table, then
## footnotes starting with "SOURCE:". The 13 columns are:
cols <- c("place", "zip", "place_of_total",
          "total_number", "retired_number",
          "disabled_number", "widow_number",
          "spouse_number", "children_number",
          "total_benefits", "retired_benefits",
          "widow_benefits", "age65_benefits")
## Counts are people; benefits are thousands of dollars
## per month (December 2005).

read_sheet <- function(sheet) {
    dt <- as.data.table(
        read_excel(XLSX, sheet = sheet, skip = 3,
                   .name_repair = "minimal"))
    setnames(dt, cols)
    dt[seq_len(which(grepl("SOURCE", dt$place))[1] - 1)]
}

sheets <- excel_sheets(XLSX)
dt <- rbindlist(setNames(lapply(sheets, read_sheet),
                         sheets),
                idcol = TRUE)

## Rows with a ZIP are ZIP codes; the others are state
## and field-office totals, kept for checking.
dt[!is.na(zip) & retired_number > 0,
   zip_ben := retired_benefits / retired_number]

fwrite(dt, OUT)
cat("Wrote", OUT, ":", dt[!is.na(zip_ben), .N],
    "ZIP codes with zip_ben\n")
