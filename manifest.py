#!/usr/bin/env python3
import json, hashlib, sys
from pathlib import Path

IMAGE_DIR = Path("/srv/node-data/images")
MANIFEST_PATH = Path("/srv/node-data/manifest.json")
IMAGE_EXTENSIONS = {".jpg", ".jpeg", ".png", ".webp", ".avif"}
NODE_NAME = "laccaria" # Replace

def build_manifest():
    images = []
    paths = sorted(
        p for p in IMAGE_DIR.iterdir()
        if p.is_file() and p.suffix.lower() in IMAGE_EXTENSIONS
    )
    for path in paths:
        data = path.read_bytes()
        images.append({
            "filename": path.name,
            "sha256": hashlib.sha256(data).hexdigest(),
            "bytes": len(data),
        })
    manifest = {"node": NODE_NAME, "images": images}
    MANIFEST_PATH.write_text(json.dumps(manifest, indent=2))

if __name__ == "__main__":
    build_manifest()
