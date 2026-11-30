`timescale 1ns / 1ps

module drv8302_ctrl(
input clk,rst,en_sw,nfault,
output ready,
output reg en_gate = 1'b0
    );
localparam NFAULT_WAIT = 32'd1_200_000;
localparam ENGATE_MIN = 16'd10_000;

reg [1:0]state = 2'b00;
reg [31:0]cnt = 0;

always@(posedge clk) begin
    if(rst) begin
        en_gate<=0;
        cnt<=0;
        state<=0;
    end
    else begin
        case(state)
            2'b00:begin//off
                en_gate <= 0;
                if(cnt < ENGATE_MIN) begin
                    cnt <= cnt + 1;
                end
                else if(en_sw) begin
                    cnt<=0;
                    en_gate<=1;
                    state<=2'b01;
                end
                else begin
                end
            end
            2'b01:begin//wake
                if(!en_sw)begin
                    en_gate<=0;
                    cnt<=0;
                    state<=2'b00;
                end
                else if(cnt < NFAULT_WAIT) begin
                    cnt <= cnt + 1;
                end
                else if(nfault) begin
                    state<=2'b10;
                end
                else begin
                    en_gate <=0;
                    state<=2'b11;
                end
            end
            2'b10:begin//ready
                if(!nfault)begin
                    en_gate<=0;
                    cnt<=0;
                    state<=2'b11;
                end
                else if(!en_sw)begin
                    en_gate<=0;
                    cnt<=0;
                    state<=2'b00;
                end
            end
            2'b11:begin//fault
                en_gate<=0;
            end
            default: begin
            end
        endcase
    end
end

assign ready = (state == 2'b10);
endmodule
