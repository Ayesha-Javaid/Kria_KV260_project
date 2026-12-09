// Copyright 1986-2022 Xilinx, Inc. All Rights Reserved.
// Copyright 2022-2025 Advanced Micro Devices, Inc. All Rights Reserved.
// --------------------------------------------------------------------------------
// Tool Version: Vivado v.2025.2 (win64) Build 6299465 Fri Nov 14 19:35:11 GMT 2025
// Date        : Tue Dec  8 15:19:46 2026
// Host        : EE-109744DT running 64-bit major release  (build 9200)
// Command     : write_verilog -force -mode synth_stub
//               c:/Users/ayesha.javaid/kria_counter/kria_counter.gen/sources_1/bd/design_1/ip/design_1_pl_hello_0_0/design_1_pl_hello_0_0_stub.v
// Design      : design_1_pl_hello_0_0
// Purpose     : Stub declaration of top-level module interface
// Device      : xck26-sfvc784-2LV-c
// --------------------------------------------------------------------------------

// This empty module with port declaration file causes synthesis tools to infer a black box for IP.
// The synthesis directives are for Synopsys Synplify support to prevent IO buffer insertion.
// Please paste the declaration into a Verilog source file or add the file as an additional source.
(* CHECK_LICENSE_TYPE = "design_1_pl_hello_0_0,pl_hello,{}" *) (* CORE_GENERATION_INFO = "design_1_pl_hello_0_0,pl_hello,{x_ipProduct=Vivado 2025.2,x_ipVendor=xilinx.com,x_ipLibrary=module_ref,x_ipName=pl_hello,x_ipVersion=1.0,x_ipCoreRevision=1,x_ipLanguage=VERILOG,x_ipSimLanguage=MIXED}" *) (* DowngradeIPIdentifiedWarnings = "yes" *) 
(* IP_DEFINITION_SOURCE = "module_ref" *) (* X_CORE_INFO = "pl_hello,Vivado 2025.2" *) 
module design_1_pl_hello_0_0(message)
/* synthesis syn_black_box black_box_pad_pin="message[31:0]" */;
  output [31:0]message;
endmodule
