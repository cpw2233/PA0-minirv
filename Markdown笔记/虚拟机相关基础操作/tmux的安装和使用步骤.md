### **tmux**
- **音标**：/tiː mʌks/（常读作 **tee-mucks**）
- **中文含义**：**终端复用器**（Terminal Multiplexer 的缩写）

****

### tmux的安装和初始使用步骤

安装 tmux
tmux是终端复用器。有了它，您可以在一个屏幕中创建多个终端。当您使用高分辨率显示器时，这非常方便。要安装tmux，只需发出以下命令：
```apt-get install tmux```
现在您可以运行tmux，但我们先进行一些配置。返回主目录：
```cd ~```
新建一个文件，名为.tmux.conf：
```vim .tmux.conf```
将以下内容附加到文件中：

```bind-key c new-window -c "#{pane_current_path}"
bind-key c new-window -c "#{pane_current_path}"
bind-key % split-window -h -c "#{pane_current_path}"
bind-key '"' split-window -c "#{pane_current_path}"
```

这三行设置使tmux创建新窗口/窗格时“记住”当前窗格的当前工作目录。

****

### 内容含义拆解

原代码

```tmux
bind-key '"' split-window -c "#{pane_current_path}"
```

#### 逐词拆解（最简单版本）

### 1. **bind-key**                               
意思：**绑定快捷键**
tmux 里所有快捷键都用它开头。

**bind**
- **音标**：/baɪnd/
- **中文含义**：**绑定；捆绑；联结**

---

### 2. **'"'**
意思：**你要绑定的按键是 双引号 "**
也就是键盘上：**Shift + '** 这个键

****

#### 3. **split-window**

意思：**分割窗口（分屏）**
- 不加参数 = **上下分屏**
- 加 `-h` = **左右分屏**

---

### 4. **-c**
意思：**cd → 切换到某个目录**
（c = change directory）

---

### 5. **#{pane_current_path}**
意思：**当前窗格所在的目录**
大白话：**你现在在哪个文件夹，新开的窗格就在哪**

****

### 整句话连起来翻译

```
给双引号 " 键绑定一个功能：
执行上下分屏，
并且新分出来的窗口
自动进入我当前所在的目录。
```

---

#### 另外两行我也顺便给你拆完（一次全懂）
#### 第一行
```tmux
bind-key c new-window -c "#{pane_current_path}"
```
- `c` = 按 c
- `new-window` = 新建窗口
- 意思：**按 c 新建窗口，自动保持当前目录**

#### 第二行
```tmux
bind-key % split-window -h -c "#{pane_current_path}"
```
- `%` = 按 %
- `-h` = horizontal 水平 → **左右分屏**
- 意思：**按 % 左右分屏，保持当前目录**

---

#### 三行配置最终效果总结（超级好记）
- **Ctrl+b 再按 c** → 新建窗口（保持目录）
- **Ctrl+b 再按 %** → 左右分屏（保持目录）
- **Ctrl+b 再按 "** → 上下分屏（保持目录）

---



### 操作步骤

### 第一步：先搞懂 tmux 前缀键的本质

tmux 所有快捷键都需要**先按前缀键唤醒**，默认前缀是：
> **`Ctrl + b`**（按住 `Ctrl` 不放，按一下 `b`，再全部松开）

你配置的 3 行绑定，都是**基于默认前缀键**的：
```tmux
bind-key c new-window -c "#{pane_current_path}"
bind-key % split-window -h -c "#{pane_current_path}"
bind-key '"' split-window -c "#{pane_current_path}"
```
意思是：**先按 `Ctrl+b`，再按对应键**，才会触发功能。

---

### 第二步：正确操作（100%生效）
1.  **确保已经进入 tmux**（底部有绿色状态栏）
2.  **按前缀键唤醒**：
    按住 `Ctrl` 不放 → 按一下 `b` → 同时松开两个键（此时屏幕不会有任何显示，是正常的！）
3.  **快速按功能键**：
    - 按 `c` → 新建窗口（底部状态栏会出现 `[1] 1:bash`）
    - 按 `%`（Shift+5）→ 左右垂直分屏
    - 按 `"`（Shift+'）→ 上下水平分屏

---

### 第三步：验证配置是否生效
如果按了没反应，先检查配置是否正确加载：
1.  在 tmux 里输入命令：
    ```bash
    tmux show-options -g | grep bind-key
    ```
    回车后，应该能看到你写的 3 行绑定规则。
2.  如果没看到，手动加载配置：
    ```bash
    tmux source-file ~/.tmux.conf
    ```
    再按上面的步骤操作。

---

### 第四步：可选：把前缀改成你习惯的 `Alt+b`
如果你就是想用 `Alt+b` 当前缀，直接在 `.tmux.conf` 里加一行：
```tmux
# 把默认前缀从 Ctrl+b 改成 Alt+b
set-option -g prefix M-b
# 解绑原来的 Ctrl+b
unbind C-b
```
然后 `tmux source-file ~/.tmux.conf` 生效，之后就可以用 `Alt+b` 唤醒了。

---

### 补充：为什么按了没显示？
tmux 前缀键按下后**不会在屏幕上输出任何字符**，这是正常设计！
它只是给 tmux 发一个「我要按快捷键了」的信号，你按完前缀，再按功能键，就会直接执行对应操作，不会在终端里打出字符。

---

### 现在你可以直接试的操作
1.  进入 tmux
2.  `Ctrl+b` 松开 → 按 `%` → 左右分屏
3.  `Ctrl+b` 松开 → 按 `"` → 上下分屏
4.  `Ctrl+b` 松开 → 按 `c` → 新建窗口
5.  `Ctrl+b` 松开 → 按 `数字` → 切换对应窗口（比如 `Ctrl+b 0` 切回第一个窗口）

需要我帮你把 `.tmux.conf` 改成更适合新手的完整配置（比如鼠标滚动、窗口切换、复制粘贴）吗？

****



### 更加完善的tmux配置文件

我直接给你**最适合新手、开箱即用、超级舒服**的 `.tmux.conf` 完整配置！
复制粘贴进去，你的 tmux 立刻变得**好用到飞起**！

#### 一、直接覆盖你的配置文件
在终端输入：
```bash
vim ~/.tmux.conf
```

把里面**原来的内容全部删除**，然后粘贴我下面这段**终极新手友好配置**：

```bash
# ========== tmux 新手超级好用配置 ==========

#### 1. 前缀键保持默认：Ctrl + b
#### 用法：先按 Ctrl+b，松开，再按其他键

#### 2. 鼠标支持！！（最重要！）
set -g mouse on

#### 3. 分屏时自动进入当前目录（你原来的功能）
bind-key c new-window -c "#{pane_current_path}"
bind-key % split-window -h -c "#{pane_current_path}"
bind-key '"' split-window -c "#{pane_current_path}"

#### 4. 窗口切换更简单
bind-key C-left prev
bind-key C-right next

#### 5. 复制粘贴（像正常电脑一样用）
bind-key -T copy-mode-vi MouseDragEnd1Pane send-keys -X copy-pipe-and-cancel "xclip -in -selection clipboard"
set -g set-clipboard on

#### 6. 美化底部状态栏
set -g status-bg green
set -g status-fg black

#### 7. 窗口编号从 1 开始（更符合习惯）
set -g base-index 1
set -g pane-base-index 1
```

粘贴好后：
**按 Esc → 输入 :wq → 回车保存**

---

#### 二、立刻让配置生效！
在终端输入：
```bash
tmux source-file ~/.tmux.conf
```

如果已经开了 tmux，先退出：
```bash
tmux kill-server
```

再重新进：
```bash
tmux
```

---

#### 三、现在你的 tmux 拥有这些神功能
#### ✅ 鼠标完全支持（新手最爽）
- 可以**鼠标滚轮滚动**看历史
- 可以**鼠标点哪个窗格就切哪个**
- 可以**鼠标拖动分割线调整分屏大小**

#### ✅ 分屏（你会爱上）
- `Ctrl+b` → 再按 `"` → **上下分屏**
- `Ctrl+b` → 再按 `%` → **左右分屏**
- `Ctrl+b` → 再按 `c` → **新建窗口**

#### ✅ 复制粘贴（和 Windows 一样）
- 鼠标**选中文字** → 自动复制
- 鼠标**右键** → 自动粘贴

#### ✅ 窗口切换
- `Ctrl+b` → 再按 `数字键` → 跳对应窗口

---

#### 四、最简单的 3 个必学快捷键
1. **上下分屏**
`Ctrl+b` 松开 → 按 `"`
2. **左右分屏**
`Ctrl+b` 松开 → 按 `%`
3. **新建窗口**
`Ctrl+b` 松开 → 按 `c`

---

#### 五、你现在的 tmux 已经是
**专业级 + 新手友好 + 鼠标全能**
完全可以用来写代码、编译、开多个终端了！

---