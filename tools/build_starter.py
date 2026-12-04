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
from urllib.request import urlopen
from zipfile import ZipFile, ZIP_DEFLATED


ROOT = Path(__file__).resolve().parents[1]
FONT_LICENSES = {
    "Carlito-OFL.txt": "https://raw.githubusercontent.com/googlefonts/carlito/main/OFL.txt",
    "NewCM-GUST-Font-License.txt": "https://tug.org/fonts/licenses/GUST-FONT-LICENSE.txt",
    "NewCM-LPPL-1.3c.txt": "https://www.latex-project.org/lppl/lppl-1-3c.txt",
}
MIT_LICENSE = """MIT License

Copyright (c) Loris Hliddal

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
"""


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
        starter.mkdir()
        for folder in ("chapters", "docs", "graphics"):
            shutil.copytree(source / "template" / folder, starter / folder)
        for folder in ("src", "fonts"):
            shutil.copytree(source / folder, starter / folder)
        shutil.copy2(source / "lib.typ", starter)

        source_main = (source / "template" / "main.typ").read_text(encoding="utf-8")
        main = '#import "./lib.typ": *' + source_main.split(": *", 1)[1]
        (starter / "main.typ").write_text(main.replace('author: "Loris Hliddal"', 'author: "Dein Name"').lstrip(), encoding="utf-8")
        for chapter in (starter / "chapters").glob("*.typ"):
            content = chapter.read_text(encoding="utf-8")
            content = re.sub(r'@local/zsf:[^"]+', '../lib.typ', content)
            chapter.write_text(content, encoding="utf-8")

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
        (starter / "LICENSE.txt").write_text(MIT_LICENSE, encoding="utf-8")
        licenses = starter / "licenses"
        licenses.mkdir()
        for filename, url in FONT_LICENSES.items():
            with urlopen(url, timeout=25) as response:
                (licenses / filename).write_bytes(response.read())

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

        package_version = re.search(r'^version = "([^"]+)"', (source / "typst.toml").read_text(), re.M)[1]
        subprocess.run(
            [
                "make", "build", "catalog",
                f"PKG_DIR={packages / 'local' / 'zsf' / package_version}",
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
