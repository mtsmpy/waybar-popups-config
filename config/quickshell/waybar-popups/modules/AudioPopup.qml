import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Pipewire
import QtQuick
import QtQuick.Layouts
import "../config"

PanelWindow {
    id: root

    property bool open: false
    property bool render: false
    property bool shown: false
    property bool pointerInside: false
    property bool hoveredOnce: false
    property string targetOutput: ""
    property real clickX: 1200
    property real clickY: 30

    readonly property real popupWidth: 356
    readonly property real popupHeight: content.implicitHeight + Appearance.spacing.large * 2
    readonly property real popupX: Math.max(8, Math.min(screen.width - popupWidth - 8, clickX - popupWidth / 2))
    readonly property real popupY: Math.max(8, Math.min(screen.height - popupHeight - 8, clickY + 12))
    readonly property var sink: Pipewire.defaultAudioSink
    readonly property var sinks: Pipewire.nodes.values.filter(node => node.isSink && !node.isStream)

    screen: Quickshell.screens.find(s => s.name === root.targetOutput) ?? Quickshell.screens[0]
    anchors { top: true; right: true }
    margins.top: popupY
    margins.right: Math.max(8, screen.width - popupX - popupWidth)
    implicitWidth: popupWidth
    implicitHeight: popupHeight
    exclusiveZone: -1
    color: "transparent"
    visible: render

    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "waybar-volume-popup"
    WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None

    function toggleAt(x: int, y: int, output: string): void {
        targetOutput = output;
        if (open) {
            open = false;
            shown = false;
            closeTimer.restart();
            return;
        }
        clickX = x;
        clickY = y;
        hoveredOnce = false;
        pointerInside = false;
        render = true;
        open = true;
        showTimer.restart();
    }

    Timer {
        id: showTimer
        interval: 16
        onTriggered: root.shown = true
    }

    Timer {
        id: closeTimer
        interval: Appearance.anim.durationNormal
        onTriggered: root.render = false
    }

    Timer {
        id: hoverCloseTimer
        interval: 180
        onTriggered: {
            if (root.open && root.hoveredOnce && !root.pointerInside && !volumeSlider.dragging) {
                root.open = false;
                root.shown = false;
                closeTimer.restart();
            }
        }
    }

    Item {
        anchors.fill: parent
        focus: root.open
        HoverHandler {
            onHoveredChanged: {
                root.pointerInside = hovered;
                if (hovered) {
                    root.hoveredOnce = true;
                    hoverCloseTimer.stop();
                } else if (root.hoveredOnce) {
                    hoverCloseTimer.restart();
                }
            }
        }
        Keys.onEscapePressed: {
            root.open = false;
            root.shown = false;
            closeTimer.restart();
        }

        Rectangle {
            id: card
            anchors.fill: parent
            radius: Appearance.radius.large
            // Translucent black with Hyprland blur behind the card.
            color: "#78090a0d"
            border.width: 1
            border.color: "#30ffffff"
            opacity: root.shown ? 1 : 0
            scale: root.shown ? 1 : 0.94

            Behavior on opacity {
                NumberAnimation { duration: Appearance.anim.durationNormal; easing.type: Easing.OutCubic }
            }
            Behavior on scale {
                NumberAnimation { duration: Appearance.anim.durationNormal; easing.type: Easing.OutCubic }
            }

            ColumnLayout {
                id: content
                anchors.fill: parent
                anchors.margins: Appearance.spacing.large
                spacing: Appearance.spacing.normal

                RowLayout {
                    Layout.fillWidth: true
                    spacing: Appearance.spacing.normal

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 2
                        Text {
                            text: "Audio"
                            color: "#ffffff"
                            font.family: Appearance.font.sans
                            font.pixelSize: Appearance.font.sizeLarge
                            font.weight: Font.DemiBold
                        }
                        Text {
                            text: "Control de volumen"
                            color: "#ffffff"
                            font.family: Appearance.font.sans
                            font.pixelSize: Appearance.font.sizeSmall
                        }
                    }

                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 1
                    color: "#20ffffff"
                }

                Text {
                    text: "DISPOSITIVO DE SALIDA"
                    color: "#ffffff"
                    font.family: Appearance.font.sans
                    font.pixelSize: Appearance.font.sizeSmall
                    font.weight: Font.DemiBold
                }

                Text {
                    Layout.fillWidth: true
                    text: root.sink?.description || root.sink?.name || "Sin dispositivo"
                    color: "#ffffff"
                    font.family: Appearance.font.sans
                    font.pixelSize: Appearance.font.size
                    elide: Text.ElideRight
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 4

                    Repeater {
                        model: root.sinks
                        delegate: Rectangle {
                            required property var modelData
                            Layout.fillWidth: true
                            implicitHeight: 34
                            radius: Appearance.radius.small
                            color: root.sink?.id === modelData.id ? "#32ffffff" : (deviceMouse.containsMouse ? "#20ffffff" : "#0cffffff")
                            border.width: root.sink?.id === modelData.id ? 1 : 0
                            border.color: "#35ffffff"

                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: Appearance.spacing.normal
                                anchors.rightMargin: Appearance.spacing.normal
                                Text {
                                    Layout.fillWidth: true
                                    text: modelData.description || modelData.name
                                    color: "#ffffff"
                                    font.family: Appearance.font.sans
                                    font.pixelSize: Appearance.font.sizeSmall
                                    elide: Text.ElideRight
                                }
                                Text {
                                    visible: root.sink?.id === modelData.id
                                    text: "✓"
                                    color: "#ffffff"
                                    font.pixelSize: Appearance.font.size
                                    font.weight: Font.Bold
                                }
                            }

                            MouseArea {
                                id: deviceMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: Pipewire.preferredDefaultAudioSink = modelData
                            }
                        }
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: Appearance.spacing.normal

                    Rectangle {
                        Layout.preferredWidth: 40
                        Layout.preferredHeight: 40
                        radius: Appearance.radius.small
                        color: muteMouse.containsMouse ? "#30ffffff" : "#18ffffff"
                        border.width: 1
                        border.color: "#24ffffff"
                        Text {
                            anchors.centerIn: parent
                            text: root.sink?.audio?.muted ? "󰖁" : "󰕾"
                            color: "#ffffff"
                            font.family: Appearance.font.family
                            font.pixelSize: Appearance.icon.size
                        }
                        MouseArea {
                            id: muteMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                const audio = root.sink?.audio;
                                if (audio) audio.muted = !audio.muted;
                            }
                        }
                    }

                    Item {
                        id: volumeSlider
                        Layout.fillWidth: true
                        implicitHeight: 40
                        property bool dragging: false

                        readonly property real currentValue: Math.max(0, Math.min(1, root.sink?.audio?.volume ?? 0))

                        function setFromMouse(mouseX: real): void {
                            const audio = root.sink?.audio;
                            if (!audio || width <= 0) return;
                            audio.muted = false;
                            audio.volume = Math.max(0, Math.min(1, mouseX / width));
                        }

                        Rectangle {
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.verticalCenter: parent.verticalCenter
                            radius: 3
                            height: 6
                            color: "#55ffffff"
                            Rectangle {
                                width: volumeSlider.currentValue * parent.width
                                height: parent.height
                                radius: 3
                                color: "#dedee2"
                            }
                        }

                        Rectangle {
                            x: Math.max(0, Math.min(parent.width - width, volumeSlider.currentValue * parent.width - width / 2))
                            anchors.verticalCenter: parent.verticalCenter
                            width: 14
                            height: 14
                            radius: 7
                            color: "#f4f4f5"
                            border.color: "#aaffffff"
                            z: 1
                        }

                        MouseArea {
                            id: dragArea
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onPressed: mouse => {
                                volumeSlider.dragging = true;
                                volumeSlider.setFromMouse(mouse.x);
                            }
                            onPositionChanged: mouse => {
                                if (pressed) volumeSlider.setFromMouse(mouse.x);
                            }
                            onReleased: {
                                volumeSlider.dragging = false;
                                if (!root.pointerInside) hoverCloseTimer.restart();
                            }
                        }
                    }

                    Text {
                        Layout.preferredWidth: 48
                        horizontalAlignment: Text.AlignRight
                        text: `${Math.round((root.sink?.audio?.volume ?? 0) * 100)}%`
                        color: "#ffffff"
                        font.family: Appearance.font.sans
                        font.pixelSize: Appearance.font.sizeLarge
                        font.weight: Font.DemiBold
                    }
                }
            }
        }
    }
}
