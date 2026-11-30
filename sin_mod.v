`timescale 1ns / 1ps

module sin_mod(
input clk, rst,
input [15:0]theta,//3600
output reg signed [15:0]sin_out,cos_out
    );
reg signed [15:0] sin_table[0:3599];//16bit 3600 array
initial $readmemh("sin_lut.mem",sin_table);

wire [15:0]theta_cos;
assign theta_cos = theta >= 2700 ? (theta - 2700):theta+900;// +pi/2

always@(posedge clk)begin
    if(rst) begin
        sin_out<=0;
        cos_out<=0;
    end
    else begin
        sin_out <= sin_table[theta];
        cos_out <= sin_table[theta_cos];
    end
end
endmodule