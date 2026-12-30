module seconds_counter(
    input  wire       clk,
    input  wire       rst_n,
    input  wire       tick_1s,
    output reg  [5:0] sec_count,
    output reg        min_tick
);
    // Carry is a same-edge clock enable, not a generated clock.
    always @* begin
        min_tick = rst_n && tick_1s && (sec_count == 6'd59);
    end

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            sec_count <= 6'd0;
        else if (tick_1s) begin
            if (sec_count == 6'd59)
                sec_count <= 6'd0;
            else
                sec_count <= sec_count + 1'b1;
        end
    end
endmodule
