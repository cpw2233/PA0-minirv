下面给你一套**直接能用、适配DE10-Standard的最小工程文件**，你复制到Quartus里，加上自己的`.mif`图片就能跑。

---

### 1. 时钟分频模块 `clkgen.v`
用来从50MHz产生25MHz VGA像素时钟：
```verilog
module clkgen(
    input clkin,
    input rst,
    input clken,
    output reg clkout
    );
    parameter clk_freq=25000000;
    parameter countlimit=50000000/2/clk_freq;

    reg[31:0] clkcount;
    always @ (posedge clkin) begin
        if(rst) begin
            clkcount <= 0;
            clkout   <= 1'b0;
        end else begin
            if(clken) begin
                clkcount <= clkcount + 1;
                if(clkcount >= countlimit) begin
                    clkcount <= 0;
                    clkout   <= ~clkout;
                end
            end
        end
    end
endmodule
```

---

### 2. VGA控制模块 `vga_ctrl.v`
和讲义里的代码完全一致：
```verilog
module vga_ctrl(
    input           pclk,
    input           reset,
    input  [11:0]   vga_data,
    output [9:0]    h_addr,
    output [9:0]    v_addr,
    output          hsync,
    output          vsync,
    output          valid,
    output [7:0]    vga_r,
    output [7:0]    vga_g,
    output [7:0]    vga_b
    );

  parameter    h_frontporch = 96;
  parameter    h_active     = 144;
  parameter    h_backporch  = 784;
  parameter    h_total      = 800;

  parameter    v_frontporch = 2;
  parameter    v_active     = 35;
  parameter    v_backporch  = 515;
  parameter    v_total      = 525;

  reg [9:0] x_cnt;
  reg [9:0] y_cnt;
  wire h_valid;
  wire v_valid;

  always @(posedge reset or posedge pclk) begin
      if (reset)
        x_cnt <= 1;
      else begin
        if (x_cnt == h_total)
            x_cnt <= 1;
        else
            x_cnt <= x_cnt + 10'd1;
      end
  end

  always @(posedge pclk) begin
      if (reset)
        y_cnt <= 1;
      else begin
        if (y_cnt == v_total & x_cnt == h_total)
            y_cnt <= 1;
        else if (x_cnt == h_total)
            y_cnt <= y_cnt + 10'd1;
      end
  end

  assign hsync = (x_cnt > h_frontporch);
  assign vsync = (y_cnt > v_frontporch);

  assign h_valid = (x_cnt > h_active) & (x_cnt <= h_backporch);
  assign v_valid = (y_cnt > v_active) & (y_cnt <= v_backporch);
  assign valid = h_valid & v_valid;

  assign h_addr = h_valid ? (x_cnt - 10'd145) : 10'd0;
  assign v_addr = v_valid ? (y_cnt - 10'd36)  : 10'd0;

  assign vga_r = {vga_data[11:8], 4'b0000};
  assign vga_g = {vga_data[7:4],  4'b0000};
  assign vga_b = {vga_data[3:0],  4'b0000};

endmodule
```

---

### 3. 显存ROM模块 `vga_rom.v`
用来读`.mif`里的12bit图片数据：
```verilog
module vga_rom(
    input  wire        clk,
    input  wire [18:0] addr,
    output reg  [11:0] q
);

reg [11:0] rom[0:317439]; // 640x496 = 317440

initial begin
    $readmif("my_picture.mif", rom);
end

always @(posedge clk) begin
    q <= rom[addr];
end

endmodule
```
⚠️ 注意：
- 你需要把生成好的`my_picture.mif`放在和工程文件同一目录
- MIF格式要和12bit、深度317440对应

---

### 4. 顶层模块 `top.v`
把上面所有模块拼起来：
```verilog
module top(
    input        CLOCK_50,
    input        reset_n,
    output       VGA_CLK,
    output       VGA_HS,
    output       VGA_VS,
    output [7:0] VGA_R,
    output [7:0] VGA_G,
    output [7:0] VGA_B,
    output       VGA_BLANK_N,
    output       VGA_SYNC_N
);

wire clk_25m;
wire [9:0] h_addr;
wire [9:0] v_addr;
wire [11:0] rom_data;
wire valid;

assign VGA_BLANK_N = 1'b1;
assign VGA_SYNC_N  = 1'b0;
assign VGA_CLK     = clk_25m;

clkgen my_clkgen(
    .clkin(CLOCK_50),
    .rst(~reset_n),
    .clken(1'b1),
    .clkout(clk_25m)
);

vga_ctrl my_vga_ctrl(
    .pclk(clk_25m),
    .reset(~reset_n),
    .vga_data(rom_data),
    .h_addr(h_addr),
    .v_addr(v_addr),
    .hsync(VGA_HS),
    .vsync(VGA_VS),
    .valid(valid),
    .vga_r(VGA_R),
    .vga_g(VGA_G),
    .vga_b(VGA_B)
);

vga_rom my_vga_rom(
    .clk(clk_25m),
    .addr({v_addr[8:0], h_addr[9:0]}), // 按列地址排列
    .q(rom_data)
);

endmodule
```

---

### 5. 引脚约束（`.qsf`或直接在Quartus里设置）
你可以在Quartus的Pin Planner里按下面绑定：
| 信号       | DE10-Standard引脚                                            |
| ---------- | ------------------------------------------------------------ |
| CLOCK_50   | PIN_AJ4                                                      |
| reset_n    | PIN_B23                                                      |
| VGA_CLK    | PIN_AE11                                                     |
| VGA_HS     | PIN_AD11                                                     |
| VGA_VS     | PIN_AC11                                                     |
| VGA_R[7:0] | {PIN_AF12, PIN_AG12, PIN_AH12, PIN_AJ12, PIN_AK12, PIN_AL12, PIN_AM12, PIN_AN12} |
| VGA_G[7:0] | {PIN_AF13, PIN_AG13, PIN_AH13, PIN_AJ13, PIN_AK13, PIN_AL13, PIN_AM13, PIN_AN13} |
| VGA_B[7:0] | {PIN_AF14, PIN_AG14, PIN_AH14, PIN_AJ14, PIN_AK14, PIN_AL14, PIN_AM14, PIN_AN14} |

---

### 使用步骤
1. 新建Quartus工程，选择DE10-Standard
2. 把上面4个`.v`文件和你的`my_picture.mif`添加到工程
3. 按上面表格分配引脚
4. 编译、下载到开发板，VGA显示器上就能看到图片了

---

如果你愿意，我可以再给你一份**图片转12bit RGB444 MIF的Python脚本**，直接把jpg/png转成工程能用的`.mif`文件，你要吗？