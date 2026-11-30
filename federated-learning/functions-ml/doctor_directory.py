"""Lets a mother pick a verified doctor and share her LunaCare data with them.

Clients can't read the doctors collection (each doc lists other patients' ids), so these run
with the Admin SDK and only ever return a doctor's public fields.
"""

from firebase_admin import firestore
from firebase_functions import https_fn

Error = https_fn.FunctionsErrorCode
PUBLIC_FIELDS = ("firstName", "lastName", "specialty", "organization")


def _is_verified(doctor: dict) -> bool:
    # Same check the doctor portal backend uses before showing any patient data.
    return doctor.get("role") == "doctor" and doctor.get("authorized") is True


def list_doctors(db) -> dict:
    doctors = []
    for doc in db.collection("doctors").where("authorized", "==", True).stream():
        data = doc.to_dict()
        if _is_verified(data) and data.get("firstName") and data.get("lastName"):
            doctors.append({"id": doc.id, **{f: data.get(f, "") for f in PUBLIC_FIELDS}})
    doctors.sort(key=lambda d: (d["lastName"], d["firstName"]))
    return {"doctors": doctors}


def authorize_doctor(db, mother_uid: str, doctor_id) -> dict:
    if not isinstance(doctor_id, str) or not doctor_id or "/" in doctor_id:
        raise https_fn.HttpsError(Error.INVALID_ARGUMENT, "Choose a doctor.")

    doctor_ref = db.collection("doctors").document(doctor_id)
    doctor = doctor_ref.get()
    if not doctor.exists or not _is_verified(doctor.to_dict()):
        raise https_fn.HttpsError(Error.NOT_FOUND, "This doctor isn't available.")

    user_ref = db.collection("users").document(mother_uid)
    if not user_ref.get().exists:
        raise https_fn.HttpsError(Error.FAILED_PRECONDITION,
                                  "Only LunaCare mother accounts can share data with a doctor.")

    # Same fields the app's Approve button writes, so revoke works unchanged.
    batch = db.batch()
    batch.update(doctor_ref, {
        "patientIds": firestore.ArrayUnion([mother_uid]),
        "pendingPatientIds": firestore.ArrayRemove([mother_uid]),
    })
    batch.set(user_ref, {
        "doctorIds": firestore.ArrayUnion([doctor_id]),
        "pendingDoctorIds": firestore.ArrayRemove([doctor_id]),
    }, merge=True)
    batch.commit()
    return {"doctorId": doctor_id}
