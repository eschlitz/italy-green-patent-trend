# 01 - Applications by year, category and IPC class
source("R/functions.R")

applications_by_year <- load_applications() |>
  count(category, ipc_class, year)

write.csv(applications_by_year, file.path(output_dir, "applications_by_year.csv"), row.names = FALSE)
print(applications_by_year, n = 20)

# Growth from start_year to end_year (%). When a class has no applications in
# end_year, fallback_year is used and shown in brackets.
growth <- applications_by_year |>
  filter(year %in% c(start_year, fallback_year, end_year)) |>
  complete(ipc_class, category = c("Patent", "Utility model"),
           year = c(start_year, fallback_year, end_year), fill = list(n = 0)) |>
  summarise(
    first        = n[year == start_year],
    use_fallback = n[year == end_year] == 0 & n[year == fallback_year] > 0,
    last         = if (use_fallback) n[year == fallback_year] else n[year == end_year],
    .by = c(ipc_class, category)
  ) |>
  mutate(growth = if_else(
    first == 0, NA_character_,
    paste0(round(100 * (last - first) / first, 1),
           if_else(use_fallback, paste0(" (", fallback_year, ")"), ""))
  )) |>
  select(ipc_class, category, growth) |>
  pivot_wider(names_from = category, values_from = growth) |>
  arrange(ipc_class)

cat("\nGrowth ", start_year, "-", end_year, " (%)\n", sep = "")
print(growth, n = Inf)
