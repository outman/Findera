# Findera 设计文档

- 日期：2026-12-10
- 状态：待审阅
- 范围：Findera 主应用、FinderaExtension（Finder Sync 扩展）

## 1. 目标

Findera 是一个 Finder 增强工具，提供三个功能：

1. 新建文件：在目标目录创建空文件，再弹出命名面板。默认文件名是 `Undefined.txt`。
2. 拷贝路径：把所选项目的 POSIX 路径写入剪贴板。
3. 打开终端：在目标目录打开终端应用。

三个功能有两个入口：

- Finder 工具栏按钮。按钮由 Finder Sync 扩展提供，点击弹出下拉菜单。
- 菜单栏状态项。点击弹出菜单，包含同样的功能和设置入口。

此外支持 Finder 右键菜单和登录时自动启动。右键菜单的内容、菜单中显示的终端、默认终端都可以在设置中配置。

## 2. 约束

| 项目 | 约定 |
|---|---|
| 最低系统版本 | macOS 14.0 |
| 开发环境 | Xcode 27.2，Swift 6.4 |
| 分发方式 | Developer ID 签名加公证后自行分发，不上架 Mac App Store |
| 主应用 | 不沙盒，`LSUIElement`，不显示 Dock 图标 |
| 扩展 | 保持沙盒 |
| 界面语言 | 简体中文和英文，跟随系统语言 |

主应用不沙盒，因为三个功能需要在任意目录创建文件、把文件夹交给终端应用，这些都在沙盒之外。App Store 要求主应用沙盒，所以不支持上架。扩展保持沙盒，因为未沙盒的 Finder Sync 扩展会被系统拒绝执行。

## 3. 总体结构

Findera 由三个编译单元组成：

| 单元 | 说明 |
|---|---|
| `FinderaExtension` | Finder Sync 扩展 target |
| `Findera` | 主应用 target |
| `Shared` | 一个目录，同时加入上面两个 target |

职责划分：

- 扩展只负责界面的入口部分：工具栏按钮、工具栏菜单、右键菜单、读取当前目录和所选项目、把动作转交给主应用。扩展不显示界面，也不执行功能。
- 主应用负责其余部分：执行三个功能、命名面板、提示浮层、菜单栏状态项和菜单、设置窗口、登录时自动启动。
- `Shared` 放两个 target 都要用到的代码：动作定义、菜单模型、目标位置规则、请求的编码与解码、终端标识、设置的键名和读取。

源码布局：

```
Findera/
  App/         应用入口、AppDelegate、设置窗口入口
  StatusBar/   菜单栏状态项
  Actions/     三个功能、请求的接收、命名面板、提示浮层
  Terminals/   终端检测与打开
  Finder/      AppleScript 查询、自动化授权状态
  Settings/    设置模型、扩展启用引导、设置窗口
  Resources/   应用图标
FinderaExtension/
  FinderSync.swift
  RequestDispatcher.swift   请求的发送
Shared/                    动作、菜单模型及其到 NSMenu 的转换、目标位置规则、
                           请求的编码与解码、终端标识、共享设置、字符串目录、工具栏模板图
FinderaTests/
Scripts/                   模板图生成脚本
```

## 4. 目标位置规则

扩展和主应用都用 `FinderContext` 描述 Finder 的当前状态，它包含两个字段：

- `targeted`：当前目录。没有可用目录时为空。
- `items`：所选项目，按 Finder 给出的顺序。

| 目标类型 | 用于 | 规则 |
|---|---|---|
| 目录 | 新建文件、打开终端 | 取第一个所选项目：文件夹用其本身，文件用所在文件夹。没有所选项目时用 `targeted` |
| 路径列表 | 拷贝路径 | 有所选项目时取全部所选项目，没有时取 `targeted` |

多个文件夹同时被选中时只处理第一个，与 OpenInTerminal 一致。

算不出目标时的处理：

- 扩展提供的菜单里，算不出目标的项目不显示。例如在「最近使用」里右键空白处。
- 菜单栏菜单触发时算不出目标，提示「找不到目标文件夹」。

上下文的来源有两个：

| 入口 | 来源 | 授权 |
|---|---|---|
| 工具栏、右键菜单 | 扩展调用 `targetedURL()` 和 `selectedItemURLs()`，随请求传给主应用 | 不需要 |
| 菜单栏菜单 | 主应用用 AppleScript 向 Finder 查询所选项目和最前面 Finder 窗口的目录，没有窗口时取桌面 | 需要「控制 Finder」的自动化授权，只需授予一次 |

## 5. 工具栏按钮与菜单

按钮的外观由 Finder 绘制，包括玻璃材质、悬停和选中状态，与系统自带的工具栏图标一致。

- `toolbarItemImage` 只提供一张黑色加透明的模板图，图形是左右对称的定位圆环。图中不画边框、胶囊和箭头。
- 点击整个图标弹出菜单。
- 菜单内容见第 7 节。

为了读到所选项目和当前目录，扩展把 `directoryURLs` 设为全部已挂载的卷，并监听卷的挂载。这是 Apple 文档的要求：只有在受监控的目录里，这两个接口才返回有效值。扩展不设置角标。

扩展的菜单项按 Apple 的 Finder Sync 模板来写：不设 `target`，每个功能在 principal class 上有一个非私有的动作方法。Finder 把点击传回扩展时，能确认传回来的只有动作和标题，「用其他终端打开」靠标题识别终端。菜单项上的其他属性不保证能传回来。

模板自带的 `Example Menu`、角标图和演示目录全部移除。

## 6. 右键菜单

扩展在两种情况下提供右键菜单：

- 右键所选项目（`contextualMenuForItems`）。
- 右键 Finder 窗口的空白处或桌面（`contextualMenuForContainer`）。

设置中有三项：

| 设置 | 默认值 | 作用 |
|---|---|---|
| 在 Finder 右键菜单中显示 | 开 | 关闭后右键菜单里不出现任何 Findera 项目 |
| 显示的功能 | 三个功能全选 | 只显示勾选的功能 |
| 收入「Findera」二级菜单 | 关 | 开启后所有项目收进一个名为 Findera 的二级菜单，减少对右键菜单的占用 |

扩展每次被要求提供菜单时都重新读取设置，所以设置的修改立即生效。

## 7. 菜单模型

三个入口的菜单都由 `Shared` 里的同一个菜单模型生成，再各自转换成 `NSMenu`。这样菜单内容可以在单元测试里验证。

```
新建文件…
拷贝路径
──────────
打开终端              使用默认终端，一次点击
用其他终端打开 ▸       只在还有其他可用的终端时出现
──────────
设置…                 工具栏和菜单栏有，右键菜单没有
退出 Findera           只有菜单栏有
```

| 位置 | 显示的功能 | 设置与退出 |
|---|---|---|
| 工具栏 | 三个功能全部 | 设置… |
| 菜单栏 | 三个功能全部 | 设置…、退出 Findera |
| 右键菜单 | 设置里勾选的功能，可收入二级菜单 | 无 |

「用其他终端打开」列出除默认终端之外所有可用的终端，每项直接打开对应的终端。

## 8. 扩展到主应用的转交

扩展不执行功能，只把请求交给主应用：

1. 扩展把动作、终端（如果有）和 `FinderContext` 编码成 JSON。
2. JSON 经 Base64URL 编码后放进 `findera://request?payload=…`。
3. 扩展把这个 URL 交给系统打开。主应用未运行时被自动启动，已运行时直接收到请求。

扩展保持沙盒。发出请求的优先做法是在扩展里调用 `NSWorkspace` 打开这个 URL。如果 macOS 27 不允许，退回 OpenInTerminal 的做法：用 `NSUserAppleScriptTask` 执行一个固定的脚本，由脚本调用 `open`。两种做法只影响扩展里发送请求的一个类型，主应用一侧完全相同。退回脚本做法时，主应用启动时要把脚本写入 `~/Library/Application Scripts/cn.basecrypto.Findera.FinderaExtension/`。

主应用收到请求后先校验，再执行：

- `payload` 解码后不超过 1 MB，`items` 不超过 10000 项。
- `action` 必须是已知的动作，`terminal` 必须是已知的终端。
- 所有 URL 必须是绝对路径的文件 URL。
- 校验不通过时忽略请求并记录日志。

请求只含动作和路径，不含任何要执行的命令。请求经 `findera://` URL 传递，内容是 Base64URL 编码的 JSON。

## 9. 三个功能

### 9.1 新建文件

1. 按第 4 节算出目标目录。
2. 创建空文件。`Undefined.txt` 已存在时依次用 `Undefined 2.txt`、`Undefined 3.txt`。
3. 弹出命名面板：预填当前文件名，默认只选中主文件名，扩展名不选中。
4. 面板有三种结束方式：
   - 按 Return 或点「改名」：改名后关闭。文件名没有变化时直接关闭。
   - 按 Esc 或点「取消」：不改名，保留默认文件名。
   - 文件名为空、包含 `:` 或 `/`、或与目录里的其他文件重名：面板内显示原因并保持打开。
5. 面板关闭后，在 Finder 中选中新文件。

目标目录不可写时显示错误说明。命名面板显示在鼠标所在屏幕的顶部居中。

### 9.2 拷贝路径

- 按第 4 节取路径列表，用换行拼接后以纯文本写入剪贴板。
- 之后在鼠标所在屏幕的顶部居中显示约 1.5 秒的提示浮层，内容是「已拷贝路径」和路径数量。

### 9.3 打开终端

- 按第 4 节取目标目录。使用请求指定的终端，没有指定时用默认终端。
- 以新窗口打开。
- 终端应用找不到或无法启动时显示错误说明。

动作完成后，焦点还给之前的应用。新建文件以命名面板关闭为准。

## 10. 终端支持

支持的终端和各自的打开方式如下。打开方式取自 OpenInTerminal 的实现。

| 终端 | Bundle ID | 打开方式 |
|---|---|---|
| Terminal | `com.apple.Terminal` | 让应用打开文件夹 |
| iTerm2 | `com.googlecode.iterm2` | 让应用打开文件夹 |
| Ghostty | `com.mitchellh.ghostty` | 让应用打开文件夹 |
| Warp | `dev.warp` | 让应用打开文件夹 |
| Hyper | `co.zeit.hyper` | 让应用打开文件夹 |
| cmux | `com.cmuxterm.app` | 让应用打开文件夹 |
| Kaku | `fun.tw93.kaku` | 让应用打开文件夹 |
| WezTerm | `com.github.wez.wezterm` | 启动新实例，参数 `start --cwd <目录>` |
| Alacritty | `io.alacritty` | 启动新实例，参数 `--working-directory <目录>` |
| kitty | `net.kovidgoyal.kitty` | 启动新实例，参数 `--single-instance --instance-group 1 --directory <目录>` |
| Tabby | `org.tabby` | 启动新实例，参数 `--directory <目录>` |

两种打开方式都通过 `NSWorkspace` 以参数数组完成，不经过 shell，也不把路径拼进 AppleScript 字符串。文件夹名里有空格、引号或反斜杠都不需要转义。

- 检测：按 Bundle ID 查找已安装的应用。
- 设置里有两项：「默认终端」和「在菜单中显示的终端」。后者只列出已安装的终端。
- 默认值：第一次运行时，已安装的终端全部显示，默认终端是表中第一个已安装的。
- 主应用把可用的终端列表和默认终端写入共享设置，扩展只读取这两个结果。主应用在启动时、设置变化时和每次收到请求时更新它们。
- 存储的默认终端被卸载或取消显示时，回落到表中第一个可用的终端。
- 本机只安装了 Terminal、iTerm2 和 Ghostty。其余终端的打开方式只能按 OpenInTerminal 的实现编写，无法在这里验证。

## 11. 主应用

### 11.1 生命周期

- 启动时不打开窗口，只按设置显示菜单栏图标。登录启动、手动启动、被请求唤起都是如此。
- 收到 `findera://` 请求时校验并执行。
- 再次启动已在运行的主应用时，打开设置窗口。
- 退出入口是菜单栏菜单的「退出 Findera」。

### 11.2 菜单栏状态项

- 状态项使用与工具栏相同的定位圆环模板图。
- 点击显示第 7 节的菜单栏菜单。
- 设置里可以关闭状态项，对应 Apple 对菜单栏图标的要求。关闭后仍然可以从工具栏菜单的「设置…」进入设置。

### 11.3 设置窗口

设置窗口用 ⌘, 打开，有五个分页：

| 分页 | 内容 |
|---|---|
| 通用 | 「登录时自动启动」开关，「在菜单栏显示图标」开关 |
| 工具栏 | 扩展的启用状态、启用步骤，以及「一键启用」「打开系统设置」「重新启动 Finder」三个按钮 |
| 右键菜单 | 第 6 节的三项设置 |
| 终端 | 「默认终端」，「在菜单中显示的终端」 |
| 权限 | Finder 自动化授权状态，注明只有菜单栏菜单需要，以及打开系统设置的按钮 |

扩展读取的设置通过 App Group 共享：两个 target 使用同一个 App Group，主应用写入，扩展读取。

## 12. 登录时自动启动

- 用 `SMAppService.mainApp` 实现，对应「通用」分页的开关，默认关闭。
- 开启后系统显示「需要批准」时，提示到「系统设置 → 通用 → 登录项与扩展」里允许。
- 登录时启动的主应用不打开任何窗口。
- Findera 需要放在固定的位置（例如「应用程序」文件夹）后再开启。移动应用后要重新开关一次。

## 13. 扩展的启用引导

扩展需要用户手动启用，步骤是：

1. 运行一次 Findera。
2. 系统设置 → 通用 → 登录项与扩展 → 扩展，按 App 找到 Findera，勾选访达扩展。
3. 需要时重新启动 Finder。
4. Finder 菜单「显示 → 自定工具栏…」，把 Findera 拖进工具栏。

「工具栏」分页负责引导：

- 显示扩展是否已启用。状态用 `FIFinderSyncController.isExtensionEnabled` 查询，这是 Apple 提供给宿主应用的公开接口。
- 「打开系统设置」调用 `FIFinderSyncController.showExtensionManagementInterface()`，由系统打开扩展管理界面。
- 「一键启用」调用 `pluginkit -e use`，属于尽力而为。macOS 15 的系统设置里缺少 Finder 扩展开关，这个按钮是备用的启用方式。
- 「重新启动 Finder」在确认后执行。

## 14. 图标与 Liquid Glass

| 位置 | 做法 |
|---|---|
| 工具栏 | 黑色加透明的模板图，图形是定位圆环。边框、玻璃材质、悬停和选中状态全部由 Finder 绘制 |
| 菜单栏 | 同一张图形的模板图 |
| 应用图标 | 分层 `.icon` 文件：一个铺满正方形的背景层，加一个居中的前景图形层 |

图形规则：

- 不画边框、胶囊、箭头、阴影和高光。下拉指示器由系统绘制，不应画进图标。
- 应用图标的圆角、阴影、高光和深色外观由系统生成。
- 命名面板和提示浮层在 macOS 26 及以上使用系统的玻璃效果，在 macOS 14 到 25 上使用普通材质面板。
- 应用图标只出现在「应用程序」、聚焦搜索和系统设置的扩展列表里，优先级低于工具栏图标。

应用图标的备选方案：手工编写的 `.icon` 没有公开的 schema，如果无法通过编译，改用同图的全幅 1024×1024 位图，由系统自动分层并加圆角。

## 15. 工程配置

| 项目 | 配置 |
|---|---|
| 最低系统版本 | 工程级和所有 target 统一为 14.0。目前只有扩展是 14.0，工程级和 `FinderaTests` 还是 27.2 |
| 主应用签名 | 自动签名，关闭 App Sandbox，保留 Hardened Runtime |
| 主应用 Info.plist | `LSUIElement`、`NSAppleEventsUsageDescription`、`CFBundleURLTypes`（`findera`） |
| 扩展 | 保持沙盒，移除用户选择文件权限，保留 Hardened Runtime |
| App Group | 两个 target 都加入 `$(TeamIdentifierPrefix)cn.basecrypto.Findera` |
| 界面语言 | 一个字符串目录，同时编入两个 target |

App Group 使用带 Team ID 前缀的形式，这种形式在公证分发时不需要描述文件。如果自动签名要求描述文件，改用 Xcode 自动生成的那一个。

## 16. 测试与验收

### 16.1 单元测试

`FinderaTests` 覆盖 `Shared` 和主应用里不依赖界面的逻辑：

- 目标位置规则：文件夹、文件、没有所选项目、没有目标目录。
- 请求的编码与解码，以及各类不合法请求的拒绝。
- 新建文件的重名递增和文件名校验。
- 多个路径的拼接。
- 终端检测，以及默认终端的回落规则。
- 菜单模型：三个位置在各种设置下的结构。
- 设置的默认值。

### 16.2 手工验收

按风险从高到低：

1. 主应用未运行和已运行两种情况下，三个功能都能从工具栏触发。
2. 工具栏按钮在浅色和深色外观下与系统图标一致，没有箭头。用截图确认。
3. 在桌面、没有窗口和各种目录下都读到正确的目标和所选项目。
4. 扩展启用步骤在 macOS 27.2 上走得通，「一键启用」有效。
5. 右键菜单在所选项目和空白处都出现，设置修改后立即生效。
6. 登录时自动启动的开关有效，登录启动时不出现窗口。
7. 菜单栏菜单的授权提示只出现一次，拒绝后有明确指引。
8. 命名面板的三种结束方式，以及三个已安装终端的打开。
9. 菜单栏图标的开关生效。

## 17. 风险与待验证事项

| 风险 | 应对 |
|---|---|
| 扩展转交请求的方式在 macOS 27 上不成立 | 实现的第一步先验证，不通时退回脚本做法 |
| Finder 不把扩展提供的图片当模板图渲染 | 第一步用截图确认，备选是系统符号或预先着色的图片 |
| macOS 14 到 26 无法在本机实测 | 与版本相关的差异集中在玻璃效果、图标和扩展启用三处，宣称支持之前需要在旧系统上跑一遍 |
| 除本机三款之外的终端无法验证 | 打开方式取自 OpenInTerminal 的实现，按已知命令编写 |
| 应用没有放在「应用程序」时登录项可能注册失败 | 设置里提示先移动应用 |
| 手工编写的 `.icon` 可能无法编译 | 改用全幅位图 |

## 18. 不包含的范围

- 全局快捷键
- 以标签页方式打开终端
- 自定义终端（任意应用加自定义参数）
- 侧边栏右键菜单
- 自定义默认文件名
- 上架 Mac App Store

## 19. 参考来源

- [Apple：Finder Sync（App Extension Programming Guide）](https://developer.apple.com/library/archive/documentation/General/Conceptual/ExtensibilityPG/Finder.html)
- [Apple：App icons（Human Interface Guidelines）](https://developer.apple.com/design/human-interface-guidelines/app-icons)
- [Apple：Toolbars（Human Interface Guidelines）](https://developer.apple.com/design/human-interface-guidelines/toolbars)
- [Apple：The menu bar（Human Interface Guidelines）](https://developer.apple.com/design/human-interface-guidelines/the-menu-bar)
- [Apple：Creating your app icon using Icon Composer](https://developer.apple.com/documentation/xcode/creating-your-app-icon-using-icon-composer)
- [Apple 支持：Change Login Items & Extensions settings on Mac](https://support.apple.com/guide/mac-help/change-login-items-extensions-settings-mtusr003/mac)
- [OpenInTerminal](https://github.com/Ji4n1ng/OpenInTerminal)：`SupportedApps.swift`、`Constants.swift`、`FinderSync.swift`
- [Beyond the good ol' LaunchAgents – Finder Sync Plugins](https://theevilbit.github.io/beyond/beyond_0026)
- [FiScript：HelperFunctions.swift](https://github.com/Mortennn/FiScript/blob/master/Common/HelperFunctions.swift)
