<div align="center">
<h1>Glyphpad</h1>
<h4 style="font-weight: bold">一个原生 macOS Launchpad 替代品</h4>

![版本](https://img.shields.io/badge/version-1.0.0-blue)

> [!NOTE]
> Apple 让 Launchpad 消失了, Glyphpad 想用开源的方式把它带回来。

</div>

[English README](README.md)


这是一个仅 3 MB 的原生 macOS Launchpad 替代品：

1. 打开；

2. 输入几个字母

3. 启动应用

4. 然后继续做你的事。

Glyphpad 保留经典的全屏网格、搜索、文件夹、分页和拖拽排序，再补上 Launchpad 本来就该有的能力：自定义布局、自定义背景、自定义图标包、全局快捷键和独立设置窗口。重要数据都留在本机 SQLite。后续的大模型辅助整理会是帮手，不会替你接管本机数据。

## 截图

![Glyphpad 启动器](docs/screenshots/launcher.png)

## 特点

- **Launchpad 回来了**：Apple 移除它之后，Glyphpad 把全屏应用网格这件事重新做回来。
- **仅约 3 MB**：小到像系统自带工具，而不是又一个平台。
- **原生、快速**：它是 macOS app。
- **搜索优先**：打开就能直接打字，搜索框已经准备好。
- **鼠标可以先歇会儿**：方向键选择应用和文件夹，按回车直接打开。
- **文件夹和排序会保存**：拖拽排序、创建文件夹、拖入拖出，布局都会记住。
- **右键就能收拾**：在 Finder 中显示、移出文件夹，或者只从 Glyphpad 隐藏，不会卸载应用。
- **不留空文件夹**：文件夹空了就自动清理。
- **经典或紧凑都行**：想要 Launchpad 节奏就横向分页，应用很多就纵向滚动。
- **自定义 Launchpad 背景**：换成你自己的图片，再调一下虚化强度，让它看起来就是你的启动器。
- **图标也能换**：从文件夹或 zip 导入图标包，Glyphpad 会在本地自动匹配应用图标。
- **外观自己定**：行数、列数、图标大小、背景图片、虚化强度、导入图标和自动排列都能调。
- **全局快捷键**：一键呼出，也可以换成你自己的快捷键。
- **默认本地优先**：应用元数据、布局、文件夹、设置和后续分类历史都存在本机 SQLite。
- **为智能整理预留接口**：OpenAI 兼容 API 配置已经准备好，后续可以接自动分类流程。

## 环境要求

- 安装 Xcode 的 macOS。
- Swift 6 工具链。
- 系统 SQLite 库。

当前 Swift Package 的构建平台基线是 `.macOS(.v15)`；产品目标是作为 macOS 26+ 的 Launchpad 替代品。

## 构建方式

使用 Swift Package Manager 构建和测试：

```sh
swift build
swift test
```

使用 Xcode 命令行构建 app scheme：

```sh
xcodebuild -scheme GlyphpadApp -destination 'platform=macOS' build
```

生成本地 macOS app bundle：

```sh
bash scripts/build-app-bundle.sh
```

生成结果位于：

```text
dist/Glyphpad.app
```

## 使用方式

打开生成的 app：

```sh
open dist/Glyphpad.app
```

Glyphpad 以辅助应用形式运行，启动器打开时不会常驻显示 Dock 图标。

基本使用流程：

1. 打开 Glyphpad，全屏启动器出现。
2. 直接输入搜索，点一下应用就启动。
3. 用完按 `ESC`，或者点击空白处关闭。
4. 拖拽应用调整顺序。
5. 把一个应用拖到另一个应用上，就能创建文件夹。
6. 应用可以拖进文件夹，也可以再拖回顶层。
7. 右键点击应用，可以打开、在 Finder 中显示、移出文件夹，或者只从 Glyphpad 隐藏。
8. 使用 `Command + ,` 打开设置窗口，调整布局、分页、背景、图标包、隐藏应用、API 和全局快捷键。
9. 通过 `Option + Space` 快捷启动。

## 快捷键

| 快捷键 | 功能 |
| --- | --- |
| `Option + Space` | 默认全局快捷键，用于显示或隐藏 Glyphpad，可在设置中修改。 |
| `Command + ,` | Glyphpad 激活时打开设置窗口。 |
| `ESC` | 关闭启动器。 |
| `方向键` | 选择应用和文件夹；未选中图标时，左右键按页切换横向分页。 |
| `Return` | 启动选中的应用，或打开选中的文件夹。 |
| `Command + Q` | 退出 Glyphpad。 |

## 设置窗口

Glyphpad 不把启动器塞满按钮。所有配置都放在独立设置窗口里：

- **Layout**：自动排列、列数、行数、图标大小、纵向滚动和横向分页。
- **Applications**：恢复隐藏应用，并查看启动器内可用的右键操作。
- **Keyboard**：录制自定义全局快捷键，并可恢复默认快捷键。
- **Appearance**：选择背景图片、调整虚化强度、导入图标包、清除导入图标。
- **API**：本地保存 OpenAI 兼容 endpoint 和 API key，为后续分类能力提供配置基础。

## 图标包

想让 Glyphpad 更像你的桌面，而不是一台刚拆封的新 Mac？到 **Settings -> Appearance -> Icon Pack** 导入图标包。

支持这些来源：

- 一个包含图标文件的文件夹。
- 一个包含图标文件的 `.zip`。
- 图片格式：`icns`、`png`、`jpg`、`jpeg`、`tif`、`tiff`、`webp`。

匹配规则很直接：文件名可以用应用 bundle id、app id、显示名或 `.app` 名。例如：

```text
com.apple.Safari.icns
Safari.png
Visual Studio Code.png
```

Glyphpad 会把匹配到的图标复制到自己的 Application Support 目录里，所以原始图标包之后移动或删除，也不影响已经导入的图标。

## 本地数据

运行时数据保存在本机：

```text
~/Library/Application Support/Glyphpad/Glyphpad.sqlite
```

SQLite 数据库包含应用元数据、文件夹、文件夹成员、启动器布局顺序、启动器设置、导入图标覆盖、分类和分类建议相关表。

## 开发流程

项目协作流程记录在 [AGENTS.md](AGENTS.md)。有明确范围的迭代会记录在 `spaces/YYYY-MM-DD-short-requirement-name/` 下，包括背景、TODO、决策和验收标准。

常用开发命令：

```sh
swift build
swift test
xcodebuild -scheme GlyphpadApp -destination 'platform=macOS' build
```
