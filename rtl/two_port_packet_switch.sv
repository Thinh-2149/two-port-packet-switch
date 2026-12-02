module two_port_packet_switch(
  input logic clk, reset, input logic [1:0] in_valid, dest, last, ready,
  input logic [7:0] data0,data1,
  output logic [1:0] accepted,out_valid,out_last,
  output logic [7:0] out0,out1
);
  logic [1:0] locked,owner,prefer,chosen;
  always_comb begin
    accepted=0; out_valid=0; out_last=0; chosen=0; out0=0; out1=0;
    for(integer p=0;p<2;p++) begin
      if(locked[p]) chosen[p]=owner[p];
      else if(in_valid[prefer[p]] && dest[prefer[p]]==p) chosen[p]=prefer[p];
      else chosen[p]=!prefer[p];
      if(in_valid[chosen[p]] && dest[chosen[p]]==p) begin
        out_valid[p]=1; out_last[p]=last[chosen[p]];
        if(p==0) out0=chosen[p] ? data1 : data0;
        else out1=chosen[p] ? data1 : data0;
        accepted[chosen[p]]=ready[p];
      end
    end
  end
  always_ff @(posedge clk) begin
    if(reset) begin locked<=0; owner<=0; prefer<=0; end
    else for(integer p=0;p<2;p++) if(out_valid[p]) begin
      if(ready[p] && out_last[p]) begin locked[p]<=0; prefer[p]<=!chosen[p]; end
      else begin locked[p]<=1; owner[p]<=chosen[p]; end
    end
  end
endmodule
