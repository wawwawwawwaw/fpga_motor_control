`timescale 1ns / 1ps

module pwm_deadtime(
input clk,rst,pwm_in,
input [7:0]deadtime,
output reg high,low
    );
    
reg pwm_prev;
reg [8:0]temp;

always@(posedge clk) begin
    if(rst) begin
        temp <=0;
        high <=0;
        low <=0;
    end
    else begin
        pwm_prev <= pwm_in;
        if(pwm_prev != pwm_in)begin
            temp <= 0;
            high <= 0;
            low <= 0;
        end
        else if(temp < deadtime)begin
            temp <= temp +1;
        end
        else begin
            high <= pwm_in;
            low <= ~pwm_in;
        end
    end
end
endmodule