`timescale 1ns / 1ps

module tb_inv_park();

reg clk,rst;
reg signed [15:0]vd,vq;//dq input
reg signed [15:0]sin_th_val,cos_th_val;
wire signed [15:0]va,vb;//ab out
integer err;//fail count

inv_park ipt(.clk(clk),.rst(rst),.vd(vd),.vq(vq),.sin_th_val(sin_th_val),.cos_th_val(cos_th_val),.va(va),.vb(vb));

always #5 clk = ~clk;//10ns -> 100MHz

//input vd vq th_val -> compare ans va vb
task check(
    input signed[15:0]vd_in,
    input signed[15:0]vq_in,
    input signed[15:0]sin_th_val_in,
    input signed[15:0]cos_th_val_in,
    input signed[15:0]ans_va,
    input signed[15:0]ans_vb
);
begin
    vd = vd_in;
    vq = vq_in;
    sin_th_val = sin_th_val_in;
    cos_th_val = cos_th_val_in;
    
    @(posedge clk);
    #1;
    if(va !== ans_va || vb !== ans_vb)begin//check
        $display("fail vq=%0d sin=%0d cos=%0d va=%0d(ans %0d) vb=%0d(ans %0d)",vq_in,sin_th_val_in,cos_th_val_in,va,ans_va,vb,ans_vb);
        err = err + 1;
    end
    else begin
        $display("pass vq=%0d sin=%0d cos=%0d va=%0d vb=%0d",vq_in,sin_th_val_in,cos_th_val_in,va,vb);
    end
end
endtask

initial begin
    clk = 0;
    rst = 1;

    vd = 0;
    vq = 0;
    
    sin_th_val = 0;
    cos_th_val = 0;
    
    err = 0;
    
    //reset case
    @(posedge clk);
    #1;
    if(va !== 0 || vb !== 0)begin
        $display("reset fail va=%0d vb=%0d",va,vb);
        err = err + 1;
    end
    else begin
        $display("reset pass");
    end
    rst = 0;

    //check(vd, vq, sin, cos, ans_va, ans_vb)
    //normal case
    check(16'sd0, 16'sd750, 16'sd0, 16'sd16384, 16'sd0, 16'sd750);//0
    check(16'sd0, 16'sd750, 16'sd16384, 16'sd0, -16'sd750, 16'sd0);//90
    //edge case
    check(16'sd0, 16'sd2500, 16'sd16384, 16'sd0, -16'sd2500, 16'sd0);//max vq
    //minus case
    check(16'sd0, -16'sd750, 16'sd0, 16'sd16384, 16'sd0, -16'sd750);//minus vq

    if(err == 0)begin
        $display("all pass");
    end
    else begin
        $display("fail %0d",err);
    end
    $finish;
end
endmodule
