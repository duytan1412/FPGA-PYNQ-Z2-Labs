# Vending machine rules

- A coin is a one-clock pulse worth 5, 10 or 20. Items A, B and C cost 15, 25 and 30.
- The balance never passes 99. A coin that would do so is rejected, not clipped.
- Choosing an item without enough balance raises an error and keeps the balance. The next choice, coin or cancel works at once.
- Cancel refunds the whole balance. It wins over a coin or a choice in the same clock, so that coin is not counted.
- While an item is being sold or change is being returned, coins and cancel are ignored. The machine is busy for at most three clocks, 24 ns, far less than one button press.
- Choosing an item with no balance does nothing. Reset clears the state and the balance.

`04_Vending_Machine/tb_vending_machine.sv` checks these rules in ten scenarios. In every sale and refund, the money paid in must equal the price plus the change.
