# 数学助手 —— 项目任务入口。运行 `just` 列出所有任务。

set shell := ["bash", "-euo", "pipefail", "-c"]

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
    #!/usr/bin/env bash
    set -euo pipefail
    case "$(uname -s)" in
      MINGW*|MSYS*|CYGWIN*|Windows_NT)
        echo "启动 Windows 调试..."
        flutter run -d windows
        ;;
      Darwin)
        echo "启动 macOS 调试..."
        flutter run -d macos
        ;;
      *)
        echo "just dev 仅支持 Windows / macOS，当前系统：$(uname -s)" >&2
        exit 1
        ;;
    esac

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
    #!/usr/bin/env bash
    set -euo pipefail
    cur=$(sed -n 's/^version: *//p' pubspec.yaml)
    build=${cur#*+}
    [[ "$build" =~ ^[0-9]+$ ]] || build=0
    next=$((build + 1))
    sed -i -E "s/^version: *.*/version: {{version}}+${next}/" pubspec.yaml
    echo "pubspec.yaml version -> {{version}}+${next}"

# 发布新版本：改版本号 → 检查 → commit → push → 打 tag → push 触发 GitHub Actions 打包五平台 Release
release version:
    #!/usr/bin/env bash
    set -euo pipefail
    just bump {{version}}
    just check
    git add -A
    git commit -m "chore(release): v{{version}}"
    git push
    git tag -a "v{{version}}" -m "v{{version}}"
    git push origin "v{{version}}"
    echo "已推送 tag v{{version}}，GitHub Actions 开始打包五平台产物并创建 Release"
