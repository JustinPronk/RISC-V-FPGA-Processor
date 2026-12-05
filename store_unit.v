// Aligns store data into the correct byte lane(s) of a 32-bit word and
// generates the byte enables for data_memory.
//   sb (funct3 000): byte copied to all lanes, one enable set by addr[1:0]
//   sh (funct3 001): halfword copied to both halves, enables 0011 or 1100 by addr[1]
//   sw (funct3 010): whole word, all enables set
// Misaligned halfword/word accesses are not supported (behaviour undefined).
module store_unit (
	input wire [2:0] i_funct3,
	input wire [1:0] i_offset,
	input wire [31:0] i_data,

	output reg [31:0] o_data,
	output reg [3:0] o_be
);

	always @(*) begin
		case (i_funct3[1:0])
			2'b00: begin
				o_data = {4{i_data[7:0]}};
				o_be = 4'b0001 << i_offset;
			end
			2'b01: begin
				o_data = {2{i_data[15:0]}};
				o_be = i_offset[1] ? 4'b1100 : 4'b0011;
			end
			default: begin
				o_data = i_data;
				o_be = 4'b1111;
			end
		endcase
	end

endmodule
