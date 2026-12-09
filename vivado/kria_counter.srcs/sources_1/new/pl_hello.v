`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/08/2026 03:07:01 PM
// Design Name: 
// Module Name: pl_hello
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////



module pl_hello (
    output wire [31:0] message
);

    // ASCII signature: HELL
    assign message = 32'h48454C4C;

endmodule

