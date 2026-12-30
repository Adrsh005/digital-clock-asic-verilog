module display_ctrl(
    input  wire [4:0] hour_count,
    input  wire [5:0] min_count,
    input  wire [5:0] sec_count,
    output reg  [3:0] hour_tens,
    output reg  [3:0] hour_ones,
    output reg  [3:0] min_tens,
    output reg  [3:0] min_ones,
    output reg  [3:0] sec_tens,
    output reg  [3:0] sec_ones
);
    // Convert a binary value from 0 to 59 into packed BCD
    // using constant comparisons/subtractions (no divider).
    function [7:0] to_bcd;
        input [5:0] value;
        reg [3:0] tens;
        reg [5:0] ones;
        begin
            if      (value >= 6'd50) begin tens = 4'd5; ones = value - 6'd50; end
            else if (value >= 6'd40) begin tens = 4'd4; ones = value - 6'd40; end
            else if (value >= 6'd30) begin tens = 4'd3; ones = value - 6'd30; end
            else if (value >= 6'd20) begin tens = 4'd2; ones = value - 6'd20; end
            else if (value >= 6'd10) begin tens = 4'd1; ones = value - 6'd10; end
            else                     begin tens = 4'd0; ones = value;         end
            to_bcd = {tens, ones[3:0]};
        end
    endfunction

    always @* begin
        {hour_tens, hour_ones} = to_bcd({1'b0, hour_count});
        {min_tens, min_ones}   = to_bcd(min_count);
        {sec_tens, sec_ones}   = to_bcd(sec_count);
    end
endmodule
