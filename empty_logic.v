`timescale 1ns/1ps


module empty_logic #(
	parameter ADDR_WIDTH = 3
) (
	input wire [ADDR_WIDTH:0] rgray_next,
	input wire [ADDR_WIDTH:0] wgray_sync,
	output wire empty_next
);




	assign empty_next = (rgray_next == wgray_sync);

endmodule

