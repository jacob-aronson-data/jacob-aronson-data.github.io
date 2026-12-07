---
title: "Do NBA Games Rubberband?"
date: 2026-12-04 11:20:05 -0500
categories: [Sports, NBA]
tags: [nba, analytics]
---

## Introduction

Huge comebacks have become common-place in the modern NBA. Whether you're watching a game on a random Tuesday in December or game 4 of the finals (go knicks!), even the largest leads seem like they will inevitable shrink back to 0. From a naive statistical perspective, this is actually pretty surprising; based on the existing data, the best prediction available is that the team who has scored more will continue to score more.

Any NBA fan would tell you the exact opposite -- that leads are just lead _changes_ waiting to happen. There are tons of theories out there as to why: losing teams upping their effort, winning teams withholding their best strategy, referees leaning towards losing teams. This phenomenon has been colloquially dubbed "rubberbanding", describing the way the margin stretches out from a close game but seems to "snap back"

As both a data analyst and a fan, I understand both of the above arguments. In this article, I will try to strip away the bias and subjectivity of the rollercoaster that is watching basketball in order to answer the question: **Do NBA games actually rubberband?**

## From Qualitative to Quantitative

One of the challenges here is that there is no singular way to quantify what rubber-banding means. Unlike many classic sports applications ("is X team more likely to win if Y"), quantifying the problem here is pretty subjective, both in terms of the grouping level (play, quarter, game) and what constitutes "rubberbanding". I'm going to start with a pretty simple quantification of rubberbanding. Since rubberbanding involves the trailing team outscoring the leading team to recover the deficit, the premise of rubberbanding implies that more points are scored by the trailing team. I slightly reframed this to a probability -- what are the chances that the next basket in a game is scored by the trailing team?


| Quarter | Leading Team Scores | Trailing Team Scores | Was Tied |
| :---: | :--------: | :--------: | :--------:|
| 1 | 41.3%     | 51.3%     | 7.5% |
| 2 | 45.9%     | 50.1%     | 4.0%|
| 3 | 46.7%     | 50.1%     | 3.2% |
| 4 | 47.0%     | 50.3%     | 2.8% |
| All | 45.2%     | 50.4%     | 4.3% |

At first, I thought this was a striking result, but the statistician in me wanted to confirm. To do so, I tried two controls -- shuffling the order of the baskets in the game, and simulating entire random games with alternating possessions. In both cases, a similar outcome occurred, but for different reasons. In the case of shuffling the order of the baskets, the game becomes a combinatorics problem favoring the trailing team (similar to the conclusion in "On Card Guessing With Two Types of Cards" https://arxiv.org/pdf/2303.04609), and in the case of alternating baskets, periods of lead swapping (i.e. 2-3, 4-3, 4-5, etc...) contribute to that bias toward the trailing team. The table below is from my simulation of the latter

| Quarter | Leading Team Scores | Trailing Team Scores | Was Tied |
|:-------:|:-------------------:|:--------------------:|:--------:|
| 1       | 44.8%               | 45.9%                | 9.3%     |
| 2       | 46.9%               | 49.6%                | 3.4%     |
| 3       | 46.9%               | 50.3%                | 2.9%     |
| 4       | 46.5%               | 50.9%                | 2.6%     |
| All     | 46.3%               | 49.2%                | 4.5%     |

To escape the dependence and combinatorics I accidentally stumbled into, I decided to set a new premise in order to achieve (more) event independence. Now, I will start with a given margin and consider the probability that the next point is scored by the team leading by that much or trailing by that much.

![Who Scores Next](/assets/img/who_scores_next.png)
_Figure 1: Probability of who scores next based on current game margin._

It looks like for any given margin, the trailing team is more likely to score. The effect seems to increase with the size of the margin, with the largest spike at the jump from a 30 to 31 point margin. To get a better understanding of this phenomenon, I fit a binary logistic regression model:

```
scoring_team_glm <- glm(leader_scored ~ prev_margin + overall_time_left, data = df, family = binomial(link = "logit"))
```

<img width="531" height="125" alt="image" src="https://github.com/user-attachments/assets/578b7bfa-3997-47a1-ba4b-e9f2f1e7c4c3" />

This model has its intercept at -0.05, meaning that for margins below ~30, the trailing team is always predicted to be more likely to score. Interestingly, the more time that is left, the more likely the trailer is to score, but wider margins skew the model towards the leading team -- a contradictory result to the chart above!

