import QtQuick
import QtQuick.Shapes

// A chamfered brass key with a stroked glyph. Hover warms the rim and wakes
// the hexite underline; press sinks it.
Item {
    id: b
    property real u: 1
    property string glyph: ""       // SVG path on a 24-unit grid
    property string label: ""
    signal activated()

    width: 46 * u; height: 46 * u
    readonly property bool hot: area.containsMouse
    property real heat: hot ? 1 : 0
    Behavior on heat { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
    scale: area.pressed ? 0.94 : 1
    Behavior on scale { NumberAnimation { duration: 90 } }

    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        readonly property real k: 9 * b.u
        ShapePath {
            strokeColor: Qt.tint("#785a28", Qt.rgba(0.94, 0.90, 0.82, b.heat))
            strokeWidth: 1.2 * b.u
            fillColor: Qt.rgba(0.04, 0.08, 0.16, 0.55 + 0.25 * b.heat)
            joinStyle: ShapePath.MiterJoin
            startX: 9 * b.u; startY: 0
            PathLine { x: b.width; y: 0 }
            PathLine { x: b.width; y: b.height - 9 * b.u }
            PathLine { x: b.width - 9 * b.u; y: b.height }
            PathLine { x: 0; y: b.height }
            PathLine { x: 0; y: 9 * b.u }
            PathLine { x: 9 * b.u; y: 0 }
        }
    }
    Shape {
        id: icon
        width: 24; height: 24
        anchors.centerIn: parent
        scale: 0.85 * b.u
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeColor: Qt.tint("#c8aa6e", Qt.rgba(0.80, 0.98, 0.98, b.heat * 0.85))
            strokeWidth: 1.7; fillColor: "transparent"
            capStyle: ShapePath.RoundCap; joinStyle: ShapePath.RoundJoin
            PathSvg { path: b.glyph }
        }
    }
    Rectangle {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom; anchors.bottomMargin: -6 * b.u
        width: parent.width * 0.6 * b.heat; height: 1.5 * b.u
        color: "#0ac8b9"; opacity: b.heat
    }
    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.bottom; anchors.topMargin: 12 * b.u
        text: b.label
        color: "#a09b8c"; opacity: b.heat
        font.family: "Spectral"; font.pixelSize: 11 * b.u; font.letterSpacing: 2.5 * b.u
    }
    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: b.activated()
    }
}
