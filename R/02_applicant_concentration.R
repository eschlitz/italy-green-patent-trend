# 02 - How concentrated are applications among the main applicants?
source("R/functions.R")

applicants <- load_applications() |>
  filter(!is.na(applicant)) |>
  count(ipc_class, applicant)

# ---- Share of each of the top three applicants, by IPC class -----------------
top3 <- applicants |>
  mutate(percent = round(100 * n / sum(n), 2), .by = ipc_class) |>
  arrange(ipc_class, desc(n)) |>
  mutate(rank = row_number(), .by = ipc_class) |>
  filter(rank <= 3) |>
  select(ipc_class, rank, percent)

write.csv(top3, file.path(output_dir, "top3_applicants_by_class.csv"), row.names = FALSE)
print(top3, n = Inf)

# ---- Joint share of the top 10, top 20 and top 10% of applicants -------------
share_of_top <- function(n, size) round(100 * sum(head(sort(n, decreasing = TRUE), size)) / sum(n), 2)

concentration <- bind_rows(
  applicants |> summarise(n = sum(n), .by = applicant) |> mutate(ipc_class = "ALL"),
  applicants
) |>
  summarise(
    applicants         = n(),
    top10_percent      = share_of_top(n, 10),
    top20_percent      = share_of_top(n, 20),
    top_decile_percent = share_of_top(n, max(1, floor(0.10 * length(n)))),  # at least one applicant
    .by = ipc_class
  )

cat("\nShare of applications filed by the main applicants (%)\n")
print(concentration, n = Inf)
