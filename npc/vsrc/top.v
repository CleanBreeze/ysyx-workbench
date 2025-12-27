module top(
  input clk,
  input rst,
  input [10:0] sw,  //8位补码数据,3位选择
  output [6:0] ledr, // 4位结果，4为溢出
  output [7:0] hex0
);

  wire [3:0] A = sw[3:0];
  wire [3:0] B = sw[7:4];
  wire [2:0] op = sw[10:8];

  reg [3:0] result;
  // 加减的进位、溢出、为0
  reg carry;
  reg overflow;
  reg zero;

  wire [4:0] sum_ext = {1'b0, A} + {1'b0, B};
  wire [4:0] sub_ext = {1'b0, A} - {1'b0, B};

  // 2. ALU 逻辑
  always @(*) begin
    result = 4'b0;
    carry = 0;
    overflow = 0;
    
    case(op)
      3'b000: begin // 加法 A + B
        result = sum_ext[3:0];
        carry = sum_ext[4];
        // 溢出判断: 正+正=负 或 负+负=正
        overflow = (A[3] == B[3]) && (result[3] != A[3]);
      end
      3'b001: begin // 减法 A - B
        result = sub_ext[3:0];
        carry = sub_ext[4]; // 借位
        // 溢出判断: 正-负=负 或 负-正=正,本质上也是加法溢出（越界），只不过取了负号。
        overflow = (A[3] != B[3]) && (result[3] != A[3]);
      end
      3'b010: result = ~A;       // 取反
      3'b011: result = A & B;    // 与
      3'b100: result = A | B;    // 或
      3'b101: result = A ^ B;    // 异或
      3'b110: begin // 比较大小 (带符号) A < B
        // 如果 A < B，结果为 1
        
        // 利用减法结果判断 (A - B < 0)
        // 结果为负(result[3]=1) 且 无溢出 -> A < B
        // 结果为正(result[3]=0) 且 有溢出 -> A < B (例如 负极小 - 正极大) 过于的负 溢出到正
        // 逻辑: result[3] ^ overflow
        result = {3'b000, sub_ext[3] ^ ((A[3] != B[3]) && (sub_ext[3] != A[3]))};
      end
      3'b111: begin // 判断相等 A == B
        result = (A == B) ? 4'd1 : 4'd0;
      end
      default: result = 4'b0;
    endcase

    zero = ~(|result); // 结果全0时 zero=1。前面这个|就是每一个位都或一下，然后输出一个1位的值。
  end

  assign ledr[3:0] = result;
  assign ledr[4]   = carry;
  assign ledr[5]   = overflow;
  assign ledr[6]   = zero;


  // 0有效
  reg [6:0] seg;
  always @(*) begin
    case(result)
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

  assign hex0[7:1] = seg ;
  assign hex0[0]   = 1; // 小数点

endmodule

