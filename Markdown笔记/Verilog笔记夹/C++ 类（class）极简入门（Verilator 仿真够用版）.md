### C++ 类（class）极简入门（Verilator 仿真够用版）
核心一句话：**类 = 把「数据」和「操作数据的函数」打包成一个自定义的「模块/对象」**，Verilator 里就是用它来封装你的 Verilog 电路模块。

---

#### 一、类的基本语法（最简模板）
```cpp
// 1. 定义类（相当于电路模块的蓝图）
class 类名 {
    // 2. 成员变量（相当于电路的输入/输出/内部信号）
public:  // 外部可访问（Verilator 里必须用 public，方便 C++ 读写）
    数据类型 变量名;

    // 3. 成员函数（相当于电路的操作/计算逻辑）
    返回值类型 函数名(参数) {
        // 函数体
    }
};

// 4. 实例化对象（相当于把蓝图变成真实电路）
类名 对象名;
```

---

####二、Verilator 里最常用的 3 个核心用法
### 1. 定义类 + 实例化（最基础）
```cpp
// 定义类（对应你的 Verilog top 模块）
class Vtop {
public:
    // 成员变量：对应 Verilog 的输入 a、b，输出 f
    bool a, b, f;

    // 成员函数：对应 Verilog 的组合逻辑计算（eval() 是 Verilator 标准写法）
    void eval() {
        f = a ^ b;  // 就是你 Verilog 里的 assign f = a ^ b;
    }
};

// 实例化对象（创建一个真实的 top 电路实例）
Vtop top;
```

#### 2. 访问成员（读写电路信号）
用 `对象名.成员名` 直接读写，Verilator 里就是用这个给电路加激励、读结果：
```cpp
// 给输入赋值（加激励）
top.a = 1;
top.b = 0;

// 调用计算函数（跑电路）
top.eval();

// 读输出结果
printf("f = %d\n", top.f);  // 输出 f = 1
```

#### 3. 构造函数（初始化电路，Verilator 自动生成）
类实例化时自动执行的函数，用来初始化信号，Verilator 会帮你写好，你只需要知道它的作用：
```cpp
class Vtop {
public:
    bool a, b, f;

    // 构造函数：实例化时自动调用，初始化所有信号为 0
    Vtop() : a(0), b(0), f(0) {}

    void eval() {
        f = a ^ b;
    }
};

// 实例化时自动执行构造函数，a/b/f 初始都是 0
Vtop top;
```

---

#### 三、Verilator 里的真实对应关系（秒懂）
| C++ 类的概念      | Verilog 电路对应                      | 作用             |
| ----------------- | ------------------------------------- | ---------------- |
| `class Vtop`      | `module top`                          | 电路模块的蓝图   |
| 成员变量 `a/b/f`  | Verilog 输入/输出端口                 | 电路的信号       |
| 成员函数 `eval()` | `assign` 组合逻辑 / `always` 时序逻辑 | 电路的计算逻辑   |
| `Vtop top`        | 模块实例化                            | 生成真实电路     |
| `top.a = 1`       | 给输入端口赋值                        | 给电路加测试激励 |

---

#### 四、极简总结（记这 4 句就够）
1.  **类 = 封装数据+函数的自定义模块**，Verilator 用它封装 Verilog 电路
2.  **`public:` 必须加**，否则 C++ 读不到电路信号
3.  **`对象名.成员名` 读写信号**，是给电路加激励、读结果的核心
4.  **`eval()` 是 Verilator 标准函数**，调用它就是让电路跑一次计算

---

#### 五、你直接能用的完整示例（对应双控开关）
```cpp
#include "verilated.h"
#include "Vtop.h"  // Verilator 自动生成的 Vtop 类头文件

int main() {
    // 1. 实例化 Vtop 类（创建电路对象）
    Vtop top;

    // 2. 给输入加激励，跑电路，读结果
    top.a = 0; top.b = 0; top.eval(); printf("a=0,b=0,f=%d\n", top.f);
    top.a = 0; top.b = 1; top.eval(); printf("a=0,b=1,f=%d\n", top.f);
    top.a = 1; top.b = 0; top.eval(); printf("a=1,b=0,f=%d\n", top.f);
    top.a = 1; top.b = 1; top.eval(); printf("a=1,b=1,f=%d\n", top.f);

    return 0;
}
```
这个就是你用 Verilator 仿真双控开关的完整 C++ 代码，完全基于类的基本用法，直接就能跑。