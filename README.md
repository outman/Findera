<img align="right" src="docs/images/findera.png" width="104" alt="Findera">

# Findera

**简体中文** · [繁體中文](docs/i18n/zh-Hant.md) · [English](docs/i18n/en.md) · [日本語](docs/i18n/ja.md) · [한국어](docs/i18n/ko.md) · [Deutsch](docs/i18n/de.md) · [Français](docs/i18n/fr.md) · [Español](docs/i18n/es.md) · [Português (Brasil)](docs/i18n/pt-BR.md) · [Italiano](docs/i18n/it.md) · [Русский](docs/i18n/ru.md)

使用 Findera，可以直接在 Finder（访达）中**新建文件、拷贝路径或打开终端**。三个操作都可以从 Finder 工具栏、右键菜单或 Mac 菜单栏执行。

支持 macOS 14 及以上版本。主应用和 Finder 扩展均提供 [11 种语言](#语言支持)，界面跟随 macOS 的语言偏好。

## 首次使用

1. 将 `Findera.app` 放入「应用程序」文件夹并打开。Findera 默认在菜单栏显示图标，启动时不会弹出主窗口。如果尚未安装，可先[从源码构建](#从源码构建)。
2. 点击菜单栏中的 Findera 图标，选择「设置 → 工具栏」，点击「一键启用」。如果启用失败，点击「打开系统设置」，找到 Findera 并勾选它的「访达扩展」。
3. 在 Finder 的文件夹空白处点按右键，选择「新建文件」。按 ⌘A 选中完整文件名，输入 `notes.md`，按 Return 创建。Finder 会自动选中新文件。

<img src="docs/images/toolbar.png" width="480" alt="Findera 工具栏设置页，底部提供一键启用、打开系统设置和重新启动 Finder 三个按钮">

如果工具栏中没有 Findera 按钮，在 Finder 中选择「显示 → 自定工具栏…」，将 Findera 拖到工具栏。若列表中也找不到它，可回到「设置 → 工具栏」点击「重新启动 Finder」。已打开的 Finder 窗口会关闭后重新打开。

## 使用方法

选中文件或文件夹后，点击 Finder 工具栏中的 Findera 按钮，或直接点按右键，选择要执行的操作。

| Finder 中的选择 | 新建文件、打开终端的位置 | 拷贝路径的内容 |
| --- | --- | --- |
| 未选中任何项目 | 当前文件夹 | 当前文件夹的路径 |
| 一个文件 | 文件所在的文件夹 | 文件的完整路径 |
| 一个文件夹 | 选中的文件夹内 | 选中文件夹的路径 |
| 多个项目 | 按第一个项目确定位置 | 所有选中项目的路径，每行一条 |

### 新建文件

默认文件名为 `Undefined.txt`，遇到重名会依次建议 `Undefined 2.txt`、`Undefined 3.txt`。输入框默认只选中文件名主体，直接输入可以保留 `.txt`。要创建其他类型的空文件，按 ⌘A 全选后输入完整文件名，例如 `README.md` 或 `.gitignore`。

按 Return 创建，按 Esc 取消。取消后不会留下文件，已有的同名文件也不会被覆盖。

### 拷贝路径

Findera 将完整路径以纯文本写入剪贴板。拷贝成功后没有提示，直接按 ⌘V 粘贴即可。例如，同时选中两个文件后，粘贴结果如下。

```text
/Users/alex/Project/README.md
/Users/alex/Project/notes.txt
```

### 打开终端

选择「打开终端」即可在目标文件夹中使用默认终端。若菜单中有多个终端，可通过「用其他终端打开」临时指定应用，默认设置保持不变。

在「设置 → 终端」中可选择默认终端和菜单中显示的应用。Findera 会自动检测已安装的 Terminal、iTerm2、Ghostty、Warp、Hyper、cmux、Kaku、WezTerm、Alacritty、kitty 和 Tabby。

## 自定义菜单

在「设置 → 右键菜单」中可单独开关三个操作，也可以把它们收入「Findera」二级菜单。关闭「在 Finder 右键菜单中显示」不会影响工具栏按钮。

<p>
  <img src="docs/images/context-menu.png" width="48%" alt="右键菜单设置，可选择显示的操作或收入二级菜单">
  <img src="docs/images/terminals.png" width="48%" alt="终端设置，可选择默认终端和菜单中显示的终端">
</p>

在「设置 → 通用」中可开启「登录时自动启动」或隐藏菜单栏图标。隐藏后，仍可从 Finder 工具栏的 Findera 菜单进入「设置」，也可以在「应用程序」中再次打开正在运行的 Findera。

## 权限与故障排查

- **菜单栏提示需要控制 Finder**。只有从 Mac 菜单栏执行操作时，Findera 才需要通过自动化权限读取 Finder 的当前窗口和所选项目。若之前拒绝了授权，在「系统设置 → 隐私与安全性 → 自动化」中允许 Findera 控制 Finder。使用 Finder 工具栏和右键菜单无需这项权限。
- **右键菜单缺少某个操作**。先检查「设置 → 右键菜单」中的开关。若 Finder 无法提供对应的文件夹或路径，菜单会隐藏该操作。
- **错误提示没有显示完整内容**。点击提示中的「查看详情…」，即可滚动查看或复制完整错误信息。

## 语言支持

点击语言名称可查看对应的安装步骤、界面截图和使用说明。下表列出三项功能在各语言菜单中的名称。

| 使用指南 | 新建文件 | 拷贝路径 | 打开终端 |
| --- | --- | --- | --- |
| [简体中文](#首次使用) | 新建文件 | 拷贝路径 | 打开终端 |
| [繁體中文](docs/i18n/zh-Hant.md) | 新增檔案 | 拷貝路徑 | 打開終端機 |
| [English](docs/i18n/en.md) | New File | Copy Path | Open Terminal |
| [日本語](docs/i18n/ja.md) | 新規ファイル | パスをコピー | ターミナルを開く |
| [한국어](docs/i18n/ko.md) | 새 파일 | 경로 복사 | 터미널 열기 |
| [Deutsch](docs/i18n/de.md) | Neue Datei | Pfad kopieren | Terminal öffnen |
| [Français](docs/i18n/fr.md) | Nouveau fichier | Copier le chemin | Ouvrir le terminal |
| [Español](docs/i18n/es.md) | Nuevo archivo | Copiar ruta | Abrir terminal |
| [Português (Brasil)](docs/i18n/pt-BR.md) | Novo arquivo | Copiar caminho | Abrir terminal |
| [Italiano](docs/i18n/it.md) | Nuovo file | Copia percorso | Apri terminale |
| [Русский](docs/i18n/ru.md) | Новый файл | Скопировать путь | Открыть терминал |

## 从源码构建

1. 在 Xcode 中打开 [Findera.xcodeproj](Findera.xcodeproj)。
2. 在「Signing & Capabilities」中，为 `Findera` 和 `FinderaExtension` 两个目标选择同一个开发团队，并保持两者的 App Group 一致。
3. 选择 `Findera` 方案和 `My Mac`，按 ⌘B 构建。在 Xcode 的 Products 中找到 `Findera.app`，复制到「应用程序」文件夹，然后按[首次使用](#首次使用)的步骤启用扩展。
