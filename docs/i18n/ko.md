<img align="right" src="../images/findera.png" width="104" alt="Findera">

# Findera

[简体中文](../../README.md) · [繁體中文](zh-Hant.md) · [English](en.md) · [日本語](ja.md) · **한국어** · [Deutsch](de.md) · [Français](fr.md) · [Español](es.md) · [Português (Brasil)](pt-BR.md) · [Italiano](it.md) · [Русский](ru.md)

Finder 도구 막대, 단축 메뉴 또는 Mac 메뉴 막대에서 파일을 만들고 경로를 복사하거나 터미널을 열 수 있습니다. Findera는 macOS 14 이상에서 실행되며 macOS의 언어 설정을 따릅니다.

## 처음 시작하기

1. `Findera.app`을 응용 프로그램 폴더로 옮긴 다음 실행하세요. 시작할 때 별도 윈도우 없이 메뉴 막대에 아이콘이 나타납니다.
2. 아이콘을 클릭하고 **설정 → 도구 막대 → 활성화**를 선택하세요. 활성화되지 않으면 **시스템 설정 열기**를 클릭하고 Findera의 Finder 확장 프로그램을 켜세요.
3. Finder 폴더의 빈 곳을 오른쪽 클릭하고 **새 파일**을 선택하세요. ⌘A로 이름 전체를 선택하고 `notes.md`를 입력한 다음 Return을 누르면 새 파일이 생성되고 선택됩니다.

<img src="../images/toolbar-ko.png" width="480" alt="Findera · 설정 → 도구 막대">

버튼이 없으면 Finder에서 **보기 → 도구 막대 사용자화…**를 선택하고 Findera를 도구 막대로 드래그하세요. 목록에도 없으면 Findera의 도구 막대 설정에서 **Finder 재실행**을 클릭하세요. 열려 있는 Finder 윈도우가 닫혔다가 다시 열립니다.

## 사용 방법

- **새 파일** — 기본 이름은 `Undefined.txt`이며, 같은 이름이 있으면 `Undefined 2.txt`처럼 번호가 붙습니다. 바로 입력하면 확장자가 유지됩니다. Return을 누르면 빈 파일을 만들고 Esc를 누르면 취소합니다. 기존 파일은 덮어쓰지 않습니다.
- **경로 복사** — 선택한 모든 항목의 전체 경로를 한 줄에 하나씩 복사합니다. 성공 알림은 표시되지 않습니다. ⌘V로 붙여넣으세요.
- **터미널 열기** — 기본 터미널을 사용합니다. 여러 앱을 활성화한 경우 **다른 터미널로 열기**로 이번에만 다른 앱을 사용할 수 있습니다.

선택한 항목이 없으면 현재 폴더를 사용합니다. 파일을 만들거나 터미널을 열 때 첫 번째 항목이 폴더라면 해당 폴더를, 파일이라면 그 파일이 있는 폴더를 사용합니다.

## 설정 및 권한

**일반**에서 로그인 시 실행과 메뉴 막대 아이콘 표시를 설정합니다. 아이콘을 숨긴 경우 Finder 도구 막대를 사용하거나 Findera를 다시 열어 설정에 접근할 수 있습니다. **단축 메뉴**에서 표시할 기능과 하위 메뉴를, **터미널**에서 표시할 앱과 기본 터미널을 선택합니다.

**지원하는 터미널**

Terminal · iTerm2 · Ghostty · Warp · Hyper · cmux · Kaku · WezTerm · Alacritty · kitty · Tabby

메뉴 막대에서 작업할 때만 Finder 제어 권한이 필요합니다. 거부한 경우 **시스템 설정 → 개인정보 보호 및 보안 → 자동화**에서 Findera가 Finder를 제어하도록 허용하세요. 긴 오류는 **세부사항 보기…**를 클릭하면 전체 내용을 읽거나 복사할 수 있습니다.

## 소스에서 빌드하기

Xcode에서 [Findera.xcodeproj](../../Findera.xcodeproj)를 열고 `Findera`와 `FinderaExtension`에 동일한 개발 팀과 App Group을 지정하세요. `Findera` 스킴과 `My Mac`을 선택하고 ⌘B를 누른 후 Products의 `Findera.app`을 응용 프로그램 폴더로 복사하세요.
