`timescale 1ns / 1ps

module tb_pwm_deadtime();

reg clk,rst;
reg pwm_in;
reg [7:0]deadtime;
wire high,low;
integer err;//fail count

pwm_deadtime dt(.clk(clk),.rst(rst),.pwm_in(pwm_in),.deadtime(deadtime),.high(high),.low(low));

always #5 clk = ~clk;//10ns -> 100MHz

task check(input clk_out_tb);
begin
    pwm_in = clk_out_tb;
    repeat(deadtime + 1) @(posedge clk);
    #1;
    if(high !== 0 || low !== 0)begin//both dead check
        $display("pwm=%0d high=%0d low=%0d fail",clk_out_tb,high,low);
        err = err + 1;
    end
    
    else begin
        $display("deadtime endpoint both pwm=%0d pass",clk_out_tb);
    end
    @(posedge clk);//if 1 high on low dead
    #1;
    if(high !== clk_out_tb || low !== ~clk_out_tb)begin
        $display("pwm=%0d high=%0d low=%0d fail",clk_out_tb,high,low);
        err = err + 1;
    end
    else begin
        $display("after deadtime pwm=%0d high=%0d low=%0d pass",clk_out_tb,high,low);
    end
end
endtask

initial begin
    clk = 0;
    rst = 1;
    pwm_in = 0;
    deadtime = 8'd100;
    err = 0;

    //reset case
    @(posedge clk);
    #1;
    if(high !== 0 || low !== 0)begin
        $display("reset fail high=%0d low=%0d",high,low);
        err = err + 1;
    end
    else begin
        $display("reset pass");
    end
    rst = 0;
    
    repeat(200) @(posedge clk);//after reset
    #1;
    check(1'b1);//rise
    check(1'b0);//fall

    if(err == 0)begin
        $display("all pass");
    end
    else begin
        $display("%0d fail",err);
    end
    $finish;
end
endmodule