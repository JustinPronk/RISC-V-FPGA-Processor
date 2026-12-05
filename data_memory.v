`define DATA_WIDTH 32

module data_memory #(
	parameter MEM_SIZE = 1024,
	parameter ADDR_WIDTH = $clog2(MEM_SIZE)
)(
	input wire i_clk,
	input wire i_we,
	input wire [3:0] i_be,
	input wire [`DATA_WIDTH-1:0] i_data,
	input wire [ADDR_WIDTH-1:0] i_addr,
	
	
	output wire [`DATA_WIDTH-1:0] o_data
);

	reg [`DATA_WIDTH-1:0] mem [0:MEM_SIZE-1];
	
	assign o_data = mem[i_addr];
	
	always @(posedge i_clk) begin
		if (i_we) begin
			if (i_be[0]) mem[i_addr][7:0]   <= i_data[7:0];
			if (i_be[1]) mem[i_addr][15:8]  <= i_data[15:8];
			if (i_be[2]) mem[i_addr][23:16] <= i_data[23:16];
			if (i_be[3]) mem[i_addr][31:24] <= i_data[31:24];
		end
	end


endmodule