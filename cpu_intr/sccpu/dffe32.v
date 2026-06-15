//一个带使能端的32位寄存器模块，适用于需要控制数据更新的场合
module dffe32(d,clk,clrn,e,q);
input[31:0] d;
input clk,clrn,e;
output [31:0] q;
reg [31:0]q;
always @(negedge clrn or posedge clk)
if(clrn == 0)
	begin
		q<= 0;
	end
else begin
	if(e) q <= d;//只有在使能信号e为1时，才会在时钟上升沿将输入d的值锁存到输出q
end
endmodule