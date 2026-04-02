### C语言项目结构

# 一键重建练习28的标准项目骨架（100%完整、可直接运行）
我给你**最精简、无冗余**的脚本，复制粘贴到终端就能一键生成项目骨架，和讲义要求完全一致！

## 第一步：执行一键生成脚本
打开VS Code终端/系统终端，**直接复制下面整段代码粘贴运行**（无需手动拆分）：
```bash
# ==============================================
# 一键重建练习28的c-skeleton项目骨架
# ==============================================
# 1. 回到家目录，确保从头开始
cd ~

# 2. 删除旧骨架（如果有，避免冲突）
rm -rf c-skeleton

# 3. 创建主文件夹并进入
mkdir -p c-skeleton && cd c-skeleton

# 4. 创建基础空文件
touch LICENSE README.md Makefile

# 5. 创建标准子文件夹
mkdir -p bin src tests build

# 6. 写入核心的dbg.h（练习28必须的调试头文件）
cat > src/dbg.h <<'EOF'
#ifndef _dbg_h
#define _dbg_h

#include <stdio.h>
#include <errno.h>
#include <string.h>

#ifdef NDEBUG
#define debug(M, ...)
#else
#define debug(M, ...) fprintf(stderr, "DEBUG %s:%d: " M "\n", __FILE__, __LINE__, ##__VA_ARGS__)
#endif

#define clean_errno() (errno == 0 ? "None" : strerror(errno))

#define log_err(M, ...) fprintf(stderr, "[ERROR] (%s:%d: errno: %s) " M "\n", __FILE__, __LINE__, clean_errno(), ##__VA_ARGS__)

#define log_warn(M, ...) fprintf(stderr, "[WARN] (%s:%d: errno: %s) " M "\n", __FILE__, __LINE__, clean_errno(), ##__VA_ARGS__)

#define log_info(M, ...) fprintf(stderr, "[INFO] (%s:%d) " M "\n", __FILE__, __LINE__, ##__VA_ARGS__)

#define check(A, M, ...) if(!(A)) { log_err(M, ##__VA_ARGS__); errno=0; goto error; }

#define sentinel(M, ...) { log_err(M, ##__VA_ARGS__); errno=0; goto error; }

#define check_mem(A) check((A), "Out of memory.")

#define check_debug(A, M, ...) if(!(A)) { debug(M, ##__VA_ARGS__); errno=0; goto error; }

#endif
EOF

# 7. 写入测试脚本runtests.sh（练习28的自动化测试脚本）
cat > tests/runtests.sh <<'EOF'
echo "Running unit tests:"

for i in tests/*_tests
do
    if test -f $i
    then
        if $VALGRIND ./$i 2>> tests/tests.log
        then
            echo $i PASS
        else
            echo "ERROR in test $i: here's tests/tests.log"
            echo "------"
            tail tests/tests.log
            exit 1
        fi
    fi
done

echo ""
EOF

# 8. 给测试脚本添加执行权限
chmod +x tests/runtests.sh

# 9. 写入练习28的标准Makefile（核心构建文件）
cat > Makefile <<'EOF'
CFLAGS=-g -O2 -Wall -Wextra -Isrc -rdynamic -DNDEBUG $(OPTFLAGS)
LIBS=-ldl $(OPTLIBS)
PREFIX?=/usr/local

SOURCES=$(wildcard src/**/*.c src/*.c)
OBJECTS=$(patsubst %.c,%.o,$(SOURCES))

TEST_SRC=$(wildcard tests/*_tests.c)
TESTS=$(patsubst %.c,%,$(TEST_SRC))

TARGET=build/libYOUR_LIBRARY.a
SO_TARGET=$(patsubst %.a,%.so,$(TARGET))

# 默认构建目标：静态库+动态库+测试
all: $(TARGET) $(SO_TARGET) tests

# 开发模式（更多调试信息）
dev: CFLAGS=-g -Wall -Isrc -Wall -Wextra $(OPTFLAGS)
dev: all

# 编译静态库
$(TARGET): CFLAGS += -fPIC
$(TARGET): build $(OBJECTS)
	ar rcs $@ $(OBJECTS)
	ranlib $@

# 编译动态库（兼容练习29/30）
$(SO_TARGET): $(TARGET) $(OBJECTS)
	$(CC) -shared -o $@ $(OBJECTS)

# 创建必要目录
build:
	@mkdir -p build
	@mkdir -p bin

# 运行单元测试
.PHONY: tests
tests: CFLAGS += $(TARGET)
tests: $(TESTS)
	sh ./tests/runtests.sh

# Valgrind内存检测
valgrind:
	VALGRIND="valgrind --log-file=/tmp/valgrind-%p.log" $(MAKE)

# 清理编译产物
clean:
	rm -rf build $(OBJECTS) $(TESTS)
	rm -f tests/tests.log
	find . -name "*.gc*" -exec rm {} \;
	rm -rf `find . -name "*.dSYM" -print`

# 安装库到系统
install: all
	install -d $(DESTDIR)/$(PREFIX)/lib/
	install $(TARGET) $(DESTDIR)/$(PREFIX)/lib/

# 检查危险函数（安全规范）
BADFUNCS='[^_.>a-zA-Z0-9](str(n?cpy|n?cat|xfrm|n?dup|str|pbrk|tok|_)|stpn?cpy|a?sn?printf|byte_)'
check:
	@echo Files with potentially dangerous functions.
	@egrep $(BADFUNCS) $(SOURCES) || true
EOF

# 10. 提示创建完成
echo "✅ 练习28项目骨架已完全重建！"
echo "📂 项目路径：~/c-skeleton"
echo "🔍 执行 ls -la 可查看完整结构"
```

## 第二步：验证骨架是否生成成功
运行完脚本后，执行以下命令检查：
```bash
# 进入项目目录
cd ~/c-skeleton

# 查看完整目录结构
ls -la
```

你会看到**练习28要求的标准骨架结构**：
```
c-skeleton/
├── LICENSE        # 许可证文件
├── README.md      # 项目说明文件
├── Makefile       # 核心构建脚本（练习28重点）
├── bin/           # 存放可执行程序
├── build/         # 存放编译产物（.o/.a/.so）
├── src/           # 核心源代码目录
│   └── dbg.h      # 调试头文件（练习28必须）
└── tests/         # 测试代码目录
    └── runtests.sh # 自动化测试脚本
```

## 第三步：验证骨架可正常使用
执行 `make clean` 测试Makefile是否正常：
```bash
cd ~/c-skeleton
make clean
```
输出无报错，说明骨架完全可用！

### 总结
1. 这个脚本**一键生成练习28的全部骨架文件**，无遗漏、无多余；
2. 包含练习28核心的 `Makefile`、`dbg.h`、`runtests.sh`；
3. 兼容练习29/30的动态库编译、自动化测试需求；
4. 所有文件路径、权限、内容都符合讲义标准。

****

### src以及其他名称的意义

在你的 C 项目（c-skeleton）里，`src` 是 **source** 的缩写，中文意思是「源代码」，是 C 项目中约定俗成的文件夹命名，专门用来存放项目的核心源代码文件（`.c` 源文件、`.h` 头文件）。

### 一、src 的核心作用
简单说：`src` 是项目的「代码仓库」，所有你手写的、实现业务逻辑的代码都放在这里，比如：
- `src/dbg.h`：调试用的头文件（练习28）；
- `src/minunit.h`：测试框架头文件（练习30）；
- `src/libex29.c`：动态库的实现代码（练习29）；
- `src/ex29.c`：加载动态库的主程序（练习29）。

### 二、为什么要单独建 src 文件夹？
这是**行业通用的项目规范**，目的是让项目结构清晰，避免文件混乱：
| 文件夹   | 作用                                                         |
| -------- | ------------------------------------------------------------ |
| `src/`   | 核心源代码（.c/.h）                                          |
| `tests/` | 测试代码（单元测试、自动化测试）                             |
| `build/` | 编译生成的中间文件（.o、.so、.a）                            |
| `bin/`   | 最终可执行程序（比如 ex29）                      bin 是 binary 的缩写，中文意思是「二进制文件」，在你的 C 项目里，这个文件夹专门用来存放编译后可以直接运行的可执行程序。 |



如果不建 `src`，所有 `.c`/`.h` 文件和测试文件、编译产物混在一起，项目越大越难维护——这也是练习28开始搭建「项目骨架」的核心目的。

### 三、和你代码/命令相关的关键细节
你会在这些地方看到 `src`，本质都是指向这个源代码文件夹：
1. **Makefile 中的 `-Isrc`**  
   `CFLAGS=... -Isrc ...` 里的 `-I`（大写i）是编译器参数，意思是：「编译时如果遇到 `#include "xxx.h"`，除了当前目录，还要去 `src/` 文件夹找头文件」。  
   所以你在 `tests/libex29_tests.c` 里写 `#include "minunit.h"`，编译器能自动找到 `src/minunit.h`，不用写全路径。

2. **编译命令中的 `src/xxx.c`**  
   比如 `cc -c src/libex29.c -o libex29.o`，这里的 `src/libex29.c` 是明确告诉编译器：「去 `src` 文件夹找 libex29.c 这个源文件」。

### 总结
`src` 就是「源代码目录」的缩写，是 C 项目中存放核心代码的标准位置，作用是**规整代码结构、方便编译管理、符合行业开发规范**——你只需要记住：所有自己写的 `.c`/`.h` 代码，都放进 `src` 就对了。