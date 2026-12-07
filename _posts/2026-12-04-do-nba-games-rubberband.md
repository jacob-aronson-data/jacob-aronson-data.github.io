---
title: "Do NBA Games Rubberband?"
date: 2026-12-04 11:20:05 -0500
categories: [Sports, NBA]
tags: [nba, analytics]
image:
  path: /assets/img/who_scores_next.png
  alt: Probability of who scores next based on current game margin
---

## Introduction

Huge comebacks have become common-place in the modern NBA. Whether you're watching a game on a random Tuesday in December or game 4 of the finals (go knicks!), even the largest leads seem like they will inevitable shrink back to 0. From a naive statistical perspective, this is actually pretty surprising; based on the existing data, the best prediction available is that the team who has scored more will continue to score more.

Any NBA fan would tell you the exact opposite -- that leads are just lead _changes_ waiting to happen. There are tons of theories out there as to why: losing teams upping their effort, winning teams withholding their best strategy, referees leaning towards losing teams. This phenomenon has been colloquially dubbed "rubberbanding", describing the way the margin stretches out from a close game but seems to "snap back"

As both a data analyst and a fan, I understand both of the above arguments. In this article, I will try to strip away the bias and subjectivity of the rollercoaster that is watching basketball in order to answer the question: **Do NBA games actually rubberband?**

## Who Scores Next?

One of the challenges here is that there is no singular way to quantify what rubber-banding means. Unlike many classic sports applications ("is X team more likely to win if Y"), quantifying the problem here is pretty subjective, both in terms of the grouping level (play, quarter, game) and what constitutes "rubberbanding". I'm going to start with a pretty simple quantification of rubberbanding. Since rubberbanding involves the trailing team outscoring the leading team to recover the deficit, the premise of rubberbanding implies that more points are scored by the trailing team. I slightly reframed this to a probability -- what are the chances that the next basket in a game is scored by the trailing team?

| Quarter | Leading Team Scores | Trailing Team Scores | Was Tied |
| :-----: | :-----------------: | :------------------: | :------: |
| 1       | 41.3%               | 51.3%                | 7.5%     |
| 2       | 45.9%               | 50.1%                | 4.0%     |
| 3       | 46.7%               | 50.1%                | 3.2%     |
| 4       | 47.0%               | 50.3%                | 2.8%     |
| All     | 45.2%               | 50.4%                | 4.3%     |

At first, I thought this was a striking result, but the statistician in me wanted to confirm. To do so, I tried two controls -- shuffling the order of the baskets in the game, and simulating entire random games with alternating possessions. In both cases, a similar outcome occurred, but for different reasons. In the case of shuffling the order of the baskets, the game becomes a combinatorics problem favoring the trailing team (similar to the conclusion in "[On Card Guessing With Two Types of Cards](https://arxiv.org/pdf/2303.04609)"), and in the case of alternating baskets, periods of lead swapping (i.e. 2-3, 4-3, 4-5, etc...) contribute to that bias toward the trailing team.

To escape the dependence and combinatorics I accidentally stumbled into, I decided to set a new premise in order to achieve (more) event independence. Now, I will start with a given margin and consider the probability that the next point is scored by the team leading by that much or trailing by that much.

![Who Scores Next](/assets/img/who_scores_next.png)
_Figure 1: Probability of who scores next based on current game margin._

It looks like for any given margin, the trailing team is more likely to score. The effect seems to increase with the size of the margin, with the largest spike at the jump from a 30 to 31 point margin. To get a better understanding of this phenomenon, I fit a binary logistic regression model:

```r
scoring_team_glm <- glm(leader_scored ~ prev_margin + overall_time_left, data = df, family = binomial(link = "logit"))
```

![Next-score logistic regression output](https://github.com/user-attachments/assets/578b7bfa-3997-47a1-ba4b-e9f2f1e7c4c3)

This model has its intercept at -0.05, meaning that for margins below ~30, the trailing team is always predicted to be more likely to score. Interestingly, the more time that is left, the more likely the trailer is to score, but wider margins skew the model towards the leading team -- a contradictory result to the chart above.

#### Use the applet below to try your own combinations of margin/time-remaining and see how this simple model estimates the likelihood of each team to score:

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
  .nba-bars-chart {
    position: relative;
    display: flex;
    justify-content: center;
    align-items: flex-end;
    gap: 2.5rem;
    height: 150px;
    padding: 1rem 1rem 0 1rem;
    border-bottom: 2px solid var(--border-color, #ced4da);
    margin-bottom: 0.75rem;
  }
  .nba-50-line {
    position: absolute;
    left: 0;
    right: 0;
    bottom: 50%;
    border-top: 1px dashed var(--text-muted-color, #adb5bd);
    pointer-events: none;
  }
  .nba-50-tag {
    position: absolute;
    right: 0.5rem;
    top: -1.15rem;
    font-size: 0.7rem;
    font-weight: 600;
    color: var(--text-muted-color, #6c757d);
  }
  .nba-bar-col {
    display: flex;
    flex-direction: column;
    align-items: center;
    width: 110px;
    height: 100%;
    justify-content: flex-end;
    z-index: 1;
  }
  .nba-bar-pct {
    font-size: 1.15rem;
    font-weight: 700;
    margin-bottom: 0.35rem;
  }
  .nba-bar-rect {
    width: 100%;
    border-radius: 6px 6px 0 0;
    transition: height 0.25s ease;
    min-height: 8px;
  }
  .nba-bar-captions {
    display: flex;
    justify-content: center;
    gap: 2.5rem;
    text-align: center;
    margin-bottom: 1.15rem;
  }
  .nba-bar-caption {
    width: 110px;
    font-size: 0.82rem;
    font-weight: 700;
    text-transform: uppercase;
    letter-spacing: 0.03em;
    color: var(--text-muted-color, #6c757d);
  }
  .nba-formula-box {
    background: var(--card-bg, #ffffff);
    border: 1px solid var(--border-color, #dee2e6);
    border-radius: 8px;
    padding: 0.85rem 1rem;
    font-family: ui-monospace, SFMono-Regular, Menlo, Monaco, Consolas, monospace;
    font-size: 0.83rem;
    line-height: 1.6;
    overflow-x: auto;
    margin-bottom: 0.85rem;
  }
  .nba-formula-label {
    font-family: inherit;
    font-size: 0.72rem;
    font-weight: 700;
    text-transform: uppercase;
    letter-spacing: 0.04em;
    color: var(--text-muted-color, #6c757d);
    margin-bottom: 0.25rem;
  }
  .nba-hl-margin {
    color: #0d6efd;
    font-weight: 700;
  }
  .nba-hl-time {
    color: #d9480f;
    font-weight: 700;
  }
  .nba-hl-result {
    color: #2b8a3e;
    font-weight: 700;
  }
  .nba-context-note {
    font-size: 0.88rem;
    line-height: 1.45;
    color: var(--text-color, #495057);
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
      <input type="number" id="nbaMarginInput" value="25" min="0" max="100" oninput="updateNbaModel()">
    </div>
  </div>
  <div class="nba-grid" id="scoreRow" style="display: none;">
    <div class="nba-field">
      <label for="nbaScoreA">Team A Score</label>
      <input type="number" id="nbaScoreA" value="105" min="0" max="250" oninput="updateNbaModel()">
    </div>
    <div class="nba-field">
      <label for="nbaScoreB">Team B Score</label>
      <input type="number" id="nbaScoreB" value="80" min="0" max="250" oninput="updateNbaModel()">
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
      <input type="number" id="nbaMins" value="5" min="0" max="12" oninput="updateNbaModel()">
    </div>
    <div class="nba-field">
      <label for="nbaSecs">Seconds Left in Period</label>
      <input type="number" id="nbaSecs" value="30" min="0" max="59" oninput="updateNbaModel()">
    </div>
  </div>
  <div class="nba-results-box">
    <div class="nba-bars-chart">
      <div class="nba-50-line"><span class="nba-50-tag">50% Toss-up</span></div>
      <div class="nba-bar-col">
        <div class="nba-bar-pct" id="resProbLead" style="color: #2b8a3e;">--%</div>
        <div class="nba-bar-rect" id="barLeadRect" style="height: 50%; background: #2b8a3e;"></div>
      </div>
      <div class="nba-bar-col">
        <div class="nba-bar-pct" id="resProbTrail" style="color: #e05353;">--%</div>
        <div class="nba-bar-rect" id="barTrailRect" style="height: 50%; background: #e05353;"></div>
      </div>
    </div>
    <div class="nba-bar-captions">
      <div class="nba-bar-caption">Leading Team</div>
      <div class="nba-bar-caption">Trailing Team</div>
    </div>
    <div class="nba-formula-box">
      <div class="nba-formula-label">Live Model Equation (Log-Odds &rarr; Probability)</div>
      <div id="liveFormulaLogOdds"></div>
      <div id="liveFormulaProb"></div>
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
    var probLead = 1 / (1 + Math.exp(-z));
    var probTrail = 1 - probLead;
    var pctLead = (probLead * 100).toFixed(2);
    var pctTrail = (probTrail * 100).toFixed(2);
    document.getElementById('resProbLead').textContent = pctLead + '%';
    document.getElementById('resProbTrail').textContent = pctTrail + '%';
    var leadHeight = Math.max(10, Math.min(95, ((probLead * 100 - 40) / 20) * 100));
    var trailHeight = Math.max(10, Math.min(95, ((probTrail * 100 - 40) / 20) * 100));
    document.getElementById('barLeadRect').style.height = leadHeight.toFixed(1) + '%';
    document.getElementById('barTrailRect').style.height = trailHeight.toFixed(1) + '%';
    document.getElementById('liveFormulaLogOdds').innerHTML =
      'z = -0.05016 + (0.001461 &times; <span class="nba-hl-margin">' + margin + '</span>) - (0.0001088 &times; <span class="nba-hl-time">' + totalSecsLeft + '</span>) = <strong>' + z.toFixed(4) + '</strong>';
    document.getElementById('liveFormulaProb').innerHTML =
      'P(Leader Scores) = 1 / (1 + e<sup>-(' + z.toFixed(4) + ')</sup>) = <span class="nba-hl-result">' + pctLead + '%</span>';
    var breakevenMargin = Math.ceil((0.05016 + 0.0001088 * totalSecsLeft) / 0.001461);
    var favored = probLead > 0.5 ? 'leading team' : 'trailing team';
    document.getElementById('nbaContextNote').innerHTML =
      '<strong>Model Takeaway:</strong> With <strong>' + totalSecsLeft.toLocaleString() + 's</strong> left in regulation and a <strong>' + margin + '-pt</strong> margin' + scoreNote + ', the model favors the <strong>' + favored + '</strong> to score next (' + pctLead + '% vs. ' + pctTrail + '%). At this exact timestamp, the leader needs a <strong>' + breakevenMargin + '+ pt</strong> lead to cross 50%.';
  };
  window.updateNbaModel();
})();
</script>

## Will the Lead Last?

Another way to quantify the concept of rubber-banding is based on the theory that leads tend to evaporate. To get a better understanding of this, I fit a similar logistic model to the above that takes the margin and time remaining, and outputs the odds that that lead will disappear over the course of the rest of the game. For the purposes of this analysis, I consider margin <= 3 to be "no lead", since those are one-possession games that can swap leads with one shot.

```r
gets_close_glm <- glm(becomes_close_later ~ prev_margin + overall_time_left, data = df, family = binomial(link = "logit"))
```

![Lead evaporation logistic regression output](https://github.com/user-attachments/assets/1550a139-1cfc-4310-b275-5d424d9b826e)

In this case, the model is very skewed towards the "true" outcome, with the intercept being e^1.598 (odds of 4.943, probability of ~83%). You can see the results of the model's predictions here. They are imperfect around the edge cases (I would expect 4 point games with 4 minutes left to go under a margin of 3 much more than 67% of the time) but generally show the trends of comeback likelihood in the NBA.

![Model comeback likelihood predictions](https://github.com/user-attachments/assets/4cb79d20-e5be-4953-bd5e-b517997df63d)

To conclude whether this comeback likelihood is _disproportionate_ though, we need to compare to a control. To do this, I ran the same prediction model on the randomized, possession-by-possession data, and got this similar model:

![Randomized control logistic regression output](https://github.com/user-attachments/assets/a977c49c-20be-45f2-b16e-f39c8393a4b6)

In Tableau, I plotted the _difference_ between the probability of lead evaporation in the real data model **minus** the probability of lead evaporation in the random/control setting. If rubberbanding was a real phenomenon, the real data would show a larger than expected likelihood of lead disappearance.

![Difference in lead evaporation probability: Real data minus randomized control](https://github.com/user-attachments/assets/4f8699ad-0cdd-4c23-9676-aa708b20a5c3)

Almost everywhere, the model based on the real data shows a higher probability of leads disappearing. This effect is strongest in the 10-20 point margin range and in the 1st quarter, but is consistent across the board (aside from the edge cases close to the end of the game).

## Conclusion

Unfortunately, the way that this question was initially presented did not lend itself to a yes/no answer about whether rubber-banding is real. Instead, I hope I've left you with a few interesting perspectives on what it means to quantify rubber-banding, how to evaluate its presence against different types of controls, and where rubber-banding is most present in the NBA. I would love to hear what you think!
 
## Appendix & References

* **Companion R Script:** [nba_rubberbanding.R](/code/nba_rubberbanding.R) — Full data transformation pipeline, shuffling and alternating-possession control simulations, and logistic regression models.
* **Play-by-Play Dataset:** [NBA Scoring Plays (2015–2026)](#) *(replace `#` with the URL to your data source, e.g., `hoopR`, Kaggle, or NBA Stats)* — Regular-season scoring plays filtered to regulation periods (Q1–Q4).
* **Combinatorics Reference:** [On Card Guessing With Two Types of Cards](https://arxiv.org/pdf/2303.04609){: target="_blank"} — Theoretical background on sequential expectation bias when sampling without replacement.
