module top(
  input clk,
  input rst,
  input [9:0] sw,  //8位数据，SW8使能
  output [4:0] ledr, // 2位编码，4为指示位
  output [7:0] hex0
);

  wire [7:0] in = sw[7:0];
  wire en = sw[8];        

  reg [2:0] code;
  reg valid; //指示位

  integer i;
  always @(*) begin
    code = 3'b000;
    valid = 1'b0;
    if (en) begin
      valid = 1'b0; // 默认无效
      for( i = 0; i <= 7; i = i+1)
        if(in[i]) begin
          code = i[2:0];
          valid = 1'b1; // 有效
        end 
    end
  end

  // LED
  assign ledr[2:0] = code; 
  assign ledr[3]   = 1'b0; 
  assign ledr[4]   = valid; 

  // 0有效
  reg [6:0] seg;
  always @(*) begin
    if (valid) begin end
    case(code)
      3'd0: seg = 7'b0000001; // 0
      3'd1: seg = 7'b1001111; // 1
      3'd2: seg = 7'b0010010; // 2
      3'd3: seg = 7'b0000110; // 3
      3'd4: seg = 7'b1001100; // 4
      3'd5: seg = 7'b0100100; // 5
      3'd6: seg = 7'b0100000; // 6
      3'd7: seg = 7'b0001111; // 7
      default: seg = 7'b1111111; // 全灭
    endcase
  end

  assign hex0[7:1] = valid ? seg : 7'b1111111;
  assign hex0[0]   = 1'b1; // 小数点

endmodule

