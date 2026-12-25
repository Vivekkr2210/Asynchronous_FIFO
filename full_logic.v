`timescale 1ns/1ps


module full_logic #(
	parameter ADDR_WIDTH = 3
) (
	input wire [ADDR_WIDTH:0] wgray_next,
	input wire [ADDR_WIDTH:0] rgray_sync,
	output wire full_next
);

	localparam PTR_WIDTH = ADDR_WIDTH + 1;
	wire [PTR_WIDTH-1:0] rgray_compare;

	assign rgray_compare = {~rgray_sync[PTR_WIDTH-1:PTR_WIDTH-2],rgray_sync[PTR_WIDTH-3:0]};

	assign full_next = (wgray_next == rgray_compare);

endmodule

