---
title: "It Ain't Over 'Til It's Over? A Quantitative Analysis of When NFL Games are \"Pretty Much Over\""
date: 2026-12-15 08:30:00 -0500
categories: [Sports, NFL]
tags: [nfl, football, sports-analytics, data-analysis, win-probability, statistics]
---

## Game Over?

Sports are full of sayings about not trusting a game's outcome until the very end:

> - *"It ain't over 'til it's over"*
> - *"It's not over until the fat lady sings"*
> - *"It's not over until the final buzzer"*
> - *"Play to the whistle"*
> - *"Never say die"*

A lot of the time these clichés hold true — especially in some of the greatest comebacks in recent memory, like the **Vikings storming back from 33–0** or the **Patriots winning Super Bowl LI from down 28–3**. Sometimes, though, a comeback is so mathematically unlikely that fans, hesitant commentators, and even players themselves acknowledge the game as "pretty much over." Because debating when a game is truly done is a staple of sports talk, this post explores three ways to quantify "overness" in the NFL. We'll investigate three metrics of "overness" to see how they compare in terms of intuitiveness and final result prediction accuracy. Here are our three methods for determining "overness".

| Method | Definition |
| :--- | :--- |
| **1. Insurmountable Total** | Once the team that wins the game scores more points than the final total of the loser,<br>the game is considered "over" since the losing team could not have possibly caught up. |
| **2. Terminal Lead** | Once the team that ultimately wins the game takes the lead that continues until the final result,<br>that will be called a terminal lead. |
| **3. `nflfastR` Win Probability** | A binary prediction model built into the `nflfastR` package, taking into account score,<br>time remaining, and other game circumstances. |

## Getting Data

To compute these metrics, we need some data, which I obtained from the [nflverse play-by-play data repository on GitHub](https://github.com/nflverse/nflverse-data). After isolating only the scoring plays, I scaffolded each minute of the game to get the minute-by-minute scorelines throughout the game. A sample of the final data is here:

![Sample of scaffolded minute-by-minute NFL scoreline data](/assets/img/NFL%20Data%20Sample.png){: .shadow .rounded-10 }
_Sample of the scaffolded minute-by-minute scoreline data._


## 2. Terminal Leads

The first method for deeming a game "over" is the terminal lead. This is a formalization of the feeling that "the losing team could never come back", meaning that the current leading team will persist as the leading team until they become the winning team. After loading our data into Tableau, we need a few sequential calculations to visualize this logic.

First, we get the **Final Score Differential** using these nested LODs, which find the last minute of a given game and return the scoring differential at that minute:

```sql
{FIXED [Game Id]:
    MAX(IF [Minute] = {FIXED [Game Id]: MAX([Minute])} THEN [Score Diff] END)}
```
{: file="Final Score Differential (Tableau Calculated Field)" }

Then, we find the latest minute such that the ultimately winning team is _not_ winning, meaning during that minute, the terminal lead was obtained. I refer to this as the **Decisive Minute**.

```sql
{FIXED [Game Id]:
    MAX(IF SIGN([Score Diff]) != SIGN([Final Score Differential]) THEN [Minute] END)}
```
{: file="Terminal Lead Minute (Tableau Calculated Field)" }

With those two fields calculated, we can plot the minute-by-minute scoring progression of any game in the dataset and pinpoint the exact moment the terminal lead took hold. Use the selector on the right to click through different matchups—starting with Arizona's last-minute 25–24 comeback over Philadelphia in Week 1 of 1999, where the decisive lead wasn't locked in until Minute 60:

<div style="width: 100%; height: 680px; margin: 1.5rem 0; overflow: hidden;">
  <iframe
    src="https://public.tableau.com/views/NFLTerminalLeads/Dashboard1?:showVizHome=no&:embed=true"
    width="100%"
    height="100%"
    frameborder="0"
    style="border: none; display: block;"
    allowfullscreen>
  </iframe>
</div>

[Analysis]

## 3. `nflfastR` Win Probability Model

[Analysis]



## Comparison & Takeaways

> [Key takeaway]
{: .prompt-info }

[Conclusion]
