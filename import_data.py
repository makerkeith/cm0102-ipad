"""Copy only verified release assets to a new local staging directory."""
import hashlib
from pathlib import Path
import shutil
import sys
import tempfile


def copy_verified(source, dest, expected):
    if not source.is_file():
        raise SystemExit(f"Missing {source}. Select the Bosman 0.6.0 Mac app.")
    dest.parent.mkdir(parents=True, exist_ok=True)
    digest = hashlib.sha256()
    with source.open("rb") as src, dest.open("xb") as out:
        for block in iter(lambda: src.read(1024 * 1024), b""):
            digest.update(block)
            out.write(block)
    if digest.hexdigest() != expected:
        raise SystemExit(f"Unexpected contents of {source}. Use the unmodified 0.6.0 release.")


def main():
    source, repo = map(Path, sys.argv[1:])
    base = repo / "build/ios"
    base.mkdir(parents=True, exist_ok=True)
    target = base / "private-data"
    if target.exists():
        raise SystemExit(f"Use a fresh build folder. Existing data left untouched in {target}")
    with tempfile.TemporaryDirectory(dir=base) as temp:
        stage = Path(temp) / "assets"
        rows = (repo / "tools/clean_files/manifest.tsv").read_text().splitlines()
        for line in rows:
            if line and not line.startswith("#"):
                digest, _, name = line.split("\t")
                copy_verified(source / name, stage / "game" / name, digest)
        for line in Path(__file__).with_name("seasons.sha256").read_text().splitlines():
            digest, name = line.split("  ", 1)
            copy_verified(source / "Seasons" / name, stage / "Seasons" / name, digest)
        stage.rename(target)
    print("Verified and copied the original game and 24 season databases.")


if __name__ == "__main__":
    main()
