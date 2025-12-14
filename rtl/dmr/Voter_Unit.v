module Comparator_Unit (
    input en,                 
    input [31:0] in1, in2,      
    output reg error_flag,      
    output reg retry_req        
);

    always @(*) begin
        if (en) begin

            if (in1 == in2) begin

                error_flag = 0;
                retry_req = 0;
            end else begin

                error_flag = 1;
                retry_req = 1; 
            end
        end else begin
            // NORMAL MODE 
            // Comparator is disabled. Cores run independently.
            error_flag = 0;
            retry_req = 0;
        end
    end

endmodule
