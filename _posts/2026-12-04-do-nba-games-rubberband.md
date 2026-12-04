---
title: "Do NBA Games Rubberband?"
date: 2026-12-04 11:20:05 -0500
categories: [Sports, NBA]
tags: [nba, analytics]
---

## Introduction

Huge comebacks have become common-place in the modern NBA. Whether you're watching a game on a random Tuesday in December or game 4 of the finals (go knicks!), even the largest leads seem like they will inevitable shrink back to 0. From a naive statistical perspective, this is actually pretty surprising; based on the existing data, the best prediction available is that the team who has scored more will continue to score more.

Any NBA fan would tell you the exact opposite -- that leads are just lead _changes_ waiting to happen. There are tons of theories out there as to why: losing teams upping their effort, winning teams withholding their best strategy, referees leaning towards losing teams. This phenomenon has been colloquially dubbed "rubberbanding", describing the way the margin stretches out from a close game but seems to "snap back"

As both a data analyst and a fan, I understand both of the above arguments. In this article, I will try to strip away the bias and subjectivity of the rollercoaster that is watching basketball in order to answer the question **Do NBA games actually rubberband?**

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
