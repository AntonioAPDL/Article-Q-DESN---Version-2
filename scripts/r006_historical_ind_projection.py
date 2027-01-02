"""Run the retired IND presentation contract against its immutable article."""
from pathlib import Path
import importlib.util
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parents[1]
spec = importlib.util.spec_from_file_location("admission", ROOT / "scripts/r006_appendix_admission.py")
guard = importlib.util.module_from_spec(spec)
spec.loader.exec_module(guard)
guard.verify(ROOT)
test = "application/tests/test_independent_reporting_authority_checks.R"
# All archived IND evidence must remain intact in the live tree. Only
# current manuscript sources and the projected file list are superseded.
for area in ("tables", "figures", "scripts/independent_reporting_authority_checks.R"):
    paths = subprocess.check_output(["git","ls-tree","-rz","--name-only",guard.BASE,"--",area],cwd=ROOT)
    # diff of the tracked worktree against the fixed tree includes staged and
    # unstaged changes. R006's newly added tables are not historical inputs.
    subprocess.run(["git","diff","--quiet",guard.BASE,"--", *[p.decode() for p in paths.split(b"\0") if p]],cwd=ROOT,check=True)
with tempfile.TemporaryDirectory(prefix="r006_ind_history_") as tmp:
    subprocess.run(["git","clone","--quiet","--shared","--no-checkout",str(ROOT),tmp],check=True)
    # A local clone otherwise calls the owner's (possibly old) local main
    # origin/main. Import the actual fetched authority, only in this fixture.
    subprocess.run(["git","-C",tmp,"fetch","--quiet",str(ROOT),
                    "+refs/remotes/origin/main:refs/remotes/origin/main"],check=True)
    subprocess.run(["git","-C",tmp,"checkout","--quiet","--detach",guard.BASE],check=True)
    subprocess.run(["Rscript",test],cwd=tmp,check=True)
