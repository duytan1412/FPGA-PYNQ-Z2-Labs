# 04 Vending machine

A six-state FSM that takes coins of 5, 10 and 20, sells items at 15, 25 and 30, returns change and refunds on cancel. The full rules are in [`docs/vending_contract.md`](../docs/vending_contract.md).

![State diagram](../docs/vending_fsm.svg)

| File | |
|---|---|
| [`vending_machine.v`](vending_machine.v) | The FSM, with registered outputs |
| [`vending_top.v`](vending_top.v) | Board level: buttons, switches, LEDs, display |
| [`tb_vending_machine.sv`](tb_vending_machine.sv) | Ten scenarios, 167 checks |
| [`tb_vending_top.sv`](tb_vending_top.sv) | A purchase, an error and a refund through bouncing buttons and the display, 7 checks |
| [`constraints.xdc`](constraints.xdc) | Pins, 8 ns clock, timing exceptions |

## On the board

| Control | Use |
|---|---|
| SW1, SW0 | Code `01`, `10` or `11`: coin 5, 10, 20 or item A, B, C |
| BTN1 | Insert the coin with that code |
| BTN2 | Buy the item with that code |
| BTN3 | Cancel |
| BTN0 | Reset |
| Display | Left two digits: change. Right two digits: balance |
| LD1, LD0 | Last item sold |
| LD2 / LD3 | Has credit / balance too low |
