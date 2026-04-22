module VGA_SYNC(RESET,CLOCK_50, x_pixel, y_pixel, VGA_HS,VGA_VS);  
  input CLOCK_50;                  
  input RESET;
  output reg VGA_HS, VGA_VS;
//  output  [7:0] VGA_R,VGA_G,VGA_B;
  output reg [10:0] x_pixel, y_pixel; // give out current pixel position.
  
    //horizontal parameters
    parameter H_Display = 640;                        // Horizontal Display Area Pixel Length
    parameter H_BP = 48;                              // Horizontal Back  Porch Length
    parameter H_FP = 16;                              // HOrizontal Front Porch Length
    parameter H_Low = 96 ;                            // Horizontal Sync  Pulse Length
    parameter H_Total = 800;                          // 640+16+96+48=800
    //vertical parameters
    parameter V_Display = 480;                        // Vertical Display Area Pixel Length
    parameter V_BP = 33;                              // vertical Back  Porch Length
    parameter V_FP = 10;                              // vertical Front Porch Length
    parameter V_Low =  2;                             // vertical Sync  Pulse Length
    parameter V_Total = 525;                          // 480+33+10+2=525
    
	 
  // to keep track of the horizontal and vertical ends.
  reg [10:0] counter_x=11'b000_0000_0000;
  reg [10:0] counter_y=11'b000_0000_0000; 
  reg CLOCK_25 = 0;
  always @(posedge CLOCK_50)
    begin
      CLOCK_25 <= !CLOCK_25;
    end
  // counters counter_x and counter_y
  always @(posedge CLOCK_25)
    begin
      if(RESET==0) 
        begin
          counter_x <=0;
          counter_y <=0;
        end
      else if(counter_x ==  799)
        begin
          counter_x <= 0;
          if (counter_y == V_Total-1) counter_y<= 0; //when frame finishes RESET the counter
          else counter_y<= counter_y+11'b000_0000_0001;
        end
      else 
        counter_x <= counter_x +11'b000_0000_0001;    
    end
	 
    // VGA_HS 
  always @(posedge CLOCK_25)
    begin
      if(RESET == 0) VGA_HS <= 0;
      else if(counter_x ==0 ) VGA_HS <=0;
      else if(counter_x == H_Low ) VGA_HS <=1; // >= Hosync && counter_x < horiz_line_divider
    end
    //VGA_VS
  always @(posedge CLOCK_25)
    begin
      if(RESET==0) VGA_VS <= 0;
      else if(counter_y ==0) VGA_VS <=0;
      else if (counter_y == V_Low) VGA_VS <=1;
    end
    
  // where the pixel is
  always @(posedge CLOCK_25)
    begin 
      if((counter_x > (H_Low + H_BP)) && (counter_x< (H_Total- H_FP)))
        x_pixel <= counter_x- H_BP - H_Low ;
      else
        x_pixel <= 0;
    end
    
  always @(posedge CLOCK_25)
    begin
      if((counter_y > (V_BP + V_Low)) && (counter_y < (V_Total-V_FP)))
        y_pixel <= counter_y - V_BP - V_Low;
      else 
        y_pixel <=0;
    end
//	 
//  initial
//    begin
//		  $readmemh("gor.tv",image);
//    end
//	assign		VGA_R = image[x_pixel*3+ y_pixel*1920-1];
//	assign		VGA_G = image[x_pixel*3+ y_pixel*1920 ];
//	assign		VGA_B = image[x_pixel*3+ y_pixel*1920+1];
//	 
	 
endmodule 


//TESTBENCH

`timescale 1ns/1ns
module VGA_SYNC_tb();
  reg RESET,CLOCK_50;
  wire VGA_HS, VGA_VS;
  wire [7:0] VGA_R,VGA_G,VGA_B;
  wire [10:0] x_pixel, y_pixel;
  VGA_SYNC u1(RESET,CLOCK_50, x_pixel, y_pixel, VGA_HS,VGA_VS,VGA_R,VGA_G,VGA_B);  
initial
begin
RESET=1;
CLOCK_50=0;
#1000000;

end
    always begin
      #10  CLOCK_50 <=!CLOCK_50; 
      end
endmodule









