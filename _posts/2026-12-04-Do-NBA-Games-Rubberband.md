---
title: "Do NBA Games Rubberband?"
date: 2026-12-04 11:20:05 -0500
categories: [Sports, NBA]
tags: [nba, analytics]
---

## Overview

In sports analytics, "rubberbanding" refers to the phenomenon where trailing teams close large point deficits faster than expected. Below is a quick test of Chirpy's formatting elements.

> This is a tip callout box. Use it to highlight key takeaways from your analysis.
{: .prompt-tip }

## Sample Data Table

| Time Left (sec) | Margin | Win Probability |
| :--- | :--- | :--- |
| 2880 | 0 | 50.0% |
| 600 | 10 | 84.2% |
| 60 | 5 | 91.5% |

## Sample Code Block

```sql
SELECT
  time_left,
  margin,
  COUNT(*) AS sample_size
FROM nba_play_by_play
GROUP BY time_left, margin;
