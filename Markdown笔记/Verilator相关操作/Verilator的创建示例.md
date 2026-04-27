[Verilator](https://www.veripool.org/ftp/verilator_doc.pdf)

点开这个，括号里的是Verilator官方手册

其中的第二章教了如何创建一个示例去运行

接下来就是这个内容：

2.1示例:创建二进制执行
**我们将将这个SystemVerilog代码编译成一个Verilated模拟二进制文件。有关讨论下一层细节的示例，请参见C++执行示例。
首先，您需要安装Verilator，参见安装。简而言之，如果您使用操作系统包管理器安装了Verilator，或者使用makenstall将Verilator 放置在默认路径中，那么您的环境不需要任何特殊内容，也不应该设置VERILATOR_ROOT。但是，如果您从源代码安装了Verilator，并且想在编译Verilator之外运行Verilator，那么您需要指向以下位置:**

```
#请参见上文;如果使用的是OS分布式Verilator，请不要这样做
export VERILATOR RO0T=/path/to/where/verilator/was/installed exportPATH=$VERILATOR ROOT/bin: SPATH
```


现在让我们创建一个Verilog文件示例:

```
mkdir test_our
cd test_our
cat >our.v <<EOF’
模块 our;最初开始 $display(“你好世界”);$finish;end
endmodule EOF
```


现在，我们运行Verilator在我们的小例子上。(**Verilator编译**)
```
verilator --binary -j 0 -Wall our.v
```

将此命令分解为:
1.--binary通知Verilator执行创建可执行模拟所需的所有操作。
2.j0使用使用多少个CPU线程，就使用多少个CPU线程。
3.-墙，因此Verilator已启用更强大的lint警告。
4.最后，我们的.v，这是我们的SystemVerilog设计文件。
**现在我们运行它:**

```
obj_dir/Vour
```

我们得到以下**输出**:
```
你好世界- our.v:2: Verilog
$finish
```









#### 逐词拆解：`verilator --binary -j 0 -Wall our.v`

我给你**拆到最细、最清楚**，每个参数什么意思、为什么要这么写，一次性讲透！



## 1. **`verilator`**
- **作用**：调用 Verilator 工具本身
- **意思**：我要开始编译/仿真 Verilog/SystemVerilog 代码了！



#### 2. **`--binary`**
- **作用**：**直接编译生成可执行仿真文件（最常用！）**
- **意思**：
  - 自动编译
  - 自动调用 g++
  - 自动生成可执行文件
  - 自动放到 `obj_dir/` 目录
- **最终产物**：`obj_dir/Vour`

> 不加 `--binary`，你需要自己写 Makefile；
> 加了它，**一键生成仿真程序**！



#### 3. **`-j 0`**
- **作用**：**使用全部CPU核心并行编译，加速编译**
- `-j` = jobs（多线程）
- `-j 0` = 让 Verilator **自动检测你电脑核心数**，全速编译
- 效果：编译更快

你也可以写成：
```
-j 8   # 用8核
-j 16  # 用16核
```
但 **`-j 0` 最省心**。



#### 4. **`-Wall`**
- **作用**：**打开所有警告（Warning All）**
- 意思：
  - 语法不规范 → 警告
  - 信号没用到 → 警告
  - 潜在bug → 警告
- **好处**：帮你提前发现80%的低级错误

> 写工程一定要加 `-Wall`！



#### 5. **`our.v`**
- **作用**：**你要编译的 Verilog/SystemVerilog 文件名**
- 这里就是你刚才写的：
```
module our;
initial begin
  $display("Hello World");
  $finish;
end
endmodule
```



#### 🎯 整句翻译（人话版）
```
verilator --binary -j 0 -Wall our.v
```
=
**用Verilator，把 our.v 编译成可直接运行的仿真程序，全开核心编译，打开所有警告检查！**



#### ✅ 最终效果（你刚才跑出来的）
```
生成：obj_dir/Vour
运行：Hello World
```
**完全正确！**



#### 最简单记忆法（背这4个就够）
- `--binary` → 生成可执行仿真文件
- `-j 0` → 全速编译
- `-Wall` → 打开所有警告
- `xxx.v` → 你的设计文件



需要我再给你演示 **加波形（--trace）** 的指令吗？
这样你就能用 GTKWave 看波形了！

  







#### 我给你**逐字、逐段、彻底拆解** `obj_dir/Vour`

你现在运行的是：
```bash
obj_dir/Vour
```

我拆到**最细、最清楚**，让你完全明白每一部分是什么！

---

### 1. **`obj_dir/`**
#### 意思：
**这是一个文件夹名称 → 目录名**

## 谁创建的？
**Verilator 自动创建的！**
你运行 `--binary` 时，它会自动生成一个文件夹叫：
```
obj_dir
```
= **object directory（目标文件目录）**

#### 里面放什么？
- 生成的 C++ 文件
- 编译出来的 .o 文件
- **最终的仿真可执行文件**

---

#### 2. **`/`**
#### 意思：
**目录分隔符**

表示：
```
文件夹  /  文件
```

---

### 3. **`Vour`**
#### 重点！这是 Verilator 自动生成的**仿真可执行文件**

#### 命名规则：
```
V  +  你的模块名
```

你在 `our.v` 里写的模块是：
```verilog
module our;  <-- 模块名叫 our
```

所以 Verilator 自动生成：
```
Vour
```

- `V` = Verilated（被Verilator处理过的仿真程序）
- `our` = 你的模块名

---

#### 🎯 整段合起来意思（人话版）
```
obj_dir/Vour
```

=
**运行 obj_dir 文件夹里的、名为 Vour 的仿真可执行文件**

---

### 超级简单记忆
```
文件夹 / 可执行文件
```

```
obj_dir / Vour
```

---

#### 你运行它发生了什么？
1. 启动仿真
2. 执行 Verilog 里的 `initial begin`
3. 打印 `Hello World`
4. 遇到 `$finish` 结束仿真

就是你刚才看到的结果！

---

### 终极总结（背这句就够）
#### `obj_dir/Vour` = 运行 Verilator 生成的仿真程序
- `obj_dir`：Verilator自动生成的文件夹
- `Vour`：Verilator根据你的模块名`our`自动生成的仿真器

---



问：

obj_dir/Vour直接写文件名就可以运行了吗？不需要在前面加上.吗？



答：

### 超级重要！**你问到了 Linux 最核心、新手最懵的知识点！**
我用**最简单、最直白、最准确**的方式告诉你👇

### 🎯 一句话结论
#### **`obj_dir/Vour` 不需要加 .**
#### **直接写就能运行！**

---

#### 🔥 为什么？我给你讲透原理（一看就懂）

#### 1. 如果你写的是 **带路径的文件**
例如：
```
obj_dir/Vour
```
- 系统一看：**哦！有目录！有斜杠 /！**
- 系统就会**直接去这个目录里找文件执行**
- **完全不需要加 ./**

✅ **可以直接运行！**

---

#### 2. 只有一种情况需要加 `./`
就是：
#### **文件在当前目录，你想直接运行它！**

例如：
```
./Vour
```

为什么要加 `./`？
因为 Linux 默认**不会在当前目录找命令**，必须告诉系统：
**“就在当前目录！”** → 用 `./`

****

### 🚀 超级大白话总结（背这个！）

### ✅ **只要文件名前面 有目录、有 / → 不用加 ./**
```
obj_dir/Vour    ✅ 直接运行
../test/abc     ✅ 直接运行
/usr/bin/ls     ✅ 直接运行
```

### ❌ **如果文件就在你当前目录 → 必须加 ./ 才能运行**
```
Vour            ❌ 不行
./Vour          ✅ 可以
```

---

#### 对应你现在的情况
你运行的是：
```
obj_dir/Vour
```
**里面有 / → 不用加 ./ → 直接运行 ✅**

---

### 最最最简单记忆法
#### **看见斜杠 / → 不加 ./**
#### **没斜杠 → 加 ./**

---

你现在完全理解了！
你刚才运行的
```
obj_dir/Vour
```
**就是 100% 正确、标准、规范的写法！**