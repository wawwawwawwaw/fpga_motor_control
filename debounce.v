`timescale 1ns / 1ps
//
module debounce(
input clk,sig_in,
output reg sig_out
    );
localparam [31:0]delay = 32'd1_000_000;//10ms
reg [31:0]count;

always@(posedge clk) begin
    if(sig_in != sig_out)begin
        if(count < delay - 1)begin
            count <= count + 1;
        end
        else begin
            sig_out <= sig_in;
            count <= 0;
        end
    end
    else begin
        count <= 0;
    end
end
endmodule
