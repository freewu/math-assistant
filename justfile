# 数学助手 —— 项目任务入口。运行 `just` 列出所有任务。

set shell := ["bash", "-euo", "pipefail", "-c"]
# Windows 上 PATH 里的 bash 可能是 WSL 的 bash，会拿到 Windows 路径而失败，
# 因此 Windows 统一改用 PowerShell 执行配方。
set windows-shell := ["powershell.exe", "-NoLogo", "-Command"]

# 列出所有任务
default:
    @just --list --unsorted

# 安装依赖
deps:
    flutter pub get

# 静态分析
analyze:
    flutter analyze

# 运行测试
test:
    flutter test

# 提交前检查：静态分析 + 测试
check: analyze test

# 本地运行（可指定设备：just run chrome）
run *args:
    flutter run {{args}}

# 本地调试：Windows 启动 windows 调试，macOS 启动 macos 调试
dev:
    flutter run -d {{ if os() == "windows" { "windows" } else if os() == "macos" { "macos" } else { error("just dev 仅支持 Windows / macOS，当前系统：" + os()) } }}

# 重新生成 assets/catalog/tools.json
gen:
    dart run tool/generate_catalog.dart

# ---------- 本地构建 ----------

# 构建 Windows 桌面版
build-win:
    flutter build windows --release

# 构建 Linux 桌面版
build-linux:
    flutter build linux --release

# 构建 macOS 桌面版
build-macos:
    flutter build macos --release

# 构建 Android APK
build-android:
    flutter build apk --release

# 构建 iOS（未签名）
build-ios:
    flutter build ios --release --no-codesign

# 构建 Web
build-web:
    flutter build web --release

# ---------- 提交与发布 ----------

# 提交全部改动并推送到远程：just commit "feat: xxx"
commit msg:
    git add -A
    git commit -m "{{msg}}"
    git push

# 仅修改 pubspec.yaml 版本号（构建号自动 +1）：just bump 1.1.0
bump version:
    dart run tool/bump_version.dart {{version}}

# 发布新版本：改版本号 → 检查 → commit → push → 打 tag → push 触发 GitHub Actions 打包五平台 Release
release version:
    just bump {{version}}
    just check
    git add -A
    git commit -m "chore(release): v{{version}}"
    git push
    git tag -a "v{{version}}" -m "v{{version}}"
    git push origin "v{{version}}"
    @echo "已推送 tag v{{version}}，GitHub Actions 开始打包五平台产物并创建 Release"
