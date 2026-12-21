# RISC-V RTL Design and Verification

An organized copy of the supplied RTL/DV coursework project and report. The report describes a biRISC-V-based RV32 dual-issue core and verification examples covering issue behavior, dependencies, control flow, and an instruction-level dependency DAG.

## Layout

- `vivado/pro/` — Vivado project (`pro.xpr`), HDL and testbench sources (`pro.srcs/`), simulation memory inputs and related project files.
- `docs/report/main.pdf` — supplied 18-page design and verification report.
- `analysis/instruction-dag/instruction_dag.dot` — full exported instruction DAG.
- `analysis/instruction-dag/dag_chunks/` — supplied chunked DOT and SVG views of the DAG.
- `analysis/instruction-dag/split_dag.py` — supplied script for splitting and rendering a DAG.

## Open the RTL project

1. Open `vivado/pro/pro.xpr` in Xilinx Vivado.
2. The project specifies device `xc7z010clg400-1`.
3. Review the Sources and Simulation Sources panes and select the intended simulation top before launching **Run Simulation**. The project contains multiple testbenches; the XPR records `tb_top` as its simulation top.
4. Vivado may recreate its cache and generated simulation/run files when the project is opened or run.

The project sources and relative Vivado folder structure are preserved. The `.cache` and other transient generated state were not copied. The project has not been re-run as part of this organization, so simulation results in the report are not independently revalidated here.

## Instruction DAG

The full graph and existing chunk visualizations are retained under `analysis/instruction-dag/`. To regenerate chunks, run the supplied Python script from that directory with Python and Graphviz's `sfdp` available on `PATH`. The script expects `instruction_dag.dot` in its current working directory and writes its outputs to `dag_chunks/`.

## Source and report

The report is preserved as supplied. Its architecture descriptions, verification claims, and performance statements are documentation of the submitted project and have not been independently audited or reproduced. The RTL sources and imported project files are likewise kept unchanged.

## Attribution

The biRISC-V sources carry Ultra-Embedded copyright notices. See [Apache License 2.0](Apache-2.0.txt) for those files.
