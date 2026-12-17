pragma Singleton
import Quickshell
import QtQuick

Singleton {
    id: root

    // Backgrounds (Dragon Black)
    readonly property color bgDarker:  "#12120f" // dragonBlack1 (bar / deep background)
    readonly property color bg:        "#181616" // dragonBlack3 (main surface)
    readonly property color bgLight:   "#282727" // dragonBlack4 (cards / popups)
    readonly property color bgHighlight: "#393836" // dragonBlack5 (hover / active)
    readonly property color border:    "#625e5a" // dragonBlack6 (subtle borders)

    // Foregrounds (Dragon White / Ash)
    readonly property color fg:        "#c5c9c5" // dragonWhite (primary text)
    readonly property color fgMuted:   "#C8C093" // oldWhite (secondary text)
    readonly property color fgDim:     "#737c73" // dragonAsh (inactive / comments)

    // Selection & Accents (Dragon)
    readonly property color selection: "#393836" // dragonBlack5
    readonly property color blue:      "#8ba4b0" // dragonBlue2 (primary accent)
    readonly property color cyan:      "#8ea4a2" // dragonAqua
    readonly property color green:     "#87a987" // dragonGreen
    readonly property color yellow:    "#c4b28a" // dragonYellow
    readonly property color orange:    "#b6927b" // dragonOrange
    readonly property color red:       "#c4746e" // dragonRed
    readonly property color purple:    "#8992a7" // dragonViolet

    readonly property string fontFamily: "Roboto Condensed"
    readonly property int fontWeight: Font.Medium
    readonly property string iconFontFamily: "Material Symbols Rounded"
    readonly property int fontSize: 14
    readonly property int fontSizeSmall: 12
    readonly property int fontSizeTitle: 16

    readonly property int radius:      12
    readonly property int gapsOut:     20 // keep in sync with hyprland gaps_out
    readonly property int windowRadius: 10 // keep in sync with hyprland rounding

    readonly property int rowHeight:   36
    readonly property int rowRadius:   6
    readonly property int animFast:    160
    readonly property int animNormal:  220
    readonly property int animSlow:    300

    readonly property color shadow:    "#B0000000"
    readonly property int shadowSize:  16
    readonly property int shadowOffset: 3
}
