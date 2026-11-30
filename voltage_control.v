`timescale 1ns / 1ps
//voltage control by btn

module voltage_control(
input clk,rst,
input btn_up,btn_down,
input [15:0]step,duty_max,
output reg signed[15:0]vq_out
    );

reg prev_up,prev_down;

always@(posedge clk)begin
    if(rst) begin
        vq_out <= 0;
        prev_up<=0;
        prev_down<=0;
    end
    else begin
        prev_up <= btn_up;
        prev_down <= btn_down;
        
        if(!prev_up&&btn_up)begin
            if(duty_max < vq_out + step)begin
                vq_out <= duty_max;
            end
            else begin
            vq_out <= vq_out + step;
            end
        end
        else if(!prev_down&&btn_down)begin
            if(vq_out < step)begin
                vq_out <= 0;
            end
            else begin
            vq_out <= vq_out - step;
            end
        end
    end
end

endmodule