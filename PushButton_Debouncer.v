module PushButton_Debouncer(
	input clk,
	input PB,  
	output reg PB_state, 
	output PB_down,  
	output PB_up,
	output reg [3:0] PB_cnt
);

	
//	reg PB_sync_0;  always @(posedge clk) PB_sync_0 <= ~PB;  
	reg PB_sync_1;  always @(posedge clk) PB_sync_1 <= ~PB;

	
	
	
	initial begin
		PB_state = 0;
		PB_cnt = 0;
		PB_sync_1 = 0;
	end	
		
	wire PB_idle = (PB_state==PB_sync_1);
	wire PB_cnt_max = &PB_cnt;

	always @(posedge clk) begin
		if(PB_idle) PB_cnt = 0;
		else begin
			PB_cnt = PB_cnt + 4'b0001;
			if(PB_cnt_max) PB_state = ~PB_state;
		end
	end

	assign PB_down = ~PB_idle & PB_cnt_max & ~PB_state;
	assign PB_up   = ~PB_idle & PB_cnt_max &  PB_state;
endmodule