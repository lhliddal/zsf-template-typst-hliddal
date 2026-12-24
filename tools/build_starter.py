"""Build an independent starter ZIP and its two PDFs from a committed source revision."""

import argparse
import io
import os
from pathlib import Path
import re
import shutil
import subprocess
import tarfile
import tempfile
from zipfile import ZipFile, ZIP_DEFLATED


ROOT = Path(__file__).resolve().parents[1]


def package_version(source):
    manifest = (source / "typst.toml").read_text(encoding="utf-8")
    return re.search(r'^version = "(\d+\.\d+\.\d+)"', manifest, re.M)[1]


def copy_starter(source, starter, *, portable):
    """Create the same starter from a Git export (ZIP) or a local template (subject)."""
    version = package_version(source)
    package = starter if portable else starter / "vendor/packages/local/zsf" / version
    package.mkdir(parents=True, exist_ok=True)
    for pattern in ("lib.typ", "src/*.typ", "fonts/*.ttf", "fonts/*.otf"):
        for file in source.glob(pattern):
            target = package / file.relative_to(source)
            target.parent.mkdir(exist_ok=True)
            shutil.copy2(file, target)
    if not portable:
        shutil.copy2(source / "typst.toml", package)

    licenses = source / "tools/licenses"
    if not licenses.is_dir():  # Older releases predate bundled licences.
        licenses = ROOT / "tools/licenses"
    shutil.copy2(licenses / "LICENSE", package / ("LICENSE.txt" if portable else "LICENSE"))
    font_licenses = package / ("licenses" if portable else "fonts")
    font_licenses.mkdir(exist_ok=True)
    for license_file in licenses.glob("*.txt"):
        shutil.copy2(license_file, font_licenses)

    template = source / "template"
    (starter / "chapters").mkdir()
    shutil.copytree(template / "graphics", starter / "graphics",
                    ignore=shutil.ignore_patterns("_originals", ".DS_Store"))
    main = (template / "main.typ").read_text(encoding="utf-8")
    # The local Makefile instructions before the import apply only to a lightweight fork.
    main = main[main.index('#import "'):]
    package_import = f"@local/zsf:{version}"
    if portable:
        (starter / "docs").mkdir()
        shutil.copy2(template / "docs/style-guide.md", starter / "docs")
        main = main.replace(package_import, "./lib.typ")
        main = main.replace('author: "Loris Hliddal"', 'author: "Dein Name"')
    (starter / "main.typ").write_text(main, encoding="utf-8")
    for chapter in (template / "chapters").glob("*.typ"):
        text = chapter.read_text(encoding="utf-8")
        if portable:
            text = text.replace(package_import, "../lib.typ")
        (starter / "chapters" / chapter.name).write_text(text, encoding="utf-8")
    return package


def build(version, output, ref):
    revision = subprocess.check_output(
        ["git", "rev-parse", "--verify", f"{ref}^{{commit}}"], cwd=ROOT, text=True
    ).strip()
    archive = subprocess.check_output(["git", "archive", revision], cwd=ROOT)
    name = f"hliddal-typst-{version}"

    with tempfile.TemporaryDirectory(prefix="zsf-starter-") as directory:
        work = Path(directory)
        source = work / "source"
        with tarfile.open(fileobj=io.BytesIO(archive)) as tar:
            tar.extractall(source, filter="data")

        starter = work / name
        copy_starter(source, starter, portable=True)

        (starter / "README.md").write_text(
            f"""# Hliddal Typst-Template v{version}

1. [Typst](https://typst.app/open-source/) ab Version 0.15 installieren.
2. Im entpackten Ordner `main.typ` öffnen und Fach, Autor und Kapitel anpassen.
3. Im selben Ordner im Terminal das PDF erstellen:

   ```sh
   typst compile --font-path fonts --ignore-system-fonts main.typ
   ```

Für die laufende Vorschau `compile` durch `watch` ersetzen.
Die Schriften werden aus `fonts/` geladen. Die Übersicht zu den
Bausteinen und Stilmitteln steht in `docs/style-guide.md`.

Vorlage und Bibliothek stammen aus Revision `{revision}`.
Die Lizenz für den Code steht in `LICENSE.txt`, die Schriftlizenzen
im Ordner `licenses/`.
""",
            encoding="utf-8",
        )

        zip_path = work / f"{name}.zip"
        with ZipFile(zip_path, "w", ZIP_DEFLATED) as bundle:
            for path in sorted(starter.rglob("*")):
                if path.is_file():
                    bundle.write(path, path.relative_to(work))

        verification = work / "verification"
        with ZipFile(zip_path) as bundle:
            bundle.extractall(verification)
        packages = work / "packages"
        subprocess.run(
            [
                "typst", "compile", "--font-path", "fonts", "--ignore-system-fonts",
                "--package-path", str(work / "empty-packages"),
                "--package-cache-path", str(work / "empty-cache"), "main.typ",
            ],
            cwd=verification / name, check=True,
        )

        subprocess.run(
            [
                "make", "build", "catalog",
                f"PKG_DIR={packages / 'local' / 'zsf' / package_version(source)}",
                f"RELEASE_ID=v{version}",
                f"BUILD_ID={revision[:12]}",
            ],
            cwd=source, env={**os.environ, "TYPST_PACKAGE_PATH": str(packages)}, check=True,
        )
        output.mkdir(parents=True, exist_ok=True)
        shutil.copy2(zip_path, output / zip_path.name)
        shutil.copy2(source / "template_fs0000_hliddal.pdf", output / "referenz.pdf")
        shutil.copy2(source / "katalog.pdf", output / "katalog.pdf")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("version", help="Starter release version, e.g. 1.0.0")
    parser.add_argument("output", type=Path, help="Directory for the ZIP and PDFs")
    parser.add_argument("--ref", default="HEAD", help="Source commit or tag")
    args = parser.parse_args()
    if not re.fullmatch(r"\d+\.\d+\.\d+", args.version):
        parser.error("version must be major.minor.patch")
    build(args.version, args.output.resolve(), args.ref)
