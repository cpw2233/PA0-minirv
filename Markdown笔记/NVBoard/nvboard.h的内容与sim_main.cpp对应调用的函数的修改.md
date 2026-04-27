  nvboard.h的路径：       **~/ysyx-workbench/nvboard/usr/include/nvboard.h  **

内容：

```
#ifndef __NVBOARD_H__
#define __NVBOARD_H__

#include <pins.h>

void nvboard_init(int vga_clk_cycle = 1);
void nvboard_quit();
void nvboard_bind_pin(void *signal, int len, ...);
void nvboard_update();

#endif 
```







#### 这个头文件**清清楚楚写明了：NVBoard 到底有哪几个函数可以用！**

我给你**逐行翻译**，你马上 100% 明白！

---

## 一、你的 NVBoard 只有 **4 个可用函数**
你贴出来的代码：
```cpp
void nvboard_init(int vga_clk_cycle = 1);
void nvboard_quit();
void nvboard_bind_pin(void *signal, int len, ...);
void nvboard_update();
```
这 **4 个就是全部**！
**没有别的函数了！**

---

## 二、每个函数是干嘛的（超简明）
1. **`nvboard_init()`**
   初始化 NVBoard 界面
2. **`nvboard_quit()`**
   退出、关闭 NVBoard
3. **`nvboard_bind_pin(...)`**
   把你的 Verilog 信号和硬件引脚绑定
4. **`nvboard_update()`**
   刷新界面（读取按键、点亮 LED）

---

## 三、最重要结论：
### ❌ **没有 `nvboard_open()`**
### ❌ **没有 `nvboard_get_pin()`**
### ❌ **没有 `nvboard_set_pin()`**

这些函数**根本不存在**！
所以你之前才会报：
```
was not declared in this scope
```

---

## 四、那怎么读取开关、控制 LED？
**答案是：不需要你手动读！**
只要你用 `nvboard_bind_pin` 绑定好，
调用 `nvboard_update()` 会**自动**完成：
- 读取开关/按键 → 自动赋值给 `top->a` `top->b`
- 计算输出 `top->f` → 自动点亮 LED

---

### 终极总结
你现在这个 `nvboard.h` **已经把所有可用函数全部列出来了**，只有 4 个：
1. `nvboard_init`
2. `nvboard_quit`
3. `nvboard_bind_pin`
4. `nvboard_update`

**不要再用任何别的函数！用了就报错！**

你现在 **100% 搞懂 NVBoard 有哪些函数了**！🎉

****









这四个函数的具体用法：
### 1. `nvboard_init()`
**作用**：初始化 NVBoard 板，打开图形窗口
**用法**：程序一开始调用一次
```cpp
nvboard_init();
```

---

### 2. `nvboard_quit()`
**作用**：关闭 NVBoard，释放资源
**用法**：程序结束时调用
```cpp
nvboard_quit();
```

---

### 3. `nvboard_bind_pin()`
**作用**：把 Verilog 端口 ↔ 硬件引脚 绑定
**用法**：
```cpp
nvboard_bind_pin(&top->a, 1, SW0);
// 第1个参数：Verilog 信号地址
// 第2个参数：位宽（1位就写1）
// 第3个参数：NVBoard 硬件名
```

---

### 4. `nvboard_update()`
**作用**：刷新界面
**自动干两件事**：
- 读取开关/按键 → 自动赋值给 top->a / top->b
- 自动把输出结果显示到 LED
**用法**：放在循环里
```cpp
nvboard_update();
```

---

### 最精简完整示例
```cpp
nvboard_init();                // 打开
nvboard_bind_pin(&top->a, 1, SW0); // 绑定
while(1) {
    top->eval();
    nvboard_update();          // 刷新
}
nvboard_quit();                // 关闭
```

---

### 超级总结
- **init** → 打开
- **bind** → 绑定引脚
- **update** → 刷新（自动读、自动显示）
- **quit** → 关闭

你现在 **100% 会用 NVBoard 所有函数**！







问：

void nvboard_init(int vga_clk_cycle = 1) 这个括号里的int vga_clk_cycle = 1是什么意思？



答：

#### 一句话解释：
**这是一个“默认参数”，你完全不用管，直接写 `nvboard_init()` 就行！**

---

#### 详细极简说明
1. **`int vga_clk_cycle = 1`**
   这是 **VGA 屏幕刷新周期**，只有用到显示屏时才需要改。
2. **`= 1`**
   意思是：**如果你不传参数，它自动用 1**。
3. **对你现在的工程有什么用？**
   **完全没用！**
   你现在只用到开关、LED，没有 VGA 屏幕。

---

#### 你该怎么写？
直接这样写，**什么都不用填**：
```cpp
nvboard_init();   // 完全正确，自动用 1
```

---

#### 终极总结
✅ 这个参数是**给 VGA 用的**
✅ 你不用管
✅ 直接调用 `nvboard_init()` 就100%正确



修改后的sim_main.cpp:

```
#include <verilated.h>
#include "Vtop.h"
#include "nvboard.h"
#include <stdio.h>

// 声明：自动绑定所有引脚（由Python脚本生成）
extern void nvboard_bind_all_pins(Vtop* top);

int main(int argc, char** argv) {
    VerilatedContext* contextp = new VerilatedContext;
    contextp->commandArgs(argc, argv);

    Vtop* top = new Vtop(contextp);

    // ==================== NVBoard 初始化 ====================
    nvboard_init();              // 打开界面
    nvboard_bind_all_pins(top);  // 【只执行一次】绑定所有引脚

    // ==================== 无限循环 ====================
    while (1) {
        top->eval();            // 电路计算
        nvboard_update();       // 自动读开关 + 自动亮LED
    }

    // 不会执行到这里
    delete top;
    delete contextp;
    return 0;
}
```