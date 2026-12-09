import QtQuick
import QtQuick.Shapes

// An art-deco corner bracket, drawn for the top-left; mirror it with
// flipX / flipY. `draw` (0..1) traces the strokes in during the intro.
Item {
    id: c
    property real u: 1
    property bool flipX: false
    property bool flipY: false
    property real draw: 1
    property real energy: 0

    width: 220 * u; height: 220 * u
    transform: Scale {
        origin.x: c.width / 2; origin.y: c.height / 2
        xScale: c.flipX ? -1 : 1; yScale: c.flipY ? -1 : 1
    }

    readonly property color gold: "#c8aa6e"

    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        // outer bracket, chamfered
        ShapePath {
            strokeColor: c.gold; strokeWidth: 1.5 * c.u; fillColor: "transparent"; joinStyle: ShapePath.MiterJoin
            startX: 0; startY: 150 * c.u * c.draw
            PathLine { x: 0; y: 28 * c.u }
            PathLine { x: 28 * c.u; y: 0 }
            PathLine { x: 150 * c.u * c.draw + 28 * c.u * (1 - c.draw); y: 0 }
        }
        // inner echo
        ShapePath {
            strokeColor: Qt.rgba(0.78, 0.67, 0.43, 0.45); strokeWidth: 1 * c.u; fillColor: "transparent"; joinStyle: ShapePath.MiterJoin
            startX: 12 * c.u; startY: (34 + 64 * c.draw) * c.u
            PathLine { x: 12 * c.u; y: 34 * c.u }
            PathLine { x: 34 * c.u; y: 12 * c.u }
            PathLine { x: (34 + 64 * c.draw) * c.u; y: 12 * c.u }
        }
        // stepped deco tail on the horizontal arm
        ShapePath {
            strokeColor: Qt.rgba(0.78, 0.67, 0.43, 0.7 * c.draw); strokeWidth: 1 * c.u; fillColor: "transparent"
            startX: 160 * c.u; startY: 0
            PathLine { x: 190 * c.u; y: 0 }
            PathMove { x: 198 * c.u; y: 0 }
            PathLine { x: 206 * c.u; y: 0 }
            PathMove { x: 212 * c.u; y: 0 }
            PathLine { x: 215 * c.u; y: 0 }
        }
        // and on the vertical arm
        ShapePath {
            strokeColor: Qt.rgba(0.78, 0.67, 0.43, 0.7 * c.draw); strokeWidth: 1 * c.u; fillColor: "transparent"
            startX: 0; startY: 160 * c.u
            PathLine { x: 0; y: 190 * c.u }
            PathMove { x: 0; y: 198 * c.u }
            PathLine { x: 0; y: 206 * c.u }
            PathMove { x: 0; y: 212 * c.u }
            PathLine { x: 0; y: 215 * c.u }
        }
    }
    // the corner gem
    Rectangle {
        x: 22 * c.u - width / 2; y: 22 * c.u - height / 2
        width: 8 * c.u; height: width; rotation: 45; antialiasing: true
        opacity: c.draw
        color: Qt.tint("#005a82", Qt.rgba(0.80, 0.98, 0.98, 0.25 + 0.6 * c.energy))
        border.color: "#cdfafa"; border.width: 1 * c.u
    }
}
