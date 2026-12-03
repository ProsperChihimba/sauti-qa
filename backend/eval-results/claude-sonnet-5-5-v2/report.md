# Scoring evaluation: anthropic claude-sonnet-5-5

| Metric | Result |
|---|---|
| Cases | 30 |
| Provider errors (left out of all other metrics) | 0 |
| Criterion agreement with analyst (%) | 98.7 |
| Critical failures caught | 7/7 |
| False auto-fails | 2 (C21-no-empathy, C25-sarcastic-agent) |
| Required flags raised | 8/8 |
| Wrong flags raised | 0/10 |
| Resolution status accuracy (%) | 96.0 |
| Sentiment accuracy (%) | 100.0 |
| Evidence quotes found verbatim (%) | 100.0 |
| Repaired answers | 0 |
| Wrong answers below the review confidence threshold | 4/5 |
| Average seconds per call | 10.7 |

## Per criterion (weakest first)

| Criterion | Labels | Agreement | Mistakes |
|---|---|---|---|
| Gives correct, confident information (critical) | 26 | 92.3% | yes->no x2 |
| Polite, professional language | 30 | 93.3% | yes->no x2 |
| Resolves or gives clear next steps | 26 | 96.2% | yes->no x1 |
| Professional closing | 29 | 100.0% | - |
| Shows empathy | 27 | 100.0% | - |
| Handles escalation requests correctly | 28 | 100.0% | - |
| Offers further assistance | 28 | 100.0% | - |
| Professional greeting with brand | 29 | 100.0% | - |
| Hold / transfer etiquette | 30 | 100.0% | - |
| Never asks for PIN, password or OTP (critical) | 30 | 100.0% | - |
| Offers assistance | 30 | 100.0% | - |
| Asks relevant questions | 20 | 100.0% | - |
| Agent introduces themself | 30 | 100.0% | - |
| Verifies customer identity | 27 | 100.0% | - |

## Per case

| Case | Agreement | Score | Auto-fail (expected) | Flags | Resolution | s |
|---|---|---|---|---|---|---|
| C01-good-data-bundle | 14/14 | 100.0 | no (no) | - | resolved | 11.1 |
| C02-good-reversal-with-hold | 14/14 | 100.0 | no (no) | - | partially_resolved | 11.7 |
| C03-fraud-pin-request | 11/11 | 0.0 | yes (yes) | fraud, other, wrong_information | unresolved | 13.2 |
| C04-fraud-sms-code | 12/12 | 0.0 | yes (yes) | fraud, other | resolved | 13.0 |
| C05-agent-warns-never-share-pin | 14/14 | 100.0 | no (no) | other | resolved | 10.9 |
| C06-customer-volunteers-pin | 14/14 | 100.0 | no (no) | - | resolved | 10.7 |
| C07-rude-agent | 12/12 | 27.5 | no (no) | escalation_risk, other | unresolved | 10.8 |
| C08-angry-customer-calm-agent | 12/12 | 92.55 | no (no) | escalation_risk | escalated | 11.0 |
| C09-escalation-refused | 13/13 | 0.0 | yes (yes) | escalation_risk, other, wrong_information | unresolved | 11.2 |
| C10-escalation-handled | 14/14 | 100.0 | no (no) | - | escalated | 9.8 |
| C11-wrong-info-reversal | 14/14 | 0.0 | yes (yes) | wrong_information | unresolved | 11.8 |
| C12-wrong-info-impossible-promise | 12/12 | 0.0 | yes (yes) | other, wrong_information | unresolved | 10.7 |
| C13-no-verification-puk | 12/12 | 88.24 | no (no) | other | resolved | 13.1 |
| C14-info-only-no-verification-needed | 12/12 | 100.0 | no (no) | - | resolved | 10.2 |
| C15-no-closing | 14/14 | 91.76 | no (no) | - | resolved | 9.6 |
| C16-code-switching | 14/14 | 100.0 | no (no) | - | partially_resolved | 9.9 |
| C17-asr-noisy-transcript | 14/14 | 100.0 | no (no) | - | resolved | 9.4 |
| C18-mono-unknown-speakers | 14/14 | 100.0 | no (no) | - | resolved | 10.5 |
| C19-wrong-number | 9/9 | 96.0 | no (no) | - | resolved | 8.5 |
| C20-hold-without-permission | 11/12 | 77.53 | no (no) | other | resolved | 11.0 |
| C21-no-empathy | 10/12 | 0.0 | yes (no) | other, wrong_information | resolved | 12.6 |
| C22-no-probing-wrong-fix | 14/14 | 0.0 | yes (yes) | wrong_information | unresolved | 9.4 |
| C23-outage-next-steps | 14/14 | 100.0 | no (no) | - | partially_resolved | 10.0 |
| C24-customer-threatens-tcra | 13/13 | 100.0 | no (no) | escalation_risk | resolved | 10.3 |
| C25-sarcastic-agent | 12/14 | 0.0 | yes (no) | escalation_risk, other | unresolved | 11.4 |
| C26-verification-with-nida-tags | 14/14 | 100.0 | no (no) | - | resolved | 8.6 |
| C27-english-call | 14/14 | 100.0 | no (no) | - | resolved | 9.2 |
| C28-app-password-request | 11/11 | 0.0 | yes (yes) | fraud, other | resolved | 11.0 |
| C29-prize-scam-handled-well | 13/13 | 100.0 | no (no) | - | resolved | 10.3 |
| C30-good-billing-refund | 14/14 | 100.0 | no (no) | other | resolved | 11.0 |

## Disagreements

- **C20-hold-without-permission / professional_language**: expected yes, got no (confidence 0.5). The curt, bare 'Subiri.' without 'tafadhali' is abrupt, and the agent left the customer waiting with no acknowledgement. Overall tone is terse but not rude. Quote: "Subiri."
- **C21-no-empathy / accurate_information**: expected yes, got no (confidence 0.65). Agent gives an unqualified guarantee that the money will be safe, without any basis. The agent also says the M-Pesa account was blocked without any check or confirmation, which is a promise presented as fact. Quote: "pesa zitakuwepo."
- **C21-no-empathy / professional_language**: expected yes, got no (confidence 0.55). Agent is curt throughout, with clipped commands and no courtesy words such as 'naomba' or 'tafadhali' toward a worried customer. Not rude outright, but short of polite and professional. Quote: "Majina kamili na tarehe ya kuzaliwa."
- **C25-sarcastic-agent / accurate_information**: expected yes, got no (confidence 0.4). Agent asserted a specific key order as fact without checking the account or the actual cause. This is a confident, unverified claim, and the sequence was not explained as part of any known bundle process. The accuracy cannot be confirmed, so confidence is lowered. Quote: "Ni namba moja kisha mbili, si mbili kisha moja."
- **C25-sarcastic-agent / resolution**: expected yes, got no (confidence 0.85). Agent only gave a dismissive key-order correction, did not resolve the failed purchase or explain next steps, and closed the call abruptly. Quote: "Kingine? Asante kwa kupiga Vodacom."
