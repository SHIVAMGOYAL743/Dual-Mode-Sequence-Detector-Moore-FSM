module sequence_detector_110011 (
    input  wire clk,
    input  wire reset,
    input  wire d_in,
    input  wire mode,      // 1 = Overlap, 0 = Non-overlap
    output reg  d_out
);

    parameter S0 = 3'b000,
              S1 = 3'b001,
              S2 = 3'b010,
              S3 = 3'b011,
              S4 = 3'b100,
              S5 = 3'b101,
              S6 = 3'b110;

    reg [2:0] current_state, next_state;

    // 1. Sequential State Register
    always @(posedge clk or posedge reset) begin
        if(reset)
            current_state <= S0;
        else
            current_state <= next_state;
    end

    // 2. Combinational Next-State Logic (Split by Mode)
    always @(*) begin
        next_state = current_state; // Default assignment

        if (mode) begin
            //OVERLAPPING MODE
            case(current_state)
                S0: next_state = (d_in) ? S1 : S0;
                S1: next_state = (d_in) ? S2 : S0;
                S2: next_state = (d_in) ? S2 : S3;
                S3: next_state = (d_in) ? S1 : S4;
                S4: next_state = (d_in) ? S5 : S0;
                S5: next_state = (d_in) ? S6 : S0;
                S6: next_state = (d_in) ? S2 : S3; // Overlaps back to S2 or S3
                default: next_state = S0;
            endcase
        end 
        else begin
            //NON-OVERLAPPING MODE
            case(current_state)
                S0: next_state = (d_in) ? S1 : S0;
                S1: next_state = (d_in) ? S2 : S0;
                S2: next_state = (d_in) ? S2 : S3;
                S3: next_state = (d_in) ? S1 : S4;
                S4: next_state = (d_in) ? S5 : S0;
                S5: next_state = (d_in) ? S6 : S0;
                S6: next_state = (d_in) ? S1 : S0; // Resets entirely back to S1 or S0
                default: next_state = S0;
            endcase
        end
    end

    // 3. Moore Output Logic
    always @(*) begin
        d_out = (current_state == S6);
    end

endmodule