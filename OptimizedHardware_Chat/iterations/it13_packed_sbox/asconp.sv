// SPDX-License-Identifier: GPL-3.0-only
// SystemVerilog translation, 2026-11-10, of the Asconp entity in
// hardware/isap_lwc/src_rtl/v1/CryptoCore.vhd.
// Original author: Robert Primas.
// Copyright (c) 2020 IAIK, Graz University of Technology, AUSTRIA
// All rights Reserved.
// The original project is released under the GNU Public License;
// see ../../LICENSE.txt or http://www.gnu.org/licenses/gpl-3.0.txt.
// Original note: publicly available encryption source code falling under
// License Exception TSU (Technology and software-unrestricted).
//
// The byte-reversal helper is adapted from design_pkg.vhd:
// Michael Tempelmeier <michael.tempelmeier@tum.de>
// Patrick Karl <patrick.karl@tum.de>
// Copyright (c) 2019 Chair of Security in Information Technology,
// ECE Department, Technical University of Munich, GERMANY.
// All rights Reserved. Same GNU Public License as above.

`default_nettype none

// One combinational round. No clock, reset, enable, or added pipeline stage.
// Lane x0 is state_in[63:0]; each lane is byte-reversed on entry and exit.
// rcon is the number of rounds remaining, NOT an encoded round constant:
// p12 uses 12..1, p6 uses 6..1, and p1 uses 1.
module asconp_sv (
    input  wire [319:0] state_in,
    input  wire [3:0]   rcon,
    output logic [319:0] state_out
);
    function automatic logic [63:0] reverse_byte64(input logic [63:0] value);
        for (int i = 0; i < 8; i = i + 1)
            reverse_byte64[8*i +: 8] = value[8*(7-i) +: 8];
    endfunction

    wire [3:0] rc_lo = 4'hc - rcon;
    wire [63:0] lane0 = reverse_byte64(state_in[0 +: 64]);
    wire [63:0] lane1 = reverse_byte64(state_in[64 +: 64]);
    wire [63:0] lane2 = reverse_byte64(state_in[128 +: 64]) ^ {56'd0, ~rc_lo, rc_lo};
    wire [63:0] lane3 = reverse_byte64(state_in[192 +: 64]);
    wire [63:0] lane4 = reverse_byte64(state_in[256 +: 64]);
    wire [63:0] sub0, sub1, sub2, sub3, sub4;

    // Each table is the original five-lane substitution for one bit column.
    // Input address is {lane4, lane3, lane2, lane1, lane0}; I5 selects
    // the high half for O6 while O5 always reads the low half.
    localparam logic [31:0] S0 = 32'hed1221de;
    localparam logic [31:0] S1 = 32'h6aa99556;
    localparam logic [31:0] S2 = 32'hc33cc3c3;
    localparam logic [31:0] S3 = 32'h96c3c396;
    localparam logic [31:0] S4 = 32'h8877bb44;

    for (genvar i = 0; i < 64; i++) begin : column
        LUT6_2 #(.INIT({S1,S0})) pair01 (
            .I0(lane0[i]), .I1(lane1[i]), .I2(lane2[i]), .I3(lane3[i]),
            .I4(lane4[i]), .I5(1'b1), .O5(sub0[i]), .O6(sub1[i])
        );
        LUT6_2 #(.INIT({S3,S2})) pair23 (
            .I0(lane0[i]), .I1(lane1[i]), .I2(lane2[i]), .I3(lane3[i]),
            .I4(lane4[i]), .I5(1'b1), .O5(sub2[i]), .O6(sub3[i])
        );
        assign sub4[i] = S4[{lane4[i],lane3[i],lane2[i],lane1[i],lane0[i]}];
    end

    logic [63:0] x0, x1, x2, x3, x4;
    always_comb begin
        x0 = sub0 ^ {sub0[18:0], sub0[63:19]} ^ {sub0[27:0], sub0[63:28]};
        x1 = sub1 ^ {sub1[60:0], sub1[63:61]} ^ {sub1[38:0], sub1[63:39]};
        x2 = sub2 ^ {sub2[ 0:0], sub2[63: 1]} ^ {sub2[ 5:0], sub2[63: 6]};
        x3 = sub3 ^ {sub3[ 9:0], sub3[63:10]} ^ {sub3[16:0], sub3[63:17]};
        x4 = sub4 ^ {sub4[ 6:0], sub4[63: 7]} ^ {sub4[40:0], sub4[63:41]};

        state_out = {reverse_byte64(x4), reverse_byte64(x3),
                     reverse_byte64(x2), reverse_byte64(x1),
                     reverse_byte64(x0)};
    end
endmodule

`default_nettype wire
