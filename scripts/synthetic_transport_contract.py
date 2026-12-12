"""Synthetic transport contract only; no network, credentials or restricted input."""
import hashlib
import hmac
import json
import re

LIMIT = 4096
CLASSIFICATION = "SYNTHETIC_PUBLIC_SAFE"

def git_blob_id(raw):
    return hashlib.sha1(f"blob {len(raw)}\0".encode("ascii") + raw).hexdigest()

def unique_object(pairs):
    obj = {}
    for key, value in pairs:
        if key in obj:
            raise ValueError("duplicate field")
        obj[key] = value
    return obj

def validate_input(raw, expected_blob):
    if type(raw) is not bytes or not 0 < len(raw) <= LIMIT:
        raise ValueError("invalid input size")
    if type(expected_blob) is not str or not re.fullmatch(r"[0-9a-f]{40}", expected_blob):
        raise ValueError("invalid pinned blob ID")
    if not hmac.compare_digest(git_blob_id(raw), expected_blob):
        raise ValueError("input integrity mismatch")
    obj = json.loads(raw.decode("utf-8"), object_pairs_hook=unique_object)
    if type(obj) is not dict or set(obj) != {"schema", "classification", "case", "samples"}:
        raise ValueError("invalid envelope")
    if type(obj["schema"]) is not int or obj["schema"] != 1 or obj["classification"] != CLASSIFICATION or obj["case"] != "transport-contract-v1":
        raise ValueError("unsupported classification or schema")
    # The pilot accepts only this deliberately generated synthetic fixture.
    if obj["samples"] != [{"id":"alpha","value":17},{"id":"beta","value":29},{"id":"gamma","value":41}]:
        raise ValueError("non-fixture payload")
    return obj

def validate_destination(metadata, expected_repository_id, requested_branch, expected_branch, actual_head, expected_head):
    # Metadata must be obtained independently from the authenticated API
    # in a future adapter. These checks do not authenticate a remote server.
    if type(expected_repository_id) is not int or expected_repository_id <= 0:
        raise ValueError("invalid repository identity")
    if type(metadata) is not dict or type(metadata.get("id")) is not int or metadata["id"] != expected_repository_id or metadata.get("private") is not True:
        raise ValueError("destination not verified private")
    if not isinstance(expected_branch, str) or not re.fullmatch(r"feature/ci-transport-synthetic", expected_branch) or requested_branch != expected_branch:
        raise ValueError("destination branch mismatch")
    if not isinstance(expected_head, str) or not re.fullmatch(r"[0-9a-f]{40}", expected_head) or actual_head != expected_head:
        raise ValueError("destination head changed")
    return True

def receipt(raw, expected_blob):
    obj = validate_input(raw, expected_blob)
    return {"schema":1,"classification":CLASSIFICATION,"case":obj["case"],
            "input_blob":expected_blob,"input_sha256":hashlib.sha256(raw).hexdigest(),
            "count":len(obj["samples"]),"sum":sum(x["value"] for x in obj["samples"])}
