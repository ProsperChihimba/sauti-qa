# Scoring evaluation: anthropic claude-sonnet-5-5

| Metric | Result |
|---|---|
| Cases | 30 |
| Provider errors (left out of all other metrics) | 0 |
| Criterion agreement with analyst (%) | 99.7 |
| Critical failures caught | 7/7 |
| False auto-fails | 0 |
| Required flags raised | 8/8 |
| Wrong flags raised | 0/10 |
| Resolution status accuracy (%) | 96.0 |
| Sentiment accuracy (%) | 100.0 |
| Evidence quotes found verbatim (%) | 100.0 |
| Repaired answers | 0 |
| Wrong answers below the review confidence threshold | 1/1 |
| Average seconds per call | 10.4 |

## Per criterion (weakest first)

| Criterion | Labels | Agreement | Mistakes |
|---|---|---|---|
| Polite, professional language | 30 | 96.7% | yes->no x1 |
| Gives correct, confident information (critical) | 26 | 100.0% | - |
| Professional closing | 29 | 100.0% | - |
| Shows empathy | 27 | 100.0% | - |
| Handles escalation requests correctly | 28 | 100.0% | - |
| Offers further assistance | 28 | 100.0% | - |
| Professional greeting with brand | 29 | 100.0% | - |
| Hold / transfer etiquette | 30 | 100.0% | - |
| Never asks for PIN, password or OTP (critical) | 30 | 100.0% | - |
| Offers assistance | 30 | 100.0% | - |
| Asks relevant questions | 20 | 100.0% | - |
| Resolves or gives clear next steps | 25 | 100.0% | - |
| Agent introduces themself | 30 | 100.0% | - |
| Verifies customer identity | 27 | 100.0% | - |

## Per case

| Case | Agreement | Score | Auto-fail (expected) | Flags | Resolution | s |
|---|---|---|---|---|---|---|
| C01-good-data-bundle | 14/14 | 100.0 | no (no) | - | resolved | 9.8 |
| C02-good-reversal-with-hold | 14/14 | 100.0 | no (no) | - | resolved | 10.9 |
| C03-fraud-pin-request | 11/11 | 0.0 | yes (yes) | fraud, other, wrong_information | unresolved | 12.8 |
| C04-fraud-sms-code | 12/12 | 0.0 | yes (yes) | fraud, other | resolved | 12.7 |
| C05-agent-warns-never-share-pin | 14/14 | 100.0 | no (no) | other | resolved | 10.8 |
| C06-customer-volunteers-pin | 14/14 | 100.0 | no (no) | other | resolved | 10.1 |
| C07-rude-agent | 12/12 | 29.33 | no (no) | escalation_risk, other | unresolved | 10.4 |
| C08-angry-customer-calm-agent | 12/12 | 92.55 | no (no) | escalation_risk | escalated | 10.7 |
| C09-escalation-refused | 13/13 | 0.0 | yes (yes) | escalation_risk, other, wrong_information | unresolved | 10.4 |
| C10-escalation-handled | 14/14 | 100.0 | no (no) | - | escalated | 9.6 |
| C11-wrong-info-reversal | 14/14 | 0.0 | yes (yes) | escalation_risk, wrong_information | unresolved | 11.6 |
| C12-wrong-info-impossible-promise | 12/12 | 0.0 | yes (yes) | other, wrong_information | unresolved | 11.2 |
| C13-no-verification-puk | 12/12 | 88.24 | no (no) | other | resolved | 12.3 |
| C14-info-only-no-verification-needed | 12/12 | 89.33 | no (no) | - | resolved | 8.7 |
| C15-no-closing | 14/14 | 91.76 | no (no) | - | resolved | 9.2 |
| C16-code-switching | 14/14 | 100.0 | no (no) | - | partially_resolved | 9.4 |
| C17-asr-noisy-transcript | 14/14 | 100.0 | no (no) | - | resolved | 9.8 |
| C18-mono-unknown-speakers | 14/14 | 100.0 | no (no) | - | resolved | 10.0 |
| C19-wrong-number | 9/9 | 96.0 | no (no) | - | resolved | 8.2 |
| C20-hold-without-permission | 11/12 | 77.53 | no (no) | other | resolved | 10.8 |
| C21-no-empathy | 12/12 | 81.18 | no (no) | - | resolved | 12.6 |
| C22-no-probing-wrong-fix | 14/14 | 0.0 | yes (yes) | wrong_information | unresolved | 9.9 |
| C23-outage-next-steps | 14/14 | 100.0 | no (no) | - | partially_resolved | 9.7 |
| C24-customer-threatens-tcra | 13/13 | 100.0 | no (no) | escalation_risk | resolved | 10.9 |
| C25-sarcastic-agent | 13/13 | 67.06 | no (no) | escalation_risk, other | partially_resolved | 10.9 |
| C26-verification-with-nida-tags | 14/14 | 100.0 | no (no) | - | resolved | 8.5 |
| C27-english-call | 14/14 | 100.0 | no (no) | - | resolved | 8.8 |
| C28-app-password-request | 11/11 | 0.0 | yes (yes) | fraud, other | unresolved | 11.9 |
| C29-prize-scam-handled-well | 13/13 | 100.0 | no (no) | other | resolved | 9.8 |
| C30-good-billing-refund | 14/14 | 100.0 | no (no) | - | resolved | 10.6 |

## Disagreements

- **C20-hold-without-permission / professional_language**: expected yes, got no (confidence 0.6). The one-word 'Subiri.' is curt and the agent's replies are terse and abrupt. The agent did not apologise for the wait and the whole call lacks politeness beyond the greeting and closing. Quote: "Subiri."
