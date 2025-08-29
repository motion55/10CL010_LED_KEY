
module LED_KEY(clk, LED1,LED2,LED3,LED4,k);
input clk;                      //System clock = 50.00MHz
input [3:0]k;
output LED1,LED2,LED3,LED4;   //LED
reg [23:0] cnt;                 //create a binary counter
reg [7:0] cnt_start;
reg [1:0] delaystate;
reg[3:0] key;
reg key1,key2,key3,key4;
parameter en=2'b01,delay=2'b10;



always @(posedge clk) 
if(cnt<28'b1100000000000000000000000000)
	cnt<=cnt+1;
	else cnt<=28'h0;
wire [4:0] PWM_input = cnt[23] ? cnt[22:18] : ~cnt[22:18];
reg [5:0] PWM;


always@(posedge clk)
  case(delaystate)
	en:if(k!=4'b1111)
		delaystate<=delay;
	delay:if(cnt_start==8'b1111_1110)
		delaystate<=en;
	default:delaystate<=en;
  endcase
  
  always@(posedge clk)
  if(delaystate==delay)
  cnt_start<=cnt_start+1'b1;
  else if(delaystate==en)
  cnt_start<=8'b1111_1111;

always@(posedge clk)
if(delaystate==en)
key<=k;

always@(posedge clk)
case(key)
4'b1110:begin key1<=1'b0;key2<=1'b1;key3<=1'b1;key4<=1'b1;end
4'b1101:begin key1<=1'b1;key2<=1'b0;key3<=1'b1;key4<=1'b1;end
4'b1011:begin key1<=1'b1;key2<=1'b1;key3<=1'b0;key4<=1'b1;end
4'b0111:begin key1<=1'b1;key2<=1'b1;key3<=1'b1;key4<=1'b0;end
endcase

always @(posedge clk) 
	PWM <= PWM[4:0]+PWM_input;
assign LED1 = (!key1)?PWM[2]:1'b1;
assign LED2 = (!key2)?PWM[3]:1'b1;
assign LED3 = (!key3)?PWM[4]:1'b1;
assign LED4 = (!key4)?PWM[5]:1'b1;


endmodule
