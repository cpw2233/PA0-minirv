### 调试宏

我来逐行给你标注这段调试宏定义代码的功能和含义，让你清晰理解每个部分的作用：

```c
// 防止头文件被重复包含（头文件保护宏）
#ifndef __dbg_h__
#define __dbg_h__

// 引入必要的头文件：
// stdio.h - 提供 fprintf 等输入输出函数
// errno.h - 提供 errno 错误码变量
// string.h - 提供 strerror 等字符串处理函数
#include <stdio.h>
#include <errno.h>
#include <string.h>

// 如果定义了 NDEBUG（No Debug，禁用调试）
#ifdef NDEBUG
    // 空的 debug 宏，调用时不会产生任何代码
    #define debug(M, ...)
#else
    // 调试信息打印宏：
    // __FILE__ - 当前文件名（预定义宏）
    // __LINE__ - 当前行号（预定义宏）
    // M - 格式化字符串
    // ##__VA_ARGS__ - 处理可变参数（兼容无参数的情况）
    // 输出格式：DEBUG 文件名:行号: 自定义信息
    #define debug(M, ...) fprintf(stderr, "DEBUG %s:%d: " M "\n", __FILE__, __LINE__, ##__VA_ARGS__)
#endif

// 清理/格式化 errno 的宏：
// 如果 errno 为 0（无错误）返回 "None"，否则返回错误码对应的描述字符串
#define clean_errno() (errno == 0 ? "None" : strerror(errno))

// 错误日志打印宏：
// 输出格式：[ERROR] (文件名:行号: 错误描述) 自定义信息
#define log_err(M, ...) fprintf(stderr, "[ERROR] (%s:%d: errno: %s) " M "\n", __FILE__, __LINE__, clean_errno(), ##__VA_ARGS__)

// 警告日志打印宏：
// 输出格式：[WARN] (文件名:行号: 错误描述) 自定义信息
#define log_warn(M, ...) fprintf(stderr, "[WARN] (%s:%d: errno: %s) " M "\n", __FILE__, __LINE__, clean_errno(), ##__VA_ARGS__)

// 信息日志打印宏（不包含 errno）：
// 输出格式：[INFO] (文件名:行号) 自定义信息
#define log_info(M, ...) fprintf(stderr, "[INFO] (%s:%d) " M "\n", __FILE__, __LINE__, ##__VA_ARGS__)

// 条件检查宏：
// 如果条件 A 不成立（!A），打印错误日志，重置 errno 为 0，跳转到 error 标签
#define check(A, M, ...) if(!(A)) { log_err(M, ##__VA_ARGS__); errno=0; goto error; }

// 哨兵宏（无条件触发错误）：
// 直接打印错误日志，重置 errno 为 0，跳转到 error 标签
// 用于处理绝对不应该发生的情况（如 switch 的 default 分支）
#define sentinel(M, ...)  { log_err(M, ##__VA_ARGS__); errno=0; goto error; }

// 内存检查宏（专门检查内存分配是否成功）：
// 封装 check 宏，固定错误信息为 "Out of memory."
#define check_mem(A) check((A), "Out of memory.")

// 调试模式的条件检查宏：
// 功能类似 check，但使用 debug 宏打印信息（仅在非 NDEBUG 模式下生效）
#define check_debug(A, M, ...) if(!(A)) { debug(M, ##__VA_ARGS__); errno=0; goto error; }

// 头文件保护宏结束
#endif
```

### 核心功能解释（按用途分类）
#### 1. 基础日志类宏
| 宏名       | 作用                               | 输出位置 | 包含 errno？ |
| ---------- | ---------------------------------- | -------- | ------------ |
| `debug`    | 调试信息（仅非 NDEBUG 模式生效）   | stderr   | 否           |
| `log_err`  | 错误日志（严重问题，需终止/处理）  | stderr   | 是           |
| `log_warn` | 警告日志（非致命问题，可继续执行） | stderr   | 是           |
| `log_info` | 普通信息日志（仅记录流程）         | stderr   | 否           |

#### 2. 辅助工具类宏
| 宏名          | 作用                                     |
| ------------- | ---------------------------------------- |
| `clean_errno` | 格式化 errno，无错误时返回 "None"        |
| `check`       | 条件检查，失败则打错误日志并跳转到 error |
| `sentinel`    | 无条件触发错误日志并跳转到 error         |
| `check_mem`   | 专门检查内存分配（如 malloc/calloc）     |
| `check_debug` | 调试模式的条件检查（仅打印 debug 信息）  |

### 总结
1. **核心设计思想**：通过宏封装标准化的日志打印和错误处理逻辑，减少重复代码，同时保留文件名、行号等关键调试信息。
2. **条件编译**：通过 `NDEBUG` 宏控制 `debug` 类宏的生效状态，发布版本可定义 `NDEBUG` 关闭调试输出。
3. **错误处理模式**：统一使用 `goto error` 的方式处理错误，配合 `errno` 清理，实现简洁的错误跳转逻辑。
4. **使用场景**：这类宏通常用于 C 语言项目中，替代零散的 `printf/puts` 调试，让日志输出更规范、调试信息更完整。

****

### stderr和stdout



`stderr` 是 C 语言中一个非常核心的标准输出流，我会用通俗易懂的方式给你讲清楚它的含义、用途和特点。

### 1. 先理解核心概念：什么是 `stderr`？
`stderr`（全称 **standard error**，标准错误流）是 C 语言标准库（`<stdio.h>`）预定义的一个**输出目标**，专门用于输出**错误信息、警告信息、调试信息**等非普通输出的内容。

你可以把程序的输出想象成两个“管道”：
- `stdout`（standard output，标准输出）：负责输出**正常的、用户预期的结果**（比如程序计算出的数值、打印的正常信息）；
- `stderr`（标准错误）：负责输出**异常的、需要用户注意的信息**（比如报错、警告、调试日志）。

### 2. 为什么要区分 `stdout` 和 `stderr`？
最核心的原因是：**错误信息不应该和正常输出混在一起，且需要优先输出**。

举两个实际例子帮你理解：
#### 例子 1：重定向输出时，错误信息仍能显示
假设你写了一个程序 `test.c`，代码如下：
```c
#include <stdio.h>

int main() {
    // 正常输出到 stdout
    printf("这是正常结果\n");
    // 错误输出到 stderr
    fprintf(stderr, "这是错误信息\n");
    return 0;
}
```
编译运行并将正常输出重定向到文件：
```bash
gcc test.c -o test
./test > output.txt  # 将stdout重定向到output.txt
```
此时终端上会显示：`这是错误信息`（stderr 不受重定向影响），而 `output.txt` 里会写：`这是正常结果`（stdout 的内容）。

如果不区分，错误信息会被一起写到文件里，导致你在终端看不到报错，排查问题会非常麻烦。

#### 例子 2：错误信息优先输出
`stdout` 是**缓冲输出**（先攒够数据再一次性输出），而 `stderr` 是**无缓冲输出**（立即输出）。
比如程序崩溃前，`printf("正常信息")` 可能因为缓冲没刷出而不显示，但 `fprintf(stderr, "崩溃原因")` 会立即显示，帮你定位问题。

### 3. 回到你之前的调试宏：为什么用 `stderr` 而不是 `stdout`？
你之前看到的 `debug`/`log_err` 等宏都用 `fprintf(stderr, ...)`，原因正是：
1. 调试/错误信息属于“异常信息”，应该走标准错误流；
2. 即使程序的正常输出被重定向/管道传递，错误信息仍能直接显示在终端，方便调试；
3. `stderr` 无缓冲，调试信息能立即输出，不会因为程序崩溃而丢失。

### 4. 补充：`stdout`/`stderr`/`stdin` 的对比
| 名称     | 全称            | 作用                     | 缓冲特性 | 默认输出目标 |
| -------- | --------------- | ------------------------ | -------- | ------------ |
| `stdin`  | standard input  | 标准输入（读取用户输入） | 有缓冲   | 键盘         |
| `stdout` | standard output | 标准输出（正常结果）     | 有缓冲   | 终端         |
| `stderr` | standard error  | 标准错误（错误/警告）    | 无缓冲   | 终端         |

### 总结
1. `stderr` 是 C 语言的**标准错误流**，专门用于输出错误、警告、调试类信息；
2. 它和 `stdout` 分离，保证错误信息不会被正常输出的重定向/缓冲影响，能优先、直观地展示给开发者；
3. 你之前看到的调试宏都用 `stderr`，是遵循 C 语言的最佳实践，让调试信息更可靠、易排查。