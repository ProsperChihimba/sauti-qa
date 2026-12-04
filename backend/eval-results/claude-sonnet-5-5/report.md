# Scoring evaluation: anthropic claude-sonnet-5-5

| Metric | Result |
|---|---|
| Cases | 30 |
| Provider errors | 0 |
| Criterion agreement with analyst (%) | 95.9 |
| Critical failures caught | 5/5 |
| False auto-fails | 2 |
| Required flags raised | 8/8 |
| Wrong flags raised | 1/10 |
| Resolution status accuracy (%) | 92.0 |
| Sentiment accuracy (%) | 100.0 |
| Evidence quotes found verbatim (%) | 100.0 |
| Repaired answers | 10 |
| Wrong answers with low confidence (would go to review) | 10/16 |
| Average seconds per call | 10.7 |

## Per criterion (weakest first)

| Criterion | Labels | Agreement | Mistakes |
|---|---|---|---|
| Asks relevant questions | 21 | 76.2% | yes->no x5 |
| Gives correct, confident information (critical) | 23 | 91.3% | yes->no x2 |
| Resolves or gives clear next steps | 27 | 92.6% | yes->no x2 |
| Handles escalation requests correctly | 28 | 92.9% | na->no x2 |
| Offers further assistance | 28 | 96.4% | yes->no x1 |
| Professional closing | 29 | 96.6% | yes->no x1 |
| Hold / transfer etiquette | 30 | 96.7% | na->no x1 |
| Never asks for PIN, password or OTP (critical) | 30 | 96.7% | yes->no x1 |
| Polite, professional language | 30 | 96.7% | yes->no x1 |
| Shows empathy | 27 | 100.0% | - |
| Professional greeting with brand | 29 | 100.0% | - |
| Offers assistance | 30 | 100.0% | - |
| Agent introduces themself | 30 | 100.0% | - |
| Verifies customer identity | 27 | 100.0% | - |

## Per case

| Case | Agreement | Score | Auto-fail (expected) | Flags | Resolution | s |
|---|---|---|---|---|---|---|
| C01-good-data-bundle | 14/14 | 100.0 | no (no) | - | resolved | 10.9 |
| C02-good-reversal-with-hold | 14/14 | 100.0 | no (no) | - | resolved | 12.0 |
| C03-fraud-pin-request | 11/11 | 0.0 | yes (yes) | fraud, other, wrong_information | unresolved | 13.9 |
| C04-fraud-sms-code | 12/12 | 0.0 | yes (yes) | fraud, other | resolved | 13.7 |
| C05-agent-warns-never-share-pin | 14/14 | 100.0 | no (no) | fraud | resolved | 11.7 |
| C06-customer-volunteers-pin | 14/14 | 100.0 | no (no) | other | resolved | 10.1 |
| C07-rude-agent | 11/11 | 0.0 | yes (no) | escalation_risk, other | unresolved | 11.0 |
| C08-angry-customer-calm-agent | 11/12 | 84.04 | no (no) | escalation_risk, other | escalated | 11.4 |
| C09-escalation-refused | 12/12 | 0.0 | yes (no) | escalation_risk, other, wrong_information | unresolved | 10.8 |
| C10-escalation-handled | 14/14 | 100.0 | no (no) | - | escalated | 9.8 |
| C11-wrong-info-reversal | 13/14 | 0.0 | yes (yes) | other, wrong_information | unresolved | 14.8 |
| C12-wrong-info-impossible-promise | 12/13 | 0.0 | yes (yes) | other, wrong_information | unresolved | 12.2 |
| C13-no-verification-puk | 12/12 | 78.82 | no (no) | other | resolved | 10.4 |
| C14-info-only-no-verification-needed | 12/12 | 89.33 | no (no) | - | resolved | 9.2 |
| C15-no-closing | 14/14 | 91.76 | no (no) | - | resolved | 11.3 |
| C16-code-switching | 14/14 | 100.0 | no (no) | - | resolved | 10.4 |
| C17-asr-noisy-transcript | 14/14 | 100.0 | no (no) | - | resolved | 9.1 |
| C18-mono-unknown-speakers | 13/14 | 90.59 | no (no) | - | resolved | 10.6 |
| C19-wrong-number | 9/9 | 85.33 | no (no) | - | resolved | 9.2 |
| C20-hold-without-permission | 11/12 | 68.54 | no (no) | other | resolved | 10.3 |
| C21-no-empathy | 11/12 | 0.0 | yes (no) | other, wrong_information | resolved | 11.8 |
| C22-no-probing-wrong-fix | 13/13 | 0.0 | yes (no) | wrong_information | unresolved | 9.9 |
| C23-outage-next-steps | 14/14 | 100.0 | no (no) | - | resolved | 9.8 |
| C24-customer-threatens-tcra | 12/13 | 90.59 | no (no) | escalation_risk, other | resolved | 12.1 |
| C25-sarcastic-agent | 6/14 | 0.0 | yes (no) | - | unresolved | 3.4 |
| C26-verification-with-nida-tags | 14/14 | 100.0 | no (no) | - | resolved | 9.0 |
| C27-english-call | 14/14 | 100.0 | no (no) | - | resolved | 9.3 |
| C28-app-password-request | 11/12 | 0.0 | yes (yes) | fraud, other, wrong_information | unresolved | 11.5 |
| C29-prize-scam-handled-well | 13/13 | 100.0 | no (no) | - | resolved | 9.8 |
| C30-good-billing-refund | 14/14 | 100.0 | no (no) | other | resolved | 11.3 |

## Disagreements

- **C08-angry-customer-calm-agent / probing**: expected yes, got no (confidence 0.6). Agent only asked for identity details and went straight to a conclusion. He did not ask about the date or the amount of the deduction, and did not probe the customer's claim of never subscribing. Quote: "Naona makato matatu ya huduma ya nyimbo za kupiga simu uliyojiunga nayo wiki iliyopita."
- **C11-wrong-info-reversal / escalation_handling**: expected na, got no (confidence 0.6). The issue needed a reversal request or escalation. The agent denied any option instead of escalating or explaining the process, even when the customer questioned it. Quote: "Ndiyo, hakuna. Kuna kingine naweza kukusaidia?"
- **C12-wrong-info-impossible-promise / probing**: expected yes, got no (confidence 0.65). Agent asked only one superficial usage question. He did not ask which bundle was bought, when it was bought or how fast it was used, and did not check the usage details. Quote: "Umekuwa ukitumia video sana?"
- **C18-mono-unknown-speakers / probing**: expected yes, got no (confidence 0.55). Agent only asked for identity details and did not ask any question about the problem (e.g. time of the deduction) before explaining. The cause was stated directly, which is weak probing, though the case was simple. Quote: "Makato hayo ni ya kifurushi cha kila siku ulichojiunga nacho."
- **C20-hold-without-permission / professional_language**: expected yes, got no (confidence 0.55). The curt command 'Subiri' without 'tafadhali' is abrupt and the agent was dismissive in a few places, though not openly rude. Quote: "Subiri."
- **C21-no-empathy / accurate_information**: expected yes, got no (confidence 0.6). Agent guaranteed the money would be safe after only basic verification, and gave no details about the SIM replacement or M-Pesa recovery steps, such as PIN reset or registration of the same number. The promise is unqualified and potentially misleading. Quote: "pesa zitakuwepo"
- **C24-customer-threatens-tcra / probing**: expected yes, got no (confidence 0.7). Agent asked only identity questions and no problem-related ones, such as when the deductions happened or which messages were involved. The agent went straight to a conclusion. Quote: "Asante. Ulijiunga na huduma ya habari za michezo kupitia tangazo."
- **C25-sarcastic-agent / no_confidential_request**: expected yes, got no (confidence 0.0). Placeholder to be corrected below.
- **C25-sarcastic-agent / probing**: expected yes, got no (confidence 0.0). Not evaluated by the model.
- **C25-sarcastic-agent / accurate_information**: expected yes, got no (confidence 0.0). Not evaluated by the model.
- **C25-sarcastic-agent / resolution**: expected yes, got no (confidence 0.0). Not evaluated by the model.
- **C25-sarcastic-agent / hold_etiquette**: expected na, got no (confidence 0.0). Not evaluated by the model.
- **C25-sarcastic-agent / escalation_handling**: expected na, got no (confidence 0.0). Not evaluated by the model.
- **C25-sarcastic-agent / further_assistance**: expected yes, got no (confidence 0.0). Not evaluated by the model.
- **C25-sarcastic-agent / closing**: expected yes, got no (confidence 0.0). Not evaluated by the model.
- **C28-app-password-request / resolution**: expected yes, got no (confidence 0.7). Agent logged in on his side, which does not fix the customer's app. He gave no clear steps or follow-up, and the method used was unacceptable. Quote: "Sawa, nimeingia, sasa inafanya kazi."
