<img align="right" src="../images/findera.png" width="104" alt="Findera">

# Findera

[简体中文](../../README.md) · [繁體中文](zh-Hant.md) · [English](en.md) · [日本語](ja.md) · [한국어](ko.md) · [Deutsch](de.md) · [Français](fr.md) · [Español](es.md) · [Português (Brasil)](pt-BR.md) · **Italiano** · [Русский](ru.md)

Con Findera puoi creare file, copiare percorsi o aprire un terminale dalla barra strumenti del Finder, dal menu contestuale o dalla barra dei menu del Mac. Richiede macOS 14 o versioni successive e segue le preferenze linguistiche di macOS.

## Primi passi

1. Sposta `Findera.app` in Applicazioni e aprila. All’avvio compare un’icona nella barra dei menu, senza aprire finestre.
2. Fai clic sull’icona e scegli **Impostazioni → Barra strumenti → Attiva**. Se necessario, fai clic su **Apri Impostazioni di Sistema** e abilita l’estensione del Finder per Findera.
3. Nel Finder, fai clic con il pulsante destro su uno spazio vuoto di una cartella e scegli **Nuovo file**. Premi ⌘A, digita `notes.md` e premi Invio. Il Finder seleziona il nuovo file.

<img src="../images/toolbar-it.png" width="775" alt="Findera · Impostazioni → Barra strumenti">

Se manca il pulsante, scegli **Vista → Personalizza la barra strumenti…** nel Finder e trascina Findera sulla barra. Se non compare nell’elenco, fai clic su **Riapri il Finder** nelle impostazioni di Findera. Le finestre del Finder verranno chiuse e riaperte.

## Come usare Findera

- **Nuovo file** propone `Undefined.txt`, poi `Undefined 2.txt` e così via. Scrivi per mantenere l’estensione o premi ⌘A per sostituire il nome completo. Invio crea un file vuoto ed Esc annulla la creazione. I file esistenti non vengono sovrascritti.
- **Copia percorso** copia i percorsi completi come testo, uno per riga. Non compare una notifica di conferma. Incolla con ⌘V.
- **Apri terminale** usa il terminale predefinito. Se hai attivato più app, scegli **Apri con un altro terminale** per usarne un’altra solo questa volta.

Senza una selezione, Findera usa la cartella corrente. Per creare un file o aprire il terminale conta il primo elemento selezionato. Se è una cartella, Findera usa quella cartella. Se è un file, usa la cartella che lo contiene.

## Impostazioni e permessi

In **Generali** puoi attivare l’apertura al login o nascondere l’icona nella barra dei menu. Puoi tornare alle impostazioni dalla barra strumenti del Finder o riaprendo Findera. In **Menu contestuale** puoi scegliere le azioni e raggrupparle in un sottomenu. In **Terminali** scegli le app visibili e il terminale predefinito.

**Terminali supportati**

Terminal · iTerm2 · Ghostty · Warp · Hyper · cmux · Kaku · WezTerm · Alacritty · kitty · Tabby

Solo le azioni dalla barra dei menu richiedono il permesso di controllare il Finder. Se hai negato l’accesso, autorizza Findera in **Impostazioni di Sistema → Privacy e sicurezza → Automazione**. Fai clic su **Dettagli…** per leggere o copiare un messaggio di errore completo.

## Compilazione dai sorgenti

Apri [Findera.xcodeproj](../../Findera.xcodeproj) in Xcode. Usa lo stesso team e lo stesso App Group per `Findera` e `FinderaExtension`. Scegli lo schema `Findera` e `My Mac`, premi ⌘B e copia `Findera.app` da Products in Applicazioni.
