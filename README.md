# 数独游戏

这是一个 HarmonyOS / ArkTS 数独游戏工程，入口打开后就是可玩的数独棋盘。

## 功能

- 四档难度：简单、中等、困难、专家
- 新局生成
- 点选格子后填入数字
- 候选数字模式
- 清除当前格
- 提示当前格
- 错误格提示和完成检测

## 项目结构

```text
数独游戏/
  AppScope/app.json5
  build-profile.json5
  entry/
    src/main/module.json5
    src/main/ets/entryability/EntryAbility.ets
    src/main/ets/pages/Index.ets
    src/main/ets/model/SudokuEngine.ets
    src/main/resources/base/
```

## 开源来源

数独核心参考并转写自 MIT 许可的 `robatron/sudoku.js`：https://github.com/robatron/sudoku.js

详细说明见 `THIRD_PARTY_NOTICES.md`。

## 打开方式

1. 用 DevEco Studio 打开 `D:\CodeX\数独游戏`。
2. 等待工程同步。
3. 在 DevEco Studio 中配置本机调试签名。
4. 选择模拟器或真机运行 `entry` 模块。

当前机器没有检测到 `hvigorw` / `ohpm` 命令，所以本地命令行没有直接编译 HAP。
