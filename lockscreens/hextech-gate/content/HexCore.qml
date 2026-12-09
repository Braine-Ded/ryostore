import QtQuick
import QtQuick.Shapes
import QtQuick.Effects
import QtQuick.Particles

// The hexcore: a brass gyroscope of counter-rotating rings caging a faceted
// hexite crystal. Every value it animates by is pushed in from Main.qml, so
// this file only draws. All geometry is authored on a 520-unit square.
Item {
    id: core

    property real time: 0
    property real energy: 0         // typing heat, 0..1
    property real spinA: 0          // degrees, slow outer drift
    property real spinB: 0          // degrees, counter drift
    property real spinC: 0          // degrees, charge ring (typing-driven)
    property int charge: 0          // characters typed
    property bool verifying: false
    property real deny: 0           // 0..1 rejection
    property real grant: 0          // 0..1 unlock
    property real intro: 1          // 0..1 power-on
    property real kick: 0           // 0..1 per-keystroke impulse

    readonly property real u: width / 520
    readonly property real cx: width / 2
    readonly property real cy: height / 2

    readonly property color gold: "#c8aa6e"
    readonly property color goldPale: "#f0e6d2"
    readonly property color goldDeep: "#785a28"
    readonly property color brass: "#463714"
    readonly property color hex: "#0ac8b9"
    readonly property color hexHi: "#cdfafa"
    readonly property color hexDeep: "#005a82"
    readonly property color ember: "#e84057"

    function stage(a, b) { return Math.max(0, Math.min(1, (intro - a) / (b - a))); }
    function burst(n) { sparks.burst(n); }

    // ---- halo ------------------------------------------------------------------
    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        opacity: (0.35 + 0.45 * core.energy + 0.6 * core.grant) * core.stage(0.1, 0.6)
        ShapePath {
            strokeColor: "transparent"
            fillGradient: RadialGradient {
                centerX: core.cx; centerY: core.cy; focalX: core.cx; focalY: core.cy
                centerRadius: 230 * core.u; focalRadius: 0
                GradientStop { position: 0.0; color: Qt.rgba(0.04, 0.78, 0.72, 0.55) }
                GradientStop { position: 0.35; color: Qt.rgba(0.02, 0.45, 0.55, 0.18) }
                GradientStop { position: 1.0; color: "transparent" }
            }
            PathAngleArc { centerX: core.cx; centerY: core.cy; radiusX: 230 * core.u; radiusY: 230 * core.u; startAngle: 0; sweepAngle: 360 }
        }
    }

    // ---- ring O: the graduated bezel ----------------------------------------------
    Item {
        anchors.fill: parent
        rotation: core.spinA
        opacity: core.stage(0.25, 0.75)
        scale: 0.92 + 0.08 * core.stage(0.25, 0.85)

        Shape {
            anchors.fill: parent
            preferredRendererType: Shape.CurveRenderer
            ShapePath {
                strokeColor: Qt.rgba(0.78, 0.67, 0.43, 0.75); strokeWidth: 1.2 * core.u; fillColor: "transparent"
                PathAngleArc { centerX: core.cx; centerY: core.cy; radiusX: 252 * core.u; radiusY: 252 * core.u; startAngle: 0; sweepAngle: 360 }
            }
            ShapePath {
                strokeColor: Qt.rgba(0.78, 0.67, 0.43, 0.35); strokeWidth: 1 * core.u; fillColor: "transparent"
                PathAngleArc { centerX: core.cx; centerY: core.cy; radiusX: 241 * core.u; radiusY: 241 * core.u; startAngle: 0; sweepAngle: 360 }
            }
        }
        Repeater {
            model: 120
            Item {
                required property int index
                width: core.width; height: core.height
                rotation: index * 3
                readonly property bool major: index % 10 === 0
                Rectangle {
                    x: core.cx - width / 2
                    y: core.cy - 252 * core.u
                    width: (parent.major ? 2 : 1) * core.u
                    height: (parent.major ? 11 : 5) * core.u
                    color: parent.major ? core.goldPale : core.gold
                    opacity: parent.major ? 0.9 : 0.45
                    antialiasing: true
                }
            }
        }
        // cardinal diamonds
        Repeater {
            model: 4
            Item {
                required property int index
                width: core.width; height: core.height
                rotation: index * 90 + 45
                Rectangle {
                    x: core.cx - width / 2; y: core.cy - 252 * core.u - width / 2
                    width: 9 * core.u; height: width; rotation: 45; antialiasing: true
                    color: core.brass; border.color: core.goldPale; border.width: 1.2 * core.u
                }
            }
        }
    }

    // ---- ring D: the deco band with three plaques ---------------------------------
    Item {
        anchors.fill: parent
        rotation: core.spinB
        opacity: core.stage(0.3, 0.8)

        Shape {
            anchors.fill: parent
            preferredRendererType: Shape.CurveRenderer
            ShapePath {
                strokeColor: core.goldDeep; strokeWidth: 1 * core.u; fillColor: "transparent"
                PathAngleArc { centerX: core.cx; centerY: core.cy; radiusX: 222 * core.u; radiusY: 222 * core.u; startAngle: 0; sweepAngle: 360 }
            }
            ShapePath {
                strokeColor: Qt.rgba(0.78, 0.67, 0.43, 0.55); strokeWidth: 1 * core.u; fillColor: "transparent"
                strokeStyle: ShapePath.DashLine; dashPattern: [1, 5]
                PathAngleArc { centerX: core.cx; centerY: core.cy; radiusX: 229 * core.u; radiusY: 229 * core.u; startAngle: 0; sweepAngle: 360 }
            }
        }
        Repeater {
            model: 3
            Item {
                id: plaqueArm
                required property int index
                width: core.width; height: core.height
                rotation: index * 120
                Shape {
                    preferredRendererType: Shape.CurveRenderer
                    x: core.cx - 46 * core.u; y: core.cy - 236 * core.u
                    width: 92 * core.u; height: 16 * core.u
                    ShapePath {
                        strokeColor: core.goldPale; strokeWidth: 1 * core.u
                        fillGradient: LinearGradient {
                            x1: 0; y1: 0; x2: 0; y2: 16 * core.u
                            GradientStop { position: 0; color: "#a88a52" }
                            GradientStop { position: 0.5; color: core.goldDeep }
                            GradientStop { position: 1; color: "#2a1f0b" }
                        }
                        startX: 8 * core.u; startY: 0
                        PathLine { x: 84 * core.u; y: 0 }
                        PathLine { x: 92 * core.u; y: 8 * core.u }
                        PathLine { x: 84 * core.u; y: 16 * core.u }
                        PathLine { x: 8 * core.u; y: 16 * core.u }
                        PathLine { x: 0; y: 8 * core.u }
                        PathLine { x: 8 * core.u; y: 0 }
                    }
                }
                // the plaque's gem picks up the core's charge
                Rectangle {
                    x: core.cx - width / 2; y: core.cy - 228 * core.u - width / 2
                    width: 7 * core.u; height: width; rotation: 45; antialiasing: true
                    color: Qt.tint(core.hexDeep, Qt.rgba(0.80, 0.98, 0.98, core.energy * 0.8))
                    border.color: core.hexHi; border.width: 0.8 * core.u
                }
                // filigree ticks either side of the plaque
                Repeater {
                    model: 6
                    Rectangle {
                        required property int index
                        readonly property real side: index < 3 ? -1 : 1
                        readonly property int k: index % 3
                        x: core.cx + side * (52 + k * 6) * core.u - width / 2
                        y: core.cy - 228 * core.u - height / 2
                        width: 1 * core.u; height: (7 - k * 2) * core.u
                        color: core.gold; opacity: 0.7 - k * 0.18; antialiasing: true
                    }
                }
            }
        }
    }

    // ---- ring S: twelve charge segments, one per typed character --------------------
    Item {
        anchors.fill: parent
        rotation: core.spinC
        opacity: core.stage(0.35, 0.85)

        Repeater {
            model: 12
            Item {
                id: seg
                required property int index
                width: core.width; height: core.height
                rotation: index * 30
                // the chase while verifying, the charge otherwise
                readonly property int chase: Math.floor(core.time * 18) % 12
                readonly property bool lit: core.verifying ? ((index - chase + 12) % 12) < 4 : index < core.charge
                readonly property bool newest: !core.verifying && index === core.charge - 1
                property real glow: lit ? 1 : 0
                Behavior on glow { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
                readonly property color tone: core.deny > 0.01
                    ? Qt.tint(core.hex, Qt.rgba(0.91, 0.25, 0.34, core.deny))
                    : core.hex

                Shape {
                    anchors.fill: parent
                    preferredRendererType: Shape.CurveRenderer
                    // soft bloom under a lit segment
                    ShapePath {
                        strokeColor: Qt.rgba(seg.tone.r, seg.tone.g, seg.tone.b, 0.22 * seg.glow)
                        strokeWidth: 22 * core.u; fillColor: "transparent"; capStyle: ShapePath.FlatCap
                        PathAngleArc { centerX: core.cx; centerY: core.cy; radiusX: 196 * core.u; radiusY: 196 * core.u; startAngle: -102; sweepAngle: 24 }
                    }
                    // the brass housing
                    ShapePath {
                        strokeColor: Qt.tint(core.brass, Qt.rgba(seg.tone.r, seg.tone.g, seg.tone.b, seg.glow))
                        strokeWidth: 10 * core.u; fillColor: "transparent"; capStyle: ShapePath.FlatCap
                        PathAngleArc { centerX: core.cx; centerY: core.cy; radiusX: 196 * core.u; radiusY: 196 * core.u; startAngle: -102; sweepAngle: 24 }
                    }
                    // hot filament
                    ShapePath {
                        strokeColor: Qt.rgba(0.80, 0.98, 0.98, seg.glow * (seg.newest ? 0.55 + 0.45 * core.kick : 0.55))
                        strokeWidth: 2 * core.u; fillColor: "transparent"; capStyle: ShapePath.FlatCap
                        PathAngleArc { centerX: core.cx; centerY: core.cy; radiusX: 196 * core.u; radiusY: 196 * core.u; startAngle: -101; sweepAngle: 22 }
                    }
                    // gold rims
                    ShapePath {
                        strokeColor: Qt.rgba(0.78, 0.67, 0.43, 0.65); strokeWidth: 0.9 * core.u; fillColor: "transparent"
                        PathAngleArc { centerX: core.cx; centerY: core.cy; radiusX: 202 * core.u; radiusY: 202 * core.u; startAngle: -102; sweepAngle: 24 }
                    }
                    ShapePath {
                        strokeColor: Qt.rgba(0.78, 0.67, 0.43, 0.45); strokeWidth: 0.9 * core.u; fillColor: "transparent"
                        PathAngleArc { centerX: core.cx; centerY: core.cy; radiusX: 190 * core.u; radiusY: 190 * core.u; startAngle: -102; sweepAngle: 24 }
                    }
                }
            }
        }
    }

    // ---- the cage: a brass collar and six claws hung from it ------------------------
    Item {
        anchors.fill: parent
        rotation: -core.spinB * 0.6
        opacity: core.stage(0.45, 0.9)

        Shape {
            anchors.fill: parent
            preferredRendererType: Shape.CurveRenderer
            // collar band
            ShapePath {
                strokeColor: core.brass; strokeWidth: 7 * core.u; fillColor: "transparent"
                PathAngleArc { centerX: core.cx; centerY: core.cy; radiusX: 176 * core.u; radiusY: 176 * core.u; startAngle: 0; sweepAngle: 360 }
            }
            ShapePath {
                strokeColor: Qt.rgba(0.78, 0.67, 0.43, 0.85); strokeWidth: 1 * core.u; fillColor: "transparent"
                PathAngleArc { centerX: core.cx; centerY: core.cy; radiusX: 180 * core.u; radiusY: 180 * core.u; startAngle: 0; sweepAngle: 360 }
            }
            ShapePath {
                strokeColor: Qt.rgba(0.78, 0.67, 0.43, 0.5); strokeWidth: 1 * core.u; fillColor: "transparent"
                PathAngleArc { centerX: core.cx; centerY: core.cy; radiusX: 172 * core.u; radiusY: 172 * core.u; startAngle: 0; sweepAngle: 360 }
            }
        }
        Repeater {
            model: 6
            Item {
                id: claw
                required property int index
                readonly property bool big: index % 2 === 0
                readonly property real r0: 178 * core.u
                readonly property real r1: (big ? 104 : 136) * core.u
                readonly property real w: (big ? 30 : 16) * core.u
                width: core.width; height: core.height
                rotation: index * 60
                // claws flex open on each keystroke and on unlock
                transform: Translate { y: -(core.kick * 4 + core.grant * 26) * core.u * (claw.big ? 1 : 0.6) }
                Shape {
                    anchors.fill: parent
                    preferredRendererType: Shape.CurveRenderer
                    ShapePath {
                        strokeColor: core.goldPale; strokeWidth: 1 * core.u; joinStyle: ShapePath.MiterJoin
                        fillGradient: LinearGradient {
                            x1: 0; y1: core.cy - claw.r0; x2: 0; y2: core.cy - claw.r1
                            GradientStop { position: 0; color: "#b8975c" }
                            GradientStop { position: 0.55; color: core.goldDeep }
                            GradientStop { position: 1; color: "#1e1606" }
                        }
                        startX: core.cx - claw.w / 2; startY: core.cy - claw.r0
                        PathLine { x: core.cx + claw.w / 2; y: core.cy - claw.r0 }
                        PathLine { x: core.cx + claw.w * 0.32; y: core.cy - (claw.r0 + claw.r1) / 2 }
                        PathLine { x: core.cx + 2 * core.u; y: core.cy - claw.r1 }
                        PathLine { x: core.cx - 2 * core.u; y: core.cy - claw.r1 }
                        PathLine { x: core.cx - claw.w * 0.32; y: core.cy - (claw.r0 + claw.r1) / 2 }
                        PathLine { x: core.cx - claw.w / 2; y: core.cy - claw.r0 }
                    }
                    ShapePath {
                        strokeColor: Qt.rgba(0.94, 0.90, 0.82, 0.55); strokeWidth: 0.8 * core.u; fillColor: "transparent"
                        startX: core.cx; startY: core.cy - claw.r0 + 4 * core.u
                        PathLine { x: core.cx; y: core.cy - claw.r1 - 6 * core.u }
                    }
                }
                // rivet where the claw meets the collar
                Rectangle {
                    x: core.cx - width / 2; y: core.cy - 176 * core.u - height / 2
                    width: (claw.big ? 9 : 6) * core.u; height: width; radius: width / 2
                    color: core.goldDeep; border.color: core.goldPale; border.width: 1 * core.u
                }
            }
        }
    }

    // ---- ring R: the rune track, in the gap the claws leave -------------------------
    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        rotation: -core.spinA * 3
        opacity: (0.2 + 0.8 * core.energy) * core.stage(0.4, 0.9)
        ShapePath {
            strokeColor: core.hex; strokeWidth: 1.6 * core.u; fillColor: "transparent"
            strokeStyle: ShapePath.DashLine; dashPattern: [1, 3, 6, 3]
            PathAngleArc { centerX: core.cx; centerY: core.cy; radiusX: 150 * core.u; radiusY: 150 * core.u; startAngle: 0; sweepAngle: 360 }
        }
    }

    // ---- sparks thrown off the crystal ---------------------------------------------
    ParticleSystem { id: psys; running: core.visible }
    ImageParticle {
        system: psys; groups: ["spark"]
        source: "spark.png"
        color: core.deny > 0.3 ? core.ember : core.hexHi
        colorVariation: 0.08; alpha: 0.9
        entryEffect: ImageParticle.Scale
    }
    Emitter {
        id: sparks
        system: psys; group: "spark"
        x: core.cx; y: core.cy; width: 1; height: 1
        emitRate: 0; lifeSpan: 750; lifeSpanVariation: 300
        size: 9 * core.u; sizeVariation: 5 * core.u; endSize: 1 * core.u
        velocity: AngleDirection { angleVariation: 360; magnitude: 230 * core.u; magnitudeVariation: 120 * core.u }
        acceleration: AngleDirection { angleVariation: 360; magnitude: 30 * core.u }
    }
    Friction { system: psys; groups: ["spark"]; factor: 2.4 }

    // ---- the crystal: a hexagonal bipyramid, turning ------------------------------------
    Item {
        id: crystalRig
        width: 220 * core.u; height: width
        x: core.cx - width / 2
        y: core.cy - height / 2 + Math.sin(core.time * 1.3) * 4 * core.u
        opacity: core.stage(0.5, 0.95)
        scale: (0.6 + 0.4 * core.stage(0.5, 1.0)) * (1 + 0.02 * Math.sin(core.time * 2.1) + 0.04 * core.energy + 0.07 * core.kick + 0.22 * core.grant)

        Item {
            id: stone
            anchors.fill: parent
            readonly property real ox: width / 2
            readonly property real oy: height / 2
            readonly property real tipH: 96 * core.u     // apex height
            readonly property real bodyH: 30 * core.u    // half height of the prism band
            readonly property real wid: 46 * core.u      // prism radius
            // yaw in degrees: a slow turn, quickened by the charge, kicked by keys
            readonly property real yaw: core.spinC * 0.35
            readonly property real lightAz: -35          // light from the upper left
            function vx(k) { return ox + wid * Math.sin((yaw + 60 * k) * Math.PI / 180); }
            function facing(k) { return Math.cos((yaw + 60 * k + 30) * Math.PI / 180); }
            function lit(k) {
                var n = Math.sin((yaw + 60 * k + 30) * Math.PI / 180);   // face normal, screen x
                var f = facing(k);
                return Math.max(0, 0.30 + 0.55 * (f * 0.75 - n * 0.6));
            }
            function shade(l, part) {
                // part: 0 crown, 1 band, 2 pavilion; the crown takes the most light
                var b = Math.min(1, l * [1.25, 0.95, 0.6][part] + core.energy * 0.12 + core.kick * 0.15);
                var d = Qt.color("#012a3a"), m = Qt.color("#0ac8b9"), h = Qt.color("#e8fffd");
                var t = b < 0.55 ? b / 0.55 : (b - 0.55) / 0.45;
                var a = b < 0.55 ? d : m, z = b < 0.55 ? m : h;
                return Qt.rgba(a.r + (z.r - a.r) * t, a.g + (z.g - a.g) * t, a.b + (z.b - a.b) * t, 0.96);
            }

            layer.enabled: true
            layer.smooth: true
            layer.effect: MultiEffect {
                shadowEnabled: true
                shadowColor: core.deny > 0.05 ? core.ember : core.hex
                shadowBlur: 1.0
                blurMax: 40
                shadowOpacity: 0.55 + 0.35 * core.energy + 0.4 * core.grant
                shadowScale: 1.06
                shadowHorizontalOffset: 0; shadowVerticalOffset: 0
                colorization: core.deny * 0.75
                colorizationColor: core.ember
                brightness: 0.4 * core.grant
            }

            Repeater {
                model: 6
                Shape {
                    id: face
                    required property int index
                    anchors.fill: parent
                    preferredRendererType: Shape.CurveRenderer
                    visible: stone.facing(index) > 0
                    readonly property real xa: stone.vx(index)
                    readonly property real xb: stone.vx(index + 1)
                    readonly property real l: stone.lit(index)
                    readonly property color edge: Qt.rgba(0.85, 1, 1, 0.25 + 0.4 * stone.facing(index))
                    // crown
                    ShapePath {
                        strokeColor: face.edge; strokeWidth: 0.8 * core.u; joinStyle: ShapePath.MiterJoin
                        fillColor: stone.shade(face.l, 0)
                        startX: face.xa; startY: stone.oy - stone.bodyH
                        PathLine { x: face.xb; y: stone.oy - stone.bodyH }
                        PathLine { x: stone.ox; y: stone.oy - stone.tipH }
                        PathLine { x: face.xa; y: stone.oy - stone.bodyH }
                    }
                    // band
                    ShapePath {
                        strokeColor: face.edge; strokeWidth: 0.8 * core.u; joinStyle: ShapePath.MiterJoin
                        fillColor: stone.shade(face.l, 1)
                        startX: face.xa; startY: stone.oy - stone.bodyH
                        PathLine { x: face.xb; y: stone.oy - stone.bodyH }
                        PathLine { x: face.xb; y: stone.oy + stone.bodyH }
                        PathLine { x: face.xa; y: stone.oy + stone.bodyH }
                        PathLine { x: face.xa; y: stone.oy - stone.bodyH }
                    }
                    // pavilion
                    ShapePath {
                        strokeColor: face.edge; strokeWidth: 0.8 * core.u; joinStyle: ShapePath.MiterJoin
                        fillColor: stone.shade(face.l, 2)
                        startX: face.xa; startY: stone.oy + stone.bodyH
                        PathLine { x: face.xb; y: stone.oy + stone.bodyH }
                        PathLine { x: stone.ox; y: stone.oy + stone.tipH }
                        PathLine { x: face.xa; y: stone.oy + stone.bodyH }
                    }
                }
            }
            // the heart: light pooled inside the band, brightest where it faces us
            Rectangle {
                x: stone.ox - width / 2; y: stone.oy - height / 2
                width: 30 * core.u; height: (40 + 24 * core.energy + 50 * core.grant) * core.u; radius: width / 2
                opacity: 0.18 + 0.32 * core.energy + 0.4 * core.grant
                gradient: Gradient {
                    GradientStop { position: 0; color: "transparent" }
                    GradientStop { position: 0.5; color: "#f2fffe" }
                    GradientStop { position: 1; color: "transparent" }
                }
            }
        }
    }

    // ---- unlock shockwave ----------------------------------------------------------
    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        visible: core.grant > 0.01
        opacity: 1 - core.grant
        ShapePath {
            strokeColor: core.hexHi; strokeWidth: (8 - 6 * core.grant) * core.u; fillColor: "transparent"
            PathAngleArc {
                centerX: core.cx; centerY: core.cy
                radiusX: (80 + 900 * core.grant) * core.u; radiusY: radiusX
                startAngle: 0; sweepAngle: 360
            }
        }
    }
}
