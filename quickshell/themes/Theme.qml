pragma Singleton
import Quickshell
import QtQuick

Singleton {
    id: root

    // Backgrounds (Sumi Ink)
    readonly property color bgDarker:  "#16161D" // sumiInk0 (bar / deep background)
    readonly property color bg:        "#1F1F28" // sumiInk3 (main surface)
    readonly property color bgLight:   "#2A2A37" // sumiInk4 (cards / popups)
    readonly property color bgHighlight: "#363646" // sumiInk5 (hover / active)
    readonly property color border:    "#54546D" // sumiInk6 (subtle borders)

    // Foregrounds (Fuji)
    readonly property color fg:        "#DCD7BA" // fujiWhite (primary text)
    readonly property color fgMuted:   "#C8C093" // oldWhite (secondary text)
    readonly property color fgDim:     "#727169" // fujiGray (inactive / comments)

    // Selection & Accents (Wave / Crystal / Carp)
    readonly property color selection: "#2D4F67" // waveBlue2
    readonly property color blue:      "#7E9CD8" // crystalBlue (primary accent)
    readonly property color cyan:      "#7AA89F" // waveAqua2
    readonly property color green:     "#98BB6C" // springGreen
    readonly property color yellow:    "#E6C384" // carpYellow
    readonly property color orange:    "#FFA066" // surimiOrange
    readonly property color red:       "#E46876" // waveRed
    readonly property color purple:    "#957FB8" // oniViolet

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
