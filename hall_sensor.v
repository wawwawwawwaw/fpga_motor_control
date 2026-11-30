`timescale 1ns / 1ps
//v1(no interpolation)
/*
module hall_sensor(
input clk, rst,
input [2:0]hall,
output reg [15:0]theta
    );
    
localparam [2:0]H0 = 3'b001;//0-60
localparam [2:0]H1 = 3'b011;//60-120
localparam [2:0]H2 = 3'b010;//120-180
localparam [2:0]H3 = 3'b110;//180-240
localparam [2:0]H4 = 3'b100;//240~300
localparam [2:0]H5 = 3'b101;//300~360

always@(posedge clk) begin
    if(rst) begin
        theta<=0;
    end
    else begin
        case(hall)
            H0: theta <= 16'd3000;
            H1: theta <= 16'd0;
            H2: theta <= 16'd600;
            H3: theta <= 16'd1200;
            H4: theta <= 16'd1800;
            H5: theta <= 16'd2400;
            default:theta <= theta;
        endcase
    end
end
endmodule
*/

//v2(interpolation)

module hall_sensor(
input clk, rst,
input [2:0]hall,
output reg [15:0]theta
    );
localparam [2:0]H0 = 3'b001;//0-60
localparam [2:0]H1 = 3'b011;//60-120
localparam [2:0]H2 = 3'b010;//120-180
localparam [2:0]H3 = 3'b110;//180-240
localparam [2:0]H4 = 3'b100;//240~300
localparam [2:0]H5 = 3'b101;//300~360

reg[2:0]prev_hall;

reg [31:0]last_t;
reg[31:0]cnt;
reg[31:0]temp;//x600

reg[15:0]sectordeg;
reg[15:0]theta_in;

wire [15:0]theta_sum = sectordeg + theta_in + 16'd3300;

always@(posedge clk)begin
    case(hall)//current hall
            H0: sectordeg <= 16'd3000;
            H1: sectordeg <= 16'd0;
            H2: sectordeg <= 16'd600;
            H3: sectordeg <= 16'd1200;
            H4: sectordeg <= 16'd1800;
            H5: sectordeg <= 16'd2400;
            default:sectordeg <= sectordeg;
    endcase
end

always@(posedge clk)begin
    if(rst)begin
        theta <= 0;
        prev_hall <= 0;
        cnt<=0;
        last_t<=32'hFFFFFFFF;
        temp <=0;
        theta_in <= 0;
    end
    else begin
        prev_hall <= hall;
        theta <= (theta_sum>=16'd3600)?theta_sum-16'd3600:theta_sum;
        
        if(prev_hall != hall)begin//sector change
            last_t <= cnt;
            cnt <= 0;
            temp <= 0;
            theta_in <=0;
        end
        else begin//0-60
            cnt <= cnt+1;
            
            if(temp + 600 >= last_t)begin
                temp <=temp + 600-last_t;
                if(theta_in < 599)begin
                    theta_in <= theta_in + 1;
                end
            end
            else begin
                    temp <= temp + 600;
            end
        end
    end
end
endmodule