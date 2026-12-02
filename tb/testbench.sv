`timescale 1ns/1ps
module testbench;
  logic clk=0, reset=1;
  logic [1:0] in_valid=3,dest=0,last=2,ready=0;logic [7:0] data0=8'ha1,data1=8'hb1;wire [1:0] accepted,out_valid,out_last;wire [7:0] out0,out1;
  two_port_packet_switch dut(.*);
  task tick;
    begin #2; clk=1; #2; clk=0; #2; end
  endtask
  initial begin
    $dumpfile("build/trace.vcd");
    $dumpvars(0,testbench);
    tick;
    reset=0;
    #1;if(out0!==8'ha1 || accepted!=0) $fatal;$display("ROW 1 Stall %02h %02b",out0,accepted);tick;
ready=1;#1;if(accepted!==1) $fatal;$display("ROW 2 Accept %02h %02b",out0,accepted);tick;
data0=8'ha2;last=3;#1;if(out0!==8'ha2) $fatal;$display("ROW 3 End_A %02h %02b",out0,accepted);tick;
in_valid=2;#1;if(out0!==8'hb1 || accepted!==2) $fatal;$display("ROW 4 End_B %02h %02b",out0,accepted);tick;
    reset=1;tick;reset=0; in_valid=3;dest=2;last=3;ready=3;data0=8'h11;data1=8'h22;#1;
if(accepted!==3 || out_valid!==3 || out0!==8'h11 || out1!==8'h22) $fatal(1,"Independent routes");
tick;reset=1;tick; reset=0;dest=0;last=2;ready=1;data0=8'ha1;data1=8'hb1;#1;
if(accepted!==1) $fatal;tick;data0=8'ha2;last=3;ready=0;#1;repeat(2) begin
 if(out_valid!==1 || out0!==8'ha2 || accepted!==0) $fatal(1,"Stalled final beat changed");tick;
end
ready=1;#1;if(accepted!==1 || out0!==8'ha2) $fatal;tick;
in_valid=2;#1;if(accepted!==2 || out0!==8'hb1) $fatal(1,"Packet ownership did not rotate");
    $display("CHECK_OK");
    $finish;
  end
endmodule
