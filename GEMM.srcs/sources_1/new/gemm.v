`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 08/22/2025 12:56:14 AM
// Design Name: 
// Module Name: gemm
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module gemm(
input clk,
input start_all,
output reg tx,
output reg idli = 0,
output reg finish = 0
);

//components for state machine///////////////////////////////////////
parameter READ_1  = 0;
parameter READ_2 =  1;
parameter READ_3  = 2;
parameter READ_4  = 3;
parameter READ_5  = 4;
parameter READ_6  = 5;
parameter READ_7  = 6;
parameter READ_8  = 7;
parameter READ_9  = 8;
parameter MAC     = 9;
parameter LOOP    = 10;
parameter IDLE    = 11;
parameter UART    = 12;
parameter STOP    = 13;

reg [3:0] state = READ_1;

//loop variables////////////////////////////////////////////////////
integer n = 1;
integer m = 1;
reg [18:0]base;

//Bram read/////////////////////////////////////////////////////////
reg [16:0] read_addr;
wire [7:0] read_data;

read_bram read(
.clk(clk),
.read_addr(read_addr),
.read_data(read_data)
);  
////////

// mac components////////////////////////////////////////////////////////
reg [3:0] clk_count = 0;
 reg signed [10:0] write_data;
 reg signed [10:0]a,b,c,d,e,f,g,h,i;
 reg signed [10:0]im_buffer;



//BRAM write /////////////////////////////////////////////////////////////////
reg wea = 1'b1;
reg [18:0] write_addr = 0;
wire [7:0] data_disp;
reg [18:0] disp_addr = 18'd0;

write_bram write( 
.clk(clk),
.write_addr(write_addr),
.write_data(write_data),
.wea(wea),
.disp_addr(disp_addr),
.data_disp(data_disp)
);


////////////////////////////////////////////////////////////////////////////////////////
//parameters for setting baud rate
parameter  bit_period = 100_000_000 / 115200;       //clock_frequency/baud_rate

//paremeters for setting states
parameter IDLETX  = 15;
parameter START = 16;
parameter DATA  = 17;
parameter STOP_TX  = 18;

//registers
reg [4:0] state_TX    = IDLETX;
reg [30:0] clk_count_TX = 0;
integer bit_index  = 0;
reg next = 0;
///////////////////////////////////////////////////////////////////////////////////////////

always@(posedge clk)begin
if(start_all)begin
case(state)
    READ_1:begin
       base <= ((n-1)*258 + m) -1;
       read_addr <= base; 
       if(clk_count < 5)begin
        clk_count <= clk_count+1;
       end
       else begin
         clk_count <= 0;
         a <= read_data;
         state <= READ_2;
       end
    end
    READ_2:begin
       read_addr <= base + 1; 
       if(clk_count <5)begin
        clk_count <= clk_count+1;
       end
       else begin
         clk_count <= 0;
         b <= read_data;
         state <= READ_3;
       end
    end
    READ_3:begin
       read_addr <= base + 2; 
       if(clk_count <5)begin
        clk_count <= clk_count+1;
       end
       else begin
         clk_count <= 0;
         c <= read_data;
         state <= READ_4;
       end
    end
      READ_4:begin
       read_addr <= base + 258; 
       if(clk_count <5)begin
        clk_count <= clk_count+1;
       end
       else begin
         clk_count <= 0;
         d <= read_data;
         state <= READ_5;
       end
    end
    READ_5:begin
       read_addr <= base + 259; 
       if(clk_count <5)begin
        clk_count <= clk_count+1;
       end
       else begin
         clk_count <= 0;
         e <= read_data;
         state <= READ_6;
       end
    end
    READ_6:begin
       read_addr <= base + 260; 
       if(clk_count <5)begin
        clk_count <= clk_count+1;
       end
       else begin
         clk_count <= 0;
         f <= read_data;
         state <= READ_7;
       end
    end
    READ_7:begin
       read_addr <= base + 516; 
       if(clk_count <5)begin
        clk_count <= clk_count+1;
       end
       else begin
         clk_count <= 0;
         g <= read_data;
         state <= READ_8;
       end
    end
    READ_8:begin
       read_addr <= base + 517; 
       if(clk_count <5)begin
        clk_count <= clk_count+1;
       end
       else begin
         clk_count <= 0;
         h <= read_data;
         state <= READ_9;
       end
    end
    READ_9:begin
       read_addr <= base + 518; 
       if(clk_count < 5)begin
        clk_count <= clk_count+1;
       end
       else begin
         clk_count <= 0;
         i <= read_data;
         state <= MAC;
       end
    end
    MAC:begin
        im_buffer <= ((a*1)+(b*2) + (c*1) + (d*0) + (e*0) + (f*0) + (g* -1) + (h* -2) + (i* -1));
        state <= LOOP;
    end
    LOOP:begin
        a<=0;b<=0;c<=0;d<=0;e<=0;f<=0;g<=0;h<=0;i<=0;
        write_addr <= write_addr + 1;
        if(im_buffer < 0)
        write_data <= 8'd0;
        else if(im_buffer > 255)
        write_data <= 8'd255;
        else
        write_data <= im_buffer;
        //////////////////////////////////
        if(m < 256)begin
        m <= m+1;
        state <= READ_1;
        end
        else begin
        m <= 1;
        n <= n+1;
        state <= READ_1;
        end
        if(write_addr == 65_535)begin
        state <= IDLE;
        end
    end
    IDLE:begin
        idli <= 1;
        base <=1'b0;
        read_addr <= 1'b0;
        write_addr <=1'd0;
        write_data <= 1'd0;
        wea <= 1'b0;
        state <= UART;
    end
    UART:begin
        case(state_TX)
    IDLETX:begin
        tx <= 1;
        next <= 0;
        if (clk_count_TX < 5)
            clk_count_TX <= clk_count_TX +1;
        else begin
        clk_count_TX <= 0;
        bit_index <= 0;                            
        state_TX <= START;
        end
        end
    START:begin
          tx <= 0;
          if (clk_count_TX < bit_period)
            clk_count_TX <= clk_count_TX +1;
          else 
            begin
            clk_count_TX <= 0;
            state_TX <= DATA;
            end
          end
    DATA:begin
         tx <= data_disp[bit_index];
         if (clk_count_TX < bit_period)
            clk_count_TX <= clk_count_TX +1;
         else 
            begin
            clk_count_TX <= 0;
            if (bit_index < 7)
            bit_index <= bit_index + 1;
            else
                state_TX <= STOP_TX;
            end
         end
     STOP_TX:begin
          tx <= 1;
          if (clk_count_TX < bit_period)
            clk_count_TX <= clk_count_TX +1;
          else 
            begin
            clk_count_TX<= 0;
            bit_index <= 0;
            if (disp_addr == 19'd65537)begin
            state_TX <= STOP_TX;
            state <= STOP;
            end
            else begin
            next <= 1;
            state_TX <= IDLETX;
            end                                
            end
          end
        endcase
        end
    STOP:begin
    finish <= 1;
    end
        endcase
        end
        end
   always@(posedge next)begin
    disp_addr <= disp_addr + 1;
    end
endmodule
