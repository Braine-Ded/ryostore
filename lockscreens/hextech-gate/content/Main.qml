import QtQuick
import QtQuick.Window
import QtQuick.Shapes
import QtQuick.Effects
import QtQuick.Particles

// Hextech Gate - a brass-and-hexite qylock scene.
// A gyroscopic hexcore sits at the centre of an abyssal hex lattice. Typing
// charges the core segment by segment and sends a ripple through the lattice;
// a wrong key flares it ember and shakes the cage; the right one opens the
// claws and floods the field with light. Speaks the qylock `sddm` API.
Rectangle {
    id: root
    width: Screen.width
    height: Screen.height
    color: "#010a13"

    // ---- qylock / sddm plumbing --------------------------------------------------
    property int sessionIndex: (typeof sessionModel !== "undefined" && sessionModel.lastIndex >= 0) ? sessionModel.lastIndex : 0
    property bool sessionPicked: false
    property int userIndex: (typeof userModel !== "undefined" && userModel.lastIndex >= 0) ? userModel.lastIndex : 0
    ListView {
        id: userHelper
        model: typeof userModel !== "undefined" ? userModel : null
        currentIndex: root.userIndex
        opacity: 0; width: 1; height: 1; z: -100; interactive: false
        delegate: Item { property string uName: model.realName || model.name || ""; property string uLogin: model.name || "" }
    }
    ListView {
        id: sessionHelper
        model: typeof sessionModel !== "undefined" ? sessionModel : null
        currentIndex: root.sessionIndex
        opacity: 0; width: 1; height: 1; z: -100; interactive: false
        delegate: Item { property string sName: model.name || "" }
    }
    readonly property string userLogin: (userHelper.currentItem && userHelper.currentItem.uLogin) ? userHelper.currentItem.uLogin
        : (typeof userModel !== "undefined" && userModel.lastUser ? userModel.lastUser : "")
    readonly property string userName: (userHelper.currentItem && userHelper.currentItem.uName) ? userHelper.currentItem.uName : userLogin
    readonly property string sessionName: sessionHelper.currentItem ? sessionHelper.currentItem.sName : ""
    readonly property int sessionCount: typeof sessionModel !== "undefined" && sessionModel.count !== undefined ? sessionModel.count : 0

    // exposed for the dev harness
    property alias passwordField: pwd

    // ---- scale and palette -------------------------------------------------------
    readonly property real s: Math.max(0.6, Math.min(2.2, Math.min(width / 1920, height / 1080)))
    readonly property color gold: "#c8aa6e"
    readonly property color goldPale: "#f0e6d2"
    readonly property color goldDim: "#a09b8c"
    readonly property color goldDeep: "#785a28"
    readonly property color hex: "#0ac8b9"
    readonly property color hexHi: "#cdfafa"
    readonly property color ember: "#e84057"
    readonly property string display: cinzel.status === FontLoader.Ready ? cinzel.font.family : "serif"
    readonly property string body: spectral.status === FontLoader.Ready ? spectral.font.family : "serif"

    FontLoader { id: cinzel; source: "font/Cinzel.ttf" }
    FontLoader { id: spectral; source: "font/Spectral-Regular.ttf" }
    FontLoader { source: "font/Spectral-SemiBold.ttf" }

    // ---- live state --------------------------------------------------------------
    property date now: new Date()
    property real time: 0
    property real energy: 0
    property real spinA: 0
    property real spinB: 0
    property real spinC: 0
    property real spinVel: 0        // extra deg/s on the charge ring, from keystrokes
    property real ripple: 99
    property real kick: 0
    property real denyFx: 0
    property real grantFx: 0
    property real intro: 0
    property real shake: 0
    property bool verifying: false
    property bool denied: false
    property bool granted: false
    property int attempts: 0
    property bool capsOn: typeof keyboard !== "undefined" && keyboard.capsLock
    property int lastLen: 0
    // pointer, normalised and smoothed (parallax, lattice lamp)
    property real ptrX: 0.5
    property real ptrY: 0.5
    property real ptrTX: 0.5
    property real ptrTY: 0.5
    property bool pointerSeen: false

    function stage(a, b) { return Math.max(0, Math.min(1, (intro - a) / (b - a))); }
    function debugPointer(x, y) { ptrTX = x; ptrTY = y; pointerSeen = true; }

    Timer { interval: 1000; running: true; repeat: true; triggeredOnStart: true; onTriggered: root.now = new Date() }

    // one clock for everything that moves
    FrameAnimation {
        running: true
        onTriggered: {
            var dt = Math.min(0.05, frameTime);
            root.time += dt;
            var floor = root.verifying ? 0.85 : (pwd.length > 0 ? 0.22 + Math.min(0.3, pwd.length * 0.03) : 0);
            root.energy = Math.max(floor, root.energy - dt * 0.45);
            if (root.energy < floor) root.energy = Math.min(floor, root.energy + dt * 1.5);
            root.spinVel *= Math.exp(-dt * 2.2);
            var boost = root.verifying ? 160 : 0;
            root.spinA += dt * (2.2 + 6 * root.energy + 40 * root.grantFx);
            root.spinB -= dt * (3.5 + 10 * root.energy + 60 * root.grantFx);
            root.spinC += dt * (7 + 18 * root.energy + root.spinVel + boost + 200 * root.grantFx);
            root.ripple += dt;
            var k = Math.min(1, dt * 4);
            root.ptrX += (root.ptrTX - root.ptrX) * k;
            root.ptrY += (root.ptrTY - root.ptrY) * k;
        }
    }

    NumberAnimation { id: introAnim; target: root; property: "intro"; from: 0; to: 1; duration: 2600; easing.type: Easing.OutCubic }
    NumberAnimation { id: kickAnim; target: root; property: "kick"; from: 1; to: 0; duration: 420; easing.type: Easing.OutCubic }
    SequentialAnimation {
        id: denyAnim
        PropertyAction { target: root; property: "denyFx"; value: 1 }
        NumberAnimation { target: root; property: "denyFx"; to: 0; duration: 1400; easing.type: Easing.InQuad }
    }
    SequentialAnimation {
        id: shakeAnim
        NumberAnimation { target: root; property: "shake"; to: -1; duration: 45 }
        NumberAnimation { target: root; property: "shake"; to: 0.85; duration: 70 }
        NumberAnimation { target: root; property: "shake"; to: -0.6; duration: 70 }
        NumberAnimation { target: root; property: "shake"; to: 0.35; duration: 70 }
        NumberAnimation { target: root; property: "shake"; to: -0.15; duration: 70 }
        NumberAnimation { target: root; property: "shake"; to: 0; duration: 90; easing.type: Easing.OutQuad }
    }
    NumberAnimation { id: grantAnim; target: root; property: "grantFx"; from: 0; to: 1; duration: 1100; easing.type: Easing.OutCubic }

    // ---- the field ----------------------------------------------------------------
    ShaderEffect {
        id: field
        anchors.fill: parent
        property vector2d res: Qt.vector2d(width, height)
        property vector2d core: Qt.vector2d(coreRig.x + coreRig.width / 2, coreRig.y + coreRig.height / 2)
        property vector2d pointer: root.pointerSeen ? Qt.vector2d(root.ptrX * width, root.ptrY * height) : Qt.vector2d(-9999, -9999)
        property real time: root.time
        property real energy: root.energy
        property real ripple: root.ripple
        property real deny: root.denyFx
        property real grant: root.grantFx
        property real intro: root.intro
        property real scale: root.s
        fragmentShader: "shaders/hexfield.frag.qsb"
    }

    // ---- hexite dust rising through the dark ---------------------------------------
    ParticleSystem { id: dust; anchors.fill: parent }
    ImageParticle {
        system: dust; groups: ["mote"]
        source: "spark.png"
        color: "#58e6d8"; colorVariation: 0.15; alpha: 0.55; alphaVariation: 0.3
        entryEffect: ImageParticle.Fade
    }
    ImageParticle {
        system: dust; groups: ["ash"]
        source: "spark.png"
        color: "#d8b878"; colorVariation: 0.1; alpha: 0.35; alphaVariation: 0.2
        entryEffect: ImageParticle.Fade
    }
    Emitter {
        system: dust; group: "mote"
        anchors.bottom: parent.bottom; width: parent.width; height: parent.height * 0.25
        emitRate: (10 + 30 * root.energy) * root.stage(0.3, 1)
        lifeSpan: 9000; lifeSpanVariation: 3000
        size: 7 * root.s; sizeVariation: 5 * root.s; endSize: 1 * root.s
        velocity: PointDirection { y: -38 * root.s; yVariation: 18 * root.s; xVariation: 10 * root.s }
    }
    Emitter {
        system: dust; group: "ash"
        anchors.fill: parent
        emitRate: 6 * root.stage(0.3, 1)
        lifeSpan: 7000; lifeSpanVariation: 2000
        size: 4 * root.s; sizeVariation: 2 * root.s; endSize: 1 * root.s
        velocity: PointDirection { y: -12 * root.s; yVariation: 6 * root.s; xVariation: 8 * root.s }
    }
    Turbulence { system: dust; anchors.fill: parent; strength: 18 * root.s }
    // the core breathes the motes in while it charges
    Attractor {
        system: dust; groups: ["mote"]
        pointX: coreRig.x + coreRig.width / 2; pointY: coreRig.y + coreRig.height / 2
        anchors.fill: parent
        strength: 900000 * root.s * root.energy
        affectedParameter: Attractor.Acceleration
        proportionalToDistance: Attractor.InverseQuadratic
    }

    // ---- corners ------------------------------------------------------------------
    Repeater {
        model: 4
        DecoCorner {
            required property int index
            u: root.s
            flipX: index % 2 === 1
            flipY: index >= 2
            draw: root.stage(0.15, 0.7)
            energy: root.energy
            readonly property real m: 34 * root.s
            x: (flipX ? root.width - width - m : m) + (root.ptrX - 0.5) * 10 * root.s
            y: (flipY ? root.height - height - m : m) + (root.ptrY - 0.5) * 10 * root.s
        }
    }

    // ---- horizon rails: the gate's lintel, a pulse runs out along it per key -----------
    Repeater {
        model: 2
        Item {
            id: rail
            required property int index
            readonly property real dir: index === 0 ? -1 : 1
            readonly property real inner: coreRig.width * 0.535
            readonly property real len: Math.max(0, root.width / 2 - inner - 120 * root.s)
            readonly property real cyl: coreRig.y + coreRig.height / 2
            readonly property real cxl: coreRig.x + coreRig.width / 2
            opacity: root.stage(0.3, 0.85) * (1 - root.grantFx * 0.6)
            x: dir < 0 ? cxl - inner - len : cxl + inner
            y: cyl
            width: len * root.stage(0.3, 0.85); height: 1
            // gold line, fading outward
            Rectangle {
                width: rail.len; height: 1 * root.s
                x: rail.dir < 0 ? -rail.len * (1 - root.stage(0.3, 0.85)) + rail.len * (1 - root.stage(0.3, 0.85)) : 0
                anchors.verticalCenter: parent.verticalCenter
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0; color: rail.dir < 0 ? "transparent" : Qt.rgba(0.78, 0.67, 0.43, 0.75) }
                    GradientStop { position: 1; color: rail.dir < 0 ? Qt.rgba(0.78, 0.67, 0.43, 0.75) : "transparent" }
                }
            }
            // graduations
            Repeater {
                model: Math.floor(rail.len / (36 * root.s))
                Rectangle {
                    required property int index
                    readonly property real t: index / Math.max(1, Math.floor(rail.len / (36 * root.s)))
                    width: 1 * root.s; height: (index % 4 === 0 ? 9 : 4) * root.s
                    x: rail.dir < 0 ? rail.len - index * 36 * root.s : index * 36 * root.s
                    y: -height / 2
                    color: root.gold; opacity: 0.6 * (1 - t)
                }
            }
            // inner diamond
            Rectangle {
                width: 7 * root.s; height: width; rotation: 45; antialiasing: true
                x: rail.dir < 0 ? rail.len - width / 2 : -width / 2
                y: -height / 2
                color: Qt.tint("#0b2d3a", Qt.rgba(0.80, 0.98, 0.98, root.energy * 0.7))
                border.color: root.goldPale; border.width: 1 * root.s
            }
            // keystroke pulse
            Rectangle {
                readonly property real travel: Math.min(1, root.ripple * 1.4)
                width: 90 * root.s; height: 2 * root.s
                y: -height / 2
                x: rail.dir < 0 ? rail.len - travel * rail.len - width : travel * rail.len
                opacity: Math.max(0, 1 - travel) * 0.95
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0; color: rail.dir < 0 ? root.hexHi : "transparent" }
                    GradientStop { position: 1; color: rail.dir < 0 ? "transparent" : root.hexHi }
                }
            }
        }
    }

    // ---- clock --------------------------------------------------------------------
    Item {
        id: clockRig
        width: parent.width
        height: clockText.implicitHeight + dateRow.height + 14 * root.s
        y: 58 * root.s - (1 - root.stage(0.35, 0.9)) * 24 * root.s
        opacity: root.stage(0.35, 0.9) * (1 - root.grantFx)
        transform: Translate { x: (root.ptrX - 0.5) * -8 * root.s; y: (root.ptrY - 0.5) * -6 * root.s }

        GoldText {
            id: clockText
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatTime(root.now, "hh:mm")
            font.family: root.display
            font.pixelSize: 124 * root.s
            font.weight: Font.Medium
            font.letterSpacing: 6 * root.s
            glow: 0.28 + 0.2 * root.energy
            sheen: (root.time % 9.0) * 0.8 - 0.6
        }
        Item {
            id: dateRow
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: clockText.bottom; anchors.topMargin: 2 * root.s
            width: dateText.implicitWidth + 2 * 150 * root.s; height: dateText.implicitHeight
            Text {
                id: dateText
                anchors.centerIn: parent
                text: Qt.formatDate(root.now, "dddd  ·  d MMMM").toUpperCase()
                color: root.goldDim
                font.family: root.body; font.pixelSize: 15 * root.s; font.letterSpacing: 5 * root.s
            }
            // deco rules with diamonds either side of the date
            Repeater {
                model: 2
                Item {
                    required property int index
                    readonly property real dir: index === 0 ? -1 : 1
                    width: 120 * root.s; height: 10 * root.s
                    anchors.verticalCenter: parent.verticalCenter
                    x: index === 0 ? 0 : parent.width - width
                    Rectangle {
                        width: parent.width - 16 * root.s; height: 1 * root.s
                        anchors.verticalCenter: parent.verticalCenter
                        x: parent.dir < 0 ? 0 : 16 * root.s
                        gradient: Gradient {
                            orientation: Gradient.Horizontal
                            GradientStop { position: 0; color: parent.parent.dir < 0 ? "transparent" : root.gold }
                            GradientStop { position: 1; color: parent.parent.dir < 0 ? root.gold : "transparent" }
                        }
                    }
                    Rectangle {
                        width: 6 * root.s; height: width; rotation: 45; antialiasing: true
                        anchors.verticalCenter: parent.verticalCenter
                        x: parent.dir < 0 ? parent.width - 9 * root.s : 3 * root.s
                        color: "transparent"; border.color: root.gold; border.width: 1 * root.s
                    }
                }
            }
        }
    }

    // ---- the core -----------------------------------------------------------------
    Item {
        id: coreRig
        width: Math.min(root.height * 0.5, root.width * 0.42)
        height: width
        x: (root.width - width) / 2 + (root.ptrX - 0.5) * -16 * root.s + root.shake * 18 * root.s
        y: root.height * 0.515 - height / 2 + (root.ptrY - 0.5) * -12 * root.s

        HexCore {
            id: hexcore
            anchors.fill: parent
            time: root.time
            energy: root.energy
            spinA: root.spinA
            spinB: root.spinB
            spinC: root.spinC
            charge: pwd.length
            verifying: root.verifying
            deny: root.denyFx
            grant: root.grantFx
            intro: root.intro
            kick: root.kick
        }
    }

    // ---- the gate: user, password, status -------------------------------------------
    Item {
        id: gate
        width: 440 * root.s
        height: col.height
        anchors.horizontalCenter: parent.horizontalCenter
        y: coreRig.y + coreRig.height + 6 * root.s + (1 - root.stage(0.55, 1)) * 18 * root.s
        opacity: root.stage(0.55, 1) * (1 - root.grantFx)

        Column {
            id: col
            width: parent.width
            spacing: 12 * root.s

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: root.userName.toUpperCase()
                color: root.goldPale
                font.family: root.display; font.pixelSize: 17 * root.s; font.weight: Font.DemiBold
                font.letterSpacing: 6 * root.s
            }

            Item {
                id: fieldBox
                width: parent.width; height: 50 * root.s
                transform: Translate { x: root.shake * 12 * root.s }

                readonly property bool active: pwd.activeFocus || pwd.length > 0
                property real heat: active ? 1 : 0
                Behavior on heat { NumberAnimation { duration: 260; easing.type: Easing.OutCubic } }

                // outer glow line when charged
                Shape {
                    id: glowLine
                    anchors.fill: parent
                    anchors.margins: -3 * root.s
                    preferredRendererType: Shape.CurveRenderer
                    opacity: 0.25 * fieldBox.heat + 0.35 * root.kick
                    readonly property real w: width
                    readonly property real h: height
                    readonly property real k: 13 * root.s
                    ShapePath {
                        strokeColor: root.denyFx > 0.05 ? root.ember : root.hex
                        strokeWidth: 3 * root.s; fillColor: "transparent"; joinStyle: ShapePath.MiterJoin
                        startX: glowLine.k; startY: 0
                        PathLine { x: glowLine.w - glowLine.k; y: 0 }
                        PathLine { x: glowLine.w; y: glowLine.h / 2 }
                        PathLine { x: glowLine.w - glowLine.k; y: glowLine.h }
                        PathLine { x: glowLine.k; y: glowLine.h }
                        PathLine { x: 0; y: glowLine.h / 2 }
                        PathLine { x: glowLine.k; y: 0 }
                    }
                }
                // the plate: a long hexagon, gold hairline
                Shape {
                    id: plate
                    anchors.fill: parent
                    preferredRendererType: Shape.CurveRenderer
                    readonly property real w: width
                    readonly property real h: height
                    readonly property real k: 12 * root.s
                    ShapePath {
                        strokeColor: root.denyFx > 0.05 ? Qt.tint(root.gold, Qt.rgba(0.91, 0.25, 0.34, root.denyFx))
                                                        : Qt.tint(root.goldDeep, Qt.rgba(0.78, 0.67, 0.43, 0.5 + 0.5 * fieldBox.heat))
                        strokeWidth: 1.5 * root.s; joinStyle: ShapePath.MiterJoin
                        fillGradient: LinearGradient {
                            x1: 0; y1: 0; x2: 0; y2: plate.h
                            GradientStop { position: 0; color: Qt.rgba(0.02, 0.06, 0.11, 0.88) }
                            GradientStop { position: 1; color: Qt.rgba(0.01, 0.04, 0.08, 0.92) }
                        }
                        startX: plate.k; startY: 0
                        PathLine { x: plate.w - plate.k; y: 0 }
                        PathLine { x: plate.w; y: plate.h / 2 }
                        PathLine { x: plate.w - plate.k; y: plate.h }
                        PathLine { x: plate.k; y: plate.h }
                        PathLine { x: 0; y: plate.h / 2 }
                        PathLine { x: plate.k; y: 0 }
                    }
                    // inner hairline
                    ShapePath {
                        strokeColor: Qt.rgba(0.78, 0.67, 0.43, 0.18); strokeWidth: 1 * root.s; fillColor: "transparent"; joinStyle: ShapePath.MiterJoin
                        startX: plate.k + 3 * root.s; startY: 4 * root.s
                        PathLine { x: plate.w - plate.k - 3 * root.s; y: 4 * root.s }
                        PathLine { x: plate.w - 6 * root.s; y: plate.h / 2 }
                        PathLine { x: plate.w - plate.k - 3 * root.s; y: plate.h - 4 * root.s }
                        PathLine { x: plate.k + 3 * root.s; y: plate.h - 4 * root.s }
                        PathLine { x: 6 * root.s; y: plate.h / 2 }
                        PathLine { x: plate.k + 3 * root.s; y: 4 * root.s }
                    }
                }

                // placeholder
                Text {
                    anchors.centerIn: parent
                    anchors.horizontalCenterOffset: -18 * root.s
                    visible: pwd.length === 0
                    opacity: root.verifying ? 0 : (0.55 + 0.25 * Math.sin(root.time * 1.8)) * (pwd.activeFocus ? 1 : 0.7)
                    text: "ENTER PASSWORD"
                    color: root.goldDim
                    font.family: root.body; font.pixelSize: 13 * root.s; font.letterSpacing: 4 * root.s
                }

                // a hexite pip per character, popping in as it is typed
                Row {
                    id: pips
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.horizontalCenterOffset: -18 * root.s
                    spacing: 9 * root.s
                    readonly property int shown: Math.min(pwd.length, 22)
                    Repeater {
                        model: pips.shown
                        Item {
                            required property int index
                            width: 9 * root.s; height: 9 * root.s
                            Rectangle {
                                id: pip
                                anchors.centerIn: parent
                                width: parent.width; height: width; rotation: 45; antialiasing: true
                                color: root.denyFx > 0.05 ? root.ember : root.hex
                                border.color: root.hexHi; border.width: 1 * root.s
                                scale: 0
                                Component.onCompleted: popIn.start()
                                NumberAnimation on scale { id: popIn; running: false; from: 1.9; to: 1; duration: 260; easing.type: Easing.OutBack }
                            }
                            // the chase while verifying
                            opacity: root.verifying ? 0.35 + 0.65 * Math.max(0, Math.sin(root.time * 9 - index * 0.55)) : 1
                        }
                    }
                }

                // the one blue button: unlock
                Item {
                    id: goBtn
                    width: 34 * root.s; height: 34 * root.s
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.right: parent.right; anchors.rightMargin: 14 * root.s
                    readonly property bool ready: pwd.length > 0 && !root.verifying
                    property real heat: goArea.containsMouse ? 1 : 0
                    Behavior on heat { NumberAnimation { duration: 160 } }
                    opacity: ready ? 1 : 0.35
                    Behavior on opacity { NumberAnimation { duration: 200 } }
                    Rectangle {
                        anchors.centerIn: parent
                        width: parent.width * 0.72; height: width; rotation: 45; antialiasing: true
                        color: Qt.tint("#0b3c4a", Qt.rgba(0.04, 0.78, 0.73, 0.35 * goBtn.heat + (goBtn.ready ? 0.25 : 0)))
                        border.color: goBtn.ready ? root.hexHi : root.goldDeep
                        border.width: 1.2 * root.s
                    }
                    Shape {
                        anchors.centerIn: parent
                        width: 24; height: 24
                        scale: 0.62 * root.s
                        preferredRendererType: Shape.CurveRenderer
                        ShapePath {
                            strokeColor: goBtn.ready ? root.hexHi : root.goldDim
                            strokeWidth: 2.2; fillColor: "transparent"
                            capStyle: ShapePath.RoundCap; joinStyle: ShapePath.RoundJoin
                            PathSvg { path: "M5 12h13 M13 6l6 6-6 6" }
                        }
                    }
                    MouseArea {
                        id: goArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.doLogin()
                    }
                }

                // the real input: hidden, owns the keys and the password
                TextInput {
                    id: pwd
                    anchors.fill: parent
                    opacity: 0
                    focus: true
                    echoMode: TextInput.Password
                    passwordCharacter: "•"
                    readOnly: root.verifying || root.granted
                    maximumLength: 256
                    onAccepted: root.doLogin()
                    Keys.onEscapePressed: text = ""
                    onTextChanged: {
                        if (length > root.lastLen) {
                            root.energy = Math.min(1, root.energy + 0.28);
                            root.spinVel = Math.min(140, root.spinVel + 55);
                            root.ripple = 0;
                            kickAnim.restart();
                            hexcore.burst(10);
                        } else if (length < root.lastLen) {
                            root.spinVel = Math.max(-80, root.spinVel - 40);
                        }
                        root.lastLen = length;
                        if (length > 0 && root.denied) root.denied = false;
                    }
                }
            }

            // status line
            Item {
                width: parent.width; height: 18 * root.s
                Text {
                    id: status
                    anchors.centerIn: parent
                    readonly property string dots: ".".repeat(Math.floor(root.time * 3) % 4)
                    text: root.verifying ? "ATTUNING" + dots
                        : root.denied ? "INCORRECT PASSWORD" + (root.attempts > 1 ? "  ·  ATTEMPT " + root.attempts : "")
                        : root.capsOn ? "CAPS LOCK IS ON"
                        : ""
                    color: root.denied ? root.ember : root.verifying ? root.hex : root.gold
                    font.family: root.body; font.pixelSize: 12 * root.s; font.letterSpacing: 3.5 * root.s
                    opacity: text.length ? 1 : 0
                    Behavior on opacity { NumberAnimation { duration: 180 } }
                }
            }
        }
    }

    // ---- footer: session (left), power (right) ---------------------------------------
    Item {
        id: footer
        anchors.left: parent.left; anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.leftMargin: 76 * root.s; anchors.rightMargin: 76 * root.s; anchors.bottomMargin: 66 * root.s
        height: 46 * root.s
        opacity: root.stage(0.65, 1) * (1 - root.grantFx)

        Item {
            id: sessionChip
            visible: root.sessionName.length > 0
            anchors.left: parent.left; anchors.verticalCenter: parent.verticalCenter
            width: sessionCol.width; height: parent.height
            Column {
                id: sessionCol
                anchors.verticalCenter: parent.verticalCenter
                spacing: 4 * root.s
                Text { text: "SESSION"; color: root.goldDeep; font.family: root.body; font.pixelSize: 10 * root.s; font.letterSpacing: 3 * root.s }
                Text {
                    text: root.sessionName.toUpperCase() + (root.sessionCount > 1 ? "  ▸" : "")
                    color: sessionArea.containsMouse && root.sessionCount > 1 ? root.goldPale : root.gold
                    font.family: root.display; font.pixelSize: 14 * root.s; font.letterSpacing: 3 * root.s
                }
            }
            MouseArea {
                id: sessionArea
                anchors.fill: parent
                hoverEnabled: true
                enabled: root.sessionCount > 1
                cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                onClicked: { root.sessionPicked = true; root.sessionIndex = (root.sessionIndex + 1) % root.sessionCount; pwd.forceActiveFocus(); }
            }
        }

        Row {
            anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter
            spacing: 14 * root.s
            Repeater {
                model: [
                    { key: "suspend", label: "SLEEP", glyph: "M19.5 14.2A8 8 0 0 1 9.8 4.5a8 8 0 1 0 9.7 9.7z" },
                    { key: "reboot", label: "RESTART", glyph: "M19.5 12a7.5 7.5 0 1 1-2.2-5.3 M19.5 4.5v4h-4" },
                    { key: "powerOff", label: "SHUT DOWN", glyph: "M12 3.5v8 M7.2 6.6a7.3 7.3 0 1 0 9.6 0" }
                ]
                PowerButton {
                    required property var modelData
                    u: root.s
                    glyph: modelData.glyph
                    label: root.armed === modelData.key ? "AGAIN TO CONFIRM" : modelData.label
                    onActivated: root.power(modelData.key)
                }
            }
        }
    }

    // power actions arm on the first press and fire on the second, so a stray
    // click on a lock screen never turns the machine off
    property string armed: ""
    Timer { id: disarm; interval: 3000; onTriggered: root.armed = "" }
    function power(key) {
        if (typeof sddm === "undefined") return;
        if (key !== "suspend" && root.armed !== key) { root.armed = key; disarm.restart(); return; }
        root.armed = "";
        if (key === "suspend") sddm.suspend();
        else if (key === "reboot") sddm.reboot();
        else if (key === "powerOff") sddm.powerOff();
        pwd.forceActiveFocus();
    }

    // ---- pointer: parallax, lattice lamp, click to focus -------------------------------
    MouseArea {
        anchors.fill: parent
        z: -1
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton
        onPositionChanged: (m) => { root.ptrTX = m.x / width; root.ptrTY = m.y / height; root.pointerSeen = true; }
        onClicked: pwd.forceActiveFocus()
    }

    // ---- unlock flash ----------------------------------------------------------------
    Rectangle {
        anchors.fill: parent
        color: "#e8fffd"
        opacity: root.grantFx > 0 ? 0.55 * Math.sin(Math.PI * Math.min(1, root.grantFx * 1.4)) * (1 - root.grantFx * 0.5) : 0
    }

    // ---- auth ------------------------------------------------------------------------
    function doLogin() {
        if (root.verifying || root.granted || pwd.length === 0) return;
        root.verifying = true;
        root.denied = false;
        if (typeof sddm !== "undefined") sddm.login(root.userLogin, pwd.text, root.sessionIndex);
    }

    Connections {
        target: typeof sddm !== "undefined" ? sddm : null
        ignoreUnknownSignals: true
        function onLoginFailed() {
            root.verifying = false;
            root.attempts++;
            root.denied = true;
            root.energy = 0.2;
            root.spinVel = -220;
            denyAnim.restart();
            shakeAnim.restart();
            hexcore.burst(26);
            pwd.text = "";
            pwd.forceActiveFocus();
        }
        function onLoginSucceeded() {
            root.verifying = false;
            root.granted = true;
            hexcore.burst(60);
            grantAnim.restart();
        }
    }

    // the shim enumerates sessions asynchronously; adopt its pick once it lands
    // unless the user already chose one on the chip
    Connections {
        target: typeof sessionModel !== "undefined" ? sessionModel : null
        ignoreUnknownSignals: true
        function sync() {
            if (root.sessionPicked || typeof sessionModel === "undefined") return;
            var n = sessionModel.count, i = sessionModel.lastIndex;
            if (n > 0 && i >= 0 && i < n) root.sessionIndex = i;
        }
        function onCountChanged() { sync(); }
        function onLastIndexChanged() { sync(); }
    }

    // the lock's Loader does not hand focus over in time; take it once settled
    Timer { interval: 300; running: true; onTriggered: pwd.forceActiveFocus() }

    Component.onCompleted: {
        pwd.forceActiveFocus();
        if (typeof keyboard !== "undefined") keyboard.numLock = true;
        introAnim.start();
    }
}
