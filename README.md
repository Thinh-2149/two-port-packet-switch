# Two-Port Packet Switch

Each output arbitrates independently. Ownership is retained on a stall or a nonfinal byte. The accepted final byte rotates preference. Each source holds a stalled beat stable and keeps its destination unchanged throughout a packet.

[Open the interactive demo](https://thinh-2149.github.io/two-port-packet-switch/) · [GitHub Actions](https://github.com/Thinh-2149/two-port-packet-switch/actions/workflows/verify.yml)

## Circuit

```mermaid
flowchart LR
    A["Two source streams"] --> B["Destination decode"] --> C["Per-output arbiter"] --> D["Packet ownership and ready"] --> E["Output transfers"]
```

## Signal interface

| Signal | Direction | Width (bits) | Meaning |
| --- | --- | --- | --- |
| `clk` | in | 1 | Rising-edge clock. |
| `reset` | in | 1 | Active-high synchronous reset. |
| `in_valid`, `dest`, `last` | in | 2 | One bit per input. Destination is 0 or 1. Last marks the final byte. |
| `ready` | in | 2 | One acceptance enable per output. |
| `data0`, `data1` | in | 8 | One payload byte per input. |
| `accepted` | out | 2 | One handshake bit per input. |
| `out_valid`, `out_last` | out | 2 | Selected output validity and end-of-packet bits. |
| `out0`, `out1` | out | 8 | Selected outgoing byte for each output. |

Clock and reset are synchronous to the rising edge. Apply reset for at least one rising edge before driving a transaction.

## Experiments and checks

- **Independent routes.** Move a byte on both outputs on one edge. O0 accepted 11 and O1 accepted 22 on clock 1.
- **Contended output.** Send two two-byte packets to output 0. O0 received A1 A2 B1 B2 with no interleaving.
- **Pause mid-packet.** Stall after A1, then release the output. A2 held during the stall and was accepted once on resume.

The interactive controls run a JavaScript model. Open **Recorded RTL samples** to inspect captured simulator output for the deployed commit. Both inputs target output 0. A stall holds A1, then A2 completes its packet before B1.

## Reproduce

Install Icarus Verilog, Yosys, Node.js and Bash. From the repository root run

```sh
bash verify.sh
python3 -m http.server 8000 --directory dist
```

Open `http://localhost:8000/` to explore the locally built page. The self-checking SystemVerilog testbench stops on an incorrect result. Yosys synthesizes the top module and runs `check -assert` on its netlist. The `rtl-verification` artifact includes the VCD waveform, CSV and JSON samples, simulation and synthesis logs, and the synthesized JSON netlist. The final Actions job opens the deployed revision at 390 px, runs all three browser scenarios and validates the source link and recorded samples.
