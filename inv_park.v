`timescale 1ns / 1ps
//inv_park - for svpwm va vb input rotate vd vq -> fixed va vb
//16bit -> -32768 ~ +32767
//(1.0 = 16384 = 2^14)
//sin(-1 ~ 1)
//1 arrow = pwm_n
module inv_park(
input clk, rst,
input signed [15:0]vd,vq,//rotate
input signed [15:0]sin_th_val,cos_th_val,

output reg signed [15:0]va,vb//fixed
    );
wire signed [31:0]temp_va,temp_vb;

assign temp_va = ((vd * cos_th_val)-(vq * sin_th_val))>>>14;//cal -> shift(divide 16384)
assign temp_vb = ((vd*sin_th_val)+(vq*cos_th_val))>>>14;

always@(posedge clk)begin
    if(rst) begin
        va<=0;
        vb<=0;
    end
    else begin
        va <=temp_va;
        vb<=temp_vb;
    end
end
endmodule