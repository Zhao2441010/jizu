//时钟分频模块
module fenpin(clk,clk_out,out);
input clk,out;
output reg clk_out;
reg [31:0] count;
always@(posedge clk)
begin
	if(count==(2500000/out)-1)
	begin
		clk_out=~clk_out;
		count<=0;
	end
	else count<=count+1;
end
endmodule
