module top(
  input clk,
  input rst,
  input [7:0] sw,   // SW0 复位
  input btn,
  output [7:0] ledr,
  output [7:0] hex0,
  output [7:0] hex1
);

  reg [7:0] lfsr;

  // 按钮边沿检测逻辑
  reg btn_r0, btn_r1;
  always @(posedge clk) begin
    btn_r0 <= btn;
    btn_r1 <= btn_r0;
  end
  // 检测上升沿：当前为1，上一周期为0
  wire step = btn_r0 & ~btn_r1;

  // LFSR 逻辑
  // 公式: x8 = x4 ^ x3 ^ x2 ^ x0
  // 移位: {x8, x7...x1}
  always @(posedge clk) begin
    if (sw[0]) begin
      lfsr <= 8'b00000001; // 初始值
    end else if (step) begin
      // 计算反馈位x8,右移并填入
      lfsr <= {lfsr[4] ^ lfsr[3] ^ lfsr[2] ^ lfsr[0], lfsr[7:1]};
    end
  end

  // 输出到 LED
  assign ledr = lfsr;

  // 数码管译码模块实例化
  bcd7seg seg0 (.b(lfsr[3:0]), .h(hex0)); // 低4位
  bcd7seg seg1 (.b(lfsr[7:4]), .h(hex1)); // 高4位

endmodule

// 十六进制 7段数码管译码器
module bcd7seg(
  input [3:0] b,
  output [7:0] h
);
  reg [6:0] seg;
  always @(*) begin
    case(b)
      //              abcdefg
      4'h0: seg = 7'b0000001;
      4'h1: seg = 7'b1001111;
      4'h2: seg = 7'b0010010;
      4'h3: seg = 7'b0000110;
      4'h4: seg = 7'b1001100;
      4'h5: seg = 7'b0100100;
      4'h6: seg = 7'b0100000;
      4'h7: seg = 7'b0001111;
      4'h8: seg = 7'b0000000;
      4'h9: seg = 7'b0000100;
      4'hA: seg = 7'b0001000;
      4'hB: seg = 7'b1100000;
      4'hC: seg = 7'b0110001;
      4'hD: seg = 7'b1000010;
      4'hE: seg = 7'b0110000;
      4'hF: seg = 7'b0111000;
      default: seg = 7'b1111111;
    endcase
  end
  assign h[7:1] = seg;
  assign h[0]   = 1'b1; // 小数点灭
endmodule

