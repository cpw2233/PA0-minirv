### make

### 先理解核心：make 对 C 来说，就相当于 Python 命令

- **Python**：输入 `python 文件名.py` 就能直接运行，解释器帮你处理依赖、执行代码，不用手动“打包”；
- **C语言**：必须先把 `.c` 源码编译成二进制可执行文件才能运行，`make` 就是帮你**自动化完成编译、链接这些繁琐步骤**的工具，不用每次都敲长长的 `gcc` 命令。

---

注：`make` 只会在**当前工作目录**找 Makefile 和 `ex15.c`，如果终端目录不对，再正确的 Makefile 也没用

### 讲义里提到的 `make` 核心用法（对应你学C的场景）

#### 1. 最基础用法：直接 `make 目标名`（你上一个练习用的就是这个）
比如你有 `ex1.c` 文件，在终端输入：
```bash
make ex1
```
`make` 会自动做这些事：
- 检查当前目录有没有 `ex1.c` 源文件；
- 自动调用编译器（`cc`/`gcc`）执行编译命令：`cc ex1.c -o ex1`；
- 生成可执行文件 `ex1`。

✅ 为什么不用写详细命令？
`make` 有**默认规则**：只要你输入 `make 目标`，它会自动找 `目标.c` 文件，并用默认的编译规则生成可执行文件，这就是讲义说的“不用指出每一个愚蠢的细节”。

#### 2. 进阶用法：写 `Makefile` 自定义规则（讲义说的“低级 make”→“大师级 make”）
当你的C程序变复杂（比如多个源文件、需要链接库），默认规则不够用了，就需要写 `Makefile` 文件（注意首字母大写），把编译规则写进去。

##### 举个简单的 Makefile 例子（对应你的 `ex1.c`）：
```makefile
# Makefile 注释用 # 开头
# 定义编译器（可以换成 gcc）
CC = cc
# 定义编译选项（消除警告、开启调试）
CFLAGS = -Wall -g

# 目标：依赖
ex1: ex1.c
	$(CC) $(CFLAGS) ex1.c -o ex1

# 清理生成的文件（自定义命令）
clean:
	rm -f ex1
```
写好后，在终端执行：
- `make`：默认执行第一个目标（`ex1`），编译生成 `ex1`；
- `make clean`：执行 `clean` 目标，删除 `ex1` 可执行文件。

✅ 这就是讲义说的“更智能化的 Makefile 魔法”：
- 可以自定义编译参数（比如 `-Wall` 显示所有警告）；
- 可以批量处理多个文件（比如 `ex2.c`、`utils.c`）；
- 可以添加自定义命令（比如 `clean` 清理文件、`test` 运行测试）。

---

### 总结：make 在你的C语言学习中的核心用法
1. **基础场景（单个.c文件）**：  
   不用写 Makefile，直接 `make 文件名`（比如 `make ex1`），`make` 用默认规则编译，等效于 `gcc ex1.c -o ex1`；
2. **复杂场景（多文件/链接库）**：  
   写 `Makefile` 定义编译规则，执行 `make` 自动按规则编译，替代手动敲冗长的 `gcc` 命令；
3. **核心价值**：  
   相当于C语言的“Python 命令”——自动化完成编译、链接、清理等工作，避免重复敲命令，这也是为什么讲义说“学C必须掌握它”。

****

### CFLAGS=-Wall -g

你想搞懂 `CFLAGS=-Wall -g` 这行代码的含义，其实这是给 C 语言编译器（gcc/cc）设置的**编译参数**，我拆成两部分给你讲，新手也能秒懂：

### 1. 先理解 `CFLAGS` 是什么
`CFLAGS` 是 `make` 工具里的**环境变量**（也叫编译标志变量），专门用来存放传给 C 编译器的参数。
- 你在 Makefile 里定义 `CFLAGS=-Wall -g` 后，`make` 会自动把这些参数加到编译命令里；
- 比如之前的 `cc ex1.c -o ex1`，会变成 `cc -Wall -g ex1.c -o ex1`；
- 好处是不用每次敲编译命令都加这些参数，写一次就能全局生效，这也是讲义里说“之后就不用再设置了”的原因。

### 2. 拆解 `-Wall` 和 `-g` 的作用
#### （1）`-Wall`：显示**所有**警告信息（最实用的参数之一）
- `Wall` = `W`（Warning，警告） + `all`（所有），翻译过来就是“显示所有警告”；
- 没有 `-Wall` 时，编译器只会报严重错误（比如语法错），很多潜在问题（比如变量定义了不用、函数返回值没处理）会被忽略；
- 加了 `-Wall` 后，编译器会把这些“不致命但不规范”的问题都指出来，帮你提前规避 bug。

举个例子：
如果你的代码里写了 `int a = 10;` 但从没用到 `a`，
- 不加 `-Wall`：编译不报错，也不提醒；
- 加 `-Wall`：编译器会提示 `warning: unused variable ‘a’`，告诉你这个变量白定义了。

#### （2）`-g`：生成**调试信息**（调试程序必备）
- `-g` 会让编译器在生成的可执行文件里，保留源码的行号、变量名等调试信息；
- 没有 `-g`：如果程序崩溃/运行出错，你只能看到一堆乱码的内存地址，没法定位到源码哪一行出问题；
- 加了 `-g`：可以用 `gdb`（C语言调试工具）调试程序，比如：
  ```bash
  gdb ./ex1  # 启动调试
  run        # 运行程序
  bt         # 查看出错的代码行
  ```
  这也是讲义里说“获取调试信息”的意思。

### 3. 实际效果对比
| 编译命令                   | 效果                       | 适用场景                 |
| -------------------------- | -------------------------- | ------------------------ |
| `cc ex1.c -o ex1`          | 仅编译，无警告、无调试信息 | 临时测试，不关心代码规范 |
| `cc -Wall -g ex1.c -o ex1` | 显示所有警告，生成调试信息 | 学习/开发（推荐）        |

### 总结
1. `CFLAGS` 是 `make` 里给 C 编译器传参数的变量，写在 Makefile 里能复用参数；
2. `-Wall` 强制显示所有警告，帮你写出更规范的 C 代码；
3. `-g` 生成调试信息，是用 `gdb` 调试程序的前提。

这两个参数是 C 语言开发的“标配”，后续写代码、调试都会经常用到。

****







### Valgrind

Valgrind 其实**没有官方中文翻译**，大家一般就直接读英文：**瓦尔格林德**。

读音：/ˈvælɡrɪnd/

使用 Valgrind 

使用 Valgrind 十分简单，只要执行valgrind theprogram，它就会运行你的程序，随后打印出你的程序运行时出现的所有错误。在这个练习中，我们会崩溃在一个错误输出上，然后会修复它。

首先，这里有一个ex3.c的故意出错的版本，叫做ex4.c。出于练习目的，将它再次输入到文件中：

#include <stdio.h>

/* Warning: This program is wrong on purpose. */

int main()
{
    int age = 10;
    int height;

    printf("I am %d years old.\n");
    printf("I am %d inches tall.\n", height);
    
    return 0;
}

你会发现，除了两个经典的错误外，其余部分都相同：

    没有初始化height变量
    没有将age变量传入第一个printf函数

$ make ex4
cc -Wall -g    ex4.c   -o ex4
ex4.c: In function 'main':
ex4.c:10: warning: too few arguments for format
ex4.c:7: warning: unused variable 'age'
ex4.c:11: warning: 'height' is used uninitialized in this function
$ **valgrind ./ex4**
==3082== Memcheck, a memory error detector
==3082== Copyright (C) 2002-2010, and GNU GPL'd, by Julian Seward et al.
==3082== Using Valgrind-3.6.0.SVN-Debian and LibVEX; rerun with -h for copyright info
==3082== Command: ./ex4
==3082==

......