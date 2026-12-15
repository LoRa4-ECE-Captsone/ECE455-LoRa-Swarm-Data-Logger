# Solar charger subsystem

Charger board that keeps the node's 6 V 10 Ah sealed lead-acid battery charged from a 10 W, 12 V-class solar panel.
Part of the ECE 455 LoRa Swarm Data Logger project (Team LoRa 4, Fall 2026).

**Start with `docs/Solar_Charger_Build_Guide.pptx`.** It is the step-by-step guide: parts, schematic, build, setup, test, warnings.

## Status (December 2026)

- Built as a stand-alone board on perfboard. See `docs/photos/charger_board_as_built.jpg`.
- Not yet wired to the node. The node-side wiring is described in the guide as a next step.
- No MPPT and no low-voltage cutoff. Both are listed as future work in the guide.

## What is in this folder

| Path | What it is | How to use it |
|---|---|---|
| `docs/Solar_Charger_Build_Guide.pptx` | The how-to guide (slides) | Read first |
| `docs/Solar_Charger_Build_Guide.pdf` | Same guide as a PDF | Viewable directly on GitHub |
| `docs/photos/charger_board_as_built.jpg` | Photo of the finished board with labels | Reference while building |
| `docs/photos/lm2596_module_pads.jpg` | LM2596 module with its pads labelled | Reference while soldering |
| `docs/figures/` | Diagrams used in the guide (block diagram, perfboard rails, test setups) | Reference |
| `hardware/charger_board.kicad_sch` | Schematic | Open `charger_board.kicad_pro` in KiCad 8 |
| `hardware/charger_board.kicad_pro` | KiCad project file | Keep next to the `.kicad_sch` |
| `hardware/charger_board_schematic.png` | Picture of the schematic | For anyone without KiCad |
| `hardware/charger_board_BOM.csv` | Bill of materials with ratings and notes | Open in Excel or Google Sheets |
| `simulation/solar_charger_ltspice.asc` | LTspice simulation, drawn as a schematic | Open in LTspice, click Run |
| `simulation/solar_charger_netlist.cir` | Same simulation as a plain netlist | LTspice: File > Open, file type Netlists |
| `simulation/solar_charger_sim_results.png` | Plot of four simulated days | Reference |
| `firmware/battery_voltage_example/` | Example Arduino sketch that reads battery voltage on WB_A1 | Example only, not yet run on hardware |

## The circuit in one line

Panel -> D1 (1N5818) -> LM2596 buck module set to 6.9 V -> D2 (1N5817) -> 2 A fuse -> 6 V battery.
A 2.2 kohm resistor and LED show that the panel is live. A 20k / 10k divider gives Vbat / 3 for the RAK ADC.

## Before you power anything

1. The battery never connects to the RAK19001 battery or solar connectors. Those are for 3.7 V lithium cells.
2. Do not swap in a boost converter (MT3608). With a 12 V-class panel it passes about 17 V straight to the 6 V battery.
3. Set the LM2596 output with the battery disconnected and the bench supply limited to 0.5 A.
4. Label the two screw terminals. They look the same.
5. The ground rails on opposite edges of the perfboard are not joined. Jumper them.

## Simulation settings

Edit the `.param` lines in the LTspice file:

| Parameter | Meaning | Values we used |
|---|---|---|
| `GPK` | Peak sun as a fraction of full sun | 0.60 average day, 0.90 clear, 0.20 overcast |
| `TSUN` | Hours of daylight | 13 (summer), 9 (late autumn) |
| `SOC0` | Starting state of charge | 0.50 |
| `VSET` | LM2596 output voltage | 6.98 (reads 6.9 V at J2 with no battery) |

The LM2596 is an averaged model with no 150 kHz switching, and the battery model is simple. Treat the taper near full charge as approximate.

## Contact

Caden Klapperich, Team LoRa 4 (Bryan Topercer, Samuel Ramirez, Caden Klapperich, Lily Anderson).
