module cpu_intr (clock,intr,resetn);
//分配管脚 
(*chip_pin="AF14"*)input clock;
(*chip_pin="AB12"*)input intr;//外部中断信号
(*chip_pin="AA14"*)input resetn;//外部中断
wire [31:0] inst,pc,aluout,memout;
wire inta;
wire [31:0] data;
wire wmem;
wire mem_clk,clk1;
fenpin fp1(clock,clk1,1);//周期0.1s
fenpin fp2(clock,mem_clk,2);//周期0.05s
sccpu_dataflow cpu(clk1,resetn,inst,memout,pc,wmem,aluout,data,intr,inta);
sci_intr imem (pc,inst);
scd_intr dmem (clk1,memout,data,aluout,wmem,mem_clk,mem_clk);
endmodule 
