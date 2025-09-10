# gcloud auth application-default login
# python -m pip install --upgrade google-cloud-storage

import os
from google.cloud import storage
from google.api_core.exceptions import GoogleAPIError
from config import CLEANED_DATA_PATH_ROOT, BUCKET_NAME

# Destination prefix inside the bucket (so files go to gs://ai-data-csv/cleaned/...)
DEST_PREFIX = "cleaned"

# Map local top-level subfolders -> GCS subfolders
FOLDER_MAP = {
    "unigrams_cleaned": "unigrams",
    "bigrams_cleaned": "bigrams",
    "trigrams_cleaned": "trigrams",
    "meta_cleaned": "meta",
}


def upload_tree(local_root: str, bucket_name: str, dest_prefix: str, folder_map: dict, extensions=(".csv",)):
    client = storage.Client()
    bucket = client.bucket(bucket_name)

    uploaded = skipped = errors = 0

    local_root = os.path.abspath(local_root)
    if not os.path.isdir(local_root):
        raise FileNotFoundError(f"Local root not found: {local_root}")

    for dirpath, dirnames, filenames in os.walk(local_root):
        rel = os.path.relpath(dirpath, local_root)  # e.g., "unigrams_cleaned/foo"
        if rel == ".":
            # skip files at the root; we only care about mapped subfolders
            continue

        top = rel.split(os.sep, 1)[0]  # e.g., "unigrams_cleaned"
        if top not in folder_map:
            # skip unrelated trees
            continue

        # Inside the mapped subtree, preserve any additional nesting beyond the top
        tail = rel[len(top):].lstrip(os.sep)  # e.g., "foo" (or "" if none)
        dest_base = f"{dest_prefix}/{folder_map[top]}"  # e.g., "cleaned/unigrams"

        for name in filenames:
            if name.startswith(".") or not name.lower().endswith(extensions):
                skipped += 1
                continue

            local_path = os.path.join(dirpath, name)
            # Build the object path; avoid double slashes
            dest_path = f"{dest_base}/{tail}/{name}" if tail else f"{dest_base}/{name}"
            dest_path = "/".join(p for p in dest_path.split("/") if p)  # normalize

            try:
                blob = bucket.blob(dest_path)
                blob.upload_from_filename(local_path)
                print(f"✅ {local_path} -> gs://{bucket_name}/{dest_path}")
                uploaded += 1
            except GoogleAPIError as e:
                print(f"❌ {local_path}: {e}")
                errors += 1

    print(f"\nSummary: uploaded={uploaded}, skipped={skipped}, errors={errors}")


if __name__ == "__main__":
    # Expect: CLEANED_DATA_PATH_ROOT = "/Volumes/X9Pro/JSTOR/AI/cleaned"
    #         BUCKET_NAME = "ai-data-csv"
    upload_tree(CLEANED_DATA_PATH_ROOT, BUCKET_NAME, DEST_PREFIX, FOLDER_MAP)
