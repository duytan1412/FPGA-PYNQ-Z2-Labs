"""Run every testbench with Icarus Verilog. Then put two fixed bugs back into the
vending machine, one at a time, and check that its testbench catches them.

    python scripts/run_tests.py [--iverilog PATH] [--vvp PATH] [--output DIR]
"""
import argparse
import os
from pathlib import Path
import shutil
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[1]
VENDING = ROOT / "04_Vending_Machine"

# name, line in the RTL, the same line with the bug, check that must fail
BUGS = [
    ("coin counted in the same clock as a cancel",
     "!cancel && new_balance <= MAX_BALANCE;", "new_balance <= MAX_BALANCE;",
     "cancel refunds the balance"),
    ("credit unusable after a balance-too-low error",
     "ERROR_ST:   next_state = ACCUMULATE;", "ERROR_ST:   next_state = IDLE;",
     "credit can still be spent after an error"),
]


def run(command):
    result = subprocess.run([str(part) for part in command], text=True, timeout=300,
                            stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
    return result.returncode, result.stdout


def simulate(tools, testbench, sources, name):
    """Compile and run one testbench, return (exit code, output)."""
    image = tools.output / f"{name}.vvp"
    code, text = run([tools.iverilog, "-g2012", "-s", testbench.stem, "-o", image,
                      *sources, testbench])
    if code == 0:
        code, log = run([tools.vvp, "-n", image])
        text += log
    (tools.output / f"{name}.log").write_text(text, encoding="utf-8")
    return code, text


def main():
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--iverilog", default="iverilog")
    parser.add_argument("--vvp", default="vvp")
    parser.add_argument("--output", type=Path, default=ROOT / "out")
    tools = parser.parse_args()
    for name in ("iverilog", "vvp"):
        path = shutil.which(getattr(tools, name))
        if path is None:
            sys.exit(f"{name} not found: install Icarus Verilog or pass --{name}")
        setattr(tools, name, path)
    tools.output.mkdir(parents=True, exist_ok=True)

    common = sorted((ROOT / "common").glob("*.*v"))
    rows, failed = [], False

    for testbench in sorted(ROOT.glob("0*/tb_*.sv")):
        sources = common + sorted(testbench.parent.glob("*.v"))
        code, text = simulate(tools, testbench, sources, testbench.stem)
        passed = [line for line in text.splitlines() if line.startswith("PASS ")]
        good = code == 0 and len(passed) == 1 and "FAIL" not in text
        rows.append((testbench.relative_to(ROOT).as_posix(),
                     passed[0] if good else "FAIL"))
        if not good:
            failed = True
            print(text)

    rtl = (VENDING / "vending_machine.v").read_text(encoding="utf-8")
    for number, (name, line, broken, check) in enumerate(BUGS, 1):
        if rtl.count(line) != 1:
            sys.exit(f"RTL line not found once: {line}")
        copy = tools.output / f"vending_machine_bug{number}.v"
        copy.write_text(rtl.replace(line, broken), encoding="utf-8")
        code, text = simulate(tools, VENDING / "tb_vending_machine.sv", [copy], f"bug{number}")
        caught = code != 0 and f"FAIL {check}" in text
        rows.append((f"old bug: {name}", "CAUGHT" if caught else "MISSED"))
        if not caught:
            failed = True
            print(text)

    width = max(len(name) for name, _ in rows)
    for name, result in rows:
        print(f"{name:<{width}}  {result}")
    if "GITHUB_STEP_SUMMARY" in os.environ:
        with open(os.environ["GITHUB_STEP_SUMMARY"], "a", encoding="utf-8") as page:
            page.write("| Run | Result |\n|---|---|\n")
            page.writelines(f"| {name} | {result} |\n" for name, result in rows)
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())
