### 状态机的两大类型

Moore型是状态机的两大类型之一（另一类是Mealy型），核心区别在**输出的决定方式**：

英 /mʊə(r)/

美 /mʊr/

**中文翻译**

- **摩尔**

在你这道题里的意思

**Moore machine = 摩尔型状态机**

| 类型    | 输出由什么决定                | 通俗例子                                                     |
| ------- | ----------------------------- | ------------------------------------------------------------ |
| Moore型 | 仅由「当前状态」决定          | 电梯：到3楼（状态）就亮3楼灯（输出），和按哪个键（输入）无关 |
| Mealy型 | 由「当前状态 + 输入」共同决定 | 电梯：到3楼（状态）且按开门键（输入），才开门（输出）        |

### Mealy

**音标**

英 /ˈmiːli/

美 /ˈmiːli/

**中文翻译**

- **米利**（音译）

在数字电路 / 状态机中的含义

**Mealy machine = 米利型状态机**

****

例一

### 问：<img src="C:\Users\lenovo\AppData\Roaming\Typora\typora-user-images\image-20260311195615843.png" alt="image-20260311195615843" style="zoom: 50%;" />



### 答：

这是一个**2状态摩尔型有限状态机（Moore FSM）**，特点是**输出只由当前状态决定**，与输入无关；同时使用**异步复位（areset）**，复位后强制进入状态B。

- **状态定义**：
  - **状态B**：输出 `out = 1`，复位后默认进入此状态
  - **状态A**：输出 `out = 0`
- **输入信号**：`clk`（时钟）、`areset`（异步复位）、`in`（控制输入）
- **输出信号**：`out`（摩尔型输出）

---

### 二、状态转移规则
状态机在**时钟上升沿**根据当前状态和输入`in`进行状态跳转，异步复位`areset`有效时会立即跳转到状态B，不受时钟限制。

| 当前状态 | 输入`in` | 下一状态 | 输出`out` |
| -------- | -------- | -------- | --------- |
| B        | 0        | A        | 1         |
| B        | 1        | B        | 1         |
| A        | 0        | B        | 0         |
| A        | 1        | A        | 0         |

**`in` 是什么？**

`in` 就是 **外部输入信号**。

它的含义就是：

- 来自外部的 **1 位控制输入**
- 决定状态机 “下一步跳转到哪个状态”

结合状态图：

- 当 `in = 0` 时，状态机 **切换**（B→A、A→B）
- 当 `in = 1` 时，状态机 **保持不变**（B→B、A→A）

也就是说，`in` 就是状态转移里的 “控制条件”

**直观理解**：

- 当处于状态B（out=1）时：
  - 若输入`in=0` → 跳转到A（out变为0）
  - 若输入`in=1` → 保持在B（out仍为1）
- 当处于状态A（out=0）时：
  - 若输入`in=0` → 跳转到B（out变为1）
  - 若输入`in=1` → 保持在A（out仍为0）

****

### `state` 是什么？

`state` 是 **状态寄存器（当前状态）**。

它的作用：

- 存储当前状态机处于哪一个状态（A 或 B）

- 由时钟沿（`posedge clk`）更新

- 用来决定下一个状态（next）以及输出 out

  ****

### 三、异步复位的作用
异步复位`areset`是**高有效**（通常为高电平）：
- 只要`areset = 1`，无论时钟处于什么状态、当前在哪个状态，都会**立即强制回到状态B**，输出`out`立刻变为1
- 当`areset = 0`时，状态机才会在时钟驱动下按转移规则运行

---

### 四、等价电路视角（提示里的TFF）
提示提到这是一个**T输入反转的T触发器（T Flip-Flop）**：
- T触发器的核心是：当T=1时，时钟沿到来后输出翻转；T=0时保持不变
- 这里的状态机等价于：
  - 状态B对应`out=1`，状态A对应`out=0`
  - 输入`in`取反后作为T触发器的T端：`T = ~in`
  - 当`in=0` → `T=1` → 输出翻转（B↔A）
  - 当`in=1` → `T=0` → 输出保持（B→B，A→A）
- 异步复位`areset`直接将触发器置位（set）到`out=1`（即状态B）

---

### 五、Verilog实现思路（参考）
```verilog
module top_module (
	input clk,
	input in,
	input areset,
	output out
);

	parameter A=0, B=1;
	reg state;
	reg next;
    always@(*) begin
		case (state)
			A: next = in ? A : B;
			B: next = in ? B : A;
		endcase
    end
    always @(posedge clk, posedge areset) begin
		if (areset) state <= B;
        else state <= next;
	end
	assign out = (state==B);
endmodule 
```

---

### 六、运行示例
假设初始复位后处于状态B（out=1）：
1. 时钟上升沿，`in=0` → 跳转到A，`out=0`
2. 下一个时钟上升沿，`in=1` → 保持A，`out=0`
3. 下一个时钟上升沿，`in=0` → 跳转到B，`out=1`
4. 若此时`areset=1` → 立即回到B，`out=1`，不受时钟影响

---

### parameter

英 /pəˈræmɪtə(r)/

美 /pəˈræmɪtər/

意思：**参数**

### 一、parameter 是什么？

`parameter` 是 Verilog 中的**参数**，本质是**模块内的常量**，也常被称为“编译时常量”——它的值在代码编译阶段就确定，运行时（仿真/综合）无法修改，作用是让代码更灵活、可复用。

你可以把它理解成编程里的“常量”（比如 C 语言的 `#define` 或 `const`），核心目的是**用一个名字代替固定数值**，方便修改和维护。

### 二、为什么要用 parameter？
举个简单例子：如果你的状态机需要定义“状态B对应数值1”，直接写 `1'b1` 没问题，但如果后续要修改，就得逐个找、逐个改；用 `parameter` 定义后，只改一处即可：
```verilog
// 不用parameter：硬编码，修改麻烦
always @(*) begin
    if (current_state == 1'b1) // 直接写数值，可读性差
        ...
end

// 用parameter：语义清晰，修改方便
parameter STATE_B = 1'b1; // 定义参数
parameter STATE_A = 1'b0;
always @(*) begin
    if (current_state == STATE_B) // 用参数名，一眼能看懂
        ...
end
```

---

### 三、parameter 的核心用法
#### 1. 基础定义（模块内）
```verilog
// 格式：parameter [数据类型] 参数名 = 初始值;
parameter WIDTH = 8;          // 定义数据位宽为8
parameter DELAY = 10;         // 定义延迟为10个时钟周期
parameter STATE_B = 1'b1;     // 状态B的数值
parameter CLK_FREQ = 50_000_000; // 时钟频率50MHz（下划线仅为易读）
```

#### 2. 模块实例化时重定义（最常用）
`parameter` 可以在实例化模块时被覆盖，实现“一个模块适配多种场景”，这是它最核心的价值：
```verilog
// 定义一个带参数的通用计数器模块
module counter #(
    parameter COUNT_MAX = 100 // 默认最大值100
)(
    input clk,
    input rst,
    output reg [7:0] count
);
always @(posedge clk or posedge rst) begin
    if (rst) count <= 0;
    else if (count == COUNT_MAX) count <= 0;
    else count <= count + 1;
end
endmodule

// 实例化1：计数器最大值50（覆盖默认的100）
counter #(.COUNT_MAX(50)) cnt1(
    .clk(clk),
    .rst(rst),
    .count(count1)
);

// 实例化2：计数器最大值200（复用同一个模块）
counter #(.COUNT_MAX(200)) cnt2(
    .clk(clk),
    .rst(rst),
    .count(count2)
);
```

---

### 四、parameter 的关键特性
1. **作用域**：默认只在定义它的模块内有效，子模块不会继承（除非用 `defparam`，但不推荐）；
2. **不可修改**：运行时（仿真/综合后）不能像变量一样赋值（比如 `WIDTH = 16;` 是错误的）；
3. **数据类型**：默认是 `wire` 型，也可以显式指定（如 `parameter integer DELAY = 10;`）；
4. **区别于 `localparam`**：`localparam` 是“局部参数”，只能在模块内定义，实例化时**不能被覆盖**，适合定义“仅模块内部使用的常量”。

---

### 总结
1. `parameter` 是 Verilog 中的**编译期常量**，用于替代硬编码数值，提升代码可读性和复用性；
2. 核心优势是**实例化时可重定义**，能让一个模块适配不同参数场景（比如不同位宽、不同状态值）；
3. 在状态机中，用 `parameter` 定义状态名（如 `STATE_A/STATE_B`），比直接写数值更易维护。