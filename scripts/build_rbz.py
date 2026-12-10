"""Build a SketchUp Extension Manager package for either component."""

import argparse
from pathlib import Path
from tempfile import NamedTemporaryFile
from zipfile import ZIP_DEFLATED, ZipFile


ROOT = Path(__file__).resolve().parents[1]
BRIDGE = ROOT / "mcp-extension"
PACKAGES = {
    "bridge": (BRIDGE / "sketchup_extension_mcp", "sketchup_extension_mcp"),
    "user": (ROOT / "user-extension", "my_sketchup_tools"),
}


def build(target: str) -> Path:
    source, name = PACKAGES[target]
    loader = source / f"{name}.rb"
    support = source / name
    if not loader.is_file() or not support.is_dir():
        raise FileNotFoundError(f"Expected {loader.name} and {name}/ in {source}")

    output = ROOT / "dist" / f"{name}.rbz"
    output.parent.mkdir(exist_ok=True)
    with NamedTemporaryFile(dir=output.parent, delete=False) as temp:
        staged = Path(temp.name)
    try:
        with ZipFile(staged, "w", compression=ZIP_DEFLATED) as archive:
            archive.write(loader, loader.name)
            for file in sorted(support.rglob("*")):
                relative = file.relative_to(source)
                if file.is_file() and not any(part.startswith(".") for part in relative.parts):
                    archive.write(file, relative.as_posix())
            if target == "bridge":
                for notice in ("LICENSE", "NOTICE"):
                    archive.write(BRIDGE / notice, f"{name}/{notice}")
        staged.replace(output)
    finally:
        staged.unlink(missing_ok=True)
    return output


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("target", choices=PACKAGES, nargs="?", default="user")
    print(build(parser.parse_args().target))
