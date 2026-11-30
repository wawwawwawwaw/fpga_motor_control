`timescale 1ns / 1ps

module main(
//fpga
input clk,rst,
//motor
input [2:0]hall,//0:u 1:v 2:w
//drv8302
input nfault,en_sw,
//btn
input btn_up, btn_down,

output en_gate,

output led_ready,
output [2:0]led_hall,

output [2:0]inh,//0:u 1:v 2:w
output [2:0]inl//0:u 1:v 2:w
    );
    
localparam PWM_N = 16'd2500;
localparam DEADTIME = 8'd100;
//localparam DUTY = 16'd1250;//for test
localparam VD = 16'd0;//for test
//localparam VQ = 16'd2500;//for test
localparam [15:0]STEP = PWM_N/30;

wire ready;
wire pwm_rst;

wire[15:0]theta;

wire signed[15:0]sin_th_val,cos_th_val;
wire signed[15:0]va,vb;

wire [15:0]duty_u,duty_v,duty_w;

wire rst_c,en_sw_c,nfault_c,btn_up_c,btn_down_c;
wire [2:0]hall_c;
wire signed[15:0]vq_mod;

input_syncdeb i_rst(.clk(clk),.sig_in(rst),.sig_out(rst_c));
input_syncdeb i_en_sw(.clk(clk),.sig_in(en_sw),.sig_out(en_sw_c));
input_syncdeb i_btn_up(.clk(clk),.sig_in(btn_up),.sig_out(btn_up_c));
input_syncdeb i_btn_down(.clk(clk),.sig_in(btn_down),.sig_out(btn_down_c));

sync_2ff i_nf(.clk(clk),.sig_in(nfault),.sig_out(nfault_c));

sync_2ff i_h0(.clk(clk),.sig_in(hall[0]),.sig_out(hall_c[0]));
sync_2ff i_h1(.clk(clk),.sig_in(hall[1]),.sig_out(hall_c[1]));
sync_2ff i_h2(.clk(clk),.sig_in(hall[2]),.sig_out(hall_c[2]));

assign led_ready = ready;
assign led_hall = hall_c;

hall_sensor hsensor(.clk(clk),.rst(rst_c),.hall(hall_c),.theta(theta));

drv8302_ctrl drv8302(.clk(clk),.rst(rst_c),.en_sw(en_sw_c),.nfault(nfault_c),.ready(ready),.en_gate(en_gate));

voltage_control vc(.clk(clk),.rst(rst_c),.btn_up(btn_up_c),.btn_down(btn_down_c),.step(STEP),.duty_max(PWM_N),.vq_out(vq_mod));

sin_mod smod(.clk(clk),.rst(rst_c),.theta(theta),.sin_out(sin_th_val),.cos_out(cos_th_val));

inv_park ipt(.clk(clk),.rst(rst_c),.vd(VD),.vq(vq_mod),.cos_th_val(cos_th_val),.sin_th_val(sin_th_val),.va(va),.vb(vb));

svpwm svpwmmd(.clk(clk),.rst(rst_c),.va(va),.vb(vb),.n(PWM_N),.duty_u(duty_u),.duty_v(duty_v),.duty_w(duty_w));

assign pwm_rst = rst_c | ~ready;

pwm_gen pwm_u(.clk(clk), .rst(pwm_rst),.n(PWM_N),.duty(duty_u),.deadtime(DEADTIME),.high(inh[0]),.low(inl[0]));
pwm_gen pwm_v(.clk(clk), .rst(pwm_rst),.n(PWM_N),.duty(duty_v),.deadtime(DEADTIME),.high(inh[1]),.low(inl[1]));
pwm_gen pwm_w(.clk(clk), .rst(pwm_rst),.n(PWM_N),.duty(duty_w),.deadtime(DEADTIME),.high(inh[2]),.low(inl[2]));

endmodule