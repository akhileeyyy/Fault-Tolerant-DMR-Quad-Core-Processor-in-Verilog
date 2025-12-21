`timescale 1ns / 1ps

module QuadCore_Reconfigurable_TB;

    // Inputs
    reg clk;
    reg reset;
    reg mode_sel;      
    reg [3:0] inject_error;

    // Outputs
    wire [31:0] Result_Core1, Result_Core2, Result_Core3, Result_Core4;
    wire Error_Pair_A, Error_Pair_B;
    wire System_Retry_Active;

    QuadCore_Reconfigurable_Top uut (
        .clk(clk), 
        .reset(reset), 
        .mode_sel(mode_sel), 
        .inject_error(inject_error), 
        .Result_Core1(Result_Core1), 
        .Result_Core2(Result_Core2), 
        .Result_Core3(Result_Core3), 
        .Result_Core4(Result_Core4), 
        .Error_Pair_A(Error_Pair_A), 
        .Error_Pair_B(Error_Pair_B), 
        .System_Retry_Active(System_Retry_Active)
    );


    always #5 clk = ~clk;

    initial begin
        // Initialize Inputs
        clk = 0;
        reset = 1;
        mode_sel = 0;      
        inject_error = 0;


        #10;
        reset = 0;

        #30; 

        inject_error = 4'b0001; 
        
        #20;

        inject_error = 0;
        #10;

        
        reset = 1; 
        mode_sel = 1; 
        #10;
        reset = 0;
 
        #30;
        
        inject_error = 4'b0001; 
        
        #15; 
            

        
        inject_error = 0;
        
        #20;

        $finish;
    end
      

endmodule
