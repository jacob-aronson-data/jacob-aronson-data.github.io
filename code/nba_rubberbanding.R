# ==============================================================================
# Companion Code: "Do NBA Games Rubberband?"
# Author: Jacob Aronson
# Dataset: NBA Scoring Plays (2015–2026), Regulation Only (Periods 1–4)
# ==============================================================================

library(dplyr)
library(stringr)
library(ggplot2)
library(tidyr)

# Load in data
df <- nba_scoring_plays_2015_2026

# ------------------------------------------------------------------------------
# 1. Data Prep & Feature Engineering
# ------------------------------------------------------------------------------

df <- df %>% 
  # Track prior game state before each scoring play
  mutate(
    prev_home   = lag(home_score),
    prev_away   = lag(away_score),
    prev_margin = abs(lag(home_margin))
  ) %>%
  
  # Identify which team scored and who held the lead entering the play
  mutate(
    scoring_team = case_when(
      home_score > prev_home ~ "Home",
      away_score > prev_away ~ "Away",
      .default = "Broken"
    )
  ) %>%
  mutate(
    prev_leading_team = case_when(
      prev_home > prev_away ~ "Home",
      prev_away > prev_home ~ "Away",
      .default = "Tie"
    )
  ) %>%
  
  # Outcome indicators for whether the leader, trailer, or a tied team scored
  mutate(
    leader_scored  = as.numeric(prev_leading_team == scoring_team),
    trailer_scored = as.numeric(prev_leading_team != scoring_team & prev_leading_team != "Tie"),
    was_tied       = as.numeric(prev_leading_team == "Tie")
  ) %>%
  
  # Convert game clock into total regulation seconds remaining (2,880s max)
  mutate(
    time_left = as.numeric(str_extract(clock_display_value, "^[^:]+")) * 60 +
      as.numeric(str_extract(clock_display_value, "(?<=:).*"))
  ) %>%
  mutate(overall_time_left = time_left + 720 * (4 - period_number)) %>%
  filter(period_number <= 4)

# ------------------------------------------------------------------------------
# 2. "Who Scores Next?" — Quarter-by-Quarter Breakdown
# ------------------------------------------------------------------------------

# Overall share across all regulation baskets (should sum to 1)
mean(df$leader_scored) + mean(df$was_tied) + mean(df$trailer_scored)

# Quarter-by-quarter scoring rates (Table 1 in article)
df %>%
  group_by(period_number) %>%
  summarize(
    leader_scored_rate  = mean(leader_scored),
    trailer_scored_rate = mean(trailer_scored),
    was_tied_rate       = mean(was_tied)
  )

# ------------------------------------------------------------------------------
# 3. Control #1: Shuffling Basket Order Within Each Game
# ------------------------------------------------------------------------------

set.seed(1252353)

df_shuffled <- nba_scoring_plays_2015_2026 %>% 
  select(game_id, home_score, away_score, clock_display_value, period_number) %>%
  mutate(
    time_left = as.numeric(str_extract(clock_display_value, "^[^:]+")) * 60 +
      as.numeric(str_extract(clock_display_value, "(?<=:).*"))
  ) %>% 
  mutate(overall_time_left = time_left + 720 * (4 - period_number)) %>%
  
  # Randomly permute timestamps within each game before reconstructing scores
  mutate(overall_time_left = sample(overall_time_left), .by = game_id) %>%
  
  mutate(
    scoring_team = case_when(
      home_score > lag(home_score) & game_id == lag(game_id) ~ "Home",
      away_score > lag(away_score) & game_id == lag(game_id) ~ "Away",
      .default = ifelse(home_score > away_score, "Home", "Away")
    )
  ) %>%
  mutate(
    scoring_amount = case_when(
      game_id != lag(game_id) ~ abs(home_score - away_score),
      .default = home_score + away_score - lag(home_score) - lag(away_score)
    )
  ) %>%
  select(game_id, overall_time_left, scoring_team, scoring_amount) %>%
  arrange(game_id, desc(overall_time_left)) %>%
  
  # Rebuild running margin from the shuffled basket sequence
  mutate(
    row_level_home_score = ifelse(scoring_team == "Home", scoring_amount, 0),
    row_level_away_score = ifelse(scoring_team == "Away", -1 * scoring_amount, 0)
  ) %>%
  group_by(game_id) %>%
  mutate(home_margin = cumsum(row_level_home_score + row_level_away_score)) %>%
  ungroup() %>%
  
  mutate(
    prev_leader = case_when(
      lag(game_id) != game_id | lag(home_margin) == 0 ~ "Was Tied",
      lag(home_margin) > 0 ~ "Home",
      lag(home_margin) < 0 ~ "Away",
      .default = "Was Tied"
    )
  ) %>%
  mutate(
    leader_scored = case_when(
      prev_leader == scoring_team ~ 1,
      prev_leader != scoring_team ~ 0
    ),
    trailer_scored = case_when(
      prev_leader == "Away" & scoring_team == "Home" ~ 1,
      prev_leader == "Home" & scoring_team == "Away" ~ 1,
      .default = 0
    ),
    was_tied = case_when(
      prev_leader == "Was Tied" ~ 1,
      .default = 0
    ),
    period_number = case_when(
      overall_time_left <= 720  ~ 4,
      overall_time_left <= 1440 ~ 3,
      overall_time_left <= 2160 ~ 2,
      overall_time_left <= 2880 ~ 1,
      overall_time_left > 2880  ~ 5
    )
  ) %>%
  filter(period_number <= 4)

# Shuffled control summary rates
mean(df_shuffled$leader_scored) + mean(df_shuffled$was_tied) + mean(df_shuffled$trailer_scored)

df_shuffled %>%
  group_by(period_number) %>%
  summarize(
    leader_scored_rate  = mean(leader_scored),
    trailer_scored_rate = mean(trailer_scored),
    was_tied_rate       = mean(was_tied)
  )

# ------------------------------------------------------------------------------
# 4. Control #2: Simulated Games with Alternating Possessions
# ------------------------------------------------------------------------------

set.seed(1252353)
p_score <- 0.5 # Assumed chance a possession scores

df_random <- nba_scoring_plays_2015_2026 %>%
  filter(period_number <= 4) %>%
  mutate(
    time_left = case_when(
      str_count(clock_display_value, ":") == 1 ~
        as.numeric(str_extract(clock_display_value, "^[^:]+")) * 60 +
        as.numeric(str_extract(clock_display_value, "(?<=:)[^:]+$")),
      str_count(clock_display_value, ":") == 0 ~
        as.numeric(clock_display_value),
      .default = NA_real_
    ),
    overall_time_left = time_left + 720 * (4 - period_number)
  ) %>%
  filter(!is.na(overall_time_left)) %>%
  arrange(game_id, desc(overall_time_left)) %>%
  
  # Extract real point values per basket
  mutate(
    scoring_amount = home_score + away_score -
      lag(home_score, default = 0) - lag(away_score, default = 0),
    .by = game_id
  ) %>%
  filter(scoring_amount > 0) %>%
  
  # Simulate alternating possessions and recalculate margins
  mutate(
    scoring_amount = sample(scoring_amount, n(), replace = TRUE),
    switched       = runif(n()) < 1 / (2 - p_score),
    first_home     = runif(1) < 0.5,
    switched       = replace(switched, 1, FALSE),
    is_home        = xor(first_home, cumsum(switched) %% 2 == 1),
    scoring_team   = ifelse(is_home, "Home", "Away"),
    home_pts       = ifelse(is_home, scoring_amount, -scoring_amount),
    home_margin    = cumsum(home_pts),
    signed_prev    = lag(home_margin, default = 0),
    prev_margin    = abs(signed_prev),
    prev_leading_team = case_when(
      signed_prev > 0 ~ "Home",
      signed_prev < 0 ~ "Away",
      .default = "Tie"
    ),
    .by = game_id
  ) %>%
  mutate(
    leader_scored  = as.numeric(prev_leading_team == scoring_team),
    trailer_scored = as.numeric(prev_leading_team != scoring_team & prev_leading_team != "Tie"),
    was_tied       = as.numeric(prev_leading_team == "Tie")
  )

# ------------------------------------------------------------------------------
# 5. Next-Score Probability by Lead Size & Logistic Regression (Figure 1)
# ------------------------------------------------------------------------------

line_graph_df <- df %>%
  summarize(
    leader  = mean(leader_scored),
    trailer = mean(trailer_scored),
    tie     = mean(was_tied),
    .by = prev_margin
  ) %>%
  arrange(prev_margin)

line_graph_df %>%
  filter(prev_margin > 0 & prev_margin <= 40) %>% # Exclude tied states
  arrange(prev_margin) %>%
  pivot_longer(c(leader, trailer), names_to = "team", values_to = "rate") %>%
  ggplot(aes(x = prev_margin, y = rate, color = team)) +
  geom_hline(yintercept = 0.5, linetype = "dashed", color = "grey60") +
  geom_line(linewidth = 1) +
  geom_point(size = 1.5) +
  scale_y_continuous(labels = scales::percent) +
  labs(
    title = "Who scores next, by lead size",
    x = "Lead before the basket (points)",
    y = "Share of baskets",
    color = NULL
  ) +
  theme_minimal() +
  theme(legend.position = "top")

# Logistic regression predicting whether the leading team scores next
scoring_team_glm <- glm(
  leader_scored ~ prev_margin + overall_time_left,
  data = df,
  family = binomial(link = "logit")
)

summary(scoring_team_glm)

# ------------------------------------------------------------------------------
# 6. "Will the Lead Last?" — Lead Evaporation Models (Real vs. Simulated)
# ------------------------------------------------------------------------------

# Flag whether a game later reaches a one-possession margin (|margin| <= 3)
df <- df %>%
  group_by(game_id) %>%
  arrange(desc(overall_time_left), .by_group = TRUE) %>%
  mutate(
    last_close_time = min(overall_time_left[abs(home_margin) <= 3], na.rm = TRUE),
    becomes_close_later = as.numeric(
      is.finite(last_close_time) & overall_time_left > last_close_time
    )
  ) %>%
  ungroup()

gets_close_glm <- glm(
  becomes_close_later ~ prev_margin + overall_time_left,
  data = df,
  family = binomial(link = "logit")
)

summary(gets_close_glm)

# Apply the same one-possession flag and model to the simulated control
df_random <- df_random %>%
  mutate(
    last_close_time = if (any(abs(home_margin) <= 3)) {
      min(overall_time_left[abs(home_margin) <= 3], na.rm = TRUE)
    } else {
      Inf
    },
    becomes_close_later = as.numeric(
      is.finite(last_close_time) & overall_time_left > last_close_time
    ),
    .by = game_id
  )

gets_close_random_glm <- glm(
  becomes_close_later ~ prev_margin + overall_time_left,
  data = df_random,
  family = binomial(link = "logit")
)

summary(gets_close_random_glm)
