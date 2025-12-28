module top(
  input clk,
  input rst,
  input ps2_clk,
  input ps2_data,
  output [7:0] hex0, hex1, // 低两位：扫描码
  output [7:0] hex2, hex3, // 中两位：ASCII
  output [7:0] hex4, hex5  // 高两位：计数
);

  // --- 1. PS/2 键盘驱动 ---
  // 输入ps2_clk,ps2_data, 输出 提取的数据位
  wire [7:0] ps2_byte;
  wire ps2_ready;
  ps2_keyboard_driver ps2_drv(
    .clk(clk),
    .rst(rst),
    .ps2_clk(ps2_clk),
    .ps2_data(ps2_data),
    .data(ps2_byte),
    .ready(ps2_ready)
  );


  // --- 2. 按键处理逻辑 ---
  reg [7:0] cur_scancode; // 当前扫描码
  reg [7:0] count;        // 按键计数
  reg key_pressed;        // 按键按下状态

  always @(posedge clk) begin
    if (rst) begin
      cur_scancode <= 0;
      count <= 0;
      key_pressed <= 0;
      break_received <= 0;
    end else if (ps2_ready) begin
      if (ps2_byte == 8'hF0) begin
        // 断码标志 F0
        cur_scancode <= ps2_byte;
        key_pressed <= 1'b0;
      end else begin
        //通码
        cur_scancode <= ps2_byte;
        //断码到通码的上升沿，也就是按下的那一瞬间，计数一次。
        if (!key_pressed) begin 
          count <= count + 1;
          key_pressed <= 1'b1;
        end
      end
    end
  end


  // --- 3. ASCII 转换 (ROM) ---
  wire [7:0] ascii_code;
  scancode_to_ascii rom(
    .scancode(cur_scancode),
    .ascii(ascii_code)
  );

  // --- 4. 显示控制 ---
  
  // 计数显示 (始终显示)
  bcd7seg seg5 (.b(count[7:4]), .h(hex5));
  bcd7seg seg4 (.b(count[3:0]), .h(hex4));

  // ASCII 显示 (松开灭)
  wire [7:0] hex3_out, hex2_out;
  bcd7seg seg3 (.b(ascii_code[7:4]), .h(hex3_out));
  bcd7seg seg2 (.b(ascii_code[3:0]), .h(hex2_out));
  assign hex3 = key_pressed ? hex3_out : 8'hFF; // FF为全灭
  assign hex2 = key_pressed ? hex2_out : 8'hFF;

  // 扫描码显示 (松开灭)
  wire [7:0] hex1_out, hex0_out;
  bcd7seg seg1 (.b(cur_scancode[7:4]), .h(hex1_out));
  bcd7seg seg0 (.b(cur_scancode[3:0]), .h(hex0_out));
  assign hex1 = key_pressed ? hex1_out : 8'hFF;
  assign hex0 = key_pressed ? hex0_out : 8'hFF;


endmodule

// --- PS/2 驱动模块 ---
module ps2_keyboard_driver(
  input clk,
  input rst,
  input ps2_clk,
  input ps2_data,
  output reg [7:0] data,
  output reg ready
);
  // 同步 PS/2 时钟信号，检测下降沿
  // ps2_clk 和 clk 需要区分，所以单独检测下降沿
  reg [2:0] ps2_clk_sync;
  always @(posedge clk) ps2_clk_sync <= {ps2_clk_sync[1:0], ps2_clk};
  wire sampling = ps2_clk_sync[2] & ~ps2_clk_sync[1]; // 下降沿

  reg [10:0] buffer; // 1 Start + 8 Data + 1 Parity + 1 Stop
  reg [3:0] count;   // 计数接收的位数

  always @(posedge clk) begin
    if (rst) begin
      count <= 0;
      ready <= 0;
    end else begin
      ready <= 0; // 脉冲信号
      if (sampling) begin
        if (count == 10) begin
          // 接收完成
          // 此时ps2_data 就是 count[10] 也就是停止位
          if (buffer[0] == 0 && ps2_data == 1) begin // Start=0, Stop=1
             data <= buffer[8:1]; // 提取数据位
             ready <= 1;
          end
          count <= 0;
        end else begin
          buffer[count] <= ps2_data;
          count <= count + 1;
        end
      end
    end
  end
endmodule

// --- 扫描码转 ASCII 查找表 ---
module scancode_to_ascii(
  input [7:0] scancode,
  output reg [7:0] ascii
);
  always @(*) begin
    case(scancode)
      // 数字键
      8'h45: ascii = 8'h30; // 0
      8'h16: ascii = 8'h31; // 1
      8'h1E: ascii = 8'h32; // 2
      8'h26: ascii = 8'h33; // 3
      8'h25: ascii = 8'h34; // 4
      8'h2E: ascii = 8'h35; // 5
      8'h36: ascii = 8'h36; // 6
      8'h3D: ascii = 8'h37; // 7
      8'h3E: ascii = 8'h38; // 8
      8'h46: ascii = 8'h39; // 9
      
      // 字母键 (大写)
      8'h1C: ascii = 8'h41; // A
      8'h32: ascii = 8'h42; // B
      8'h21: ascii = 8'h43; // C
      8'h23: ascii = 8'h44; // D
      8'h24: ascii = 8'h45; // E
      8'h2B: ascii = 8'h46; // F
      8'h34: ascii = 8'h47; // G
      8'h33: ascii = 8'h48; // H
      8'h43: ascii = 8'h49; // I
      8'h3B: ascii = 8'h4A; // J
      8'h42: ascii = 8'h4B; // K
      8'h4B: ascii = 8'h4C; // L
      8'h3A: ascii = 8'h4D; // M
      8'h31: ascii = 8'h4E; // N
      8'h44: ascii = 8'h4F; // O
      8'h4D: ascii = 8'h50; // P
      8'h15: ascii = 8'h51; // Q
      8'h2D: ascii = 8'h52; // R
      8'h1B: ascii = 8'h53; // S
      8'h2C: ascii = 8'h54; // T
      8'h3C: ascii = 8'h55; // U
      8'h2A: ascii = 8'h56; // V
      8'h1D: ascii = 8'h57; // W
      8'h22: ascii = 8'h58; // X
      8'h35: ascii = 8'h59; // Y
      8'h1A: ascii = 8'h5A; // Z
      
      // 其他常见键
      8'h29: ascii = 8'h20; // Space
      8'h5A: ascii = 8'h0D; // Enter
      
      default: ascii = 8'h00; // 未定义
    endcase
  end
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

module ps2_keyboard(clk,clrn,ps2_clk,ps2_data,data,
                    ready,nextdata_n,overflow);
    input clk,clrn,ps2_clk,ps2_data;
    input nextdata_n;
    output [7:0] data;
    output reg ready;  // 非空，有数据。
    output reg overflow;     // fifo overflow
    // internal signal, for test
    reg [9:0] buffer;        // ps2_data bits
    reg [7:0] fifo[7:0];     // data fifo 用于两个处理速度不同的模块之间传递数据。上游添加，下游取出处理
    reg [2:0] w_ptr,r_ptr;   // fifo write and read pointers
    reg [3:0] count;  // count ps2_data bits
    // detect falling edge of ps2_clk
    reg [2:0] ps2_clk_sync;

    always @(posedge clk) begin
        ps2_clk_sync <=  {ps2_clk_sync[1:0],ps2_clk};
    end

    wire sampling = ps2_clk_sync[2] & ~ps2_clk_sync[1];

    always @(posedge clk) begin
        if (clrn == 0) begin // reset
            count <= 0; w_ptr <= 0; r_ptr <= 0; overflow <= 0; ready<= 0;
        end
        else begin
            if ( ready ) begin // read to output next data
                if(nextdata_n == 1'b0) //read next data
                begin
                    r_ptr <= r_ptr + 3'b1;
                    if(w_ptr==(r_ptr+1'b1)) //empty
                        ready <= 1'b0;
                end
            end
            if (sampling) begin  // 为什么不直接用clk的下降沿？已经解答。
              if (count == 4'd10) begin
                if ((buffer[0] == 0) &&  // start bit
                    (ps2_data)       &&  // stop bit 为什么这是停止位？已经解答。
                    (^buffer[9:1])) begin      // odd  parity 奇校验
                    fifo[w_ptr] <= buffer[8:1];  // kbd scan code
                    w_ptr <= w_ptr+3'b1;
                    ready <= 1'b1;
                    overflow <= overflow | (r_ptr == (w_ptr + 3'b1));
                end
                count <= 0;     // for next
              end else begin
                buffer[count] <= ps2_data;  // store ps2_data
                count <= count + 3'b1;
              end
            end
        end
    end
    assign data = fifo[r_ptr]; //always set output data

endmodule

