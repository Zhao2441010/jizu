//CPU 数据通路模块，实现 MIPS 指令的取指、译码、执行、访存和写回流程。
module  sccpu_dataflow(clock, resetn, inst,mem,pc, wmem,alu,data,intr,inta);
input     [31:0]   inst,mem;//指令输入、内存数据输入
input         clock,resetn,intr;
output   [31:0]  pc,alu,data;//程序计数器、ALU结果、寄存器数据
output wmem,inta;// 内存写使能、中断应答信号

parameter EXC_BASE = 32'h00000008;

wire  [31:0] p4 , bpc, npc, adr, ra, alua, alub, res, alu_mem;
wire  [3:0] aluc;
wire  [4:0] reg_dest, wn;
wire  [1:0] pcsource;
wire  zero, wmem, wreg, regrt, m2reg, shift, aluimm, jal, sext, overflow;
wire  [31:0]  sa  =  {27'b0,inst[10:6]};
wire  [31:0]  offset  =  {imm[13:0],inst[15:0],1'b0,1'b0};
//对 MIPS 指令进行译码，生成控制信号（如wreg、m2reg、aluc）
sccu_dataflow cu  (inst[31:26] ,inst[25:21],inst[15:11], inst[5:0] , zero, wmem,wreg,regrt,m2reg, aluc, shift, aluimm,pcsource, jal, sext,
				intr,inta,overflow,sta,cause,exc,wsta,wcau,wepc,mtc0,mfc0,selpc);
wire   e  =  sext  &  inst[15];
wire   [15:0]       imm =  {16{e}};
wire  [31:0]       immediate  =  {imm,inst[15:0]};
dff32  ip  (next_pc,clock,resetn,pc);
cla32  pcplus4   (pc,32'h4,1'b0,p4);
cla32  br_adr     (p4,offset,1'b0, adr);
wire  [31:0]        jpc =  {p4[31:28],inst[25:0],1'b0,1'b0};
mux2x32  alu_b  (data, immediate,aluimm, alub) ;
mux2x32  alu_a  (ra,sa,shift,alua);
mux2x32  result   (alu,mem,m2reg,alu_mem);
mux2x32  link (alu_mem_c0,p4,jal,res);
mux2x5  reg_wn   (inst[15:11], inst[20: 16] , regrt, reg_dest);
assign wn = reg_dest   |   {5{jal}};                                 //ja1:  r31  <-- p4;
mux4x32  nextpc  (p4,adr,ra, jpc,pcsource,npc);
regfile  rf   (inst[25:21] ,inst[20:16] ,res,wn,wreg,clock,resetn,ra,data);
alu  al_unit   (alua,alub,aluc,alu, zero,overflow); 
//CPU模块新加的与异常或中断有关的电路：3个寄存器（Status、Cause、EPC）和7个多路器
wire exc,wsta,wcau,wepc,mtc0;
wire [31:0] sta,cau,epc,sta_in,cau_in,epc_in,sta_l1_a0,epc_l1_a0,cause,alu_mem_c0,next_pc;
wire [1:0]  mfc0,selpc;
dffe32  c0_Status(sta_in,clock,resetn,wsta,sta);// Status register，记录CPU运行状态
dffe32  c0_Cause  (cau_in,clock,resetn,wcau,cau);// Cause register，记录异常/中断类原因
dffe32  c0_EPC    (epc_in,clock,resetn,wepc,epc);// EPC register，保存异常发生时的PC值

mux2x32 sta_l1(sta_l1_a0,data,mtc0,sta_in);// for Status
mux2x32 sta_l2 ({4'h0,sta[31:4]},{sta[27:0],4'h0},exc,sta_l1_a0);
mux2x32 cau_l1(cause,data,mtc0,cau_in);// for Cause
mux2x32 epc_l1(epc_l1_a0,data,mtc0,epc_in);// for EPC
///EPC寄存器保存当前PC（异常时）或下一条指令PC（中断时）
mux2x32 epc_l2(pc,npc,inta,epc_l1_a0);//inta=1时保存npc（中断）
//异常处理入口地址选择（向量化跳转）
mux4x32 irq_pc(npc,epc,EXC_BASE,32'h0,selpc,next_pc);// for PC
//更新Status寄存器（软件写入或硬件自动更新）
mux4x32 fromc0(alu_mem,sta,cau,epc,mfc0,alu_mem_c0);  // for mfc0
endmodule
