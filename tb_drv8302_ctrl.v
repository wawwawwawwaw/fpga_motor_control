`timescale 1ns / 1ps
module tb_drv8302_ctrl();

reg clk,rst;
reg en_sw,nfault;
wire ready,en_gate;

drv8302_ctrl drv8302tb(.clk(clk),.rst(rst),.en_sw(en_sw),.nfault(nfault),.ready(ready),.en_gate(en_gate));

always #5 clk = ~clk;//100MHz

initial begin
    clk = 0;
    rst = 1;
    
    en_sw = 0;
    nfault = 1;//1 good

    repeat(2) @(posedge clk);
    #1;
    rst = 0;
    $display("state=%b off",drv8302tb.state);//00

    //off -> wake
    drv8302tb.cnt = 32'd10_000;//off
    en_sw = 1;
    @(posedge clk);
    #1;
    $display("state=%b wake",drv8302tb.state);//01

    //wake -> ready
    drv8302tb.cnt = 32'd1_200_000;//wake
    @(posedge clk);
    #1;
    $display("state=%b ready=%0d ready",drv8302tb.state,ready);//10

    //ready -> fault
    nfault = 0;
    @(posedge clk);
    #1;
    $display("state=%b ready=%0d fault",drv8302tb.state,ready);//11

    $finish;
end
endmodule