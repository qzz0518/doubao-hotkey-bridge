# Doubao Hotkey Bridge

Doubao Hotkey Bridge 是一个 macOS 状态栏小工具，用来把 Logitech Options+ 发出的快捷键转换成另一个快捷键。

它最初用于解决这个场景：

- 豆包语音输入只能设置 `fn`、`command`、`option`、`control` 这类修饰键或组合键。
- Logitech Options+ 可以给鼠标按钮发送复杂快捷键，但直接发送单独 `Control` 时，豆包不一定能识别。
- 本工具监听一个普通全局快捷键，例如 `Command + O`，然后模拟输出两次左 `Control`，从而触发豆包“免按模式”。

## 功能

- 常驻 macOS 状态栏，不占 Dock。
- 可在设置界面配置触发快捷键。
- 可配置输出快捷键，包括纯修饰键，例如单独 `Control`。
- 可配置输出次数、按下时长、输出间隔。
- 默认适配豆包语音输入：
  - 触发：`Command + O`
  - 输出：左 `Control`
  - 输出次数：`2`
  - 按下时长：`50 ms`
  - 输出间隔：`10 ms`

## 安装

在项目目录执行：

```sh
./scripts/install-launch-agent.sh
```

脚本会完成这些操作：

- 使用 SwiftPM 编译 release 版本。
- 打包生成 `DoubaoHotkeyBridge.app`。
- 优先安装到 `/Applications/DoubaoHotkeyBridge.app`。
- 如果没有权限写入 `/Applications`，则安装到 `~/Applications/DoubaoHotkeyBridge.app`。
- 创建当前用户的 LaunchAgent，让应用登录后自动启动。

安装后，菜单栏会出现 `⌃⌃` 图标。

## 使用

1. 在 Logitech Options+ 中，把鼠标按钮设置为键盘快捷键：

   ```text
   Command + O
   ```

2. 在豆包语音输入中，把免按模式快捷键设置为：

   ```text
   左 Control
   ```

3. 点击菜单栏 `⌃⌃`，打开设置。

4. 保持默认配置，或按需修改：

   ```text
   触发快捷键：Command + O
   输出快捷键：Control + 无，仅修饰键
   输出次数：2
   按下时长：50 ms
   间隔：10 ms
   ```

5. 点击“保存并重启监听”。

## 权限

本工具需要 macOS 辅助功能权限来发送键盘事件。

打开：

```text
系统设置 -> 隐私与安全性 -> 辅助功能
```

然后允许：

```text
DoubaoHotkeyBridge
```

如果刚更新或重新安装应用后失效，可以把权限开关关掉再打开，然后在菜单栏中点击：

```text
⌃⌃ -> 重启监听
```

## 设置说明

### 触发快捷键

这是 Logitech Options+ 需要发送的快捷键。

默认使用：

```text
Command + O
```

如果 `Command + O` 在某些前台应用里冲突，可以改用更冷门的组合键：

```text
Command + Option + O
Command + Option + Shift + O
Control + Option + Command + O
```

不建议使用 `Command + V`、`Command + L` 这类常见应用快捷键。

### 输出快捷键

这是工具收到触发快捷键后模拟发送的目标快捷键。

如果豆包设置的是左 `Control`，这里应配置为：

```text
Control + 无，仅修饰键
```

因为豆包免按模式要求“双击开始说话”，所以输出次数通常设置为 `2`。

### 时长和间隔

默认参数：

```text
按下时长：50 ms
间隔：10 ms
```

如果目标应用没有识别到输出键，可以尝试把两项都调到 `100 ms`。

## 开发

构建：

```sh
./scripts/build.sh
```

直接运行：

```sh
./scripts/run.sh
```

安装并开机启动：

```sh
./scripts/install-launch-agent.sh
```

卸载：

```sh
./scripts/uninstall-launch-agent.sh
```

## 项目结构

```text
Package.swift
Sources/DoubaoHotkeyBridge/main.swift
scripts/build.sh
scripts/run.sh
scripts/install-launch-agent.sh
scripts/uninstall-launch-agent.sh
```

## 日志

运行日志位于：

```text
~/Library/Logs/DoubaoHotkeyBridge/bridge.log
```

安装脚本 stdout/stderr 日志位于项目本地：

```text
logs/stdout.log
logs/stderr.log
```

这些日志不会提交到 Git。

## 卸载

```sh
./scripts/uninstall-launch-agent.sh
```

该脚本会移除：

- LaunchAgent
- `/Applications/DoubaoHotkeyBridge.app`
- `~/Applications/DoubaoHotkeyBridge.app`

用户偏好设置和系统辅助功能授权不会被脚本删除。

## 隐私

本工具只在本机运行，不访问网络，不上传数据。

它监听你配置的全局快捷键，并在触发后发送你配置的目标快捷键。
