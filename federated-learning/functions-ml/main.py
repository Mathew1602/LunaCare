from firebase_admin import firestore, initialize_app, storage
from firebase_functions import firestore_fn, https_fn, options, scheduler_fn

BUCKET = "newlunacare.firebasestorage.app"

initialize_app()


@https_fn.on_request(region="us-central1", memory=options.MemoryOption.MB_256)
def hello_ml(req: https_fn.Request) -> https_fn.Response:
    return https_fn.Response("LunaCare FL functions online")


@firestore_fn.on_document_written(document="users/{uid}", region="us-central1",
                                  memory=options.MemoryOption.MB_256)
def build_training_sample(event: firestore_fn.Event[firestore_fn.Change]) -> None:
    from build_training_sample import delete_contributions, sync_sample, watched

    before = event.data.before.to_dict() if event.data.before and event.data.before.exists else {}
    after = event.data.after.to_dict() if event.data.after and event.data.after.exists else {}
    if watched(before) == watched(after):
        return
    pid = after.get("flPseudoId") or before.get("flPseudoId")
    if not pid:
        return
    db = firestore.client()
    action = sync_sample(db, pid, after)
    print(f"training_samples/{pid[:8]}…: {action}")
    if not (after.get("consent") or {}).get("contributeToModel", False):
        latest = db.collection("users").document(event.params["uid"]).get()
        if latest.exists and ((latest.to_dict().get("consent") or {}).get("contributeToModel", False)):
            return
        delete_contributions(db, pid)
        print(f"fl_contributions/{pid[:8]}…: deleted (opted out or user deleted)")


@https_fn.on_call(region="us-central1", memory=options.MemoryOption.MB_256)
def redeem_caregiver_invite(req: https_fn.CallableRequest) -> dict:
    from caregiver_invites import redeem

    if req.auth is None:
        raise https_fn.HttpsError(https_fn.FunctionsErrorCode.UNAUTHENTICATED, "Sign in to accept an invite.")
    email = req.auth.token.get("email", "")
    return redeem(firestore.client(), req.auth.uid, email)


@https_fn.on_call(region="us-central1", memory=options.MemoryOption.MB_256)
def list_doctors(req: https_fn.CallableRequest) -> dict:
    from doctor_directory import list_doctors as directory

    if req.auth is None:
        raise https_fn.HttpsError(https_fn.FunctionsErrorCode.UNAUTHENTICATED, "Sign in to see doctors.")
    return directory(firestore.client())


@https_fn.on_call(region="us-central1", memory=options.MemoryOption.MB_256)
def authorize_doctor(req: https_fn.CallableRequest) -> dict:
    from doctor_directory import authorize_doctor as authorize

    if req.auth is None:
        raise https_fn.HttpsError(https_fn.FunctionsErrorCode.UNAUTHENTICATED, "Sign in to share your data.")
    return authorize(firestore.client(), req.auth.uid, (req.data or {}).get("doctorId"))


# Gmail address + app password, set with `firebase functions:secrets:set SMTP_USER` / `SMTP_PASSWORD`.
@firestore_fn.on_document_created(document="invites/{code}", region="us-central1",
                                  memory=options.MemoryOption.MB_256,
                                  secrets=["SMTP_USER", "SMTP_PASSWORD"])
def send_caregiver_invite_email(event: firestore_fn.Event[firestore_fn.DocumentSnapshot]) -> None:
    import os

    from caregiver_invites import send_invite_email

    if event.data is None:
        return
    send_invite_email(firestore.client(), event.params["code"], event.data.to_dict() or {},
                      os.environ["SMTP_USER"], os.environ["SMTP_PASSWORD"])


@scheduler_fn.on_schedule(schedule="every sunday 03:00", timezone="America/Toronto",
                          region="us-central1", memory=options.MemoryOption.GB_2,
                          timeout_sec=1800)
def weekly_retrain(event: scheduler_fn.ScheduledEvent) -> None:
    from weekly_retrain import run_retrain

    result = run_retrain(firestore.client(), storage.bucket(BUCKET))
    print({k: v for k, v in result.items() if k != "trace"})
