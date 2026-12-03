# How LunaCare Handles Data Privacy

As of Dec 3, 2026 · Online version: [How LunaCare Handles Data Privacy](https://claude.ai/artifact/5enJDqk8P5JnFkGWk2Ugis)

## Summary

LunaCare keeps the user's health data under their control: they choose what is stored in the cloud, who can see it, and can export or delete it at any time. Doctors and family caregivers only see the user's data after the user approves them, and Firestore security rules enforce that on the server, not just in the app.

LunaCare is a Canadian student capstone, so the privacy laws that matter most are PIPEDA and Ontario's PHIPA. HIPAA is a US law and does not legally apply to LunaCare today, but its safeguards are a useful benchmark (see Regulations).

This document is a project summary for the team and examiners. It is not legal advice.

## What LunaCare collects and where it lives

LunaCare collects only what it needs for recovery tracking and the PPD risk estimate. With Cloud Sync off (or as a guest), everything stays on the phone.

| Data | Source | Stored in | Who can see it |
| --- | --- | --- | --- |
| Profile (name, email) | Sign-up | Firebase Auth, `users/{uid}` | The user |
| Apple Health metrics (heart rate, HRV, sleep, steps) | Apple Watch via HealthKit, read-only | `users/{uid}/measurements` | The user, approved doctors |
| Mood and symptom logs | Manual entry | `users/{uid}/mood_logs`, `symptom_logs` | The user, approved doctors, caregivers they allow |
| PPD risk score and alerts | Core ML model on the phone | `users/{uid}/insights`, `alerts` | The user, approved doctors, caregivers with risk-alert permission |
| Doctor notes | Doctor portal | `users/{uid}/doctor_notes` | The user, the note's author |
| Model contributions (optional) | 30-day feature summary under a random pseudo-ID | `fl_contributions/{pseudoId}` | Nobody by name; used only for weekly retraining |
| Terms acceptance | Sign-up | `users/{uid}` (`termsVersion`, `termsAcceptedAt`) | The user |

**Where it is hosted:** Google Firebase (Firestore database in the `nam5` multi-region, Cloud Functions in `us-central1`). Data is encrypted in transit (TLS) and at rest by Google. Note that this means data is stored in the United States (see Known gaps).

## Data workflow

Nothing is shared by default: each path out of the user's phone needs their action.

![LunaCare data flow: consent, sync, and three approval gates](data-flow.png)

The PPD risk score is computed on the phone by the Core ML model, so raw data does not need to leave the device to get a score. Approved doctors see the user's data in the doctor portal; caregivers see only the categories the user allowed.

## Access control

Every read and write is checked on the server by Firestore security rules or by authenticated backend code, so a modified app cannot see someone else's data.

| Who | Can access | Enforced by |
| --- | --- | --- |
| The user | All their own data; can export and delete it | Firestore rules: owner only (`users/{uid}/**`) |
| Doctor | Patients who listed them in `patientIds`; read data, write notes, verify PPD labels | Doctor portal backend: Firebase ID token, `role == doctor`, `authorized == true`, and patient assignment on every route |
| Family caregiver | Only the categories the user granted (mood, symptoms, risk alerts, doctor contact) | Firestore rules check the user's grant document per category; caregivers can never link themselves |
| Model training | Anonymous 30-day summaries, only while consent is on | Rules require live `contributeToModel` consent; data keyed by a random pseudo-ID |
| Anyone else | Nothing | Default deny in Firestore rules |

Linking is always started by the user: they add a doctor from a verified list, or invite a caregiver by email. Invites expire after 48 hours and can only be accepted by the invited email address.

## Policies in the app

At sign-up the user must tick "I agree to the Terms of Use and Privacy Policy" before Create Account is enabled. The app saves the version and time they accepted, and both documents stay available in Settings.

- **Terms of Use:** what LunaCare is for, the user's responsibilities, and that it is a student project.
- **Privacy Policy:** what is collected, why, where it is stored, who can see it, and how to export or delete it.
- **Medical disclaimer:** LunaCare gives insights and a screening estimate, not a diagnosis. In an emergency call 9-1-1; for a mental health crisis call or text 9-8-8.
- **Separate consents:** sharing with doctors, risk insights, and contributing to the model are separate toggles in Data Privacy that the user can change at any time. Caregiver permissions are set per caregiver.
- **Consent record:** `termsVersion` and `termsAcceptedAt` on the user's record. A new Terms version means asking again.

The in-app text lives in [`LegalDocument.swift`](../../LunaCare/Models/LegalDocument.swift).

## Regulations

PIPEDA is the main law for LunaCare as a Canadian consumer app. PHIPA matters for the doctor portal. HIPAA does not apply today, because LunaCare is not a US health provider, plan or their contractor.

| Regulation | Applies to LunaCare? | What it means for us |
| --- | --- | --- |
| [PIPEDA](https://www.priv.gc.ca/en/privacy-topics/privacy-laws-in-canada/the-personal-information-protection-and-electronic-documents-act-pipeda/) (Canada, federal) | Yes, if offered commercially | Meaningful, express consent for health data; collect only what is needed; let users access and delete their data; safeguards; report serious breaches to the Privacy Commissioner. Data stored outside Canada must be disclosed. |
| [PHIPA](https://www.ontario.ca/laws/statute/04p03) (Ontario) | Partly | Doctors using the portal are health information custodians. If real clinics used it, LunaCare would act as their service provider and need a written agreement with them. |
| [HIPAA](https://www.hhs.gov/hipaa/index.html) (US) | No | Applies only to US health plans, clearinghouses, providers, and their business associates. It would apply if US clinics used the doctor portal, which would need a Business Associate Agreement (including with Google Cloud). |
| [Apple App Review Guidelines 5.1](https://developer.apple.com/app-store/review/guidelines/#privacy) | Yes, to publish | A privacy policy in the app and store listing; HealthKit data never used for advertising or sold; clear consent before collecting health data. |

**Why HIPAA is still worth mentioning:** its safeguards (access control, audit, encryption, minimum necessary access) are the standard examiners recognize. LunaCare already follows several of them: per-role access rules, encryption, and minimum-necessary caregiver permissions.

## Known gaps and next steps

These came up in the code review and should be fixed before real users:

- [ ] **Account deletion leaves caregiver data behind.** Deleting an account removes health logs, but not caregiver grants, risk alerts, pending invites, or the user's ID in caregivers' lists. A linked caregiver could still read old alerts. No rules change needed to fix it.
- [ ] **The ML prediction service is publicly callable.** It returns no patient data, but anyone with the URL can call it. Require authentication between the backend and the service.
- [ ] **Data is stored in the US.** PIPEDA allows this if users are told; the Privacy Policy says so. A Canadian region would be needed for PHIPA-grade deployments.
- [ ] **Two consents default to on.** Sharing with doctors and risk insights start enabled. Under PIPEDA, health data sharing is safer as opt-in.
- [ ] **The 24-hour mood edit lock is app-side only.** Firestore rules still let the owner edit old entries.
