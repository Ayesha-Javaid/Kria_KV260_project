-- Copyright 1986-2022 Xilinx, Inc. All Rights Reserved.
-- Copyright 2022-2025 Advanced Micro Devices, Inc. All Rights Reserved.
-- --------------------------------------------------------------------------------
-- Tool Version: Vivado v.2025.2 (win64) Build 6299465 Fri Nov 14 19:35:11 GMT 2025
-- Date        : Tue Dec  8 15:19:46 2026
-- Host        : EE-109744DT running 64-bit major release  (build 9200)
-- Command     : write_vhdl -force -mode funcsim
--               c:/Users/ayesha.javaid/kria_counter/kria_counter.gen/sources_1/bd/design_1/ip/design_1_pl_hello_0_0/design_1_pl_hello_0_0_sim_netlist.vhdl
-- Design      : design_1_pl_hello_0_0
-- Purpose     : This VHDL netlist is a functional simulation representation of the design and should not be modified or
--               synthesized. This netlist cannot be used for SDF annotated simulation.
-- Device      : xck26-sfvc784-2LV-c
-- --------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
library UNISIM;
use UNISIM.VCOMPONENTS.ALL;
entity design_1_pl_hello_0_0 is
  port (
    message : out STD_LOGIC_VECTOR ( 31 downto 0 )
  );
  attribute NotValidForBitStream : boolean;
  attribute NotValidForBitStream of design_1_pl_hello_0_0 : entity is true;
  attribute CHECK_LICENSE_TYPE : string;
  attribute CHECK_LICENSE_TYPE of design_1_pl_hello_0_0 : entity is "design_1_pl_hello_0_0,pl_hello,{}";
  attribute DowngradeIPIdentifiedWarnings : string;
  attribute DowngradeIPIdentifiedWarnings of design_1_pl_hello_0_0 : entity is "yes";
  attribute IP_DEFINITION_SOURCE : string;
  attribute IP_DEFINITION_SOURCE of design_1_pl_hello_0_0 : entity is "module_ref";
  attribute X_CORE_INFO : string;
  attribute X_CORE_INFO of design_1_pl_hello_0_0 : entity is "pl_hello,Vivado 2025.2";
end design_1_pl_hello_0_0;

architecture STRUCTURE of design_1_pl_hello_0_0 is
  signal \<const0>\ : STD_LOGIC;
  signal \<const1>\ : STD_LOGIC;
begin
  message(31) <= \<const0>\;
  message(30) <= \<const1>\;
  message(29) <= \<const0>\;
  message(28) <= \<const0>\;
  message(27) <= \<const1>\;
  message(26) <= \<const0>\;
  message(25) <= \<const0>\;
  message(24) <= \<const0>\;
  message(23) <= \<const0>\;
  message(22) <= \<const1>\;
  message(21) <= \<const0>\;
  message(20) <= \<const0>\;
  message(19) <= \<const0>\;
  message(18) <= \<const1>\;
  message(17) <= \<const0>\;
  message(16) <= \<const1>\;
  message(15) <= \<const0>\;
  message(14) <= \<const1>\;
  message(13) <= \<const0>\;
  message(12) <= \<const0>\;
  message(11) <= \<const1>\;
  message(10) <= \<const1>\;
  message(9) <= \<const0>\;
  message(8) <= \<const0>\;
  message(7) <= \<const0>\;
  message(6) <= \<const1>\;
  message(5) <= \<const0>\;
  message(4) <= \<const0>\;
  message(3) <= \<const1>\;
  message(2) <= \<const1>\;
  message(1) <= \<const0>\;
  message(0) <= \<const0>\;
GND: unisim.vcomponents.GND
     port map (
      G => \<const0>\
    );
VCC: unisim.vcomponents.VCC
     port map (
      P => \<const1>\
    );
end STRUCTURE;
