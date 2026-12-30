`timescale 1ns/1ps

module tb_digital_clock_top;
    // Four system-clock edges represent one simulated second.
    localparam integer CLK_FREQ_HZ = 4;
    reg clk = 1'b0;
    reg rst_n = 1'b1;
    wire [3:0] hour_tens, hour_ones;
    wire [3:0] min_tens, min_ones;
    wire [3:0] sec_tens, sec_ones;

    integer cycle, total_seconds;
    integer expected_h, expected_m, expected_s;
    reg [3:0] eh_tens, eh_ones, em_tens, em_ones, es_tens, es_ones;
    reg expected_tick, expected_min_tick, expected_hour_tick;

    digital_clock_top #(.CLK_FREQ_HZ(CLK_FREQ_HZ)) DUT (
        .clk(clk), .rst_n(rst_n),
        .hour_tens(hour_tens), .hour_ones(hour_ones),
        .min_tens(min_tens), .min_ones(min_ones),
        .sec_tens(sec_tens), .sec_ones(sec_ones)
    );

    always #5 clk = ~clk;

    task check_time;
        input integer t;
        begin
            expected_h = (t / 3600) % 24;
            expected_m = (t / 60) % 60;
            expected_s = t % 60;

            eh_tens = expected_h / 10; eh_ones = expected_h % 10;
            em_tens = expected_m / 10; em_ones = expected_m % 10;
            es_tens = expected_s / 10; es_ones = expected_s % 10;

            if (hour_tens !== eh_tens || hour_ones !== eh_ones ||
                min_tens  !== em_tens || min_ones  !== em_ones ||
                sec_tens  !== es_tens || sec_ones  !== es_ones) begin
                $display("FAIL: expected %02d:%02d:%02d, got %0d%0d:%0d%0d:%0d%0d",
                    expected_h, expected_m, expected_s,
                    hour_tens, hour_ones, min_tens, min_ones,
                    sec_tens, sec_ones);
                $fatal(1, "BCD time mismatch");
            end
        end
    endtask

    initial begin
        // Generate waveform for GTKWave when requested:
        // vvp build/tb_digital_clock_top +wave
        if ($test$plusargs("wave")) begin
            $dumpfile("build/digital_clock.vcd");
            $dumpvars(0, tb_digital_clock_top);
        end

        // Check asynchronous reset before the first rising clock.
        #2 rst_n = 1'b0;
        #1 check_time(0);
        repeat (2) @(posedge clk);
        @(negedge clk);
        rst_n = 1'b1;

        // Verify a complete day, including 23:59:59 -> 00:00:00,
        // and one extra second. Check hold behavior between ticks.
        for (cycle = 1; cycle <= 86401 * CLK_FREQ_HZ; cycle = cycle + 1) begin
            @(posedge clk);
            expected_tick = (cycle % CLK_FREQ_HZ == 0);
            expected_min_tick = (cycle % (60*CLK_FREQ_HZ) == 0);
            expected_hour_tick = (cycle % (3600*CLK_FREQ_HZ) == 0);

            if (DUT.tick_1s !== expected_tick ||
                DUT.min_tick !== expected_min_tick ||
                DUT.hour_tick !== expected_hour_tick)
                $fatal(1, "Incorrect carry/tick at cycle %0d", cycle);

            // Wait for nonblocking updates and combinational BCD logic.
            #1;
            total_seconds = cycle / CLK_FREQ_HZ;
            check_time(total_seconds);

            if (expected_tick &&
                (total_seconds == 59 || total_seconds == 60 ||
                 total_seconds == 3599 || total_seconds == 3600 ||
                 total_seconds == 86399 || total_seconds == 86400))
                $display("CHECKPOINT: %0d%0d:%0d%0d:%0d%0d",
                    hour_tens, hour_ones, min_tens, min_ones,
                    sec_tens, sec_ones);
        end

        // Check asynchronous reset at a non-clock edge.
        @(negedge clk);
        #2 rst_n = 1'b0;
        #1 check_time(0);

        $display("PASS: divider, all 86401 seconds, carries, BCD and reset.");
        $finish;
    end
endmodule
