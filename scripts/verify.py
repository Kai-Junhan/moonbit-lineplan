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
# Isolate the staging tree from any parent checkout's ignore rules.
run("git","init","-q")
run("moon","version","--all")
run("moon","fmt","--check")
def check_warehouse(target):
    header, body = run("moon","run","cmd/warehouse","--target",target).splitlines()
    expected = {"total":"54","zones":[
        dict(first=0,last=2,station=4,load=8,cost="18"),
        dict(first=3,last=5,station=25,load=8,cost="36")]}
    if header != "stations=2 radius=5" or json.loads(body) != expected:
        raise RuntimeError((header, body))

def check_patrol(target):
    lines = run("moon","run","cmd/patrol","--target",target).splitlines()
    expected = {"total":"10","zones":[
        dict(first=0,last=1,station=0,load=2,cost="3"),
        dict(first=2,last=3,station=15,load=2,cost="7")]}
    if lines[:-1] != ["two teams at 3 km: infeasible", "teams at 3 km: 3",
                      "radius for two teams: 4 km"] or json.loads(lines[-1]) != expected:
        raise RuntimeError(lines)

outputs = []
for target in ["js","wasm-gc"]:
    for action in ["check","build","test"]:
        run("moon",action,"--target",target)
    check_warehouse(target)
    check_patrol(target)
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
    required = {"cmd/patrol/main.mbt","cmd/patrol/moon.pkg","pruning_wbtest.mbt","solver_bench_test.mbt","cmd/warehouse/main.mbt","cmd/warehouse/moon.pkg","moon.mod","moon.pkg","plan.mbt","limits.mbt","README.md","LICENSE",
                "plan_wbtest.mbt","limits_wbtest.mbt","cmd/demo/main.mbt","cmd/demo/moon.pkg"}
    if not required.issubset(z.namelist()) or set(z.namelist()) - set(log["sha256"]):
        raise RuntimeError(z.namelist())
    for name in z.namelist():
        if hashlib.sha256(z.read(name)).hexdigest() != log["sha256"][name]:
            raise RuntimeError(name)
    source = source / "_build" / "consumer"
    z.extractall(source)
for target in ["js","wasm-gc"]:
    run("moon","test","--target",target)
    check_warehouse(target)
    check_patrol(target)
    if run("moon","run","cmd/demo","--target",target) != outputs[0]:
        raise RuntimeError("packaged demo differs")
log["status"] = "PASS"
save()
print(work / "report.json")

