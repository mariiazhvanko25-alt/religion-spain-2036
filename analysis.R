# 1. Встановіть dplyr, якщо ще не встановлено (розкоментуйте рядок нижче за потреби):
# install.packages("dplyr")

library(dplyr)

# Place the WVS Trend File (v4.1) in the project root directory before running:
d <- readRDS("Trends_VS_1981_2022_Rds_v4_1.rds")

# Перевірка розміру бази (рядки і стовпці)
names(d) <- toupper(names(d))                       # усі назви великими: S002VS, S020, F034 ...

es <- d |> filter(S003 == 724)                      # Іспанія
es |> count(S002VS, S020)                           # хвилі й роки

es |> count(S002VS, S020)
table(es$F034, useNA = "ifany")
table(es$F025, useNA = "ifany")
table(es$F028, useNA = "ifany")
summary(es$X002); summary(es$X003)
attributes(es$F028)$labels

attributes(es$F034)$labels
attributes(es$F025)$labels

library(dplyr)

es <- es |> mutate(
  across(c(F034, F025, F028, X002, X003, S020, S017), as.numeric),
  year = S020,
  believing        = case_when(F034 == 1 ~ 1, F034 %in% 2:3 ~ 0, TRUE ~ NA_real_),
  belonging        = case_when(F025 == 0 ~ 0, F025 > 0 ~ 1, TRUE ~ NA_real_),
  practice_monthly = case_when(F028 %in% 1:3 ~ 1, F028 %in% 4:8 ~ 0, TRUE ~ NA_real_),
  practice_weekly  = case_when(F028 %in% 1:2 ~ 1, F028 %in% 3:8 ~ 0, TRUE ~ NA_real_),
  birth  = ifelse(X002 > 1800, X002, year - X003),
  cohort = cut(birth, breaks = c(1800, 1929, 1944, 1959, 1974, 2000),
               labels = c("до 1929", "1930-44", "1945-59", "1960-74", "1975+"))
)

vars <- c("believing", "belonging", "practice_monthly", "practice_weekly")

# 1. Частка пропусків за хвилею (перевірка якості)
es |> group_by(year) |> summarise(across(all_of(vars), ~ mean(is.na(.x))))

# 2. Загальні показники за хвилею (зважені)
tot <- es |> group_by(year) |>
  summarise(across(all_of(vars), ~ weighted.mean(.x, S017, na.rm = TRUE)), n = n())
tot

# 3. За когортою й хвилею
res <- es |> filter(!is.na(cohort)) |> group_by(year, cohort) |>
  summarise(across(all_of(vars), ~ weighted.mean(.x, S017, na.rm = TRUE)),
            n = n(), .groups = "drop")
print(res, n = Inf)

table(es$year, es$F025, useNA = "ifany")
attributes(es$F025)$labels

library(dplyr)
set.seed(2036)

dat <- es |>
  filter(!is.na(birth), (year - birth) >= 18) |>
  mutate(age = year - birth, b = (birth - 1960)/10, a = (age - 45)/10)

outcomes <- c("believing", "belonging", "practice_monthly", "practice_weekly")

# для "приналежності" виключаємо 2000 (артефакт кодування)
get_data <- function(y) {
  df <- if (y == "belonging") filter(dat, year != 2000) else dat
  filter(df, !is.na(.data[[y]]))
}

fit_m <- function(df, y, model) {
  f <- if (model == "APC") paste(y, "~ b + a") else paste(y, "~ b")
  glm(as.formula(f), data = df, family = binomial)
}

pred_mean <- function(fit, target_year, ages = 18:90) {
  nd <- data.frame(age = ages, birth = target_year - ages)
  nd$b <- (nd$birth - 1960)/10
  nd$a <- (nd$age - 45)/10
  mean(predict(fit, nd, type = "response"))
}

# ПРОГНОЗ 2036 з діапазоном (бутстреп 5-95%)
forecast <- function(y, B = 300) {
  df <- get_data(y)
  bind_rows(lapply(c("APC", "COH"), function(m) {
    est <- pred_mean(fit_m(df, y, m), 2036)
    bs <- replicate(B, {
      s <- df[sample(nrow(df), replace = TRUE), ]
      pred_mean(fit_m(s, y, m), 2036)
    })
    data.frame(outcome = y, model = m, est = est,
               lo = unname(quantile(bs, .05)), hi = unname(quantile(bs, .95)))
  }))
}
fc <- bind_rows(lapply(outcomes, forecast))
fc

# BACK-CAST: прогноз минулої хвилі за даними до неї
backcast <- function(y, train_max, test_year) {
  df <- get_data(y)
  tr <- filter(df, year <= train_max)
  te <- filter(df, year == test_year)
  data.frame(outcome = y, test_year = test_year, observed = mean(te[[y]]),
             pred_APC = mean(predict(fit_m(tr, y, "APC"), te, type = "response")),
             pred_COH = mean(predict(fit_m(tr, y, "COH"), te, type = "response")))
}
bc <- bind_rows(c(lapply(outcomes, backcast, train_max = 2007, test_year = 2011),
                  lapply(outcomes, backcast, train_max = 2000, test_year = 2007)))
bc

library(ggplot2); library(tidyr); library(dplyr)
dir.create("results", showWarnings = FALSE)

three <- c("believing", "belonging", "practice_monthly")

# Рисунок 1: показники за когортами й хвилями
r_long <- res |>
  pivot_longer(all_of(three), names_to = "outcome", values_to = "value") |>
  filter(!(outcome == "belonging" & year == 2000))      # артефакт кодування
p1 <- ggplot(r_long, aes(year, value, colour = cohort, group = cohort)) +
  geom_line() + geom_point() + facet_wrap(~outcome) +
  scale_y_continuous(labels = scales::percent, limits = c(0, 1)) +
  labs(x = "Рік опитування", y = "Частка", colour = "Когорта",
       title = "Іспанія: віра, приналежність і практика за когортами")
ggsave("results/fig1_cohorts.png", p1, width = 11, height = 4.5, dpi = 200)

# Рисунок 2: спостереження + прогноз 2036 (діапазон двох сценаріїв)
t_long <- tot |>
  pivot_longer(all_of(three), names_to = "outcome", values_to = "value") |>
  filter(!(outcome == "belonging" & year == 2000))
f_plot <- fc |> filter(outcome %in% three)
p2 <- ggplot() +
  geom_line(data = t_long, aes(year, value), linewidth = 1) +
  geom_point(data = t_long, aes(year, value)) +
  geom_pointrange(data = f_plot, aes(x = 2036, y = est, ymin = lo, ymax = hi, colour = model),
                  position = position_dodge(width = 3)) +
  facet_wrap(~outcome) +
  scale_y_continuous(labels = scales::percent, limits = c(0, 1)) +
  labs(x = "Рік", y = "Частка", colour = "Сценарій",
       title = "Спостереження 1990-2011 і прогноз на 2036 (два сценарії)")
ggsave("results/fig2_forecast.png", p2, width = 11, height = 4.5, dpi = 200)

# Таблиці
write.csv(res, "results/table_cohort_by_wave.csv", row.names = FALSE)
write.csv(tot, "results/table_totals_by_wave.csv", row.names = FALSE)
write.csv(fc,  "results/table_forecast_2036.csv",  row.names = FALSE)
write.csv(bc,  "results/table_backcast.csv",       row.names = FALSE)


library(ggplot2); library(tidyr); library(dplyr)
dir.create("results", showWarnings = FALSE)

three <- c("believing", "belonging", "practice_monthly")

outcome_labels <- c(
  believing        = "Believing\n(self-described religious person)",
  belonging        = "Belonging\n(belongs to a denomination)",
  practice_monthly = "Practising\n(attends services at least monthly)"
)

# English cohort labels
res_en <- res |> mutate(cohort = factor(as.character(cohort),
                                        levels = c("до 1929", "1930-44", "1945-59", "1960-74", "1975+"),
                                        labels = c("Before 1929", "1930-44", "1945-59", "1960-74", "1975+")))

# English scenario labels
fc_en <- fc |> mutate(model = factor(model, levels = c("APC", "COH"),
                                     labels = c("Cohort + age model (continued decline)", "Cohort replacement only")))

# Figure 1: indicators by cohort and wave
r_long <- res_en |>
  pivot_longer(all_of(three), names_to = "outcome", values_to = "value") |>
  filter(!(outcome == "belonging" & year == 2000)) |>
  mutate(outcome = factor(outcome, levels = three))

p1 <- ggplot(r_long, aes(year, value, colour = cohort, group = cohort)) +
  geom_line() + geom_point() +
  facet_wrap(~outcome, labeller = labeller(outcome = outcome_labels)) +
  scale_y_continuous(labels = scales::percent, limits = c(0, 1)) +
  scale_x_continuous(breaks = c(1990, 2000, 2010)) +
  labs(x = "Survey year", y = "Share of respondents", colour = "Birth cohort",
       title = "Spain: believing, belonging and practising by birth cohort, 1990-2011",
       caption = "Source: EVS/WVS Trend File 1981-2022 (v4.1), Spain, own calculations. Belonging in 2000 is omitted (denomination coding artefact).") +
  theme_minimal(base_size = 11) + theme(legend.position = "bottom")
ggsave("results/fig1_cohorts.png", p1, width = 11, height = 5, dpi = 200, bg = "white")

# Figure 2: observed totals and 2036 forecast
t_long <- tot |>
  pivot_longer(all_of(three), names_to = "outcome", values_to = "value") |>
  filter(!(outcome == "belonging" & year == 2000)) |>
  mutate(outcome = factor(outcome, levels = three))

f_plot <- fc_en |> filter(outcome %in% three) |>
  mutate(outcome = factor(outcome, levels = three))

range_plot <- f_plot |> group_by(outcome) |>
  summarise(lo = min(lo), hi = max(hi), .groups = "drop")

p2 <- ggplot() +
  geom_line(data = t_long, aes(year, value), linewidth = 1) +
  geom_point(data = t_long, aes(year, value)) +
  geom_linerange(data = range_plot, aes(x = 2036, ymin = lo, ymax = hi),
                 colour = "grey60", linewidth = 4, alpha = 0.5) +
  geom_point(data = f_plot, aes(x = 2036, y = est, colour = model, shape = model),
             size = 3) +
  facet_wrap(~outcome, labeller = labeller(outcome = outcome_labels)) +
  scale_y_continuous(labels = scales::percent, limits = c(0, 1)) +
  scale_x_continuous(breaks = c(1990, 2000, 2010, 2020, 2036)) +
  labs(x = "Year", y = "Share", colour = "Scenario", shape = "Scenario",
       title = "Spain: observed 1990-2011 and scenario range for 2036",
       caption = "Grey bar: range spanned by both scenarios (bootstrap 5-95% limits). Observed values are survey shares; the forecast is for adults aged 18-90, so the comparison is approximate.") +
  theme_minimal(base_size = 11) + theme(legend.position = "bottom")
ggsave("results/fig2_forecast.png", p2, width = 11, height = 5, dpi = 200, bg = "white")

# Tables with English labels
write.csv(res_en, "results/table_cohort_by_wave.csv", row.names = FALSE)
write.csv(tot,    "results/table_totals_by_wave.csv", row.names = FALSE)
write.csv(fc_en,  "results/table_forecast_2036.csv",  row.names = FALSE)
write.csv(bc,     "results/table_backcast.csv",       row.names = FALSE)