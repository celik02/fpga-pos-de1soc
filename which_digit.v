module which_digit(
	input clk,
	input x_pixel,
	input y_pixel,
	input value,
	output reg [899:0] digit_out
);

	reg   zero	[899:0];		reg   five	[899:0];		reg   NaN	[899:0];
	reg   one	[899:0];		reg   six	[899:0];
	reg   two	[899:0];		reg   seven	[899:0];
	reg   three	[899:0];		reg   eight	[899:0];
	reg   four 	[899:0];		reg   nine	[899:0];
	
	integer j=0;
	
	initial begin
			$readmemb("black0_b.tv",zero);
			$readmemb("black1_b.tv",one);
			$readmemb("black2_b.tv",two);
			$readmemb("black3_b.tv",three);
			$readmemb("black4_b.tv",four);
			$readmemb("black5_b.tv",five);
			$readmemb("black6_b.tv",six);
			$readmemb("black7_b.tv",seven);
			$readmemb("black8_b.tv",eight);
			$readmemb("black9_b.tv",nine);
			$readmemb("blackNaN_b.tv",NaN);
	end
	
	always @(posedge clk) begin
			case (value)
					4'b0000 :	for(j=0;j<900;j=j+1) digit_out[j] = zero[j];		//0
											
					4'b0001 :	for(j=0;j<900;j=j+1) digit_out[j] = one[j];		//1
											
					4'b0010 :	for(j=0;j<900;j=j+1) digit_out[j] = two[j];		//2
											
					4'b0011 :	for(j=0;j<900;j=j+1) digit_out[j] = three[j];	//3
					
					4'b0100 :	for(j=0;j<900;j=j+1) digit_out[j] = four[j];		//4
					
					4'b0101 :	for(j=0;j<900;j=j+1) digit_out[j] = five[j];		//5
											
					4'b0110 :	for(j=0;j<900;j=j+1) digit_out[j] = six[j];		//6
											
					4'b0111 :	for(j=0;j<900;j=j+1) digit_out[j] = seven[j];	//7
											
					4'b1000 :	for(j=0;j<900;j=j+1) digit_out[j] = eight[j];	//8
											
					4'b1001 :	for(j=0;j<900;j=j+1) digit_out[j] = nine[j];		//9
									
					4'b1111 :	for(j=0;j<900;j=j+1) digit_out[j] = NaN[j];		//NaN (Empty)
		endcase
	end
	
endmodule