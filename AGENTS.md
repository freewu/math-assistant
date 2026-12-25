# AGENTS.md

本文件约定本仓库的协作与发布流程，所有协作者（包括 AI Agent）都必须遵守。

## 项目简介

`math-assistant`（数学助手）：使用 Flutter 开发，面向小学到大学的可交互数学可视化实验工具箱。
支持 Android / iOS / Web / Windows / Linux / macOS。

## 工具链

本项目统一使用 [just](https://github.com/casey/just) 管理日常任务，运行 `just` 可查看全部任务：

| 命令 | 说明 |
| --- | --- |
| `just` | 列出所有任务 |
| `just deps` | 安装依赖（`flutter pub get`） |
| `just analyze` | 静态分析（`flutter analyze`） |
| `just test` | 运行测试（`flutter test`） |
| `just check` | 提交前检查：静态分析 + 测试 |
| `just run [设备]` | 本地运行，如 `just run chrome` |
| `just dev` | 本地调试：Windows 启动 windows 调试，macOS 启动 macos 调试 |
| `just gen` | 重新生成演示目录 `assets/catalog/tools.json` |
| `just build-<平台>` | 本地构建 win / linux / macos / android / ios / web |
| `just commit "消息"` | 提交全部改动并推送到远程 |
| `just bump <版本号>` | 仅修改 `pubspec.yaml` 版本号（构建号自动 +1） |
| `just release <版本号>` | 发布新版本：改版本号 → commit → push → 打 tag → push 触发 CI |

## 开发规范

1. **每次开发完成（功能 / 修复结束）必须提交并推送到远程**：
   - 先执行 `just check`，确保静态分析无 error / warning、测试通过。
   - 再执行 `just commit "<提交信息>"`，等价于 `git add -A && git commit && git push origin main`。
   - 提交信息遵循 Conventional Commits：`feat:` / `fix:` / `chore:` / `docs:` / `refactor:` / `test:`。
2. 未接到「修改版本号」指令时，**不得**修改 `pubspec.yaml` 中的版本号，也不得打 tag。
3. 生成物（`build/`、`.dart_tool/` 等）已在 `.gitignore` 中忽略，不要手动提交。
4. 经验沉淀：踩到坑或发现新的约定，补充到本文件。

## 版本发布规范

**只有接到「修改版本号」（发布）指令时才执行发布流程**，统一通过 `just release <版本号>` 完成：

```bash
just release 1.1.0
```

该命令依次执行：

1. 修改 `pubspec.yaml` 的 `version: X.Y.Z+构建号`（构建号在原有基础上自动 +1）。
2. 执行 `just check` 校验。
3. `git commit -m "chore(release): vX.Y.Z"` 并 `git push` 到 `main`。
4. 创建附注标签 `vX.Y.Z` 并 `git push origin vX.Y.Z`。

推送 tag 后会触发 GitHub Actions（`.github/workflows/release.yml`）：

- 并行打包编译 **Windows / Linux / macOS / Android / iOS** 五个平台的独立可执行文件或安装包；
- 自动汇总本版本自上一个 tag 以来的提交内容，作为 GitHub Release 说明；
- 将五个平台的产物上传到对应的 GitHub Release 页面。

### 各平台产物

| 平台 | 产物 |
| --- | --- |
| Windows | `math-assistant-<tag>-windows-x64.zip`（免安装可执行目录） |
| Linux | `math-assistant-<tag>-linux-x64.tar.gz`（可直接运行的 bundle） |
| macOS | `math-assistant-<tag>-macos.zip`（`math_assistant.app`） |
| Android | `math-assistant-<tag>-android.apk`（通用安装包） |
| iOS | `math-assistant-<tag>-ios-unsigned.ipa`（未签名包，需配置签名证书 Secrets 后才能真机安装） |

### 发布前检查

- `just check` 必须通过。
- 发布后到 GitHub Actions 页面确认五个平台全部构建成功、Release 产物齐全。
