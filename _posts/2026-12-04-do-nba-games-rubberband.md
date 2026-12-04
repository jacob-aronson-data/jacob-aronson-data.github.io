---
title: "Do NBA Games Rubberband?"
date: 2026-12-04 11:20:05 -0500
categories: [Sports, NBA]
tags: [nba, analytics]
---

## Introduction

Huge comebacks have become common-place in the modern NBA. Whether you're watching a game on a random Tuesday in December or game 4 of the finals (go knicks!), even the largest leads seem like they will inevitable shrink back to 0. From a naive statistical perspective, this is actually pretty surprising; based on the existing data, the best prediction available is that the team who has scored more will continue to score more.

Any NBA fan would tell you the exact opposite -- that leads are just lead _changes_ waiting to happen. There are tons of theories out there as to why: losing teams upping their effort, winning teams withholding their best strategy, referees leaning towards losing teams. This phenomenon has been colloquially dubbed "rubberbanding", describing the way the margin stretches out from a close game but seems to "snap back"

As both a data analyst and a fan, I understand both of the above arguments. In this article, I will try to strip away the bias and subjectivity of the rollercoaster that is watching basketball in order to answer the question: 

### **Do NBA games actually rubberband?**

## From Qualitative to Quantitative

One of the challenges here is that there is no singular way to quantify what rubber-banding means. Unlike many classic sports applications ("is X team more likely to win if Y"), quantifying the problem here is pretty subjective, both in terms of the grouping level (play, quarter, game) and what constitutes "rubberbanding". I'm going to start with a pretty simple quantification of rubberbanding. Since rubberbanding involves the trailing team outscoring the leading team to recover the deficit, the premise of rubberbanding implies that more points are scored by the trailing team. I slightly reframed this to a probability -- what are the chances that the next basket in a game is scored by the trailing team?


| Quarter | Leading Team Scores | Trailing Team Scores | Was Tied |
| :--------: | :--------: | :--------: | :--------:|
| 1 | 41.3%     | 51.3%     | 7.5% |
| 2 | 45.9%     | 50.1%     | 4.0%|
| 3 | 46.7%     | 50.1%     | 3.2% |
| 4 | 47.0%     | 50.3%     | 2.8% |
| All | 45.2%     | 50.4%     | 4.3% |
