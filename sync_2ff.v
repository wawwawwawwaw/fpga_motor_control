`timescale 1ns / 1ps

module sync_2ff(
input clk,sig_in,
output reg sig_out
    );

reg prev_sig;
always@(posedge clk)begin
    prev_sig <= sig_in;
    sig_out <= prev_sig;
end
endmodule
