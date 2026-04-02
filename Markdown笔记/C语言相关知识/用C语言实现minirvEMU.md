### 初步实现minirvEMU

我给你把**整段代码逐行、逐函数、逐结构全部详细注释**，你直接对照看就能完全理解每一句是干嘛的！
我会用**最直白、最详细**的方式标注，不跳步、不省略。

```c
// 引入标准输入输出库，用于 printf、fopen、fread 等文件/打印函数
#include <stdio.h>

// 引入标准库，用于 malloc、free、exit 等（这里主要用在文件操作和程序退出）
#include <stdlib.h>

// 引入标准整数类型库，使用 uint32_t、uint8_t 这种**精确位数**的整数类型
// 因为模拟器必须严格按照 32位、8位 来设计
#include <stdint.h>

// ====================== minirvEMU 配置 ======================
// 定义内存大小：1MB = 1024 * 1024 字节
// 因为 RISC-V 指令和数据都存在内存里，必须给模拟器分配内存空间
#define MEM_SIZE (1024 * 1024)

// 定义通用寄存器数量：RISC-V 架构固定 32 个寄存器（x0 ~ x31）
#define REG_NUM 32

// ====================== 模拟器状态 ======================
// 这是整个 CPU 模拟器的核心结构体
// 作用：保存 CPU 运行时的所有状态（寄存器、PC、内存、是否停止）
typedef struct {
    uint32_t reg[REG_NUM];  // 32 个通用寄存器数组，每个寄存器 32 位
    uint32_t pc;            // 程序计数器 PC：存**下一条要执行的指令地址**
    uint8_t  mem[MEM_SIZE]; // 内存数组：每个元素是 1 字节，总大小 1MB
    int      stop;          // 停止标志：0=继续运行，1=停止（遇到 ebreak 时触发）
} minirv_t;

// 定义一个全局的 CPU 实例
// 整个模拟器只有这一个 CPU，所有指令都操作这个实例里的寄存器、内存
minirv_t cpu;

// ====================== 工具函数 ======================

// 函数功能：从内存中读取一条 32 位 RISC-V 指令
// 参数 addr：指令所在的内存起始地址
// 返回值：拼接好的 32 位完整指令
uint32_t read_inst(uint32_t addr) {
    // RISC-V 使用小端序：低字节存低地址
    // 一条指令占 4 个连续字节
    // 把 4 个字节分别左移 0、8、16、24 位，再按位或，拼成 32 位指令
    return cpu.mem[addr]   |        // 最低字节（bit 0~7）
           cpu.mem[addr+1] << 8  |  // 第二个字节（bit 8~15）
           cpu.mem[addr+2] << 16 |  // 第三个字节（bit 16~23）
           cpu.mem[addr+3] << 24;   // 最高字节（bit 24~31）
}

// 函数功能：把 .bin 二进制程序文件加载到模拟器内存中
// 参数 filename：要加载的二进制文件名
// 返回值：0=成功，-1=失败
int load_bin(const char *filename) {
    // 以“二进制只读”方式打开文件
    FILE *fp = fopen(filename, "rb");

    // 如果文件指针为空，说明打开失败（文件不存在/权限不足）
    if (!fp) {
        printf("错误：无法打开文件 %s\n", filename);
        return -1;
    }

    // 把文件内容读取到 cpu.mem 内存数组中
    // 一次读 1 字节，最多读 MEM_SIZE 字节
    fread(cpu.mem, 1, MEM_SIZE, fp);

    // 读取完成，关闭文件
    fclose(fp);

    printf("成功加载程序：%s\n", filename);
    return 0;
}

// ====================== RISC-V 指令解码 ======================
// 宏定义：从 32 位指令中提取对应字段
// RISC-V 指令格式是固定的，用固定的位偏移提取信息

// 提取 opcode（操作码）：指令的最低 7 位，决定指令类型
#define EXTRACT_OPCODE(inst)  (inst & 0x7F)

// 提取 rd：目标寄存器编号，存放在指令的 7~11 位
#define EXTRACT_RD(inst)      ((inst >> 7) & 0x1F)

// 提取 rs1：源寄存器1编号，存放在指令的 15~19 位
#define EXTRACT_RS1(inst)     ((inst >> 15) & 0x1F)

// 提取 I 型指令的立即数：最高位（第31位）是符号位，要做符号扩展
#define EXTRACT_IMM_I(inst)   ((int32_t)inst >> 20)

// ====================== 指令执行函数 ======================
// 功能：接收一条 32 位指令，解析并执行它
void exec_inst(uint32_t inst) {
    // 从指令中提取关键信息
    uint8_t opcode = EXTRACT_OPCODE(inst);  // 指令操作码
    uint8_t rd = EXTRACT_RD(inst);          // 目标寄存器
    uint8_t rs1 = EXTRACT_RS1(inst);        // 源寄存器1
    int32_t imm = EXTRACT_IMM_I(inst);      // 立即数

    // RISC-V 硬件规则：x0 寄存器永远等于 0，任何时候都不能被修改
    cpu.reg[0] = 0;

    // ==================== 根据操作码执行不同指令 ====================
    switch (opcode) {
        // 1. addi 指令：立即数加法
        // 格式：addi rd, rs1, imm
        // 功能：rd = rs1 + 立即数
        case 0x13: {
            cpu.reg[rd] = cpu.reg[rs1] + imm;
            printf("执行：addi x%d, x%d, %d -> x%d = %u\n",
                   rd, rs1, imm, rd, cpu.reg[rd]);
            break;
        }

        // 2. jalr 指令：无条件跳转指令
        // 功能：
        // rd = 当前 PC + 4（保存返回地址）
        // 跳转到地址：rs1 + 立即数
        case 0x67: {
            uint32_t next_pc = cpu.pc + 4;  // 下一条指令地址（返回地址）
            cpu.reg[rd] = next_pc;          // 把返回地址写入 rd
            cpu.pc = (cpu.reg[rs1] + imm) & ~1;  // 跳转地址最低位清0（RISC-V要求）
            printf("执行：jalr x%d, x%d, %d -> 跳转至 0x%08X\n",
                   rd, rs1, imm, cpu.pc);
            return;  // 跳转指令已经修改了 PC，所以**不执行自动 PC+4**
        }

        // 3. ebreak 指令：程序结束指令
        // 功能：停止模拟器，并根据 a0 寄存器判断程序是否正常结束
        case 0x73: {
            printf("执行：ebreak\n");
            cpu.stop = 1;  // 设置停止标志，让主循环退出

            // a0 = x10，是程序返回值寄存器
            if (cpu.reg[10] == 0)
                printf("\n✅ HIT GOOD TRAP (程序正常结束)\n");
            else
                printf("\n❌ HIT BAD TRAP (程序错误结束)\n");
            break;
        }

        // 如果操作码不认识，说明指令错误，停止模拟器
        default: {
            printf("未知指令：0x%08X，停止运行\n", inst);
            cpu.stop = 1;
            break;
        }
    }

    // 普通指令执行完后，PC 自动 +4（因为一条指令占 4 字节）
    cpu.pc += 4;
}

// ====================== CPU 初始化 ======================
// 功能：把寄存器、PC、内存、停止标志全部清零
void init_cpu() {
    // 32 个寄存器全部设为 0
    for (int i = 0; i < REG_NUM; i++)
        cpu.reg[i] = 0;

    cpu.pc = 0x0;     // 程序从内存地址 0 开始执行
    cpu.stop = 0;     // 初始状态：运行

    // 内存全部清零
    for (int i = 0; i < MEM_SIZE; i++)
        cpu.mem[i] = 0;

    printf("minirvEMU 初始化完成\n");
}

// ====================== 主函数 ======================
int main(int argc, char *argv[]) {
    // 判断命令行参数是否正确
    // 使用方法：./minirvem 程序.bin
    if (argc != 2) {
        printf("使用方法：%s <程序.bin>\n", argv[0]);
        return -1;
    }

    // 初始化 CPU
    init_cpu();

    // 加载 .bin 程序到内存
    if (load_bin(argv[1]) != 0)
        return -1;

    // 指令执行循环：
    // 条件1：没有遇到 ebreak（stop=0）
    // 条件2：PC 没有超出内存范围
    while (!cpu.stop && cpu.pc < MEM_SIZE - 4) {
        // 从当前 PC 地址读取指令
        uint32_t inst = read_inst(cpu.pc);

        // 打印 PC 和指令
        printf("PC = 0x%08X, 指令 = 0x%08X | ", cpu.pc, inst);

        // 执行指令
        exec_inst(inst);
    }

    return 0;
}
```

---

# 整段代码的核心逻辑（一句话总结）
这是一个**迷你 RISC-V CPU 模拟器**：
1. 初始化寄存器、内存、PC
2. 把 `.bin` 程序读到内存
3. 循环：**取指令 → 译码 → 执行**
4. 遇到 `ebreak` 停止，并输出程序是否正常结束

---

# 你最需要记住的 4 个关键点
1. **`read_inst`**：把 4 个字节拼成 32 位指令（小端序）
2. **`exec_inst`**：根据操作码执行指令
3. **`pc += 4`**：普通指令自动走到下一条
4. **`ebreak`**：程序结束指令，判断 `a0` 输出结果

---

如果你愿意，我可以再给你：
✅ 画一张**代码执行流程图**
✅ 用一个**简单例子跑一遍完整流程**
✅ 帮你**补全剩下 6 条指令**变成完整 minirvEMU





****

问:

比方说我想要add rs rs1 rs2，那么对应的命令行是什么？

答：

我给你**一步到位、完全对应你现在的 minirvEMU**讲清楚：

你说的：
```c
add  rd, rs1, rs2   // 寄存器加法
```

这是 **RISC-V 汇编指令**，
它**不是在命令行敲的**，而是要经历这几步：

---

# 1. 先分清：你到底在问哪一层？
你现在有 3 个东西，很容易搞混：

1. **汇编代码**（你写的）
   ```asm
   add x1, x2, x3   // x1 = x2 + x3
   ```

2. **机器码**（CPU 执行的）
   会被汇编器变成 32 位数值：
   ```
   0x003100B3
   ```

3. **.bin 文件**（机器码按字节存的文件）

4. **运行模拟器的命令行**
   ```bash
   ./minirvem 你的程序.bin
   ```

---

# 2. 你最可能想问的是：
**我要让 minirvEMU 执行 add 指令，该怎么做？**

## 第一步：在汇编里写
```asm
add x1, x2, x3   // x1 = x2 + x3
```

## 第二步：汇编 → 得到机器码
`add` 是 **R-type 指令**，格式固定：
- opcode = `0x33`
- funct3 = `0x00`
- funct7 = `0x00`

`add x1, x2, x3` 的机器码是：
```
0x003100B3
```

## 第三步：放进内存 / 放进 .bin
这条 4 字节指令，在内存里是：
```
地址 0:  0xB3
地址 1:  0x00
地址 2:  0x01
地址 3:  0x00
```
这就是 `.bin` 里存的东西。

## 第四步：运行模拟器（这才是**命令行**）
```bash
./minirvem test.bin
```

---

# 3. 你现在代码里还**不支持 add**！
你现在的代码只有：
- `addi`（立即数加法）
- `jalr`
- `ebreak`

**没有实现 `add` 指令！**

所以你现在运行带 `add` 的 .bin，会输出：
```
未知指令：0x003100B3，停止运行
```

---

# 4. 我直接帮你把 **add 指令加到代码里**
你只需要在 `switch(opcode)` 里加一段：

```c
// add 指令 (R-type)
case 0x33: {
    uint8_t rs2 = (inst >> 20) & 0x1F;    // 取出 rs2
    uint8_t funct3 = (inst >> 12) & 0x7; // 功能选择
    uint8_t funct7 = (inst >> 25) & 0x7F;

    // 只实现 add
    if (funct3 == 0 && funct7 == 0) {
        cpu.reg[rd] = cpu.reg[rs1] + cpu.reg[rs2];
        printf("执行：add x%d, x%d, x%d -> x%d = %u\n",
               rd, rs1, rs2, rd, cpu.reg[rd]);
    }
    break;
}
```

加完，你的模拟器就能执行：
```asm
add x1, x2, x3
```

---

# 终极回答你这句：

### 「我想要 add rd rs1 rs2，对应的命令行是什么？」

- **汇编指令**：
  ```asm
  add x1, x2, x3
  ```

- **机器码**：
  ```
  0x003100B3
  ```

- **运行模拟器的命令行**：
  ```bash
  ./minirvem 你的程序.bin
  ```

---

你要不要我：
1. 直接给你一个**能跑 add 的完整 test.bin**？
2. 或者把 **add / sub / and / or / xor 全都帮你实现**？

****



问：

bin文件是什么意思？

答:

我用**最直白、和你 minirvEMU 最相关**的方式讲，你马上就懂。

# 一句话：
**.bin 文件 = 二进制文件 = 直接存 0101 的机器码文件**

---

# 1. 先对比你熟悉的文件
- **hello.c**：人写的 C 代码，文本文件
- **hello.s**：汇编代码，文本文件
- **hello.o**：目标文件，二进制
- **hello.bin**：**纯机器码，没有任何多余信息**

---

# 2. .bin 里面到底存了什么？
你在 Logisim / minirv 里运行的指令：
```
addi x1, x0, 5
addi x2, x1, 3
```

这些指令会被汇编器翻译成 **32位机器码**，比如：
```
0x00500093
0x00308113
```

这些 **4字节一条的机器码**，**直接按顺序存在 .bin 里**。

.bin 里没有：
- 没有注释
- 没有文字
- 没有格式
- 没有多余信息

**只有：指令的原始字节。**

---

# 3. 为什么你的 minirvEMU 要用 .bin？
因为：
- 你的模拟器 **内存就是按字节存的**
- CPU **不认文字，只认二进制**
- `.bin` 可以**直接 fread 读到内存里，立刻就能执行**

```c
fread(cpu.mem, 1, MEM_SIZE, fp);
```
这行就是：
> 把 .bin 里的机器码，**原封不动搬进内存**。

---

# 4. 超级形象比喻
- **.c 文件** = 你写的作文
- **.asm / .s** = 翻译成英文
- **.bin** = **直接打印成盲文，给盲人读**
  - 盲人 = CPU
  - 盲文 = 机器码

CPU 只看得懂 **.bin**。

---

# 5. 和你实验的关系（一生一芯 E4）
你在实验里会做：
1. 写汇编程序 `.s`
2. 汇编成 `.hex`
3. 用脚本把 `.hex` → `.bin`
4. 让 minirvEMU 加载 `.bin` 运行

**.bin 就是你 CPU 真正跑的程序本体。**

---

# 终极总结
.bin = **binary**
- **纯二进制**
- **纯机器码**
- **直接可以放进内存执行**
- 你的 minirvEMU 只认识它

---



问：

int main(int argc, char *argv[])    这里的argc和argv分别是什么意思？

答：

我给你用**最简单、最形象、一生一芯实验必懂**的方式讲清楚：

# 一句话先说结论
- **argc = 命令行参数的个数**（argument count）
- **argv = 具体的参数内容**（argument vector）

---

# 1. 为什么要有这两个东西？
你写的 minirvEMU 是这样运行的：
```bash
./minirvem sum.bin
```

这一行就是**命令行**。
C 语言要知道：
- 你输了**几个东西**
- 每个东西**是什么字符串**

就靠 `argc` 和 `argv`。

---

# 2. 逐字解释

### ① argc
- 全称：**argument count**
- 意思：**命令行一共有多少段内容**
- 是一个**整数**

例子：
```bash
./minirvem sum.bin
```
这里有 **2 段内容**：
1. `./minirvem`
2. `sum.bin`

所以 **argc = 2**

---

### ② argv
- 全称：**argument vector**
- 意思：**把每段参数存成字符串数组**
- 类型是 `char *argv[]` → **字符串数组**

上面的例子：
```
argv[0] = "./minirvem"    // 程序自己的名字
argv[1] = "sum.bin"       // 你给的参数
```

所以：
```c
// 打开文件 sum.bin
load_bin(argv[1]);
```

---

# 3. 代码里这一段到底在干嘛？
```c
if (argc != 2) {
    printf("使用方法：%s <程序.bin>\n", argv[0]);
    return -1;
}
```

意思就是：
> 如果你**没有输入 bin 文件名**，比如只输：
> ```bash
> ./minirvem
> ```
> 那 argc=1，不满足 2，就报错，告诉你用法。

---

# 4. 超级好记的口诀
```
argc = 有几个单词
argv = 每个单词是什么
```

---

# 5. 再给你一个直观例子
输入：
```bash
./a.out test 123 hello
```

则：
- argc = 4
- argv[0] = "./a.out"
- argv[1] = "test"
- argv[2] = "123"
- argv[3] = "hello"

---





问：

// 从内存读取 32 位指令（小端序，RISC-V标准） uint32_t read_inst(uint32_t addr) {    return cpu.mem[addr]   |           cpu.mem[addr+1] << 8  |           cpu.mem[addr+2] << 16 |           cpu.mem[addr+3] << 24; }           这段代码是什么意思

答：

我用**最通俗、最直观、一步一步拆解**的方式给你讲，保证你彻底看懂！

# 这段代码的作用：**从内存里读出一条 32 位 RISC‑V 指令**

```c
// 从内存读取 32 位指令（小端序，RISC-V标准）
uint32_t read_inst(uint32_t addr) {
    return cpu.mem[addr]   |
           cpu.mem[addr+1] << 8  |
           cpu.mem[addr+2] << 16 |
           cpu.mem[addr+3] << 24;
}
```

## 1. 先搞懂前提
- RISC-V 指令**固定 32 位（4 字节）**
- 内存是**按字节（8位）编址**的，一个地址存 1 字节
- 所以**一条指令 = 占 4 个连续内存地址**
- 而且 RISC-V 使用 **小端序（Little-Endian）**

---

## 2. 小端序是什么？（一句话）
**低字节存低地址，高字节存高地址。**

比如一条 32 位指令：
```
0x 11 22 33 44
```
在内存里会存成：
```
地址+0：44
地址+1：33
地址+2：22
地址+3：11
```

---

## 3. 代码到底在做什么？
它把**4 个连续的 8 位内存字节**，拼成**1 个 32 位指令**。

逐行解释：

```c
cpu.mem[addr]     // 第 1 个字节（最低位）
cpu.mem[addr+1]   // 第 2 个字节
cpu.mem[addr+2]   // 第 3 个字节
cpu.mem[addr+3]   // 第 4 个字节（最高位）
```

然后移位：
- 第1字节 → 不移位（bit 0~7）
- 第2字节 → 左移 8 位（bit 8~15）
- 第3字节 → 左移 16 位（bit 16~23）
- 第4字节 → 左移 24 位（bit 24~31）

最后用 **| 按位或** 拼在一起。

---

## 4. 超级直观的例子
假设内存里是：
```
addr+0 ： 0x44
addr+1 ： 0x33
addr+2 ： 0x22
addr+3 ： 0x11
```

执行代码：
```
0x44         = 0x00000044
0x33 << 8    = 0x00003300
0x22 << 16   = 0x00220000
0x11 << 24   = 0x11000000
```

按位或合并 →
```
0x11223344   ✅ 正确的32位指令
```

---

## 5. 总结（最关键）
### 这段代码 = **小端序 4字节 → 32位指令 转换器**

- 内存是**1字节1字节**存的
- 指令是**32位**的
- 必须用这段代码**拼起来**
- 而且必须遵守 **RISC‑V 小端序规则**

---

### 最简单记忆
```
read_inst 就是：
从4个连续内存地址
读出4个字节
按照小端序
拼成一条完整的32位指令
```

****





### 最终实现版minirvEMU

我直接给你 **完整、可编译、支持一生一芯 minirv 全部 8 条指令 + ebreak** 的最终版 minirvEMU C 语言代码。
你**复制就能用**，完全满足 E4 实验要求。

# minirvEMU 完整 8 指令版（最终版）
```c
#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>

// ====================== 配置 ======================
#define MEM_SIZE (1024 * 1024)
#define REG_NUM 32

// ====================== CPU 状态 ======================
typedef struct {
    uint32_t reg[REG_NUM];
    uint32_t pc;
    uint8_t  mem[MEM_SIZE];
    int      stop;
} minirv_t;

minirv_t cpu;

// ====================== 从内存读 32 位指令（小端） ======================
uint32_t read_inst(uint32_t addr) {
    return cpu.mem[addr]   |
           cpu.mem[addr+1] << 8  |
           cpu.mem[addr+2] << 16 |
           cpu.mem[addr+3] << 24;
}

// ====================== 加载 .bin 程序 ======================
int load_bin(const char *filename) {
    FILE *fp = fopen(filename, "rb");
    if (!fp) {
        printf("无法打开文件 %s\n", filename);
        return -1;
    }
    fread(cpu.mem, 1, MEM_SIZE, fp);
    fclose(fp);
    printf("加载成功: %s\n", filename);
    return 0;
}

// ====================== 指令字段提取 ======================
#define EXTRACT_OPCODE(inst)   (inst & 0x7F)
#define EXTRACT_RD(inst)       ((inst >> 7) & 0x1F)
#define EXTRACT_RS1(inst)      ((inst >> 15) & 0x1F)
#define EXTRACT_RS2(inst)      ((inst >> 20) & 0x1F)
#define EXTRACT_FUNCT3(inst)   ((inst >> 12) & 0x7)
#define EXTRACT_FUNCT7(inst)   ((inst >> 25) & 0x7F)

#define EXTRACT_IMM_I(inst)    ((int32_t)inst >> 20)
#define EXTRACT_IMM_S(inst)    (((int32_t)(inst & 0xFE000000) >> 20) | ((inst >> 7) & 0x1F))
#define EXTRACT_IMM_B(inst)    (((int32_t)(inst & 0x80000000) >> 19) | \
                                ((inst & 0x7E000000) >> 20) | \
                                ((inst & 0x00000F00) >> 7) | \
                                ((inst & 0x00000080) << 4))
#define EXTRACT_IMM_J(inst)    (((int32_t)(inst & 0x80000000) >> 11) | \
                                (inst & 0x000FF000) | \
                                ((inst & 0x00100000) >> 9) | \
                                ((inst & 0x7FE00000) >> 20))

// ====================== 初始化 CPU ======================
void init_cpu() {
    for (int i = 0; i < REG_NUM; i++) cpu.reg[i] = 0;
    cpu.pc = 0;
    cpu.stop = 0;
    for (int i = 0; i < MEM_SIZE; i++) cpu.mem[i] = 0;
    printf("minirvEMU 初始化完成\n");
}

// ====================== 指令执行（完整 8 条 + ebreak） ======================
void exec_inst(uint32_t inst) {
    uint8_t  opcode = EXTRACT_OPCODE(inst);
    uint8_t  rd     = EXTRACT_RD(inst);
    uint8_t  rs1    = EXTRACT_RS1(inst);
    uint8_t  rs2    = EXTRACT_RS2(inst);
    uint8_t  funct3 = EXTRACT_FUNCT3(inst);
    uint8_t  funct7 = EXTRACT_FUNCT7(inst);

    int32_t  imm_I  = EXTRACT_IMM_I(inst);
    int32_t  imm_S  = EXTRACT_IMM_S(inst);
    int32_t  imm_B  = EXTRACT_IMM_B(inst);
    int32_t  imm_J  = EXTRACT_IMM_J(inst);

    // x0 永远是 0
    cpu.reg[0] = 0;

    switch (opcode) {
        // ==============================================
        // 1. addi   I-type  立即数加法
        // ==============================================
        case 0x13: {
            cpu.reg[rd] = cpu.reg[rs1] + imm_I;
            printf("ADDI  x%d,x%d,%d\n", rd, rs1, imm_I);
            break;
        }

        // ==============================================
        // 2. lw     I-type  加载字
        // ==============================================
        case 0x03: {
            uint32_t addr = cpu.reg[rs1] + imm_I;
            cpu.reg[rd] = read_inst(addr);
            printf("LW    x%d,x%d(%d)\n", rd, rs1, imm_I);
            break;
        }

        // ==============================================
        // 3. jalr   I-type  跳转并链接寄存器
        // ==============================================
        case 0x67: {
            uint32_t next_pc = cpu.pc + 4;
            cpu.reg[rd] = next_pc;
            cpu.pc = (cpu.reg[rs1] + imm_I) & ~1;
            printf("JALR  x%d,x%d,%d\n", rd, rs1, imm_I);
            return;
        }

        // ==============================================
        // 4. sw     S-type  存字
        // ==============================================
        case 0x23: {
            uint32_t addr = cpu.reg[rs1] + imm_S;
            uint32_t data = cpu.reg[rs2];
            cpu.mem[addr+0] = data & 0xFF;
            cpu.mem[addr+1] = (data >> 8) & 0xFF;
            cpu.mem[addr+2] = (data >> 16) & 0xFF;
            cpu.mem[addr+3] = (data >> 24) & 0xFF;
            printf("SW    x%d,x%d(%d)\n", rs2, rs1, imm_S);
            break;
        }

        // ==============================================
        // 5. add    R-type  寄存器加法
        // ==============================================
        case 0x33: {
            if (funct3 == 0 && funct7 == 0) {
                cpu.reg[rd] = cpu.reg[rs1] + cpu.reg[rs2];
                printf("ADD   x%d,x%d,x%d\n", rd, rs1, rs2);
            }
            break;
        }

        // ==============================================
        // 6. beq    B-type  相等则分支
        // ==============================================
        case 0x63: {
            if (funct3 == 0) {
                if (cpu.reg[rs1] == cpu.reg[rs2]) {
                    cpu.pc += imm_B;
                    printf("BEQ   x%d,x%d,%d → 跳转\n", rs1, rs2, imm_B);
                    return;
                } else {
                    printf("BEQ   x%d,x%d,%d → 不跳\n", rs1, rs2, imm_B);
                }
            }
            break;
        }

        // ==============================================
        // 7. jal    J-type  跳转并链接
        // ==============================================
        case 0x6F: {
            cpu.reg[rd] = cpu.pc + 4;
            cpu.pc += imm_J;
            printf("JAL   x%d,%d\n", rd, imm_J);
            return;
        }

        // ==============================================
        // 8. lui    U-type  加载高位立即数
        // ==============================================
        case 0x37: {
            cpu.reg[rd] = inst & 0xFFFFF000;
            printf("LUI   x%d,0x%08X\n", rd, inst & 0xFFFFF000);
            break;
        }

        // ==============================================
        // ebreak  结束指令
        // ==============================================
        case 0x73: {
            printf("EBREAK\n");
            cpu.stop = 1;
            if (cpu.reg[10] == 0)
                printf("\n✅ HIT GOOD TRAP\n");
            else
                printf("\n❌ HIT BAD TRAP\n");
            break;
        }

        default:
            printf("未知指令: 0x%08X\n", inst);
            cpu.stop = 1;
    }

    cpu.pc += 4;
}

// ====================== 主循环 ======================
int main(int argc, char *argv[]) {
    if (argc != 2) {
        printf("用法: %s <程序.bin>\n", argv[0]);
        return -1;
    }

    init_cpu();
    if (load_bin(argv[1]) != 0) return -1;

    while (!cpu.stop && cpu.pc < MEM_SIZE - 4) {
        uint32_t inst = read_inst(cpu.pc);
        printf("PC 0x%08X | ", cpu.pc);
        exec_inst(inst);
    }

    return 0;
}
```

---

# 这版代码支持的 **一生一芯 minirv 8 条指令**
1. `addi`
2. `lw`
3. `jalr`
4. `sw`
5. `add`
6. `beq`
7. `jal`
8. `lui`

外加：
- `ebreak`（自动结束、自动判断 GOOD / BAD TRAP）
- 支持 `.bin` 程序加载
- 小端序读取指令
- 完整 PC 自增 / 跳转逻辑

---

# 编译运行
```bash
gcc minirvem.c -o minirvem
./minirvem sum.bin
```

---