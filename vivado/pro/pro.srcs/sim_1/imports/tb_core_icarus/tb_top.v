`timescale 1ns/1ps

module tb_top;
    // ---------------------------------------------------------------
    // 1. Clock & Reset
    // ---------------------------------------------------------------
    reg clk = 0;
    reg rst = 1;
    always #5 clk = ~clk; // 100 MHz clock

    // ---------------------------------------------------------------
    // 2. Core-to-Memory Interface Wires
    // ---------------------------------------------------------------
    wire mem_i_rd_w;
    wire mem_i_flush_w;
    wire mem_i_invalidate_w;
    wire [31:0] mem_i_pc_w;
    wire [31:0] mem_d_addr_w;
    wire [31:0] mem_d_data_wr_w;
    wire mem_d_rd_w;
    wire [ 3:0] mem_d_wr_w;
    wire mem_d_cacheable_w;
    wire [10:0] mem_d_req_tag_w;
    wire mem_d_invalidate_w;
    wire mem_d_writeback_w;
    wire mem_d_flush_w;
    wire mem_i_accept_w;
    wire mem_i_valid_w;
    wire mem_i_error_w;
    wire [63:0] mem_i_inst_w;
    wire [31:0] mem_d_data_rd_w;
    wire mem_d_accept_w;
    wire mem_d_ack_w;
    wire mem_d_error_w;
    wire [10:0] mem_d_resp_tag_w;

    // ---------------------------------------------------------------
    // 3. DUT: biRISC-V Core (MMU disabled)
    // ---------------------------------------------------------------
    riscv_core #(
        .SUPPORT_MMU(0),
        .SUPPORT_BRANCH_PREDICTION(1),
        .SUPPORT_MULDIV(1),
        .SUPPORT_SUPER(0),
        .SUPPORT_DUAL_ISSUE(1),
        .SUPPORT_LOAD_BYPASS(1),
        .SUPPORT_MUL_BYPASS(1),
        .SUPPORT_REGFILE_XILINX(1),
        .EXTRA_DECODE_STAGE(0),
        .MEM_CACHE_ADDR_MIN(32'h80000000),
        .MEM_CACHE_ADDR_MAX(32'h8fffffff),
        .NUM_BTB_ENTRIES(32),
        .NUM_BHT_ENTRIES(512),
        .RAS_ENABLE(1),
        .GSHARE_ENABLE(0),
        .BHT_ENABLE(1),
        .NUM_RAS_ENTRIES(8)
    ) u_dut (
        .clk_i (clk),
        .rst_i (rst),
        .mem_d_data_rd_i (mem_d_data_rd_w),
        .mem_d_accept_i (mem_d_accept_w),
        .mem_d_ack_i (mem_d_ack_w),
        .mem_d_error_i (mem_d_error_w),
        .mem_d_resp_tag_i (mem_d_resp_tag_w),
        .mem_i_accept_i (mem_i_accept_w),
        .mem_i_valid_i (mem_i_valid_w),
        .mem_i_error_i (mem_i_error_w),
        .mem_i_inst_i (mem_i_inst_w),
        .intr_i (1'b0),
        .reset_vector_i (32'h80000000),
        .cpu_id_i (32'h0),
        .mem_d_addr_o (mem_d_addr_w),
        .mem_d_data_wr_o (mem_d_data_wr_w),
        .mem_d_rd_o (mem_d_rd_w),
        .mem_d_wr_o (mem_d_wr_w),
        .mem_d_cacheable_o (mem_d_cacheable_w),
        .mem_d_req_tag_o (mem_d_req_tag_w),
        .mem_d_invalidate_o (mem_d_invalidate_w),
        .mem_d_writeback_o (mem_d_writeback_w),
        .mem_d_flush_o (mem_d_flush_w),
        .mem_i_rd_o (mem_i_rd_w),
        .mem_i_flush_o (mem_i_flush_w),
        .mem_i_invalidate_o (mem_i_invalidate_w),
        .mem_i_pc_o (mem_i_pc_w)
    );

    // ---------------------------------------------------------------
    // 4. TCM Memory
    // ---------------------------------------------------------------
    tcm_mem u_mem (
        .clk_i (clk),
        .rst_i (rst),
        .mem_i_rd_i (mem_i_rd_w),
        .mem_i_flush_i (mem_i_flush_w),
        .mem_i_invalidate_i (mem_i_invalidate_w),
        .mem_i_pc_i (mem_i_pc_w),
        .mem_d_addr_i (mem_d_addr_w),
        .mem_d_data_wr_i (mem_d_data_wr_w),
        .mem_d_rd_i (mem_d_rd_w),
        .mem_d_wr_i (mem_d_wr_w),
        .mem_d_cacheable_i (mem_d_cacheable_w),
        .mem_d_req_tag_i (mem_d_req_tag_w),
        .mem_d_invalidate_i (mem_d_invalidate_w),
        .mem_d_writeback_i (mem_d_writeback_w),
        .mem_d_flush_i (mem_d_flush_w),
        .mem_i_accept_o (mem_i_accept_w),
        .mem_i_valid_o (mem_i_valid_w),
        .mem_i_error_o (mem_i_error_w),
        .mem_i_inst_o (mem_i_inst_w),
        .mem_d_data_rd_o (mem_d_data_rd_w),
        .mem_d_accept_o (mem_d_accept_w),
        .mem_d_ack_o (mem_d_ack_w),
        .mem_d_error_o (mem_d_error_w),
        .mem_d_resp_tag_o (mem_d_resp_tag_w)
    );

    // ---------------------------------------------------------------
    // 5. MARK ALL REQUESTED SIGNALS FOR VIVADO DEBUG
    // ---------------------------------------------------------------
    (* mark_debug = "true" *) wire fetch0_valid_o = u_dut.u_frontend.fetch0_valid_o;
    (* mark_debug = "true" *) wire [31:0] fetch0_instr_o = u_dut.u_frontend.fetch0_instr_o;
    (* mark_debug = "true" *) wire [31:0] fetch0_pc_o = u_dut.u_frontend.fetch0_pc_o;
    (* mark_debug = "true" *) wire fetch1_valid_o = u_dut.u_frontend.fetch1_valid_o;
    (* mark_debug = "true" *) wire [31:0] fetch1_instr_o = u_dut.u_frontend.fetch1_instr_o;
    (* mark_debug = "true" *) wire [31:0] fetch1_pc_o = u_dut.u_frontend.fetch1_pc_o;
    (* mark_debug = "true" *) wire fetch0_instr_exec_o = u_dut.u_frontend.fetch0_instr_exec_o;
    (* mark_debug = "true" *) wire fetch0_instr_lsu_o = u_dut.u_frontend.fetch0_instr_lsu_o;
    (* mark_debug = "true" *) wire fetch0_instr_branch_o= u_dut.u_frontend.fetch0_instr_branch_o;
    (* mark_debug = "true" *) wire fetch0_instr_mul_o = u_dut.u_frontend.fetch0_instr_mul_o;
    (* mark_debug = "true" *) wire fetch1_instr_exec_o = u_dut.u_frontend.fetch1_instr_exec_o;
    (* mark_debug = "true" *) wire fetch1_instr_lsu_o = u_dut.u_frontend.fetch1_instr_lsu_o;
    (* mark_debug = "true" *) wire [31:0] opcode0_opcode_o = u_dut.u_issue.opcode0_opcode_o;
    (* mark_debug = "true" *) wire [31:0] opcode0_ra_operand_o = u_dut.u_issue.opcode0_ra_operand_o;
    (* mark_debug = "true" *) wire [31:0] opcode0_rb_operand_o = u_dut.u_issue.opcode0_rb_operand_o;
    (* mark_debug = "true" *) wire [31:0] opcode1_opcode_o = u_dut.u_issue.opcode1_opcode_o;
    (* mark_debug = "true" *) wire [31:0] opcode1_ra_operand_o = u_dut.u_issue.opcode1_ra_operand_o;
    (* mark_debug = "true" *) wire [31:0] opcode1_rb_operand_o = u_dut.u_issue.opcode1_rb_operand_o;
    (* mark_debug = "true" *) wire [31:0] pipe0_operand_ra_e1_w = u_dut.u_issue.pipe0_operand_ra_e1_w;
    (* mark_debug = "true" *) wire [31:0] pipe0_operand_rb_e1_w = u_dut.u_issue.pipe0_operand_rb_e1_w;
    (* mark_debug = "true" *) wire [31:0] pipe0_alu_result_e1 = u_dut.u_issue.u_pipe0_ctrl.alu_result_e1_i;
    (* mark_debug = "true" *) wire [31:0] pipe1_operand_ra_e1_w = u_dut.u_issue.pipe1_operand_ra_e1_w;
    (* mark_debug = "true" *) wire [31:0] pipe1_operand_rb_e1_w = u_dut.u_issue.pipe1_operand_rb_e1_w;
    (* mark_debug = "true" *) wire [31:0] pipe1_alu_result_e1 = u_dut.u_issue.u_pipe1_ctrl.alu_result_e1_i;
    (* mark_debug = "true" *) wire [31:0] pipe0_result_e2_w = u_dut.u_issue.pipe0_result_e2_w;
    (* mark_debug = "true" *) wire [31:0] pipe1_result_e2_w = u_dut.u_issue.pipe1_result_e2_w;
    (* mark_debug = "true" *) wire pipe0_valid_wb_w = u_dut.u_issue.pipe0_valid_wb_w;
    (* mark_debug = "true" *) wire [4:0] pipe0_rd_wb_w = u_dut.u_issue.pipe0_rd_wb_w;
    (* mark_debug = "true" *) wire [31:0] pipe0_result_wb_w = u_dut.u_issue.pipe0_result_wb_w;
    (* mark_debug = "true" *) wire pipe1_valid_wb_w = u_dut.u_issue.pipe1_valid_wb_w;
    (* mark_debug = "true" *) wire [4:0] pipe1_rd_wb_w = u_dut.u_issue.pipe1_rd_wb_w;
    (* mark_debug = "true" *) wire [31:0] pipe1_result_wb_w = u_dut.u_issue.pipe1_result_wb_w;

    // ---------------------------------------------------------------
    // 6. Program Load + Reset + Timeout
    // ---------------------------------------------------------------
    initial begin
        $display("\n=== biRISC-V Simulation Start ===");
        $display("Time: %0t ns", $time);
        // Zero memory
        for (integer i = 0; i < 16384; i = i + 1)
            u_mem.u_ram.ram[i] = 64'h0;
        $readmemh("instr.hex", u_mem.u_ram.ram);
        $display("Program loaded. First word: %h", u_mem.u_ram.ram[0][31:0]);
        clk = 0;
        rst = 1;
        repeat (5) @(posedge clk);
        rst = 0;
        $display("Reset deasserted. CPU starts fetching from 0x80000000\n");
        #87500; // Run until the specified time
        $display("\n*** SIMULATION REACHED SPECIFIED TIME ***");
        $display("Final PC = 0x%h", mem_i_pc_w);
        $display("Instructions tracked: %0d", inst_counter);
       
        // Call export and statistics *before* finishing
        print_statistics();
        export_dag_to_dot();
        $display("DAG exported due to reaching specified time.");
        $finish;
    end

    // ---------------------------------------------------------------
    // 7. Performance Counters & Execution Monitor
    // ---------------------------------------------------------------
    reg [31:0] instruction_count = 0;
    reg [31:0] dual_issue_count = 0;
    reg [31:0] single_issue_count = 0;
    reg [31:0] branch_count = 0;
    reg [31:0] branch_mispredict_count = 0;
    reg [31:0] load_bypass_count = 0;
    reg [31:0] mul_bypass_count = 0;
    reg [31:0] stall_cycle_count = 0;
    reg [31:0] total_cycles = 0;
    wire dual_issue_w = u_dut.u_issue.dual_issue_w;
    wire single_issue_w = u_dut.u_issue.single_issue_w;
    wire branch_request = u_dut.u_issue.branch_info_request_o;
    wire branch_taken = u_dut.u_issue.branch_info_is_taken_o;
    wire branch_not_taken = u_dut.u_issue.branch_info_is_not_taken_o;
    wire load_bypass_e2 = u_dut.u_issue.u_pipe0_ctrl.valid_e2_w && u_dut.u_issue.u_pipe0_ctrl.ctrl_e2_q[`PCINFO_LOAD];
    wire mul_bypass_e2 = u_dut.u_issue.u_pipe0_ctrl.valid_e2_w && u_dut.u_issue.u_pipe0_ctrl.ctrl_e2_q[`PCINFO_MUL];
    wire pipeline_stall = u_dut.u_issue.stall_w;

    always @(posedge clk) begin
        if (rst) begin
            instruction_count <= 0;
            dual_issue_count <= 0;
            single_issue_count <= 0;
            branch_count <= 0;
            branch_mispredict_count <= 0;
            load_bypass_count <= 0;
            mul_bypass_count <= 0;
            stall_cycle_count <= 0;
            total_cycles <= 0;
        end else begin
            total_cycles <= total_cycles + 1;
            if (dual_issue_w) begin
                instruction_count <= instruction_count + 2;
                dual_issue_count <= dual_issue_count + 1;
            end else if (single_issue_w) begin
                instruction_count <= instruction_count + 1;
                single_issue_count <= single_issue_count + 1;
            end
            if (branch_request) begin
                branch_count <= branch_count + 1;
                if (branch_taken || branch_not_taken) begin
                    branch_mispredict_count <= branch_mispredict_count + 1;
                end
            end
            if (load_bypass_e2) load_bypass_count <= load_bypass_count + 1;
            if (mul_bypass_e2) mul_bypass_count <= mul_bypass_count + 1;
            if (pipeline_stall) stall_cycle_count <= stall_cycle_count + 1;
            if (mem_i_valid_w && mem_i_pc_w == 32'h80001DEC) begin
                $display("\n*** TEST PASSED ***");
                print_statistics();
                $finish;
            end
            if (mem_i_valid_w && (mem_i_pc_w == 32'h0 || mem_i_pc_w == 32'hFFFFFFFF)) begin
                $display("\n*** ERROR: Invalid PC = 0x%h ***", mem_i_pc_w);
                $finish;
            end
        end
    end

    // ---------------------------------------------------------------
    // 8. Statistics Task
    // ---------------------------------------------------------------
    task print_statistics;
        real ipc, dual_rate, mis_rate;
        begin
            $display("\n=== Performance Statistics ===");
            $display("Total Cycles : %0d", total_cycles);
            $display("Instructions Executed : %0d", instruction_count);
            $display("Dual-Issue Cycles : %0d", dual_issue_count);
            $display("Single-Issue Cycles : %0d", single_issue_count);
            $display("Branch Count : %0d", branch_count);
            $display("Branch Mispredicts : %0d", branch_mispredict_count);
            $display("Load Bypasses : %0d", load_bypass_count);
            $display("Mul Bypasses : %0d", mul_bypass_count);
            $display("Stall Cycles : %0d", stall_cycle_count);
            ipc = total_cycles > 0 ? $itor(instruction_count) / $itor(total_cycles) : 0;
            dual_rate = instruction_count > 0 ? ($itor(dual_issue_count) * 2.0) / $itor(instruction_count) * 100.0 : 0;
            mis_rate = branch_count > 0 ? $itor(branch_mispredict_count) / $itor(branch_count) * 100.0 : 0;
            $display("IPC : %0.3f", ipc);
            $display("Dual-Issue Rate : %0.2f%%", dual_rate);
            $display("Branch Mispredict Rate: %0.2f%%", mis_rate);
            $display("================================\n");
        end
    endtask

// ---------------------------------------------------------------
// 9. DAG DEPENDENCY TRACKING – PURE VERILOG VERSION
// ---------------------------------------------------------------
`define MAX_INSTRUCTIONS 1024  // Max number of instructions to track

// Fixed-size arrays to simulate dynamic queue
integer dag_id[0:`MAX_INSTRUCTIONS-1];
reg [31:0] dag_pc[0:`MAX_INSTRUCTIONS-1];
reg [31:0] dag_opcode[0:`MAX_INSTRUCTIONS-1];
reg [4:0] dag_rd[0:`MAX_INSTRUCTIONS-1];
reg [4:0] dag_rs1[0:`MAX_INSTRUCTIONS-1];
reg [4:0] dag_rs2[0:`MAX_INSTRUCTIONS-1];
reg dag_issued[0:`MAX_INSTRUCTIONS-1];
reg dag_completed[0:`MAX_INSTRUCTIONS-1];

// Dependency list: each instruction has up to 32 dependencies
integer dag_deps[0:`MAX_INSTRUCTIONS-1][0:31];
reg [2:0] dag_dep_types[0:`MAX_INSTRUCTIONS-1][0:31];  // Bitmask: bit0=RAW, bit1=WAW, bit2=WAR
integer dag_dep_count[0:`MAX_INSTRUCTIONS-1];

integer inst_counter;
integer total_instructions;

// FIX: Declarations for the always block moved to module scope
reg found_completion;
integer i, j, idx;
reg [31:0] last_pc = 0;
integer k, l;  // Use different loop variables to avoid confusion
reg [2:0] dep_type;
// Initialize all to zero
initial begin
  for (k = 0; k < `MAX_INSTRUCTIONS; k = k + 1) begin
    dag_id[k] = -1;
    dag_pc[k] = 0;
    dag_opcode[k] = 0;
    dag_rd[k] = 0;
    dag_rs1[k] = 0;
    dag_rs2[k] = 0;
    dag_issued[k] = 0;
    dag_completed[k] = 0;
    dag_dep_count[k] = 0;
    for (l = 0; l < 32; l = l + 1) begin
      dag_deps[k][l] = -1;
      dag_dep_types[k][l] = 0;
    end
  end
  inst_counter = 0;
  total_instructions = 0;
end

// ---------------------------------------------------------------
// 10. Build DAG on Issue + Track Completion
// ---------------------------------------------------------------
always @(posedge clk) begin
  if (rst) begin
    inst_counter = 0;
    total_instructions = 0;
    last_pc <= 0;
    // No need to re-initialize the full arrays here; the initial block handles it once.
  end else begin
    // Debug: Print when instructions are issued
    if (u_dut.u_issue.opcode_a_issue_r && u_dut.u_issue.opcode_a_accept_r) begin
      $display("[DEBUG] Pipe0 Issue: PC=0x%h, Time=%0t", u_dut.u_issue.opcode0_pc_o, $time);
    end
    if (u_dut.u_issue.opcode_b_issue_r && u_dut.u_issue.opcode_b_accept_r) begin
      $display("[DEBUG] Pipe1 Issue: PC=0x%h, Time=%0t", u_dut.u_issue.opcode1_pc_o, $time);
    end

    // PIPE 0 ISSUE
    if (u_dut.u_issue.opcode_a_issue_r && u_dut.u_issue.opcode_a_accept_r) begin
      idx = inst_counter;
      if (idx < `MAX_INSTRUCTIONS) begin
        dag_id[idx] = idx;
        dag_pc[idx] = u_dut.u_issue.opcode0_pc_o;
        dag_opcode[idx] = u_dut.u_issue.opcode0_opcode_o;
        dag_rd[idx] = u_dut.u_issue.opcode0_rd_idx_o;
        dag_rs1[idx] = u_dut.u_issue.opcode0_ra_idx_o;
        dag_rs2[idx] = u_dut.u_issue.opcode0_rb_idx_o;
        dag_issued[idx] = 1;
        dag_completed[idx] = 0;
        dag_dep_count[idx] = 0;

        // Find dependencies (RAW, WAW, WAR)
        for (i = 0; i < inst_counter; i = i + 1) begin
          if (dag_issued[i] && !dag_completed[i]) begin
            dep_type = 0;
            // RAW: prev write to new read
            if ((dag_rd[i] == dag_rs1[idx] && dag_rs1[idx] != 0) ||
                (dag_rd[i] == dag_rs2[idx] && dag_rs2[idx] != 0)) begin
              dep_type = dep_type | 3'b001;
            end
            // WAW: prev write to new write
            if (dag_rd[i] == dag_rd[idx] && dag_rd[idx] != 0) begin
              dep_type = dep_type | 3'b010;
            end
            // WAR: prev read to new write
            if ((dag_rs1[i] == dag_rd[idx] && dag_rs1[i] != 0) ||
                (dag_rs2[i] == dag_rd[idx] && dag_rs2[i] != 0)) begin
              dep_type = dep_type | 3'b100;
            end
            if (dep_type != 0) begin
              if (dag_dep_count[idx] < 32) begin
                dag_deps[idx][dag_dep_count[idx]] = i;
                dag_dep_types[idx][dag_dep_count[idx]] = dep_type;
                dag_dep_count[idx] = dag_dep_count[idx] + 1;
              end
            end
          end
        end
        $display("[DAG] Inst %0d | PC=0x%h | Rd=x%0d | Rs1=x%0d Rs2=x%0d | Deps=%0d", idx, dag_pc[idx], dag_rd[idx], dag_rs1[idx], dag_rs2[idx], dag_dep_count[idx]);
      end
      inst_counter = inst_counter + 1;
      total_instructions = total_instructions + 1;
    end

    // PIPE 1 ISSUE (dual-issue)
    if (u_dut.u_issue.opcode_b_issue_r && u_dut.u_issue.opcode_b_accept_r) begin
      idx = inst_counter;
      if (idx < `MAX_INSTRUCTIONS) begin
        dag_id[idx] = idx;
        dag_pc[idx] = u_dut.u_issue.opcode1_pc_o;
        dag_opcode[idx] = u_dut.u_issue.opcode1_opcode_o;
        dag_rd[idx] = u_dut.u_issue.opcode1_rd_idx_o;
        dag_rs1[idx] = u_dut.u_issue.opcode1_ra_idx_o;
        dag_rs2[idx] = u_dut.u_issue.opcode1_rb_idx_o;
        dag_issued[idx] = 1;
        dag_completed[idx] = 0;
        dag_dep_count[idx] = 0;

        // Find dependencies (RAW, WAW, WAR) - includes previous in same cycle if dual-issue
        for (i = 0; i < inst_counter; i = i + 1) begin
          if (dag_issued[i] && !dag_completed[i]) begin
            dep_type = 0;
            // RAW: prev write to new read
            if ((dag_rd[i] == dag_rs1[idx] && dag_rs1[idx] != 0) ||
                (dag_rd[i] == dag_rs2[idx] && dag_rs2[idx] != 0)) begin
              dep_type = dep_type | 3'b001;
            end
            // WAW: prev write to new write
            if (dag_rd[i] == dag_rd[idx] && dag_rd[idx] != 0) begin
              dep_type = dep_type | 3'b010;
            end
            // WAR: prev read to new write
            if ((dag_rs1[i] == dag_rd[idx] && dag_rs1[i] != 0) ||
                (dag_rs2[i] == dag_rd[idx] && dag_rs2[i] != 0)) begin
              dep_type = dep_type | 3'b100;
            end
            if (dep_type != 0) begin
              if (dag_dep_count[idx] < 32) begin
                dag_deps[idx][dag_dep_count[idx]] = i;
                dag_dep_types[idx][dag_dep_count[idx]] = dep_type;
                dag_dep_count[idx] = dag_dep_count[idx] + 1;
              end
            end
          end
        end
        $display("[DAG] Inst %0d | PC=0x%h | Rd=x%0d | Rs1=x%0d Rs2=x%0d | Deps=%0d", idx, dag_pc[idx], dag_rd[idx], dag_rs1[idx], dag_rs2[idx], dag_dep_count[idx]);
      end
      inst_counter = inst_counter + 1;
      total_instructions = total_instructions + 1;
    end

    // MARK COMPLETION ON WRITE-BACK
    if (u_dut.u_issue.pipe0_valid_wb_w) begin
      found_completion = 0;  // Reset flag
      // FIX: Match by both PC and RD for more reliable completion tracking
      for (i = 0; (i < inst_counter) && !found_completion; i = i + 1) begin
        if (!dag_completed[i] && dag_pc[i] == u_dut.u_issue.pipe0_pc_wb_w && dag_rd[i] == u_dut.u_issue.pipe0_rd_wb_w) begin
          dag_completed[i] = 1;
          $display("[DAG] Inst %0d COMPLETED (WB)", i);
          found_completion = 1;  // Set flag to exit loop on next check
        end
      end
    end
    if (u_dut.u_issue.pipe1_valid_wb_w) begin
      found_completion = 0;  // Reset flag
      // FIX: Match by both PC and RD for more reliable completion tracking
      for (i = 0; (i < inst_counter) && !found_completion; i = i + 1) begin
        if (!dag_completed[i] && dag_pc[i] == u_dut.u_issue.pipe1_pc_wb_w && dag_rd[i] == u_dut.u_issue.pipe1_rd_wb_w) begin
          dag_completed[i] = 1;
          $display("[DAG] Inst %0d COMPLETED (WB)", i);
          found_completion = 1;  // Set flag to exit loop on next check
        end
      end
    end

    // Also check if we're making progress
    if (mem_i_valid_w && mem_i_pc_w != last_pc) begin
      last_pc <= mem_i_pc_w;
      if ($time > 1_000_000) begin  // Only after 1us to avoid spam
        $display("[PROGRESS] PC=0x%h, Time=%0t", mem_i_pc_w, $time);
      end
    end

    // END OF PROGRAM
    if (mem_i_valid_w && mem_i_pc_w == 32'h80001DEC) begin
      $display("\n*** TEST PASSED (Detected end PC) ***");
      print_statistics();
      export_dag_to_dot();
      $display("DAG exported to instruction_dag.dot");
      $display("Note: To generate PNG, manually run: dot -Tpng instruction_dag.dot -o dag.png");
      #100;
      $finish;
    end
  end
end

// ---------------------------------------------------------------
// 11. Export DAG to .dot file (Graphviz)
// ---------------------------------------------------------------
task export_dag_to_dot;
  // FIX: All local variables must be declared here, before the 'begin'
  integer fd;
  integer i;
  integer j;
  reg file_written;
  localparam integer MAX_TRACK = `MAX_INSTRUCTIONS;
  reg [127:0] dep_label;  // Buffer for dependency type label
begin
  file_written = 0;

  // Try to open file
  fd = $fopen("instruction_dag.dot", "w");
  if (fd == 0) begin
    $display("ERROR: Cannot create 'instruction_dag.dot'. Check simulator permissions.");
    $display("Falling back to printing DOT content to console. Copy-paste to a file named 'instruction_dag.dot'.");
    $display("=== START OF DOT CONTENT ===");
  end else begin
    file_written = 1;
    $display("=== EXPORTING DAG to instruction_dag.dot ===");
  end

  $display("Total instructions tracked: %0d (showing up to %0d)", inst_counter, MAX_TRACK);

  // Write header
  if (file_written) begin
    $fwrite(fd, "digraph InstructionDAG {\n");
    $fwrite(fd, " rankdir=TB;\n");
    $fwrite(fd, " node [shape=box, style=rounded];\n\n");
  end else begin
    $display("digraph InstructionDAG {");
    $display(" rankdir=TB;");
    $display(" node [shape=box, style=rounded];");
    $display("");
  end

  // Nodes
  for (i = 0; i < inst_counter && i < MAX_TRACK; i = i + 1) begin
    if (dag_issued[i]) begin
      if (file_written) begin
        $fwrite(fd, " inst_%0d [label=\"ID:%0d\\nPC:0x%h\\nRd:x%0d\", fillcolor=%s, style=filled];\n", i, i, dag_pc[i], dag_rd[i], dag_completed[i] ? "lightgreen" : "lightyellow");
      end else begin
        $display(" inst_%0d [label=\"ID:%0d\\nPC:0x%h\\nRd:x%0d\", fillcolor=%s, style=filled];", i, i, dag_pc[i], dag_rd[i], dag_completed[i] ? "lightgreen" : "lightyellow");
      end
    end
  end

  if (file_written) begin
    $fwrite(fd, "\n // Dependencies\n");
  end else begin
    $display("\n // Dependencies");
  end

  // Edges with dependency types
  for (i = 0; i < inst_counter && i < MAX_TRACK; i = i + 1) begin
    if (dag_issued[i]) begin
      for (j = 0; j < dag_dep_count[i]; j = j + 1) begin
        if (dag_deps[i][j] >= 0) begin
          dep_label = "";
          if (dag_dep_types[i][j] & 3'b001) begin
            dep_label = "RAW";
          end
          if (dag_dep_types[i][j] & 3'b010) begin
            if (dep_label != "") dep_label = {dep_label, "/"};
            dep_label = {dep_label, "WAW"};
          end
          if (dag_dep_types[i][j] & 3'b100) begin
            if (dep_label != "") dep_label = {dep_label, "/"};
            dep_label = {dep_label, "WAR"};
          end
          if (file_written) begin
            $fwrite(fd, " inst_%0d -> inst_%0d [label=\"%0s\"];\n", dag_deps[i][j], i, dep_label);
          end else begin
            $display(" inst_%0d -> inst_%0d [label=\"%0s\"];", dag_deps[i][j], i, dep_label);
          end
        end
      end
    end
  end

  // Add closing brace for the graph
  if (file_written) begin
    $fwrite(fd, "}\n");
    $fclose(fd);
  end else begin
    $display("}");
    $display("=== END OF DOT CONTENT ===");
  end
end
endtask


endmodule