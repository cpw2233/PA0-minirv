问：

那么怎么在Makefile里面写入内容使键入make sim就可以实现之前：

verilator --cc --exe -j 0 -Wall --trace-fst top.v sim_main.cpp

 make -C obj_dir -f Vtop.mk Vtop

./obj_dir/Vtop

的功能？





#### 最终可用的 Makefile 写法

```makefile
# 你原来的 git 提交命令（必须保留，不要动）
sim:
	$(call git_commit, "sim RTL")
	# 第一步：编译
	verilator --cc --exe -j 0 -Wall --trace-fst top.v sim_main.cpp
	# 第二步：make 生成可执行文件
	make -C obj_dir -f Vtop.mk Vtop
	# 第三步：运行仿真（生成波形）
	./obj_dir/Vtop
```

#### 注意事项
1. **每一行命令前面必须是 TAB 键，不能是空格**
2. 保留原来的 `$(call git_commit...)` 不要删
3. 写完后，直接在终端输入：
```bash
make sim
```
就会自动执行：
- verilator 编译
- make 构建
- 运行仿真
- 生成 wave.fst

#### 极简解释
Makefile 的 `sim` 规则，就是把你**手动敲的多行命令**，变成**一个 `make sim` 自动执行**。

#### 最终效果
你现在只需要输一行命令：
```bash
make sim
```
就等价于你之前手动敲的全部流程：
```bash
verilator --cc --exe -j 0 -Wall --trace-fst top.v sim_main.cpp
make -C obj_dir -f Vtop.mk Vtop
./obj_dir/Vtop
```

---








### 解释这个Makefile的格式

```makefile
sim:
	$(call git_commit, "sim RTL")
	verilator --cc --exe -j 0 -Wall --trace-fst top.v sim_main.cpp
	make -C obj_dir -f Vtop.mk Vtop
	./obj_dir/Vtop
```

---

#### 1. `sim:` 是什么？
**意思：定义一个名叫 `sim` 的规则（目标）**
- 你在终端输入 `make sim`，就是执行这个规则
- 冒号 `:` 是固定格式，**必须写**

#### 2. 第二行开始为什么要 **缩进**？
**Makefile 语法强制要求：命令行必须以 TAB 开头**
- 不是空格！
- 不是4个空格！
- **必须按键盘上的 TAB 键**

不缩进 → make 直接报错。

#### 3. `$(call git_commit, "sim RTL")` 是什么？
**这是框架提供的 Git 自动提交函数**
- 作用：记录你这次仿真操作
- 要求：**必须保留，不能删**
- 格式：`$(call 函数名, 参数)`

#### 4. 后面三行是什么？
**就是你在终端里敲的命令**
- 编译
- 构建
- 运行仿真

Makefile 会**从上到下逐行执行**，就像你手动输入一样。

#### 5. 整体格式原理（最核心）
```makefile
目标名:
	命令1（必须TAB开头）
	命令2（必须TAB开头）
	命令3（必须TAB开头）
```

#### 6. 执行流程
你输入：
```bash
make sim
```

Make 做的事：
1. 找到 `sim:` 这个目标
2. 依次执行下面所有缩进的命令
3. 全部执行完，结束

---

#### 终极总结（Makefile 规则格式）
```makefile
目标:
	命令1
	命令2
	命令3
```
- 目标名 + 冒号
- 下一行开始 **TAB 缩进**
- 每一行都是一条终端命令

---







### $(call git_commit, "sim RTL")逐个拆解这行指令

```makefile
$(call git_commit, "sim RTL")
```

---

#### 1. 最外层：$()
*   **符号**：`$(` 和 `)`
*   **含义**：这是 Makefile 的**语法标记**。
*   **作用**：告诉 Make：**“括号里面的内容是一个函数调用，快去执行它”**。

#### 2. call
*   **单词**：`call`
*   **含义**：Makefile 内置的**函数关键字**。
*   **作用**：意思是**“调用”**。它专门用来执行后面定义好的自定义函数。

#### 3. git_commit
*   **单词**：`git_commit`
*   **含义**：**函数名**。
*   **作用**：这是“一生一芯”框架提前写好的一个**工具函数**。
*   **功能**：它内部封装了 `git add` 和 `git commit` 命令，**自动帮你提交代码**。

#### 4. , （逗号）
*   **符号**：`,`
*   **含义**：**参数分隔符**。
*   **作用**：把前面的**函数名**和后面的**参数**隔开。

#### 5. "sim RTL"
*   **内容**：`"sim RTL"`
*   **含义**：**传给函数的参数（字符串）**。
*   **作用**：这是 Git 提交时的**注释信息**。
*   **意思**：告诉 Git：“这次改动是为了**仿真 RTL 代码**”。

---

#### 整句连起来的翻译（大白话）
```
执行 ( 调用 自动提交函数, 提交信息是"仿真RTL" )
```

#### 底层实际做了什么？
这一行执行后，等价于后台自动运行了：
```bash
git add .
git commit -m "sim RTL"
```

#### 为什么不能删？
*   这是**记录你原创成果**的关键。
*   删了，Git 就不记录你的操作了。

---

### 终极总结
#### `$(call git_commit, "sim RTL")`
**= 调用框架提供的 Git 函数，自动记录本次仿真操作。**







问：

所以这个Git只是单纯用来记录这次操作用的？那么他会把这次操作的记录提交到什么地方？





答：

#### 1. 是的，它**仅仅用来记录操作**
`$(call git_commit, "sim RTL")`
**只做一件事：在你自己的虚拟机里，记录一次本地提交。**

它不会：
- 不会上传到 GitHub
- 不会上传到任何服务器
- 不会发给任何人
- 不会泄露你的代码
- 不会影响别人

**只存在你自己的虚拟机里。**

---

#### 2. 记录提交到了哪里？
**提交到：你虚拟机里的本地 Git 仓库**

路径就是你的项目目录：
```
~/ysyx-workbench/npc/.git/
```

所有历史记录都存在 **`.git` 文件夹**里。

---

#### 3. 它到底存了什么？
只存两条信息：
1. **谁**：你的用户名/邮箱（本地配置）
2. **做了什么**：`sim RTL`（你执行了仿真）
3. **时间**：什么时候执行的

**不存储波形、不存储大文件，只存一条操作日志。**

---

#### 4. 会自动上传到网上吗？
#### **绝对不会！**
- 没有 `git push`
- 没有远程服务器
- 没有后台上传

**完全在你自己电脑里。**

---

#### 5. 一生一芯为什么要加这行？
#### 用来证明：
- 代码是你自己写的
- 操作是你一步步做的
- 时间线真实
- 不是抄的

**相当于实验日志。**

---

#### 6. 最精简总结
#### `$(call git_commit, "sim RTL")`
**= 在你自己的虚拟机里，记一条“我执行了仿真”的日志。**
**= 只存在本地，不上传。**

---

如果你想，我还能教你**怎么查看这条记录**：
```bash
git log
```
就能看到它刚刚生成的提交。

***









问：

$(call git_commit, "sim RTL")可是这里的git_commit不是说是一生一芯框架里的吗？那应该就是在ysyx-workbench文件夹里咯？但是我的Makefile是在我自己创建的verilator_test文件夹里，是不是需要用环境变量才能调用这个git_commit函数？



答：

#### 1. 你说得完全正确
`git_commit` 的确是一生一芯框架提供的函数
位置：
```
ysyx-workbench/npc/Makefile
```
或由框架顶层 `Makefile` 引入。

#### 2. 你现在的问题
你把 Makefile 写在了自己新建的文件夹：`verilator_test/`
→ 这个文件夹**不在一生一芯框架的环境里**
→ **根本找不到 git_commit 函数**
→ 直接运行 `make sim` **一定会报错**

#### 3. 结论（超级重要）
你不能在自己新建的文件夹里使用 `$(call git_commit, ...)`
因为：
- 你的文件夹**没有加载一生一芯的 Makefile 框架**
- `git_commit` 函数**不存在**
- 直接用 = 报错 `undefined function 'git_commit'`

---

#### 你现在有 2 个正确方案（任选一个）

##### 方案A（最简单、推荐）
把你的 `sim` 规则写成**不带 git_commit** 的版本
```makefile
sim:
	verilator --cc --exe -j 0 -Wall --trace-fst top.v sim_main.cpp
	make -C obj_dir -f Vtop.mk Vtop
	./obj_dir/Vtop
```
✅ 直接能用
✅ 不会报错
❌ 不做 git 记录（因为你不在框架里，不需要）

##### 方案B（如果你一定要用 git_commit）
你必须把文件放在 **npc/** 目录下
因为只有：
```
ysyx-workbench/npc/Makefile
```
才加载了 `git_commit` 函数。

你自己新建的文件夹 **没有权限使用**。

---

#### 最核心的一句话（必须记住）
`git_commit` 是一生一芯框架专属函数
**只能在 ysyx-workbench/npc/ 里面使用**
你自己新建的文件夹 **不能用**，用了必报错！

---

#### 你现在应该怎么做？
直接用我给你的**无 git 版本 Makefile**：
```makefile
sim:
	verilator --cc --exe -j 0 -Wall --trace-fst top.v sim_main.cpp
	make -C obj_dir -f Vtop.mk Vtop
	./obj_dir/Vtop
```

然后运行：
```bash
make sim
```

✅ **100% 成功，不会报错**



问：

./obj_dir/Vtop.mk
./obj_dir/Vtop_classes.mk
这两个Makefile文件有什么区别？





答：

我给你**最清晰、最简单、不绕弯**的区别解释，全部用 **####** 标题👇

---

#### 1. 两个文件都是 **Verilator自动生成**
你运行 verilator 编译命令后，它会在 `obj_dir/` 里生成一堆文件，其中就包括：
- `Vtop.mk`
- `Vtop_classes.mk`

它们**用途完全不一样**。

---

#### 2. Vtop.mk（核心编译规则）
**作用：真正用来编译、链接、生成可执行文件的 Makefile**

你运行的：
```bash
make -f Vtop.mk
```
就是**执行这个文件**。

它里面包含：
- 编译所有 cpp 文件
- 生成可执行程序 `Vtop`
- 是你**真正会调用的 Makefile**

**一句话：这是“总工程师”**

---

#### 3. Vtop_classes.mk（模块依赖清单）
**作用：只记录模块、类、文件的依赖关系，给Vtop.mk调用**

它里面只有：
- 哪些 .h 文件
- 哪些 .cpp 文件
- 类的依赖关系

**它不能独立运行！**
只能被 `Vtop.mk` 引用。

**一句话：这是“材料清单”**

---

#### 4. 超级精简总结
#### Vtop.mk = 主Makefile（你用它编译）
#### Vtop_classes.mk = 依赖清单（给主文件用，你不用管）

---

#### 5. 你只需要记住
**你永远只需要调用 Vtop.mk**
```bash
make -f Vtop.mk
```
另一个 `Vtop_classes.mk` **Verilator 自己会用**，你不用管。

***







#### 注意：**绝对不能**把 `sim:` 写到 `Vtop.mk` 里面！
#### `Vtop.mk` 是 **自动生成的文件**，你一重新编译，它就会被覆盖消失！

***

### 正确做法（100% 不会错）

#### 你必须在 **你自己的文件夹里新建一个 Makefile**
路径：
```
~/verilator_test/Makefile
```
**不是** obj_dir 里面的！
**不是** Vtop.mk！

***

#### 你要自己新建的 Makefile 完整内容

```makefile
# 这是 ~/verilator_test/Makefile
# 你自己写的，不会被覆盖

sim:
	verilator --cc --exe -j 0 -Wall --trace-fst top.v sim_main.cpp
	make -C obj_dir -f Vtop.mk Vtop
	./obj_dir/Vtop

clean:
	rm -rf obj_dir wave.fst
```

#### 注意：
- 命令前面 **必须按 TAB 键缩进**，不能用空格
- 这个文件 **自己创建**，放在 `~/verilator_test/`

***

### 为什么不能写在 Vtop.mk 里？

#### 因为 Vtop.mk 是 Verilator 自动生成的
你每次运行
```
verilator --cc ...
```
它都会**重新覆盖 Vtop.mk**
你写的 sim: 会直接消失！

***

### 最终使用方法

#### 1. 进入你的目录
```bash
cd ~/verilator_test
```

#### 2. 创建自己的 Makefile
```bash
vim Makefile
```
把上面那段代码粘贴进去，保存。

#### 3. 以后只需要输入
```bash
make sim
```

#### 自动完成：
- 编译
- 生成可执行文件
- 运行仿真
- 生成波形

***

### 终极总结（必须记住）

#### Vtop.mk = 自动生成 → 你不要改
#### 你自己的 Makefile = 手动编写 → 用来简化命令
#### 命令：make sim

---





问：

那这样的话有Vtop.mk和我自己创建的Makefile两个Makefile，这样我输入make的时候它会执行哪个？



答：



#### 1. 你有两个 Makefile，位置完全不同
- **第一个**：`obj_dir/Vtop.mk`  
  → Verilator 自动生成，**你不用管**
- **第二个**：`~/verilator_test/Makefile`  
  → **你自己写的，用来执行 make sim**

#### 2. 执行 `make` 时，到底用哪一个？
**只看你当前在哪个目录！**

你现在的目录是：
```
~/verilator_test/
```

你输入：
```bash
make
```

它会 **只找当前目录下的 Makefile**  
也就是：
```
~/verilator_test/Makefile
```

#### 3. 它绝对不会去找 obj_dir/Vtop.mk
- make 默认 **只在当前目录找 Makefile**
- 不会自动进子目录
- 不会自动读 Vtop.mk

#### 4. 那 Vtop.mk 什么时候被用到？
只有你命令里写了：
```bash
make -C obj_dir -f Vtop.mk
```
它才会去 obj_dir 里用 Vtop.mk

***

### 最核心结论（超级重要）

#### 在 ~/verilator_test/ 目录下
#### 输入 make / make sim  
#### → 执行 **你自己创建的 Makefile**
#### → 完全不会碰 Vtop.mk

***

### 你可以放心这样用

你的目录结构：
```
verilator_test/
    ├── Makefile        ← 你写的，执行 make sim
    ├── top.v
    ├── sim_main.cpp
    └── obj_dir/
        └── Vtop.mk     ← 自动生成，被调用，但不会冲突
```

---

#### 最终一句话
**两个 Makefile 位置不同、用途不同，完全不冲突！**  
你在 `~/verilator_test` 输入 `make sim`，**只会运行你自己写的 Makefile**。

