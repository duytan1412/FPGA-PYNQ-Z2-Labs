# Vending Machine Controller (FSM)

A Moore FSM design for a vending machine. Includes a self-checking testbench to verify all state transitions.

## Overview
Handled inputs for coins (5, 10, 20) and item selection (A, B, C). Includes balance tracking and change calculation. 

Two testbenches: eight directed tests (`tb_vending_machine.v`) and a nine-scenario contract regression with fault injection (`tb_vending_contract.sv`). Results and the one-command runner are described in the [top-level README](../README.md).

---

## Features
- FSM: Moore Machine (6 states)
- Coins: 5, 10, 20
- Items: A(15), B(25), C(30)
- Safeguards: Max balance 99, verified with 8 directed/self-checking scenarios

---

## Simulation

### Waveform (Vivado behavioral simulation, earlier RTL revision)

![Vending Machine Waveform](./docs/waveform_vending_fixed.png)

*Complete testbench execution showing:*
- **coin[1:0]**: Coin insertion (5/10/20 units)
- **item_sel[1:0]**: Item selection (A/B/C)
- **balance[7:0]**: Real-time balance tracking
- **dispense[1:0]**: Item dispense output
- **change[7:0]**: Change calculation
- **state[2:0]**: FSM state transitions

```
--- Vending machine TB ---

Test 1: Insuff fund for Item A
[PASS] Test 1:              Keep balance on err
--- Test 2: Insert 20, Buy Item A (15), Get Change 5 ---
[PASS] Test 2:           Buy Item A with change
--- Test 3: Insert 10+10+10=30, Buy Item C (30), Exact ---
[PASS] Test 3:          Buy Item C exact change
--- Test 4: Cancel with Zero Balance ---
[PASS] Test 4:         Cancel with zero balance
--- Test 5: Insert 5+10=15, Cancel, Get Refund ---
[PASS] Test 5:            Cancel and get refund
--- Test 6: Rapid Coin Insertion (Overflow Protection) ---
[PASS] Test 6: Overflow protection (bal=80 <= 99)
--- Test 7: Select Item Without Inserting Coin ---
[PASS] Test 7: t item B -> Ignore (remain IDLE)
--- Test 8: Reset Mid-Transaction ---
[PASS] Test 8:             Reset clears balance

--- Summary ---
Total: 8
Pass: 8
Fail: 0
---------------

--- ALL TESTS PASSED! ---
```

---

## State Diagram

![Vending Machine State Diagram](../docs/fsm_diagram.svg)


**State Encoding:**
| State | Binary | Description |
|-------|--------|-------------|
| IDLE | `3'b000` | Waiting for coin |
| ACCUMULATE | `3'b001` | Accumulating balance |
| SELECT | `3'b010` | Checking price |
| DISPENSE | `3'b011` | Dispensing item |
| CHANGE | `3'b100` | Returning change |
| ERROR | `3'b101` | Insufficient funds |

---

## Files

| File | Description |
|------|-------------|
| `vending_machine.v` | Main FSM controller module |
| `tb_vending_machine.v` | Self-checking testbench |
| `constraints_vending_machine.xdc` | PYNQ-Z2 pin mapping |
| `docs/waveform_vending_fixed.png` | Simulation evidence |

---

## Running Simulation

With Icarus Verilog on `PATH`, from the repository root:

```powershell
scripts\run_sim.ps1 -Lab vending
python scripts/run_portable.py --output out
```

Output of the directed testbench (Icarus Verilog 13.0, 2026-12-12) is shown above.

---

## 👤 Author

**Bì Duy Tân** - FPT Jetking Academy  
Chip Design Technology - Semester 2 (2025-2027)

