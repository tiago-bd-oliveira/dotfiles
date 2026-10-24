//@ pragma UseQApplication
//@ pragma IconTheme Adwaita
// UseQApplication: tray icons open their right-click menus as native Qt menus,
// which need a QApplication rather than the default QGuiApplication.
// IconTheme: QT_QPA_PLATFORMTHEME is qt5ct, which Qt6 can't load, so without
// this icons only resolve from hicolor and udiskie's tray icon is missing.

import Quickshell

// One bar per monitor. Launched by `qs` (reads ~/.config/quickshell/shell.qml).
ShellRoot {
    Variants {
        model: Quickshell.screens

        Bar {}
    }
}
