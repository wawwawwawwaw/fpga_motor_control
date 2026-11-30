`timescale 1ns / 1ps
//sync2ff + debounce for input
module input_syncdeb(
input clk, sig_in,
output sig_out
    );
    
wire sig_temp;

sync_2ff s2f(.clk(clk),.sig_in(sig_in),.sig_out(sig_temp));
debounce deb(.clk(clk),.sig_in(sig_temp),.sig_out(sig_out));
endmodule