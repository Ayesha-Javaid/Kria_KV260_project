// Copyright 1986-2022 Xilinx, Inc. All Rights Reserved.
// Copyright 2022-2025 Advanced Micro Devices, Inc. All Rights Reserved.
// --------------------------------------------------------------------------------
// Tool Version: Vivado v.2025.2 (win64) Build 6299465 Fri Nov 14 19:35:11 GMT 2025
// Date        : Tue Dec  8 15:19:46 2026
// Host        : EE-109744DT running 64-bit major release  (build 9200)
// Command     : write_verilog -force -mode funcsim
//               c:/Users/ayesha.javaid/kria_counter/kria_counter.gen/sources_1/bd/design_1/ip/design_1_pl_hello_0_0/design_1_pl_hello_0_0_sim_netlist.v
// Design      : design_1_pl_hello_0_0
// Purpose     : This verilog netlist is a functional simulation representation of the design and should not be modified
//               or synthesized. This netlist cannot be used for SDF annotated simulation.
// Device      : xck26-sfvc784-2LV-c
// --------------------------------------------------------------------------------
`timescale 1 ps / 1 ps

(* CHECK_LICENSE_TYPE = "design_1_pl_hello_0_0,pl_hello,{}" *) (* DowngradeIPIdentifiedWarnings = "yes" *) (* IP_DEFINITION_SOURCE = "module_ref" *) 
(* X_CORE_INFO = "pl_hello,Vivado 2025.2" *) 
(* NotValidForBitStream *)
module design_1_pl_hello_0_0
   (message);
  output [31:0]message;

  wire \<const0> ;
  wire \<const1> ;

  assign message[31] = \<const0> ;
  assign message[30] = \<const1> ;
  assign message[29] = \<const0> ;
  assign message[28] = \<const0> ;
  assign message[27] = \<const1> ;
  assign message[26] = \<const0> ;
  assign message[25] = \<const0> ;
  assign message[24] = \<const0> ;
  assign message[23] = \<const0> ;
  assign message[22] = \<const1> ;
  assign message[21] = \<const0> ;
  assign message[20] = \<const0> ;
  assign message[19] = \<const0> ;
  assign message[18] = \<const1> ;
  assign message[17] = \<const0> ;
  assign message[16] = \<const1> ;
  assign message[15] = \<const0> ;
  assign message[14] = \<const1> ;
  assign message[13] = \<const0> ;
  assign message[12] = \<const0> ;
  assign message[11] = \<const1> ;
  assign message[10] = \<const1> ;
  assign message[9] = \<const0> ;
  assign message[8] = \<const0> ;
  assign message[7] = \<const0> ;
  assign message[6] = \<const1> ;
  assign message[5] = \<const0> ;
  assign message[4] = \<const0> ;
  assign message[3] = \<const1> ;
  assign message[2] = \<const1> ;
  assign message[1] = \<const0> ;
  assign message[0] = \<const0> ;
  GND GND
       (.G(\<const0> ));
  VCC VCC
       (.P(\<const1> ));
endmodule
`ifndef GLBL
`define GLBL
`timescale  1 ps / 1 ps

module glbl ();

    parameter ROC_WIDTH = 100000;
    parameter TOC_WIDTH = 0;
    parameter GRES_WIDTH = 10000;
    parameter GRES_START = 10000;

//--------   STARTUP Globals --------------
    wire GSR;
    wire GTS;
    wire GWE;
    wire PRLD;
    wire GRESTORE;
    tri1 p_up_tmp;
    tri (weak1, strong0) PLL_LOCKG = p_up_tmp;

    wire PROGB_GLBL;
    wire CCLKO_GLBL;
    wire FCSBO_GLBL;
    wire [3:0] DO_GLBL;
    wire [3:0] DI_GLBL;
   
    reg GSR_int;
    reg GTS_int;
    reg PRLD_int;
    reg GRESTORE_int;

//--------   JTAG Globals --------------
    wire JTAG_TDO_GLBL;
    wire JTAG_TCK_GLBL;
    wire JTAG_TDI_GLBL;
    wire JTAG_TMS_GLBL;
    wire JTAG_TRST_GLBL;

    reg JTAG_CAPTURE_GLBL;
    reg JTAG_RESET_GLBL;
    reg JTAG_SHIFT_GLBL;
    reg JTAG_UPDATE_GLBL;
    reg JTAG_RUNTEST_GLBL;

    reg JTAG_SEL1_GLBL = 0;
    reg JTAG_SEL2_GLBL = 0 ;
    reg JTAG_SEL3_GLBL = 0;
    reg JTAG_SEL4_GLBL = 0;

    reg JTAG_USER_TDO1_GLBL = 1'bz;
    reg JTAG_USER_TDO2_GLBL = 1'bz;
    reg JTAG_USER_TDO3_GLBL = 1'bz;
    reg JTAG_USER_TDO4_GLBL = 1'bz;

    assign (strong1, weak0) GSR = GSR_int;
    assign (strong1, weak0) GTS = GTS_int;
    assign (weak1, weak0) PRLD = PRLD_int;
    assign (strong1, weak0) GRESTORE = GRESTORE_int;

    initial begin
	GSR_int = 1'b1;
	PRLD_int = 1'b1;
	#(ROC_WIDTH)
	GSR_int = 1'b0;
	PRLD_int = 1'b0;
    end

    initial begin
	GTS_int = 1'b1;
	#(TOC_WIDTH)
	GTS_int = 1'b0;
    end

    initial begin 
	GRESTORE_int = 1'b0;
	#(GRES_START);
	GRESTORE_int = 1'b1;
	#(GRES_WIDTH);
	GRESTORE_int = 1'b0;
    end

endmodule
`endif
