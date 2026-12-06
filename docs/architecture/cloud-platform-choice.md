# Why LunaCare Uses Firebase and Cloud Run Instead of AWS

As of Dec 6, 2026 · Online version: [Why LunaCare Uses Firebase and Cloud Run Instead of AWS](https://claude.ai/artifact/L5hafZTXHqHrnextJFWFFu)

## Summary

LunaCare runs on Firebase and Google Cloud Run because one Google project gives a small student team sign-in, an offline-first database, server-side access rules, Python functions and a scale-to-zero ML container, all free at capstone scale. AWS offers the same building blocks, but as separate services (Cognito, AppSync, DynamoDB, Lambda) that the team would have to wire and secure itself.

The main costs of this choice are lock-in to Firestore and data stored in the US. Neither is a reason to switch today.

## What LunaCare runs in the cloud

Everything runs in one Google Cloud project, managed through Firebase. There is no AWS account and no server the team maintains.

| Part | Service | What it does in LunaCare |
| --- | --- | --- |
| Sign-in | Firebase Authentication | Accounts for mothers, caregivers and doctors; ID tokens checked by every backend call |
| Database | Cloud Firestore (`nam5`) | Profiles, mood and symptom logs, measurements, alerts, caregiver grants, invites; security rules enforce who reads what |
| Backend logic | Cloud Functions for Firebase (Python 3.11, `us-central1`) | Caregiver invite emails and redemption, doctor directory and authorization, training-sample builder, weekly model retrain on a schedule |
| Doctor Portal | Firebase Hosting + Express backend | React web app for doctors, served from the same project |
| ML prediction | Google Cloud Run | Containerized Python service that loads the published XGBoost model and returns a PPD risk score |
| Files and secrets | Cloud Storage, Secret Manager | Published model files; SMTP credentials for invite emails |

The iOS app talks to Firebase directly through the Firebase iOS SDK. The ML service is the only part deployed outside the Firebase CLI.

## Why Firebase

Firebase gives a small student team sign-in, a database, security and backend code in one SDK, with no servers to run. Each point below maps to a LunaCare feature.

- **Offline-first iOS sync.** The [Firestore Apple SDK caches data on disk by default](https://firebase.google.com/docs/firestore/manage-data/enable-offline), so mood and symptom logs save instantly and sync when the phone is back online. Mothers log at night and on the go, so this matters.
- **Security rules instead of an API layer.** The app reads and writes Firestore directly. [Security rules](https://firebase.google.com/docs/firestore) on the server decide who sees what: owner-only data, caregiver grants per category, and consent-gated model contributions. Without them we would have to build and secure a REST API for every screen.
- **Auth tied to the data.** Firebase Authentication issues the ID token that the rules, Cloud Functions and the Doctor Portal backend all check. One identity covers mothers, caregivers and doctors.
- **Event-driven backend in Python.** [Cloud Functions for Firebase](https://firebase.google.com/docs/functions/version-comparison) run on document writes (invite emails, training samples), on a schedule (weekly retrain, Sundays 03:00 Toronto time) and as callables (list doctors, authorize a doctor). The ML team writes them in the same Python used for XGBoost.
- **One CLI, one project.** `firebase deploy` ships rules, functions and the Doctor Portal hosting. The local emulators (Auth, Firestore, Functions, Storage) let us test rules without touching live data.
- **Free to start.** The [Spark plan includes 50,000 Firestore reads and 20,000 writes per day](https://firebase.google.com/docs/projects/billing/firebase-pricing-plans). Usage under those quotas stays free on the pay-as-you-go Blaze plan, which Cloud Functions require.

## Why Cloud Run for the ML service

The prediction service is a container on Cloud Run because it needs more than a function gives, yet it should cost nothing when idle.

- **Any container, any library.** The service loads the published XGBoost model with pandas, NumPy and scikit-learn. A container fixes those versions so the model the doctors see matches the one we trained.
- **Scales to zero.** With request-based billing, [Cloud Run charges nothing while no request is running](https://cloud.google.com/run/pricing). The free tier covers 180,000 vCPU-seconds and 2 million requests a month, far above capstone traffic.
- **Same platform as our functions.** [Firebase's 2nd gen Cloud Functions are themselves deployed as Cloud Run services](https://firebase.google.com/docs/functions/version-comparison). The ML service and the functions share one project, one IAM model, one set of logs and one bill.
- **Close to the data.** Model files sit in Cloud Storage and metadata in Firestore in the same project, so the service reads the latest model without cross-cloud credentials.

## How AWS compares

AWS can do everything LunaCare needs, but it takes more separate services, wired together by the team. Firebase ships the same pieces as one product.

| Need | Google (what we use) | AWS equivalent | Difference for LunaCare |
| --- | --- | --- | --- |
| Sign-in | Firebase Authentication | Amazon Cognito | Comparable; Firebase tokens are checked directly by Firestore rules |
| Database with offline iOS sync | Firestore, offline cache on by default | DynamoDB behind AppSync, with [Amplify DataStore](https://aws.amazon.com/blogs/mobile/building-offline-first-applications-with-aws-amplify-datastore-part-1/) for offline sync | AWS needs three services and a GraphQL schema to match one Firestore SDK |
| Per-user access rules | Firestore security rules | IAM policies, AppSync resolvers or Lambda authorizers | Caregiver per-category grants are one rules file on Firebase; on AWS they become resolver code |
| Event and scheduled functions | Cloud Functions for Firebase (Python) | AWS Lambda + EventBridge | Comparable; [Lambda gives 1 million free requests a month](https://aws.amazon.com/free/serverless/) |
| ML container | Cloud Run, scales to zero | Lambda container image, or ECS Fargate (always on) | Cloud Run runs any HTTP container with no load balancer to set up |
| Web hosting | Firebase Hosting | Amplify Hosting or S3 + CloudFront | Comparable |
| Free start | Spark plan quotas, no expiry | [$100–$200 in credits on a 6-month Free plan](https://aws.amazon.com/about-aws/whats-new/2025/07/aws-free-tier-credits-month-free-plan/) | Firebase's free quotas do not run out after 6 months |

The biggest gap is the database. Firestore's rules plus offline cache are the core of LunaCare's privacy model and its offline logging; rebuilding them on AWS would be the bulk of a migration.

## Trade-offs and when AWS would make sense

The choice fits a capstone; it has costs that would matter for a real clinical launch.

- **Lock-in.** Firestore's data model, rules and SDK have no drop-in replacement. Moving would mean rewriting the repositories in the iOS app and the rules. The Cloud Run service is a plain container and would move easily.
- **Data location.** LunaCare's Firestore is in `nam5` (United States). Google offers [Montréal (`northamerica-northeast1`) and Toronto (`northamerica-northeast2`)](https://firebase.google.com/docs/firestore/locations), but the default database's location cannot be changed after creation, so a Canadian deployment needs a new project. AWS also has Canadian regions, so this is not a reason to switch.
- **HIPAA.** Google's BAA covers only [listed services](https://cloud.google.com/terms/hipaa-baa); several Firebase products (Authentication among them) need checking before storing US patient data. AWS has a similar covered-services list. HIPAA does not apply to LunaCare today (see [How LunaCare Handles Data Privacy](../privacy/data-privacy.md)).
- **Cost at scale.** Firestore bills per document read. A busy Doctor Portal reading many patient logs could cost more than DynamoDB with careful design. At capstone scale both are free.

AWS would make sense if LunaCare joined an organization already on AWS, needed AWS-only health services, or outgrew Firestore's per-read pricing. None of these apply today.

## Sources

- [Firestore: access data offline](https://firebase.google.com/docs/firestore/manage-data/enable-offline)
- [Firebase pricing plans](https://firebase.google.com/docs/projects/billing/firebase-pricing-plans)
- [Cloud Functions for Firebase: version comparison](https://firebase.google.com/docs/functions/version-comparison)
- [Cloud Run pricing](https://cloud.google.com/run/pricing)
- [Cloud Firestore locations](https://firebase.google.com/docs/firestore/locations)
- [Google Cloud HIPAA BAA](https://cloud.google.com/terms/hipaa-baa)
- [AWS: offline-first apps with Amplify DataStore](https://aws.amazon.com/blogs/mobile/building-offline-first-applications-with-aws-amplify-datastore-part-1/)
- [AWS Free Tier: serverless](https://aws.amazon.com/free/serverless/)
- [AWS Free Tier credits and 6-month Free plan](https://aws.amazon.com/about-aws/whats-new/2025/07/aws-free-tier-credits-month-free-plan/)
- LunaCare repo: `README.md`, `federated-learning/firebase.json`, `federated-learning/functions-ml/main.py`
