# FPGA Point of Sale System

A hardware Point of Sale (POS) system implemented in Verilog on the Intel DE1-SoC FPGA development board. The system displays a full-screen VGA menu of 12 items and lets a user browse, scan barcodes, manage a cart, and see a running price total — all through the board's built-in buttons and switches.

This was developed as a term project for EE314 at METU (2021).

---

## Hardware Requirements

| Component | Specification |
|-----------|--------------|
| Board | Terasic DE1-SoC |
| FPGA | Intel Cyclone V (5CSEMA5F31C6) |
| Display | VGA monitor (640×480 @ 60 Hz) |
| Toolchain | Intel Quartus Prime 20.1.1 Lite Edition or later |

---

## Project Structure

```
pos-fpga-de1soc/
├── Proje.v                    # Top-level module
├── VGA_SYNC.v                 # VGA timing generator (640×480 @ 60 Hz)
├── single_port_ram.v          # Block RAM — background image part 1 (rows 1–120)
├── single_port_ram_2.v        # Block RAM — background image part 2 (rows 121–240)
├── single_port_ram_3.v        # Block RAM — background image part 3 (rows 241–360)
├── single_port_ram_4.v        # Block RAM — background image part 4 (rows 361–480)
├── PushButton_Debouncer.v     # Button debounce logic
├── which_digit.v              # Digit bitmap lookup helper
├── im_read.sv                 # Image ROM reader
├── Proje.qpf                  # Quartus project file
├── Proje.qsf                  # Quartus settings and pin assignments (DE1-SoC)
├── Proje.sdc                  # Timing constraints
├── main_menu_8b_6_part1.tv    # Background image data — part 1 (8-bit colour)
├── main_menu_8b_6_part2.tv    # Background image data — part 2
├── main_menu_8b_6_part3.tv    # Background image data — part 3
├── main_menu_8b_6_part4.tv    # Background image data — part 4
├── black0_b.tv … blackNaN_b.tv  # Digit bitmaps (0–9 + blank) for on-screen display
└── black0.tv  … blackNaN.tv     # Alternate digit bitmaps
```

---

## Features

- **Full-screen VGA output** at 640×480, split across four on-chip block RAMs to fit the image
- **Three operating modes** selected by slide switches
- **Barcode entry** — enter a 4-digit product code using the push buttons
- **Item highlight** — available matching items glow on screen as you type
- **Cart management** — add items, set quantities, remove items
- **Running total** — 4-digit price sum displayed on screen in real time
- **Remaining capacity counter** — tracks how many more items fit in the cart; flashes red when empty
- **Invalid entry feedback** — screen dims when a barcode is not found or the cart is full
- **7-segment display** — shows the currently selected item index (HEX0/HEX1)

---

## Operating Modes

The mode is selected by slide switches **SW[2:1]**:

| SW[2] | SW[1] | Mode |
|-------|-------|------|
| 0 | 0 | **Barcode mode** — enter product barcodes |
| 0 | 1 | **Shop mode** — browse items on screen |
| 1 | — | **Cart mode** — review and manage cart |

### Barcode Mode (default)
Press **KEY[0]–KEY[3]** to enter the 4 digits of a barcode one at a time (digits 1–4 only).
As you type, items whose barcode matches the prefix so far are highlighted on screen.
On the 4th digit, if the code matches a product and the cart has capacity, the quantity prompt appears automatically.

**Product barcodes:**

| Code | Item | Price |
|------|------|------:|
| 3124 | Item 0  | 2.50 |
| 4132 | Item 1  | 0.50 |
| 4133 | Item 2  | 0.75 |
| 3121 | Item 3  | 2.00 |
| 3133 | Item 4  | 1.00 |
| 3214 | Item 5  | 9.95 |
| 1341 | Item 6  | 0.75 |
| 2122 | Item 7  | 1.25 |
| 2421 | Item 8  | 1.50 |
| 3211 | Item 9  | 1.00 |
| 2433 | Item 10 | 1.00 |
| 1234 | Item 11 | 1.00 |

### Shop Mode (SW[1] = 1)
Navigate the 12-item grid with the push buttons:

| KEY | Action |
|-----|--------|
| KEY[3] | Move right |
| KEY[2] | Move left |
| KEY[1] | Move down |
| KEY[0] | Move up |
| KEY[3] + KEY[2] | Select highlighted item → quantity prompt |

### Cart Mode (SW[2] = 1)
Navigate through items already in the cart:

| KEY | Action |
|-----|--------|
| KEY[3] | Move right |
| KEY[2] | Move left |
| KEY[1] | Move down |
| KEY[0] | Move up |
| KEY[3] + KEY[2] | Remove selected item from cart |

### Quantity Entry
After selecting an item (any mode), press a single key to set the quantity (1–4):

| KEY | Quantity |
|-----|---------|
| KEY[0] | 1 |
| KEY[1] | 2 |
| KEY[2] | 3 |
| KEY[3] | 4 |

### Reset
Press **SW[0]** or hold **KEY[1] + KEY[0]** simultaneously to clear the cart and reset all state.

---

## Building and Programming

1. Open **Quartus Prime** and load `Proje.qpf`.
2. Compile: **Processing → Start Compilation** (or Ctrl+L).
3. Connect the DE1-SoC via USB-Blaster and open the Programmer.
4. Load the generated `.sof` file onto the board.

Pin assignments are already configured in `Proje.qsf` for the DE1-SoC (Rev C/D).

---

## Design Notes

- The background menu image is stored as 8-bit indexed colour (3R 3G 2B) and split into four 76,800-byte block RAMs to work within Cyclone V on-chip memory limits.
- Digit bitmaps (30×30 pixels, binary) are loaded from `.tv` files at initialisation and rendered directly into VGA pixel logic — no separate font ROM is needed.
- Button inputs run at a 4 Hz clock derived from the 50 MHz system clock to handle debouncing at the logic level.
- The `not_allowed` flag briefly dims the blue/green channels when an invalid action is attempted (full cart, unknown barcode), giving visual feedback without interrupting the display.

---

## Authors

- **Emrullah Celik**
- **Mehmet Ali Pelit**

---

## License

This project is licensed under the [Creative Commons Attribution-NonCommercial-NoDerivatives 4.0 International License](https://creativecommons.org/licenses/by-nc-nd/4.0/).

You may view and share it with attribution, but you may **not** modify it or submit any part of it as your own coursework.
