`timescale 1ns / 1ps
/*
module pwm_gen(
input clk, rst,
input [15:0]n,
input [15:0]duty,
input [7:0]deadtime,
output high,low);

reg clk_out;
reg [26:0] temp;

always @(posedge clk) begin
    if(rst) begin
        temp<=0;
        clk_out<=0;
    end
    else begin
        if(temp < duty) begin
            temp<=temp+1;
            clk_out <=1;
        end
        else if(temp < n-1) begin
            temp<=temp+1;
            clk_out <=0;
        end
        else begin
            temp <= 0;
            clk_out <= 0;
        end
    end
end

pwm_deadtime result(.clk(clk),.rst(rst),.pwm_in(clk_out),.deadtime(deadtime),.high(high),.low(low));
*/
module pwm_gen(
input clk, rst,
input [15:0]n,
input [15:0]duty,
input [7:0]deadtime,
output high,low);

reg dir = 1;
wire clk_out;
reg [26:0] temp;

assign clk_out = (temp < duty);

always @(posedge clk) begin
    if(rst) begin
        temp <=0;
        dir <=1;
    end
    else if(dir) begin//rise
        temp <= temp + 1;
        if(temp >= n - 1) begin//before peak
            dir <= 0;//temp = n -> dir = 0
        end
    end
    else begin//fall//n
        temp <= temp - 1;
        if(temp <= 1) begin//at 1
            dir <= 1;
        end
    end
end

pwm_deadtime result(.clk(clk),.rst(rst),.pwm_in(clk_out),.deadtime(deadtime),.high(high),.low(low));
/*
always @ (negedge clk or negedge rst)begin  // usually clk is posedge.
    if (~rst) begin
        temp <= 0;
        clk_out <=0;
    end
    else begin
        if (temp < 49_999_999) begin
            temp <= temp + 1;
            clk_out <= 0;
        end
        else if (temp >= 49_999_999 && temp < 99_999_999) begin
            temp <= temp + 1;
            clk_out <= 1;
        end
        else begin
            temp <= 0;
            clk_out <= 0;
        end
    end
end
*/
endmodule