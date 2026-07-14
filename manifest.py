#!/usr/bin/env python3
import json, hashlib, sys
from pathlib import Path

IMAGE_DIR = Path("/srv/node-data/images")
MANIFEST_PATH = Path("/srv/node-data/manifest.json")
NODE_NAME = "laccaria" # Replace

def build_manifest():
    images = []
    for path in sorted(IMAGE_DIR.glob("*.jpg")):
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
