"""Package a Git checkout and its two SketchUp RBZs for distribution."""

import argparse
import re
import subprocess
from pathlib import Path
from tempfile import NamedTemporaryFile
from zipfile import ZIP_DEFLATED, ZipFile

from build_rbz import ROOT, build


def build_release(version: str) -> Path:
    if not re.fullmatch(r"v[0-9]+\.[0-9]+\.[0-9]+", version):
        raise ValueError("Use a version such as v0.1.0.")

    tracked = subprocess.check_output(["git", "ls-files", "-z"], cwd=ROOT)
    sources = {Path(name) for name in tracked.decode("utf-8").split("\0") if name}
    sources.update({Path("AGENTS.md"), Path(__file__).relative_to(ROOT)})
    packages = [build("bridge"), build("user")]

    name = f"SketchupExtension-addin-MCP-{version}"
    output = ROOT / "dist" / f"{name}.zip"
    with NamedTemporaryFile(dir=output.parent, delete=False) as temp:
        staged = Path(temp.name)
    try:
        with ZipFile(staged, "w", compression=ZIP_DEFLATED) as archive:
            for relative in sorted(sources):
                archive.write(ROOT / relative, f"{name}/{relative.as_posix()}")
            for package in packages:
                archive.write(package, f"{name}/dist/{package.name}")
        staged.replace(output)
    finally:
        staged.unlink(missing_ok=True)
    return output


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("version", help="Release version, for example v0.1.0")
    args = parser.parse_args()
    try:
        print(build_release(args.version))
    except ValueError as error:
        parser.error(str(error))
