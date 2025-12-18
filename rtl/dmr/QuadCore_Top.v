`timescale 1ns / 1ps


module QuadCore_Reconfigurable_Top(
    input clk,
    input reset,
    input mode_sel,       
    input [3:0] inject_error, 
    output [31:0] Result_Core1,
    output [31:0] Result_Core2,
    output [31:0] Result_Core3,
    output [31:0] Result_Core4,
    
    // Status Flags
    output Error_Pair_A,  
    output Error_Pair_B,  
    output System_Retry_Active 
    );

    // --- Internal Wires ---
    wire [31:0] alu_1, alu_2, alu_3, alu_4;
    wire [31:0] wd_1, wd_2, wd_3, wd_4;
    
    wire retry_A, retry_B;
    
    wire retry_active_A = (mode_sel) ? retry_A : 1'b0;
    wire retry_active_B = (mode_sel) ? retry_B : 1'b0;

    RISCV_Top Core1 (
        .clk(clk), .reset(reset), .Retry_Op(retry_active_A), 
        .ALUResult_out(alu_1), .WriteData_out(wd_1)
    );
    
    RISCV_Top Core3 (
        .clk(clk), .reset(reset), .Retry_Op(retry_active_A), 
        .ALUResult_out(alu_3), .WriteData_out(wd_3)
    );

    RISCV_Top Core2 (
        .clk(clk), .reset(reset), .Retry_Op(retry_active_B), 
        .ALUResult_out(alu_2), .WriteData_out(wd_2)
    );

    RISCV_Top Core4 (
        .clk(clk), .reset(reset), .Retry_Op(retry_active_B), 
        .ALUResult_out(alu_4), .WriteData_out(wd_4)
    );

    // --- FAULT INJECTION (For Testbench) ---
    // We flip bits if inject_error is High to simulate SEU
    wire [31:0] val_1 = (inject_error[0]) ? ~alu_1 : alu_1;
    wire [31:0] val_2 = (inject_error[1]) ? ~alu_2 : alu_2;
    wire [31:0] val_3 = (inject_error[2]) ? ~alu_3 : alu_3;
    wire [31:0] val_4 = (inject_error[3]) ? ~alu_4 : alu_4;

    Comparator_Unit Comp_A (
        .en(mode_sel),         
        .in1(val_1), .in2(val_3),
        .error_flag(Error_Pair_A),
        .retry_req(retry_A)
    );
=
    Comparator_Unit Comp_B (
        .en(mode_sel),
        .in1(val_2), .in2(val_4),
        .error_flag(Error_Pair_B),
        .retry_req(retry_B)
    );

    
    assign Result_Core1 = alu_1;
    assign Result_Core2 = alu_2;
    assign Result_Core3 = alu_3;
    assign Result_Core4 = alu_4;
    
    assign System_Retry_Active = retry_active_A | retry_active_B;


endmodule
