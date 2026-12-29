<img align="right" src="../images/findera.png" width="104" alt="Findera">

# Findera

[简体中文](../../README.md) · [繁體中文](zh-Hant.md) · [English](en.md) · [日本語](ja.md) · [한국어](ko.md) · [Deutsch](de.md) · [Français](fr.md) · **Español** · [Português (Brasil)](pt-BR.md) · [Italiano](it.md) · [Русский](ru.md)

Findera permite crear archivos, copiar rutas y abrir un terminal desde la barra de herramientas del Finder, el menú contextual o la barra de menús del Mac. Requiere macOS 14 o posterior y utiliza las preferencias de idioma de macOS.

## Primeros pasos

1. Mueve `Findera.app` a Aplicaciones y ábrela. Aparecerá un icono en la barra de menús sin que se abra ninguna ventana.
2. Haz clic en el icono y elige **Ajustes → Barra del Finder → Activar**. Si falla, pulsa **Abrir Ajustes del Sistema** y activa la extensión del Finder de Findera.
3. Haz clic con el botón derecho en un espacio vacío de una carpeta del Finder y elige **Nuevo archivo**. Pulsa ⌘A, escribe `notes.md` y pulsa Retorno. El Finder seleccionará el archivo nuevo.

<img src="../images/toolbar-es.png" width="735" alt="Findera · Ajustes → Barra del Finder">

Si falta el botón, elige **Visualización → Personalizar barra de herramientas…** en el Finder y arrastra Findera a la barra. Si tampoco aparece en la lista, pulsa **Reiniciar el Finder** en los ajustes de Findera. Las ventanas del Finder se cerrarán y se volverán a abrir.

## Uso

- **Nuevo archivo** sugiere `Undefined.txt`, después `Undefined 2.txt` y así sucesivamente. Escribe para conservar la extensión o pulsa ⌘A para reemplazar el nombre completo. Retorno crea un archivo vacío y Esc cancela la operación. No se sobrescriben archivos.
- **Copiar ruta** copia las rutas completas como texto, una por línea. No aparece ningún aviso de éxito. Pégalas con ⌘V.
- **Abrir terminal** utiliza el terminal por omisión. Si hay varias apps activadas, **Abrir con otro terminal** permite elegir otra solo para esta ocasión.

Si no hay nada seleccionado, se utiliza la carpeta actual. Al crear un archivo o abrir un terminal, Findera toma el primer ítem seleccionado. Si es una carpeta, la utiliza directamente. Si es un archivo, utiliza la carpeta que lo contiene.

## Ajustes y permisos

En **General** puedes activar la apertura al iniciar sesión u ocultar el icono de la barra de menús. Para volver a los ajustes, utiliza la barra de herramientas del Finder o abre Findera de nuevo. En **Menú contextual** puedes elegir las acciones y agruparlas en un submenú. En **Terminales** puedes elegir las apps visibles y el terminal por omisión.

**Terminales compatibles**

Terminal · iTerm2 · Ghostty · Warp · Hyper · cmux · Kaku · WezTerm · Alacritty · kitty · Tabby

Solo las acciones desde la barra de menús necesitan permiso para controlar el Finder. Si lo denegaste, autoriza a Findera en **Ajustes del Sistema → Privacidad y seguridad → Automatización**. Pulsa **Ver detalles…** para leer o copiar un mensaje de error completo.

## Compilar desde el código fuente

Abre [Findera.xcodeproj](../../Findera.xcodeproj) en Xcode. Elige el mismo equipo y App Group para `Findera` y `FinderaExtension`. Selecciona el esquema `Findera` y `My Mac`, pulsa ⌘B y copia `Findera.app` de Products a Aplicaciones.
