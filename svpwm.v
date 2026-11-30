`timescale 1ns / 1ps

module svpwm(
input clk, rst,
input signed [15:0]va,vb,//va:x, vb:y
input [15:0]n,
output reg [15:0]duty_u,duty_v,duty_w
    );
localparam signed SQRT3 = 16'sd28378;// root 3 * 2^14

localparam [2:0]S0 = 3'b101;//0-60
localparam [2:0]S1 = 3'b111;//60-120
localparam [2:0]S2 = 3'b011;//120-180
localparam [2:0]S3 = 3'b010;//180-240
localparam [2:0]S4 = 3'b000;//240~300
localparam [2:0]S5 = 3'b100;//300~360

wire [2:0]sector_judge;
wire signed [31:0]sq3x14b = SQRT3 * va;//signed * signed
wire signed [31:0]sq3x = sq3x14b >>> 14;
wire signed [15:0]X,Y,Z;

reg [2:0]sector;//0-5 choose switch
reg signed [15:0]t1,t2;

wire signed [16:0]sum_t1t2_raw = t1+t2;//17bit
wire [15:0]sum_t1t2;

//assign sum_t1t2 = sum_t1t2_raw[15:0];//for test
assign sum_t1t2 = (sum_t1t2_raw > $signed({1'b0,n})) ? n:sum_t1t2_raw[15:0];
wire [15:0]t0 = n - sum_t1t2;
wire [15:0]t0_half = t0 >> 1;

assign sector_judge[0]=(vb >=0);//q1,q2 or q3,q4
assign sector_judge[1]=(vb >= sq3x);//1:left 0:right
assign sector_judge[2]=(vb >=-sq3x);//1:right 0:left

assign X = vb;
assign Y = (sq3x - vb) >>> 1;
assign Z = (sq3x + vb) >>> 1;

always@(posedge clk)begin
    if(rst) begin
        t1 <= 0;
        t2 <= 0;
        
        duty_u<=0;
        duty_v<=0;
        duty_w<=0;
        
        sector <= S0;
    end
    else begin
    sector <= sector_judge;
    case(sector_judge)
        S0: begin
            t1<=Y;
            t2<=X;
        end
        S1: begin
            t1<=Z;
            t2<=-Y;
        end
        S2: begin
            t1<=X;
            t2<=-Z;
        end
        S3: begin
            t1<=-Y;
            t2<=-X;
        end
        S4: begin
            t1<=-Z;
            t2<=Y;
        end
        S5: begin
            t1<=-X;
            t2<=Z;
        end
        default: begin
            t1<=Y;
            t2<=X;
        end
    endcase
    case(sector)
        S0: begin
            duty_u <= sum_t1t2 +t0_half;
            duty_v <= t2+t0_half;
            duty_w <= t0_half;
        end
        S1: begin
            duty_u <= t1+t0_half;
            duty_v <= sum_t1t2+t0_half;
            duty_w <= t0_half;
        end
        S2: begin
            duty_u <= t0_half;
            duty_v <= sum_t1t2+t0_half;
            duty_w <= t2+t0_half;
        end
        S3: begin
            duty_u <= t0_half;
            duty_v <= t1+t0_half;
            duty_w <= sum_t1t2+t0_half;
        end
        S4: begin
            duty_u <= t2+t0_half;
            duty_v <= t0_half;
            duty_w <= sum_t1t2 +t0_half;
        end
        S5: begin
            duty_u <= sum_t1t2 +t0_half;
            duty_v <= t0_half;
            duty_w <= t1+t0_half;
        end
        default: begin
            duty_u <= sum_t1t2 +t0_half;
            duty_v <= t2+t0_half;
            duty_w <= t0_half;
        end
    endcase
    end
end
endmodule