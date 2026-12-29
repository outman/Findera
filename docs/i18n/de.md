<img align="right" src="../images/findera.png" width="104" alt="Findera">

# Findera

[简体中文](../../README.md) · [繁體中文](zh-Hant.md) · [English](en.md) · [日本語](ja.md) · [한국어](ko.md) · **Deutsch** · [Français](fr.md) · [Español](es.md) · [Português (Brasil)](pt-BR.md) · [Italiano](it.md) · [Русский](ru.md)

Mit Findera kannst du Dateien anlegen, Pfade kopieren und ein Terminal öffnen. Die Befehle stehen in der Finder-Symbolleiste, im Kontextmenü und in der Mac-Menüleiste bereit. Findera benötigt macOS 14 oder neuer und übernimmt die Spracheinstellungen von macOS.

## Erste Schritte

1. Verschiebe `Findera.app` in den Ordner „Programme“ und öffne die App. Beim Start erscheint ein Symbol in der Menüleiste. Das Hauptfenster bleibt geschlossen.
2. Klicke auf das Symbol und wähle **Einstellungen → Symbolleiste → Aktivieren**. Falls das fehlschlägt, klicke auf **Systemeinstellungen öffnen** und aktiviere die Finder-Erweiterung von Findera.
3. Klicke im Finder mit der rechten Maustaste auf eine freie Stelle in einem Ordner und wähle **Neue Datei**. Drücke ⌘A, gib `notes.md` ein und drücke die Eingabetaste. Der Finder wählt die neue Datei aus.

<img src="../images/toolbar-de.png" width="635" alt="Findera · Einstellungen → Symbolleiste">

Fehlt das Symbol, wähle im Finder **Darstellung → Symbolleiste anpassen …** und ziehe Findera in die Symbolleiste. Fehlt es auch dort, klicke in den Einstellungen von Findera auf **Finder neu starten**. Die Finder-Fenster werden geschlossen und wieder geöffnet.

## Befehle

- **Neue Datei** schlägt `Undefined.txt` vor, bei Namenskonflikten `Undefined 2.txt` usw. Beim Tippen bleibt die Endung erhalten. Mit ⌘A ersetzt du den ganzen Namen. Die Eingabetaste erstellt eine leere Datei, Esc bricht ab. Vorhandene Dateien bleiben unangetastet.
- **Pfad kopieren** kopiert alle ausgewählten Pfade als Text, einen pro Zeile. Bei Erfolg erscheint kein Hinweis. Mit ⌘V fügst du sie ein.
- **Terminal öffnen** verwendet das Standardterminal. Über **Mit anderem Terminal öffnen** kannst du einmalig eine andere aktivierte App auswählen.

Ohne Auswahl gilt der aktuelle Ordner. Beim Anlegen einer Datei und beim Öffnen des Terminals zählt das erste ausgewählte Objekt. Bei einem Ordner wird dieser selbst verwendet, bei einer Datei der übergeordnete Ordner.

## Einstellungen und Zugriff

Unter **Allgemein** kannst du den Start bei der Anmeldung aktivieren und das Menüleistensymbol ausblenden. Die Einstellungen erreichst du auch über die Finder-Symbolleiste oder durch erneutes Öffnen von Findera. Unter **Kontextmenü** kannst du Befehle auswählen und gruppieren. Unter **Terminals** wählst du die sichtbaren Apps und das Standardterminal.

**Unterstützte Terminals**

Terminal · iTerm2 · Ghostty · Warp · Hyper · cmux · Kaku · WezTerm · Alacritty · kitty · Tabby

Nur Aktionen über die Menüleiste benötigen die Berechtigung, den Finder zu steuern. Erlaube dies bei Bedarf unter **Systemeinstellungen → Datenschutz & Sicherheit → Automation**. Lange Fehlermeldungen kannst du über **Details …** vollständig lesen und kopieren.

## Aus dem Quellcode erstellen

Öffne [Findera.xcodeproj](../../Findera.xcodeproj) in Xcode. Wähle für `Findera` und `FinderaExtension` dasselbe Team und dieselbe App Group. Wähle das Schema `Findera` und `My Mac`, drücke ⌘B und kopiere `Findera.app` aus Products in den Ordner „Programme“.
