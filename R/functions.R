# Settings, data import and shared functions

suppressPackageStartupMessages({
  library(dplyr)
  library(purrr)
  library(readr)
  library(stringr)
  library(tidyr)
})

# ---- Settings to change ------------------------------------------------------
data_dir      <- "data/raw"
output_dir    <- "output"
start_year    <- 2015   # first filing year analysed
end_year      <- 2024   # last filing year used for the growth rate
fallback_year <- 2023   # used when a class has no applications in end_year

# Application statuses left out of the analysis (official Italian labels)
excluded_statuses <- c(
  "Annullata da sentenza",  # annulled by a court
  "Archiviata",             # archived
  "Decaduta",               # lapsed
  "Rifiutata",              # rejected
  "Sequestrata"             # seized
)

# ---- Import ------------------------------------------------------------------

# Read all files with one prefix; the rest of the file name is the IPC class.
# Every column is read as text, so files with different formats can be combined.
read_applications <- function(prefix, category) {
  files <- list.files(data_dir, pattern = paste0("^", prefix, "_.*\\.csv$"), full.names = TRUE)
  if (length(files) == 0) stop("No ", prefix, "_*.csv files in ", data_dir, call. = FALSE)

  map(files, \(file) {
    read_delim(file, delim = "|", quote = "\"", trim_ws = TRUE,
               col_types = cols(.default = col_character()), progress = FALSE) |>
      transmute(
        category  = category,
        ipc_class = basename(file) |>
          str_remove(paste0("^", prefix, "_")) |>
          str_remove("\\.csv$") |>
          str_remove_all("[^A-Za-z0-9]") |>
          toupper(),
        year      = as.integer(str_sub(`DATA DEPOSITO`, -4)),
        status    = `STATO DOMANDA`,
        applicant = `RICHIEDENTE/TITOLARE`
      )
  }) |>
    list_rbind()
}

# Valid applications filed from start_year onwards
load_applications <- function() {
  bind_rows(
    read_applications("brevetti", "Patent"),
    read_applications("modelli", "Utility model")
  ) |>
    filter(!status %in% excluded_statuses, year >= start_year)
}
