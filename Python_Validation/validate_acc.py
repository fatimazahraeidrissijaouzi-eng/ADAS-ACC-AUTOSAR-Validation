import csv
import math
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent

FILE = ROOT / "SIL_Results" / "ACC_MIL_SIL_Results.csv"

with FILE.open(newline="", encoding="utf-8-sig") as f:
    rows = list(csv.DictReader(f))

if not rows:
    raise ValueError("Empty simulation results")

time = [float(r["Time"]) for r in rows]
mil_acc = [float(r["MIL_Acceleration"]) for r in rows]
sil_acc = [float(r["SIL_Acceleration"]) for r in rows]
mil_state = [float(r["MIL_State"]) for r in rows]
sil_state = [float(r["SIL_State"]) for r in rows]

error_acc = max(abs(a-b) for a,b in zip(mil_acc,sil_acc))
error_state = max(abs(a-b) for a,b in zip(mil_state,sil_state))

expected = [
    0 if t < 3 else
    1 if t < 5 else
    2 if t < 7 else 3
    for t in time
]

tests = {
    "TC01_Sample_Count": len(rows) == 1001,
    "TC02_Finite_Values": all(
        math.isfinite(x)
        for x in time + mil_acc + sil_acc + mil_state + sil_state
    ),
    "TC03_Acceleration_Equivalence": error_acc <= 1e-6,
    "TC04_State_Equivalence": error_state == 0,
    "TC05_State_Transitions": sil_state == expected,
    "TC06_Fault_Response": all(
        s == 3 and abs(a + 3) <= 1e-6
        for t,s,a in zip(time,sil_state,sil_acc)
        if t >= 7
    ) and any(t >= 7 for t in time)
}

passed = sum(tests.values())
total = len(tests)

print("\n=== ACC PYTHON VALIDATION ===\n")

for name, result in tests.items():
    print(f"{name}: {'PASS' if result else 'FAIL'}")

print(f"\nAcceleration error: {error_acc:.10f}")
print(f"State error: {error_state:.10f}")
print(f"Passed: {passed}/{total}")
print(f"Success rate: {100*passed/total:.1f}%")

report = ROOT / "Python_Validation" / "Python_Test_Report.csv"

with report.open("w", newline="") as f:
    writer = csv.writer(f)
    writer.writerow(["Test_Case", "Status"])

    for name, result in tests.items():
        writer.writerow([name, "PASS" if result else "FAIL"])

print("\nReport saved successfully.")

raise SystemExit(0 if passed == total else 1)