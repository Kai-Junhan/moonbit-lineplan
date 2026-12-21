"""Run against tracked content only. Retain commands, stdout, stderr and hashes."""
import hashlib
import json
from pathlib import Path
import subprocess
import zipfile
import os

root = Path(__file__).resolve().parents[1]
os.chdir(root)
sha = subprocess.check_output(["git", "rev-parse", "HEAD"], text=True).strip()
work = root / "validation" / sha[:10]
work.mkdir(exist_ok=True, parents=True)
source = work / "source"
log = {"commit": sha, "status": "INCOMPLETE", "commands": []}
def save():
    (work / "report.json").write_text(json.dumps(log, indent=2), encoding="utf8")
def run(*cmd):
    proc = subprocess.run(cmd, cwd=source, capture_output=True, encoding="utf8", errors="replace")
    log["commands"].append(dict(cmd=cmd, code=proc.returncode, stdout=proc.stdout, stderr=proc.stderr))
    save()
    if proc.returncode:
        raise RuntimeError(proc.stdout + proc.stderr)
    return proc.stdout.strip()
subprocess.run(["git", "archive", "-o", str(work / "source.zip"), sha], check=True)
if source.exists():
    import tempfile
    source = Path(tempfile.mkdtemp(dir=work))
with zipfile.ZipFile(work / "source.zip") as archive:
    archive.extractall(source)
log["sha256"] = {p.relative_to(source).as_posix(): hashlib.sha256(p.read_bytes()).hexdigest()
                 for p in source.rglob("*") if p.is_file()}
run("moon","version","--all")
run("moon","fmt","--check")
outputs = []
for target in ["js","wasm-gc"]:
    for action in ["check","build","test"]:
        run("moon",action,"--target",target)
    outputs.append(run("moon","run","cmd/demo","--target",target))
lines = outputs[0].splitlines()
if outputs[0] != outputs[1] or len(lines)!=5 or lines[:2]!=["3","4"] or lines[4]!="infeasible":
    raise RuntimeError(outputs)
if [int(json.loads(s)["total"]) for s in lines[2:4]] != [8,42]:
    raise RuntimeError(lines)
run("moon","package")
package, = (source / "_build/publish").glob("*.zip")
with zipfile.ZipFile(package) as z:
    log["package_files"] = z.namelist()
    if any("docs/" in f or "validation/" in f or f.endswith(".py") for f in z.namelist()):
        raise RuntimeError("unexpected private file")
log["status"] = "PASS"
save()
print(work / "report.json")

