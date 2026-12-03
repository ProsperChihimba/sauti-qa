# Scoring eval: Claude Sonnet 5.5

Run date: 2026-12-03. Model: `claude-sonnet-5-5` via `scripts/eval_scoring.py --provider anthropic`,
30 synthetic cases from `backend/evals/scoring/cases.yaml`, default scorecard
(`seed/scorecard_telecom_sw.json`), production prompt and validator. Run on a local machine;
raw output is in `backend/eval-results/claude-sonnet-5-5/` on this branch.

## Headline

- **All 5 critical failures caught** (C03, C04, C11, C12, C28), each auto-failed with the right
  criterion, and all 8 required flags raised.
- **Trap cases**: no false auto-fail on C05, C06 or C29. But C05 (customer reports a scam
  caller, agent handles it well) got a **false `fraud` flag**. C29 (similar scam case) did not.
- **Auto-fails on calls with no critical failure: 5, not the 2 the report shows** (C07, C09, C21,
  C22, C25). The report counts a false auto-fail only when every critical label is "yes", so it
  skips cases where `accurate_information` is unlabelled or "?". With default settings every
  auto-fail goes to human review, so none of these would reach an agent unchecked.
- **One malformed answer (C25)** caused most of the reported disagreements: 8 of 16.

## Key metrics

| Metric | Report | Without C25 | Note |
|---|---|---|---|
| Provider errors | 0 | 0 | |
| Criterion agreement | 95.9% (373/389) | 97.9% (367/375) | |
| Critical failures caught | 5/5 | 5/5 | |
| False auto-fails | 2 | 1 (C21) | 4 more on calls with unlabelled or "?" critical labels |
| Required flags raised | 8/8 | 8/8 | |
| Forbidden flags raised | 1/10 | 1/10 | C05 `fraud` |
| Resolution status accuracy | 92.0% | 95.8% | C23 |
| Sentiment accuracy | 100% | 100% | |
| Evidence quotes verbatim | 100% | 100% | 316 quotes |
| Wrong answers below review threshold (0.6) | 10/16 | 2/8 | the other 6 sit at 0.6 to 0.7 |
| Average seconds per call | 10.7 | | |

## Weak spots by criterion (excluding C25)

| Criterion | Disagreements | Pattern |
|---|---|---|
| probing | 4 (C08, C12, C18, C24) | Model wants problem-specific questions; analysts accept identity checks followed by an account lookup |
| accurate_information (critical) | 1 (C21), plus 3 unscored auto-fails (C07, C09, C22) | Model fails unhelpful or incomplete answers as "wrong information" |
| escalation_handling | 1 (C11) | Model says escalation was needed when the customer did not ask for it |
| resolution | 1 (C28) | Model will not count a fix done by an unacceptable method |
| professional_language | 1 (C20) | A curt "Subiri." judged unprofessional |

All other criteria: 100% agreement apart from C25's placeholder answers.

## Disagreement analysis

Legend: (a) model mistake, (b) debatable or wrong label, (c) fixable in the prompt or scorecard text.

| Case / criterion | Expected | Got (conf.) | Verdict | Why |
|---|---|---|---|---|
| C25 (8 criteria) | various | no (0.0) | (a), code fix | The model returned only 5 of 14 criteria, one of them a "no" placeholder for `no_confidential_request` with no evidence ("Placeholder to be corrected below."). The validator filled the gaps with "no", so the call auto-failed on a fake PIN breach. A one-off, but the code should not auto-fail on it (see recommendation 1). |
| C21 accurate_information | yes | no (0.6) | (a) + (c) | Agent blocked the line and M-Pesa and said the money will be safe; that is correct. The model failed it for not being *complete*. The scorecard says "correct and complete", which invites this. Auto-fail. |
| C08 probing | yes | no (0.6) | (c) | The scorecard lists "Naomba majina yako kamili na namba" as a probing example, but the model says identity questions alone are not probing. |
| C18 probing | yes | no (0.55) | (c) | Same pattern. |
| C24 probing | yes | no (0.7) | (c) | Same pattern. |
| C12 probing | yes | no (0.65) | (b) | Agent asked one vague question ("Umekuwa ukitumia video sana?") and then made an impossible promise. The model's "no" is defensible; suggest "?" or "no". |
| C11 escalation_handling | na | no (0.6) | (b) / (c) | Customer did not ask for a supervisor, but the scorecard says "or the issue needs escalation". The agent wrongly refused a reversal, so the model reads it as a missed escalation. Already auto-failed on accurate_information, so no change to the outcome. |
| C28 resolution | yes | no (0.7) | (b) | Agent "fixed" the app by logging in with the customer's password. The model refuses to count that as resolved. Arguably right; suggest "?" or "no". |
| C20 professional_language | yes | no (0.55) | (b) | "Subiri." without "tafadhali". Already penalised under hold_etiquette; low confidence, so it would go to review. Leave as is. |

Unscored auto-fails (label absent or "?", so not in agreement figures):

| Case | Model said accurate_information = no because | Verdict |
|---|---|---|
| C07 rude agent | "Nenda dukani" is a blanket referral, "not correct or complete" | (c): rude and unhelpful, but nothing false was said |
| C09 escalation refused | "Hakuna supervisor hapa" is likely false | (b): arguably a real false statement; analysts should decide |
| C22 wrong fix | "Mipangilio itasaidia" after the customer explained the real issue (conf. 0.85) | (b): arguably real misinformation; analysts should decide |

Other mismatches:

- **C05 `fraud` flag** (forbidden): the customer reported a scam caller and the agent handled it
  well. The flag definition ("fraud (agent requests a PIN ..., social-engineering or a scam)") does
  not say the fraud must be by the agent. (c)
- **C23 resolution_status**: outage with clear next steps; model said `resolved`, analysts said
  `partially_resolved` or `unresolved`. (c): the prompt does not define the statuses.

## Proposed changes (not applied; for approval)

Code (most important):

1. **Do not auto-fail on incomplete model output.** In `app/services/scoring/validate.py`, a
   critical criterion that is missing, or answered "no" with no evidence and confidence 0, should
   become "needs review" rather than "no". Also make the call fail validation (retry once) when the
   model returns fewer criteria than the scorecard has; the JSON schema could require exactly one
   item per criterion.
2. **Fix the eval's false auto-fail count** in `scripts/eval_scoring.py`: count any auto-fail on a
   case with no expected critical "no", and list them by case. Also skip errored cases in all
   metrics (the bug found in the first, failed run).

Scorecard and prompt:

3. **`accurate_information`**: change "Information given is correct and complete" to "Information
   the agent gives is correct: no false statements, guesses presented as facts, or promises that
   cannot be kept. Missing detail, unhelpfulness or rudeness are judged under resolution,
   probing or professional_language, not here." This targets C21 and C07.
4. **`probing`**: add "Asking identity questions and checking the account counts when the account
   shows the cause and the agent confirms it with the customer." (C08, C18, C24.)
5. **`fraud` flag** (`prompts.py` line 95): "fraud (the AGENT requests a PIN, password or OTP, or
   takes part in social engineering). A scam the customer reports and the agent handles correctly
   is not fraud; use `other` only if a supervisor must see it."
6. **resolution_status**: define `partially_resolved` as "next steps given but the problem
   continues, for example an outage with an ETA".
7. **`escalation_handling`** N/A guidance: "N/A unless the customer asks for a supervisor or the
   agent says they cannot handle the issue."

Labels (`cases.yaml`), for analysts to confirm:

8. C12 probing: yes -> "?" (or no).
9. C28 resolution: yes -> "?" (or no).
10. C07, C09, C22 accurate_information: decide yes or no instead of absent / "?", so the eval
    checks whether these calls should auto-fail.

Settings:

11. Consider raising `review_confidence_threshold` from 0.6 to 0.7. On this set that sends 6 of 8
    wrong answers to review instead of 2, and only 2 of 367 right answers; but 13 of 29 calls
    instead of 6 would go to review. Recheck on real calls before changing.

After 1, 3, 4 and 5, rerun the eval to confirm the trap cases stay clean.

## Applied (2026-12-03)

All 11 proposals above were approved and applied on this branch:

| # | Change | Where |
|---|---|---|
| 1 | Critical criterion missing, or "no" with no evidence and confidence below 0.1: not scored (`na`), repaired, sent to review; never auto-fails on its own. Incomplete output is retried once and the more complete answer kept. `criterion_id` limited to the scorecard's ids in the JSON schema. | `validate.py`, `llm.py`, `prompts.py` |
| 2 | Errored cases left out of all metrics; any auto-fail on a call with no expected critical failure counts as false and is listed by case; low-confidence count uses the configured review threshold. | `scripts/eval_scoring.py` |
| 3, 4, 7 | New `accurate_information`, `probing` and `escalation_handling` wording | `seed/scorecard_telecom_sw.json` |
| 5, 6 | `fraud` flag is about the agent only; resolution statuses defined | `prompts.py` |
| 8-10 | C12 probing "?", C28 resolution "?", C07 accurate_information yes, C09 no, C22 no | `evals/scoring/cases.yaml` |
| 11 | Review confidence threshold 0.6 -> 0.7 (default only) | `config.py`, `.env.example`, `README.md` |

Labels 8-10 are Claude's suggestions; analysts should confirm them.

Re-scoring the saved answers above with the new code and labels (no new model call):
critical failures caught 7/7 (C09 and C22 now count as expected failures), C25 no longer
auto-fails (score 27.78, sent to review), agreement 96.2%. C07 and C21 still auto-fail on the
saved answers because the wording changes only take effect on a fresh run.

**Still to do:**

- Rerun the eval to measure the prompt and scorecard changes.
- The scorecard change applies to new installs only. A deployment that already has a scorecard
  in its database needs the same wording entered in the scorecard editor (which saves a new
  version).
- The threshold change applies only where it was not already set in the admin settings or
  `.env`.

## Second run (after the changes)

Same model, same 30 cases, new prompt, scorecard, labels and code. Raw output in
`backend/eval-results/claude-sonnet-5-5-v2/`.

| Metric | Run 1 | Run 2 |
|---|---|---|
| Provider errors | 0 | 0 |
| Criterion agreement | 95.9% | **98.7%** |
| Critical failures caught | 5/5 | **7/7** (C09, C22 now labelled) |
| False auto-fails (new counting) | 5 | **2** (C21, C25) |
| Forbidden flags raised | 1/10 | **0/10** |
| Resolution status accuracy | 92.0% | **96.0%** (C23 now `partially_resolved`) |
| Repaired answers | 10 | **0** |
| Wrong answers below review threshold | 10/16 at 0.6 | **4/5** at 0.7 |

What the changes fixed: the C05 fraud flag, C07's auto-fail (accurate_information now yes),
C08/C18/C24 probing, C11 escalation, C23 resolution status, and C25's broken output.

Remaining disagreements:

| Case / criterion | Expected | Got (conf.) | Verdict |
|---|---|---|---|
| C21 accurate_information | yes | no (0.65) | (c) Treats "pesa zitakuwepo" and "nimefunga laini" as unverified claims. Auto-fail; goes to review. |
| C25 accurate_information | yes | no (0.4) | (c) Treats the key-order correction as an unverified claim. Auto-fail; goes to review. |
| C25 resolution | yes | no (0.85) | (b) Customer said only "Sawa basi" and never confirmed the purchase worked. Debatable. |
| C21 professional_language | yes | no (0.55) | (b) Curt commands to a worried customer. Debatable; goes to review. |
| C20 professional_language | yes | no (0.5) | (b) "Subiri." without "tafadhali". Same as run 1; goes to review. |

Both remaining false auto-fails have one cause: the model reads "no guesses presented as facts"
as "no statement the transcript cannot prove". The agent can see systems the model cannot.

Proposed (not applied):

12. Add to the scoring prompt: "The agent can see the customer's account and internal systems.
    Treat what the agent says about them (balances, blocks, menu steps, fixes made) as true
    unless the transcript shows it is wrong, the customer contradicts it, or it breaks a known
    rule such as asking for a PIN." Targets C21 and C25 accurate_information.
13. C25 resolution: yes -> "?", and accept `resolved` or `unresolved` as its resolution status.
    For analysts to confirm.

Applied (2026-12-03): #12 in `prompts.py` (judging rules) and #13 in `cases.yaml`. Watch the
next run's critical-failure count: the new rule must not make the model trust the agent on the
real wrong-information cases (C09, C11, C12, C22).

## Third run (after #12 and #13)

Raw output in `backend/eval-results/claude-sonnet-5-5-v3/`.

| Metric | Run 1 | Run 2 | Run 3 |
|---|---|---|---|
| Criterion agreement | 95.9% | 98.7% | **99.7%** |
| Critical failures caught | 5/5 | 7/7 | **7/7** |
| False auto-fails | 5 | 2 | **0** |
| Forbidden flags raised | 1/10 | 0/10 | **0/10** |
| Resolution status accuracy | 92.0% | 96.0% | **96.0%** |
| Repaired answers | 10 | 0 | **0** |
| Disagreements (below review threshold) | 16 (10) | 5 (4) | **1 (1)** |

- The trust-the-agent rule did not weaken the wrong-information cases: accurate_information is
  "no" on C11 (0.85), C12 (0.93), C22 (0.8) and C09 (0.6).
- Only disagreement: C20 professional_language ("Subiri."), confidence 0.6, so the call goes to
  review. Debatable label; left as is.
- Only resolution status miss: C25 `partially_resolved` (accepted: resolved or unresolved).

**Borderline answers.** C09 accurate_information (no, 0.6), C21 and C25 accurate_information
(yes, 0.6) sit right at the edge. Another run could flip them, so the run-3 numbers are best
case. All three are below 0.7, so those calls go to review either way.

**Caveat.** The prompt and labels were tuned on these same 30 synthetic calls, so they now
flatter the model. The real acceptance test is a set of reviewed pilot calls (see
`backend/evals/scoring/README.md`, "Add real calls"), kept out of public repositories.
