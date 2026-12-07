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

At first, I thought this was a striking result, but the statistician in me wanted to confirm. To do so, I tried two controls -- shuffling the order of the baskets in the game, and simulating entire random games with alternating possessions. In both cases, a similar outcome occurred, but for different reasons. In the case of shuffling the order of the baskets, the game becomes a combinatorics problem favoring the trailing team (similar to the conclusion in "On Card Guessing With Two Types of Cards" https://arxiv.org/pdf/2303.04609), and in the case of alternating baskets, periods of lead swapping (i.e. 2-3, 4-3, 4-5, etc...) contribute to that bias toward the trailing team.

To escape the dependence and combinatorics I accidentally stumbled into, I decided to set a new premise in order to achieve (more) event independence. Now, I will start with a given margin and consider the probability that the next point is scored by the team leading by that much or trailing by that much.

![Who Scores Next](/assets/img/who_scores_next.png)
_Figure 1: Probability of who scores next based on current game margin._

It looks like for any given margin, the trailing team is more likely to score. The effect seems to increase with the size of the margin, with the largest spike at the jump from a 30 to 31 point margin. To get a better understanding of this phenomenon, I fit a binary logistic regression model:

```
scoring_team_glm <- glm(leader_scored ~ prev_margin + overall_time_left, data = df, family = binomial(link = "logit"))
```

<img width="531" height="125" alt="image" src="https://github.com/user-attachments/assets/578b7bfa-3997-47a1-ba4b-e9f2f1e7c4c3" />

This model has its intercept at -0.05, meaning that for margins below ~30, the trailing team is always predicted to be more likely to score. Interestingly, the more time that is left, the more likely the trailer is to score, but wider margins skew the model towards the leading team -- a contradictory result to the chart above!

<div class="card p-4 my-4 shadow-sm" id="scoring-model-widget">
  <h4 class="mt-0 mb-3">Leading Team Scoring Calculator</h4>

  <!-- Toggle: Margin vs Full Score -->
  <div class="mb-3">
    <label class="form-label fw-bold d-block">Score Input Mode</label>
    <div class="btn-group" role="group" aria-label="Score input mode">
      <input type="radio" class="btn-check" name="inputMode" id="modeMargin" autocomplete="off" checked onchange="toggleScoreMode()">
      <label class="btn btn-outline-primary btn-sm" for="modeMargin">Point Margin</label>

      <input type="radio" class="btn-check" name="inputMode" id="modeScore" autocomplete="off" onchange="toggleScoreMode()">
      <label class="btn btn-outline-primary btn-sm" for="modeScore">Full Score</label>
    </div>
  </div>

  <!-- Margin Input -->
  <div id="marginInputGroup" class="mb-3">
    <label for="marginVal" class="form-label">Lead Margin (Points)</label>
    <input type="number" id="marginVal" class="form-control" value="5" min="0" oninput="calculateModel()">
  </div>

  <!-- Full Score Inputs -->
  <div id="scoreInputGroup" class="row g-2 mb-3" style="display: none;">
    <div class="col-6">
      <label for="teamAScore" class="form-label">Team A Score</label>
      <input type="number" id="teamAScore" class="form-control" value="88" min="0" oninput="calculateModel()">
    </div>
    <div class="col-6">
      <label for="teamBScore" class="form-label">Team B Score</label>
      <input type="number" id="teamBScore" class="form-control" value="83" min="0" oninput="calculateModel()">
    </div>
  </div>

  <!-- Game Clock Inputs -->
  <div class="row g-2 mb-3">
    <div class="col-md-4">
      <label for="quarterSelect" class="form-label">Quarter / Period</label>
      <select id="quarterSelect" class="form-select" onchange="calculateModel()">
        <option value="1">1st Quarter</option>
        <option value="2">2nd Quarter</option>
        <option value="3">3rd Quarter</option>
        <option value="4" selected>4th Quarter</option>
        <option value="5">Overtime (OT)</option>
      </select>
    </div>
    <div class="col-6 col-md-4">
      <label for="minsLeft" class="form-label">Minutes Left</label>
      <input type="number" id="minsLeft" class="form-control" value="2" min="0" max="15" oninput="calculateModel()">
    </div>
    <div class="col-6 col-md-4">
      <label for="secsLeft" class="form-label">Seconds Left</label>
      <input type="number" id="secsLeft" class="form-control" value="30" min="0" max="59" oninput="calculateModel()">
    </div>
  </div>

  <!-- Output Display -->
  <div class="p-3 rounded border bg-body-tertiary mt-3">
    <div class="row text-center">
      <div class="col-6 border-end">
        <small class="text-muted text-uppercase d-block">Probability</small>
        <span id="probOutput" class="fs-4 fw-bold text-primary">--%</span>
      </div>
      <div class="col-6">
        <small class="text-muted text-uppercase d-block">Odds (Decimal / Ratio)</small>
        <span id="oddsOutput" class="fs-4 fw-bold">--</span>
      </div>
    </div>
    <div class="text-center mt-2">
      <small id="debugInfo" class="text-muted">Margin: 5 | Total Seconds Left: 150s</small>
    </div>
  </div>
</div>

<script>
  // Change to 900 for 15-min quarters (NFL), or 600 for 10-min quarters (FIBA/WNBA)
  const QUARTER_LENGTH_SECONDS = 720; 

  function toggleScoreMode() {
    const isMargin = document.getElementById('modeMargin').checked;
    document.getElementById('marginInputGroup').style.display = isMargin ? 'block' : 'none';
    document.getElementById('scoreInputGroup').style.display = isMargin ? 'none' : 'flex';
    calculateModel();
  }

  function calculateModel() {
    // 1. Determine Margin
    let margin = 0;
    if (document.getElementById('modeMargin').checked) {
      margin = Math.abs(parseFloat(document.getElementById('marginVal').value) || 0);
    } else {
      const scoreA = parseFloat(document.getElementById('teamAScore').value) || 0;
      const scoreB = parseFloat(document.getElementById('teamBScore').value) || 0;
      margin = Math.abs(scoreA - scoreB);
    }

    // 2. Determine Overall Time Left (in seconds)
    const quarter = parseInt(document.getElementById('quarterSelect').value, 10);
    const mins = Math.max(0, parseFloat(document.getElementById('minsLeft').value) || 0);
    const secs = Math.max(0, parseFloat(document.getElementById('secsLeft').value) || 0);
    
    const currentQuarterSecondsLeft = (mins * 60) + secs;
    const remainingFullQuarters = quarter <= 4 ? (4 - quarter) : 0;
    const overallTimeLeft = (remainingFullQuarters * QUARTER_LENGTH_SECONDS) + currentQuarterSecondsLeft;

    // 3. Logistic Regression Formula from your R output
    const intercept = -0.05016;
    const coefMargin = 0.001461;
    const coefTime = -0.0001088;

    const logOdds = intercept + (coefMargin * margin) + (coefTime * overallTimeLeft);
    const odds = Math.exp(logOdds);
    const probability = 1 / (1 + Math.exp(-logOdds));

    // 4. Update UI
    document.getElementById('probOutput').innerText = (probability * 100).toFixed(2) + '%';
    document.getElementById('oddsOutput').innerText = odds.toFixed(3) + ' : 1';
    document.getElementById('debugInfo').innerText = 
      `Margin: ${margin} pts | Overall Time Left: ${overallTimeLeft}s`;
  }

  // Run once on page load to populate initial values
  document.addEventListener('DOMContentLoaded', calculateModel);
</script>

