# RTL-to-GDSII-Implementation-of-an-Error-Detecting-Packet-Transceiver-
# RTL-to-GDSII Implementation of an Error-Detecting Packet Transceiver

ASIC Design and Automation (Fall 2026) – Ain Shams University, Faculty of Engineering, ECE Dept.
Physical-layer **15-bit fixed-frame Hamming (15,11) transceiver**, from RTL to GDSII
(Synopsys flow, 45 nm Nangate PDK).

**Team:** _<name 1>, <name 2>, <name 3>, <name 4>_

---

## 1. What the design does

The transmitter wraps an 11-bit payload in a 2-word packet and appends 4 systematic Hamming
parity bits to every word. The receiver recomputes the parity, forms a 4-bit syndrome and
flags any word with a non-zero syndrome. **Detection only – no correction.**

```
Codeword[14:0] = { DATA[10:0], P3, P2, P1, P0 }

P3 = D0 ^ D1 ^ D2 ^ D4 ^ D6 ^ D7 ^ D10
P2 = D2 ^ D3 ^ D4 ^ D5 ^ D7 ^ D9 ^ D10
P1 = D1 ^ D2 ^ D3 ^ D4 ^ D6 ^ D8 ^ D9
P0 = D0 ^ D1 ^ D2 ^ D3 ^ D5 ^ D7 ^ D8
```

| Cycle  | Word on `Tx_link_out[14:0]`        | Meaning                 |
|--------|------------------------------------|-------------------------|
| Idle   | `15'h0000`                         | no active frame         |
| Word 0 | `{11'h7EB, parity}`                | start-of-frame header   |
| Word 1 | `{Tx_data[10:0], parity}`          | payload                 |

Receiver behaviour: header correct → `Rx_valid`; header parity/pattern wrong → `Rx_error`;
then payload captured into `Rx_data` with `Rx_valid` (syndrome = 0) or `Rx_error` (syndrome ≠ 0).

## 2. Architecture

```
            +---------------------------- transceiver_top ----------------------------+
 Tx_start ->|  TX: TX FSM + framing + Hamming encoder                  -> Tx_link_out  |
 Tx_data  ->|                                                                          |
 Tx_busy  <-|                                                                          |
            |  RX: RX FSM + header decoder + parity (syndrome) check  <- Rx_link_in   |
 Rx_data  <-|                                                                          |
 Rx_valid <-|                                                          clk, rst_n      |
 Rx_error <-+--------------------------------------------------------------------------+
```

| Module | File | Role |
|---|---|---|
| `transceiver_top` | `RTL/system/…` | Top level, instantiates TX and RX |
| `tx_top` | `Tx_wrapper.v` | Encoders + TX FSM |
| `TX_Fsm` | `tx_fsm.v` | `IDLE → Send_Head → Send_Pay` (back-to-back if `Tx_start` stays high) |
| `hamm_encode_11` | `Hamming_encode.v` | Parity generation |
| `rx_top` | `rx_top.v` | RX FSM + decoder + parity check |
| `rx_fsm` | `rx_fsm.v` | `waitforheader → datacatch` |
| header decoder | `headerdecoder.v` | header == `11'h7EB` and parity OK |
| parity check | `paritycheck.v` | syndrome check |

## 3. Repository layout

```
RTL/
  TX/       transmitter RTL + testbench
  RX/       receiver RTL
  system/   transceiver top, system testbench, MATLAB model (transceiver.m)
syn/        synthesis script (syn.tcl), reports, netlist
README.md
```

## 4. Verification

Self-checking system testbench (TX → error injector → RX loopback):

- clean packet · 1-bit error in header · 1-bit error in payload
- 2-bit errors in header / payload · payload equal to header (`11'h7EB`) without false trigger
- idle link, back-to-back packets, recovery after errors
- exhaustive: all 2048 payloads, plus every 1-bit and 2-bit error mask on header and payload

Result: **3020 checks, 0 errors** (Icarus Verilog). MATLAB golden-model comparison: _<update>_.

Run: `iverilog -g2012 -o sim.vvp <RTL files> tb_transceiver_top.v && vvp sim.vvp`

**Known limitation:** if the header is corrupted and the payload happens to equal `11'h7EB`, the RX
treats the payload as a header. Not covered by the spec; a "header missed" state would fix it.

## 5. Synthesis

`syn/syn.tcl` – Design Compiler, Nangate 45 nm, `ss0p95vn40c` corner.
Run: `dc_shell -f syn.tcl | tee syn.log` (or `source` it in `design_vision`).
Reports go to `report/`, netlist/SDC/SDF to `output/`.

| Metric | Value |
|---|---|
| Clock period / max frequency | _<fill>_ |
| Area | _<fill>_ |
| Power | _<fill>_ |
| WNS / hold slack | _<fill>_ |

## 6. Project status

| Part | Task | Status |
|---|---|---|
| I | Literature review (2 pages) | ☐ |
| I | MATLAB golden model (`transceiver.m`) | ☐ in progress |
| II | RTL: TX, RX, top | ✅ done |
| II | Testbenches + simulation logs/waveforms | ✅ done |
| II | RTL vs MATLAB comparison | ☐ |
| III | Synthesis (`syn.tcl`) | ☐ in progress |
| III | Gate-level sim, formal verification, multi-corner timing | ☐ |
| IV | Placement & routing | ☐ (spec "to be updated") |
| Bonus | Automated MATLAB check, one-script/Makefile flow | ☐ |

_Update the table as work progresses (✅ done · ☐ in progress/todo)._

## 7. References

1. Project specification, ECE 413s/418s/422, Fall 2026.
2. _<add every source used, e.g. Hamming code references, Nangate PDK, Synopsys user guides>_
3. 
