
//=======================================================
//Deena Qannan 12/7/2026
//=======================================================

module DigitalCalendar(

	//////////// CLOCK //////////
	input 		          		ADC_CLK_10,
	input 		          		MAX10_CLK1_50,
	input 		          		MAX10_CLK2_50,

	//////////// SEG7 //////////
	output		     [7:0]		HEX0,
	output		     [7:0]		HEX1,
	output		     [7:0]		HEX2,
	output		     [7:0]		HEX3,
	output		     [7:0]		HEX4,
	output		     [7:0]		HEX5,

	//////////// KEY //////////
	input 		     [1:0]		KEY,

	//////////// LED //////////
	output		     [9:0]		LEDR,

	//////////// SW //////////
	input 		     [9:0]		SW
);



//=======================================================
//  REG/WIRE declarations
//=======================================================
wire SecRes, MinRes, HRRes, DayRes, MonRes, YRRes;
wire SecStep, MinStep, HRStep, DayStep, MonStep, YRstep, CStep; // CStep unused
wire [7:0] SEC, MIN, HR, DAY, MON, YR;
reg [7:0] LD, MD, RD; // Left Display, Middle Display, Right Display
reg [7:0] DayMax;
wire Leap;
wire [7:0] YearDecimal;

assign SecRes = ~KEY[0]; 
assign MinRes = ~KEY[0];
assign HRRes= ~KEY[0];
assign SecStep = 1'b1;
assign DayRes = ~KEY[0];
assign MonRes = ~KEY[0];
assign YRRes = ~KEY[0];

seg7 D0(RD[3:0], HEX0);
seg7 D1(RD[7:4], HEX1);
seg7 D2(MD[3:0], HEX2);
seg7 D3(MD[7:4], HEX3);
seg7 D4(LD[3:0], HEX4);
seg7 D5(LD[7:4], HEX5);

assign LEDR[0] = SecStep;
assign LEDR[1] = MinStep;
assign LEDR[2] = HRStep;
assign LEDR[3] = DayStep;
assign LEDR[4] = Clk;
//assign LEDR[9:5] = 5'b00000;
assign LEDR[5] = Leap;
assign LEDR[6] = MonStep;
assign LEDR[7] = YRstep;
assign LEDR[8] = CStep;
assign LEDR[9] = SW[9];

reg ACLK = 0;
reg [25:0]SCLK =0;
reg [25:0] SMAX;
wire Clk;


//=======================================================
//  Structural coding
//=======================================================

always @(*)
	begin LD = (SW[9] ? YR : HR);
	MD = (SW[9] ? MON : MIN);
	RD = (SW[9] ? DAY : SEC);
end

//always @(*) begin
//case(MON)
//	1: DayMax = 'h31; // 31 days in January
//	2: DayMax = (Leap ? 'h29 : 'h28); // 29 days in a leap year else 28 days
//	3: DayMax = 'h31; // 31 days in March
//	4: DayMax = 'h30; // 30 days in April -etc-
//endcase
//end

assign YearDecimal = (YR[7:4] * 8'd10) + YR[3:0];
assign Leap = (YearDecimal % 4 == 0);

always@(*) begin
	case(MON)
		8'h01: DayMax = 8'h31;
		8'h02: DayMax = Leap ? 8'h29 : 8'h28;
		8'h03: DayMax = 8'h31;
		8'h04: DayMax = 8'h30;
		8'h05: DayMax = 8'h31;
		8'h06: DayMax = 8'h30;
		8'h07: DayMax = 8'h31;
		8'h08: DayMax = 8'h31;
		8'h09: DayMax = 8'h30;
		8'h10: DayMax = 8'h31;
		8'h11: DayMax = 8'h30;
		8'h12: DayMax = 8'h31;
		default: DayMax = 8'h31;
	endcase
end


assign CRES = ~CDIV[28]; // fixed delay from 50 MHz clock
wire DCLK, NCLK, CRES; // RSNAND outputs
reg [31:0] CDIV; // define 32-bit counter
	always @(posedge MAX10_CLK1_50) begin // start always delay block
		if (DCLK==0)
			CDIV <= 0; // if CLK off, resetcounter
		else
			CDIV <= CDIV+1; // otherwise count up
		end // end clock counter
assign DCLK = ~(KEY[1] & NCLK); // this is a reimplementation of RS FF
assign NCLK = ~(CRES & DCLK);


ClockCal Seconds(Clk, SecRes, SecStep, 8'h00, 8'h59, SEC, MinStep); // seconds
ClockCal Minutes(Clk, MinRes, MinStep, 8'h00, 8'h59, MIN, HRStep); // minutes
ClockCal Hours(Clk, HRRes, HRStep, 8'h00, 8'h23, HR, DayStep); // hours
//ClockCal Days(Clk, DayRes, DayStep, 8'h01, 8'h30, DAY, MonStep);
ClockCal Days(Clk, DayRes, DayStep, 8'h01, DayMax, DAY, MonStep);
ClockCal Months(Clk, MonRes, MonStep, 8'h01, 8'h12, MON, YRstep);
ClockCal Years(Clk, YRRes, YRstep, 8'h00, 8'h99, YR, CStep);


always @(*) begin
case(SW[7:6])
	0: SMAX = 200000;
	1: SMAX = 2000;
	2: SMAX = 200;
	3: SMAX = 20;
endcase
end

always @(posedge MAX10_CLK1_50) begin
if (SCLK==0) begin
	SCLK <= SMAX - 1;
	ACLK <= ~ACLK; // flip output
	end
else
	SCLK <= SCLK -1;
end // end clock always block

assign Clk = SW[8] ? ACLK : DCLK;


endmodule


module seg7 (input [3:0] hex,	output [7:0] segments);
reg [7:0] leds;
always @(hex)
	case(hex)
	0: leds= 7'b0111111;
	1: leds= 7'b0000110;
	2: leds= 7'b1011011;
	3: leds= 7'b1001111;
	4: leds= 7'b1100110;
	5: leds= 7'b1101101;
	6: leds= 7'b1111101;
	7: leds= 7'b0000111;
	8: leds= 7'b1111111;
	9: leds= 7'b1100111;
	10: leds= 7'b1110111;
	11: leds= 7'b1111100;
	12: leds= 7'b0111001;
	13: leds= 7'b1011110;
	14: leds= 7'b1111001;
	15: leds= 7'b1110001;
	
	endcase
assign segments = ~leds;
endmodule



module RSNAND(input a, b, output reg q, qn);
	always@(*) begin
		q <=~(a & qn);
		qn <=~(b & q);
	end
endmodule

module ClockCal(input Clk,Reset, Step,input [7:0] Vmin, Vmax,
output reg [7:0] CV, output reg NStep); 

// output next step
reg [7:0] TV; // temporary value
reg [3:0] TVL;
always @(posedge Clk) begin // lower half of temporary value
	if(Reset)
		TV <= Vmin;
	else if(Step) begin // if reset, reload
		TVL = CV[3:0];
	if (CV == Vmax) 
		TV <= Vmin;
	else if (TVL == 9)
		TV <= CV + 8'h07;
	else
		TV <= CV + 1;
	end
	else 
		TV <= CV;
	end
always @(negedge Clk)
	CV <=TV; // copy back out
always @(*) // ripple through Step
	if (Step && CV==Vmax)
		NStep =1;
	else
		NStep = 0;
	
endmodule




