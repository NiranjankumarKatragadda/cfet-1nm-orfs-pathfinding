# `cfet_1nm` — Scaled 1 nm Pathfinding Physical Design Platform for OpenROAD (`ORFS`)

An experimental **1 nm-class pathfinding physical design platform** (`platforms/cfet_1nm`) and reference implementation run for the **Ibex RISC-V core (`ibex_top`)** inside [OpenROAD-flow-scripts (ORFS)](https://github.com/The-OpenROAD-Project/OpenROAD-flow-scripts), built by scaling `asap7` (`7 nm` FinFET) assets (`0.3333x` linear scaling) with custom parasitics, voltage corners, and standalone KLayout DRC rules.

> **Scope & Accuracy Note:** `cfet_1nm` is a **synthetic pathfinding platform** for flow engineering, memory/runtime profiling, and sub-nanometer rule experimentation—**not** a silicon-calibrated or TCAD-recharacterized 1 nm foundry PDK.

---

## Platform Configuration (`platforms/cfet_1nm`)

* **Process & Corners (`config.mk`):**
  * `PROCESS = 1`
  * Voltage corners: `BC_VOLTAGE = 0.66 V` (`25C`), `TC_VOLTAGE = 0.60 V` (`0C`), `WC_VOLTAGE = 0.54 V` (`100C`)
  * Site & Tech LEF: `PLACE_SITE = asap7sc7p5t`, `TECH_LEF = lef/asap7_tech_1x_201209.lef`
  * Routing bounds: `MIN_ROUTING_LAYER = M2`, `MIN_CLK_ROUTING_LAYER = M4`, `MAX_ROUTING_LAYER = M7`
* **Interconnect RC (`setRC.tcl`):**
  * Layer resistance/capacitance defined for `M1`–`M7`, signal/clock wire RC defaults, and via resistance across `V1`–`V8`.
* **Power Delivery Network (`openRoad/pdn/grid_strategy-M1-M2-M5-M6.tcl`):**
  * Pins exposed on `M6` with follow-pin rails on `M1` (`width 0.006`, `pitch 0.096`) and `M2` (`width 0.018`, `pitch 0.096`), and straps on `M5` (`width 0.024`, `spacing 0.024`, `pitch 1.800`) and `M6` (`width 0.032`, `spacing 0.032`, `pitch 1.800`).
* **KLayout Signoff DRC (`KLayout/cfet_1nm.drc`):**
  * Checks minimum width (`M1.W.1`–`M5.W.1`), minimum spacing (`M1.S.1`–`M5.S.1` with `1.1 nm` jog filtering on `M1`/`M3`), and via enclosure (`V1.E.1`–`V4.E.2`).

---

## Reference Run: `ibex_top` (`40 µm × 40 µm` Die)

![ibex_top cfet_1nm KLayout Layout](docs/ibex_top_cfet_1nm_klayout.png)

Initial `80 µm × 80 µm` floorplan runs hit memory limits inside a `7.6 GiB` WSL2 environment (`7.54 GiB` peak RSS). Switching to a compact **`40 µm × 40 µm` die** and single-threaded execution (`OPENROAD_THREADS=1`) completed all ORFS stages from `1_synth` through `6_report`.

### Signoff & PPA Summary

| Metric | Value | Notes |
| :--- | :--- | :--- |
| **Die Size** | `40 µm × 40 µm` | Compact floorplan avoiding WSL2 OOM |
| **Active Cell Area** | `110 µm²` (`9%` utilization) | `1,221.92 µm²` total with fill (`43,321` fill, `1,751` tap, `617` tie, `785` timing buffers) |
| **Placed Logic & Seq.** | `8,299` instances (`108.62 µm²`) | `610` sequential (`25.69 µm²`), `5,639` comb (`67.88 µm²`), `1,025` inv (`5.05 µm²`), `785` buf (`8.04 µm²`) |
| **Setup / Hold Timing** | `0` setup / `0` hold violations | `WNS = 0.00`, `TNS = 0.00`, worst slack `95.13` (`MET`) |
| **Total Power** | `3.01 mW` (`3.01e-03 W`) | Internal `0.787 mW`, Switching `2.22 mW`, Leakage `648 nW` |
| **IR Drop (`VSS`)** | `18.1 mV` worst / `2.59 mV` avg | `2.75%` worst-case drop |
| **TritonRoute DRC & Ant.** | `0` DRC / `0` antenna violations | `5_route_drc.rpt` and `drt_antennas.log` empty |
| **KLayout DRC (`cfet_1nm.drc`)** | `43` items (`42` `M3.S.1`, `1` `M4.S.1`) | `0` width or via enclosure violations; `2 nm` spacing hits |
| **Peak Memory (`5_2_route`)** | `7,390 MB` (`1` thread) | Total flow elapsed `4,906 s` across stages |

---

## Reproducing the Run

From the ORFS `flow/` directory (with `platforms/cfet_1nm` and `designs/cfet_1nm/ibex` placed in the ORFS tree):

```bash
OMP_NUM_THREADS=1 OPENROAD_THREADS=1 setsid \
  make PLATFORM=cfet_1nm DESIGN_CONFIG=designs/cfet_1nm/ibex/config.mk \
  LEC_CHECK=0 EQUIVALENCE_CHECK=0 GDS_ALLOW_EMPTY='.*' finish \
  > ibex_top_cfet_1nm.log 2>&1 < /dev/null &

## Signoff Artifacts (`ibex_top`)

* [KLayout Layout Render](docs/ibex_top_cfet_1nm_klayout.png)
* [Finish Signoff Report (`6_finish.rpt`)](docs/ibex_top_6_finish.rpt)
* [KLayout DRC Database (`6_final_klayout_drc.lyrdb`)](docs/ibex_top_6_final_klayout_drc.lyrdb) — 43 spacing markers (42 `M3.S.1`, 1 `M4.S.1`)

### DRC & Pathfinding Notes (`DBU = 0.5 nm`)

* **42 `M3.S.1` markers:** `2.00 nm` (`0.002 µm`) horizontal edge-pairs with `1.00–2.00 nm` spacing on `M3` (`30/0`).
* **1 `M4.S.1` marker:** `2.00 nm` (`0.002 µm`) spacing at `(42.008, 63.240)` (`x = 42.007..42.009, y = 63.232..63.248`) adjacent to `VIA_VIA45` on `M4` (`40/0`).

### Signoff PPA Summary (`6_finish.rpt`)

| Metric | Value | Notes / Limit |
| :--- | :--- | :--- |
| Setup WNS / TNS (`max`) | `0.00` / `0.00` | `0` setup violations; worst slack `95.13` (`data_rvalid_i` -> `debug_stall_o`) |
| Hold Slack (`min`) | `188.65` | `0` hold violations (`instr_rvalid_i` -> `debug_stall_o`) |
| `core_clock` `period_min` / `fmax` | `214.87` / `4654.04` | No `reg to reg` paths reported in run |
| Max Slew / Cap / Fanout Violations | `11` / `2` / `0` | Worst slew `-10.35` (`154.35` vs `144.00`); worst cap `-0.33` (`8.40` vs `8.06`) |
| Total Power | `3.01e-03 W` | `7.87e-04 W` internal (`26.2%`), `2.22e-03 W` switching (`73.8%`), `6.48e-07 W` leakage |
| Sequential / Combinational Power | `1.28e-04 W` / `2.88e-03 W` | `4.3%` sequential, `95.7%` combinational |
