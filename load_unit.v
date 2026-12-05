// Selects the addressed byte/halfword from a 32-bit memory word and
// sign- or zero-extends it.
//   lb  (000) sign-extend byte      lbu (100) zero-extend byte
//   lh  (001) sign-extend halfword  lhu (101) zero-extend halfword
//   lw  (010) whole word
// Misaligned halfword/word accesses are not supported (behaviour undefined).
module load_unit (
	input wire [2:0] i_funct3,
	input wire [1:0] i_offset,
	input wire [31:0] i_data,

	output reg [31:0] o_data
);

	wire [31:0] shifted = i_data >> {i_offset, 3'b000};

	always @(*) begin
		case (i_funct3)
			3'b000: o_data = {{24{shifted[7]}}, shifted[7:0]};
			3'b001: o_data = {{16{shifted[15]}}, shifted[15:0]};
			3'b100: o_data = {24'd0, shifted[7:0]};
			3'b101: o_data = {16'd0, shifted[15:0]};
			default: o_data = i_data;
		endcase
	end

endmodule
