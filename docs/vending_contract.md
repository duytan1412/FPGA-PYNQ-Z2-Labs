# Vending transaction-control simulation milestone

This milestone makes the existing vending FSM a more inspectable transaction controller; it does not program or measure a PYNQ board. Reuse the existing RTL, not a replacement software model. Top/pins/clocks/button conditioning/actuators and safe board connections remain separate gates.

## Contract

Coins are synchronous one-cycle *proposals* to credit5/10/20 units; products A/B/C cost15/25/30. Credit cannot exceed99; an overflowing proposal is rejected, not clipped. Selection with insufficient credit produces an error without losing the balance; cancel refunds retained credit. Cancel has priority over a simultaneous coin or selection, so a coincident proposal is not credited. Empty selection is ignored. Reset clears state/credit without payout; this is a simulation reset contract, not a guarantee that physically accepted money is preserved through power loss. There is no accept/reject handshake or mechanical coin-acceptor design: physical acceptance requires an explicit protocol ensuring a deposited coin is credited, rejected before acceptance, or refunded.

## Reproduce

`python -B scripts/run_portable.py --output <owned-run-directory>` uses existing Icarus compiler/runtime; choose paths with `--iverilog`/`--vvp`. The runner records source hashes, bounds execution and requires both positive evidence and a deliberate coin-balance corruption detected with exit1. `--fault` causes the main invocation itself to fail; use a separate output directory.

`04_Vending_Machine/tb_vending_contract.sv` checks proposed-coin transaction arithmetic and exactly one correct dispense for all three products, insufficient credit/refund, overflow rejection, empty selection, reset, and cancel/coin priority both with and without credit. The latest run is logged in `sim_results/portable_regression.txt`: nine directed scenarios plus a deliberate coin-balance corruption that the checker must detect. This is not a coverage measurement, a physical cash-conservation proof or a board test.

RED: with credit5, simultaneous cancel and coin20 caused refund25, contrary to cancel priority. The FSM chose CHANGE but its output logic still added the coin. GREEN: cancel gates coin/selection acceptance and wins in IDLE as well. This is a behavior fix, not a timing/STA claim.

No Vivado timing or board result exists for this revision of the RTL.
