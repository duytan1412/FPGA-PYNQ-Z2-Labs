# Vending machine transaction rules

- A coin is a one-cycle pulse worth 5, 10 or 20. Items A, B and C cost 15, 25 and 30.
- The balance cannot pass 99. A coin that would do so is rejected, not clipped.
- Selecting an item without enough balance raises an error and keeps the balance.
- Cancel refunds the balance. It has priority over a coin or selection in the same cycle, so that coin is not counted. Once an item is being selected or dispensed, cancel is ignored.
- An empty selection is ignored. Reset clears the state and the balance.

`04_Vending_Machine/tb_vending_contract.sv` checks nine scenarios: buying each item with the right change and exactly one dispense, low balance then refund, overflow, empty selection, reset, and cancel together with a coin, with and without a balance. A second run corrupts the balance seen by the checker and must fail.
