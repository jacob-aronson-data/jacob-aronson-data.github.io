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

This model has its intercept at -0.05, meaning that for margins below ~30, the trailing team is always predicted to be more likely to score. Interestingly, the more time that is left, the more likely the trailer is to score, but wider margins skew the model towards the leading team -- a contradictory result to the chart above.

### Use the applet below to try your own combinations of margin/time-remaining and see how this simple model estimates the likelihood of each team to score:

<style>
  .nba-calc-card {
    background: var(--card-bg, #ffffff);
    border: 1px solid var(--border-color, #dee2e6);
    border-radius: 12px;
    padding: 1.5rem;
    margin: 1.75rem 0;
    box-shadow: 0 4px 12px rgba(0, 0, 0, 0.06);
    color: var(--text-color, #212529);
    font-family: inherit;
  }
  .nba-calc-header {
    display: flex;
    justify-content: space-between;
    align-items: center;
    flex-wrap: wrap;
    gap: 0.75rem;
    margin-bottom: 1.25rem;
    padding-bottom: 0.75rem;
    border-bottom: 1px solid var(--border-color, #dee2e6);
  }
  .nba-calc-title {
    margin: 0 !important;
    font-size: 1.15rem;
    font-weight: 700;
  }
  .nba-mode-tabs {
    display: inline-flex;
    background: var(--main-bg, #f1f3f5);
    padding: 3px;
    border-radius: 8px;
    border: 1px solid var(--border-color, #dee2e6);
  }
  .nba-mode-btn {
    border: none;
    background: transparent;
    color: var(--text-muted-color, #6c757d);
    padding: 0.35rem 0.85rem;
    font-size: 0.85rem;
    font-weight: 600;
    border-radius: 6px;
    cursor: pointer;
    transition: all 0.15s ease;
  }
  .nba-mode-btn.active {
    background: var(--card-bg, #ffffff);
    color: var(--link-color, #0d6efd);
    box-shadow: 0 1px 3px rgba(0, 0, 0, 0.12);
  }
  .nba-grid {
    display: grid;
    grid-template-columns: repeat(auto-fit, minmax(140px, 1fr));
    gap: 1rem;
    margin-bottom: 1.25rem;
  }
  .nba-field label {
    display: block;
    font-size: 0.8rem;
    font-weight: 600;
    text-transform: uppercase;
    letter-spacing: 0.03em;
    color: var(--text-muted-color, #6c757d);
    margin-bottom: 0.35rem;
  }
  .nba-field input,
  .nba-field select {
    width: 100%;
    padding: 0.55rem 0.75rem;
    font-size: 0.95rem;
    border-radius: 8px;
    border: 1px solid var(--border-color, #ced4da);
    background: var(--main-bg, #f8f9fa);
    color: var(--text-color, #212529);
    box-sizing: border-box;
  }
  .nba-field input:focus,
  .nba-field select:focus {
    outline: none;
    border-color: var(--link-color, #0d6efd);
  }
  .nba-results-box {
    background: var(--main-bg, #f8f9fa);
    border: 1px solid var(--border-color, #dee2e6);
    border-radius: 10px;
    padding: 1.25rem;
  }
  .nba-metrics {
    display: grid;
    grid-template-columns: repeat(3, 1fr);
    gap: 0.75rem;
    text-align: center;
    margin-bottom: 1rem;
  }
  .nba-metric-label {
    font-size: 0.75rem;
    text-transform: uppercase;
    letter-spacing: 0.04em;
    color: var(--text-muted-color, #6c757d);
    margin-bottom: 0.25rem;
  }
  .nba-metric-val {
    font-size: 1.4rem;
    font-weight: 700;
    line-height: 1.2;
  }
  .nba-bar-wrapper {
    margin: 0.75rem 0;
  }
  .nba-bar-labels {
    display: flex;
    justify-content: space-between;
    font-size: 0.8rem;
    font-weight: 600;
    margin-bottom: 0.3rem;
  }
  .nba-bar-track {
    height: 10px;
    width: 100%;
    background: #e05353;
    border-radius: 999px;
    overflow: hidden;
  }
  .nba-bar-fill {
    height: 100%;
    background: #2b8a3e;
    transition: width 0.25s ease;
  }
  .nba-context-note {
    margin-top: 0.85rem;
    padding-top: 0.75rem;
    border-top: 1px dashed var(--border-color, #dee2e6);
    font-size: 0.88rem;
    line-height: 1.45;
    color: var(--text-color, #495057);
  }
  @media (max-width: 576px) {
    .nba-metrics {
      grid-template-columns: 1fr;
      gap: 0.85rem;
    }
  }
</style>

<div class="nba-calc-card" id="nba-model-widget">
  <div class="nba-calc-header">
    <div>
      <h4 class="nba-calc-title">Next-Score Probability Calculator (NBA)</h4>
      <small style="color: var(--text-muted-color, #6c757d);">Logistic regression model predicting whether the leading team scores next</small>
    </div>
    <div class="nba-mode-tabs">
      <button type="button" class="nba-mode-btn active" id="btnModeMargin" onclick="setScoreMode('margin')">Point Margin</button>
      <button type="button" class="nba-mode-btn" id="btnModeScore" onclick="setScoreMode('score')">Full Score</button>
    </div>
  </div>
  <div class="nba-grid" id="marginRow">
    <div class="nba-field">
      <label for="nbaMarginInput">Current Lead Margin (Points)</label>
      <input type="number" id="nbaMarginInput" value="10" min="0" max="100" oninput="updateNbaModel()">
    </div>
  </div>
  <div class="nba-grid" id="scoreRow" style="display: none;">
    <div class="nba-field">
      <label for="nbaScoreA">Team A Score</label>
      <input type="number" id="nbaScoreA" value="98" min="0" max="250" oninput="updateNbaModel()">
    </div>
    <div class="nba-field">
      <label for="nbaScoreB">Team B Score</label>
      <input type="number" id="nbaScoreB" value="88" min="0" max="250" oninput="updateNbaModel()">
    </div>
  </div>
  <div class="nba-grid">
    <div class="nba-field">
      <label for="nbaQuarter">Quarter / Period</label>
      <select id="nbaQuarter" onchange="updateNbaModel()">
        <option value="1">1st Quarter (Q1)</option>
        <option value="2">2nd Quarter (Q2)</option>
        <option value="3">3rd Quarter (Q3)</option>
        <option value="4" selected>4th Quarter (Q4)</option>
        <option value="5">Overtime (OT)</option>
      </select>
    </div>
    <div class="nba-field">
      <label for="nbaMins">Minutes Left in Period</label>
      <input type="number" id="nbaMins" value="4" min="0" max="12" oninput="updateNbaModel()">
    </div>
    <div class="nba-field">
      <label for="nbaSecs">Seconds Left in Period</label>
      <input type="number" id="nbaSecs" value="30" min="0" max="59" oninput="updateNbaModel()">
    </div>
  </div>
  <div class="nba-results-box">
    <div class="nba-metrics">
      <div>
        <div class="nba-metric-label">Leading Team Prob.</div>
        <div class="nba-metric-val" id="resProbLead" style="color: #2b8a3e;">--%</div>
      </div>
      <div>
        <div class="nba-metric-label">Odds (Lead : Trail)</div>
        <div class="nba-metric-val" id="resOdds">--</div>
      </div>
      <div>
        <div class="nba-metric-label">Implied Moneyline</div>
        <div class="nba-metric-val" id="resMoneyline">--</div>
      </div>
    </div>
    <div class="nba-bar-wrapper">
      <div class="nba-bar-labels">
        <span style="color: #2b8a3e;">Leader Scores: <span id="barLeadText">--%</span></span>
        <span style="color: #e05353;">Trailer Scores: <span id="barTrailText">--%</span></span>
      </div>
      <div class="nba-bar-track">
        <div class="nba-bar-fill" id="barLeadFill" style="width: 50%;"></div>
      </div>
    </div>
    <div class="nba-context-note" id="nbaContextNote"></div>
  </div>
</div>

<script>
(function() {
  var currentMode = 'margin';
  window.setScoreMode = function(mode) {
    currentMode = mode;
    document.getElementById('btnModeMargin').className = mode === 'margin' ? 'nba-mode-btn active' : 'nba-mode-btn';
    document.getElementById('btnModeScore').className = mode === 'score' ? 'nba-mode-btn active' : 'nba-mode-btn';
    document.getElementById('marginRow').style.display = mode === 'margin' ? 'grid' : 'none';
    document.getElementById('scoreRow').style.display = mode === 'score' ? 'grid' : 'none';
    window.updateNbaModel();
  };
  window.updateNbaModel = function() {
    var margin = 0;
    var scoreNote = '';
    if (currentMode === 'margin') {
      margin = Math.abs(parseFloat(document.getElementById('nbaMarginInput').value) || 0);
    } else {
      var sA = parseFloat(document.getElementById('nbaScoreA').value) || 0;
      var sB = parseFloat(document.getElementById('nbaScoreB').value) || 0;
      margin = Math.abs(sA - sB);
      if (sA > sB) scoreNote = ' (Team A leads by ' + margin + ')';
      else if (sB > sA) scoreNote = ' (Team B leads by ' + margin + ')';
      else scoreNote = ' (Tied game)';
    }
    var q = parseInt(document.getElementById('nbaQuarter').value, 10);
    var mins = Math.max(0, Math.min(12, parseFloat(document.getElementById('nbaMins').value) || 0));
    var secs = Math.max(0, Math.min(59, parseFloat(document.getElementById('nbaSecs').value) || 0));
    var qSecsLeft = (mins * 60) + secs;
    var remQuarters = q <= 4 ? (4 - q) : 0;
    var totalSecsLeft = (remQuarters * 720) + qSecsLeft;
    var z = -0.05016 + (0.001461 * margin) - (0.0001088 * totalSecsLeft);
    var odds = Math.exp(z);
    var probLead = 1 / (1 + Math.exp(-z));
    var probTrail = 1 - probLead;
    var pctLead = (probLead * 100).toFixed(2);
    var pctTrail = (probTrail * 100).toFixed(2);
    var ml = probLead >= 0.5
      ? '-' + Math.round((probLead / (1 - probLead)) * 100)
      : '+' + Math.round(((1 - probLead) / probLead) * 100);
    document.getElementById('resProbLead').textContent = pctLead + '%';
    document.getElementById('resOdds').textContent = odds.toFixed(3) + ' : 1';
    document.getElementById('resMoneyline').textContent = ml;
    document.getElementById('barLeadText').textContent = pctLead + '%';
    document.getElementById('barTrailText').textContent = pctTrail + '%';
    document.getElementById('barLeadFill').style.width = pctLead + '%';
    var breakevenMargin = Math.ceil((0.05016 + 0.0001088 * totalSecsLeft) / 0.001461);
    var favored = probLead > 0.5 ? 'leading team' : 'trailing team';
    document.getElementById('nbaContextNote').innerHTML =
      '<strong>Model Takeaway:</strong> With <strong>' + totalSecsLeft.toLocaleString() + 's</strong> left in regulation and a <strong>' + margin + '-pt</strong> margin' + scoreNote + ', the model favors the <strong>' + favored + '</strong> to score next (' + pctLead + '% vs. ' + pctTrail + '%). At this exact timestamp, the leader needs a <strong>' + breakevenMargin + '+ pt</strong> lead to cross 50%.';
  };
  window.updateNbaModel();
})();
</script>

