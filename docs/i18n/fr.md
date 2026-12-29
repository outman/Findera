<img align="right" src="../images/findera.png" width="104" alt="Findera">

# Findera

[简体中文](../../README.md) · [繁體中文](zh-Hant.md) · [English](en.md) · [日本語](ja.md) · [한국어](ko.md) · [Deutsch](de.md) · **Français** · [Español](es.md) · [Português (Brasil)](pt-BR.md) · [Italiano](it.md) · [Русский](ru.md)

Avec Findera, créez un fichier, copiez des chemins ou ouvrez un terminal depuis la barre d’outils du Finder, le menu contextuel ou la barre des menus du Mac. Findera nécessite macOS 14 ou une version ultérieure et reprend les préférences linguistiques de macOS.

## Premiers pas

1. Déplacez `Findera.app` dans Applications, puis ouvrez l’app. Une icône apparaît dans la barre des menus, sans ouvrir de fenêtre.
2. Cliquez sur l’icône et choisissez **Réglages → Barre d’outils → Activer**. En cas d’échec, cliquez sur **Ouvrir Réglages Système** et activez l’extension du Finder pour Findera.
3. Dans le Finder, faites un clic droit dans un espace vide d’un dossier et choisissez **Nouveau fichier**. Appuyez sur ⌘A, saisissez `notes.md`, puis appuyez sur Retour. Le Finder sélectionne le nouveau fichier.

<img src="../images/toolbar-fr.png" width="740" alt="Findera · Réglages → Barre d’outils">

Si le bouton manque, choisissez **Présentation → Personnaliser la barre d’outils…** dans le Finder et faites glisser Findera dans la barre. Si Findera ne figure pas dans la liste, cliquez sur **Relancer le Finder** dans les réglages de Findera. Les fenêtres du Finder se fermeront, puis se rouvriront.

## Utilisation

- **Nouveau fichier** propose `Undefined.txt`, puis `Undefined 2.txt` si le nom existe déjà. Saisissez un nom pour conserver l’extension ou appuyez sur ⌘A pour tout remplacer. Retour crée un fichier vide, Échap annule la création. Aucun fichier existant n’est écrasé.
- **Copier le chemin** copie les chemins complets en texte brut, un par ligne. Aucune confirmation ne s’affiche. Collez-les avec ⌘V.
- **Ouvrir le terminal** utilise le terminal par défaut. Si plusieurs apps sont activées, **Ouvrir avec un autre terminal** permet d’en choisir une pour cette fois seulement.

Sans sélection, Findera utilise le dossier courant. Pour créer un fichier ou ouvrir le terminal, le premier élément sélectionné détermine le dossier utilisé. S’il s’agit d’un fichier, Findera utilise son dossier parent.

## Réglages et accès

Dans **Général**, activez l’ouverture à la connexion ou masquez l’icône de la barre des menus. Pour retrouver les réglages, passez par la barre d’outils du Finder ou ouvrez à nouveau Findera. Dans **Menu contextuel**, sélectionnez les actions ou regroupez-les dans un sous-menu. Dans **Terminaux**, choisissez les apps visibles et le terminal par défaut.

**Terminaux pris en charge**

Terminal · iTerm2 · Ghostty · Warp · Hyper · cmux · Kaku · WezTerm · Alacritty · kitty · Tabby

Seules les actions depuis la barre des menus nécessitent l’autorisation de contrôler le Finder. En cas de refus, autorisez Findera dans **Réglages Système → Confidentialité et sécurité → Automatisation**. Cliquez sur **Détails…** pour lire ou copier un long message d’erreur en entier.

## Compiler à partir des sources

Ouvrez [Findera.xcodeproj](../../Findera.xcodeproj) dans Xcode. Utilisez la même équipe et le même App Group pour `Findera` et `FinderaExtension`. Sélectionnez le schéma `Findera` et `My Mac`, appuyez sur ⌘B, puis copiez `Findera.app` depuis Products dans Applications.
