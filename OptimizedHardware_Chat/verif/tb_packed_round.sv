`timescale 1ns/1ps
module tb_packed_round;
    logic [319:0] state_in;
    logic [3:0] rc;
    wire [319:0] expected, actual;
    original_round ref_round(state_in, rc, expected);
    asconp_sv packed_round(state_in, rc, actual);

    initial begin
        for (int r = 0; r < 16; r++) begin
            rc = r;
            for (int pattern = 0; pattern < 32; pattern++) begin
                // Every column sees all 32 inputs. Vary adjacent columns so
                // that swapping lanes, bytes or diffusion taps is observable.
                for (int col = 0; col < 64; col++) begin
                    int word_value;
                    word_value = (pattern + col * col + 13 * col + (col >> 2)) % 32;
                    for (int lane = 0; lane < 5; lane++)
                        state_in[64*lane + col] = word_value[lane];
                end
                #1;
                if ($isunknown(actual) || actual !== expected)
                    $fatal(1, "Round mismatch rcon=%0d pattern=%0d", r, pattern);
            end
        end
        $display("PASS: 512 full-round comparisons, all 16 round constants and all 32 substitution inputs per bit column");
        $finish;
    end
endmodule
