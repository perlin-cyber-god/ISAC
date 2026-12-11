# RTL to GDSII — NPTEL Course Notes

Follow a digital design from Verilog and logic synthesis to physical layout, silicon test, and verification. Each chapter includes a recap and questions to try from memory.

## Contents

- [01 Logic synthesis and chip planning](#01-logic-synthesis-and-chip-planning)
- [02 Physical design and design closure](#02-physical-design-and-design-closure)
- [03 Verification, manufacturing, and silicon test](#03-verification-manufacturing-and-silicon-test)
- [04 Verilog fundamentals and simulation scheduling](#04-verilog-fundamentals-and-simulation-scheduling)
  - [Processes, update events, and evaluation events](#9-processes-update-events-and-evaluation-events)
  - [Simulation time and the timing wheel](#10-simulation-time-and-the-timing-wheel)
  - [The stratified Verilog event queue](#11-the-stratified-verilog-event-queue)
  - [Race conditions and how to recognize them](#12-race-conditions-and-how-to-recognize-them)
- [05 Testbenches and coverage](#05-testbenches-and-coverage)
- [06 RTL synthesis — From Verilog to hardware](#06-rtl-synthesis--from-verilog-to-hardware)
  - [Parsing — From tokens to a syntax tree](#1-parsing--from-tokens-to-a-syntax-tree)
  - [Elaboration — Resolve connections and build the hierarchy](#2-elaboration--resolve-connections-and-build-the-hierarchy)
  - [Parameters — One definition, different interfaces](#3-parameters--one-definition-different-interfaces)
  - [Which constructs synthesize?](#4-which-constructs-synthesize)
  - [Combinational logic — Assign, if-else, and case](#5-combinational-logic--assign-if-else-and-case)
  - [Clock edges, resets, and assignment ordering](#6-clock-edges-resets-and-assignment-ordering)
  - [For loops — A four-bit ripple-carry adder](#7-for-loops--a-four-bit-ripple-carry-adder)
  - [Functions — One return value can contain several fields](#8-functions--one-return-value-can-contain-several-fields)
  - [Resource sharing — Trade operators for selection logic](#9-resource-sharing--trade-operators-for-selection-logic)
  - [Resource unsharing — Compute early, select late](#10-resource-unsharing--compute-early-select-late)
  - [Compiler optimizations — Constants, common expressions, and simpler operators](#11-compiler-optimizations--constants-common-expressions-and-simpler-operators)
- [07 Formal verification and binary decision diagrams](#07-formal-verification-and-binary-decision-diagrams)
  - [From selected tests to a proof](#1-from-selected-tests-to-a-proof)
  - [Shannon expansion — Turn a function into two choices](#2-shannon-expansion--turn-a-function-into-two-choices)
  - [Building a decision tree and reading an OBDD](#3-building-a-decision-tree-and-reading-an-obdd)
  - [Isomorphism and the two reduction rules](#4-isomorphism-and-the-two-reduction-rules)
  - [Why canonicity and variable order matter](#5-why-canonicity-and-variable-order-matter)
  - [SAT and UNSAT — Can the formula become 1?](#6-sat-and-unsat--can-the-formula-become-1)
  - [Conjunctive normal form — All clauses must hold](#7-conjunctive-normal-form--all-clauses-must-hold)
  - [k-SAT — Limit the literals per clause](#8-k-sat--limit-the-literals-per-clause)
  - [DPLL — Decisions, propagation, and backtracking](#9-dpll--decisions-propagation-and-backtracking)
  - [Model checking — Properties over clock cycles](#10-model-checking--properties-over-clock-cycles)
  - [BDD model checking — Sets, image, and pre-image](#11-bdd-model-checking--sets-image-and-pre-image)
  - [Worked FSM — Forward and backward reachability](#12-worked-fsm--forward-and-backward-reachability)
  - [Bounded model checking — Ask SAT for a trace](#13-bounded-model-checking--ask-sat-for-a-trace)
  - [Equivalence checking — Compare two versions of a design](#14-equivalence-checking--compare-two-versions-of-a-design)
  - [Combinational equivalence — Match points and build miters](#15-combinational-equivalence--match-points-and-build-miters)
  - [Combinational equivalence — Interpret and debug results](#16-combinational-equivalence--interpret-and-debug-results)
- [08 Technology libraries and cell timing](#08-technology-libraries-and-cell-timing)
  - [Library views and cell characterization](#1-library-views-and-cell-characterization)
  - [Liberty structure and timing arcs](#2-liberty-structure-and-timing-arcs)
  - [Slew and propagation delay](#3-slew-and-propagation-delay)
  - [Delay and slew tables](#4-delay-and-slew-tables)
  - [Setup and hold constraints](#5-setup-and-hold-constraints)
  - [Static timing analysis and synchronous data propagation](#6-static-timing-analysis-and-synchronous-data-propagation)
  - [Double clocking, zero clocking, and skew](#7-double-clocking-zero-clocking-and-skew)
  - [Setup from the clock source and the timing constraints](#8-setup-from-the-clock-source-and-the-timing-constraints)
  - [Timing graph, delay calculator, and interconnect models](#9-timing-graph-delay-calculator-and-interconnect-models)
  - [Arrival time, required time, and slack on a graph](#10-arrival-time-required-time-and-slack-on-a-graph)
  - [Slew propagation and graph versus path analysis](#11-slew-propagation-and-graph-versus-path-analysis)
  - [PVT and RC corners, MMMC, and on-chip variation](#12-pvt-and-rc-corners-mmmc-and-on-chip-variation)
- [09 Tcl and SDC for VLSI](#09-tcl-and-sdc-for-vlsi)
  - [Tcl fundamentals for EDA scripts](#1-tcl-fundamentals-for-eda-scripts)
  - [Where constraints come from](#2-where-constraints-come-from)
  - [Primary clocks, generated clocks, and clock margins](#3-primary-clocks-generated-clocks-and-clock-margins)
  - [Input and output constraints at the design boundary](#4-input-and-output-constraints-at-the-design-boundary)
  - [False paths and multicycle paths](#5-false-paths-and-multicycle-paths)
  - [Technology mapping and timing-driven optimization](#6-technology-mapping-and-timing-driven-optimization)
  - [Fanout optimization with buffers](#7-fanout-optimization-with-buffers)
  - [Shannon restructuring with a late select signal](#8-shannon-restructuring-with-a-late-select-signal)
  - [Retiming across a combinational gate](#9-retiming-across-a-combinational-gate)
- [10 CMOS power analysis and optimization](#10-cmos-power-analysis-and-optimization)
  - [1. Where CMOS power goes](#1-where-cmos-power-goes)
  - [2. Liberty power and signal activity](#2-liberty-power-and-signal-activity)
  - [3. DVFS, power gating, and clock gating](#3-dvfs-power-gating-and-clock-gating)
- [11 Design for testability](#11-design-for-testability)
  - [1. Fabricated-die and structural testing](#1-fabricated-die-and-structural-testing)
  - [2. Stuck-at faults and test vectors](#2-stuck-at-faults-and-test-vectors)
  - [3. Controllability, observability, and scan](#3-controllability-observability-and-scan)
  - [4. Muxed-D scan cells and the three modes](#4-muxed-d-scan-cells-and-the-three-modes)
  - [5. Stitch a chain and follow a test pattern](#5-stitch-a-chain-and-follow-a-test-pattern)
  - [6. Scan design flow from preparation to ATPG](#6-scan-design-flow-from-preparation-to-atpg)
  - [7. ATPG and the language of paths](#7-atpg-and-the-language-of-paths)
  - [8. Path sensitization worked example](#8-path-sensitization-worked-example)
  - [9. Backtracking, reconvergence, and redundant faults](#9-backtracking-reconvergence-and-redundant-faults)
- [12 CMOS fabrication and interconnect parasitics](#12-cmos-fabrication-and-interconnect-parasitics)
  - [1. Ion implantation and dopant activation](#1-ion-implantation-and-dopant-activation)
  - [2. Wells, shallow trench isolation, and threshold implants](#2-wells-shallow-trench-isolation-and-threshold-implants)
  - [3. Gate, source, drain, and local connections](#3-gate-source-drain-and-local-connections)
  - [4. Copper dual damascene and the metal stack](#4-copper-dual-damascene-and-the-metal-stack)
  - [5. Wire resistance and skin effect](#5-wire-resistance-and-skin-effect)
  - [6. Overlap, lateral, and fringe capacitance](#6-overlap-lateral-and-fringe-capacitance)
  - [7. Base delay and dynamic delay](#7-base-delay-and-dynamic-delay)
  - [8. How crosstalk creates a glitch](#8-how-crosstalk-creates-a-glitch)
  - [9. When glitches cause functional failures](#9-when-glitches-cause-functional-failures)
  - [10. Plasma charging and antenna rules](#10-plasma-charging-and-antenna-rules)
  - [11. Technology LEF and cell library LEF](#11-technology-lef-and-cell-library-lef)
- [Documentation Update Log](#documentation-update-log)

---

## 01 Logic synthesis and chip planning

Your starting point is the standard ASIC synthesis model. RTL describes the required behavior, Liberty describes the available cells, and SDC describes the timing requirements. The main output is a mapped gate-level netlist.

### 1. What the three synthesis inputs do

RTL (.v or .sv) describes operations and the clock edges that update state. A conditional assignment can describe a mux. A clocked assignment can describe a flip-flop.

Liberty (.lib) is the cell catalog. It describes pin directions, logic functions, cell area, and timing and power models. A cell’s delay can depend on how fast its input changes and how much capacitance its output drives. Libraries can characterize the same cells at different process, voltage, and temperature (PVT) corners.

SDC (.sdc), or Synopsys Design Constraints, defines clocks, external input/output timing, and valid timing exceptions. With time units of ns, the command below gives clk a 10 ns period, or 100 MHz. Different tools and flows consume these constraints differently. The same timing intent also guides static timing analysis and physical implementation.

```tcl
create_clock -name clk -period 10 [get_ports clk]
```

[Yosys technology mapping](https://yosyshq.readthedocs.io/projects/yosys/en/latest/using_yosys/synthesis/techmap_synth.html)

[OpenSTA constraint examples](https://github.com/The-OpenROAD-Project/OpenSTA/blob/master/doc/Examples.md)

### 2. One circuit in RTL, schematic, and netlist form

The signal `select` chooses `a` at 1 and `b` at 0. The internal wire y carries that value. On each rising edge of clk, the flip-flop samples y and updates out. Between rising edges, out holds its stored value. This example has no reset or guaranteed power-up value.

```verilog
module top(input a, b, clk, select, output reg out);
    wire y;
    assign y = select ? a : b;
    always @(posedge clk) begin
        out <= y;
    end
endmodule
```

```mermaid
flowchart LR
    n0["b"]
    n1["2:1 multiplexer"]
    n2["Rising-edge D flip-flop"]
    n3["out"]
    n4["a"]
    n5["select"]
    n6["clk"]
    n0 -->|"0"| n1
    n1 -->|"D = y"| n2
    n2 -->|"Q"| n3
    n4 -->|"1"| n1
    n5 -->|"S"| n1
    n6 -->|"Clock"| n2
```

Read the schematic back into Verilog by naming each cell instance and wiring its pins. MUX2_X1 and DFF_X1 below are example library names. A real library determines the exact cell names, pin spellings, and behavior. Use this top module in place of the RTL version when reading the example netlist.

```verilog
module top(input a, b, clk, select, output wire out);
    wire y;
    MUX2_X1 u_mux (.A(b), .B(a), .S(select), .Z(y));
    DFF_X1 u_ff (.D(y), .CK(clk), .Q(out));
endmodule
```

Here the example mux chooses pin A at S=0 and pin B at S=1. That is why .A connects to b and .B connects to a. The RTL describes a conditional operation and a clocked update. The mapped netlist explicitly lists the cells and their connections. Both can be written in Verilog. The flip-flop’s Q pin drives out in the structural version, so out is declared as a wire.

**Worked clock trace.** Set `a=1` and `b=0` throughout. With `select=0`, the first rising edge captures 0. Change `select` to 1 between edges. The mux output changes to 1 immediately in the ideal RTL model, while the flip-flop keeps 0. The next rising edge captures 1.

| Event | Select | Mux output `y` | Stored `out` after the event |
| --- | ---: | ---: | ---: |
| First rising edge | 0 | 0 | 0 |
| Select changes while clock is low | 1 | 1 | 0 |
| Second rising edge | 1 | 1 | 1 |

**Run the trace.** Save the first `top` module above as `top.v`, and save this testbench as `tb.v`. The checks sample after the nonblocking update has taken effect. Change the stimulus and expected values together to explore other mux selections.

```verilog
`timescale 1ns/1ps
module tb;
    reg a = 1, b = 0, clk = 0, select = 0;
    wire out;
    top dut (.a(a), .b(b), .clk(clk), .select(select), .out(out));

    initial begin
        #5 clk = 1;
        #1 if (out !== 1'b0) $fatal(1, "First edge must capture b");
        #4 clk = 0;
        #2 select = 1;
        #1 if (dut.y !== 1'b1 || out !== 1'b0)
            $fatal(1, "Mux changes while the register holds");
        #2 clk = 1;
        #1 if (out !== 1'b1) $fatal(1, "Second edge must capture a");
        $display("PASS: mux and flip-flop trace");
        $finish;
    end
endmodule
```

```sh
iverilog -g2012 -s tb -o mux_demo top.v tb.v
vvp mux_demo
```

[MIT Computation Structures, combinational and sequential logic](https://www.ocw.mit.edu/courses/6-004-computation-structures-spring-2017/)

### 3. Design, ports, nets, instances, and pins

**Design and ports.** top is the design module. a, b, clk, select, and out are its boundary ports. They are logical interfaces. At the top level of a chip, some logical ports can connect to physical I/O cells, pads, or bumps.

**Cell and instance.** MUX2_X1 is a reusable cell definition. u_mux is one occurrence of that cell inside top. Instantiating it creates a named occurrence and connects its pins to signals in the parent module. A different mux instance would have different wiring and its own name. An instance can also refer to a whole child module.

**Library pin and instance pin.** D is the input pin defined on the DFF_X1 cell. u_ff/D is that specific pin on instance u_ff. In .D(y), D is the pin name and y is the connected signal.

**Net.** y is the logical connection driven by u_mux/Z and used by u_ff/D. Both endpoints refer to the same signal. Physical routing later implements that connection in metal.

### 4. How logic optimization and technology mapping work

The RTL provides the behavior, the library provides legal cell implementations, and the timing constraints guide the choices made during synthesis.

```mermaid
flowchart LR
    RTL["RTL"] --> E["Elaborate and infer logic"]
    E --> O["Optimize logic"]
    O --> M["Map to technology cells"]
    L["Liberty cell models"] --> M
    C["SDC timing constraints"] --> O
    C --> M
    M --> N["Mapped netlist"]
```

**Elaborate the RTL.** Resolve the module hierarchy, parameters, and generate statements. Infer operators such as muxes, adders, and registers. These can be represented as generic logic before the tool chooses implementation cells. [Chapter 06](#06-rtl-synthesis--from-verilog-to-hardware) walks through the front end and gives worked inference examples.

**Optimize the logic network.** Propagate constants, remove unused logic, simplify Boolean expressions, and share worthwhile common terms. For example, `f = (a & b) | (a & c)` can become `f = a & (b | c)`. Factoring changes which gates and paths the mapper can use. Sharing may raise fanout, so its value depends on the whole network.

**Map to the library.** Cover pieces of the generic logic network with cells that implement the same functions. The mux can map to a MUX2 cell if one is available, or to equivalent simpler gates. Cell selection and drive strength can change cell area, timing, and power. A higher-drive cell can help a heavily loaded net while increasing area and the load on its own input driver.

Check the two jobs separately. Logical equivalence checks that the gate-level design preserves the RTL’s intended behavior under the verification assumptions. Static timing analysis (STA) checks whether the chosen implementation satisfies the timing requirements. Passing either check leaves the other to be verified.

**Why K-maps stop scaling.** An n-input truth table or K-map has 2ⁿ entries. Four inputs give 16 cells and 20 give 1,048,576. A K-map can simplify a small function. A whole chip also calls for decisions about shared logic, logic depth, delay, load, and real library cells across many signals.

**What tools do.** They represent the logic as a network and rewrite small neighborhoods repeatedly. For example, ABC uses an AND-inverter graph (AIG), a graph with two-input AND nodes and edge inversions. During mapping, a tool can examine a cut, a small set of signals feeding a logic cone, and check whether a library cell matches the Boolean function at that cone’s output. Heuristics balance area and timing across the network.

[Berkeley ABC synthesis and verification](https://people.eecs.berkeley.edu/~alanmi/abc/abc.htm)

### 5. From the mapped netlist to physical design

The netlist defines what connects to what. Physical design also needs timing constraints, cell models, and a floorplan. Liberty supplies electrical models. LEF supplies physical abstractions such as cell outlines, pin locations, routing obstructions, and technology rules for routing layers. The floorplan supplies the die/core boundaries and regions for cells and macros.

**Chip planning and floorplanning.** Set up blocks, die and core dimensions, macro positions, I/O locations, standard-cell rows, and power distribution.

**Placement.** Choose legal locations for individual standard-cell instances. Timing, estimated wire length, and congestion influence those choices.

**Clock tree synthesis (CTS).** Insert and place clock buffers or inverters and build a distribution network to clock sinks. Control insertion delay, skew between sinks, and clock transition times.

**Global routing.** Assign approximate paths and routing resources while estimating congestion.

**Detailed routing.** Choose exact tracks, wires, and vias while honoring routing rules and expected connectivity.

**Engineering change order (ECO).** Make a targeted late change, such as resizing a cell to fix timing. Recheck the affected timing and physical verification. ECOs occur as needed throughout closure.

**Write GDSII.** Stream out the final layout geometry, including the required cell and macro layout views. Signoff uses checks such as design rule checking (DRC), layout versus schematic (LVS), and post-route timing with extracted parasitics.

[OpenROAD RTL-to-GDS flow tutorial](https://github.com/The-OpenROAD-Project/OpenROAD-flow-scripts/blob/master/docs/tutorials/FlowTutorial.md)

### 6. Chip planning, macros, and on-chip memory

**Partitioning.** Split a design into subsystems such as a CPU core, SRAM banks, and an I/O subsystem. Logical hierarchy can organize the RTL. A physical partition gives selected blocks regions or boundaries when that suits the implementation.

**Die and core.** The die is the full silicon footprint. The core is the interior implementation region. Decide how large both regions should be, how blocks face one another, and where to leave routing channels or keepout space. Standard cells occupy legal rows. Hard macros occupy larger, fixed-size footprints.

**Hard macros.** A hard macro is a predesigned physical block with a fixed internal layout and pin locations. SRAM blocks, PLLs, and analog IP are common examples. The placer treats the block as a unit and the router connects to its exposed pins. A soft IP block supplied as RTL goes through synthesis and implementation.

**How memory stores bits.** A small register array can use flip-flops for storage plus decoding and selection logic. A typical SRAM macro uses dense bitcells, often six transistors per bit. Two cross-coupled inverters hold each bit while powered, and two access transistors connect the stored nodes to bitlines when a wordline is enabled. Row decoders select the wordline, sense amplifiers detect small bitline differences during reads, and write drivers force new values during writes.

**How memory is defined.** A 256 × 32 SRAM stores 256 words of 32 bits, or 8,192 bits (1 KiB). It needs 8 address bits. A designer specifies depth, word width, port configuration, and timing behavior, then selects or generates a compatible macro. RTL can instantiate the macro directly or infer an array for a flow with memory-mapping support. Typical views include a Verilog model for integration and simulation, Liberty for timing, LEF for physical planning, and GDSII for layout.

**I/O and power planning.** Choose where signal and power I/O cells, pads, or bumps connect to the package. Plan VDD and ground delivery with rings, straps or meshes, and standard-cell rails as appropriate. Give macros power connections and leave routes for their signal pins.

[OpenRAM memory compiler](https://openram.org/)

### Recap and self-check

RTL describes behavior. Liberty gives cell choices and their electrical models. SDC defines timing requirements. A mapped netlist names cell instances and connections. A routed layout adds the physical geometry.

Explain the circuit from memory in three sentences. What picks y? When does out update? If select changes between rising edges, what can happen to y and what happens to out?

Check your answer. The mux picks y. The flip-flop captures y on the rising edge of clk. A change in select can change y immediately after mux delay, while out holds until a clock edge.

## 02 Physical design and design closure

A mapped netlist tells us which pins must connect. Physical design decides where to put the cells and how to build those connections in metal. Design closure is the process of iterating until the implementation meets the project’s signoff requirements.

### 1. From chip planning to standard-cell placement

**Chip planning** starts with the big pieces. Decide the die and core dimensions, roughly arrange hard macros such as SRAM banks, and reserve space for standard-cell rows, I/O, power, and routing channels. Macro positions can be refined before they are fixed. Macro pin access matters as much as the block outline.

**Standard-cell placement** is highly automated. The EDA tool assigns locations to thousands or millions of instances. Global placement finds approximate positions. Legalization and detailed placement put the cells in valid row sites without overlap and refine their positions.

**Placement balances wire length, timing, and routability**. Shorter wires often help, while timing-driven placement gives extra attention to critical paths. The critical path for a given setup analysis is the path with the least slack. The shortest total wire length can still produce a hard-to-route design.

**Congestion** occurs when routing demand exceeds the capacity of a region or edge on relevant layers. If a channel has capacity for 12 equivalent tracks and estimated demand is 16, its overflow is 4. Spreading cells, widening a macro channel, or changing a macro’s orientation can ease a hotspot. Global routing can help estimate congestion while placement is still being refined.

[OpenROAD timing- and routability-driven placement](https://openroad.readthedocs.io/en/latest/main/openroad/gpl/README.html)

### 2. Power delivery network (PDN) and IR drop

**The PDN** carries power from the supply entry points, often pads or bumps, to macros and standard cells. A typical on-chip grid uses wide metal straps or a mesh, vias between layers, and local VDD and VSS rails. VSS provides the return path. Power planning begins during floorplanning because the grid needs metal resources and clearance around macros.

**Power metal and vias** have finite resistance. When cells draw current, the path develops a voltage drop. For a simple path, ΔV = I × R. With a 1.00 V source, 100 mA through a 0.25 Ω effective VDD path gives a 25 mV drop. The local VDD is 0.975 V if the local ground is ideal. A 10 mV rise in local VSS would reduce the effective supply across the cell further, to 0.965 V.

**The design goal** is to keep the effective supply inside its allowed range at the required conditions. The IR-drop budget comes from the project’s voltage and timing margins. Wider straps, more parallel paths, extra vias, or additional supply entry points can reduce resistance. Static IR-drop analysis checks the grid under a modeled current load. Dynamic voltage droop also depends on switching activity and the transient response of the supply network.

[OpenROAD static IR-drop analysis](https://openroad.readthedocs.io/en/latest/main/openroad/psm/README.html)

### 3. Clock tree synthesis (CTS)

**CTS** chooses a clock distribution topology and inserts and places clock buffers or inverters. The result defines how the clock source branches out to sinks such as flip-flop clock pins. Clock routing turns those branches into metal and vias. The exact boundary between CTS and physical clock routing depends on the flow.

**Clock skew** is the difference in arrival time at two sinks. Arrivals at 120 ps and 150 ps give 30 ps of skew. A balanced structure can help, and the tool also accounts for branch loads, buffers, and wire delays. The goal is controlled skew, insertion delay, and transition time within the timing requirements. Some flows deliberately use useful skew to improve timing.

[OpenROAD clock tree synthesis](https://openroad.readthedocs.io/en/latest/main/openroad/cts/README.html)

### 4. Global routing and detailed routing

Routing connects large numbers of nets through limited tracks and vias. The router balances wire length, via count, available routing resources, and timing while respecting obstructions, pin access, and geometric rules.

**Global routing** is the planning stage. The router divides the region into coarse tiles called global cells (GCells). It estimates the routing capacity between tiles by layer and assigns approximate routes. The output can be routing guides that record which regions and layers the detailed router should use.

**Detailed routing** creates the wire and via geometry for each net. It chooses exact tracks and connects actual pins while honoring rules such as minimum spacing, wire width, and enclosure around vias. If a dense cluster has insufficient pin access even after rerouting, the flow may return to placement.

[OpenROAD RTL-to-GDSII flow tutorial](https://openroad-flow-scripts.readthedocs.io/en/latest/tutorials/FlowTutorial.html)

### 5. Optimization, ECOs, and design closure

Optimization happens throughout physical design. A buffer can split a long, heavily loaded wire. Resizing can improve drive strength. Moving cells or changing a route can reduce wire delay, congestion, or coupling. Each fix can affect other checks, so the flow analyzes the result again.

**An engineering change order (ECO)** is a targeted late change. Examples include adding a buffer to fix a hold violation or rerouting a net to avoid a spacing violation. Update the affected layout and recheck timing, connectivity, and any other affected signoff requirements.

**The flow is iterative**. Implement → estimate or extract parasitics → analyze → fix → recheck. The fix determines where the loop returns. A congestion hotspot can send you back to placement. A weak power grid can send you back to the PDN. A timing or crosstalk issue may be fixed locally through sizing, buffering, or rerouting.

**Design closure** means meeting the required checks. These typically cover setup and hold timing, power and supply integrity, signal integrity such as crosstalk, and physical verification such as DRC and LVS. Late analysis uses extracted wire resistance and capacitance. The project defines which modes and corners must pass.

### 6. GDSII stream-out and tapeout

**GDSII stream-out** writes the layout geometry by layer, including the required cell and macro layout views. The layout can be generated for verification before final release. Tapeout is the formal release of the approved layout and required handoff data for fabrication.

### Recap and self-check

Planning arranges blocks and infrastructure. Placement positions standard cells. CTS builds the clock tree. Global routing plans paths. Detailed routing draws wires and vias. Closure repeats analysis and fixes until signoff requirements are met.

**Check yourself**. If the PDN drop exceeds its budget, which infrastructure do you strengthen? If 16 routes compete for 12 tracks, what is the overflow? Which stage chooses the exact tracks and vias?

**Answers**. Strengthen the power grid or its supply paths. The overflow is 4. Detailed routing chooses the exact tracks and vias.

## 03 Verification, manufacturing, and silicon test

### 1. Functional verification before fabrication

Functional verification asks whether a design behaves as specified. Start early, fix the cause of each failure, and rerun a regression suite after RTL changes, synthesis, or later implementation changes as appropriate. Verification effort tends to grow with the number of states, clock domains, interfaces, and interactions. A small early fix can prevent expensive downstream rework.

**Simulation with test vectors**. Feed the RTL simulator test inputs and use a C, C++, or MATLAB reference model to compute expected responses. A testbench scoreboard compares actual and expected results, accounting for pipeline latency, handshakes, and fixed-point behavior. [Chapter 05](#05-testbenches-and-coverage) builds a small self-checking testbench. For the RV32I core, compare committed register writes, memory writes, and traps against the C instruction-set model.

**Strengths and limits**. Simulation gives fast feedback for many practical scenarios and is versatile across long input sequences and system interactions. It checks the cases actually exercised. Directed tests target suspected corner cases. Constrained-random tests and coverage also help explore beyond them. Coverage shows what was exercised under its definitions, and a passing regression establishes the results of that suite.

**Formal property checking and model checking**. Write a property such as “a write request to x0 never changes x0” and specify legal inputs and reset behavior. The tool searches for a counterexample across allowed behaviors, often using symbolic reasoning. Bounded model checking covers a stated number of cycles. A successful unbounded proof covers all reachable behaviors under the model and assumptions. Complex designs can hit time or memory limits. [Chapter 07](#07-formal-verification-and-binary-decision-diagrams) works through Boolean representations and equivalence checking.

**Combinational equivalence checking (CEC)**. Compare a reference design and its transformed version across all input combinations at matched comparison points. A miter can XOR corresponding outputs and ask whether any mismatch is possible. For sequential circuits with matched registers, the check can compare the combinational logic between registers. If retiming changes the register alignment, sequential equivalence may be needed. Equivalence establishes agreement between the two versions under the comparison model. The specification is checked separately.

[YosysHQ formal verification modes](https://yosyshq.readthedocs.io/projects/sby/en/stable/)

### 2. Static timing and physical verification

**Static timing analysis (STA)**. On an ordinary single-clock, single-cycle path, one flip-flop launches data and the next samples it on the following active edge. The setup check asks whether the latest data arrives in time before that edge. The hold check asks whether the earliest new data can disturb the value just sampled, typically at the same nominal edge. STA evaluates timing paths without applying functional test vectors.

**Inputs and output**. STA reads a netlist, Liberty timing models, and SDC constraints. Post-route STA also uses extracted wire parasitics, often in SPEF. The timing report is the output. It shows paths, arrival times, required times, and slack. In a simplified 1.00 ns setup path with zero skew and uncertainty, 0.10 ns clock-to-Q + 0.70 ns data path + 0.08 ns setup gives 0.12 ns of positive setup slack.

**DRC** checks manufacturing geometry rules such as minimum metal width, spacing, and via enclosure. ERC checks electrical usage or reliability rules, such as allowable voltage-domain connections or suspect floating wells, depending on the rule deck. LVS extracts devices and connectivity from the layout and compares them with the reference circuit. A spacing error is a DRC issue. A missing connection can show up in LVS. SDC timing constraint checks belong to timing analysis.

[OpenSTA inputs, constraints, and timing reports](https://github.com/The-OpenROAD-Project/OpenSTA/blob/master/doc/Examples.md)

[Verification and signoff checks in an SoC flow](https://www.dt.tu-darmstadt.de/fileadmin/user_upload/Industriekolloquium-2025/Racyics_GmbH_-_From_Specification_to_SoC_-_Design_flow_of_a_SoC_IC.pdf#page=61)

### 3. Testing manufactured silicon and designing for test

Verification tests a design model against its intended behavior. Manufacturing test measures real dies to detect physical faults and out-of-spec behavior. Examples include opens, shorts or bridges, weak vias, and changes in timing, leakage, or other parameters. Lithographic distortion can matter if it alters function, timing, or reliability. An electrically inconsequential variation may produce no test signature. Harmful defects can also escape when the relevant behavior is untested.

**Design for test (DFT)** is added while designing the chip. Scan chains let the tester load and observe internal flip-flop state. ATPG generates patterns for modeled faults. Memory built-in self-test exercises SRAM arrays. Testability improves when internal states are easier to control and observe.

### 4. How automatic test equipment (ATE) checks a die

**Fabricated die → DUT**. The manufactured die is the device under test. At wafer sort, the prober aligns the wafer and brings probe needles or contacts on the probe card onto the die’s test pads.

**ATE, test head, and probe card**. The test program controls the sequence and limits. The test head contains electronics that drive signals and make measurements. The probe card provides the electrical interface to the wafer. At packaged final test, a handler and socket commonly serve the connection role.

**Test patterns → die**. The ATE supplies power, clocks, and input vectors or scan patterns at defined levels and times. The die responds electrically.

**Actual responses and expected responses → Match?** The tester samples the real pin outputs or measures values such as current. Expected bits, compare masks, timing windows, and electrical limits come from the test program. The comparison allows the appropriate tolerances and ignores masked positions.

**Yes → Test Pass (Accept)**. The device met the applied criteria and can move on or be assigned a passing bin. No → Test Fail (Reject or Diagnose). Log the failure and bin the device accordingly. Diagnosis may use the failing pattern and pins to narrow likely fault locations.

[Advantest wafer test, test head, and package test glossary](https://www.advantest.com/en/investors/ir-library/glossary/)

### 5. Die yield, clustering, fault coverage, and defect level

**Die yield** is the fraction of manufactured dies judged good under a defined criterion. The negative-binomial defect-limited yield model is Y = (1 + AD/α)^(−α). Multiply Y by 100 for percent. A is the effective defect-sensitive area, sometimes approximated by die area. D is the average density of yield-relevant defects, in compatible units. α \> 0 is the clustering parameter. Smaller α means stronger clustering. As α tends to infinity, the model tends to Poisson yield exp(−AD).

**Which distribution gives higher yield?** At fixed AD, stronger clustering gives higher defect-free die yield in this model. Several defects can land on a die that was already spoiled, leaving more other dies clean. With AD = 1, α = 0.5 gives about 57.7% yield, α = 1 gives 50%, and the weak-clustering Poisson limit gives about 36.8%. Reducing the average defect density D is a separate improvement. At fixed D and α, increasing A lowers the predicted yield.

**Fault coverage** is the fraction of the specified modeled faults detected by the test patterns, with the reporting convention defining the denominator. Defect level is the fraction of shipped or test-passing units that still contain a defect under the quality definition, often reported as defective parts per million. A high stuck-at coverage number alone cannot establish coverage of every real physical defect.

**Optional model**. In the simplified Williams–Brown relation, DL = 1 − Y^(1 − T), where Y is pre-test yield and T is modeled fault coverage, both as fractions. Y = 0.80 and T = 0.99 give roughly 2,229 defective parts per million among passing units under the model. Actual outgoing quality depends on how well the model and screens represent real defects.

[May and Spanos on negative-binomial yield](https://www.gacbe.ac.in/images/E%20books/Fundamentals%20of%20Semiconductor%20Manufacturing%20and%20Process%20Control%20G.%20May%20C.%20Spanos.pdf#page=172)

[Texas Instruments testability primer and defect-level model](https://www.ti.com/lit/an/ssya002d/ssya002d.pdf)

### 6. Mask fabrication and resolution enhancement

A photomask or reticle encodes the pattern for a lithography exposure. Projection optics transfer the optical image to resist on the wafer, often with reduction. The mask pattern can be deliberately altered so that the wafer prints closer to the intended geometry.

**Data preparation**. Take the intended layer data, apply corrections and any required mask splitting, then convert complicated polygons into shapes or shot data the mask writer can use. Fracturing into rectangles and trapezoids is common for variable-shaped-beam writers. Other writers use different data representations.

**Mask writing**. A common transmissive DUV mask example starts with a glass or fused-silica blank, an absorber film such as chromium, and a resist coat. A writer exposes the resist, the resist is developed, and the exposed absorber is etched according to the chosen mask process. The remaining resist is stripped. E-beam writing is common for advanced masks. Laser writers can also be used where their resolution fits.

**Quality checks and protection**. Inspect for missing or extra material, measure feature size and placement, and repair repairable defects. Where used, a pellicle holds particles away from the mask’s focal plane. Clean handling and storage protect the finished mask.

**Why 193 nm light?** Argon-fluoride excimer lasers produce 193 nm deep ultraviolet light. A shorter wavelength captures finer optical detail for a given process factor and numerical aperture. The Rayleigh relation is CD ≈ k₁λ/NA. Diffraction spreads light at edges, and finite lens aperture limits the fine spatial detail the system collects. That can round corners, pull back line ends, and change printed widths in dense versus isolated areas.

**Optical proximity correction (OPC)**. Pre-compensate the mask for predictable printing distortion. A hammerhead widens the line end to counter line-end pullback. A serif adds a small corner feature to improve corner fidelity, with subtractive corner corrections also possible. A mousebite is a small cutout used to correct local edge or corner overprinting. The right correction depends on neighborhood, mask tone, and process. See the labeled figure in the reference below.

**Double patterning**. In a two-exposure, two-etch example, split tightly spaced features into two interleaved masks. A final 40 nm pitch could come from two 80 nm pitch patterns offset by 40 nm. Each exposure sees wider spacing and therefore needs less resolving power for that pitch. The scanner’s optical resolution and wavelength stay the same. The process must control overlay error between the two patterns.

[Photronics mask writing and inspection](https://www.photronics.com/integrated-circuits-ic/our-technology/)

[ASML on 193 nm ArF light and the Rayleigh criterion](https://www.asml.com/en/technology/lithography-principles/light-and-lasers)

[MIT Lincoln Laboratory OPC examples, Figure 2](https://archive.ll.mit.edu/publications/journal/pdf/vol14_no2/14_2subwavelength.pdf#page=2)

[ASML on double patterning](https://www.asml.com/en/news/press-releases/2006/asml-extends-arf-leadership)

### 7. FEOL, BEOL, packaging, and final test

**FEOL** forms the devices in and on the wafer, including transistor structures. MOL commonly forms contacts and local connections to the devices. BEOL builds the on-wafer stack of metal wires and vias that interconnect them. Wafer sort, die singulation, and packaging belong to later manufacturing operations. See [CMOS fabrication and interconnect parasitics](#12-cmos-fabrication-and-interconnect-parasitics) for the fabrication steps and the electrical behavior of the wiring stack.

**Packaging** protects the die, provides electrical connections to the board, distributes power and signals, and provides a path for heat to escape. Depending on the package, connections can use wire bonds or flip-chip bumps and a package substrate.

**Final test and burn-in**. Packaged units are tested for electrical function, performance, and limits under specified conditions. Where required, burn-in operates or stresses parts under controlled elevated temperature and electrical conditions to screen early-life failures. Products and qualification plans vary in how they apply burn-in.

**On-chip delay monitors and binning**. A ring oscillator can measure a proxy for gate and wire delay through its frequency. A replica critical path can approximate timing of a chosen path. Product-specific functional and timing tests establish qualified speed, voltage, power, or feature bins. For example, passing parts qualified at 3.0 GHz and 3.4 GHz can be sold as different product grades. The business sets the price points.

[imec on FEOL, MOL, and BEOL](https://www.imec-int.com/en/articles/view-logic-technology-roadmap)

[Intel assembly, burn-in, and final test](https://www.intel.com/content/www/us/en/newsroom/tech101/manufacturing/how-silicon-die-become-chip-packages.html)

### Recap and self-check

Simulation checks exercised behavior. Formal proofs check specified properties over the modeled behaviors. STA checks timing. DRC, ERC, and LVS check the layout. ATE measures manufactured devices. Explain in your own words why stronger clustering can raise defect-free die yield, why double patterning relaxes the pitch each mask must print, and how a passing test still leaves room for defect escapes.

## 04 Verilog fundamentals and simulation scheduling

### 1. Parallel hardware, sequential behavior, and concurrency

A CPU executes a program with defined instruction ordering and observable results. Pipelines and multiple execution units can overlap instructions internally. In HDL, you describe hardware structures that can operate together. Two adders can compute different sums at the same time because each has its own gates.

```verilog
assign sum0 = a + b;
assign sum1 = c + d;
```

Both continuous assignments are active concurrently. Separate initial blocks, always blocks, and module instances also operate concurrently in the simulation model. The simulator schedules the effects of all active processes. Two processes that read or write the same value at the same simulation time can race if their ordering is unspecified.

Syntax means how code is written. Semantics means what that code does. The statements inside one begin/end block are encountered in source order. That procedural ordering is different from sequential logic, which stores state over time. An always @\* block can infer combinational gates. An always @(posedge clk) block can infer flip-flops. Multiple flip-flops can all sample on the same edge.

### 2. Lexical tokens, widths, and bit-accurate values

The lexer reads the source as a sequence of tokens. In assign y = a & b; the tokens are assign, y, =, a, &, b, and the semicolon. The categories here are a keyword, identifiers, operators, and punctuation. A value such as 4'b10xz is a sized binary literal. Comments and separating whitespace do not become hardware.

Verilog’s four logic values are 0, 1, X (unknown), and Z (high impedance). X can represent uninitialized state or an unresolved conflict. Z means that a driver has released the signal. Each bit has its own value, so a four-bit bus can contain 1, 0, X, and Z at the same time. SystemVerilog also offers two-state types such as bit, which can represent 0 and 1.

Bit-accurate behavior includes widths, indexing, and signedness. For example, assigning the value 16 to a four-bit unsigned destination keeps its four low bits, giving 0000. Check the widths and signedness of operands when doing arithmetic.

```verilog
wire [7:0] data; // one 8-bit vector
wire low_bit = data[0]; // bit select
wire [3:0] hi = data[7:4]; // part select
reg [7:0] mem [0:15]; // array of sixteen 8-bit words
```

`mem[3]` selects a word from the array. `mem[3][0]` selects a bit within that word.

### 3. Nets, variables, tri-state, and driver strength

A net models a connection whose value comes from its drivers. wire is the usual net type. supply0 and supply1 are constant nets with supply strength. wand and wor model wired-AND and wired-OR resolution. Single-driver wire nets are the usual starting point for RTL.

A variable holds its last assigned simulation value until another procedural assignment changes it. Verilog commonly declares variables with reg. A reg may synthesize to combinational logic when all branches assign it in an always @\* block, a latch when some input cases must retain the previous value, or a flip-flop when it is updated on a clock edge.

```verilog
always @* y = a & b; // combinational if y is a reg
always @* if (en) latch_q = d; // latch if latch_q is a reg
always @(posedge clk) q <= d; // flip-flop if q is a reg
```

A tri-state driver can drive 0 or 1, or release the net with Z. On an ordinary wire, an active driver can determine the value when the other drivers are Z. Equal-strength opposing drivers resolve to X. If one driver is stronger, its value can win. In physical hardware, active opposing drivers can cause contention current. Logic strength is a simulation abstraction.

```verilog
wire bus;
assign bus = en0 ? d0 : 1'bz;
assign bus = en1 ? d1 : 1'bz;
```

When en0 and en1 are both 0 in this example, bus has no active driver and resolves to Z. If en0 and en1 are both 1 and d0 differs from d1, the default equal-strength drivers produce X. Real implementations need target-specific tri-state support. FPGA tools commonly use mux logic for internal sharing.

### 4. Modules, ports, instances, and built-in gates

A module defines a reusable hardware unit. Its input, output, and inout ports form the interface. An instance is a named copy placed inside another module. Each instance has its own connections and any state its hardware describes. With positional port connections, the declared port order controls the binding. Named connections use .port(signal), which makes the mapping explicit.

```verilog
module add #(parameter W = 8)
    (input [W-1:0] a, b, output [W-1:0] y);
    assign y = a + b;
endmodule
// Examples inside a parent module with matching signals
add #(8) u0 (a8, b8, y8); // positional
add #(.W(16)) u1 (.a(a16), .b(b16), .y(y16)); // named
```

Parameters such as W are resolved during elaboration. The two instances above describe adders of different widths. Verilog also provides gate primitives such as and, or, not, and bufif1. The primitive instance and g0(y, a, b); connects the output first, followed by the inputs.

### 5. Operators, expressions, and control statements

An operator acts on operands to produce an expression value. Operands can include literals, nets, variables, bit or part selects, concatenations, and function results. Arithmetic operators include + and −. Bitwise operators such as & combine corresponding bits. Logical operators such as && treat operands as truth values. The conditional operator sel ? a : b can describe a mux.

A reduction operator collapses a vector to one bit. &4'b1011 is 0 because at least one bit is 0. \|4'b1011 is 1 because at least one bit is 1. ^4'b1011 is 1 because there are an odd number of ones.

Use if/else for conditions and case for matching a selector. Plain case matches 0, 1, X, and Z exactly. casez treats Z and ? as wildcards. casex treats X, Z, and ? as wildcards and can hide unintended unknowns in RTL simulation. Supply defaults or otherwise cover every path in combinational code to avoid accidentally inferring a latch.

A for loop has initialization, condition, and update. while repeats until its condition is no longer true. repeat executes a body a specified number of times. A statically bounded synthesizable loop usually describes repeated hardware operations without adding clock cycles by itself. To make a multi-cycle operation, describe the state and clocked sequencing explicitly.

### 6. Procedures, events, simulation time, and waveforms

An initial block begins once at simulation time zero. It can continue later if it waits for time or an event. Testbenches use it to initialize inputs and apply stimulus. Some synthesis targets also support specific initial values, such as FPGA power-up initialization.

An always process repeats. always @\* waits for a change on a signal in its inferred sensitivity set and then runs its body. This is the usual Verilog combinational template. always @(posedge clk) waits for a rising edge. An explicit asynchronous reset template can also wake on a reset edge. In RTL, clock-edge events model synchronous updates.

Simulation tracks time and may process several scheduled events at one timestamp. Add a timescale such as \`timescale 1ns/1ps and \#10 denotes 10 ns with 1 ps precision. A waveform plots each signal’s value against simulation time. For example, a testbench can dump a VCD file using \$dumpfile and \$dumpvars. Physical propagation delay is evaluated with characterized cells and interconnect timing.

SystemVerilog extends Verilog for design and verification. It adds design constructs such as logic, always_comb, and always_ff, and verification features such as assertions, coverage, classes, and constrained randomization. always_comb also executes once at time zero. The synthesizable subset depends on the tool and target.

### 7. Functions and tasks

A classic Verilog function is called in an expression, takes input arguments, and returns a value. It executes at the current simulation time and cannot contain timing controls. For example, assign valid = is_valid(data); uses the function result in an expression.

A task is called as a statement. It can have input, output, and inout arguments and can contain delays or event controls. A testbench might call drive_packet(data); where the task waits for clock edges. Both functions and tasks can model reusable behavior. Timing-controlled tasks are generally used for simulation, and synthesis support depends on what the code describes. SystemVerilog expands the subprogram argument and return options.

### 8. Blocking and nonblocking assignments

A continuous assignment such as assign y = a & b; drives a net and reevaluates when a dependency changes. A procedural assignment runs when its process reaches the statement. In classic Verilog, those assignments normally write variables such as reg. Blocking (=) completes its assignment before the same process continues. Nonblocking (\<=) evaluates the right-hand side and schedules the update, so the process can continue.

```verilog
initial begin
    a = #10 1'b1;
    b = #30 1'b1;
    c = #20 1'b1;
end

initial begin
    p <= #10 1'b1;
    q <= #30 1'b1;
    r <= #20 1'b1;
end
```

Both initial processes start at t = 0. In the first block, the blocking delays suspend that process for 10, then 30, then 20 time units. The updates occur at t = 10 (a), 40 (b), and 60 (c). In the second block, the process reaches all three statements at t = 0, scheduling p for t = 10, q for t = 30, and r for t = 20. The chronological order is p, r, q. All six regs start X because the example gives them no initial values.

```mermaid
flowchart LR
    n0["Evaluate RHS"]
    n1["Update LHS now"]
    n2["Continue blocking process"]
    n3["Queue NBA update"]
    n4["Continue nonblocking process"]
    n5["Update LHS later"]
    n0 --> n1
    n1 --> n2
    n0 --> n3
    n3 --> n4
    n3 -->|"NBA phase"| n5
```

The position of \# matters. In q \<= \#30 d;, d is sampled immediately and q updates 30 units later. In \#30 q \<= d;, the process waits 30 units before sampling d and scheduling q. These explicit delays are simulation examples. Write clocked RTL with edge controls and ordinary nonblocking assignments.

Clocked example. In always @(posedge clk) begin q1 \<= d; q2 \<= q1; end, both right-hand sides read at the edge before the scheduled updates. If d = 1 and old q1 = 0, then the updates make q1 = 1 and q2 = 0. The two flip-flops act on the same clock edge. A common RTL convention is blocking assignments in combinational processes and nonblocking assignments for clocked state.

[IEEE SystemVerilog language reference](https://rfsoc.mit.edu/6S965/_static/F24/documentation/1800-2017.pdf)

[Cummings on Verilog assignment scheduling](https://csg.csail.mit.edu/6.375/6_375_2009_www/papers/cummings-nonblocking-snug99.pdf)

### 9. Processes, update events, and evaluation events

A **process** is something the simulator can evaluate. An `initial` block starts once. An `always` block repeats and can wait for a change or clock edge. Continuous assignments and gate primitives also react to their inputs. The simulator uses two kinds of events to propagate changes through these concurrent parts of the design.

| Event | What happens | Example |
| --- | --- | --- |
| **Update event** | The simulator applies a scheduled value to a signal or variable. A value change can wake up dependent processes. | `in1` changes from 0 to 1. |
| **Evaluation event** | The simulator runs a process or reevaluates a gate or continuous assignment. The evaluation may cause another update now or schedule one for later. | The `always` block computes `in1 & in2`. |

```mermaid
flowchart LR
    n0["Signal changes"]
    n1["Schedule dependent processes"]
    n2["Evaluate logic"]
    n3["Update signals"]
    n0 --> n1
    n1 --> n2
    n2 --> n3
    n3 --> n0
```

In the slide, `tt` is written procedurally, so it is a `reg`. For portable classic Verilog, declare `out1` as a net because the module-level `assign` drives it. The corrected example uses the same logic as the slide.

```verilog
module top(input wire in1, in2, output wire out1, out2);
    reg tt;

    and A1(out2, tt, in1);
    assign out1 = tt;

    always @(in1 or in2) begin
        tt = in1 & in2;
    end
endmodule
```

Assume the circuit has already settled with `in1 = 0` and `in2 = 1`, so `tt`, `out1`, and `out2` are all 0.

1. **Update `in1` to 1.** This wakes the `always` block and the gate `A1`. The continuous assignment reads only `tt`, so the change on `in1` does not wake it directly.
2. **Evaluate the block and the gate.** If `A1` evaluates first, it sees the old `tt = 0` and computes 0. The block computes `1 & 1` and its blocking assignment updates `tt` to 1.
3. **React to the `tt` update.** The continuous assignment computes and drives `out1 = 1`. The gate can now compute `out2 = 1`. Depending on event order, the gate may already see the new `tt` on its first evaluation.
4. **Settle at the same simulation time.** With no explicit delays, both outputs settle to 1 at the timestamp of the input transition. If `in2` had been 0, the block would still run, but `tt` would stay 0 and there would be no new `tt` transition to trigger its dependents.

### 10. Simulation time and the timing wheel

**Simulation time** is the timestamp in the model. For example, with `` `timescale 1ns/1ps ``, a `#1` delay schedules work 1 ns later, and times are tracked to 1 ps precision in that module. Several updates and evaluations can happen at a single timestamp as a change ripples through zero-delay logic.

The **event queue** is the simulator's list of pending work. It holds both callbacks that are ready to run now and work due at future timestamps. If two delayed assignments are due at 3 ns and 20 ns, the assignment at 3 ns must happen first, even if the one at 20 ns was scheduled earlier. Once the current time slot is settled, the simulator can jump to the next timestamp with work.

A **timing wheel** is one way to visualize the future-event queue. The diagram unfolds a circular wheel with four buckets. For illustration, the tick is 1 ns, and timestamp `T` maps to bucket `T mod 4`. A real simulator may use a different data structure and need not scan empty ticks.

```mermaid
flowchart LR
    n0["Bucket 0: times 0, 4"]
    n1["Bucket 1: times 1, 5"]
    n2["Bucket 2: times 2, 6"]
    n3["Bucket 3: times 3, 7"]
    n0 --> n1
    n1 --> n2
    n2 --> n3
    n3 -->|"Wrap"| n0
```

The wheel shows where the updates end up over the course of the example. At the start, only the input transition needs to be scheduled. Full timestamps distinguish work due at 0 ns from work due at 4 ns, even though both map to bucket 0. The wheel answers **when** an event is due. The regions in the next section decide **which kind of work goes first within that timestamp**.

```mermaid
flowchart LR
    n0["Cursor at 0 ns"]
    n1["Bucket 0: A becomes 1"]
    n2["Bucket 1: X becomes 0"]
    n3["Bucket 2: Y becomes 1"]
    n4["Bucket 3: out becomes 1"]
    n5["Due update"]
    n6["Wake dependent logic"]
    n7["Evaluate and schedule future updates"]
    n0 --> n1
    n1 --> n2
    n2 --> n3
    n3 --> n4
    n4 -->|"Wrap"| n1
    n5 --> n6
    n6 --> n7
```

**Walk through the gate example.** Start from the settled values shown in the slide with `A=0`, `B=1`, `C=1`, `D=0`, `X=1`, `Y=0`, `Z=0`, and `out=0). Take each gate delay as one time unit.

| Time | Update applied | Evaluation it triggers | Future work |
| --- | --- | --- | --- |
| 0 | `A` rises to 1 | `G1` evaluates NAND(1,1) | Schedule `X=0` at 1. |
| 1 | `X` falls to 0 | `G2` evaluates NAND(1,0). `G3` evaluates AND(0,0). | Schedule `Y=1` at 2. `Z` stays 0. |
| 2 | `Y` rises to 1 | `G4` evaluates OR(1,0). | Schedule `out=1` at 3. |
| 3 | `out` rises to 1 | The shown circuit has no downstream gate. | This transition has finished propagating. |

The evaluation of `G2` and `G3` can occur in either order at time 1. Both use the new `X`. The output becomes 1 three time units after the input edge because that change travels through `G1 → G2 → G4`.

### 11. The stratified Verilog event queue

```mermaid
flowchart LR
    n0["Active evaluation"]
    n1["Inactive: zero-delay events"]
    n2["NBA: update LHS"]
    n3["Final observations"]
    n0 --> n1
    n1 --> n2
    n2 --> n3
    n2 -->|"Triggered logic"| n0
```

**Stratified** means that pending work at a timestamp is grouped by kind. Read down the table whenever the simulator has drained the earlier work. This is the classic Verilog model used in the slide. SystemVerilog adds more regions, and the late region for `$strobe` and `$monitor` is called **Postponed**.

| Order | Work | Typical example |
| --- | --- | --- |
| 1 | **Active events** | Execute a blocking assignment, evaluate a continuous assignment or primitive, evaluate the right-hand side of an NBA, or execute `$display`. |
| 2 | **Inactive events** | Resume a module process after an explicit `#0` delay at the same timestamp. |
| 3 | **NBA updates** | Apply the value saved by a nonblocking assignment to its left-hand side. The update itself can wake new active work. |
| 4 | **Monitor events** | `$strobe` or `$monitor` reports settled values for the time slot. |
| 5 | **Future events** | Once this slot is done, advance to the next timestamp with pending work. Future events belong to those later slots. |

This is a priority between **regions**. There is no guaranteed priority among independent **active events** because the HDL models concurrent hardware, and source-file order cannot decide which parallel block runs first. The statements inside one sequential block still follow their procedural order. The active region can also run again at the same time. For example, applying a value in NBA can trigger an `always @*` block, which must settle before the late observation.

**Walk through the slide.** Here is its example with a declaration and two extra prints to make the boundaries visible.

```verilog
module queue_demo;
    reg a;

    initial begin
        a = 1'b0;
        a <= 1'b1;
        $display("Active:    a=%b", a);
        $strobe ("Postponed: a=%b", a);
        #0 $display("Inactive:  a=%b", a);
    end
endmodule
```

| Step | What you observe |
| --- | --- |
| Active | The blocking assignment sets `a=0`. The NBA evaluates the right-hand side and schedules `a=1`. `$display` prints 0. |
| Inactive | The continuation after `#0` prints 0 because the NBA update is still pending. No simulation time has elapsed. |
| NBA | The simulator applies the pending update and `a` becomes 1. |
| Late observation | `$strobe` prints 1 at the same timestamp. |

The result is deterministic because the blocking assignment, the scheduling of the NBA, and the first display occur in order inside one block. The `#0` is here to illustrate the Inactive region. It can still observe an old value before an NBA.

[IEEE Verilog simulation reference model](https://0x04.net/~mwk/vstd/ieee-1364-2001.pdf#page=87) · [UMBC lecture on Verilog events and timing](https://eclipse.umbc.edu/robucci/cmpeRSD/Lectures/Lecture02__Events_Timing_and_Testbenches/)

[Cliff Cummings, Nonblocking Assignments in Verilog Synthesis](https://web.mit.edu/6.111/volume2/OldFiles/www/f2018/handouts/CummingsSNUG2000SJ_NBA.pdf)

### 12. Race conditions and how to recognize them

A **race condition** occurs when different execution orders allowed by the language can change an observable result. Ask which processes wake at the same time, what each one reads or writes, and what guarantees the ordering of those operations.

#### Race 1 — Two clocked blocks share state

Consider this intended two-stage pipeline. Just before the edge, assume `d=1` and `q1=0`.

```verilog
// Racy clocked assignments
always @(posedge clk) q1 = d;
always @(posedge clk) q2 = q1;
```

| Possible Active order | What happens | State after the edge |
| --- | --- | --- |
| Write `q1`, then read `q1` | The second block sees the new 1. | `q1=1, q2=1` |
| Read `q1`, then write `q1` | The second block sees the old 0. | `q1=1, q2=0` |

Use nonblocking assignments for clocked state. Each block samples its right-hand side in Active. The updates then occur in NBA, so `q2` receives the old `q1` regardless of which block evaluated first.

```verilog
always @(posedge clk) q1 <= d;
always @(posedge clk) q2 <= q1;
```

#### Race 2 — The testbench drives data on the sampling edge

Suppose `data` starts at 0. At the rising edge, both blocks are eligible to run.

```verilog
// DUV samples data
always @(posedge clk) captured <= data;

// Racy testbench drive
initial begin
    @(posedge clk);
    data = 1'b1;
end
```

If the drive runs first, the DUV samples 1. If the DUV evaluates first, it samples 0. Its NBA controls when `captured` changes. The read of `data` still happens in Active. One simple fix is to drive on the falling edge, leaving `data` stable before the next rising edge.

```verilog
initial begin
    @(negedge clk);
    data = 1'b1;
end
```

Use an observation point after the DUV's update when checking the new `captured` value. The [counter testbench](#2-worked-example--a-four-bit-counter) uses a small, explicit sampling delay after the rising edge.

#### Race 3 — Two processes schedule writes to the same register

```verilog
always @(posedge clk) q <= 1'b0;
always @(posedge clk) q <= 1'b1;
```

Both blocks schedule updates in NBA. The final value depends on which update is ordered last, and these independent blocks provide no guarantee about that order. Give the register one clocked writer and express the intended priority explicitly.

```verilog
always @(posedge clk) begin
    if (rst)
        q <= 1'b0;
    else if (set)
        q <= 1'b1;
end
```

When `rst` and `set` are both high, reset wins. When both are low, the register holds its value.

**A related debugging trap.** A single `$display` at a rising edge can consistently show the previous register value because the NBA has yet to update it. Use `$strobe` to print the final value at that timestamp. A consistently early read and an order-dependent read are different symptoms.

### Recap and self-check

Separate processes are concurrent. Statements within each process are encountered in order. An assignment may update immediately, delay a process, or schedule an update. The coding context determines what hardware a variable describes.

Explain from memory why b updates at t = 40 while q updates at t = 30. Then explain what bus reads when both tri-state drivers release it and why a reg assigned in every branch of an always @\* block can be combinational.

**Try it.** If an NBA changes a signal that a continuous assignment reads, will the output have to wait until the next timestamp? What happens if two clocked blocks both write the same register with NBAs?

**Answers.** The continuous assignment can reevaluate in Active at the same timestamp. Competing NBAs from different blocks can leave the final register value order-dependent. Give the register one writer and specify the priority there.

---

## 05 Testbenches and coverage

A **testbench** is a simulation wrapper that puts a design through specific situations and checks how it responds. This chapter builds on [functional verification](#1-functional-verification-before-fabrication) and [Verilog simulation scheduling](#04-verilog-fundamentals-and-simulation-scheduling).

### 1. From stimulus to response

```mermaid
flowchart LR
    n0["Stimulus generator"]
    n1["Design under verification"]
    n2["Response monitor"]
    n0 -->|"Stimulus"| n1
    n1 -->|"Response"| n2
```

**Stimulus generator.** Drives inputs such as clocks, resets, and data. The values and the times at which they change are the stimulus.

**Design under verification (DUV).** The RTL instance whose behavior you want to check. In this example, it takes `CLK` and `RST` and produces a four-bit count, `OUT[3:0]`.

**Response monitor.** Samples the output at the right time. A self-checking testbench compares what it observed with the expected result and reports mismatches. A waveform file such as `count.vcd` records signal changes so you can trace a failure back to the cycle that caused it.

### 2. Worked example — A four-bit counter

```mermaid
flowchart LR
    n0["Stimulus"]
    n1["Counter under test"]
    n2["Observed count"]
    n3["Compare"]
    n4["Expected count model"]
    n5["Expected count"]
    n0 --> n1
    n1 --> n2
    n2 --> n3
    n0 --> n4
    n4 --> n5
    n5 --> n3
```

The slide's `Mycounter` increments on every rising edge of `CLK` while `RST` is low. When `RST` is high at a rising edge, the counter clears to zero. This is an **active-high synchronous reset**. Raising `RST` between edges leaves the count at its current value until the next rising edge. Four bits hold values from 0 to 15, so incrementing `1111` wraps to `0000`.

| Situation | `RST` at the rising edge | Count before | Expected count after |
| --- | --- | --- | --- |
| Initial reset | 1 | Unknown | `0000` (0) |
| First count after reset | 0 | `0000` | `0001` (1) |
| Wraparound | 0 | `1111` | `0000` (0) |
| Reset during counting | 1 | `0001` | `0000` (0) |

The example below uses Verilog-style RTL and the SystemVerilog system task `$fatal`. Save the complete block as a SystemVerilog file with a `.sv` extension if you want to run it. The testbench drives reset on falling edges and checks the output 1 ns after each rising edge. That gives the clocked nonblocking assignment time to update `OUT` before the check. The final reset is also checked before the rising edge to catch an accidental asynchronous reset.

```verilog
`timescale 1ns/1ps

module Mycounter(input CLK, RST, output reg [3:0] OUT);
    always @(posedge CLK) begin
        if (RST)
            OUT <= 4'd0;
        else
            OUT <= OUT + 4'd1;
    end
endmodule

module tb_counter;
    reg clk = 1'b0;
    reg rst = 1'b1;
    wire [3:0] count;
    integer expected;

    Mycounter duv (.CLK(clk), .RST(rst), .OUT(count));

    always #5 clk = ~clk;  // 10 ns period

    task check_count(input [3:0] expected_count);
        begin
            // Case inequality also treats X or Z as a mismatch.
            if (count !== expected_count)
                $fatal(1, "At %0t expected %b, got %b",
                       $time, expected_count, count);
        end
    endtask

    task check_next_edge(input [3:0] expected_count);
        begin
            @(posedge clk);
            #1 check_count(expected_count);
        end
    endtask

    initial begin
        $dumpfile("count.vcd");
        $dumpvars(0, tb_counter);

        check_next_edge(4'd0);
        @(negedge clk);
        rst = 1'b0;

        for (expected = 1; expected <= 15; expected = expected + 1)
            check_next_edge(expected[3:0]);

        check_next_edge(4'd0);  // Wrap from 15 to 0
        check_next_edge(4'd1);  // Keep counting after wrap

        @(negedge clk);
        rst = 1'b1;
        #1 check_count(4'd1);   // Hold until the rising edge
        check_next_edge(4'd0);  // Reset takes effect
        @(negedge clk);
        rst = 1'b0;
        check_next_edge(4'd1);  // Resume after reset

        $display("PASS: counter test");
        $finish;
    end
endmodule
```

### 3. What makes a good testbench?

**Start with the specification.** List the behaviors you need to check, including ordinary operation, boundary cases, and interactions such as resetting during operation. Each test should have a clear expected result.

**Diversify the stimulus.** Use directed tests to reach specific cases such as the transition from 15 to 0. For larger designs, constrained-random tests can explore more legal combinations and sequences. Record the random seed and test settings so a failure can be reproduced.

**Spend simulation time on cases that add information.** Thousands of repetitions of the same reset sequence can leave other behaviors untouched. Use coverage reports to find gaps and target the missing cases. An uncovered branch might need a new test, or it might be unreachable under valid inputs. Check the reason before treating it as a test gap.

### 4. Code coverage and functional coverage

| Metric | Question it answers | Counter example |
| --- | --- | --- |
| **Code coverage** | Which parts of the RTL did the simulation exercise? Tools can track executed lines, branches taken, or signal toggles. | Branch coverage records whether both the reset path and the increment path ran. |
| **Functional coverage** | Which scenarios from the verification plan occurred? The verification engineer defines what to sample and which values or transitions to count. | Track the transition from 15 to 0 while reset is low, and a reset from a nonzero count. |

Run a reset followed by a single increment and both branches execute. That gives **2 of 2 branches** for this `if` statement, while wraparound and reset during counting are still unexercised. Reaching a coverage target tells you a scenario occurred. A comparison or assertion checks whether the response was correct. In SystemVerilog, covergroups and cover properties can record selected scenarios. [Verilator coverage documentation](https://verilator.org/guide/latest/simulating.html#coverage-analysis)

### Recap and self-check

The generator drives inputs, the counter responds, and the monitor checks the result. Code coverage looks at the implementation. Functional coverage looks at scenarios defined by the verification plan.

**Try it.** If you assert reset at a falling edge while the count is 9, what should you see before and after the next rising edge? If a run only checks reset followed by one increment, which scenario would you add to verify the four-bit boundary?

**Answers.** The count stays at 9 before the rising edge and becomes 0 after that edge. To check the boundary, keep reset low and verify that the count goes from 15 to 0.

---

## 06 RTL synthesis — From Verilog to hardware

[Chapter 01](#01-logic-synthesis-and-chip-planning) introduced synthesis, optimization, and technology mapping. Here we follow the RTL through the front end and predict the hardware behind common Verilog patterns.

```mermaid
flowchart LR
    n0["RTL files"]
    n1["Tokens"]
    n2["Syntax tree"]
    n3["Elaborated design"]
    n4["Generic logic and storage"]
    n5["Optimization"]
    n6["Mapped cells"]
    n0 --> n1
    n1 --> n2
    n2 --> n3
    n3 --> n4
    n4 --> n5
    n5 --> n6
```

### 1. Parsing — From tokens to a syntax tree

The front end preprocesses directives such as includes and macros. **Lexical analysis** groups the resulting text into tokens. In `a <= x + y;`, it recognizes an identifier, the `<=` token, another identifier, `+`, an identifier, and a semicolon. The **parser** uses Verilog grammar and context to organize those tokens into an **abstract syntax tree (AST)**. Inside an `always` block, this statement is a nonblocking assignment with destination `a` and an addition on its right-hand side.

```mermaid
flowchart LR
    n0["Source text"]
    n1["Tokens"]
    n2["Module syntax tree"]
    n3["Ports"]
    n4["Signal declarations"]
    n5["Processes and assignments"]
    n0 --> n1
    n1 --> n2
    n2 --> n3
    n2 --> n4
    n2 --> n5
```

Read the tree from its root. The source declares two modules, `top` and `mid`, so both appear as children of the source root. Under `mid`, the `always` block contains three statements in source order. The first has `a` on the left and `x + y` on the right. The second has `b` and constant `0`. The third has `c` and `x`, and its assignment is blocking. The tree preserves those distinctions for later processing. The two module nodes are declarations. A hierarchy link appears when one module instantiates the other. This slide illustrates syntax. For combinational RTL, use blocking assignments and assign outputs on all paths.

[Yosys Verilog and AST frontends](https://yosyshq.readthedocs.io/projects/yosys/en/stable/yosys_internals/flow/verilog_frontend.html)

### 2. Elaboration — Resolve connections and build the hierarchy

Elaboration starts from a chosen top and resolves which module definition each instance uses, what its parameter values are, and which parent signals connect to its ports. It also expands constant generate constructs. An unknown module or a misspelled named port can fail here even if the text parsed. Port-width mismatches can be legal with padding or truncation, often with a tool warning. Review those warnings because the resulting circuit can differ from the intended wiring.

```mermaid
flowchart LR
    n0["Top"]
    n1["Leaf instance"]
    n2["Child instance"]
    n3["Nested leaf instance"]
    n0 --> n1
    n0 --> n2
    n2 --> n3
```

In this example, **master module** means the reusable definition, such as `leaf`. An **instance** is a named use of the definition with its own connections and any state that definition describes. The slide leaves the body of `leaf` open. This version makes it a D flip-flop so we can follow both the hierarchy and the data.

```verilog
module leaf(input wire d, clk, output reg q);
    always @(posedge clk)
        q <= d;
endmodule

module middle(input wire D, CLK, output wire Q);
    leaf F1 (.d(D), .clk(CLK), .q(Q));
endmodule

module Top(input wire data, clk, output wire result);
    wire w1, w2;
    leaf I1 (.d(data), .clk(clk), .q(w1));
    leaf I2 (.d(w1),   .clk(clk), .q(w2));
    middle I3 (.D(w2), .CLK(clk), .Q(result));
endmodule
```

```mermaid
flowchart LR
    n0["Top"]
    n1["I1: leaf"]
    n2["I2: leaf"]
    n3["I3: middle"]
    n4["F1: leaf in I3"]
    n5["data"]
    n6["result"]
    n7["clk"]
    n0 -->|"Contains"| n1
    n0 -->|"Contains"| n2
    n0 -->|"Contains"| n3
    n3 -->|"Contains"| n4
    n5 --> n1
    n1 -->|"w1"| n2
    n2 -->|"w2"| n4
    n4 --> n6
    n7 --> n1
    n7 --> n2
    n7 --> n4
```

In `.d(w1)`, `d` is the child port and `w1` is the signal in `Top`. `I1`, `I2`, and `I3.F1` are three instances of the same master and each has its own stored bit. A bit sampled into `I1` on one rising edge reaches `result` on the third rising edge, counting the sampling edge as the first.

### 3. Parameters — One definition, different interfaces

An override such as `#(.W(16))` gives an instance a constant width during elaboration. The tool can specialize that instance's port widths and internal arithmetic. Both instances below use the same module definition.

```verilog
module sized_adder #(parameter W = 8) (
    input wire [W-1:0] a, b,
    output wire [W:0] sum
);
    assign sum = {1'b0, a} + {1'b0, b};
endmodule

module adder_pair(
    input wire [7:0] a8, b8,
    input wire [15:0] a16, b16,
    output wire [8:0] sum8,
    output wire [16:0] sum16
);
    sized_adder u8 (.a(a8), .b(b8), .sum(sum8));
    sized_adder #(.W(16)) u16 (.a(a16), .b(b16), .sum(sum16));
endmodule
```

`u8` has two 8-bit inputs and a 9-bit result. `u16` has two 16-bit inputs and a 17-bit result. The extra bit preserves the carry. A parameter can also choose a generate branch, so it can change which hardware exists. A runtime signal can control a mux among hardware that already exists.

### 4. Which constructs synthesize?

A construct can be legal for simulation and still lack a corresponding implementation in a synthesis flow. Target and tool support matter.

| RTL construct | Typical result |
| --- | --- |
| Boolean or arithmetic expression in `assign` | Combinational logic |
| Complete combinational `always @*` | Combinational logic |
| Clock-edge block with a supported reset pattern | Flip-flops and input logic |
| Combinational block that must retain an old value | Latch, if supported by the target |
| Loop with a compile-time bound | Unrolled hardware |
| `out1 <= #12 a;` | Simulation schedules the value of `a` for a later time. An RTL synthesis flow may ignore or reject the delay. |
| `$display`, `$dumpvars`, and a clock driven by `always #5` | Testbench behavior |

The `#12` delay uses 12 simulation time units from the module's time settings. Timing constraints and static timing analysis determine whether real cell and wire delays meet requirements. To wait a specific number of clock cycles in hardware, describe the counter or state machine that implements that wait.

### 5. Combinational logic — Assign, if-else, and case

```mermaid
flowchart LR
    n0["b"]
    n1["2:1 multiplexer"]
    n2["z"]
    n3["a"]
    n4["s"]
    n0 -->|"Input 0"| n1
    n1 --> n2
    n3 -->|"Input 1"| n1
    n4 -->|"Select"| n1
```

```verilog
module assign_examples(
    input wire a, b, c, p, q, s,
    input wire [3:0] x, y,
    output wire out1, out3,
    output wire [3:0] out2
);
    assign out1 = (a & b) | c;
    assign out2 = x & y;
    assign out3 = s ? q : p;
endmodule
```

`out1` is an AND followed by an OR at the logic level. The mapper may combine them into one library cell. For `out2`, bit `i` is `x[i] & y[i]`, giving four independent AND operations. For `out3`, `s=0` selects `p` and `s=1` selects `q`.

```mermaid
flowchart LR
    n0["else value"]
    n1["Multiplexer"]
    n2["result"]
    n3["then value"]
    n4["condition"]
    n0 -->|"Input 0"| n1
    n1 --> n2
    n3 -->|"Input 1"| n1
    n4 -->|"Select"| n1
```

A complete `if/else` in a combinational block also describes selection. For known one-bit `s`, the example below chooses `a` at 0 and `b` at 1. Both branches assign the result. A chain of overlapping conditions gives the earlier branch priority.

```verilog
always @* begin
    if (s == 1'b0)
        out1 = a;
    else
        out1 = b;
end
```

```mermaid
flowchart LR
    n0["Selector"]
    n1["Decode case labels"]
    n2{"Match found"}
    n3["Select matching value"]
    n4["Use default"]
    n0 --> n1
    n1 --> n2
    n2 -->|"Yes"| n3
    n2 -->|"No"| n4
```

```verilog
always @* begin
    case (s)
        2'b00: out1 = a;
        2'b01: out1 = b;
        2'b10: out1 = c;
        2'b11: out1 = d;
        default: out1 = a;
    endcase
end
```

Here `s` is two bits and `out1` is a procedural variable. This describes a 4-to-1 mux for known inputs. The `default` also defines what the RTL does when the selector contains X or Z and matches none of the items.

The right-hand example on the slide uses `?` patterns under plain `case`. In Verilog, plain `case` compares all four-state bits exactly. To read `1?` as “high bit is 1” and `?1` as “low bit is 1,” use `casez`. For known selectors, the example then picks `a` for 10 and 11, `b` for 01, and `c` for 00. Both patterns match 11, so the first item wins. Because `casez` also treats Z bits in the selector as wildcards, prefer exact cases when that behavior is unwanted.

**Avoid an accidental latch.** In `always @* if (en) q = d;`, `q` must hold its previous value when `en=0`. That describes a level-sensitive latch. If the intent is combinational, define the other path, for example `else q = 1'b0;`. In combinational `case` blocks, include a meaningful `default` or assign defaults before the `case`. Check every output for every path. A `default` that leaves one output unassigned still leaves that output with a hold path. In a clocked block, a hold path can instead describe a flip-flop enable.

### 6. Clock edges, resets, and assignment ordering

```mermaid
flowchart TB
    n0["D"]
    n1["DFF without reset"]
    n2["Q without reset"]
    n3["Reset multiplexer"]
    n4["Synchronous-reset DFF"]
    n5["Synchronous Q"]
    n6["Zero"]
    n7["reset"]
    n8["Asynchronous-reset DFF"]
    n9["Asynchronous Q"]
    n0 --> n1
    n1 --> n2
    n0 --> n3
    n3 --> n4
    n4 --> n5
    n6 --> n3
    n7 -->|"Select"| n3
    n0 --> n8
    n8 --> n9
    n7 -->|"Reset pin"| n8
```

```verilog
module reset_examples(
    input wire d, clk, rst_n,
    output reg plain_q, async_q, sync_q
);
    always @(posedge clk)
        plain_q <= d;

    always @(posedge clk or negedge rst_n)
        if (!rst_n) async_q <= 1'b0;
        else        async_q <= d;

    always @(posedge clk)
        if (!rst_n) sync_q <= 1'b0;
        else        sync_q <= d;
endmodule
```

| Output | Inferred state behavior |
| --- | --- |
| `plain_q` | Samples `d` at each rising clock edge. It has no reset in this RTL. |
| `async_q` | Clears when `rst_n` falls, even between clock edges. After reset is released, it samples `d` on the next rising edge. |
| `sync_q` | Clears only if `rst_n` is low at a rising clock edge. The implementation can use a mux on D or a library cell with synchronous reset. |

Both resets are active-low. For physical timing, check recovery and removal when releasing an asynchronous reset, as well as the normal setup and hold checks on data. See [the counter testbench](#2-worked-example--a-four-bit-counter) for a simulated synchronous reset with the opposite polarity.

```mermaid
flowchart LR
    n0["Clock edge"]
    n1["Blocking: assign stage 1"]
    n2["Stage 2 reads new stage 1"]
    n3["Nonblocking: sample both old values"]
    n4["Stage 2 captures old stage 1"]
    n0 --> n1
    n1 --> n2
    n0 --> n3
    n3 --> n4
```

The two blocks below use the same statement order and different assignment operators. They belong in separate example modules as in the slide.

```verilog
// Blocking version
always @(posedge clk) begin
    reg1 = in1;
    reg2 = reg1;
    reg3 = reg2;
    out1 = reg3;
end

// Nonblocking version
always @(posedge clk) begin
    reg1 <= in1;
    reg2 <= reg1;
    reg3 <= reg2;
    out1 <= reg3;
end
```

In the blocking version, every statement reads the value assigned just above it, so `out1` captures `in1` on that edge. When only `out1` is observable, synthesis can reduce the chain to one flip-flop. In the nonblocking version, the right-hand sides use pre-edge values, so the four assignments describe four stages. An input bit sampled on edge 1 reaches `out1` on edge 4. See [Chapter 04's race examples](#12-race-conditions-and-how-to-recognize-them) for what changes when readers and writers run in separate processes.

[Yosys process conversion](https://yosyshq.readthedocs.io/projects/yosys/en/stable/using_yosys/synthesis/proc.html)

### 7. For loops — A four-bit ripple-carry adder

```mermaid
flowchart TB
    n0["cin"]
    n1["Full adder 0"]
    n2["Full adder 1"]
    n3["Full adder 2"]
    n4["Full adder 3"]
    n5["cout"]
    n6["sum 0"]
    n7["sum 1"]
    n8["sum 2"]
    n9["sum 3"]
    n0 --> n1
    n1 -->|"carry1"| n2
    n2 -->|"carry2"| n3
    n3 -->|"carry3"| n4
    n4 --> n5
    n1 --> n6
    n2 --> n7
    n3 --> n8
    n4 --> n9
```

**Worked carry trace.** Add `0111` (7) and `0001` (1) with carry-in 0. At bit 0, $1+1=2$ gives sum 0 and carry 1. At bits 1 and 2, $1+0+1=2$ again gives sum 0 and carry 1. At bit 3, $0+0+1=1$ gives sum 1 and carry-out 0. Reading the sum from bit 3 down to bit 0 gives `1000` (8).

```verilog
module ripple_add4(
    input wire [3:0] a, b,
    input wire cin,
    output reg [3:0] sum,
    output reg cout
);
    reg carry;
    integer idx;

    always @* begin
        carry = cin;
        for (idx = 0; idx < 4; idx = idx + 1) begin
            {carry, sum[idx]} =
                {1'b0, a[idx]} + {1'b0, b[idx]} + {1'b0, carry};
        end
        cout = carry;
    end
endmodule
```

Each iteration adds three one-bit inputs. The 2-bit result can hold 0 through 3. Its low bit is the sum bit and its high bit is the carry into the next stage. The blocking assignment makes the newly computed carry immediately available to the next iteration in the same block. Every evaluation starts with `cin`, sets all four sum bits, and assigns `cout`.

```mermaid
flowchart TB
    n0["Cin"]
    n1["Full adder bit 0"]
    n2["Full adder bit 1"]
    n3["Full adder bit 2"]
    n4["Full adder bit 3"]
    n5["Cout"]
    n6["a0 and b0"]
    n7["a1 and b1"]
    n8["a2 and b2"]
    n9["a3 and b3"]
    n10["sum0"]
    n11["sum1"]
    n12["sum2"]
    n13["sum3"]
    n0 --> n1
    n1 --> n2
    n2 --> n3
    n3 --> n4
    n4 --> n5
    n6 --> n1
    n7 --> n2
    n8 --> n3
    n9 --> n4
    n1 --> n10
    n2 --> n11
    n3 --> n12
    n4 --> n13
```

Try `a=1011` (11), `b=0110` (6), and `cin=1`. Read the inputs from bit 0 upward.

| Bit | a bit | b bit | Carry in | Sum bit | Carry out |
| --- | ---: | ---: | ---: | ---: | ---: |
| 0 | 1 | 0 | 1 | 0 | 1 |
| 1 | 1 | 1 | 1 | 1 | 1 |
| 2 | 0 | 1 | 1 | 0 | 1 |
| 3 | 1 | 0 | 1 | 0 | 1 |

The result is `{cout, sum} = 10010` (18). The synthesis tool knows the four iterations in advance and can expand them into four connected pieces of logic. The drawing shows their logical dependency. Technology mapping can change the implementation, for example using an FPGA carry chain. This is combinational, so the loop adds no clock cycles. The carry path still takes physical time to settle.

### 8. Functions — One return value can contain several fields

A classic Verilog function has one return value, much like a C or C++ function. In classic Verilog you assign that value to the function name. The value can be one bit or a vector. You can pack fields into the vector, just as software can return a compound value. A synthesizable, timing-free function can describe combinational logic that is inlined at its call sites. The call does not by itself specify one shared hardware unit.

```verilog
module add_with_flags(
    input wire [7:0] a, b,
    output wire carry, zero,
    output wire [7:0] sum
);
    function [9:0] add_status;
        input [7:0] lhs, rhs;
        reg [8:0] total;
        begin
            total = {1'b0, lhs} + {1'b0, rhs};
            add_status = {total[8], (total[7:0] == 8'd0), total[7:0]};
        end
    endfunction

    assign {carry, zero, sum} = add_status(a, b);
endmodule
```

With `a=255` and `b=1`, the return vector carries `carry=1`, `zero=1`, and `sum=0`. The zero flag describes the truncated 8-bit result. The function returns one 10-bit value, which the caller unpacks into three signals. SystemVerilog extends function arguments and return types.

### 9. Resource sharing — Trade operators for selection logic

```mermaid
flowchart LR
    n0["Multiply A"]
    n1["Output mux"]
    n2["Separate result"]
    n3["Multiply B"]
    n4["Operand muxes"]
    n5["Shared multiplier"]
    n6["Shared result"]
    n0 --> n1
    n1 --> n2
    n3 --> n1
    n4 --> n5
    n5 --> n6
```

For known `sel`, only one of `a*b` and `x*y` contributes to `z`. The first description below puts selection after arithmetic. The second selects the operand pair first. All four operands are unsigned 8-bit values and each product fits in 16 bits.

```verilog
module multiply_select(
    input wire [7:0] a, b, x, y,
    input wire sel,
    output wire [15:0] z_parallel, z_shared
);
    wire [15:0] ab = a * b;
    wire [15:0] xy = x * y;
    wire [7:0] lhs = sel ? x : a;
    wire [7:0] rhs = sel ? y : b;

    assign z_parallel = sel ? xy : ab;
    assign z_shared = lhs * rhs;
endmodule
```

| Structure | Logical hardware before further optimization | Paths to compare |
| --- | --- | --- |
| Parallel products | Two multipliers and one 16-bit 2-to-1 output mux | Data passes through multiply then mux. Select reaches the output through the mux. |
| Shared product | Two 8-bit 2-to-1 operand muxes and one multiplier | Data and select can both pass through a mux and the multiplier. |

With `a=3`, `b=4`, `x=5`, and `y=6`, either structure gives 12 at `sel=0` and 30 at `sel=1`. With X or Z on `sel`, four-state simulation can yield different results because operand merging happens at different points. The equivalence here assumes a known binary select. The synthesized structure can also change with optimization and technology mapping.

**More sharing patterns**

| Choose between | Shared structure | What to verify |
| --- | --- | --- |
| `a+b` and `a+c` | Select `b` or `c`, then use one adder. | Use the same operand widths and signedness. Check the path from select through carry propagation. |
| `a+b` and `a-b` | For fixed-width arithmetic, conditionally invert `b` and use the subtract control as carry-in to one adder. | Check carry or borrow conventions and signed overflow if those flags are required. |
| `x << p` and `x << q` | Select the shift amount before one variable shifter. | Check the select-to-output path. If both shifts are constants, separate wiring plus a mux may cost less. |
| Two products that must both be available on the same cycle | One multiplier can serve two cycles if the interface permits the schedule and provides storage. | Check latency, throughput, control, and where the first result is held. |

**Check timing after sharing.** With a 4.0 ns clock and 0.6 ns reserved for launch, setup, and uncertainty combined, the illustrative combinational budget is 3.4 ns. A 2.8 ns multiplier plus a 0.3 ns mux gives 3.1 ns, or 0.3 ns of setup slack under those assumptions. A select path that starts 0.5 ns later would take 3.6 ns and miss by 0.2 ns if it traverses both the operand mux and multiplier. These are assumed delays. For implementation, compare mapped area or DSP usage and run STA on both versions with the same constraints. Check operand and select arrivals and setup and hold through relevant modes and corners. If another pipeline register is needed to meet the clock, account for the extra cycle at the interface.

### 10. Resource unsharing — Compute early, select late

```mermaid
flowchart LR
    n0["Choose operands"]
    n1["Shared adder"]
    n2["Shared result"]
    n3["Adder A"]
    n4["Result multiplexer"]
    n5["Speculative result"]
    n6["Adder B"]
    n0 --> n1
    n1 --> n2
    n3 --> n4
    n4 --> n5
    n6 --> n4
```

Suppose `sel=0` asks for `a+b` and `sel=1` asks for `a+c`. The operands are unsigned 8-bit values, so each result needs 9 bits to preserve the carry.

```verilog
module unsharing_example(
    input wire [7:0] a, b, c,
    input wire sel,
    output wire [8:0] shared, speculative
);
    wire [7:0] y = sel ? c : b;
    wire [8:0] ab = {1'b0, a} + {1'b0, b};
    wire [8:0] ac = {1'b0, a} + {1'b0, c};

    assign shared = {1'b0, a} + {1'b0, y};
    assign speculative = sel ? ac : ab;
endmodule
```

| Structure | Hardware before optimization | Path from select to result |
| --- | --- | --- |
| Share the adder | One 8-bit input mux and one adder | Mux → adder |
| Unshare the adder | Two adders and one 9-bit output mux | Mux |

If the operands are ready early but `sel` comes late, both sums can settle while the select signal is still being computed. This is **speculation**, or eager computation. Only the chosen result reaches the output. For example, `a=250`, `b=10`, and `c=2` give 260 or 252. Both structures compute the same result for a known binary select.

Suppose the operands arrive at 0.4 ns, select arrives at 2.0 ns, the adder takes 1.0 ns, and either mux takes 0.2 ns. The shared result is ready at 3.2 ns. The speculative sums are ready at 1.4 ns, so selection finishes at 2.2 ns. With a 2.5 ns required arrival, the shared path has −0.7 ns of slack and the speculative path has +0.3 ns. These delays are illustrative. Duplicating arithmetic increases area and can increase switching power and the load on `a`. The critical path can move to an operand or to another part of the design. Compare the actual mapped area and timing with the same constraints. Synthesis optimization can also merge the two operators back into one.

### 11. Compiler optimizations — Constants, common expressions, and simpler operators

```mermaid
flowchart LR
    n0["x AND 0"]
    n1["Constant zero"]
    n2["Two uses of a AND b"]
    n3["One shared AND term"]
    n0 --> n1
    n2 --> n3
```

**Constant folding and propagation.** Folding evaluates an expression whose inputs are known at compile time. Propagation substitutes the result wherever it is used, which can reveal more expressions to fold. With sufficient width, the slide's `a = 8*8` becomes 64, `b = (a*1024)/32` becomes 2048, and `c = b+32+b+32` becomes 4160. You can keep the readable formulas as `localparam` expressions. The compiler can compute them without instantiating arithmetic hardware. Make the widths explicit when truncation would change the result.

**Common subexpression elimination.** If `x = p + a*b` and `y = q + a*b` both need the same full product, compute it once and feed two adders. For unsigned 8-bit `a,b`, use a 16-bit product wire. Check that the two original products agree in width and signedness before factoring them out. This shares an *identical value*, even when both outputs are used at once. The previous section's multiplier sharing selects between *different operands* when only one result is needed. A reused result can have higher fanout, so area savings and timing still need to be evaluated together. [Yosys optimization passes](https://yosyshq.readthedocs.io/projects/yosys/en/stable/using_yosys/synthesis/opt.html)

**Strength reduction.** Replace an operation with a simpler equivalent under the same numeric rules. For an unsigned value, `b / 4` is `b >> 2` because both discard the remainder after dividing by four. For `b=13`, both give 3. A **left shift** by two corresponds to multiplication by four, subject to the destination width. For example, `13 << 2` is 52 with enough bits. A fixed shift can become wiring and constant bits.

Signed division needs extra care. For signed `b=-7`, `b / 4` truncates toward zero to −1, whereas `b >>> 2` on a signed operand gives −2. If you need division's rounding, keep the division or apply the appropriate correction before shifting. Verify the widths, signedness, and rounding for the full input range.

### Recap and self-check

Parsing records what the RTL says. Elaboration resolves the design hierarchy, connections, and widths. Synthesis extracts logic and state, and optimization can change the structure before cells are mapped.

**Try it.** If two instances of one module use widths 4 and 12, when are their interfaces resolved? Why does the ripple-adder loop consume no clock cycles? Which input path can grow longer when sharing the multiplier?

**Answers.** The widths are resolved during elaboration. The loop expands into combinational logic with a carry path. The select signal may now pass through the multiplier after choosing its operands.

---

## 07 Formal verification and binary decision diagrams

### 1. From selected tests to a proof

Two independent 32-bit inputs have $2^{32} \times 2^{32} = 2^{64}$ input pairs. At 1 μs per pair, an exhaustive run takes about $1.845 \times 10^{13}$ seconds, or **585,000 years** using 365.25 days per year. This assumes one serial run and excludes overhead. Directed simulation spends its time on likely sources of errors, such as overflow, reset, and boundary cases. [Chapter 05](#05-testbenches-and-coverage) discusses how varied stimulus and coverage help decide what to test next.

| $x$ | Specification $(x-4)^2$ | Design $x^2-8x+16$ |
| ---: | ---: | ---: |
| 0 | 16 | 16 |
| 1 | 9 | 9 |
| 2 | 4 | 4 |
| −1 | 25 | 25 |
| 104 | 10000 | 10000 |

A test passes when the values **agree**. Checking that the design returns an integer would accept many wrong answers. A proof over the integers uses the distributive law to show $(x-4)(x-4)=x^2-8x+16$ for every integer $x$. A hardware proof must specify the model as well. For example, both sides agree in consistent fixed-width modular arithmetic, while different intermediate widths, saturation, or different rounding rules require separate reasoning.

Formal verification asks a mathematical question about a model under stated assumptions. One approach represents sets of inputs or states symbolically using **binary decision diagrams**. Another asks a **SAT solver** whether there is a Boolean assignment that violates the property.

For combinational equivalence, feed the same inputs to the specification and design, XOR corresponding output bits, and OR those differences to form a **mismatch** signal. This circuit is called a miter. Ask whether the mismatch can be 1 under the legal input constraints. **SAT** supplies a counterexample. **UNSAT** proves equivalence under the model. A timeout gives neither result. For sequential designs, a bounded check covers only the explored depth unless a separate argument proves the property beyond it. [Formal property checking overview](#1-functional-verification-before-fabrication)

### 2. Shannon expansion — Turn a function into two choices

A **binary decision diagram (BDD)** represents a Boolean function as a rooted, directed graph without cycles. A decision node tests a variable. Follow its **low** edge for 0 and its **high** edge for 1. A terminal gives the output 0 or 1. The value at each decision node is the mux of the two subfunctions below it.

In Boolean algebra below, juxtaposition means AND, `+` means OR, and a prime means NOT. Expanding $f$ with respect to $a$ gives

$$f = a' f_{a=0} + a f_{a=1}.$$

The **negative cofactor** $f_{a=0}$ comes from substituting 0 for $a$. The **positive cofactor** $f_{a=1}$ comes from substituting 1. The names describe which value of the variable was substituted. A cofactor can itself be 0, 1, or a function of the remaining variables. When $a=0$, the first term supplies the result. When $a=1$, the second term does.

```mermaid
flowchart LR
    n0{"Test x"}
    n1["Cofactor f at x = 0"]
    n2["Cofactor f at x = 1"]
    n0 -->|"0"| n1
    n0 -->|"1"| n2
```

For the slide's $y=ab+acd+b'd+bc'$, substitute first, then simplify.

| Branch | After substitution | Simplified |
| --- | --- | --- |
| $a=0$ | $b'd+bc'$ | $b'd+bc'$ |
| $a=1$ | $b+cd+b'd+bc'$ | $b+d$ |

For the second row, if $b=1$ the result is already 1. If $b=0$ the remaining expression is $cd+d=d$. Expand both branches on $b$ next.

| $a$ | $b$ | Remaining function |
| --- | --- | --- |
| 0 | 0 | $d$ |
| 0 | 1 | $c'$ |
| 1 | 0 | $d$ |
| 1 | 1 | $1$ |

Now one node for $d$ serves both branches, and the constant branch ends immediately. This is where the savings come from. **Shannon expansion alone can still create a full exponential tree.** Reusing identical subfunctions and skipping unnecessary tests makes this example compact.

### 3. Building a decision tree and reading an OBDD

```mermaid
flowchart LR
    n0["Same function"]
    n1["Order x1, x2, x3"]
    n2["Root x1"]
    n3["Order x2, x1, x3"]
    n4["Root x2"]
    n0 --> n1
    n1 --> n2
    n0 --> n3
    n3 --> n4
```

Use the expression on the slide, $y=x_1x_2+x_1x_3+x_2'x_3$. With variable order $x_1,x_2,x_3$, the first expansion gives $y_{x_1=0}=x_2'x_3$ and $y_{x_1=1}=x_2+x_3$. The second result follows from $x_1=1$, where $x_3$ absorbs $x_2'x_3$.

| Level 1, $x_1$ | Level 2, $x_2$ | Level 3, function of $x_3$ | Leaves for $x_3=0,1$ |
| --- | --- | --- | --- |
| 0 | 0 | $x_3$ | 0, 1 |
| 0 | 1 | 0 | 0, 0 |
| 1 | 0 | $x_3$ | 0, 1 |
| 1 | 1 | 1 | 1, 1 |

A full **binary decision tree** has seven decision nodes and eight leaf occurrences here. It follows the variable order on every path all the way to a leaf. A reduced graph can stop early on a constant or send different branches to the same remaining test. An **ordered BDD (OBDD)** is a BDD in which decision variables follow a single fixed order on every root-to-terminal path. Variables can be skipped. An ordinary BDD can use different test orders on different paths. A **nonterminal vertex** carries a variable label and two outgoing edges. A **terminal vertex** carries only the answer.

The alternate expression from the lecture notes, $x_1x_2+x_2x_3'+x_1'x_3'$, gives a different tree. Its $x_1=0$ cofactor is $x_3'$ by absorption, and its $x_1=1$ cofactor is $x_2$. In either example, once you substitute for $x_1$, its cofactors depend only on the remaining variables.

### 4. Isomorphism and the two reduction rules

```mermaid
flowchart LR
    n0{"Graph A: test x"}
    n1["Terminal 0"]
    n2["Terminal 1"]
    n3{"Graph B: test x"}
    n0 -->|"0"| n1
    n0 -->|"1"| n2
    n3 -->|"1"| n2
    n3 -->|"0"| n1
```

Two OBDDs are **isomorphic** when there is a one-to-one correspondence of vertices that preserves the root, variable labels, terminal values, and where each labeled edge goes. You can redraw a graph with its nodes in different places and preserve all those relationships. Swapping a node's 0 and 1 branches to different children fails that test. For example, if a node labeled $x_4$ originally goes low → 0 and high → 1, reversing those edges changes that node's function from $x_4$ to $x_4'$.

An OBDD can include multiple layouts and multiple graph structures for the same function. To obtain a **reduced ordered BDD (ROBDD)**, work from the terminals upward.

1. **Remove a redundant test.** If `low(v) = high(v)`, redirect incoming edges to that common child. The variable cannot affect the result at this node. For the three-variable example, the two constant $x_3$ tests collapse to terminals 0 and 1.
2. **Merge identical subgraphs.** When two nodes have the same variable, the same low child, and the same high child after reducing their children, keep one node. In the example, two $x_3$ nodes both go low → 0 and high → 1, so they merge. All terminal occurrences of each value also share a single terminal.

```mermaid
flowchart LR
    n0["Same low and high child"]
    n1["Bypass redundant test"]
    n2["Same variable and same child pair"]
    n3["Merge duplicate tests"]
    n0 --> n1
    n2 --> n3
```

```mermaid
flowchart LR
    n0{"x1"}
    n1{"x2 left"}
    n2{"x2 right"}
    n3{"Shared x3"}
    n4(("0"))
    n5(("1"))
    n0 -->|"0"| n1
    n0 -->|"1"| n2
    n1 -->|"0"| n3
    n2 -->|"0"| n3
    n1 -->|"1"| n4
    n2 -->|"1"| n5
    n3 -->|"0"| n4
    n3 -->|"1"| n5
```

The result has four decision nodes and two terminals. To evaluate $(x_1,x_2,x_3)=(0,0,1)$, take low at $x_1$, low at the left $x_2$, and high at $x_3$, reaching 1. For $(1,1,0)$, go high at $x_1$ and high at the right $x_2$. The result is already 1, so this path skips $x_3$.

### 5. Why canonicity and variable order matter

**Canonical** means that each function has one representation up to isomorphism, once the variable order is fixed. To see why reduction gives this, consider the first variable in the order on which the function actually depends. A reduced diagram must test it at the root. The low and high branches then encode two uniquely determined cofactors. Applying the same reasoning recursively fixes the entire graph. Inside one BDD manager that interns equivalent nodes in a unique table, equal functions built with the same order can be recognized by a shared root reference. That makes equivalence checking and memoizing repeated operations efficient **once the graphs are built**. A fixed-order truth table is canonical too, but its size grows as $2^n$. [Bryant's original ROBDD paper](https://doi.org/10.1184/r1/6605990)

Order can change the root and graph size. For the same three-variable slide function, an order of $x_2,x_1,x_3$ gives $y_{x_2=0}=x_3$ and $y_{x_2=1}=x_1$. This needs only **three** decision nodes. The $x_1,x_2,x_3$ order needed **four**. For a larger example, testing corresponding bits next to each other can make an equality comparator compact. Testing an entire first word before any bit of the second may force the graph to remember every distinct first word. Canonicity therefore means unique *for an order*, and the order is a performance choice.

**Why use a BDD?** A shared subgraph represents many cases at once. To combine two BDDs with AND, an algorithm can recurse over pairs of cofactors and cache the result for each pair of nodes. For a mismatch function, a reduced graph rooted at 0 proves there is no mismatch. Otherwise, a path to 1 gives values that witness one, with skipped variables free. A compact graph can save both memory and repeated work. Some functions or orders still produce exponential graphs, and the effort of finding a good order can matter. SAT is another route when the question is whether a violating assignment exists. It can work directly on constraints encoding the circuit without first building a canonical graph.

### 6. SAT and UNSAT — Can the formula become 1?

Given a Boolean function $y=f(x_1,\ldots,x_n)$, a satisfiability solver asks whether **at least one** assignment of 0s and 1s makes $y=1$. If such an assignment exists, the formula is **satisfiable (SAT)** and the assignment is a **witness**. If every assignment gives 0, the formula is **unsatisfiable (UNSAT)**.

```mermaid
flowchart LR
    n0["Witness"]
    n1["Evaluate clauses"]
    n2["All clauses true"]
    n3(("SAT"))
    n4["Every branch ruled out"]
    n5["No possible witness"]
    n6(("UNSAT"))
    n0 --> n1
    n1 --> n2
    n2 --> n3
    n4 --> n5
    n5 --> n6
```

**SAT example.** The slide reuses the function from the [decision-tree example](#3-building-a-decision-tree-and-reading-an-obdd), $f=x_1x_2+x_1x_3+x_2'x_3$. Set $(x_1,x_2,x_3)=(0,0,1)$. The term $x_2'x_3$ becomes 1, so $f=1$. The slide also shows three other witnesses, $(1,0,1)$, $(1,1,0)$, and $(1,1,1)$. Any one is enough to establish SAT.

### 7. Conjunctive normal form — All clauses must hold

A **literal** is a variable or its negation, such as $x_1$ or $x_1'$. A **clause** is an OR of literals. A **CNF** formula is an AND of clauses. For example, in $(x_1+x_2)(x_3+x_4)$, each pair in parentheses is one clause. An assignment satisfies the formula when it makes **at least one literal true in every clause at the same time**. Here $(1,0,0,1)$ works. The assignment $(1,0,0,0)$ satisfies the first clause and fails the second.

**UNSAT example.** The slide gives the CNF formula

$$g=(x_1+x_2)(x_1'+x_2')(x_1'+x_2)(x_1+x_3)(x_1+x_3').$$

- If $x_1=0$, the last two clauses require both $x_3=1$ and $x_3=0$.
- If $x_1=1$, the second and third clauses require both $x_2=0$ and $x_2=1$.

Each choice for $x_1$ leads to a contradiction, so $g$ is UNSAT. Every clause is individually satisfiable. The conflict comes from asking **one assignment** to satisfy them all.

**How a circuit becomes clauses.** CNF is a common input format for SAT solvers. Give each internal wire a Boolean variable and encode the gates as constraints. For an AND gate $z=a\land b$, the clauses are

$$(a'+b'+z)(a+z')(b+z').$$

The first clause forces $z=1$ when both inputs are 1. The other two force both inputs to be 1 whenever $z=1$. To ask whether the output can be high, add the one-literal clause $(z)$. For the [equivalence miter](#1-from-selected-tests-to-a-proof), add a one-literal clause requiring the mismatch wire to be high. A satisfying assignment then gives a counterexample at the circuit inputs. [Northeastern notes on gate constraints and SAT](https://www.khoury.northeastern.edu/home/rjw/csu390-sp06/LectureMaterials/NP-Completeness.pdf#page=5)

### 8. k-SAT — Limit the literals per clause

In the lecture's convention, **k-SAT** asks whether a CNF formula with **at most k literals in each clause** has a satisfying assignment. The bound is on the width of a clause. The formula can have many variables and many clauses.

| Problem | Maximum literals per clause | Example |
| --- | ---: | --- |
| 2-SAT | 2 | $(a+b')(c)$ |
| 3-SAT | 3 | $(a+b'+c)(a'+d)$ |
| 4-SAT | 4 | $(a+b+c+d)(b'+e)$ |

The slide's $g$ is an **UNSAT instance of 2-SAT** because every clause has two literals. The AND-gate encoding uses clauses of width up to three, so it fits 3-SAT. Some texts use an exact-width definition. Under the convention here, shorter clauses are allowed. In complexity terms, 2-SAT has a polynomial-time algorithm, while k-SAT is NP-complete for each fixed $k\geq3$. Clause width identifies the problem class. It does not tell you in advance whether a specific formula is satisfiable or how long it will take to solve. [MIT notes on 2-SAT and 3-SAT](https://ocw.mit.edu/courses/6-080-great-ideas-in-theoretical-computer-science-spring-2008/lec10.pdf#page=3) · [UT Austin notes on k-CNF-SAT](https://www.cs.utexas.edu/~djimenez/utsa/cs3343/lecture24.html)

### 9. DPLL — Decisions, propagation, and backtracking

With $n$ variables, brute force can try up to $2^n$ complete assignments. **3-SAT is NP-complete.** A proposed solution can be checked in polynomial time by scanning its clauses, and a polynomial-time algorithm for all 3-SAT instances would imply $mathrm{P}=mathrm{NP}$. Small instances can be solved by brute force. Practical solvers try to avoid enumerating complete assignments, although DPLL can still take exponential time in the worst case.

**DPLL** searches a tree of partial assignments. At a decision point, a heuristic can choose an unassigned variable and which value to try first. The heuristic changes the search order. The clauses determine which consequences are forced and which branches can safely be discarded.

- **Implication.** In $(a'+b)$, assigning $a=1$ makes $a'=0$, so the clause forces $b=1$. This clause expresses $aRightarrow b$. If $a=0$, the clause is already satisfied and leaves $b$ free.
- **Boolean constraint propagation (BCP), or unit propagation.** If all literals in a clause except one are false and the remaining literal is unassigned, the clause is *unit* under the current assignments. Set that last literal to true. Repeat because one forced assignment can make another clause unit. Stop when there are no more unit clauses or when a conflict appears.
- **Conflict.** When every literal in one clause is false, no assignment to the remaining variables can repair that clause while the current assignments stay in place. The solver can prune the entire subtree below those assignments.
- **Backtracking.** In chronological DPLL, return to the most recent decision with an untried alternative, undo the assignments made from that decision onward, and try the other value. Forced assignments are recomputed. If every clause is satisfied, return SAT and a witness. If all branches have been ruled out, return UNSAT. Modern SAT solvers often use conflict-driven clause learning (CDCL) to record why a branch failed and backtrack past decisions irrelevant to the conflict.

[Davis, Logemann and Loveland, A Machine Program for Theorem-Proving](https://doi.org/10.1145/368273.368557)

**Worked example.** Let $F=(a'+b)(b'+c)(a'+c')(a+d)$. Initially every clause has two unassigned literals, so unit propagation has nothing to force.

| Step | Assignment or deduction | Reason |
| --- | --- | --- |
| 1 | Decide $a=1$ | A branch selected by the solver |
| 2 | Force $b=1$ | $(a'+b)$ reduces to $(b)$ |
| 3 | Force $c=1$ | $(b'+c)$ reduces to $(c)$ |
| 4 | Conflict | $(a'+c')$ is false. If this clause were processed earlier, it would force $c=0$ and the conflict would appear in $(b'+c)$. |
| 5 | Undo $a=1,b=1,c=1$. Try $a=0$. | The entire $a=1$ branch fails regardless of $d$. |
| 6 | Force $d=1$. Choose $b=0,c=0$. | $(a+d)$ becomes $(d)$ and $b=0$ satisfies $(b'+c)$. The two clauses containing $a'$ are already true. |

The witness $(a,b,c,d)=(0,0,0,1)$ makes $F=1$. The conflict in step 4 only rules out a tentative branch. In formal verification, evidence of a property violation is a **satisfying assignment to the counterexample formula**.

**Why look for a 1?** The meaning of 1 comes from the question encoded in the formula. In the [equivalence miter](#1-from-selected-tests-to-a-proof), 1 means that the reference and implementation disagree on some output under the same legal input. In a model checker, 1 can mean that an execution starts legally, obeys the transition rules, and reaches a violation. The solver supplies the input or trace that reproduces the problem. An UNSAT result rules out all witnesses within the scope of the encoded question.

### 10. Model checking — Properties over clock cycles

A model checker derives a transition system from the RTL or gate-level netlist and the verification setup. In a synchronous FSM model, the register bits encode the current state $x$, the input vector $i$ is sampled for a step, and the combinational next-state logic computes $x'=\sigma(x,i)$. The setup specifies the initial state set $S_0$ and restrictions such as reset behavior or legal input sequences. The checker then asks whether a property holds on all allowed executions from $S_0$. A completed proof covers those executions under the model and assumptions. A counterexample shows states and inputs along a violating execution. A check may also be inconclusive if it exceeds its resource limits.

| Verification task | Question | Useful failure evidence |
| --- | --- | --- |
| Model checking | Does this design satisfy the stated behavior over time? | A legal trace that violates the property |
| Equivalence checking | Do the reference and implementation have the same observable behavior under the comparison assumptions? | An input assignment or sequence that makes them disagree |
| Testbench simulation | Did the design behave as expected for the stimulus that was run? | The failing stimulus and waveform |

A finite testbench samples selected input sequences. An unbounded formal proof can cover all legal sequences, including corner cases that stimulus missed. With $N$ state bits there are up to $2^N$ bit patterns, and only the states reachable from $S_0$ can appear on legal traces. The number of reachable states itself can still grow exponentially. This is the **state explosion** problem.

**Temporal properties** refer to when a condition holds. “At least one traffic light is on at every sampled cycle” is a **safety** property. One sample with all lamps off disproves it. “Whenever a correct password is accepted, the door eventually opens” is an unbounded response, a **liveness** property. A finite wait alone cannot disprove it, since the door could open later. A finite-state checker can represent some infinite counterexamples by a finite prefix followed by a repeating loop, for example one trapped forever with the door closed.

SystemVerilog Assertions (SVA) can describe these checks at clock edges. Here `password_ok` marks an accepted password and `rst_n` is an active-low reset.

```systemverilog
assert property (@(posedge clk) disable iff (!rst_n)
                 (red || amber || green));

assert property (@(posedge clk) disable iff (!rst_n)
                 password_ok |-> strong(##[1:$] door_open));
```

The first assertion allows multiple lamps to be on. Use an exactly-one condition if the specification requires it. In the second, `|->` starts evaluation of the consequence at the trigger sample, `##[1:$]` looks one or more cycles later, and `strong` requires the sequence to match. If the design promises to open within three cycles, `##[1:3] door_open` gives a bounded response with a deadline. A run that never accepts a password creates no obligation, so check that the trigger itself is reachable when reviewing the property and assumptions.

### 11. BDD model checking — Sets, image, and pre-image

Symbolic model checking represents many states with Boolean functions. A landmark 1990 result demonstrated that symbolic representations could handle models whose state counts made explicit listing impractical. [Burch et al., Symbolic Model Checking: 10²⁰ States and Beyond](https://lics.siglog.org/1990/BurchClarkeMcMillan-Symbolicmodelchecki.html)

For $A\subseteq Q$, the **characteristic function** $A(x)$ is 1 exactly when state $x$ is in $A$. Suppose a two-bit FSM has state bits $q_1,q_0$. The set $\{00,01\}$ has characteristic function $\neg q_1$. Its reduced ordered BDD has one decision node testing $q_1$. The 0 edge leads to terminal 1 and the 1 edge leads to terminal 0. The bit $q_0$ disappears because either value gives the same membership answer. Union becomes OR and intersection becomes AND. A BDD equal to terminal 0 represents the empty set.

The **transition relation** is the Boolean function $T(x,i,x')$. It is 1 exactly when $x'=\sigma(x,i)$ for an allowed step. The primed variables encode the candidate next state and are separate from the current-state variables. Extra restrictions involving input history can be tracked with additional state in the model.

| Operation | Question | Boolean definition |
| --- | --- | --- |
| Image of $A$ | Where can a state in $A$ go in one step? | $\operatorname{Img}(A)(x')=\exists x,i\,[A(x)\land T(x,i,x')]$ |
| Pre-image of $B$ | Where can we start if we want to reach $B$ in one step? | $\operatorname{Pre}(B)(x)=\exists i,x'\,[T(x,i,x')\land B(x')]$ |

Existential quantification keeps an assignment to the remaining variables if **at least one** choice of the removed variables makes the expression true. For one Boolean variable $v$, compute $\exists v\,F=F|_{v=0}\lor F|_{v=1}$. For the image, keep the destination and remove the source and input. Rename the resulting $x'$ variables back to $x$ before using the result as the current-state set in another iteration. For the pre-image, keep the source and remove the input and destination. Finding one legal input that reaches the set is enough for pre-image membership.

### 12. Worked FSM — Forward and backward reachability

Consider a two-bit controller with input `advance` ($i$) and initial state $S_0=\{00\}$. Both input values are legal at every step.

| Current state | Next with $i=0$ | Next with $i=1$ |
| --- | --- | --- |
| $00$ | $00$ | $01$ |
| $01$ | $01$ | $10$ |
| $10$ | $10$ | $10$ |
| $11$ | $11$ | $11$ |

The state diagram shows the same transition table. Each edge is labeled with the input that selects it.

```mermaid
flowchart LR
    R["Reset"] --> A(("00"))
    A -->|0| A
    A -->|1| B(("01"))
    B -->|0| B
    B -->|1| C(("10"))
    C -->|0 or 1| C
    D(("11")) -->|0 or 1| D
```

The transition relation has $T(01,1,10)=1$ and $T(01,0,10)=0$. Follow the rows forward to compute an image. Read down the destination columns to compute a pre-image.

- $\operatorname{Img}(\{01\})=\{01,10\}$ because the two choices at $01$ lead to those two destinations. The result can be encoded as $q_1\oplus q_0$ after renaming.
- $\operatorname{Pre}(\{10\})=\{01,10\}$ because $01$ reaches $10$ with $i=1$, and $10$ stays there with either input. The same set happened to appear in these two calculations. For the same seed $\{01\}$, the pre-image is $\{00,01\}$.

**Forward search from reset.** Start with $R_0=S_0$ and compute $R_{k+1}=R_k\cup\operatorname{Img}(R_k)$, with the image variables renamed. The union carries earlier discoveries forward. By induction, $R_k$ is exactly the set of states reachable in *at most* $k$ transitions.

| Iteration | Cumulative set | Characteristic function | Reason |
| --- | --- | --- | --- |
| $R_0$ | $\{00\}$ | $\neg q_1\land\neg q_0$ | Initial state |
| $R_1$ | $\{00,01\}$ | $\neg q_1$ | One advance can reach $01$. |
| $R_2$ | $\{00,01,10\}$ | $\neg(q_1\land q_0)$ | An advance from $01$ can reach $10$. |
| $R_3$ | $\{00,01,10\}$ | $\neg(q_1\land q_0)$ | All successors are already in $R_2$. |

At $R_3=R_2$ the iteration reaches a **fixed point**. Further steps cannot add states because the set already contains its successors. In a shared BDD manager with a consistent variable order, canonicity lets the checker detect equality by comparing reduced roots. To verify “always avoid $11$,” let $p_{11}(x)=q_1\land q_0$ describe the bad state. Then $R_2\land p_{11}=0$, proving the property under the stated initial and transition conditions. For “always avoid $10$,” let $p_{10}(x)=q_1\land\neg q_0$. Now $R_2\land p_{10}\ne 0$. A counterexample applies $i=1$ twice and visits $00,01,10$.

**Backward search from a target.** To ask “can any state satisfying $p$ be reached from $S_0$?”, start with $B_0=\{x:p(x)=1\}$ and compute $B_{k+1}=B_k\cup\operatorname{Pre}(B_k)$. Each $B_k$ contains the states that can reach the target in at most $k$ steps. Check $B_k\cap S_0$ at each iteration, including $k=0$.

1. For $p=p_{10}$, start at $B_0=\{10\}$. Reset state $00$ is absent, so no zero-step path exists.
2. $B_1=\{01,10\}$. Reset is still absent, so one step is insufficient.
3. $B_2=\{00,01,10\}$. Reset is now present. To reconstruct the trace, move from $00$ to a state in $B_1$ with a legal transition, then to a state in $B_0$. This chooses $00$ to $01$ with $i=1$, then $01$ to $10$ with $i=1$.
4. For $p=p_{11}$, $B_0=B_1=\{11\}$ because only $11$ can transition to $11$. The fixed point is disjoint from $S_0$, so the target is unreachable.

Forward search computes states reachable from reset. Backward search computes states that can reach a chosen target. These calculations directly answer state reachability and invariant questions. General temporal model checking also has to account for the path conditions in the property, such as whether an infinite execution can keep postponing an event.

**Limitations.** A compact state set can still have a large transition BDD or require large intermediate BDDs during conjunction and quantification. More state and input variables give the representation more dependencies to encode. The specific transition logic and variable order determine whether sharing keeps it small. Trying another order, such as putting related current and next bits close together, or keeping the transition relation in smaller parts may reduce memory usage. Worst-case BDD size remains exponential. See [why canonicity and variable order matter](#5-why-canonicity-and-variable-order-matter).

### 13. Bounded model checking — Ask SAT for a trace

For a safety property $P(x)$, define $P(x)=1$ to mean the state is safe. To search for a violation by depth $n$, give each clock frame fresh state variables $x_0,\ldots,x_n$ and each transition fresh inputs $i_0,\ldots,i_{n-1}$. Here the subscripts label time frames, and the bound counts **transitions**. For a total FSM, where legal executions can always continue, encode

$$
\Phi_n=S_0(x_0)\land
\bigwedge_{t=0}^{n-1} T(x_t,i_t,x_{t+1})\land
\bigvee_{t=0}^{n}\neg P(x_t).
$$

The first term enforces reset or the initial set, the second connects consecutive frames with legal steps, and the last asks for a failure at some checked frame. Use just $\neg P(x_n)$ to demand a failure specifically at frame $n$. Use a disjunction of separate path-prefix encodings if traces may end early and cannot always be extended to frame $n$. The formula shown is for state safety properties. Bounded checks of unbounded temporal properties may need additional loop constraints. [Biere et al., Symbolic Model Checking without BDDs](https://doi.org/10.1007/3-540-49059-0_14)

**Same FSM, same target.** Use $P(x)=(x\ne10)$.

| Bound | SAT result | Meaning |
| --- | --- | --- |
| 0 | UNSAT | The initial state $00$ passes. |
| 1 | UNSAT | The possible states at the check are $00$ and $01$. |
| 2 | SAT | $x_0=00,i_0=1,x_1=01,i_1=1,x_2=10$ satisfies the trace formula. |

SAT at depth 2 gives exactly the two-step trace found by backward reachability. UNSAT at depth 1 only rules out violations through that bound. For $P(x)=(x\ne11)$, every bounded check is UNSAT, and the fixed-point calculation gives the additional argument that the property holds forever. To conclude unbounded safety from SAT-based checks, a tool needs a proof argument such as a justified completeness bound or an induction proof.

### 14. Equivalence checking — Compare two versions of a design

Equivalence checking asks whether two models produce the same observable outputs for the same legal inputs. The reference is often called the **golden** model. Equivalence preserves the reference behavior under the comparison assumptions, including any bugs the two versions share.

| Compare | What the check establishes |
| --- | --- |
| RTL version 1 and RTL version 2 after dead-code removal | Removing the code preserves the observable behavior. Unreachable code may require reasoning about reachable states. |
| RTL and its synthesized netlist | Logic optimization and technology mapping preserve the RTL behavior as modeled for comparison. |
| Netlist version 1 and netlist version 2 after timing optimization | The changes preserve logical behavior. Static timing analysis checks whether the resulting implementation meets timing. |

A large implementation change can still preserve behavior. If a change deliberately modifies functionality or latency, define which outputs, operating modes, or cycle alignment the comparison should cover.

**Sequential equivalence checking (SEC).** Model each design as an FSM, start in corresponding initial states, apply the same legal input sequence, and ask whether the corresponding outputs agree at every specified observation cycle. One way to formulate this is to run the two machines together and check whether a mismatching pair of outputs is reachable. With $N_1$ and $N_2$ state bits the combined machine has up to $2^{N_1+N_2}$ state encodings, so the [state explosion problem](#10-model-checking--properties-over-clock-cycles) can make this expensive.

**Combinational equivalence checking (CEC).** If the designs have a usable one-to-one correspondence between registers and compatible clock and reset behavior, compare the combinational logic between those boundaries. This often applies when synthesis or an ECO changes the logic but preserves the register structure. Retiming, register merging and FSM re-encoding can break a simple one-to-one mapping. In those cases, sequential equivalence can reason about how the two state representations relate over time.

```mermaid
flowchart LR
    n0["Two models"]
    n1["Match ports and registers"]
    n2["Build miters"]
    n3{"Solve"}
    n4["Record scope"]
    n5["Inspect witness"]
    n0 --> n1
    n1 --> n2
    n2 --> n3
    n3 -->|"Proved"| n4
    n3 -->|"Failed"| n5
```

### 15. Combinational equivalence — Match points and build miters

**Match ports and registers.** In the slide, pair `in1` with `in1'`, `out1` with `out1'`, and `reg1` through `reg4` with their primed counterparts. The prime here labels Model 2. During each combinational check, matched primary inputs and matched register **Q** outputs supply shared symbolic values. Matched primary outputs and register **next-state values** are comparison points. For a simple always-clocked D flip-flop, the D input is the next-state function. If there is an enable or reset, account for its effect on updates and ensure that the clocking and initialization agree.

```mermaid
flowchart TB
    n0["Inputs 1"]
    n1["Logic 1A"]
    n2["Registers 1 and 2"]
    n3["Logic 1B"]
    n4["Registers 3 and 4"]
    n5["Logic 1C"]
    n6["Outputs 1"]
    n7["Inputs 2"]
    n8["Logic 2A"]
    n9["Registers 1′ and 2′"]
    n10["Logic 2B"]
    n11["Registers 3′ and 4′"]
    n12["Logic 2C"]
    n13["Outputs 2"]
    n0 --> n1
    n1 --> n2
    n2 --> n3
    n3 --> n4
    n4 --> n5
    n5 --> n6
    n7 --> n8
    n8 --> n9
    n9 --> n10
    n10 --> n11
    n11 --> n12
    n12 --> n13
    n2 -->|"Match"| n9
    n4 -->|"Match"| n11
```

Names are a practical matching heuristic, particularly for I/O ports and registers whose correspondence survives synthesis. In the slide's D flip-flop example, RTL signal `q` may become a cell instance named `q_reg`. Tools may account for naming rules, compare fan-in and fan-out structure, analyze logic functions, or accept a user-supplied mapping. A plausible name proposes a pair. The proof still has to check its logic, and the mapping must respect bus indexing, clocking and reset.

```mermaid
flowchart LR
    n0["RTL signal q"]
    n1["Candidate instance q_reg"]
    n2["Check mapping and logic"]
    n0 --> n1
    n1 --> n2
```

**Build one miter per comparison point.** A logic **cone** contains the upstream logic that can affect a point, stopping at inputs and register outputs for these checks. In the slide, the first-stage checks compare what feeds `reg1` and `reg2`. The second-stage checks compare what feeds `reg3` and `reg4`, using the matched first-stage register values as shared inputs. The two remaining checks compare `out1` and `out2`. Each small miter localizes a mismatch to a comparison point. The mismatch bits can also be ORed into one combined query.

```mermaid
flowchart TB
    n0["Shared inputs"]
    n1["First-stage cones"]
    n2["Compare next values for regs 1 and 2"]
    n3["Shared Q1 and Q2"]
    n4["Second-stage cones"]
    n5["Compare next values for regs 3 and 4"]
    n6["Shared Q3 and Q4"]
    n7["Output cones"]
    n8["Compare primary outputs"]
    n0 --> n1
    n1 --> n2
    n3 --> n4
    n4 --> n5
    n6 --> n7
    n7 --> n8
```

For one comparison bit, drive both cones from the same matched variables $x$, compute outputs $A(x)$ and $B(x)$, and form $Z(x)=A(x)oplus B(x)$. They agree exactly when $Z(x)=0$ for every allowed assignment. A **single** allowed assignment with $Z=1$ is enough to fail that comparison.

```mermaid
flowchart LR
    n0["Shared inputs"]
    n1["Reference cone"]
    n2["XOR mismatch"]
    n3["Implementation cone"]
    n0 --> n1
    n1 -->|"A"| n2
    n0 --> n3
    n3 -->|"B"| n2
```

**Worked register example.** Two models capture a bit into matched destination registers on the same rising edge. Their source register values are matched to the shared Boolean variable $q$. Inputs $en$ and $data$ are also shared. The reference next-state logic is $A=(enland data)lor(
eg enland q)$. The implementation uses $B=qoplus[enland(qoplus data)]$.

| $en$ | Reference $A$ | Implementation $B$ | Mismatch $Z$ |
| --- | --- | --- | --- |
| 0 | $q$ | $qoplus0=q$ | 0 |
| 1 | $data$ | $qoplus(qoplus data)=data$ | 0 |

Now suppose a buggy version uses $B_{mathrm{bug}}=enland data$. With $(en,data,q)=(0,0,1)$, the reference captures 1 while the implementation captures 0. The failed miter points directly to the missing path from $q$ when $en=0$.

**Why the local proofs add up.** If the matched registers start equal and the current matched state is equal, equality of every next-state function makes the registers equal again after the step. Equality of every output function makes the outputs agree on that same step. Induction extends the result to every cycle. This argument requires the correct initial relation, valid matching, and checks covering each required next-state and output function under sound assumptions.

### 16. Combinational equivalence — Interpret and debug results

| Method | How to ask about the mismatch | Equivalent cone | Failed comparison |
| --- | --- | --- | --- |
| BDD | Reduce the BDD of $Cland Z$, where $C$ describes the allowed assignments. | The root is terminal 0. | A path to terminal 1 supplies an assignment. |
| SAT | Encode both cones, legal constraints $C$, and the requirement $Z=1$. | UNSAT | SAT supplies an assignment. |

Take $C=1$ when the comparison allows all assignments. With either method, a timeout or an undischarged comparison point leaves the proof incomplete.

```mermaid
flowchart LR
    n0{"Can mismatch be 1"}
    n1["No allowed witness"]
    n2["Inspect witness"]
    n0 -->|"BDD root 0 or SAT UNSAT"| n1
    n0 -->|"BDD path to 1 or SAT SAT"| n2
```

A failed miter gives a real difference under the assignments it was allowed to use. Debug whether that assignment can occur in the intended comparison. First check the matching and setup, including bus order, clocks, reset, scan or test mode, and assumptions. Then trace the first differing point back through the two cones. For the worked example, if reset or a preceding legal sequence can produce $q=1$ and disabling the update is legal, the witness can expose a reachable behavior difference. If a witness relies on an impossible register combination, ordinary CEC may still find it because it treats the cut register bits as free inputs. Proving the combination unreachable or using SEC can settle whether the difference matters to actual executions.

The slide's **waive failure** branch calls for a documented justification, such as a mode explicitly outside scope or an independently proved unreachable condition. For a setup error, correct the setup and rerun. For an in-scope reachable mismatch, debug and fix its root cause, then rerun the comparison. An accepted waiver records the scope or rationale. The proof status should reflect which obligations were established.

### Recap and self-check

Simulation samples specific cases. Formal equivalence asks whether any legal mismatch exists. Shannon expansion splits a function by one variable, ordering controls how tests are arranged, and reduction makes equivalent subfunctions share a representation.

**Try it.** Why can the constant $x_3$ tests in the worked tree disappear? If two diagrams look different, when can comparing their reduced forms settle equivalence?

**Answers.** Both outgoing edges of a constant test give the same result. If both diagrams use the same fixed order, reducing them gives isomorphic graphs exactly when the functions agree.

**SAT self-check.** Is $(a+b)(a')(b')$ satisfiable? Which k-SAT class describes its clause width?

**Answer.** It is UNSAT. The unit clauses force $a=b=0$, making $(a+b)$ false. Its maximum clause width is two, so it is a 2-SAT instance.


**Model checking self-check.** If the checker reports UNSAT for a violation through two clock transitions, what can you conclude? What additional result proved that the controller always avoids $11$?

**Answer.** No allowed trace violates the property through depth two. For $11$, forward reachability stabilized at a set disjoint from the bad state, covering every reachable step.

---

## 08 Technology libraries and cell timing

[Chapter 01](#1-what-the-three-synthesis-inputs-do) introduced the technology library as an input to synthesis. This chapter follows a cell from transistor-level design to the library models used by synthesis, placement and routing, and static timing analysis (STA).

### 1. Library views and cell characterization

A standard-cell library contains reusable implementations of gates, multiplexers, flip-flops, and other building blocks. For example, synthesis can map many designs to the same NAND cell. Each instance uses the same underlying cell design but can drive a different load and have a different delay. Working at the cell level lets tools reason about a large design without simulating each transistor.

| View | Typical contents | Main use |
| --- | --- | --- |
| Liberty (`.lib`, plain text) | Cell functions, area, pin capacitance, timing and power models | Logic synthesis, STA, power analysis |
| Technology LEF (`.lef`) | Routing layers, vias, routing rules, and placement sites | Technology information for physical implementation |
| Cell LEF (`.lef`) | Cell boundary, placement information, pin access geometry, and routing obstructions | Placing cells and routing wires to them |
| Full layout (for example, GDSII) | Detailed geometry on fabrication layers | Layout verification and final stream-out |

Liberty and LEF describe different aspects of the same cells. An inverter's Liberty view tells STA how it behaves electrically. Its LEF view tells the router where it can access the pins. [LEF/DEF Language Reference](https://coriolis.lip6.fr/doc/lefdef/lefdefref/LEFSyntax.html)

**How characterization works.**

1. Design the transistor circuit and choose transistor sizes to meet the intended area, speed, power, and drive-strength goals. Lay out the cell, check the design rules, and verify that the layout implements the intended circuit.
2. Extract layout parasitics and simulate the circuit with SPICE using transistor models from the process design kit (PDK). The layout supplies connectivity and parasitics. The PDK supplies process-specific device models and rules.
3. Repeat with selected process, supply voltage, and temperature (PVT) conditions. For a timing arc, switch the relevant input, hold other pins at values that allow the transition to propagate, and sweep input transition times and output loads.
4. Measure voltage crossings and other quantities from the simulated waveforms. Extract propagation delays, output transition times, input capacitance, and power data. Package the resulting abstract models in Liberty and generate the physical abstracts from the layout.

These are characterization results derived from circuit simulations. The numerical examples below are illustrative calculations.

```mermaid
flowchart LR
    n0["Extracted cell circuit"]
    n1["SPICE"]
    n2["PDK device models"]
    n3["PVT, stimulus and load"]
    n4["Waveforms"]
    n5["Extract timing and power"]
    n6["Liberty"]
    n0 --> n1
    n2 --> n1
    n3 --> n1
    n1 --> n4
    n4 --> n5
    n5 --> n6
```

### 2. Liberty structure and timing arcs

A Liberty file contains a top-level `library` group. Its library-level attributes include units, waveform thresholds and operating conditions, and it can define templates reused by many cells. A `cell` group can give area, leakage power, and a list of pins. A `pin` group can describe direction, input capacitance, output Boolean function, timing arcs, and internal power data. Read a number with its declared units. For example, a delay value of `0.04` with `time_unit : "1ns"` represents 40 ps. A power group describes energy-related behavior under specified activity or conditions. Leakage describes power drawn while the cell is in a steady state and can depend on the logic state.

```mermaid
flowchart LR
    n0["library"]
    n1["Units, thresholds, conditions and templates"]
    n2["cell"]
    n3["Area and leakage"]
    n4["pin"]
    n5["Direction, capacitance or function"]
    n6["timing group"]
    n7["internal power group"]
    n0 --> n1
    n0 --> n2
    n2 --> n3
    n2 --> n4
    n4 --> n5
    n4 --> n6
    n4 --> n7
```

A **timing arc** describes a timing relationship between pins. In a propagation arc from input `A` to output `Z`, Liberty puts the `timing()` group inside `pin(Z)` and names `A` using `related_pin`. In a setup or hold check, the timing group is typically on the constrained data pin and `related_pin` names the reference clock pin.

```liberty
pin (Z) {
    direction : output;
    function : "!A";
    timing () {
        related_pin : "A";
        timing_sense : negative_unate;
        timing_type : combinational;
        /* Characterized delay and transition tables go here. */
    }
}
```

This inverter fragment illustrates nesting. A buffer is **positive unate** because an input rise produces an output rise and an input fall produces an output fall. An inverter is **negative unate** because the directions are opposite. An XOR arc can be **non-unate** because the other input determines its direction. An arc can include a `when` condition for the input state under which its data applies. A flip-flop also has clock-to-Q propagation arcs and constraint arcs such as `setup_rising` and `hold_rising`. In these constraint names, `rising` identifies the reference clock edge, while the tables can distinguish rising and falling data. [Liberty Reference Manual](https://zao111222333.github.io/liberty-db/2020.09/reference_manual.html)

```mermaid
flowchart LR
    n0["A"]
    n1["Inverter propagation"]
    n2["Z: timing group"]
    n3["CLK"]
    n4["Setup and hold constraints"]
    n5["D: timing group"]
    n0 -->|"related_pin"| n1
    n1 --> n2
    n3 -->|"related_pin"| n4
    n4 --> n5
```

### 3. Slew and propagation delay

**Slew**, or transition time in this context, measures how long one signal takes to move between two voltage thresholds. A smaller transition time means a sharper edge. It is measured in units of time. The **lower threshold percentage (LTP)** and **upper threshold percentage (UTP)** set the two crossing levels. With 20% and 80% thresholds and a 1.0 V swing from 0 V, those levels are 0.2 V and 0.8 V.

- Rising slew is the time from crossing the lower threshold to crossing the upper threshold.
- Falling slew is the time from crossing the upper threshold to crossing the lower threshold.
- Liberty can specify separate threshold pairs for rise and fall using `slew_lower_threshold_pct_rise`, `slew_upper_threshold_pct_rise`, and the corresponding `_fall` attributes. Check the library convention before comparing transition times.

**Propagation delay** measures elapsed time between a reference crossing on the input and a reference crossing on the output. The output direction determines whether to use rise or fall delay. The input direction determines which input threshold applies.

| Short name in the lecture | Liberty attribute | Crossing |
| --- | --- | --- |
| IRTP | `input_threshold_pct_rise` | Rising input |
| IFTP | `input_threshold_pct_fall` | Falling input |
| ORTP | `output_threshold_pct_rise` | Rising output |
| OFTP | `output_threshold_pct_fall` | Falling output |

```mermaid
flowchart LR
    n0["Input rises: 20 pct at 90 ps"]
    n1["Input reference: 50 pct at 100 ps"]
    n2["Input rises: 80 pct at 110 ps"]
    n3["Output reference: 50 pct at 140 ps"]
    n4["Output falls: 80 pct at 125 ps"]
    n5["Output falls: 20 pct at 155 ps"]
    n0 --> n1
    n1 --> n2
    n1 -->|"Fall delay: 40 ps"| n3
    n4 --> n3
    n3 --> n5
```

**Worked inverter waveform.** Assume 50% reference points for delay and 20% and 80% thresholds for slew. The rising input crosses 20%, 50%, and 80% at 90, 100, and 110 ps. The falling output crosses 80%, 50%, and 20% at 125, 140, and 155 ps.

| Quantity | Calculation | Result |
| --- | --- | --- |
| Input rise slew | input 80% time minus input 20% time | $110-90=20$ ps |
| Output fall delay | output OFTP time minus input IRTP time | $140-100=40$ ps |
| Output fall slew | output 20% time minus output 80% time | $155-125=30$ ps |

### 4. Delay and slew tables

For a fixed cell arc, PVT corner, and transition direction, a common nonlinear delay model (NLDM) uses input slew $S_{in}$ and output load capacitance $C_L$ to look up both propagation delay and output slew. $C_L$ represents the loading seen by the driver, including downstream pin capacitance and interconnect effects as modeled by the timing tool. A larger capacitive load generally takes longer to charge or discharge. A slower input changes when and how strongly the transistors conduct. The relationship can be nonlinear, so a library stores grid samples. For a NAND gate with the other input held at 1, the active input controls the output and the arc behaves as an inverting arc.

```mermaid
flowchart LR
    n0["Input slew"]
    n1["Table coordinates"]
    n2["Output load"]
    n3["cell_fall"]
    n4["Propagation delay"]
    n5["fall_transition"]
    n6["Output slew"]
    n0 --> n1
    n2 --> n1
    n1 --> n3
    n3 --> n4
    n1 --> n5
    n5 --> n6
```

In the common two-dimensional table, a template identifies the axes, for example `input_net_transition` and `total_output_net_capacitance`. Read the template to determine the order. `cell_rise` and `cell_fall` give delay, while `rise_transition` and `fall_transition` give output slew. The labels refer to the **output** direction. The output transition then helps determine the input slew seen by the receiving cell, with the timing tool accounting for interconnect.

**Worked lookup.** Use this illustrative `cell_fall` table. All entries are delays in ps.

| Input slew | Load 5 fF | Load 15 fF |
| --- | ---: | ---: |
| 20 ps | 30 | 50 |
| 60 ps | 42 | 70 |

At 30 ps input slew, the row fraction is $(30-20)/(60-20)=0.25$. At 10 fF, the column fraction is $(10-5)/(15-5)=0.5$. Interpolate across each row at 10 fF to get 40 ps and 56 ps, then move one quarter of the way from 40 to 56 ps. The estimated fall delay is **44 ps**. The same lookup process on the separate `fall_transition` table would give the output slew. The calculation is bilinear interpolation inside the specified grid.

### 5. Setup and hold constraints

For a flip-flop with positive setup and hold limits, **setup time** $t_{setup}$ sets how early the data must become stable before the active clock edge. **Hold time** $t_{hold}$ sets how long it must remain stable after that edge. These are data-to-clock requirements at the receiving flip-flop. Clock-to-Q delay is a separate propagation measurement from the active clock edge to a crossing at Q. A setup or hold violation can lead to an incorrect capture or metastability. It indicates that the characterized timing guarantee has been lost.

```mermaid
flowchart LR
    n0["920 ps: latest data settling"]
    n1["1000 ps: capture edge"]
    n2["1030 ps: earliest next change"]
    n0 -->|"80 ps setup"| n1
    n1 -->|"30 ps hold"| n2
```

The library characterizer sweeps the relative timing of the data and clock edges and checks circuit behavior against a criterion, such as an allowed increase in clock-to-Q delay. Constraint tables can depend on both data and clock slew, the transition directions, and PVT. Some libraries have negative setup or hold values for particular conditions because the reference points are measured at external pins and internal clock and data paths have different delays. Use the signed library values in timing calculations.

**Worked local timing check.** Suppose the capture edge is at 1000 ps, setup is 80 ps and hold is 30 ps. Data must settle by $1000-80=920$ ps and the earliest subsequent change must be at or after $1000+30=1030$ ps. If data settles at 900 ps, setup slack is $920-900=+20$ ps. If the following change arrives at 1020 ps, hold slack is $1020-1030=-10$ ps. Passing setup and failing hold on the same endpoint is possible. [Chapter 03](#2-static-timing-and-physical-verification) relates these local requirements to the launch and capture times of complete paths.

**Worked load change.** Suppose a driver sees two input pins of 3 fF each and a lumped wire capacitance of 4 fF, giving $C_L=10$ fF. With the 30 ps input slew above, the table gives 44 ps fall delay. Add a third sink of 3 fF and hold the input slew and wire capacitance fixed. The load becomes 13 fF. At 30 ps input slew, the interpolated delays at 5 and 15 fF are 33 and 55 ps. At 13 fF the estimate becomes $33+0.8(55-33)=50.6$ ps, a 6.6 ps increase. A routed design can also change the wire capacitance when adding the sink.

### 6. Static timing analysis and synchronous data propagation

Static timing analysis (STA) checks whether a design can transfer signals on time at the target clock frequency under the timing constraints and operating conditions analyzed. Meeting setup and hold helps the circuit follow its intended sequence of state updates. Functional simulation and formal verification determine whether that sequence implements the specification.

| Method | What it analyzes | What it can establish |
| --- | --- | --- |
| STA | Timing paths in a netlist, with Liberty models, clock and I/O constraints, and interconnect models | Whether the modeled paths meet timing under the analyzed conditions |
| Functional simulation | Circuit behavior in response to testbench stimulus | Whether the outputs and states match expectations for the simulated scenarios |

STA propagates early and late arrival times through timing arcs without running input vectors or simulating a waveform for each case. Late data is critical for setup and early data for hold. Clock arrival times matter to both checks. Tools can use logic conditions, fixed operating modes, and timing exceptions to restrict which arcs or paths are relevant. A timing check still asks when transitions can arrive, while a functional check asks what values the circuit computes.

**Read the circuit.** The lecture uses three data buffers and two clock buffers. In this example, every buffer is non-inverting. A buffer reproduces a transition after a delay. It has no clocked storage. A rising-edge flip-flop samples its D pin at its local clock edge and keeps that value at Q until the next capture. Real flip-flops also have clock-to-Q delay and setup and hold requirements, as described in the preceding section.

```mermaid
flowchart LR
    IN["IN"] --> D1["Data buffer D1"]
    D1 -->|D| F1["FF1"]
    F1 -->|Q| D2["Data buffer D2"]
    D2 -->|D| F2["FF2"]
    F2 -->|Q| D3["Data buffer D3"] --> OUT["OUT"]
    CLK["CLK"] --> C1["Clock buffer C1"]
    C1 -->|Local clock| F1
    C1 --> C2["Clock buffer C2"]
    C2 -->|Local clock| F2
```

The stored state is the ordered pair of Q values, $(Q_1,Q_2)$. D1 delays the external value on its way to FF1. D2 delays FF1's Q value on its way to FF2. D3 delays what the external observer sees after FF2 changes, so it does not change the two-register state. C1 is common to both clock branches. In the simplified circuit, C2 adds delay only on the FF2 branch.

**Follow the healthy pipeline.** The lecture uses $A,B,C,D$ as labels for successive input values. Assume the registers are ideal, the clock branches have negligible skew, and each input value is applied just after the indicated edge and settles at FF1's D pin before the next edge. D2 takes a finite positive time, short enough to deliver FF1's new Q before the next edge. The lecture’s healthy table **starts with the initialized state $(P,Q)$ in cycle 1** and traces normal transfers from edge 2 onward. Treat the first column as initialization, with $P$ settling through D2 before edge 2.

| Cycle, observed after its opening edge | Input launched for a later capture | FF1 Q | FF2 Q |
| --- | --- | --- | --- |
| 1 (initialized trace) | $A$ | $P$ | $Q$ |
| 2 | $B$ | $A$ | $P$ |
| 3 | $C$ | $B$ | $A$ |
| 4 | $D$ | $C$ | $B$ |
| 5 | Next input | $D$ | $C$ |

At edge 2, FF1 sees $A$ and FF2 still sees $P$. The newly launched $A$ leaves FF1 and propagates through D2 after that edge. FF2 can sample it at edge 3. Thus each value advances one register per nominal edge.

### 7. Double clocking, zero clocking, and skew

**What the lower buffer does.** C2 delays the clock waveform that FF2 sees. It does not add a pulse. When a rising edge reaches FF1 at time 0 and reaches FF2 at time $\Delta$, both local edges came from the **same source edge**. FF1 gets a head start. If its new data passes through D2 soon enough, FF2 can capture that new value on its delayed version of the same edge. The lecture calls this **double clocking** because the data passes two register boundaries on one nominal edge.

```mermaid
flowchart LR
    E(("Source edge")) --> L["FF1 clock arrives at 0 ps"]
    E --> C["C2 delays the edge by 80 ps"]
    L --> Q["FF1 launches new A"]
    Q --> D["New A reaches FF2 D at 40 ps"]
    C --> F["FF2 clocks at 80 ps"]
    D -->|Already stable| F
    F --> R["FF2 captures A on the same nominal edge"]
```

In the lecture's idealized delayed-clock example, P is already at FF2 D when its first delayed edge arrives, so FF2 changes from Q to P in cycle 1. In cycle 2, FF1 captures A and FF2 then also captures A. Observing after both local edges gives $(P,P),(A,A),(B,B),(C,C)$. Compare this with the healthy trace above. The second register has lost the intended cycle of separation. If the new transition arrives near the FF2 sampling edge, the result may instead be uncertain or metastable. The repeated-value trace assumes enough time for the new input to settle before that delayed edge.

**Worked hold check.** Ignore uncertainty and take FF1's clock arrival as time zero. FF1 has a minimum clock-to-Q delay of 25 ps and D2 has a minimum delay of 15 ps. The earliest new data reaches FF2 D at 40 ps. If FF2's edge arrives at 80 ps and its hold time is 10 ps, the old data must remain stable until 90 ps. Hold slack is $40-90=-50$ ps. On a trace where that transition reaches FF2 at 40 ps and FF2's setup time is 20 ps, the new data is already stable before the capture edge's 60 ps setup deadline. This explains how the wrong-cycle value can be cleanly captured.

**Worked setup check.** Suppose instead that both clocks arrive together, with a 200 ps period, and that maximum clock-to-Q plus D2 delay is 195 ps. If FF2 requires 20 ps setup, the next edge's deadline is 180 ps, giving setup slack $180-195=-15$ ps. If the data arrives after the next capture edge, FF2 can cleanly capture the old value again provided the old value also meets hold. This missed advance is what the lecture calls **zero clocking**. In this numeric case the new data arrives 5 ps *before* the edge and inside the setup window, so the actual capture is uncertain. A setup violation alone does not determine the captured value.

For the same rising-edge path, define skew $s=t_{\mathrm{clk,FF2}}-t_{\mathrm{clk,FF1}}$, and let $T$ be the period. Without clock uncertainty, the simplified checks are

$$
\begin{aligned}
t_{\mathrm{CQ,max}}+t_{\mathrm{D2,max}} &\le T+s-t_{\mathrm{setup}}
&&\text{(next-edge setup)},\\
t_{\mathrm{CQ,min}}+t_{\mathrm{D2,min}} &\ge s+t_{\mathrm{hold}}
&&\text{(same-edge hold)}.
\end{aligned}
$$

Positive skew delays FF2. This gives a slow data path more time for **setup**, and gives a fast path more opportunity to overtake the same edge and violate **hold**. Increasing the period helps this simple setup check. The period does not appear in the same-edge hold equation. A hold fix can add minimum delay in the data path or reduce excess capture clock skew, followed by rechecking setup. [OpenSTA constraint examples](https://github.com/The-OpenROAD-Project/OpenSTA/blob/master/doc/Examples.md)


### 8. Setup from the clock source and the timing constraints

Section 7 expressed the setup check using skew. The lecture diagram measures everything from the clock source instead. Take the source's launch edge as time zero and assume a single rising-edge clock, one-cycle setup, and zero uncertainty in this example.

```mermaid
flowchart LR
    L(("Source edge at 0")) -->|Launch clock latency| LC["FF1 clock pin"]
    LC -->|Clock-to-Q| Q["FF1 Q"]
    Q -->|Data path delay| D["FF2 D: actual arrival"]
    C(("Next source edge at T")) -->|Capture clock latency| CP["FF2 clock pin: capture edge"]
    CP -->|Move earlier by setup time| R["FF2 D: required time"]
    D --> S{"Arrival at or before deadline?"}
    R --> S
```

| Lecture term | Meaning |
| --- | --- |
| $T_{\mathrm{launch}}$ | Clock path delay from the source to FF1's clock pin. Since the source edge is at zero, this is also FF1's local launch time. |
| $T_{\mathrm{clk\text{-}q,l}}$ | Time after the local launch edge for FF1's Q to change. Use the appropriate late value for setup. |
| $T_{\mathrm{data}}$ | Delay from FF1 Q to FF2 D through combinational cells and nets. |
| $T_{\mathrm{period}}$ | Time between consecutive source edges for this clock. |
| $T_{\mathrm{capture}}$ | Clock path delay from the source to FF2's clock pin. The next local capture edge is at $T_{\mathrm{period}}+T_{\mathrm{capture}}$. |
| $T_{\mathrm{setup,c}}$ | How far before the local capture edge the data must settle, from FF2's characterized setup arc. |
| $t_{\mathrm{req,set}}$ | Latest acceptable data arrival time at FF2 D, measured from the same source time origin. |

$$
\begin{aligned}
t_{\mathrm{arrival}} &= T_{\mathrm{launch}} + T_{\mathrm{clk\text{-}q,l}} + T_{\mathrm{data}},\\
t_{\mathrm{req,set}} &= T_{\mathrm{period}}+T_{\mathrm{capture}}-T_{\mathrm{setup,c}},\\
\mathrm{slack}_{\mathrm{setup}} &= t_{\mathrm{req,set}}-t_{\mathrm{arrival}}.
\end{aligned}
$$

For example, let the launch latency, clock-to-Q, and data delay be 60, 80, and 710 ps. Data arrives at 850 ps. With a 900 ps period, 40 ps capture latency, and 50 ps setup, the capture edge is at 940 ps and the required time is 890 ps. Setup slack is **+40 ps**. Decreasing the period or capture latency moves the deadline earlier. Increasing the launch latency or data delay makes data arrive later. Each 50 ps change in one of those directions, with everything else fixed, gives **−10 ps** slack. Zero slack just meets this simplified equation. Real checks also account for uncertainty and the applicable early and late clock models.

**Data paths and clock paths.** In the second slide, the four data paths are IN through D1 to FF1 D, IN through D2 to OUT1, FF1 through D3 to FF2 D, and FF2 through D4 to OUT2. Input ports seed arrival times directly. A register-launched path starts with the edge at its clock pin and includes the clock-to-Q arc before traversing the combinational logic. Register D pins get setup and hold checks against their capture clocks. Output ports use external timing requirements when constrained. The two clock paths both start at the CLK source and reach the local clock pins through their respective buffer chains. Clock paths can also pass through inverters, gating cells, and multiplexers. Their timing models must account for the edge that actually reaches the register.

**SDC** stands for Synopsys Design Constraints. An SDC file uses Tcl-style commands to provide timing intent for a design or operating mode. It may define primary and generated clocks, uncertainty, external input and output delays, input slew or driving cells, output loads, fixed mode values, and timing exceptions such as multicycle and false paths. These constraints tell STA which edges and paths to check and how the design interfaces with its environment. Liberty supplies cell behavior, while the netlist supplies connectivity.

```tcl
# Illustrative constraints for the ports in the lecture.
# Times are in ns if the tool uses ns.
create_clock -name core_clk -period 0.900 [get_ports CLK]
set_input_delay -clock core_clk -max 0.200 [get_ports IN]
set_input_delay -clock core_clk -min 0.050 [get_ports IN]
set_output_delay -clock core_clk -max 0.150 [get_ports {OUT1 OUT2}]
set_output_delay -clock core_clk -min -0.030 [get_ports {OUT1 OUT2}]
```

The input delays specify when the external source can deliver data relative to the clock. The output delays encode the external timing budget. With no additional adjustments, a −0.030 ns minimum output delay represents a 30 ps hold requirement at a receiver sharing the reference edge. [OpenSTA constraint examples](https://github.com/The-OpenROAD-Project/OpenSTA/blob/master/doc/Examples.md)

### 9. Timing graph, delay calculator, and interconnect models

The timing graph represents pins and ports as **vertices** and timing dependencies as directed **arcs**. For an acyclic combinational timing region the graph permits topological traversal. Flip-flops divide successive data cycles, and combinational loops require special handling before traversal. A source has no incoming edge in the graph being traversed. A sink has no outgoing edge. The analysis seeds timing startpoints and applies the appropriate constraints at endpoints, with launch and capture clock arrivals computed separately.

```mermaid
flowchart LR
    A["I1 input a1"] -->|Cell arc| Y["I1 output y"]
    B["I1 input a2"] -->|Cell arc| Y
    Y -->|Net arc| C["I2 input a1"]
    Y -->|Another sink on the same net| D["I3 input a"]
```

A **cell arc** connects two pins of a cell, such as an inverter input to its output. Liberty defines the relevant pin relationships and characterized propagation or constraint data. A **net arc** goes from a driver pin to a connected load pin. The netlist identifies that connection and the interconnect model determines its delay. A particular routed net and its delay are design-specific. A cell's Liberty file can provide input pin capacitance, but the routed wire's parasitics come from physical design or estimation.

**Is delay actually computed?** Yes. A delay calculator combines characterized cell data with the driver input slew, receiver pin loading, and interconnect model. It calculates or estimates delays and resulting slews for the specific instance and conditions. STA can also read externally calculated delays in flows that provide them. A **stage** in this calculation is one driving cell output, its fanout wires, and its driven pins. For example, if I1 drives I2 and I3, I1's output net and both sink pins are one stage. I2 driving I4 is another. It is useful to traverse in topological order so the next driver has its input transition information. A tool can seed primary inputs from a specified input transition, an external driving-cell model, or its configured defaults. [OpenSTA delay calculator and parasitics API](https://github.com/The-OpenROAD-Project/OpenSTA/blob/master/doc/StaApi.md)

```mermaid
flowchart LR
    IN["Input waveform or slew"] --> D["Driver cell model"]
    D --> N["Fanout interconnect model"]
    N --> A["Receiver A load"]
    N --> B["Receiver B load"]
    A --> W1["A waveform, arrival, and slew"]
    B --> W2["B waveform, arrival, and slew"]
```

| Driver model | What the library provides | How to read it |
| --- | --- | --- |
| NLDM, nonlinear delay model | Tabulated cell delay and output transition versus input slew and output load | Fast lookup and interpolation as in Section 4. A compact transition description summarizes the waveform. |
| CCS, Composite Current Source | Characterized, time-dependent current data for driving the output, with receiver modeling supported by the CCS model | The calculator uses the current and the network to estimate voltage waveforms and threshold crossings. |
| ECSM, Effective Current Source Model | Characterized waveform data for current-source-based modeling, commonly sampled output voltage waveforms in its timing view | The calculator uses the characterized response to model driver behavior with the actual load and interconnect. |

CCS and ECSM retain more waveform information than a delay and a single slew number. The supported views, receiver treatment and numerical algorithms depend on the library and tool. [Liberty reference manual](https://zao111222333.github.io/liberty-db/2020.09/reference_manual.html)

| Interconnect treatment | What it means |
| --- | --- |
| Zero wire parasitics | Use ideal wires for a rough check. Receiver pin capacitance may still load the driver. |
| Lumped capacitance | Replace the distributed net by an equivalent capacitance at the driver. This models driver loading but the simplified single-node model has no sink-specific wire propagation delay. |
| Parasitic extraction | Use the placed or routed geometry and layer models to estimate wire resistance, ground capacitance, and coupling capacitance. Extraction supplies a circuit model for delay calculation. |
| Elmore delay | For an RC tree, estimate a sink's response using a sum of shared-path resistance times capacitance. It is a first-moment time estimate. A first moment is distinct from the exact 50% crossing. |
| Asymptotic Waveform Evaluation (AWE) | Match several moments of a linear network to construct a smaller model of its waveform. This can capture behavior that one RC time constant misses. |

**Worked RC example.** A 100 Ω shared wire leads to a branch point with 10 fF to ground. A further 200 Ω wire leads to sink B with 20 fF. The Elmore time to B is $100(10+20)\,\Omega\,\mathrm{fF}+200(20)\,\Omega\,\mathrm{fF}=7$ ps. At the branch point, the time estimate is 3 ps because the 200 Ω segment is outside its path. The 20 fF still loads the shared segment in both calculations. [Pillage and Rohrer, Asymptotic Waveform Evaluation for Timing Analysis](https://cseweb.ucsd.edu/classes/fa04/cse245/Reading/awe.pdf)

**SPEF** means Standard Parasitic Exchange Format. A SPEF file describes the parasitic network of named design nets, with units, connected pins, and resistance and capacitance entries. It can include coupling capacitance between nets. The extractor writes it and STA maps its net and node names onto the design. SPEF carries electrical parasitics. Clock definitions belong in SDC and the cell timing tables belong in Liberty. Different extraction assumptions can produce different SPEF files for the same layout. [OpenSTA SPEF input examples](https://github.com/The-OpenROAD-Project/OpenSTA/blob/master/doc/Examples.md)

### 10. Arrival time, required time, and slack on a graph

**Arrival time** $A$ measures when a transition is expected or bounded at a pin. With one incoming arc of delay $d_{ij}$, simply add it to the predecessor arrival. For a fixed timing view with multiple predecessors, the simplified propagation is

$$
A_{j,\mathrm{early}}=\min_{i\to j}(A_{i,\mathrm{early}}+d_{ij,\mathrm{early}}),
\qquad
A_{j,\mathrm{late}}=\max_{i\to j}(A_{i,\mathrm{late}}+d_{ij,\mathrm{late}}).
$$

Compute arrivals in **forward topological order**. Visit a vertex after all its predecessors have been processed. A gate can be affected by multiple arrivals and can toggle before settling, so these values bound relevant transition events in the timing model. This compact representation avoids keeping every path's arrival separately. For slide 8, the three incoming windows are $[100,150]$, $[80,120]$, and $[150,200]$. With a delay of 10 on each arc the candidate windows become $[110,160]$, $[90,130]$, and $[160,210]$. The overall early and late bounds are **90 and 210**.

**Required time** $R$ is a deadline for setup and a lower limit for hold. Seed setup at a capture endpoint using its capture edge minus setup time. Seed hold from the relevant same-cycle capture edge plus hold time for an ordinary same-clock path. Walk **backward** after computing all successor requirements. Subtract the arc delay to move a requirement upstream.

$$
R_{i,\mathrm{setup}}=\min_{i\to j}(R_{j,\mathrm{setup}}-d_{ij,\mathrm{late}}),
\qquad
R_{i,\mathrm{hold}}=\max_{i\to j}(R_{j,\mathrm{hold}}-d_{ij,\mathrm{early}}).
$$

Setup keeps the earliest deadline among fanouts. Hold keeps the latest lower bound. Setup slack is $R_{\mathrm{setup}}-A_{\mathrm{late}}$, and hold slack is $A_{\mathrm{early}}-R_{\mathrm{hold}}$. Negative slack flags a violation. These recurrences illustrate one compatible set of timing tags. Real tools typically distinguish transition direction, clock and edge, analysis view, and exceptions when combining results.

**Slides 9 and 10 worked together.** Each arc takes one time unit. Sources 1, 2 and 3 have arrival 0. Sinks 19 and 20 have setup requirements 12 and 11 respectively.

```mermaid
flowchart LR
    n1((1)) --> n4((4)) --> n10((10)) --> n12((12)) --> n17((17)) --> n19((19))
    n2((2)) --> n5((5)) --> n7((7)) --> n8((8)) --> n10
    n7 --> n9((9)) --> n11((11)) --> n13((13)) --> n14((14))
    n3((3)) --> n6((6)) --> n14
    n14 --> n15((15)) --> n17
    n14 --> n16((16)) --> n18((18)) --> n20((20))
```

| Vertex | Late arrival | Setup required | Setup slack |
| --- | ---: | ---: | ---: |
| 1 | 0 | 7 | 7 |
| 2 | 0 | 2 | 2 |
| 3 | 0 | 6 | 6 |
| 4 | 1 | 8 | 7 |
| 5 | 1 | 3 | 2 |
| 6 | 1 | 7 | 6 |
| 7 | 2 | 4 | 2 |
| 8 | 3 | 8 | 5 |
| 9 | 3 | 5 | 2 |
| 10 | 4 | 9 | 5 |
| 11 | 4 | 6 | 2 |
| 12 | 5 | 10 | 5 |
| 13 | 5 | 7 | 2 |
| 14 | 6 | 8 | 2 |
| 15 | 7 | 10 | 3 |
| 16 | 7 | 9 | 2 |
| 17 | 8 | 11 | 3 |
| 18 | 8 | 10 | 2 |
| 19 | 9 | 12 | 3 |
| 20 | 9 | 11 | 2 |

At vertex 14 the late arrival is $\max(5+1,1+1)=6$. In the backward pass, its two successor requirements yield $\min(10-1,9-1)=8$. The path via 16 imposes the tighter deadline. At sink 19 the setup slack is $12-9=3$. At sink 20 it is $11-9=2$. If vertex 14 instead needed a hold check against lower bounds of 4 at vertex 15 and 6 at vertex 16, with both minimum arc delays equal to 1, vertex 14 would have to keep the stricter lower bound $\max(4-1,6-1)=5$.

### 11. Slew propagation and graph versus path analysis

An arrival time gives a threshold-crossing time. Slew gives the duration of the edge. The next cell's delay lookup needs both the input slew and its output loading. Therefore the tool also propagates edge direction and slew through the graph. Even transitions of the same polarity at one output can have different slews depending on which input arc caused them.

For a fixed arc, load and corner, if delay and output slew are **monotonically nondecreasing** over the relevant input slew interval, the endpoints of the interval suffice to bound both model outputs. For an input range $[s_{\min},s_{\max}]$ the tool can evaluate the model at the two endpoints. Combine legal incoming candidates as $S_{j,\min}=\min_i OS_{ij,\min}$ and $S_{j,\max}=\max_i OS_{ij,\max}$, where $OS$ denotes an arc's computed output slew. This is the simplifying assumption in the slide. Verify it for the model and range in use. A nonmonotonic function can have its extrema inside the interval, requiring other bounding or evaluation strategies.

**Slide 13 worked example.** All values below use the slide's consistent time units. Through $a\to y$, the arrival is $100+50=150$ and the slew is 10. Through $c\to y$, the arrival is $20+80=100$ and the slew is 30. The next arc $y\to x$ has delay 30 and output slew 10 for input slew 10, and delay 100 and output slew 20 for input slew 30.

| Analysis | Arrival and slew at $y$ | Delay from $y$ to $x$ | Arrival at $x$ |
| --- | --- | ---: | ---: |
| Graph-based bound | Latest arrival 150 and slowest slew 30 | 100 | 250 |
| Follow path through $a$ | Arrival 150 and slew 10 | 30 | 180 |
| Follow path through $c$ | Arrival 100 and slew 30 | 100 | 200 |

The graph-based bound combines the latest arrival from $a$ with the slowest slew from $c$. No path in this example carries both, so 250 bounds the two results but is pessimistic by 50. Path-based analysis can retain or recompute the arrival and slew together on a selected path, at additional cost. Here the largest path-specific result is 200, through $c$.

### 12. PVT and RC corners, MMMC, and on-chip variation

Transistor speed and wire behavior vary across fabrication and operating conditions. Timing signoff checks specified combinations instead of relying on nominal delays. There are three scenario axes in the lecture.

```mermaid
flowchart LR
    P["PVT cell libraries"] --> S["Analyze configured scenarios"]
    M["Mode-specific SDC constraints"] --> S
    R["RC extraction corners and SPEF"] --> S
    S --> Q["Check setup, hold, and other timing limits"]
    O["OCV policy and uncertainty"] --> Q
```

| Axis | What changes | Examples |
| --- | --- | --- |
| PVT library corner | Global process assumptions, operating supply voltage and temperature for cells | Slow, typical, or fast process at specified voltage and temperature. Which corner is worst depends on the path and check. |
| Mode | Legal clocks, frequencies, I/O requirements, and active logic | Functional, scan shift, scan capture, sleep, or turbo. Each may use different SDC constraints. |
| RC corner | Wire resistance, ground capacitance and coupling assumptions | Multiple extracted parasitic views, often delivered as separate SPEF files. |

**Multi-mode multi-corner (MMMC)** analysis covers the required combinations. Three PVT choices, four modes, and two RC views give up to $3\times4\times2=24$ candidate combinations. The signoff setup selects applicable scenarios, with early and late views paired according to the flow. A functional mode at turbo frequency can be setup-critical while a scan path can be hold-critical. [OpenSTA examples of corners, modes, and scenes](https://github.com/The-OpenROAD-Project/OpenSTA/blob/master/doc/ChangeLog.md)

**On-chip variation (OCV)** accounts for differences between delay elements on the same die, even within one global scenario. In a simple OCV model, a derate is a multiplier. A nominal 100 ps arc with early factor 0.95 and late factor 1.05 contributes 95 or 105 ps under those respective assumptions. The factors here are illustrative. Policies can distinguish clock versus data paths, cell versus net delays, early versus late bounds, and the corner being analyzed. For setup, late launch/data and early capture are the unfavorable directions. For hold, early launch/data and late capture are unfavorable. Shared clock segments require correlation handling so the same physical segment is not assigned unrealistically independent extremes without correction. Some flows use more detailed path-depth or statistical variation models. Clock uncertainty accounts for effects such as jitter according to the analysis setup, alongside the characterized corners and variation policy.

### Recap and self-check

An inverter input rises through its reference threshold at 100 ps and its output falls through the output reference threshold at 140 ps. Which delay table applies? Can those two crossings also determine the output slew?

**Answer.** Use `cell_fall` because the output falls. The propagation delay is 40 ps. Output slew requires the two slew-threshold crossings on the output waveform or the corresponding `fall_transition` lookup.

---

## 09 Tcl and SDC for VLSI

### 1. Tcl fundamentals for EDA scripts

**Tcl** is the scripting language used by many EDA shells. It handles variables, loops, files, and command execution. **SDC** is a set of timing-constraint commands provided by an EDA tool. Plain `tclsh` can run the first example below. For `get_ports`, `create_clock`, and other design commands, load the design in a compatible EDA shell.

| Syntax | What Tcl does |
| --- | --- |
| `set period 10.0` | Runs command `set` with two arguments and stores a value. `set period` alone reads it. |
| `$period` | Substitutes the variable's value within the current word. |
| `[expr {$period * 1000}]` | Runs the command inside brackets and substitutes its result. |
| `"Period is $period ns"` | Keeps the text as one word and performs substitutions. |
| `{Period is $period ns}` | Keeps the text as one word and normally suppresses substitutions on that parsing pass. Tcl handles backslash-newline specially. |
| `expr {$period / 2.0}` | Passes one braced expression to `expr`, which evaluates it and resolves the variable. A decimal operand is useful when division needs a fractional result. |
| `[list IN OUT]` | Constructs a Tcl list, preserving argument boundaries. Use `lindex`, `llength`, or `foreach` to access it. |
| `# comment` | Starts a comment where Tcl expects a command. A newline usually ends a command. A backslash immediately before the newline continues it. |

```tcl
proc mhz_from_ns {period_ns} {
    if {$period_ns <= 0} {
        error "Clock period must be positive"
    }
    return [expr {1000.0 / $period_ns}]
}

set periods_ns [list 10.0 20.0]
foreach period_ns $periods_ns {
    set frequency [mhz_from_ns $period_ns]
    puts [format "%.1f ns -> %.1f MHz" $period_ns $frequency]
}
```

The procedure has a local argument, `period_ns`. The loop calls it twice and prints **100.0 MHz** and **50.0 MHz**. Braces around the loop body let `foreach` evaluate the body afresh each iteration. `source file.tcl` runs a script in the current interpreter. In a real flow, paths and clock names are often variables so a script can serve multiple runs. [Tcl language syntax reference](https://www.tcl-lang.org/man/tcl8.6/TclCmd/Tcl.htm)

**Read an EDA command from the inside out.** In `create_clock -name EXT_CLK -period 10 [get_ports clk_in]`, Tcl runs `get_ports clk_in` first. The result identifies a design object that the outer command constrains. `get_ports` searches top-level interfaces, `get_pins` searches instance pins such as `CS1/clk_g`, `get_cells` selects instances, and `get_clocks` selects defined clock objects. For a bus bit, `[get_ports {data[0]}]` protects the literal brackets from Tcl. Matching rules also belong to the EDA tool. Check the actual match before using it. Some tools return opaque collections and provide commands such as `sizeof_collection` and `foreach_in_collection`. Use ordinary list operations only where the tool documents a Tcl list result.

### 2. Where constraints come from

Designers get constraints from the required frequency, interface timing diagrams, oscillator or PLL specifications, board delays, mode definitions, and library limits. Tools can generate a starting point or derive some clock information. Designers still verify which signals are clocks, which I/O delays apply, and which paths really qualify for exceptions.

| Constraint type | Examples |
| --- | --- |
| Clock | Period, waveform, latency, uncertainty, generated-clock relationships |
| External environment | Input and output delay, input slew or driving cell, output load |
| Design behavior | Mode values, false paths, multicycle paths |
| Electrical rules and optimization goals | Maximum transition, maximum capacitance, area or timing targets where supported |

A missing constraint can leave a path unchecked. An overly tight constraint can cost area or power, and an overly loose one can let a real timing failure pass. Check that object names resolve and timing reports cover the intended modes and endpoints. An RTL statement such as `assign y = a + b;` describes addition. A ripple-carry structure is often compact, with a long carry chain. Lookahead or prefix logic can shorten the carry path at a cost in gates, wiring, or power. Constraints guide implementation choices within the tool's repertoire. They do not dictate which adder architecture a particular tool will choose.

### 3. Primary clocks, generated clocks, and clock margins

A **primary clock** starts a timing waveform at the model boundary or at an independent internal source. A **generated clock** has a waveform derived from another clock, for example through division or phase shifting. The clock from which its waveform is derived is its **master clock**. A generated clock may in turn be the master for another generated clock.

```tcl
# Assume time units of ns and an already loaded design.
create_clock -name EXT_CLK -period 10 -waveform {0 4} [get_ports clk_in]
create_clock -name INT_CLK -period 10 [get_pins CS1/clk_g]

# Separate illustration with a divider driven by CS1/CLK.
create_clock -name CLK -period 10 [get_pins CS1/CLK]
create_generated_clock -name GCLK -source [get_pins CS1/CLK] -divide_by 2 [get_pins CS2/GCLK]
```

The names and pin capitalization follow the separate lecture examples. Use the pins present in the loaded netlist. `create_clock` defines an STA object and its edge times. It creates no generator, wire, or flip-flop in the circuit. `EXT_CLK` rises at 0, 10, and 20 ns and falls at 4, 14, and 24 ns, giving a 40% duty cycle. The default waveform in this example is a rise at 0 and a fall at half the period. `create_generated_clock` associates a master waveform at `-source` with the generated clock at the target pin. If more than one clock reaches the source, select the intended master using the tool's documented option. In the slide, a D flip-flop feeds inverted Q back to D. It toggles on every master rising edge. With the displayed initial phase, GCLK rises at 0, 20 and 40 ns and falls at 10, 30 and 50 ns. Its period is 20 ns. If hardware reset or alignment produces another phase, the constraint must describe that relationship.

```mermaid
flowchart LR
    G["Clock generator"] -->|Source latency| P["Clock definition point"]
    P -->|Launch network latency| L["Launch register clock pin"]
    P -->|Capture network latency| C["Capture register clock pin"]
    P --> T["Toggle DFF with inverted Q feedback"]
    T -->|Divide by 2| D["Generated clock output"]
```

`set_clock_latency` can model delay upstream of the definition point with `-source` and ideal clock-network delay downstream without it, according to the tool's support. For a 0.30 ns source delay and 0.15 ns network delay, the modeled pin edge is 0.45 ns after the reference edge. With a propagated clock after clock-tree implementation, use the calculated network delay and avoid counting the same latency twice.

```tcl
set_clock_latency -source 0.30 [get_clocks EXT_CLK]
set_clock_latency 0.15 [get_clocks EXT_CLK]
set_clock_uncertainty -setup 0.020 [get_clocks EXT_CLK]
set_clock_uncertainty -hold 0.015 [get_clocks EXT_CLK]
```

**Jitter** is variation in edge timing over time. **Skew** is the difference in arrival time between two clock sinks. Clock uncertainty can budget jitter, estimated skew before the clock tree is known, and explicit safety margins. Avoid budgeting the same skew again once it is modeled in the clock paths. In the simple setup check, 20 ps of uncertainty makes the deadline 20 ps earlier. In the simple hold check, 15 ps makes the earliest allowed data arrival 15 ps later. If setup slack was +40 ps and hold slack was +25 ps, those margins reduce them to +20 ps and +10 ps respectively. [OpenSTA constraint examples](https://github.com/The-OpenROAD-Project/OpenSTA/blob/master/doc/Examples.md)

### 4. Input and output constraints at the design boundary

```mermaid
flowchart LR
    S["Common reference clock"] -->|External launch clock branch| FIN["External launch FF"]
    S -->|Local clock path| F["Internal registers"]
    S -->|External capture clock branch| R["External capture FF"]
    FIN -->|Board data delay DIN| IN["IN port"]
    IN --> F --> OUT["OUT port"]
    OUT -->|Board data delay DOUT| R
```

**Input arrival.** `set_input_delay` says when data reaches the input port relative to the specified clock edge. Use `-max` for the late arrival used in setup and `-min` for the early arrival used in hold. In the slide's common-origin convention, add external launch clock branch delay CE1, external FIN clock-to-Q, and external data-path delay DIN. If you choose another clock definition point, express the arrival relative to that reference and account for clock latency only once.

| Input contribution | Early | Late |
| --- | ---: | ---: |
| External launch clock branch | 20 ps | 30 ps |
| FIN clock-to-Q | 45 ps | 80 ps |
| External data path DIN | 60 ps | 140 ps |
| Arrival at IN | **125 ps** | **250 ps** |

```tcl
create_clock -name SYS_CLK -period 2.000 [get_ports CLK]
set_input_delay -clock [get_clocks SYS_CLK] -max 0.250 [get_ports IN]
set_input_delay -clock [get_clocks SYS_CLK] -min 0.125 [get_ports IN]
```

**Input transition.** Arrival says *when* an edge reaches IN. Slew says *how long* it takes to transition. `set_input_transition -rise -max 0.010 [get_ports IN]` supplies a 10 ps rising slew for the maximum-delay view under the ns assumption. Supply the relevant falling and early cases as well. Alternatively, `set_driving_cell -lib_cell BUF1X [get_ports IN]` models the external driver with a characterized Liberty cell. The tool can estimate its transition using the input loading. Use a real cell name and check the tool convention for which upstream driver delays are included so they are not counted twice.

**Output deadline.** `set_output_delay` encodes the timing required by a receiver outside the design. Let $e_{cap}$ be the receiver clock offset from the chosen reference. In the lecture's simple single-reference setup, the output delay values are

$$
OD_{\max}=DOUT_{\max}+t_{\mathrm{setup,ext}}-e_{cap,\mathrm{early}},
\qquad
OD_{\min}=DOUT_{\min}-t_{\mathrm{hold,ext}}-e_{cap,\mathrm{late}}.
$$

The next-edge setup deadline at OUT is $T-OD_{\max}$. The same-edge hold boundary at OUT is $-OD_{\min}$ when the reference edge is at zero. The signs follow from comparing the arrival at the *external* D pin against the receiver edge. This is equivalent to the slide's virtual receiver with zero setup and hold whose external timing has been folded into the port constraints.

In the slide, $DOUT_{\max}=400$ ps, capture clock offset is 20 ps, and external setup is 30 ps. Thus $OD_{\max}=410$ ps and a 2 ns period gives an OUT deadline of 1590 ps. For an illustrative hold case, add $DOUT_{\min}=20$ ps and external hold of 40 ps with the same clock offset. Then $OD_{\min}=-40$ ps, so OUT must hold the old value until 40 ps after the reference edge. Negative minimum output delay is valid.

```tcl
set_output_delay -clock [get_clocks SYS_CLK] -max 0.410 [get_ports OUT]
set_output_delay -clock [get_clocks SYS_CLK] -min -0.040 [get_ports OUT]

# If the tool's capacitance unit is pF, this is 39 fF.
set_load 0.039 [get_ports OUT]
```

The load models the electrical demand on the OUT driver and affects its actual delay and slew. Output delay sets the timing requirement for OUT. Check the tool's time and capacitance units and consider a virtual clock for external timing when the reference is not a physical port clock.

### 5. False paths and multicycle paths

A **false path** is a path whose normal timing check does not apply under the stated mode or architecture. For example, timing through a disabled test branch can be irrelevant in functional mode when the select is fixed. Prefer mode constraints where they describe the actual logic. A targeted `set_false_path` removes a timing obligation for the specified path, so confirm why it is safe and check that the selector does not match other paths. A failed timing report alone is no justification for an exception.

A **multicycle path** still transfers data. Its protocol makes the effective capture edge later than the default next edge. Suppose both registers use the same clock, the launch happens at edge 0, and a verified enable protocol makes edge 4 the intended capture. In the slide's same-clock SDC convention, moving setup to edge 4 can also move the default hold relationship to edge 3. The paired hold exception restores the original same-edge hold relationship.

| Constraints on the path | Hold edge | Setup edge |
| --- | ---: | ---: |
| Default single-cycle analysis | 0 | 1 |
| Four-cycle setup alone | 3 | 4 |
| Four-cycle setup and paired three-cycle hold | 0 | 4 |

```tcl
set launch_pin [get_pins FF1/CP]
set capture_pin [get_pins FF2/D]
set_multicycle_path 4 -setup -from $launch_pin -to $capture_pin
set_multicycle_path 3 -hold  -from $launch_pin -to $capture_pin
```

At a 2 ns period, edge 4 is at 8 ns. The hold edge in the paired example remains edge 0, with the library's hold time still applied. Verify both edge pairs in timing reports. The familiar $N$ setup and $N-1$ hold relationship applies to this illustrated same-clock case. Different frequencies, phases or `-start` and `-end` conventions require explicit edge analysis. These commands describe existing functional behavior. They add no capture enable to RTL. [AMD, multicycles in a single clock domain](https://docs.amd.com/r/2025.1-English/ug903-vivado-using-constraints/Multicycles-in-Single-Clock-Domain)

### 6. Technology mapping and timing-driven optimization

[Chapter 01](#4-how-logic-optimization-and-technology-mapping-work) introduced mapping. A mapper takes generic logic, a technology library, and constraints and picks connected cells that implement the same logic. The library may offer several sizes and threshold-voltage variants of one function. Stronger drive can help with load. Lower threshold voltage often improves speed at the cost of leakage. A mapper can search for lower area subject to a delay limit or improve delay subject to an area or power budget.

**Slides 17–19 worked example.** Map $Y=\neg(AB+C)=\neg(AB)\land\neg C$. The lecture uses these illustrative units and assumes fixed cell delays, simultaneous input arrivals, and additive area and power costs.

| Cell | Function | Area | Delay | Power cost |
| --- | --- | ---: | ---: | ---: |
| INV1 | Inverter | 1 | 4 | 5 |
| NAND1 | Two-input NAND | 4 | 8 | 20 |
| NAND1_LP | Low-power two-input NAND | 5 | 12 | 6 |
| AND1 | Two-input AND | 8 | 9 | 30 |

```mermaid
flowchart LR
    AB["A and B"] --> N["NAND1"]
    C["C"] --> I["INV1"]
    N --> X["NAND1"]
    I --> X
    X --> V["INV1"] --> Y1["Y: mapping 1"]
    N --> D["AND1"]
    I --> D
    D --> Y2["Y: mapping 2"]
```

The diagram shares the first two calculations for comparison. Each row below describes a separate implementation. In mapping 1 the final NAND plus inverter implements AND. In mapping 2 one AND cell implements that same operation.

| Mapping | Area | Delay from A or B | Delay from C | Power cost |
| --- | ---: | ---: | ---: | ---: |
| 1 | $4+1+4+1=10$ | $8+8+4=20$ | $4+8+4=16$ | $20+5+20+5=50$ |
| 2 | $4+1+8=13$ | $8+9=17$ | $4+9=13$ | $20+5+30=55$ |

With delay budget 18, mapping 2 meets timing. With delay budget 20, mapping 1 meets it with less area. If the first NAND in mapping 1 is replaced with NAND1_LP, its A/B delay becomes 24, area 11 and power cost 36. A real timing run recalculates arc delays using slew, loading and parasitics. [Berkeley ABC synthesis and verification](https://people.eecs.berkeley.edu/~alanmi/abc/abc.htm)

**Resizing.** Replacing a gate with a stronger version can reduce its delay and output slew. The larger gate can increase the load on its preceding driver and degrade timing both into the new gate and on other branches of that driver. For example, delays of 30, 50 and 35 ps through a three-cell path sum to 115 ps. If resizing the middle cell changes those values to 38, 37 and 30 ps, the new total is 105 ps. Check the other fanout paths, hold slack and electrical constraints before retaining the change.

**Restructuring.** The slide's AND cone computes $ABCD$ with gate delay 50 and arrivals $A=40$, $B=70$, $C=20$, and $D=30$. Adding 50 to the maximum input arrival at each gate gives the following results.

```mermaid
flowchart LR
    A["A 40 and B 70"] --> X["AND: 120"]
    X --> Y["AND with C 20: 170"]
    Y --> Z["AND with D 30: 220"]
    C["C 20 and D 30"] --> P["AND: 80"]
    P --> Q["AND with A 40: 130"]
    Q --> R["AND with B 70: 180"]
```

The initial order makes the latest input B pass through all three gates. The reordered cone gives B only the final gate, and the worst output arrival drops from 220 to 180. B's own arrival candidate is 120, while the branch entering the final gate at 130 now determines the result. The Boolean function is unchanged by AND's associativity and commutativity. In a real design, changes in fanout and routing can change the gain, so rerun STA and check equivalence.

### 7. Fanout optimization with buffers

**Fanout** is the number of sinks driven by a net. The electrical load also depends on pin capacitances and wiring. In slide 1, gate G originally drives every sink on net N. If P1 is timing-critical, leave it directly connected to G and move the other sinks behind buffer B1. G then drives P1 and the input of B1. The buffer supplies the current to switch the other loads. The logic level seen by the sinks is preserved by a non-inverting buffer.

```mermaid
flowchart LR
    subgraph Original["Original high-fanout net"]
        G0["Gate G"] --> P0["Critical sink P1"]
        G0 --> O0["Other sinks P2 through P100"]
    end
    subgraph Bypass["Keep the critical branch direct"]
        G1["Gate G"] --> P1["Critical sink P1"]
        G1 --> B1["Buffer B1"] --> O1["Other sinks P2 through P100"]
    end
    subgraph Split["Split the load across two branches"]
        G2["Gate G"] --> B2["Buffer B1"] --> O2["Sinks P1 through P50"]
        G2 --> B3["Buffer B2"] --> O3["Sinks P51 through P100"]
    end
```

For an illustrative calculation, 100 pins at 2 fF each and 20 fF of wire load give G a load of 220 fF. If buffering leaves 5 fF of wire on G's net and B1 has a 4 fF input, G now sees $2+4+5=11$ fF. P1 can receive a faster edge because G drives much less load. The other sinks include B1's delay, but their total delay can still improve if the reduction in driver and wire delay outweighs it. If one buffer cannot drive the group well, split sinks by location or timing need and size the buffers for their actual loads. Buffering costs area and power. Recheck setup, hold, and slew after placement and routing. [OpenROAD Gate Resizer documentation](https://openroad.readthedocs.io/en/latest/main/src/rsz/README.html)

### 8. Shannon restructuring with a late select signal

Slide 2 implements $Z=AB+C$. Arrivals are $A=30$, $B=100$, and $C=40$ ps. The slide uses fixed delays of 25 ps for AND, 20 ps for OR, and 30 ps for MUX, with zero wire delay.

```mermaid
flowchart LR
    subgraph Original["AND followed by OR"]
        OA["A at 30 ps"] --> AND["AND output at 125 ps"]
        OB["B at 100 ps"] --> AND
        AND --> OR["OR output at 145 ps"]
        OC["C at 40 ps"] --> OR
    end
    subgraph Restructured["Precompute both cases for B"]
        NA["A at 30 ps"] --> N["OR output at 60 ps"]
        NC["C at 40 ps"] --> N
        NC -->|Input 0| M["MUX output at 130 ps"]
        N -->|Input 1| M
        NB["B at 100 ps"] -->|Select| M
    end
```

In the original cone, the AND output arrives at $\max(30,100)+25=125$ ps. The OR waits for the slower of 125 ps and 40 ps, so Z arrives at **145 ps**. Apply the [Shannon expansion](#2-shannon-expansion--turn-a-function-into-two-choices) around B. With $B=0$, $Z=C$. With $B=1$, $Z=A+C$. An OR computes $A+C$ at $\max(30,40)+20=60$ ps. Both mux data inputs are ready by 60 ps, and the late B goes straight to the mux select. Z arrives at $\max(40,60,100)+30=\mathbf{130}$ ps, an improvement of 15 ps in the slide's model. In a real library, the mux can have different data-to-output and select-to-output arcs. Evaluate each arc with its actual slew and load. The technique pays off when precomputing the two branches is cheaper in delay than sending the late signal through several gates.

### 9. Retiming across a combinational gate

**Retiming** moves register boundaries across combinational logic to redistribute the work done in a cycle. In slide 3, the original first stage has two paths into G with delays 500 and 400. G adds 50 before FF3. The second stage has delay 400 from FF3 to FF4.

```mermaid
flowchart LR
    subgraph Before["Before retiming"]
        A1["FF1"] --> X1["Logic 500"] --> G1["Gate G 50"]
        A2["FF2"] --> X2["Logic 400"] --> G1
        G1 --> A3["FF3"] --> X3["Logic 400"] --> A4["FF4"]
    end
    subgraph After["After retiming"]
        B1["FF1"] --> Y1["Logic 500"] --> B3A["FF3A"] --> G2["Gate G 50"]
        B2["FF2"] --> Y2["Logic 400"] --> B3B["FF3B"] --> G2
        G2 --> Y3["Logic 400"] --> B4["FF4"]
    end
```

Move the register on G's output backward across G. Both operands must be delayed by one cycle, so FF3 becomes two registers, FF3A and FF3B. Their outputs feed G in the second stage. The clock network is omitted from the drawing. The example assumes the participating registers share compatible clocking and update behavior.

| Version | First-stage maximum logic delay | Second-stage logic delay | Maximum |
| --- | ---: | ---: | ---: |
| Before | $\max(500,400)+50=550$ | 400 | **550** |
| After | $\max(500,400)=500$ | $50+400=450$ | **500** |

The logic-only period bound falls by 50 time units. Real minimum period also includes clock-to-Q, setup, and clock effects. Along each route from FF1 or FF2 to FF4, the sample still crosses an intermediate register and then FF4. In the original circuit the intermediate register stores $G(u,v)$. In the retimed circuit two registers store $u$ and $v$, then G combines that saved pair. FF4 can therefore receive the same value on the same cycle. For reset equivalence, the initial values of FF3A and FF3B must combine through G to give the old FF3 initial value. Clock enables and reset behavior must also preserve the correspondence. Use the [sequential equivalence method](#14-equivalence-checking--compare-two-versions-of-a-design) when the internal registers cannot be matched one-to-one. [Leiserson and Saxe, Retiming Synchronous Circuitry](https://www.cs.columbia.edu/~CS6861/handouts/leiserson-algorithmica-88.pdf)

### Recap and self-check

If a 10 ns primary clock uses `-waveform {0 4}` and a toggle flip-flop divides it by two, what are the primary clock's duty cycle and generated period? With $OD_{\max}=0.410$ ns and a 2 ns period, what is the OUT setup deadline?

**Answer.** The primary duty cycle is 40%, the generated period is 20 ns, and the setup deadline at OUT is 1.590 ns relative to source launch.

---

## 10 CMOS power analysis and optimization

### 1. Where CMOS power goes

Dynamic power matters whenever nodes switch, including clocks during idle periods. Static leakage matters whenever a domain is powered, including during active work. Total power is their sum.

```mermaid
flowchart TB
    V["VDD"] --> P["PMOS pull-up"] --> Z["Output Z"]
    Z --> N["NMOS pull-down"] --> G["Ground"]
    Z --> C["Load capacitor"] --> G
    A["Input"] -. controls .-> P
    A -. controls .-> N
```

The load includes output diffusion, wire capacitance, and receiver pin capacitance in the physical circuit. On a rise the supply delivers $V_{DD}Q=C_LV_{DD}^2$. Half is stored in the capacitor, and half is dissipated in the PMOS charging path. On a fall the NMOS discharge path dissipates the stored half. The ideal capacitor stores energy. The conducting paths dissipate it. A complete rise and fall therefore dissipates $C_LV_{DD}^2$.

$$P_{\mathrm{sw}}=\alpha C_LV_{DD}^2 f_{\mathrm{clk}}.$$

Here $\alpha$ counts **rises per clock period** on average. One full rise and fall per period gives $\alpha=1$. If an activity report counts both edges, halve that rate when rises and falls balance over the observation window. For 20 fF, 1 V, 500 MHz and $\alpha=0.2$, switching power is 2 µW.

Both transistors can conduct briefly during an input edge. Instantaneous short-circuit power is $V_{DD}i_{\mathrm{sc}}(t)$. The short-circuit energy of an event is $V_{DD}\int i_{\mathrm{sc}}(t)\,dt$, approximately $V_{DD}I_{\mathrm{sc}}\tau_{\mathrm{sc}}$ with an average overlap current. Add the energies of all relevant events when estimating a full cycle. Dynamic power includes switching and short-circuit power, with internal node switching also relevant in larger cells. Static power is approximately $V_{DD}I_{\mathrm{leak}}$ for one supply. Subthreshold conduction is often important, alongside gate and reverse-biased junction leakage. The dominant mechanism depends on process, voltage, temperature, and state.

### 2. Liberty power and signal activity

Power estimates combine internal cell energy with external net switching energy. Internal energy can include internal capacitances and short-circuit conduction. Its characterized value can also depend on the load, input slew and logic state. External energy depends on receiver pin capacitance and wire capacitance from estimates or extracted parasitics such as SPEF. Follow the library's accounting convention so output capacitance assigned to the cell model is counted only once.

A nonlinear power model (NLPM) can tabulate energy against slew and load. This is a **Liberty** fragment. The template belongs at library level and the group shown belongs on an output pin. The related input is A and the two tables distinguish output rise and fall. A conditional arc can also have a `when` expression.

```liberty
power_lut_template (energy_table) {
    variable_1 : input_transition_time;
    variable_2 : total_output_net_capacitance;
    index_1 ("0.02, 0.06");
    index_2 ("0.01, 0.03");
}
/* Inside the output pin group */
internal_power () {
    related_pin : "A";
    rise_power (energy_table) {
        values ("0.002, 0.003", "0.003, 0.004");
    }
    fall_power (energy_table) {
        values ("0.001, 0.002", "0.002, 0.003");
    }
}
```

With time, voltage, current and capacitance units of ns, V, mA and pF, the table energy unit is pJ. At the first table point, 100 million rises and falls **each** per second give $10^8(0.002+0.001)$ pJ/s, or 0.3 µW. Read units from the enclosing library. [Liberty User Guide](https://media.c3d2.de/mgoblin_media/media_entries/659/Liberty_User_Guides_and_Reference_Manual_Suite_Version_2017.06.pdf#page=337)

```mermaid
flowchart LR
    T["Representative testbench"] --> V["VCD: timestamped changes"]
    V --> S["SAIF: durations and transition counts"] --> P["Power estimate"]
    V -->|Direct annotation where supported| P
    A["Estimated input activity"] --> B["Vectorless logic propagation"] --> P
```

A **Value Change Dump (VCD)** records timestamped changes for selected signals. A **Switching Activity Interchange Format (SAIF)** file summarizes an observation interval with counts and time spent in states such as 0, 1, and unknown. A tool can convert a VCD to SAIF or annotate a supported format directly. Match the hierarchy and select a representative workload and time window. Zero-delay RTL simulation can miss glitches. Vectorless estimation propagates assumed activity through the topology. A default value such as 0.2 is an assumption, and the tool's rate and edge conventions matter.

For independent inputs with high probabilities 0.5 and 0.3, the AND high probability is 0.15 and the OR high probability is $1-(0.5)(0.7)=0.65$. Spatial independence can fail at reconvergent paths. A high probability does not specify temporal activity. Alternating 0 and 1 yields far more transitions than a long block of 0 followed by a long block of 1, although both can have the same high probability. If consecutive samples are independent, the rise probability is $(1-p)p$.

### 3. DVFS, power gating, and clock gating

Reduce voltage, frequency, activity, or load capacitance to reduce switching power. **DVFS** chooses a supported voltage and frequency that can meet the workload deadline. In the slide, a fixed-cycle task takes 10 ms at 1.2 GHz and 1.2 V. At 600 MHz and 0.6 V it takes 20 ms. Assuming unchanged capacitance and activity per cycle, switching power is one-eighth and task switching energy is one-quarter. The operating point must meet timing. Leakage, transition overhead, and regulator losses affect total energy.

```mermaid
flowchart LR
    V["Always-on rail"] --> S["PMOS header switch"] --> B["Gated logic and switched rail"]
    V --> R["State retention cell"]
    B <-->|Save and restore| R
    V --> I["Always-on isolation"]
    B --> I --> O["Powered receiver"]
```

The **switch cell** disconnects the gated domain. The **retention cell** saves selected state with an always-on supply. The **isolation cell** clamps outputs to a safe value while the domain cannot drive valid logic. Typically quiesce traffic, save state, assert isolation, and switch off. To wake, reconnect power, wait for the rail to settle, restore or reset, and release isolation once outputs are valid. Controls and exact sequencing depend on the power intent and cell library.

```mermaid
flowchart LR
    E["EN"] --> L["Low-transparent latch"]
    C["CLK"] --> L
    C --> A["AND"]
    L -->|Held enable| A --> F["Clock to register bank"]
```

**Clock gating** suppresses activity downstream of the gate when the registers need no update. A raw AND allows EN to create a late rising edge or truncate a pulse while CLK is high. A short pulse can fail minimum pulse-width checks. An unintended edge can also take away propagation time and violate setup. In a rising-edge integrated clock gate, the latch follows EN during CLK low, when the AND output is forced low. As CLK rises the latch closes. It holds the same enable throughout CLK high. Thus a late enable waits for the next low phase, and an enable that drops during CLK high cannot truncate the pulse. The enable still has to satisfy clock-gating setup and hold checks around latch closure.

| Event | Direct AND | Latch-gated clock |
| --- | --- | --- |
| CLK rises with EN low | Low | Low |
| EN rises while CLK is high | Spurious rise | Low |
| CLK falls with EN high | Falls | Low, latch accepts EN |
| CLK rises again | Rises | Rises |
| EN falls while CLK is high | Falls early | Stays high until CLK falls |

Save the ideal logic demonstration as `clock_gate_demo.v`. Run `iverilog -g2012 -o clock_gate_demo clock_gate_demo.v` and then `vvp clock_gate_demo`. Implement real gating with the characterized ASIC cell or the platform's dedicated clock resource.

```verilog
module clock_gate_demo;
    reg clk, en;
    reg held_en;
    wire raw_clk = clk & en;
    wire gated_clk = clk & held_en;
    always @* if (!clk) held_en = en;

    task check_pair(input expected_raw, input expected_gated);
        if ({raw_clk, gated_clk} !== {expected_raw, expected_gated})
            $fatal(1, "Unexpected clock outputs");
    endtask

    initial begin
        clk = 0;
        en = 0;
        #5 clk = 1; #1 check_pair(0, 0);
        #2 en = 1;  #1 check_pair(1, 0);
        #1 clk = 0; #1 check_pair(0, 0);
        #4 clk = 1; #1 check_pair(1, 1);
        #2 en = 0;  #1 check_pair(0, 1);
        #1 clk = 0; #1 check_pair(0, 0);
        $display("PASS: clock-gating trace");
        $finish;
    end
endmodule
```

---

## 11 Design for testability

### 1. Fabricated-die and structural testing

[Chapter 03](#4-how-automatic-test-equipment-ate-checks-a-die) introduces automatic test equipment (ATE). Functional tests apply stimulus to check specified behavior. Structural tests also drive and observe points, but select patterns to detect modeled faults in gates or wiring.

```mermaid
flowchart LR
    P["Test patterns"] --> D["Fabricated die on ATE"]
    D --> M{"Measured response matches?"}
    E["Expected response"] --> M
    M -->|Yes| A["Pass this test"]
    M -->|No| F["Fail and diagnose"]
```

For four four-input NAND gates feeding a fifth, exhaustive top-level testing uses $2^{16}=65{,}536$ combinations. Five isolated truth-table checks use $5\times 2^4=80$ gate trials. **That comparison assumes independent control of every gate input and observation of every gate output.** It also leaves interconnect and integration checks to be done. Working gates can be wired incorrectly. DFT improves internal access and lets tests detect faults through the assembled circuit.

### 2. Stuck-at faults and test vectors

A physical short to ground can be modeled as a signal stuck at 0. For an AND gate with B stuck at 0, A=B=1 gives a healthy output of 1 and a faulty output of 0. A test detects a fault only if the expected and faulty responses differ at an observed point.

```mermaid
flowchart LR
    G["Driver"] --> S["Stem fault site"]
    S --> B1["Branch site 1"] --> L1["Sink 1"]
    S --> B2["Branch site 2"] --> L2["Sink 2"]
    S --> B3["Branch site 3"] --> L3["Sink 3"]
```

A stem fault affects all branches, while a branch fault affects one sink. In the lecture convention, a fanout-free signal has one site and a net with $N>1$ sinks has $N+1$ sites. Inject a fault by forcing that site to a constant. Single stuck-at analysis considers one stuck-at-0 or stuck-at-1 fault at a time. This gives two faults per site before collapsing equivalent targets. The number of sites alone does not determine ATPG runtime.

| ABCD | Healthy Z | Faults detected on a four-input NAND |
| --- | ---: | --- |
| 1111 | 0 | A/0, B/0, C/0, D/0, Z/1 |
| 0111 | 1 | A/1, Z/0 |
| 1011 | 1 | B/1, Z/0 |
| 1101 | 1 | C/1, Z/0 |
| 1110 | 1 | D/1, Z/0 |

Only the all-ones vector exposes an input stuck at 0. Each input stuck at 1 needs a vector with exactly that input low and every other input high. Those obligations require five distinct vectors, which also cover both output faults. Fault coverage here is 10 detected out of 10 modeled faults. Other models and denominator conventions can give different coverage. [NPTEL Basic Concepts of DFT](https://www.youtube.com/watch?v=1OoJG8CeFns)

### 3. Controllability, observability, and scan

Controllability is the ability to set an internal signal to a desired value. Observability is the ability to see its value or fault effect at a sampled point. For X stuck low and $Y=X\land E$, first drive X to 1 in the good circuit to activate the fault. Then set side input E to 1 to propagate the difference. E=0 masks it. Automatic test pattern generation (ATPG) searches for assignments that meet both requirements.

```mermaid
flowchart LR
    A["Shift in desired register state"] --> B["Select functional capture"]
    B --> C["Capture logic response"]
    C --> D["Shift response out and compare"]
```

Sequential tests may need multiple cycles to reach an activating state and more cycles to observe its effect. A two-bit counter reset to zero, for example, needs three increments to reach state 3. Scan connects selected registers into shift chains through scan input muxes or scan cells. Shift in a state, capture the response in functional mode, then shift out the response. This makes many internal register outputs controllable and register inputs observable for structural ATPG. Redundant logic and inaccessible conditions can still leave faults undetectable.

### 4. Muxed-D scan cells and the three modes

A muxed-D scan cell adds a two-input multiplexer ahead of a D flip-flop. The original functional input drives mux input 0. The scan input **SI** drives mux input 1. **SE** (scan enable) selects the input, and the active clock edge captures the selected bit. Q is the stored value and can also act as the serial output **SO** in this cell. The scan input does not bypass the flip-flop.

```mermaid
flowchart LR
    D["Functional D"] -->|0| M["2:1 multiplexer"]
    SI["Serial input SI"] -->|1| M
    SE["Scan enable SE"] -->|Select| M
    M -->|Selected D| F["Rising-edge D flip-flop"]
    CK["CLK"] --> F
    F --> Q["Q: functional output and serial output"]
```

| Mode | TM | SE | What happens on the active edge |
| --- | ---: | ---: | --- |
| Normal | 0 | 0 | Capture functional D as part of ordinary operation. |
| Shift | 1 | 1 | Capture SI and advance one bit along the chain. |
| Capture | 1 | 0 | Capture functional D after the test state and primary inputs have been applied. |

**TM** is the chip-level test-mode control in the lecture convention. It may also select test clocks or configure supporting logic. **SE** directly selects the input of the muxed-D cell. Normal and capture therefore use the same D path, even though capture occurs with the chip in test mode. Control polarities and the handling of unused combinations depend on the actual chip.

### 5. Stitch a chain and follow a test pattern

For the three flops in the lecture, replace F1 through F3 with scan cells. Retain the functional D, Q fanout, and clock connections. Add the serial connections below and connect the same SE to all three cells in this example.

```mermaid
flowchart LR
    SI["Top-level SI"] --> F1["F1"]
    F1 -->|Q1 to SI2| F2["F2"]
    F2 -->|Q2 to SI3| F3["F3"]
    F3 -->|Q3| SO["Top-level SO"]
    SE["Shared SE"] -.-> F1
    SE -.-> F2
    SE -.-> F3
```

On each shift edge, the new state is $(SI,Q_1,Q_2)$ using the **previous** values of $Q_1$ and $Q_2$. In a chain of $N$ cells, $N$ such edges can load any target state and $N$ shift edges can unload a captured state. Each shift can do both at once.

**Worked trace.** To load $(Q_1,Q_2,Q_3)=(1,0,0)$, send the bits **0, 0, 1** in that order. The first bit travels farthest. Apply the test's primary inputs and let the combinational logic settle before capture. Assume the fault-free functional D values for this example are $(0,1,1)$. The response is illustrative and does not depend on reconstructing the slide's gates.

| Phase and edge | SE | SI | SO bit before the shift edge | State after edge |
| --- | ---: | ---: | --- | --- |
| Load 1 | 1 | 0 | Old response or unknown | $0XX$ |
| Load 2 | 1 | 0 | Old response or unknown | $00X$ |
| Load 3 | 1 | 1 | Old response or unknown | $100$ |
| Capture | 0 | — | — | $011$ |
| Unload 1 | 1 | 1 | 1 | $101$ |
| Unload 2 | 1 | 0 | 1 | $010$ |
| Unload 3 | 1 | 1 | 0 | $101$ |

Read SO using the table's convention: the bit leaving F3 is the bit present **before** that shift edge. The tester expects **1, 1, 0** in serial order. If the targeted fault instead changes captured F2 to 0, the captured state is $001$ and the tester sees **1, 0, 0**. The second shifted bit reveals the mismatch. While unloading, the tester supplies the next pattern at SI. The final state $101$ is ready for the next capture once the appropriate primary inputs and controls are set. This example uses one capture edge for a stuck-at test. Delay tests can require a separate launch and capture.

### 6. Scan design flow from preparation to ATPG

| Task | What the implementation team does |
| --- | --- |
| Design preparation | Make test clocks, reset controls, and scan enable usable in test modes. Ensure clock gating can pass the needed shift and capture edges. |
| Scan configuration | Choose chain count, scan cell types, clock-domain grouping, and exclusions. More parallel chains can reduce the longest shift length at the cost of more test access or compression logic. |
| Scan replacement | Replace eligible flip-flops with equivalent scan cells and preserve their normal-mode behavior. Check scan design rules. |
| Stitch and reorder | Connect SI to the first cell, link each cell to the next, and connect the last to SO. Initial stitching can occur during synthesis. Physical design can reorder and restitch cells to shorten scan routing. Respect clock-domain and edge constraints. |
| Generate and verify patterns | Generate ATPG patterns for the final chain order or remap them to it. Verify scan connectivity and shift and capture timing. Check the expected responses and fault coverage. |

Scan makes internal scan state accessible in a known number of shift cycles. With functional inputs alone, reaching a particular state may take many cycles or may be impossible from reset. Scan control does not guarantee that every modeled fault will be observable.


### 7. ATPG and the language of paths

Think of asking a kitten a question and hearing a purr. If the kitten purrs regardless of the answer, the response tells you nothing about which answer it meant. A test pattern is a question put to the chip. If a healthy chip and a chip with the target fault give the same observed response, that pattern cannot distinguish them. A different pattern may expose the fault.

**Automatic test pattern generation (ATPG)** searches for patterns that expose individual modeled faults. A useful test set covers as many detectable target faults as possible, and one pattern can detect several faults. With full scan, ATPG can treat scan Q pins as **pseudo-primary inputs** and scan D pins as **pseudo-primary outputs** for a combinational capture problem. Scan shift establishes the input state and reads out the captured response. The decision problem of whether a test exists for an arbitrary combinational circuit and target stuck-at fault is NP-complete. Practical algorithms can avoid much of the search by propagating constraints, choosing promising decisions, and backtracking when they conflict.

A **path** is an ordered sequence of connected pins from a starting point to an endpoint. An **on-path input** is the input pin by which the path enters a gate. The other input pins of that gate are **side inputs** for this path. In the first slide, path P1 goes from G3/Y through G4/X2, G4/Y, G5/X, G5/Y, G7/X1, and G7/Y to Z. Its on-path inputs are G4/X2, G5/X and G7/X1. Its side inputs are G4/X1, G7/X2 and G7/X3. G5 is an inverter and has no side input.

| Gate | Controlling input value | Non-controlling input value |
| --- | --- | --- |
| AND or NAND | 0 fixes the output regardless of other inputs | 1 lets the other inputs influence the output |
| OR or NOR | 1 fixes the output regardless of other inputs | 0 lets the other inputs influence the output |
| XOR or XNOR | Neither 0 nor 1 fixes the output alone | Either allows a difference through, with the output polarity depending on the other inputs |

### 8. Path sensitization worked example

```mermaid
flowchart LR
    A["A and B"] --> N["G1: NAND"] -->|Fault site G4/X1| F["G4: NAND"]
    C["C and D"] --> O["G2: OR"] --> I["G3: inverter"] -->|Side input X2| F
    F --> Z["Z"]
```

1. **Sensitize the fault.** For G4/X1 stuck at 1, make the healthy value 0. G1 is a NAND, so set A=B=1.
2. **Propagate the difference.** G4 is also a NAND. Its side input X2 needs the non-controlling value 1 so the difference on X1 affects Z.
3. **Justify the side-input value.** Work backward through G3 and G2. G3 must output 1, so the OR must output 0. This requires C=D=0.

The test vector in ABCD order is **1100**. The healthy G4 receives $(0,1)$ and outputs 1. The faulty G4 receives $(1,1)$ and outputs 0. Sensitization creates the difference, propagation carries it to an observation point, and justification finds circuit inputs that realize the internal values. These steps can interact, so an ATPG tool may revisit earlier choices.

### 9. Backtracking, reconvergence, and redundant faults

**Backtracking example.** In slide 3 the fault site is G3/Y stuck at 0. G3 is a NOR with inputs $\neg B$ and $C$, so its good output is $B\land\neg C$. Activation requires B=1 and C=0.

```mermaid
flowchart LR
    X["G3/Y: good 1, faulty 0"] --> Y["G5 AND to Y"]
    X --> Z["G6 OR to Z"]
    P["G2 NOR of A and B"] -->|Needs 1| Y
    Q["G4 OR of C and D"] -->|Needs 0| Z
```

- Try **Y** first. Its AND side input must be 1, so G2 needs A=0 and B=0. That contradicts the B=1 required for activation. Undo the attempt to use Y and retain the activation assignments.
- Try **Z** next. Its OR side input needs 0, so C=D=0. This is consistent. The test vector is **X100** in ABCD order, where X means A can be either value. Z is 1 in the good circuit and 0 in the faulty circuit.

B fans out through different gates and those branches reconverge at G5. Choices made on the two branches must agree on B. Reconvergence can also mask effects or make a side input depend on the fault. A single-path conflict rules out the chosen conditions. Other propagation paths or line justifications may still work.

**Redundant fault example.** In slide 4, B fans out to G2 and G3. The target is only the G3/X1 branch stuck at 1. The good signal at that site is B, so activation requires B=0. G3 is an AND, so set C=1 to expose the difference at its output. G4 is a NOR and its other input, from G2, must be 0. G2 is a NAND of $\neg A$ and B, so this requires A=0 and B=1. The two B requirements are incompatible. This is the only route from the faulty branch to Z. Equivalently, when B=0 the unchanged G2 output is 1 and masks any difference at the NOR. When B=1 the fault is inactive. Thus **no vector detects this fault**, and it is redundant under the stated model.

High backtracking effort can indicate a difficult case. Redundancy requires a proof that no detecting vector exists. An ATPG run that reaches its effort limit leaves the fault unresolved. One complete formulation ties the good and faulty circuits to the same inputs and asks whether any observed output differs. This is the same [miter principle used in equivalence checking](#15-combinational-equivalence--match-points-and-build-miters). SAT gives a detecting vector and UNSAT establishes undetectability for the modeled circuit and constraints.

---

## 12 CMOS fabrication and interconnect parasitics

The [manufacturing overview](#03-verification-manufacturing-and-silicon-test) introduces FEOL, MOL, and BEOL. This chapter follows the lecture's planar, twin-well CMOS example. Device fabrication creates the active transistors in the silicon, contacts and local connections provide access to their terminals, and successive metal layers wire them into circuits. The order of individual steps and the materials depend on the process.

### 1. Ion implantation and dopant activation

**Donors** such as phosphorus and arsenic supply electrons to silicon when ionized. **Acceptors** such as boron contribute holes by accepting electrons. Implantation places these dopants into selected regions of the wafer.

1. **Generate ions.** An arc-discharge source makes a plasma. Electrons in the discharge collide with the feed gas and produce ions containing the dopant.
2. **Select and accelerate the beam.** An electric field extracts the ions and changes their kinetic energy. An analyzing magnet bends the beam so that the selected mass-to-charge species passes through an aperture. The beam is brought to the required implant energy and scanned across the wafer.
3. **Implant through the mask openings.** The beam penetrates a thin screening layer of silicon dioxide and enters the exposed silicon. The screen oxide protects the surface and can help reduce channeling, where ions travel unusually far along crystal directions. Thick photoresist stops the beam over the masked region. In the donor-implant slide, the exposed side becomes the n-well after processing. For a given species and stack, implant energy controls the depth profile, while dose is the number of implanted ions per unit area.
4. **Anneal the wafer.** Ion collisions displace silicon atoms and can disrupt the crystal. Heating allows the lattice to recover and lets dopants occupy substitutional sites, where they can act as donors or acceptors. This **electrical activation** is why implant dose alone cannot tell you the resulting carrier concentration. Annealing can also spread the dopant profile by diffusion. The temperature and duration therefore balance lattice recovery and activation against the need to keep junctions and channel profiles shallow or abrupt.

[Chenming Hu, Device Fabrication Technology](https://people-ece.vse.gmu.edu/~qli/ECE584/BookChapters/Chenming-Hu_ch3.pdf)

### 2. Wells, shallow trench isolation, and threshold implants

| Feature | How it is formed | What it does |
|---|---|---|
| n-well | Mask the other areas and implant donors into the selected region of the p-type wafer. The active donor concentration must exceed the local acceptor concentration. | Provides the n-type body for PMOS. |
| p-well | Use a separate mask and implant acceptors into the selected region. In a p-type wafer, this locally increases and shapes the existing p-type doping. | Provides a controlled p-type body for NMOS. |
| Shallow trench isolation (STI) | Pattern and etch shallow trenches between active areas, line and fill them with oxide, and planarize the surface with CMP. | Interrupts near-surface conduction paths between devices and suppresses unintended channels under wiring. |
| Threshold-adjust implant | Use a shallow, selectively masked implant to tune the channel-region doping before gate formation in this planar flow. | Changes the gate voltage required to reach inversion by changing the near-surface charge the gate must control. |

Well implants can use multiple energies to shape the body doping with depth. A thermal step activates the dopants and establishes the final profile. STI defines the lateral boundary of the active silicon. It reduces surface interaction, while well junctions and body contacts help control coupling through the silicon beneath the trenches.

A threshold implant is a separate adjustment because well doping also serves body and junction requirements. For example, in a conventional NMOS, extra acceptor doping near the channel generally raises the positive threshold voltage. The desired threshold balances available drive current and off-state leakage. A process may offer distinct threshold options for different cells.

[TU Eindhoven, example CMOS well and STI flow](https://research.tue.nl/files/146943969/Toonen_J._afstudeerverslag.pdf)

### 3. Gate, source, drain, and local connections

1. **Form the gate dielectric.** Grow high-quality silicon dioxide on the cleaned silicon in the traditional planar flow. Gate dielectrics may also be deposited, depending on the process. To first order, the oxide capacitance per unit area is $\varepsilon_{\mathrm{ox}}/t_{\mathrm{ox}}$, where $\varepsilon_{\mathrm{ox}}$ is its permittivity and $t_{\mathrm{ox}}$ its thickness. Thickness variation changes gate control and transistor characteristics. Interface defects and excessively thin regions can also affect leakage and reliability.
2. **Deposit and pattern the gate.** Chemical vapor deposition (CVD) uses gaseous precursors that react or decompose at the wafer to deposit polysilicon. Doped polysilicon conducts, can be patterned with lithography and etching, and tolerates the thermal processing that follows in this flow. The patterned gate also masks the channel during implantation, aligning the source and drain to the gate. Other process flows use high-k dielectrics and metal gates.
3. **Form source and drain.** Mask the PMOS region during the donor implant for the NMOS $n^+$ source and drain in the p-well. Mask the NMOS region during the acceptor implant for the PMOS $p^+$ source and drain in the n-well. Anneal to repair damage and activate the implants. Actual flows may use spacers and separate extension implants to shape the junctions near the gate.
4. **Make contacts and local interconnect.** Contacts connect gate and source/drain terminals to the wiring system. Where the process provides a local interconnect layer, it can join nearby terminals within or between devices before routing reaches the main metal stack. These steps are often grouped under MOL.

[Chenming Hu, Device Fabrication Technology](https://people-ece.vse.gmu.edu/~qli/ECE584/BookChapters/Chenming-Hu_ch3.pdf)

### 4. Copper dual damascene and the metal stack

A **via** connects metal levels vertically through an interlayer dielectric (ILD). A **trench** defines a wire running horizontally within a metal level. In the via-first dual-damascene example shown in the lecture, both openings are patterned before one copper fill.

```mermaid
flowchart LR
    ILD["Deposit ILD over lower metal"] --> V["Pattern and etch via opening"]
    V --> T["Pattern and etch wire trench"]
    T --> B["Expose lower metal and deposit barrier and seed"]
    B --> F["Electroplate copper into both openings"]
    F --> P["CMP removes overburden and planarizes"]
    P --> C["Cap copper and repeat for the next level"]
```

The barrier limits copper diffusion into the dielectric. The seed provides a conductive surface for electroplating. Plating fills the stepped cavity and leaves extra copper above the dielectric. **Chemical mechanical polishing (CMP)** uses chemical action from a slurry together with mechanical abrasion from a pad. It removes the copper and barrier overburden on the field, leaving the wire and via embedded in the ILD and a flat surface for the next level.

The lecture's M1–M6 cross-section shows closely spaced lower metals for local routing and wider, thicker upper metals for long routes such as clock and power distribution. A process can have many more levels. SiO₂ or lower-permittivity dielectrics electrically separate the levels. Adjacent layers often have orthogonal preferred routing directions in the chip plane (X and Y). Changing direction may require a layer change and a via, so a route with many turns can accumulate via resistance. In the cross-section, traces running into the page appear as separate rectangles.

[TU Wien, dual-damascene process](https://www.iue.tuwien.ac.at/phd/orio/node10.html)

### 5. Wire resistance and skin effect

For a uniform rectangular wire of length $L$, width $W$, thickness $T$, and resistivity $\rho$, the uniform-current resistance is

$$
R=\rho\frac{L}{WT}=R_s\frac{L}{W}, \qquad R_s=\frac{\rho}{T}.
$$

Use consistent length units and express $\rho$ in $\Omega\cdot\mathrm{m}$ when the dimensions are in meters. $R_s$ is sheet resistance in $\Omega/\square$, and $L/W$ counts the equivalent squares along the wire. For example, a $100\,\mu\mathrm{m}$ wire that is $2\,\mu\mathrm{m}$ wide has 50 squares. At $20\,\mathrm{m}\Omega/\square$, its ideal wire resistance is $1\,\Omega$ before adding contact or via resistance. Use the layer-specific values or extraction models supplied with the process for actual design.

**Skin effect.** An alternating current creates a changing magnetic field. Electromagnetic induction opposes the change in current more strongly in the interior, so the alternating current density becomes higher near the conductor surface. For a sinusoid in the flat-surface, good-conductor approximation, current density amplitude decreases as $e^{-x/\delta}$ at depth $x$, with

$$
\delta=\sqrt{\frac{2\rho}{\omega\mu}}=\sqrt{\frac{\rho}{\pi f\mu}}.
$$

Here $f$ is frequency in Hz, $\omega=2\pi f$, $\mu$ is permeability in H/m, and $\delta$ is the depth in meters where the amplitude falls to $1/e$ of its surface value. Using room-temperature bulk copper with $\rho=1.7\times10^{-8}\,\Omega\cdot\mathrm{m}$ and $\mu\approx\mu_0$, the ideal skin depth is about $2.1\,\mu\mathrm{m}$ at 1 GHz and $0.66\,\mu\mathrm{m}$ at 10 GHz. Compare these scales with the wire cross-section. When skin depth is small relative to the cross-sectional dimensions, current crowding reduces the effective conducting area and increases AC resistance.

A clock is a voltage waveform guided by the interconnect and its return path. The skin effect describes the distribution of **current inside the metal**. The electromagnetic fields around the conductors also participate in carrying the signal. Fast edges contain frequency components well above the clock repetition rate, and those components have smaller skin depths. Frequency-dependent loss can attenuate the higher-frequency content and round the edges. This matters especially when analyzing fast edges on long, thick upper-metal routes.

[University of Virginia, skin depth and eddy currents](https://galileoandeinstein.phys.virginia.edu/Elec_Mag/2022_Lectures/EM_37_Quasi_Static_In_Conductors.html)

### 6. Overlap, lateral, and fringe capacitance

When the voltage on a wire changes, the electric field changes throughout the surrounding dielectric. Free charge redistributes on the metal surfaces, the dielectric polarizes, and energy is stored in the electric field. Nearby wires and reference conductors shape that field. The resulting capacitances depend on wire geometry, spacing, dielectric permittivity, and the surrounding conductor layout.

| Component | Geometry | Example in the lecture cross-section |
|---|---|---|
| Overlap capacitance | Facing surfaces on different layers overlap in plan view. For a nearly uniform field, $C_{\mathrm{over}}\approx\varepsilon A/d$, with overlap area $A$, layer separation $d$, and dielectric permittivity $\varepsilon$. | The top and bottom faces of wire 2 couple to conductors 3 and 1 respectively. |
| Lateral capacitance | Facing sidewalls of nearby parallel wires in the same layer. Smaller gaps, taller facing sidewalls, or a longer parallel run generally increase it. | Wire 2 couples sideways to wires 4 and 5. |
| Fringe capacitance | Curved field lines extend around edges and sidewalls. In the lecture's decomposition these couple wire 2 to conductors in other layers, including outside the directly overlapping region. | The corners and sides of wire 2 couple to conductors 1 and 3 along curved field paths. |

Overlap and fringe terms can contribute to the same pair of conductors. A coupling branch between wires $i$ and $j$ carries current $i_{ij}=C_{ij}\,d(V_i-V_j)/dt$. Same-direction transitions with matching waveforms produce little voltage change across the coupling capacitor. Opposite transitions produce a larger voltage change, and a switching neighbor can inject a transient into a quiet wire. This is why adjacent routing affects delay and crosstalk. See [interconnect models and SPEF](#9-timing-graph-delay-calculator-and-interconnect-models) for how these parasitics reach timing analysis.

[Havemann and Hutchby, High-performance interconnects](https://web.stanford.edu/class/ee311/NOTES/Interconnect_Havemann.pdf)

### 7. Base delay and dynamic delay

An **aggressor** is a switching net that affects a nearby **victim** through coupling capacitance. If the victim is already making an intended transition, coupling can change its arrival time. If it is supposed to hold a steady value, coupling can produce a glitch.

**Base delay** is the reference propagation delay. Here the aggressor is held steady, and delay is measured from the driver's input reference crossing to the receiver's input reference crossing. This includes the driver response, wire resistance, receiver and ground capacitance, and coupling capacitance to quiet neighbors. **Dynamic delay** is the propagation delay with the aggressor switching. The **crosstalk delay shift** is $\Delta t=t_{\mathrm{sw}}-t_{\mathrm{base}}$, using the same thresholds, victim input slew, and process corner. A positive shift means a later arrival. Tools may use different baseline capacitance conventions.

The coupling current leaving victim A toward aggressor B is $C_c(\dot V_A-\dot V_B)$. Equating it to $C_{\mathrm{eq}}\dot V_A$ gives $C_{\mathrm{eq}}=C_c(1-\dot V_B/\dot V_A)$ while the victim is switching.

| B while A rises | Coupling load | Effect |
|---|---:|---|
| Steady | $C_c$ | A's driver supplies the charge needed to change the voltage across the capacitor. |
| Rising with the same local slope | $0$ | Both plates rise together, so little charge needs to move through the coupling branch. A speeds up. |
| Falling with equal and opposite slope | $2C_c$ | The voltage across the capacitor changes twice as fast. A slows down. |

The same relative directions apply to a falling victim. These load factors describe matched, overlapping edges. Actual shifts depend on relative slew and arrival time at the coupled segment. An aggressor edge arriving after the relevant victim crossing cannot shift that crossing, though it can disturb the waveform afterward. Crosstalk analysis considers overlapping timing windows and feasible switching combinations, including multiple coupling currents.

**Worked delay estimate.** Use a lumped victim driver resistance of $1\,\mathrm{k}\Omega$, victim capacitance to ground and receiver inputs of $30\,\mathrm{fF}$, and coupling capacitance of $10\,\mathrm{fF}$. For an ideal driver step and a 50% threshold, $t_{50}=\ln(2)RC_{\mathrm{eff}}$, assuming the effective loading holds through the crossing.

| Aggressor case | Total effective capacitance | $t_{50}$ | Shift from base |
|---|---:|---:|---:|
| Quiet | 40 fF | 27.7 ps | 0 ps |
| Matched, same direction | 30 fF | 20.8 ps | −6.9 ps |
| Matched, opposite direction | 50 fF | 34.7 ps | +6.9 ps |

An additional 6.9 ps of data delay can consume 6.9 ps of setup slack. A 6.9 ps speedup on a minimum-delay data path can consume 6.9 ps of hold slack. On a clock path the impact depends on whether the affected edge launches or captures data. See [arrival time, required time, and slack](#10-arrival-time-required-time-and-slack-on-a-graph).

[NPTEL, Basic Concepts for Physical Design II](https://www.youtube.com/watch?v=uIZ7hVuZGHA)

### 8. How crosstalk creates a glitch

1. **Both nets start high.** A is the victim, and its driver holds it at $V_{DD}$. B is the aggressor and also starts at $V_{DD}$. The initial voltage $V_A-V_B$ across $C_c$ is zero.
2. **B falls quickly.** The A plate of $C_c$ needs positive charge as the voltage difference increases. A's driver has finite output resistance and cannot supply all that charge during a fast edge. Some comes from the victim's capacitance to ground, so A temporarily dips below $V_{DD}$.
3. **A recovers.** After B settles at zero, A's driver restores A to $V_{DD}$. The final voltage across $C_c$ is $+V_{DD}$. If both nets instead start at zero and B rises, A bumps upward and its driver sinks current to restore zero.

Let $v_A$ be the deviation from A's held level, $v_B$ the change on B, $R_A$ the victim driver's effective resistance to its held rail, and $C_g$ the victim's ground and receiver capacitance. Treat B as a prescribed waveform. Kirchhoff's current law gives

$$
(C_g+C_c)\frac{dv_A}{dt}+\frac{v_A}{R_A}=C_c\frac{dv_B}{dt},\qquad
\tau=R_A(C_g+C_c).
$$

For an instantaneous aggressor step, integration across the edge gives $\Delta v_A=C_c\Delta v_B/(C_g+C_c)$. For a linear ramp of duration $t_r$ and total change $\Delta V_B$, the peak occurs at the end of the ramp. Once B settles, the disturbance decays exponentially with time constant $\tau$.

$$
|v_{A,\mathrm{pk}}|=\frac{C_c}{C_g+C_c}|\Delta V_B|
\frac{1-e^{-t_r/\tau}}{t_r/\tau}.
$$

| Factor, with the other model inputs fixed | Effect |
|---|---|
| Faster aggressor edge | Less time for the victim driver to counter the coupled current, so the peak approaches the instantaneous-step limit. |
| Larger $C_c$ | More of the aggressor transition couples onto A. Long parallel runs and tight spacing can increase $C_c$. |
| Larger $C_g$ | More charge is needed to move the victim voltage, so the peak decreases. The recovery time constant increases. |
| Stronger victim driver | Lower $R_A$ reduces the peak for a finite edge and hastens recovery. The initial jump for an ideal instantaneous step depends only on the capacitance ratio and step size. |

**Worked noise estimate.** Reuse the delay example's $R_A$, $C_g$, and $C_c$, so $\tau=40\,\mathrm{ps}$, and let B fall from 1 V to zero. The ideal step gives a 250 mV dip, taking A to 0.750 V. A 20 ps fall gives a 197 mV dip to 0.803 V. A 100 ps fall gives a 92 mV dip to 0.908 V. These are estimates from a linear, lumped circuit. Routed wire resistance and nonlinear gates affect actual waveforms.

### 9. When glitches cause functional failures

| Where the pulse arrives | How a failure occurs |
|---|---|
| Combinational gate input | The amplitude and width are sufficient to disturb the output and the other inputs allow propagation. For example, a low pulse can propagate through an AND gate when the other input is high. Short pulses can be attenuated through subsequent gates. |
| Flip-flop data input | The pulse can be captured as an incorrect value if it overlaps the sampling aperture. A disturbance near the edge can also violate setup or hold and lead to metastability. |
| Clock input | A pulse with sufficient amplitude and width can be recognized as an extra active edge and trigger an unintended capture. |
| Reset or control input | An accepted asynchronous reset pulse can change state between clock edges. Reset release near an edge can violate recovery or removal. A synchronous enable glitch can matter during sampling, and a glitch passed by clock gating can produce a malformed clock pulse. |

**Worked capture example.** Assume a pulse reaches D and pulls a normally high signal down to 0.40 V for 30 ps. In a simplified receiver with a 0.50 V threshold, that pulse can be captured as a 0 if it spans the sampling aperture and the cell responds to its width. Move the same pulse early enough for D to recover and meet setup and hold, and the register captures the intended 1. Check amplitude, width, propagation, and timing at the destination. A switching victim can also fail timing through a delayed or accelerated edge without a separate glitch.

### 10. Plasma charging and antenna rules

In the slide, the finished path joins driver diffusion to a polysilicon gate through M1 and M2. Before M2 is formed, a long M1 segment already touches the gate but is electrically separate from the driver diffusion. Plasma processing can charge that isolated conductor. The resulting voltage across the thin gate oxide can degrade it or cause breakdown.

The simplified antenna ratio is $A_{\mathrm{conductor}}/A_{\mathrm{gate}}$. For example, $20\,\mu\mathrm{m}^2$ of collecting area and $0.05\,\mu\mathrm{m}^2$ of gate area give a ratio of 400. The applicable process limit determines whether it passes. Rules can count metal surface, sidewall or cut area, cumulative contributions, and available diffusion protection. Connectivity at each fabrication step matters.

A **layer jumper** near the gate keeps the connected lower-layer segment short and moves the long segment onto a later layer. A jumper near the driver can leave too much early metal attached to the gate, as in the slide. An **antenna diode** provides a process-approved discharge path through a junction and adds capacitance to the net.

[OpenROAD antenna checker](https://openroad-test.readthedocs.io/en/latest/main/src/ant/README.html)

### 11. Technology LEF and cell library LEF

The [library views](#1-library-views-and-cell-characterization) introduced LEF for physical implementation. The router reads process-wide properties from the technology LEF and cell-specific geometry from the cell library LEF.

| File | Information used in physical design |
|---|---|
| Technology LEF | Routing and cut layers, via definitions, preferred routing directions, width and spacing rules, placement sites, layer electrical parameters, and antenna limits. |
| Cell library LEF | Cell boundary and dimensions, site information, pin names and access shapes by layer, and obstructions. A pin can also carry gate or diffusion area data used in antenna checks. |

In LEF, **RESISTANCE RPERSQ** specifies sheet resistance in $\Omega/\square$. **CAPACITANCE CPERSQDIST** is an area coefficient in pF/$\mu\mathrm{m}^2$. Multiply it by wire footprint area to estimate the area contribution. **EDGECAPACITANCE** is a peripheral coefficient in pF/$\mu\mathrm{m}$ and can contribute a term proportional to perimeter. Detailed post-route extraction uses actual routing and process models to compute ground and net-to-net coupling capacitances.

[LEF/DEF 5.8 Language Reference](https://coriolis.lip6.fr/doc/lefdef/lefdefref/LEFSyntax.html) · [OpenRCX parasitics extraction](https://openroad.readthedocs.io/en/latest/main/openroad/rcx/README.html)

### Recap and self-check

Trace the steps from a masked implant to an electrically active well. Explain why STI and channel threshold implants solve different problems. Sketch the via and trench immediately before copper fill and identify what CMP removes. For a clock route, explain why edge rate matters when estimating skin-effect loss. Identify the overlap, lateral, and fringe field paths from wire 2 and predict which neighboring transition gives the largest change across a coupling capacitor.

Compare the quiet, same-direction, and opposite-direction cases for a switching victim. For a quiet victim, explain why a faster neighboring edge produces a larger pulse and what must happen for that pulse to be captured. Identify which LEF view carries routing-layer antenna limits and which can provide the cell pin gate area.

---

## Documentation Update Log

- **2026-12-06** — Converted the four DOCX chapters to Markdown, preserved the original figures, and added the testbench chapter with a self-checking counter and a coverage comparison.
- **2026-12-06** — Expanded Chapter 04 with process and update events, the timing wheel, stratified queue traces, and three race examples. Added the three lecture figures.
- **2026-12-06** — Added Chapter 06 on RTL parsing, elaboration, hardware inference, and resource sharing, with nine lecture figures and a link from the synthesis overview.
- **2026-12-06** — Added resource unsharing and compiler optimizations to Chapter 06 and created Chapter 07 on formal verification and decision diagrams, with six lecture slides and a redrawn ROBDD.
- **2026-12-06** — Extended Chapter 07 with SAT and UNSAT examples, CNF gate encoding, and k-SAT. Added the lecture slide and a self-check.
- **2026-12-06** — Expanded Chapter 07 with DPLL, temporal properties, symbolic image and pre-image, forward and backward reachability, and a SAT-based bounded check of the same FSM.
- **2026-12-06** — Added sequential and combinational equivalence checking, register and port matching, a worked miter and failure diagnosis, and six lecture slides.
- **2026-12-06** — Added Chapter 08 on technology libraries, characterization, Liberty and LEF, timing arcs, slew and delay, lookup tables, and setup and hold. Included six lecture slides and worked timing examples.
- **2026-12-06** — Added synthesis and FSM flowcharts beside their existing explanations and extended the Liberty example to show the delay impact of adding a load.
- **2026-12-07** — Replaced 35 external figure embeds with in-document diagrams, added a tested mux and flip-flop example, a ripple-carry trace, and study references, and updated both Markdown copies.
- **2026-12-07** — Replaced the text-art figures throughout both course-note copies with Mermaid circuit blocks, flowcharts, decision trees, and labeled timing diagrams.
- **2026-12-07** — Added STA versus functional simulation, a two-register pipeline trace, and Mermaid diagrams and worked examples for clock skew, double clocking, setup, and hold.
- **2026-12-08** — Expanded STA with setup path accounting, SDC and timing graphs, delay and interconnect models, worked arrival and required-time calculations, slew propagation, and MMMC and OCV.
- **2026-12-08** — Added Chapter 09 on Tcl and SDC, primary and generated clocks, clock margins, I/O timing, multicycle constraints, mapping and timing-driven optimization.
- **2026-12-08** — Added timing optimization examples for fanout buffering, Shannon restructuring with a late mux select, and retiming across a gate.
- **2026-12-08** — Added power analysis and DFT chapters, a simulated clock-gating trace, and an exhaustively checked NAND fault table.
- **2026-12-08** — Extended DFT with muxed-D scan cells, TM and SE modes, a worked shift and capture trace, and the scan implementation flow.
- **2026-12-08** — Added ATPG path terminology, controlling values, and worked examples of sensitization, backtracking, and a redundant stuck-at fault.
- **2026-12-11** — Added Chapter 12 on CMOS fabrication, copper dual damascene, and interconnect resistance, skin effect, and capacitance in both course-note copies.
- **2026-12-11** — Extended Chapter 12 with crosstalk delay and glitch examples, functional noise failures, antenna rules, and the technology and cell library LEF views.
