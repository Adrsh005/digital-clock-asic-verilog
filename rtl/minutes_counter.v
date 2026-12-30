module minutes_counter(
    input  wire       clk,
    input  wire       rst_n,
    input  wire       min_tick,
    output reg  [5:0] min_count,
    output reg        hour_tick
);
    always @* begin
        hour_tick = rst_n && min_tick && (min_count == 6'd59);
    end

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            min_count <= 6'd0;
        else if (min_tick) begin
            if (min_count == 6'd59)
                min_count <= 6'd0;
            else
                min_count <= min_count + 1'b1;
        end
    end
endmodule
