`timescale 1ns / 1ps

module tb_sin_mod();

reg clk,rst;
reg [15:0]theta;
wire signed [15:0]sin_out,cos_out;

integer err;//fail count

sin_mod smod(.clk(clk),.rst(rst),.theta(theta),.sin_out(sin_out),.cos_out(cos_out));

always #5 clk = ~clk;//10ns -> 100MHz

//input theta -> wait 1clk -> compare
task check(input [15:0]th, input signed [15:0]ans_sin, input signed [15:0]ans_cos);
begin
    theta = th;
    @(posedge clk);
    #1;//sin_mod 1clk delay
    if(sin_out !== ans_sin || cos_out !== ans_cos)begin//check
        $display("fail th=%0d sin=%0d(ans %0d) cos=%0d(ans %0d)",th,sin_out,ans_sin,cos_out,ans_cos);
        err = err + 1;
    end
    else begin
        $display("pass th=%0d sin=%0d cos=%0d",th,sin_out,cos_out);
    end
end
endtask

initial begin
    clk = 0;
    rst = 1;
    theta = 0;
    err = 0;

    //reset case
    @(posedge clk);
    #1;
    if(sin_out !== 0 || cos_out !== 0)begin
        $display("reset fail sin=%0d cos=%0d",sin_out,cos_out);
        err = err + 1;
    end
    else begin
        $display("reset pass");
    end
    rst = 0;
    //edge case
    check(16'd0, 16'sd0, 16'sd16384);//0
    //normal case
    check(16'd900, 16'sd16384, 16'sd0);//90
    check(16'd1800, 16'sd0, -16'sd16384);//180
    check(16'd2700, -16'sd16384, 16'sd0);//270
    //edge case
    check(16'd3599, -16'sd29, 16'sd16384);//359.9

    if(err == 0)begin
        $display("all pass");
    end
    else begin
        $display("fail %0d",err);
    end
    $finish;
end
endmodule
