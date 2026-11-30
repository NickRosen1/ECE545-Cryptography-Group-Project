// Behavioral model of the Xilinx 7-series LUT6_2 primitive (UG953):
//   O6 = INIT[{I5,I4,I3,I2,I1,I0}],  O5 = INIT[{1'b0,I4,I3,I2,I1,I0}]
// Used only to simulate iteration 13 without Xilinx's UNISIM library.
module LUT6_2 #(parameter logic [63:0] INIT = 64'h0) (
    input  wire I0, I1, I2, I3, I4, I5,
    output wire O5, O6
);
    assign O6 = INIT[{I5, I4, I3, I2, I1, I0}];
    assign O5 = INIT[{1'b0, I4, I3, I2, I1, I0}];
endmodule
