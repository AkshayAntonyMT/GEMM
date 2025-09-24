`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 09/22/2025 04:41:13 PM
// Design Name: 
// Module Name: sim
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


module sim();
reg clk;
reg start_all;
wire idli,finish;
wire [7:0] data_disp;
wire tx;
wire [18:0] disp_addr;


gemm uut(
.clk(clk),
.start_all(start_all),
.idli(idli),
.finish(finish),
.tx(tx)
);


//integer fd;
//reg [18:0] prev_addr;


//initial begin
  // Open file for writing
  //fd = $fopen("new_output.coe", "w");
  //if (fd == 0) begin
    //$display("ERROR: Could not open file");
    //$finish;
 // end

  // Write COE header
  //$fdisplay(fd, "memory_initialization_radix=16;");
  //$fdisplay(fd, "memory_initialization_vector=");
//end

// Example: write wire value on every positive clock edge


// Close the file at end of simulation



initial begin
clk = 0 ;
start_all = 0;
#30 start_all = 1;
//#150_000_000 $finish;
end

always begin
#5 clk = ~clk;

end

// Trigger whenever wire1 changes
//always @(write_addr) begin
    //if (write_addr !== prev_addr) begin
        //$fdisplay(fd, "%d,", write_data);  // write value of wire2
        //prev_addr = write_addr;
    //end
//end

//initial begin
  //wait($time >= 150_000_000);  // wait until 150 ms
  //$fdisplay(fd, ";");
  //$fclose(fd);
  //$finish;
//end


endmodule


///simulate for 1438us for first row end


