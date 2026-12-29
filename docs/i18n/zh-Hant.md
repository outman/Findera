<img align="right" src="../images/findera.png" width="104" alt="Findera">

# Findera

[简体中文](../../README.md) · **繁體中文** · [English](en.md) · [日本語](ja.md) · [한국어](ko.md) · [Deutsch](de.md) · [Français](fr.md) · [Español](es.md) · [Português (Brasil)](pt-BR.md) · [Italiano](it.md) · [Русский](ru.md)

Findera 讓 Finder 的工具列、快顯選單和 Mac 選單列都能直接**新增檔案、拷貝路徑或打開終端機**。支援 macOS 14 以上版本，介面語言依照 macOS 的語言偏好設定。

## 初次使用

1. 將 `Findera.app` 移到「應用程式」檔案夾並打開。啟動時只會在選單列顯示圖像。
2. 點選圖像，選擇「設定 → 工具列」，按一下「啟用」。若未成功，請按「打開系統設定」，允許 Findera 的 Finder 延伸功能。
3. 在 Finder 的檔案夾空白處按右鍵，選擇「新增檔案」。按 ⌘A 全選，輸入 `notes.md`，按 Return 建立。Finder 會選取新檔案。

<img src="../images/toolbar-zh-Hant.png" width="480" alt="Findera · 設定 → 工具列">

若工具列沒有按鈕，請在 Finder 選擇「顯示方式 → 自訂工具列⋯」，將 Findera 拖移至工具列。若清單中也找不到，請在「設定 → 工具列」按「重新啟動 Finder」。已開啟的 Finder 視窗會關閉後再打開。

## 使用方式

| Finder 中的選取項目 | 新增檔案與打開終端機的位置 | 拷貝路徑 |
| --- | --- | --- |
| 未選取 | 目前的檔案夾 | 目前檔案夾的路徑 |
| 一個檔案 | 檔案所在的檔案夾 | 完整檔案路徑 |
| 一個檔案夾 | 選取的檔案夾內 | 該檔案夾的路徑 |
| 多個項目 | 依第一個項目決定 | 每行一個路徑 |

- **新增檔案**會建議 `Undefined.txt`，遇到同名檔案時依序建議 `Undefined 2.txt` 等名稱。直接輸入可保留副檔名，按 ⌘A 可一併更換。按 Return 建立空白檔案，按 Esc 取消。取消後不會留下檔案，也不會覆寫現有檔案。
- **拷貝路徑**會將純文字放入剪貼板，成功時不顯示提示。按 ⌘V 即可貼上。
- **打開終端機**會使用預設終端機。若選單中有多個選項，可按「用其他終端機打開」，只套用於這一次操作。

## 設定與權限

在「一般」可設定登入時自動啟動或隱藏選單列圖像。隱藏後可從 Finder 工具列或再次打開 Findera 進入設定。「快顯選單」可選擇功能或收進子選單。「終端機」可選擇要顯示的 App 和預設終端機。

**支援的終端機**

Terminal · iTerm2 · Ghostty · Warp · Hyper · cmux · Kaku · WezTerm · Alacritty · kitty · Tabby

只有從選單列操作時需要控制 Finder 的權限。若已拒絕，請在「系統設定 → 隱私權與安全性 → 自動化」允許 Findera 控制 Finder。工具列和快顯選單不需要此權限。錯誤訊息過長時，按「檢視詳細資訊⋯」即可閱讀或拷貝全文。

## 從原始碼建置

在 Xcode 打開 [Findera.xcodeproj](../../Findera.xcodeproj)，在「Signing & Capabilities」為 `Findera` 和 `FinderaExtension` 選擇相同的團隊與 App Group。選擇 `Findera` 方案與 `My Mac`，按 ⌘B 建置，再將 Products 中的 `Findera.app` 拷貝到「應用程式」。
