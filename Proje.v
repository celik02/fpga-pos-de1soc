module Proje(

	//////////// CLOCK //////////
	input                   	CLOCK_50,
	input				[9:0]			SW,
	input				[3:0]			KEY,
	//////////// VGA //////////
	output			reg [7:0]	VGA_R,
	output			reg [7:0]	VGA_G,
	output			reg [7:0]	VGA_B,
	output							VGA_HS,
	output							VGA_VS,
	output			reg			VGA_CLK,
	output			reg [9:0]	LEDR,
	output			reg [6:0]	HEX0,
	output			reg [6:0]	HEX1
);
	wire [10:0] x_pixel, y_pixel;
	reg RESET = 1'b1;
	wire [19:0] addr;
   wire [7:0] out_data;
   wire [19:0] addr_2;
   wire [7:0] out_data_2;
	wire [19:0] addr_3;
   wire [7:0] out_data_3;
   wire [19:0] addr_4;
   wire [7:0] out_data_4;
	reg write = 0;
	
	//new defined (M.Ali)///////////////
	reg [9:0] item_posx, item_posy;
	reg [3:0] item_index;
	reg clk_4hz;
	integer i=0, tick=0, j=0, k=0, m=0, n=0;
	integer summation=0;
	wire [3:0] nav_shop_keys, nav_cart_keys, digit_keys, barc_keys, CART, SHOP;
	reg [3:0] value_digitbox [33:0];	
				//from 0000 to 1001(9)		: represents digits
				//1111							: represents emptiness					
				//remaining combinations	: represents nothing (maybe emptiness)
	reg [9:0] item_price [11:0];
	reg qty = 0, is_exist = 1;
	reg [3:0] delay_it = 4'b0;
	
	reg   zero	[899:0];		reg   five	[899:0];		reg   NaN	[899:0];
	reg   one	[899:0];		reg   six	[899:0];
	reg   two	[899:0];		reg   seven	[899:0];
	reg   three	[899:0];		reg   eight	[899:0];
	reg   four 	[899:0];		reg   nine	[899:0];
	
	reg  box00_num [899:0];	reg  box12_num [899:0];
	reg  box01_num [899:0];	reg  box13_num [899:0];
	reg  box02_num [899:0];	reg  box14_num [899:0];
	reg  box03_num [899:0];	reg  box15_num [899:0];
	reg  box04_num [899:0];	reg  box16_num [899:0];
	reg  box05_num [899:0];	reg  box17_num [899:0];
	reg  box06_num [899:0];	reg  box18_num [899:0];
	reg  box07_num [899:0];	reg  box19_num [899:0];
	reg  box08_num [899:0];	reg  box20_num [899:0];
	reg  box09_num [899:0];	reg  box21_num [899:0];
	reg  box10_num [899:0];
	reg  box11_num [899:0];
	
	reg	[11:0] barc_avail_item = 12'b1111_1111_1111;
	wire	[11:0] item_highlight;
	
	reg [1:0] remaining_warning = 2'b11;
	reg not_allowed = 0;
	////////////////////////////////////
	
	//new defined (M.Ali)//////////////////////////////////////////////////////////////////////
	//posx
	parameter box00_posx = 470;	parameter box12_posx = 520;	parameter box24_posx = 200;
	parameter box01_posx = 470;	parameter box13_posx = 410;	parameter box25_posx = 300;
	parameter box02_posx = 470;	parameter box14_posx = 460;	parameter box26_posx =   0;
	parameter box03_posx = 470;	parameter box15_posx = 510;	parameter box27_posx = 100;
	parameter box04_posx = 470;	parameter box16_posx = 560;	parameter box28_posx = 200;
	parameter box05_posx = 470;	parameter box17_posx =  10;	parameter box29_posx = 300;
	parameter box06_posx = 590;	parameter box18_posx =  60;	parameter box30_posx =   0;
	parameter box07_posx = 590;	parameter box19_posx = 110;	parameter box31_posx = 100;
	parameter box08_posx = 590;	parameter box20_posx = 160;	parameter box32_posx = 200;
	parameter box09_posx = 590;	parameter box21_posx = 470;	parameter box33_posx = 300;
	parameter box10_posx = 590;	parameter box22_posx =   0;
	parameter box11_posx = 590;	parameter box23_posx = 100;
	//posy
	parameter box00_posy =  70;	parameter box12_posy = 345;	parameter box24_posy =  60;
	parameter box01_posy = 114;	parameter box13_posy = 420;	parameter box25_posy =  60;
	parameter box02_posy = 158;	parameter box14_posy = 420;	parameter box26_posy = 200;
	parameter box03_posy = 202;	parameter box15_posy = 420;	parameter box27_posy = 200;
	parameter box04_posy = 246;	parameter box16_posy = 420;	parameter box28_posy = 200;
	parameter box05_posy = 290;	parameter box17_posy =  10;	parameter box29_posy = 200;
	parameter box06_posy =  70;	parameter box18_posy =  10;	parameter box30_posy = 340;
	parameter box07_posy = 114;	parameter box19_posy =  10;	parameter box31_posy = 340;
	parameter box08_posy = 158;	parameter box20_posy =  10;	parameter box32_posy = 340;
	parameter box09_posy = 202;	parameter box21_posy =  10;	parameter box33_posy = 340;
	parameter box10_posy = 246;	parameter box22_posy =  60;
	parameter box11_posy = 290;	parameter box23_posy =  60;
	//barcode (may be each digit can be defined seperately for better analysis)
//	parameter item00_barc = 3124;	parameter item04_barc = 3133;	parameter item08_barc = 2421;
//	parameter item01_barc = 4132;	parameter item05_barc = 3214;	parameter item09_barc = 3211;
//	parameter item02_barc = 4133;	parameter item06_barc = 1341;	parameter item10_barc = 2433;
//	parameter item03_barc = 3121;	parameter item07_barc = 2122;	parameter item11_barc = 1234;
	////////////////////////////////////////////////////////////////////////////////////////////
	
	initial
		begin
			VGA_CLK = 0;
			LEDR[9:0] = 10'b11_0000_0000;
			VGA_R = 8'b0000_0000;
			VGA_G = 8'b0000_0000;
			VGA_B = 8'b0000_0000;
			
			//new defined (M.Ali)//////////
			
			//item_posx = 470;
			//item_posy = 70;
			item_index = 0;
			value_digitbox[12] = 4'b0110;
			//////////////////////////////
			
			//new defined (M.Ali)//////////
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
			//////////////////////////////
			item_price[0] = 250;	item_price[4] = 100;	item_price[8] = 150;
			item_price[1] =  50;	item_price[5] = 995;	item_price[9] = 100;
			item_price[2] =  75;	item_price[6] =  75;	item_price[10] = 100;
			item_price[3] = 200;	item_price[7] = 125;	item_price[11] = 100;
		end
		
	always @(posedge CLOCK_50) begin
			VGA_CLK <= !VGA_CLK;
			
			//new defined (M.Ali)//////////
			if(tick == 12500000) begin
				tick = 0;
				clk_4hz = !clk_4hz;
			end
			tick = tick + 1;
			//////////////////////////////
	end
	
	VGA_SYNC u14(RESET, CLOCK_50, x_pixel, y_pixel, VGA_HS, VGA_VS);
	
	single_port_ram ins1(addr, CLOCK_50, data_in, write, out_data); 
	assign addr = (x_pixel<641 && y_pixel<121 && x_pixel>0 && y_pixel>0)? (x_pixel-1) + (y_pixel-1)*640: 1'b0;

	single_port_ram_2 ins2(addr_2, CLOCK_50, data_in, write, out_data_2); 
	assign addr_2 = (x_pixel<641 && y_pixel<241 && x_pixel>0 && y_pixel>120)? (x_pixel-1) + (y_pixel-121)*640: 1'b0;
	
	single_port_ram_3 ins3(addr_3, CLOCK_50, data_in, write, out_data_3); 
	assign addr_3 = (x_pixel<641 && y_pixel<361 && x_pixel>0 && y_pixel>240)? (x_pixel-1) + (y_pixel-241)*640: 1'b0;

	single_port_ram_4 ins4(addr_4, CLOCK_50, data_in, write, out_data_4); 
	assign addr_4 = (x_pixel<641 && y_pixel<481 && x_pixel>0 && y_pixel>360)? (x_pixel-1) + (y_pixel-361)*640: 1'b0;
	
//	assign barc_keys = !SW[1] & !SW[2] & !qty & !delay_it & (n<4) & !KEY;
	assign barc_keys[3] = !SW[1] & !SW[2] & !qty & !delay_it & (n<4) & !KEY[3];
	assign barc_keys[2] = !SW[1] & !SW[2] & !qty & !delay_it & (n<4) & !KEY[2];
	assign barc_keys[1] = !SW[1] & !SW[2] & !qty & !delay_it & (n<4) & !KEY[1];
	assign barc_keys[0] = !SW[1] & !SW[2] & !qty & !delay_it & (n<4) & !KEY[0];
	
//	assign item_highlight = !SW[1] & !SW[2] & barc_avail_item & !qty;
	assign item_highlight[11] = !SW[1] & !SW[2] & barc_avail_item[11] & !qty;
	assign item_highlight[10] = !SW[1] & !SW[2] & barc_avail_item[10] & !qty;
	assign item_highlight[ 9] = !SW[1] & !SW[2] & barc_avail_item[ 9] & !qty;
	assign item_highlight[ 8] = !SW[1] & !SW[2] & barc_avail_item[ 8] & !qty;
	assign item_highlight[ 7] = !SW[1] & !SW[2] & barc_avail_item[ 7] & !qty;
	assign item_highlight[ 6] = !SW[1] & !SW[2] & barc_avail_item[ 6] & !qty;
	assign item_highlight[ 5] = !SW[1] & !SW[2] & barc_avail_item[ 5] & !qty;
	assign item_highlight[ 4] = !SW[1] & !SW[2] & barc_avail_item[ 4] & !qty;
	assign item_highlight[ 3] = !SW[1] & !SW[2] & barc_avail_item[ 3] & !qty;
	assign item_highlight[ 2] = !SW[1] & !SW[2] & barc_avail_item[ 2] & !qty;
	assign item_highlight[ 1] = !SW[1] & !SW[2] & barc_avail_item[ 1] & !qty;
	assign item_highlight[ 0] = !SW[1] & !SW[2] & barc_avail_item[ 0] & !qty;
	
//	assign digit_keys = !KEY & qty;
	assign digit_keys[3] = !KEY[3] & qty;
	assign digit_keys[2] = !KEY[2] & qty;
	assign digit_keys[1] = !KEY[1] & qty;
	assign digit_keys[0] = !KEY[0] & qty;
	
	assign CART = SW[2] & !qty & !delay_it;
	assign SHOP = SW[1] & !SW[2] & !qty & !delay_it;
	
//	assign nav_shop_keys = SHOP & !KEY;
	assign nav_shop_keys[3] = SHOP & !KEY[3];
	assign nav_shop_keys[2] = SHOP & !KEY[2];
	assign nav_shop_keys[1] = SHOP & !KEY[1];
	assign nav_shop_keys[0] = SHOP & !KEY[0];
	
//	assign nav_cart_keys = CART & !KEY;
	assign nav_cart_keys[3] = CART & !KEY[3];
	assign nav_cart_keys[2] = CART & !KEY[2];
	assign nav_cart_keys[1] = CART & !KEY[1];
	assign nav_cart_keys[0] = CART & !KEY[0];
	
	always@(posedge CLOCK_50) begin
	//PICTURE PART************************************************************************************************************
			if(x_pixel>0 && y_pixel>0 && x_pixel<641 && y_pixel<121) begin
					VGA_R[7:5] <= out_data[7:5];
					VGA_G[6:5] <= out_data[3:2] ;
					VGA_B[6] <= out_data[0] * (!not_allowed || remaining_warning[1]);
					VGA_B[7] <= out_data[1] * (!not_allowed || remaining_warning[1]);
					VGA_G[7] <= out_data[4] * (!not_allowed || remaining_warning[1]);
			end
			else if(x_pixel>0 && y_pixel>120 && x_pixel<641 && y_pixel<241) begin
					VGA_R[7:5] <= out_data_2[7:5];
					VGA_G[6:5] <= out_data_2[3:2] ;
					VGA_B[6] <= out_data_2[0] * (!not_allowed || remaining_warning[1]);
					VGA_B[7] <= out_data_2[1] * (!not_allowed || remaining_warning[1]);
					VGA_G[7] <= out_data_2[4] * (!not_allowed || remaining_warning[1]);
			end
			else if(x_pixel>0 && y_pixel>240 && x_pixel<641 && y_pixel<361) begin
					VGA_R[7:5] <= out_data_3[7:5];
					VGA_G[6:5] <= out_data_3[3:2] ;
					VGA_B[6] <= out_data_3[0] * (!not_allowed || remaining_warning[1]);
					VGA_B[7] <= out_data_3[1] * (!not_allowed || remaining_warning[1]);
					VGA_G[7] <= out_data_3[4] * (!not_allowed || remaining_warning[1]);
			end
			else if(x_pixel>0 && y_pixel>360 && x_pixel<641 && y_pixel<481) begin
					VGA_R[7:5] <= out_data_4[7:5];
					VGA_G[6:5] <= out_data_4[3:2] ;
					VGA_B[6] <= out_data_4[0] * (!not_allowed || remaining_warning[1]);
					VGA_B[7] <= out_data_4[1] * (!not_allowed || remaining_warning[1]);
					VGA_G[7] <= out_data_4[4] * (!not_allowed || remaining_warning[1]);
			end
			else if(x_pixel>640 && y_pixel>480) begin
					VGA_R[7:5] <= 3'b000;
					VGA_G[7:5] <= 3'b000;
					VGA_B[7:6] <= 2'b00;
			end
			
	//Highlight PART***********************************************************************************************************
			if(item_highlight[0] && ((x_pixel>box22_posx && y_pixel>box22_posy && x_pixel<100+box22_posx+1 && y_pixel<140+box22_posy+1) && 
					  !(x_pixel>box22_posx+10 && y_pixel>box22_posy+10 && x_pixel<90+box22_posx+1 && y_pixel<130+box22_posy+1)))
					  VGA_R[7:5] <= 3'b111;
					  
			if(item_highlight[1] && ((x_pixel>box23_posx && y_pixel>box23_posy && x_pixel<100+box23_posx+1 && y_pixel<140+box23_posy+1) && 
					  !(x_pixel>box23_posx+10 && y_pixel>box23_posy+10 && x_pixel<90+box23_posx+1 && y_pixel<130+box23_posy+1)))
					  VGA_R[7:5] <= 3'b111;
					  
			if(item_highlight[2] && ((x_pixel>box24_posx && y_pixel>box24_posy && x_pixel<100+box24_posx+1 && y_pixel<140+box24_posy+1) && 
					  !(x_pixel>box24_posx+10 && y_pixel>box24_posy+10 && x_pixel<90+box24_posx+1 && y_pixel<130+box24_posy+1)))
					  VGA_R[7:5] <= 3'b111;
					  
			if(item_highlight[3] && ((x_pixel>box25_posx && y_pixel>box25_posy && x_pixel<100+box25_posx+1 && y_pixel<140+box25_posy+1) && 
					  !(x_pixel>box25_posx+10 && y_pixel>box25_posy+10 && x_pixel<90+box25_posx+1 && y_pixel<130+box25_posy+1)))
					  VGA_R[7:5] <= 3'b111;
					  
			if(item_highlight[4] && ((x_pixel>box26_posx && y_pixel>box26_posy && x_pixel<100+box26_posx+1 && y_pixel<140+box26_posy+1) && 
					  !(x_pixel>box26_posx+10 && y_pixel>box26_posy+10 && x_pixel<90+box26_posx+1 && y_pixel<130+box26_posy+1)))
					  VGA_R[7:5] <= 3'b111;
					  
			if(item_highlight[5] && ((x_pixel>box27_posx && y_pixel>box27_posy && x_pixel<100+box27_posx+1 && y_pixel<140+box27_posy+1) && 
					  !(x_pixel>box27_posx+10 && y_pixel>box27_posy+10 && x_pixel<90+box27_posx+1 && y_pixel<130+box27_posy+1)))
					  VGA_R[7:5] <= 3'b111;
					  
			if(item_highlight[6] && ((x_pixel>box28_posx && y_pixel>box28_posy && x_pixel<100+box28_posx+1 && y_pixel<140+box28_posy+1) && 
					  !(x_pixel>box28_posx+10 && y_pixel>box28_posy+10 && x_pixel<90+box28_posx+1 && y_pixel<130+box28_posy+1)))
					  VGA_R[7:5] <= 3'b111;
					  
			if(item_highlight[7] && ((x_pixel>box29_posx && y_pixel>box29_posy && x_pixel<100+box29_posx+1 && y_pixel<140+box29_posy+1) && 
					  !(x_pixel>box29_posx+10 && y_pixel>box29_posy+10 && x_pixel<90+box29_posx+1 && y_pixel<130+box29_posy+1)))
					  VGA_R[7:5] <= 3'b111;
					  
			if(item_highlight[8] && ((x_pixel>box30_posx && y_pixel>box30_posy && x_pixel<100+box30_posx+1 && y_pixel<140+box30_posy+1) && 
					  !(x_pixel>box30_posx+10 && y_pixel>box30_posy+10 && x_pixel<90+box30_posx+1 && y_pixel<130+box30_posy+1)))
					  VGA_R[7:5] <= 3'b111;
					  
			if(item_highlight[9] && ((x_pixel>box31_posx && y_pixel>box31_posy && x_pixel<100+box31_posx+1 && y_pixel<140+box31_posy+1) && 
					  !(x_pixel>box31_posx+10 && y_pixel>box31_posy+10 && x_pixel<90+box31_posx+1 && y_pixel<130+box31_posy+1)))
					  VGA_R[7:5] <= 3'b111;
					  
			if(item_highlight[10] && ((x_pixel>box32_posx && y_pixel>box32_posy && x_pixel<100+box32_posx+1 && y_pixel<140+box32_posy+1) && 
					  !(x_pixel>box32_posx+10 && y_pixel>box32_posy+10 && x_pixel<90+box32_posx+1 && y_pixel<130+box32_posy+1)))
					  VGA_R[7:5] <= 3'b111;
					  
			if(item_highlight[11] && ((x_pixel>box33_posx && y_pixel>box33_posy && x_pixel<100+box33_posx+1 && y_pixel<140+box33_posy+1) && 
					  !(x_pixel>box33_posx+10 && y_pixel>box33_posy+10 && x_pixel<90+box33_posx+1 && y_pixel<130+box33_posy+1)))
					  VGA_R[7:5] <= 3'b111;
					  
					  
	//NAVIGATE PART************************************************************************************************************
			 if(qty) begin
					if((x_pixel>470 && y_pixel>10 && x_pixel<511 && y_pixel<51) &&
					  !(x_pixel>475 && y_pixel>15 && x_pixel<506 && y_pixel<46)) begin
							VGA_R[7:5] <= 3'b111;
							VGA_G[7:5] <= 3'b000;
							VGA_B[7:6] <= 2'b00;
					end
//					else begin
//							VGA_R[7:5] <= 3'b000;
//							VGA_G[7:5] <= 3'b000;
//							VGA_B[7:6] <= 2'b00;
//					end
			end
			if(CART) begin
					if((x_pixel>item_posx && y_pixel>item_posy && x_pixel<40+item_posx+1 && y_pixel<40+item_posy+1) &&
					  !(x_pixel>item_posx+5 && y_pixel>item_posy+5 && x_pixel<35+item_posx+1 && y_pixel<35+item_posy+1)) begin
							VGA_R[7:5] <= 3'b111;
							VGA_G[7:5] <= 3'b000;
							VGA_B[7:6] <= 2'b00;
					end
//					else begin
//							VGA_R[7:5] <= 3'b000;
//							VGA_G[7:5] <= 3'b000;
//							VGA_B[7:6] <= 2'b00;
//					end
			end
			if (SHOP || qty) begin
					if((x_pixel>item_posx && y_pixel>item_posy && x_pixel<100+item_posx+1 && y_pixel<140+item_posy+1) && 
					  !(x_pixel>item_posx+10 && y_pixel>item_posy+10 && x_pixel<90+item_posx+1 && y_pixel<130+item_posy+1)) begin
							VGA_G[7:5] <= 3'b000;
							if(qty) begin VGA_R[7:5] <= 3'b000; VGA_B[7:6] <= 2'b11; end
							else begin VGA_R[7:5] <= 3'b111; VGA_B[7:6] <= 2'b00; end
					end
//					else begin
//							VGA_R[7:5] <= 3'b000;
//							VGA_G[7:5] <= 3'b000;
//							VGA_B[7:6] <= 2'b00;
//					end
			end
//			else begin
//					VGA_R <= 8'b0000_0000;
//					VGA_G <= 8'b0000_0000;
//					VGA_B <= 8'b0000_0000;
//			end
	
	//DIGIT BOX PART************************************************************************************************************
		//CART
			if(x_pixel>box00_posx+5 && y_pixel>box00_posy+5 && x_pixel<35+box00_posx+1 && y_pixel<35+box00_posy+1) begin
				VGA_R[7] <= box00_num [x_pixel-box00_posx-6 + 30*(y_pixel-box00_posy-6)];
				VGA_G[7] <= box00_num [x_pixel-box00_posx-6 + 30*(y_pixel-box00_posy-6)];
				VGA_B[7] <= box00_num [x_pixel-box00_posx-6 + 30*(y_pixel-box00_posy-6)];
			end
			
			if(x_pixel>box01_posx+5 && y_pixel>box01_posy+5 && x_pixel<35+box01_posx+1 && y_pixel<35+box01_posy+1) begin
				VGA_R[7] <= box01_num [x_pixel-box01_posx-6 + 30*(y_pixel-box01_posy-6)];
				VGA_G[7] <= box01_num [x_pixel-box01_posx-6 + 30*(y_pixel-box01_posy-6)];
				VGA_B[7] <= box01_num [x_pixel-box01_posx-6 + 30*(y_pixel-box01_posy-6)];
			end
			
			if(x_pixel>box02_posx+5 && y_pixel>box02_posy+5 && x_pixel<35+box02_posx+1 && y_pixel<35+box02_posy+1) begin
				VGA_R[7] <= box02_num [x_pixel-box02_posx-6 + 30*(y_pixel-box02_posy-6)];
				VGA_G[7] <= box02_num [x_pixel-box02_posx-6 + 30*(y_pixel-box02_posy-6)];
				VGA_B[7] <= box02_num [x_pixel-box02_posx-6 + 30*(y_pixel-box02_posy-6)];
			end
			
			if(x_pixel>box03_posx+5 && y_pixel>box03_posy+5 && x_pixel<35+box03_posx+1 && y_pixel<35+box03_posy+1) begin
				VGA_R[7] <= box03_num [x_pixel-box03_posx-6 + 30*(y_pixel-box03_posy-6)];
				VGA_G[7] <= box03_num [x_pixel-box03_posx-6 + 30*(y_pixel-box03_posy-6)];
				VGA_B[7] <= box03_num [x_pixel-box03_posx-6 + 30*(y_pixel-box03_posy-6)];
			end
			
			if(x_pixel>box04_posx+5 && y_pixel>box04_posy+5 && x_pixel<35+box04_posx+1 && y_pixel<35+box04_posy+1) begin
				VGA_R[7] <= box04_num [x_pixel-box04_posx-6 + 30*(y_pixel-box04_posy-6)];
				VGA_G[7] <= box04_num [x_pixel-box04_posx-6 + 30*(y_pixel-box04_posy-6)];
				VGA_B[7] <= box04_num [x_pixel-box04_posx-6 + 30*(y_pixel-box04_posy-6)];
			end
			
			if(x_pixel>box05_posx+5 && y_pixel>box05_posy+5 && x_pixel<35+box05_posx+1 && y_pixel<35+box05_posy+1) begin
				VGA_R[7] <= box05_num [x_pixel-box05_posx-6 + 30*(y_pixel-box05_posy-6)];
				VGA_G[7] <= box05_num [x_pixel-box05_posx-6 + 30*(y_pixel-box05_posy-6)];
				VGA_B[7] <= box05_num [x_pixel-box05_posx-6 + 30*(y_pixel-box05_posy-6)];
			end
			
			if(x_pixel>box06_posx+5 && y_pixel>box06_posy+5 && x_pixel<35+box06_posx+1 && y_pixel<35+box06_posy+1) begin
				VGA_R[7] <= box06_num [x_pixel-box06_posx-6 + 30*(y_pixel-box06_posy-6)];
				VGA_G[7] <= box06_num [x_pixel-box06_posx-6 + 30*(y_pixel-box06_posy-6)];
				VGA_B[7] <= box06_num [x_pixel-box06_posx-6 + 30*(y_pixel-box06_posy-6)];
			end
			
			if(x_pixel>box07_posx+5 && y_pixel>box07_posy+5 && x_pixel<35+box07_posx+1 && y_pixel<35+box07_posy+1) begin
				VGA_R[7] <= box07_num [x_pixel-box07_posx-6 + 30*(y_pixel-box07_posy-6)];
				VGA_G[7] <= box07_num [x_pixel-box07_posx-6 + 30*(y_pixel-box07_posy-6)];
				VGA_B[7] <= box07_num [x_pixel-box07_posx-6 + 30*(y_pixel-box07_posy-6)];
			end
			
			if(x_pixel>box08_posx+5 && y_pixel>box08_posy+5 && x_pixel<35+box08_posx+1 && y_pixel<35+box08_posy+1) begin
				VGA_R[7] <= box08_num [x_pixel-box08_posx-6 + 30*(y_pixel-box08_posy-6)];
				VGA_G[7] <= box08_num [x_pixel-box08_posx-6 + 30*(y_pixel-box08_posy-6)];
				VGA_B[7] <= box08_num [x_pixel-box08_posx-6 + 30*(y_pixel-box08_posy-6)];
			end
			
			if(x_pixel>box09_posx+5 && y_pixel>box09_posy+5 && x_pixel<35+box09_posx+1 && y_pixel<35+box09_posy+1) begin
				VGA_R[7] <= box09_num [x_pixel-box09_posx-6 + 30*(y_pixel-box09_posy-6)];
				VGA_G[7] <= box09_num [x_pixel-box09_posx-6 + 30*(y_pixel-box09_posy-6)];
				VGA_B[7] <= box09_num [x_pixel-box09_posx-6 + 30*(y_pixel-box09_posy-6)];
			end
			
			if(x_pixel>box10_posx+5 && y_pixel>box10_posy+5 && x_pixel<35+box10_posx+1 && y_pixel<35+box10_posy+1) begin
				VGA_R[7] <= box10_num [x_pixel-box10_posx-6 + 30*(y_pixel-box10_posy-6)];
				VGA_G[7] <= box10_num [x_pixel-box10_posx-6 + 30*(y_pixel-box10_posy-6)];
				VGA_B[7] <= box10_num [x_pixel-box10_posx-6 + 30*(y_pixel-box10_posy-6)];
			end
			
			if(x_pixel>box11_posx+5 && y_pixel>box11_posy+5 && x_pixel<35+box11_posx+1 && y_pixel<35+box11_posy+1) begin
				VGA_R[7] <= box11_num [x_pixel-box11_posx-6 + 30*(y_pixel-box11_posy-6)];
				VGA_G[7] <= box11_num [x_pixel-box11_posx-6 + 30*(y_pixel-box11_posy-6)];
				VGA_B[7] <= box11_num [x_pixel-box11_posx-6 + 30*(y_pixel-box11_posy-6)];
			end
			
		//Remaining
			if(x_pixel>box12_posx+5 && y_pixel>box12_posy+5 && x_pixel<35+box12_posx+1 && y_pixel<35+box12_posy+1) begin
				VGA_R[7] <= box12_num [x_pixel-box12_posx-6 + 30*(y_pixel-box12_posy-6)];
				VGA_G[7] <= box12_num [x_pixel-box12_posx-6 + 30*(y_pixel-box12_posy-6)] * remaining_warning[1];
				VGA_B[7] <= box12_num [x_pixel-box12_posx-6 + 30*(y_pixel-box12_posy-6)] * remaining_warning[1];
			end
			
		//Summation
			if(x_pixel>box13_posx+5 && y_pixel>box13_posy+5 && x_pixel<35+box13_posx+1 && y_pixel<35+box13_posy+1) begin
				VGA_R[7] <= box13_num [x_pixel-box13_posx-6 + 30*(y_pixel-box13_posy-6)];
				VGA_G[7] <= box13_num [x_pixel-box13_posx-6 + 30*(y_pixel-box13_posy-6)];
				VGA_B[7] <= box13_num [x_pixel-box13_posx-6 + 30*(y_pixel-box13_posy-6)];
			end
			
			if(x_pixel>box14_posx+5 && y_pixel>box14_posy+5 && x_pixel<35+box14_posx+1 && y_pixel<35+box14_posy+1) begin
				VGA_R[7] <= box14_num [x_pixel-box14_posx-6 + 30*(y_pixel-box14_posy-6)];
				VGA_G[7] <= box14_num [x_pixel-box14_posx-6 + 30*(y_pixel-box14_posy-6)];
				VGA_B[7] <= box14_num [x_pixel-box14_posx-6 + 30*(y_pixel-box14_posy-6)];
			end
			
			if(x_pixel>box15_posx+5 && y_pixel>box15_posy+5 && x_pixel<35+box15_posx+1 && y_pixel<35+box15_posy+1) begin
				VGA_R[7] <= box15_num [x_pixel-box15_posx-6 + 30*(y_pixel-box15_posy-6)];
				VGA_G[7] <= box15_num [x_pixel-box15_posx-6 + 30*(y_pixel-box15_posy-6)];
				VGA_B[7] <= box15_num [x_pixel-box15_posx-6 + 30*(y_pixel-box15_posy-6)];
			end
			
			if(x_pixel>box16_posx+5 && y_pixel>box16_posy+5 && x_pixel<35+box16_posx+1 && y_pixel<35+box16_posy+1) begin
				VGA_R[7] <= box16_num [x_pixel-box16_posx-6 + 30*(y_pixel-box16_posy-6)];
				VGA_G[7] <= box16_num [x_pixel-box16_posx-6 + 30*(y_pixel-box16_posy-6)];
				VGA_B[7] <= box16_num [x_pixel-box16_posx-6 + 30*(y_pixel-box16_posy-6)];
			end
			
		//Barcode
			if(x_pixel>box17_posx+5 && y_pixel>box17_posy+5 && x_pixel<35+box17_posx+1 && y_pixel<35+box17_posy+1) begin
				VGA_R[7] <= box17_num [x_pixel-box17_posx-6 + 30*(y_pixel-box17_posy-6)];
				VGA_G[7] <= box17_num [x_pixel-box17_posx-6 + 30*(y_pixel-box17_posy-6)] * is_exist;
				VGA_B[7] <= box17_num [x_pixel-box17_posx-6 + 30*(y_pixel-box17_posy-6)] * is_exist;
			end
			
			if(x_pixel>box18_posx+5 && y_pixel>box18_posy+5 && x_pixel<35+box18_posx+1 && y_pixel<35+box18_posy+1) begin
				VGA_R[7] <= box18_num [x_pixel-box18_posx-6 + 30*(y_pixel-box18_posy-6)];
				VGA_G[7] <= box18_num [x_pixel-box18_posx-6 + 30*(y_pixel-box18_posy-6)] * is_exist;
				VGA_B[7] <= box18_num [x_pixel-box18_posx-6 + 30*(y_pixel-box18_posy-6)] * is_exist;
			end
			
			if(x_pixel>box19_posx+5 && y_pixel>box19_posy+5 && x_pixel<35+box19_posx+1 && y_pixel<35+box19_posy+1) begin
				VGA_R[7] <= box19_num [x_pixel-box19_posx-6 + 30*(y_pixel-box19_posy-6)];
				VGA_G[7] <= box19_num [x_pixel-box19_posx-6 + 30*(y_pixel-box19_posy-6)] * is_exist;
				VGA_B[7] <= box19_num [x_pixel-box19_posx-6 + 30*(y_pixel-box19_posy-6)] * is_exist;
			end
			
			if(x_pixel>box20_posx+5 && y_pixel>box20_posy+5 && x_pixel<35+box20_posx+1 && y_pixel<35+box20_posy+1) begin
				VGA_R[7] <= box20_num [x_pixel-box20_posx-6 + 30*(y_pixel-box20_posy-6)];
				VGA_G[7] <= box20_num [x_pixel-box20_posx-6 + 30*(y_pixel-box20_posy-6)] * is_exist;
				VGA_B[7] <= box20_num [x_pixel-box20_posx-6 + 30*(y_pixel-box20_posy-6)] * is_exist;
			end
		
		//Quantity
			if(x_pixel>box21_posx+5 && y_pixel>box21_posy+5 && x_pixel<35+box21_posx+1 && y_pixel<35+box21_posy+1) begin
				VGA_R[7] <= box21_num [x_pixel-box21_posx-6 + 30*(y_pixel-box21_posy-6)];
				VGA_G[7] <= box21_num [x_pixel-box21_posx-6 + 30*(y_pixel-box21_posy-6)];
				VGA_B[7] <= box21_num [x_pixel-box21_posx-6 + 30*(y_pixel-box21_posy-6)];
			end
			
	end
	
	always @(posedge clk_4hz) begin
				
				if(summation==0) value_digitbox[12] = 4'b0110;
				
				if(!qty || value_digitbox[12] || value_digitbox[item_index])
					case(digit_keys) //qty ***************************************************************************
						4'b0001:	begin 
										if(value_digitbox[item_index]==0) value_digitbox[12] = value_digitbox[12] - 1;
										value_digitbox[item_index] = 4'b0001;
										value_digitbox[21] = 4'b0001;
										qty = 0;
									end	
						4'b0010:	begin 
										if(value_digitbox[item_index]==0) value_digitbox[12] = value_digitbox[12] - 1;
										value_digitbox[item_index] = 4'b0010;
										value_digitbox[21] = 4'b0010;
										qty = 0;
									end	
						4'b0100:	begin 
										if(value_digitbox[item_index]==0) value_digitbox[12] = value_digitbox[12] - 1;
										value_digitbox[item_index] = 4'b0011;
										value_digitbox[21] = 4'b0011;
										qty = 0;
									end	
						4'b1000:	begin
										if(value_digitbox[item_index]==0) value_digitbox[12] = value_digitbox[12] - 1;
										value_digitbox[item_index] = 4'b0100;
										value_digitbox[21] = 4'b0100;
										qty = 0;
									end	
					endcase
				
				if(!delay_it) begin //delay *************************************************************************
					if(qty) begin 
						value_digitbox[21] = 4'b1111; 
						n=0; 
					end
					is_exist = 1; 
					not_allowed = 0;  
				end
				else if(delay_it)
					delay_it = delay_it+1;
				 
				//summation     ****************************************************************************************
				value_digitbox[13] = summation/1000;
				value_digitbox[14] = summation/100 - 10*(summation/1000);
				value_digitbox[15] = summation/10 - 10*(summation/100);
				value_digitbox[16] = summation%10;
				
				if((!KEY[1]&&!KEY[0])||SW[0]) begin //RESET ************************************************************
					for(j=0;j<33;j=j+1) value_digitbox[j] = 0;
					item_index = 0;
					n=0;
					is_exist=1;
					value_digitbox[12] = 4'b0110;
					value_digitbox[17] = 4'b0000;
					value_digitbox[18] = 4'b0000;
					value_digitbox[19] = 4'b0000;
					value_digitbox[20] = 4'b0000;
					LEDR[0] = 1'b1;
				end
				else if(SW[2]) begin //cart *********************************************************************
						n=0;
						value_digitbox[17] = 4'b0000;
						value_digitbox[18] = 4'b0000;
						value_digitbox[19] = 4'b0000;
						value_digitbox[20] = 4'b0000;
						case(nav_cart_keys) //SW[2] & !qty & !delay_it
							4'b0001:	begin 
											item_index = (item_index+11)%12;
										end	//up
							4'b0010:	begin 
											item_index = (item_index+1)%12;
										end	//down
							4'b0100:	begin 
											item_index = (item_index+6)%12; 
										end	//left
							4'b1000:	begin 
											item_index = (item_index+6)%12;
										end	//right
							4'b1100:	begin
											if(value_digitbox[item_index]) begin
												value_digitbox[item_index] = 4'b0;
												value_digitbox[12] = value_digitbox[12] + 1;
											end
										end
						endcase
						
						item_posx = 470;
						item_posy = 70;
						for (i = 0;i<item_index;i = i+1) begin
								item_posy = item_posy + 44;
								if ((i+1)%6 == 0 && i>0) begin
										item_posx = item_posx + 120;
										item_posy = 70;
								end
						end
						LEDR[2:0] = 3'b100;
				end
				else if(SW[1] || qty) begin //shop ***************************************************************************
						n=0;
						value_digitbox[17] = 4'b0000;
						value_digitbox[18] = 4'b0000;
						value_digitbox[19] = 4'b0000;
						value_digitbox[20] = 4'b0000;
						case(nav_shop_keys) //SW[1] & !SW[2] & !qty & !delay_it
							4'b0001:	begin 
											item_index = (item_index+8)%12;
										end	//up
							4'b0010:	begin 
											item_index = (item_index+4)%12;
										end	//down
							4'b0100:	begin 
											item_index = (item_index+11)%12; 
										end	//left
							4'b1000:	begin 
											item_index = (item_index+1)%12;
										end	//right
							4'b1100:	begin 
											if(value_digitbox[12] || value_digitbox[item_index]) qty = 1; 
											else not_allowed = 1;
											delay_it = 4'b1100; //8*0.25 = 2 sn
										end
						endcase
						
						item_posx = 0;
						item_posy = 60;
						for(i = 0;i<item_index; i = i+1) begin
						
								item_posx = item_posx+100;
								
								if ((i+1)%4 == 0 && i>2) begin
										item_posy = item_posy + 140;
										item_posx = 0;
								end
								
						end
						LEDR[2:0] = 3'b010;
				end
				else begin //!SW[1] & !SW[2] ***************************************************************************
						case(barc_keys) //!SW[1] & !SW[2] & !qty & !delay_it & (n<4)
							4'b0001:	begin 
											value_digitbox[17+n] = 4'b0001;
											delay_it = 4'b1110;
											n=n+1;
										end	
							4'b0010:	begin 
											value_digitbox[17+n] = 4'b0010;
											delay_it = 4'b1110;
											n=n+1;
										end	
							4'b0100:	begin 
											value_digitbox[17+n] = 4'b0011;
											delay_it = 4'b1110;
											n=n+1;
										end	
							4'b1000:	begin 
											value_digitbox[17+n] = 4'b0100;
											delay_it = 4'b1110;
											n=n+1;
										end	
						endcase
						
						if(n>3 && !delay_it) begin
								
								case({value_digitbox[17],value_digitbox[18],value_digitbox[19],value_digitbox[20]})
										16'b0011_0001_0010_0100:	begin //3124
																				item_index = 4'd0;
																				is_exist = 1;
																				if(value_digitbox[12] || value_digitbox[item_index]) qty=1;
																				else begin not_allowed = 1; delay_it = 4'b1100; end
																			end
										16'b0100_0001_0011_0010:	begin //4132
																				item_index = 4'd1;
																				is_exist = 1;
																				if(value_digitbox[12] || value_digitbox[item_index]) qty=1;
																				else begin not_allowed = 1; delay_it = 4'b1100; end
																			end
										16'b0100_0001_0011_0011:	begin //4133
																				item_index = 4'd2;
																				is_exist = 1;
																				if(value_digitbox[12] || value_digitbox[item_index]) qty=1;
																				else begin not_allowed = 1; delay_it = 4'b1100; end
																			end
										16'b0011_0001_0010_0001:	begin //3121
																				item_index = 4'd3;
																				is_exist = 1;
																				if(value_digitbox[12] || value_digitbox[item_index]) qty=1;
																				else begin not_allowed = 1; delay_it = 4'b1100; end
																			end
										16'b0011_0001_0011_0011:	begin //3133
																				item_index = 4'd4;
																				is_exist = 1;
																				if(value_digitbox[12] || value_digitbox[item_index]) qty=1;
																				else begin not_allowed = 1; delay_it = 4'b1100; end
																			end
										16'b0011_0010_0001_0100:	begin //3214
																				item_index = 4'd5;
																				is_exist = 1;
																				if(value_digitbox[12] || value_digitbox[item_index]) qty=1;
																				else begin not_allowed = 1; delay_it = 4'b1100; end
																			end
										16'b0001_0011_0100_0001:	begin //1341
																				item_index = 4'd6;
																				is_exist = 1;
																				if(value_digitbox[12] || value_digitbox[item_index]) qty=1;
																				else begin not_allowed = 1; delay_it = 4'b1100; end
																			end
										16'b0010_0001_0010_0010:	begin //2122
																				item_index = 4'd7;
																				is_exist = 1;
																				if(value_digitbox[12] || value_digitbox[item_index]) qty=1;
																				else begin not_allowed = 1; delay_it = 4'b1100; end
																			end
										16'b0010_0100_0010_0001:	begin //2421
																				item_index = 4'd8;
																				is_exist = 1;
																				if(value_digitbox[12] || value_digitbox[item_index]) qty=1;
																				else begin not_allowed = 1; delay_it = 4'b1100; end
																			end
										16'b0011_0010_0001_0001:	begin //3211
																				item_index = 4'd9;
																				is_exist = 1;
																				if(value_digitbox[12] || value_digitbox[item_index]) qty=1;
																				else begin not_allowed = 1; delay_it = 4'b1100; end
																			end
										16'b0010_0100_0011_0011:	begin //2433
																				item_index = 4'd10;
																				is_exist = 1;
																				if(value_digitbox[12] || value_digitbox[item_index]) qty=1;
																				else begin not_allowed = 1; delay_it = 4'b1100; end
																			end
										16'b0001_0010_0011_0100:	begin //1234
																				item_index = 4'd11;
																				is_exist = 1;
																				if(value_digitbox[12] || value_digitbox[item_index]) qty=1;
																				else begin not_allowed = 1; delay_it = 4'b1100; end
																			end
										default:							begin
																				is_exist = 0;
																				qty=0;
																				not_allowed = 0;
																				value_digitbox[17] = 0;
																				value_digitbox[18] = 0;
																				value_digitbox[19] = 0;
																				value_digitbox[20] = 0;
																			end
								endcase
								n=0;
						end
						
						if(n<4) value_digitbox[17+n] = 4'b1111; //print blank at relevant digitbox
						LEDR[2:0] = 3'b000;
				end
	end
	
	
	always @(posedge CLOCK_50) begin		
			case(value_digitbox[17])
				4'b1111:	begin
								barc_avail_item = 12'b1111_1111_1111;
							end
				4'b0001:	begin
								barc_avail_item = 12'b1000_0100_0000;
							end
				4'b0010:	begin
								barc_avail_item = 12'b0101_1000_0000;
							end
				4'b0011:	begin
								barc_avail_item = 12'b0010_0011_1001;
							end
				4'b0100:	begin
								barc_avail_item = 12'b0000_0000_0110;
							end
			endcase
			case(value_digitbox[18])
				4'b0001:	begin
								barc_avail_item = barc_avail_item & 12'b0000_1001_1111;
							end
				4'b0010:	begin
								barc_avail_item = barc_avail_item & 12'b1010_0010_0000;
							end
				4'b0011:	begin
								barc_avail_item = barc_avail_item & 12'b0000_0100_0000;
							end
				4'b0100:	begin
								barc_avail_item = barc_avail_item & 12'b0101_0000_0000;
							end
			endcase
			case(value_digitbox[19])
				4'b0001:	begin
								barc_avail_item = barc_avail_item & 12'b0010_0010_0000;
							end
				4'b0010:	begin
								barc_avail_item = barc_avail_item & 12'b0001_1000_1001;
							end
				4'b0011:	begin
								barc_avail_item = barc_avail_item & 12'b1100_0001_0110;
							end
				4'b0100:	begin
								barc_avail_item = barc_avail_item & 12'b0000_0100_0000;
							end
			endcase
//			case(value_digitbox[20])
//				4'b0001:	begin
//								barc_avail_item[11:0] = 12'b0000_0010_0001;
//							end
//				4'b0010:	begin
//								barc_avail_item[11:0] = 12'b0000_0001_1010;
//							end
//				4'b0011:	begin
//								barc_avail_item[11:0] = 12'b1001_1100_0100;
//							end
//				4'b0100:	begin
//								barc_avail_item[11:0] = 12'b0110_0000_0000;
//							end
//			endcase
	end
	
	always @(value_digitbox) begin
				summation = 0;
				for(m=0;m<12;m=m+1)
					summation = summation + value_digitbox[m]*item_price[m];
	end
	
	always @(posedge clk_4hz)
			if (value_digitbox[12]==0) remaining_warning = remaining_warning + 1;
			else remaining_warning = 2'b11;
	
	always @(value_digitbox[0]) begin
		case (value_digitbox[0])
					4'b0000 :	for(j=0;j<900;j=j+1) box00_num[j] = zero[j];		//0
											
					4'b0001 :	for(j=0;j<900;j=j+1) box00_num[j] = one[j];		//1
											
					4'b0010 :	for(j=0;j<900;j=j+1) box00_num[j] = two[j];		//2
											
					4'b0011 :	for(j=0;j<900;j=j+1) box00_num[j] = three[j];	//3
					
					4'b0100 :	for(j=0;j<900;j=j+1) box00_num[j] = four[j];		//4
		endcase
	end
	always @(value_digitbox[1]) begin
		case (value_digitbox[1])
					4'b0000 :	for(j=0;j<900;j=j+1) box01_num[j] = zero[j];		//0
											
					4'b0001 :	for(j=0;j<900;j=j+1) box01_num[j] = one[j];		//1
											
					4'b0010 :	for(j=0;j<900;j=j+1) box01_num[j] = two[j];		//2
											
					4'b0011 :	for(j=0;j<900;j=j+1) box01_num[j] = three[j];	//3
					
					4'b0100 :	for(j=0;j<900;j=j+1) box01_num[j] = four[j];		//4
		endcase
	end
	always @(value_digitbox[2]) begin
		case (value_digitbox[2])
					4'b0000 :	for(j=0;j<900;j=j+1) box02_num[j] = zero[j];		//0
											
					4'b0001 :	for(j=0;j<900;j=j+1) box02_num[j] = one[j];		//1
											
					4'b0010 :	for(j=0;j<900;j=j+1) box02_num[j] = two[j];		//2
											
					4'b0011 :	for(j=0;j<900;j=j+1) box02_num[j] = three[j];	//3
					
					4'b0100 :	for(j=0;j<900;j=j+1) box02_num[j] = four[j];		//4
		endcase
	end
	always @(value_digitbox[3]) begin
		case (value_digitbox[3])
					4'b0000 :	for(j=0;j<900;j=j+1) box03_num[j] = zero[j];		//0
											
					4'b0001 :	for(j=0;j<900;j=j+1) box03_num[j] = one[j];		//1
											
					4'b0010 :	for(j=0;j<900;j=j+1) box03_num[j] = two[j];		//2
											
					4'b0011 :	for(j=0;j<900;j=j+1) box03_num[j] = three[j];	//3
					
					4'b0100 :	for(j=0;j<900;j=j+1) box03_num[j] = four[j];		//4
		endcase
	end
	always @(value_digitbox[4]) begin
		case (value_digitbox[4])
					4'b0000 :	for(j=0;j<900;j=j+1) box04_num[j] = zero[j];		//0
											
					4'b0001 :	for(j=0;j<900;j=j+1) box04_num[j] = one[j];		//1
											
					4'b0010 :	for(j=0;j<900;j=j+1) box04_num[j] = two[j];		//2
											
					4'b0011 :	for(j=0;j<900;j=j+1) box04_num[j] = three[j];	//3
					
					4'b0100 :	for(j=0;j<900;j=j+1) box04_num[j] = four[j];		//4
		endcase
	end
	always @(value_digitbox[5]) begin
		case (value_digitbox[5])
					4'b0000 :	for(j=0;j<900;j=j+1) box05_num[j] = zero[j];		//0
											
					4'b0001 :	for(j=0;j<900;j=j+1) box05_num[j] = one[j];		//1
											
					4'b0010 :	for(j=0;j<900;j=j+1) box05_num[j] = two[j];		//2
											
					4'b0011 :	for(j=0;j<900;j=j+1) box05_num[j] = three[j];	//3
					
					4'b0100 :	for(j=0;j<900;j=j+1) box05_num[j] = four[j];		//4
		endcase
	end
	always @(value_digitbox[6]) begin
		case (value_digitbox[6])
					4'b0000 :	for(j=0;j<900;j=j+1) box06_num[j] = zero[j];		//0
											
					4'b0001 :	for(j=0;j<900;j=j+1) box06_num[j] = one[j];		//1
											
					4'b0010 :	for(j=0;j<900;j=j+1) box06_num[j] = two[j];		//2
											
					4'b0011 :	for(j=0;j<900;j=j+1) box06_num[j] = three[j];	//3
					
					4'b0100 :	for(j=0;j<900;j=j+1) box06_num[j] = four[j];		//4
		endcase
	end
	always @(value_digitbox[7]) begin
		case (value_digitbox[7])
					4'b0000 :	for(j=0;j<900;j=j+1) box07_num[j] = zero[j];		//0
											
					4'b0001 :	for(j=0;j<900;j=j+1) box07_num[j] = one[j];		//1
											
					4'b0010 :	for(j=0;j<900;j=j+1) box07_num[j] = two[j];		//2
											
					4'b0011 :	for(j=0;j<900;j=j+1) box07_num[j] = three[j];	//3
					
					4'b0100 :	for(j=0;j<900;j=j+1) box07_num[j] = four[j];		//4
		endcase
	end
	always @(value_digitbox[8]) begin
		case (value_digitbox[8])
					4'b0000 :	for(j=0;j<900;j=j+1) box08_num[j] = zero[j];		//0
											
					4'b0001 :	for(j=0;j<900;j=j+1) box08_num[j] = one[j];		//1
											
					4'b0010 :	for(j=0;j<900;j=j+1) box08_num[j] = two[j];		//2
											
					4'b0011 :	for(j=0;j<900;j=j+1) box08_num[j] = three[j];	//3
					
					4'b0100 :	for(j=0;j<900;j=j+1) box08_num[j] = four[j];		//4
		endcase
	end
	always @(value_digitbox[9]) begin
		case (value_digitbox[9])
					4'b0000 :	for(j=0;j<900;j=j+1) box09_num[j] = zero[j];		//0
											
					4'b0001 :	for(j=0;j<900;j=j+1) box09_num[j] = one[j];		//1
											
					4'b0010 :	for(j=0;j<900;j=j+1) box09_num[j] = two[j];		//2
											
					4'b0011 :	for(j=0;j<900;j=j+1) box09_num[j] = three[j];	//3
					
					4'b0100 :	for(j=0;j<900;j=j+1) box09_num[j] = four[j];		//4
		endcase
	end
	always @(value_digitbox[10]) begin
		case (value_digitbox[10])
					4'b0000 :	for(j=0;j<900;j=j+1) box10_num[j] = zero[j];		//0
											
					4'b0001 :	for(j=0;j<900;j=j+1) box10_num[j] = one[j];		//1
											
					4'b0010 :	for(j=0;j<900;j=j+1) box10_num[j] = two[j];		//2
											
					4'b0011 :	for(j=0;j<900;j=j+1) box10_num[j] = three[j];	//3
					
					4'b0100 :	for(j=0;j<900;j=j+1) box10_num[j] = four[j];		//4
		endcase
	end
	always @(value_digitbox[11]) begin
		case (value_digitbox[11])
					4'b0000 :	for(j=0;j<900;j=j+1) box11_num[j] = zero[j];		//0
											
					4'b0001 :	for(j=0;j<900;j=j+1) box11_num[j] = one[j];		//1
											
					4'b0010 :	for(j=0;j<900;j=j+1) box11_num[j] = two[j];		//2
											
					4'b0011 :	for(j=0;j<900;j=j+1) box11_num[j] = three[j];	//3
					
					4'b0100 :	for(j=0;j<900;j=j+1) box11_num[j] = four[j];		//4
		endcase
	end
	always @(value_digitbox[12]) begin
		case (value_digitbox[12])
					4'b0000 :	for(j=0;j<900;j=j+1) box12_num[j] = zero[j];		//0
											
					4'b0001 :	for(j=0;j<900;j=j+1) box12_num[j] = one[j];		//1
											
					4'b0010 :	for(j=0;j<900;j=j+1) box12_num[j] = two[j];		//2
											
					4'b0011 :	for(j=0;j<900;j=j+1) box12_num[j] = three[j];	//3
					
					4'b0100 :	for(j=0;j<900;j=j+1) box12_num[j] = four[j];		//4
					
					4'b0101 :	for(j=0;j<900;j=j+1) box12_num[j] = five[j];		//5
											
					4'b0110 :	for(j=0;j<900;j=j+1) box12_num[j] = six[j];		//6
		endcase
	end
	always @(value_digitbox[13]) begin
		case (value_digitbox[13])
					4'b0000 :	for(j=0;j<900;j=j+1) box13_num[j] = zero[j];		//0
											
					4'b0001 :	for(j=0;j<900;j=j+1) box13_num[j] = one[j];		//1
											
					4'b0010 :	for(j=0;j<900;j=j+1) box13_num[j] = two[j];		//2
											
					4'b0011 :	for(j=0;j<900;j=j+1) box13_num[j] = three[j];	//3
					
					4'b0100 :	for(j=0;j<900;j=j+1) box13_num[j] = four[j];		//4
					
					4'b0101 :	for(j=0;j<900;j=j+1) box13_num[j] = five[j];		//5
											
					4'b0110 :	for(j=0;j<900;j=j+1) box13_num[j] = six[j];		//6
											
					4'b0111 :	for(j=0;j<900;j=j+1) box13_num[j] = seven[j];	//7
											
					4'b1000 :	for(j=0;j<900;j=j+1) box13_num[j] = eight[j];	//8
											
					4'b1001 :	for(j=0;j<900;j=j+1) box13_num[j] = nine[j];		//9
									
					4'b1111 :	for(j=0;j<900;j=j+1) box13_num[j] = NaN[j];		//NaN (Empty)
		endcase
	end
	always @(value_digitbox[14]) begin
		case (value_digitbox[14])
					4'b0000 :	for(j=0;j<900;j=j+1) box14_num[j] = zero[j];		//0
											
					4'b0001 :	for(j=0;j<900;j=j+1) box14_num[j] = one[j];		//1
											
					4'b0010 :	for(j=0;j<900;j=j+1) box14_num[j] = two[j];		//2
											
					4'b0011 :	for(j=0;j<900;j=j+1) box14_num[j] = three[j];	//3
					
					4'b0100 :	for(j=0;j<900;j=j+1) box14_num[j] = four[j];		//4
					
					4'b0101 :	for(j=0;j<900;j=j+1) box14_num[j] = five[j];		//5
											
					4'b0110 :	for(j=0;j<900;j=j+1) box14_num[j] = six[j];		//6
											
					4'b0111 :	for(j=0;j<900;j=j+1) box14_num[j] = seven[j];	//7
											
					4'b1000 :	for(j=0;j<900;j=j+1) box14_num[j] = eight[j];	//8
											
					4'b1001 :	for(j=0;j<900;j=j+1) box14_num[j] = nine[j];		//9
									
					4'b1111 :	for(j=0;j<900;j=j+1) box14_num[j] = NaN[j];		//NaN (Empty)
		endcase
	end
	always @(value_digitbox[15]) begin
		case (value_digitbox[15])
					4'b0000 :	for(j=0;j<900;j=j+1) box15_num[j] = zero[j];		//0
											
					4'b0001 :	for(j=0;j<900;j=j+1) box15_num[j] = one[j];		//1
											
					4'b0010 :	for(j=0;j<900;j=j+1) box15_num[j] = two[j];		//2
											
					4'b0011 :	for(j=0;j<900;j=j+1) box15_num[j] = three[j];	//3
					
					4'b0100 :	for(j=0;j<900;j=j+1) box15_num[j] = four[j];		//4
					
					4'b0101 :	for(j=0;j<900;j=j+1) box15_num[j] = five[j];		//5
											
					4'b0110 :	for(j=0;j<900;j=j+1) box15_num[j] = six[j];		//6
											
					4'b0111 :	for(j=0;j<900;j=j+1) box15_num[j] = seven[j];	//7
											
					4'b1000 :	for(j=0;j<900;j=j+1) box15_num[j] = eight[j];	//8
											
					4'b1001 :	for(j=0;j<900;j=j+1) box15_num[j] = nine[j];		//9
									
					4'b1111 :	for(j=0;j<900;j=j+1) box15_num[j] = NaN[j];		//NaN (Empty)
		endcase
	end
	always @(value_digitbox[16]) begin
		case (value_digitbox[16])
					4'b0000 :	for(j=0;j<900;j=j+1) box16_num[j] = zero[j];		//0
											
					4'b0001 :	for(j=0;j<900;j=j+1) box16_num[j] = one[j];		//1
											
					4'b0010 :	for(j=0;j<900;j=j+1) box16_num[j] = two[j];		//2
											
					4'b0011 :	for(j=0;j<900;j=j+1) box16_num[j] = three[j];	//3
					
					4'b0100 :	for(j=0;j<900;j=j+1) box16_num[j] = four[j];		//4
					
					4'b0101 :	for(j=0;j<900;j=j+1) box16_num[j] = five[j];		//5
											
					4'b0110 :	for(j=0;j<900;j=j+1) box16_num[j] = six[j];		//6
											
					4'b0111 :	for(j=0;j<900;j=j+1) box16_num[j] = seven[j];	//7
											
					4'b1000 :	for(j=0;j<900;j=j+1) box16_num[j] = eight[j];	//8
											
					4'b1001 :	for(j=0;j<900;j=j+1) box16_num[j] = nine[j];		//9
									
					4'b1111 :	for(j=0;j<900;j=j+1) box16_num[j] = NaN[j];		//NaN (Empty)
		endcase
	end
	always @(value_digitbox[17]) begin
		case (value_digitbox[17])
					4'b0000 :	for(j=0;j<900;j=j+1) box17_num[j] = zero[j];		//0
											
					4'b0001 :	for(j=0;j<900;j=j+1) box17_num[j] = one[j];		//1
											
					4'b0010 :	for(j=0;j<900;j=j+1) box17_num[j] = two[j];		//2
											
					4'b0011 :	for(j=0;j<900;j=j+1) box17_num[j] = three[j];	//3
					
					4'b0100 :	for(j=0;j<900;j=j+1) box17_num[j] = four[j];		//4
									
					4'b1111 :	for(j=0;j<900;j=j+1) box17_num[j] = NaN[j];		//NaN (Empty)
		endcase
	end
	always @(value_digitbox[18]) begin
		case (value_digitbox[18])
					4'b0000 :	for(j=0;j<900;j=j+1) box18_num[j] = zero[j];		//0
											
					4'b0001 :	for(j=0;j<900;j=j+1) box18_num[j] = one[j];		//1
											
					4'b0010 :	for(j=0;j<900;j=j+1) box18_num[j] = two[j];		//2
											
					4'b0011 :	for(j=0;j<900;j=j+1) box18_num[j] = three[j];	//3
					
					4'b0100 :	for(j=0;j<900;j=j+1) box18_num[j] = four[j];		//4
									
					4'b1111 :	for(j=0;j<900;j=j+1) box18_num[j] = NaN[j];		//NaN (Empty)
		endcase
	end
	always @(value_digitbox[19]) begin
		case (value_digitbox[19])
					4'b0000 :	for(j=0;j<900;j=j+1) box19_num[j] = zero[j];		//0
											
					4'b0001 :	for(j=0;j<900;j=j+1) box19_num[j] = one[j];		//1
											
					4'b0010 :	for(j=0;j<900;j=j+1) box19_num[j] = two[j];		//2
											
					4'b0011 :	for(j=0;j<900;j=j+1) box19_num[j] = three[j];	//3
					
					4'b0100 :	for(j=0;j<900;j=j+1) box19_num[j] = four[j];		//4
									
					4'b1111 :	for(j=0;j<900;j=j+1) box19_num[j] = NaN[j];		//NaN (Empty)
		endcase
	end
	always @(value_digitbox[20]) begin
		case (value_digitbox[20])
					4'b0000 :	for(j=0;j<900;j=j+1) box20_num[j] = zero[j];		//0
											
					4'b0001 :	for(j=0;j<900;j=j+1) box20_num[j] = one[j];		//1
											
					4'b0010 :	for(j=0;j<900;j=j+1) box20_num[j] = two[j];		//2
											
					4'b0011 :	for(j=0;j<900;j=j+1) box20_num[j] = three[j];	//3
					
					4'b0100 :	for(j=0;j<900;j=j+1) box20_num[j] = four[j];		//4
									
					4'b1111 :	for(j=0;j<900;j=j+1) box20_num[j] = NaN[j];		//NaN (Empty)
		endcase
	end
	always @(value_digitbox[21]) begin
		case (value_digitbox[21])
					4'b0000 :	for(j=0;j<900;j=j+1) box21_num[j] = zero[j];		//0
											
					4'b0001 :	for(j=0;j<900;j=j+1) box21_num[j] = one[j];		//1
											
					4'b0010 :	for(j=0;j<900;j=j+1) box21_num[j] = two[j];		//2
											
					4'b0011 :	for(j=0;j<900;j=j+1) box21_num[j] = three[j];	//3
					
					4'b0100 :	for(j=0;j<900;j=j+1) box21_num[j] = four[j];		//4
									
					4'b1111 :	for(j=0;j<900;j=j+1) box21_num[j] = NaN[j];		//NaN (Empty)
		endcase
	end
	
	// to write see entered number on 7-segment display. 
	always @(item_index) begin
			case(item_index)
				4'b0000:		begin
									HEX1 = 7'b1111111;
									HEX0 = 7'b1000000; //0
								end
				4'b0001:		begin
									HEX1 = 7'b1111111;
									HEX0 = 7'b1111001; //1
								end
				4'b0010:		begin
									HEX1 = 7'b1111111;
									HEX0 = 7'b0100100; //2
								end
				4'b0011:		begin
									HEX1 = 7'b1111111;
									HEX0 = 7'b0110000; //3
								end
				4'b0100:		begin
									HEX1 = 7'b1111111;
									HEX0 = 7'b0011001; //4
								end
				4'b0101:		begin
									HEX1 = 7'b1111111;
									HEX0 = 7'b0010010; //5 
								end
				4'b0110:		begin
									HEX1 = 7'b1111111;
									HEX0 = 7'b0000010; //6
								end
				4'b0111:		begin
									HEX1 = 7'b1111111;
									HEX0 = 7'b1111000; //7
								end
				4'b1000:		begin
									HEX1 = 7'b1111111;
									HEX0 = 7'b0000000; //8
								end
				4'b1001:		begin
									HEX1 = 7'b1111111;
									HEX0 = 7'b0010000; //9
								end
				4'b1010:		begin
									HEX1 = 7'b1111001; //1
									HEX0 = 7'b1000000; //0
								end
				4'b1011:		begin
									HEX1 = 7'b1111001; //1
									HEX0 = 7'b1111001; //1
								end
				4'b1011:		begin
									HEX1 = 7'b1111001; //1
									HEX0 = 7'b0100100; //2
								end
				4'b1100:		begin
									HEX1 = 7'b1111001; //1
									HEX0 = 7'b0110000; //3
								end
				4'b1101:		begin
									HEX1 = 7'b1111001; //1
									HEX0 = 7'b0011001; //4
								end		
				4'b1111:		begin
									HEX1 = 7'b1111001; //1
									HEX0 = 7'b0010010; //5
								end					
			endcase
		end
		
endmodule

	
//
//
//module Proje_tb();
//  reg CLOCK_50, RESET;
//  wire VGA_HS,VGA_VS,VGA_CLK;
//  wire [7:0] VGA_R, VGA_G, VGA_B;
//  wire [9:0] LEDR;
//  Proje u3(CLOCK_50, VGA_R, VGA_G, VGA_B, VGA_HS, VGA_VS,VGA_CLK, LEDR);
//  
//  initial
//    begin
//      RESET = 1;
//      CLOCK_50 = 0;
//    end
//  always
//    begin
//      #10;
//      CLOCK_50 <= !CLOCK_50;
//    end
//  endmodule 