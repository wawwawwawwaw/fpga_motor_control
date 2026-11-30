`timescale 1ns / 1ps

module tb_svpwm();

reg clk,rst;
reg [15:0]theta;
reg signed [15:0]vq;
reg [15:0]n;

wire signed [15:0]sin_th_val,cos_th_val;
wire signed [15:0]va,vb;
wire [15:0]duty_u,duty_v,duty_w;
wire duty_ok;

assign duty_ok = (duty_u <= n) && (duty_v <= n) && (duty_w <= n);

integer err;//fail count

//sin_mod -> inv_park -> svpwm
sin_mod smod(.clk(clk),.rst(rst),.theta(theta),.sin_out(sin_th_val),.cos_out(cos_th_val));
inv_park ipt(.clk(clk),.rst(rst),.vd(16'sd0),.vq(vq),.sin_th_val(sin_th_val),.cos_th_val(cos_th_val),.va(va),.vb(vb));
svpwm svpwmmd(.clk(clk),.rst(rst),.va(va),.vb(vb),.n(n),.duty_u(duty_u),.duty_v(duty_v),.duty_w(duty_w));

always #5 clk = ~clk;//10ns -> 100MHz


task iter_theta(input signed[15:0]vq_in);
begin
    vq = vq_in;
    theta = 0;
    repeat(3600)begin
        repeat(4) @(posedge clk);//1+1+2 = 4
        #1;
        if(!duty_ok)begin
            $display("fail vq=%0d theta=%0d duty=%0d,%0d,%0d",vq,theta,duty_u,duty_v,duty_w);
            err = err + 1;
        end
        theta = theta + 1;//next
    end
    $display("iter theta vq=%0d pass",vq_in);
end
endtask

initial begin
    clk = 0;
    rst = 1;
    theta = 0;
    vq = 0;
    n = 16'd2500;
    err = 0;

    //reset case
    @(posedge clk);
    #1;
    if(duty_u !== 0 || duty_v !== 0 || duty_w !== 0)begin
        $display("reset fail duty=%0d,%0d,%0d",duty_u,duty_v,duty_w);
        err = err + 1;
    end
    else begin
        $display("reset pass");
    end
    rst = 0;

    //normal case(50%)
    iter_theta(16'sd1250);
    //edge case(100%)
    iter_theta(16'sd2500);

    if(err == 0)begin
        $display("all pass");
    end
    else begin
        $display("%0d fail",err);
    end
    $finish;
end
endmodule