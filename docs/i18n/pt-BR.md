<img align="right" src="../images/findera.png" width="104" alt="Findera">

# Findera

[简体中文](../../README.md) · [繁體中文](zh-Hant.md) · [English](en.md) · [日本語](ja.md) · [한국어](ko.md) · [Deutsch](de.md) · [Français](fr.md) · [Español](es.md) · **Português (Brasil)** · [Italiano](it.md) · [Русский](ru.md)

Com o Findera, crie arquivos, copie caminhos ou abra um terminal pela barra de ferramentas do Finder, pelo menu de contexto ou pela barra de menus do Mac. O app requer macOS 14 ou posterior e segue as preferências de idioma do macOS.

## Primeiros passos

1. Mova o `Findera.app` para Aplicativos e abra o app. O ícone aparece na barra de menus sem abrir uma janela.
2. Clique no ícone e escolha **Ajustes → Barra do Finder → Ativar**. Se necessário, clique em **Abrir Ajustes do Sistema** e ative a extensão do Finder para o Findera.
3. Clique com o botão direito em uma área vazia de uma pasta no Finder e escolha **Novo arquivo**. Pressione ⌘A, digite `notes.md` e pressione Return. O Finder seleciona o arquivo criado.

<img src="../images/toolbar-pt-BR.png" width="780" alt="Findera · Ajustes → Barra do Finder">

Se o botão não aparecer, escolha **Visualizar → Personalizar Barra de Ferramentas…** no Finder e arraste o Findera para a barra. Se o app não estiver na lista, clique em **Reiniciar o Finder** nos ajustes do Findera. As janelas do Finder serão fechadas e reabertas.

## Como usar

- **Novo arquivo** sugere `Undefined.txt`, depois `Undefined 2.txt` e assim por diante. Digite para manter a extensão ou pressione ⌘A para substituir o nome completo. Return cria um arquivo vazio e Esc cancela a criação. Os arquivos existentes são preservados.
- **Copiar caminho** copia os caminhos completos como texto, um por linha. Não há aviso de sucesso. Use ⌘V para colar.
- **Abrir terminal** usa o terminal padrão. Se houver mais de um app ativado, escolha **Abrir com outro terminal** para usar outro app só desta vez.

Sem seleção, o Findera usa a pasta atual. Ao criar um arquivo ou abrir um terminal, o primeiro item selecionado determina a pasta de destino. Se for um arquivo, o Findera usa a pasta que o contém.

## Ajustes e permissões

Em **Geral**, ative a abertura ao iniciar a sessão ou oculte o ícone da barra de menus. Para voltar aos ajustes, use a barra de ferramentas do Finder ou abra o Findera novamente. Em **Menu de contexto**, escolha as ações e agrupe-as em um submenu. Em **Terminais**, escolha os apps visíveis e o terminal padrão.

**Terminais compatíveis**

Terminal · iTerm2 · Ghostty · Warp · Hyper · cmux · Kaku · WezTerm · Alacritty · kitty · Tabby

Somente as ações da barra de menus precisam de permissão para controlar o Finder. Caso tenha negado o acesso, autorize o Findera em **Ajustes do Sistema → Privacidade e Segurança → Automação**. Clique em **Ver detalhes…** para ler ou copiar uma mensagem de erro completa.

## Compilar a partir do código-fonte

Abra [Findera.xcodeproj](../../Findera.xcodeproj) no Xcode. Use a mesma equipe e o mesmo App Group para `Findera` e `FinderaExtension`. Selecione o esquema `Findera` e `My Mac`, pressione ⌘B e copie o `Findera.app` de Products para Aplicativos.
