module tick_gen #(
    parameter integer CLK_FREQ_HZ = 50000000
)(
    input  wire clk,
    input  wire rst_n,
    output reg  tick_1s
);
    localparam integer WIDTH =
        (CLK_FREQ_HZ > 1) ? $clog2(CLK_FREQ_HZ) : 1;
    reg [WIDTH-1:0] count;

    // Assert on the cycle immediately before the terminal-count edge.
    always @* begin
        tick_1s = rst_n && (count == CLK_FREQ_HZ-1);
    end

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            count <= {WIDTH{1'b0}};
        else if (tick_1s)
            count <= {WIDTH{1'b0}};
        else
            count <= count + 1'b1;
    end
endmodule
