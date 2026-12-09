# Testing in LunaCare

LunaCare has two kinds of tests in the iOS project and two in the backend. None of them ship inside the app, so a failing test never breaks the iOS or watch app.

## iOS tests

Both targets run from the **LunaCare** scheme. Pick an iPhone simulator with iOS 18.5 or later and press **⌘U**. Results show in the Test navigator (⌘6).

| Target | Kind | What it checks |
| --- | --- | --- |
| `LunaCareTests` | Unit tests (Swift Testing) | App logic, without opening the app |
| `LunaCareUITests` | UI tests (XCTest) | The app launches, and how long launch takes (Xcode's starter tests) |

### Unit tests

| Suite | What it checks |
| --- | --- |
| `MoodTests` | Each mood maps to its chart level (Angry 1 to Ecstatic 5); scores stored in Firestore turn back into the right mood; unknown scores become Okay |
| `EditLockTests` | A mood logged 1 hour ago can be edited; one logged 25 hours ago is locked |
| `DemoDataFilterTests` | Seed documents (`seed-` IDs or source `seed`) are detected, so demo data stays out of the risk score |
| `LegalDocumentTests` | The Terms of Use and Privacy Policy each have a title and sections |

## Backend tests

These live in `federated-learning/tests/` and cover the ML pipeline and the security rules.

| File | What it checks |
| --- | --- |
| `test_weekly_retrain.py` | Training data, the quality gate before a new model goes live, Core ML matching XGBoost, safe model publishing |
| `test_trigger_emulator.py` | Training-sample lifecycle and the retrain lock (needs the Firebase emulator) |
| `test_scheduler_entry.py` | The weekly schedule time |
| `rules/rules.test.mjs` | Firestore and Storage rules: users cannot set their own PPD label or read others' data; model data stays private |

Run the Python tests with `pytest tests` from `federated-learning/`; the emulator tests are skipped unless the Firestore emulator is running. Run the rules tests with `npm test` from `federated-learning/tests/rules/`, with the Firebase emulator running.

## Not covered yet

- View models that load data from Firestore
- The caregiver invite and doctor directory Cloud Functions
- Security rules for caregiver grants and invites
- Real UI flows such as sign-up and logging a mood
