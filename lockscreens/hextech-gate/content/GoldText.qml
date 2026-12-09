import QtQuick
import QtQuick.Effects

// Text cast in brass: glyphs rendered once into a texture, then shaded with a
// pale-to-deep gold ramp and a passing sheen (shaders/goldtext.frag), over a
// soft warm bloom.
Item {
    id: g
    property alias text: glyphs.text
    property alias font: glyphs.font
    property real glow: 0.35
    property real sheen: -1
    property color hi: "#f6eedb"
    property color midTone: "#c8aa6e"
    property color lo: "#7a5c2a"

    implicitWidth: glyphs.implicitWidth
    implicitHeight: glyphs.implicitHeight

    Text {
        id: glyphs
        color: "white"
        renderType: Text.QtRendering
    }
    ShaderEffectSource {
        id: glyphTex
        sourceItem: glyphs
        hideSource: true
        anchors.fill: glyphs
        visible: false
    }
    MultiEffect {
        anchors.fill: glyphs
        source: glyphTex
        blurEnabled: true; blur: 1.0; blurMax: 48
        colorization: 1.0; colorizationColor: "#c8aa6e"
        opacity: g.glow
    }
    ShaderEffect {
        anchors.fill: glyphs
        property var source: glyphTex
        property color hi: g.hi
        property color mid: g.midTone
        property color lo: g.lo
        property real sheen: g.sheen
        fragmentShader: "shaders/goldtext.frag.qsb"
    }
}
