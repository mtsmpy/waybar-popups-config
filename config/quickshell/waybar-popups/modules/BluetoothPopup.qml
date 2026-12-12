import Quickshell
import Quickshell.Wayland
import Quickshell.Io
import Quickshell.Bluetooth
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../config"

PanelWindow {
    id: root

    property bool open: false
    property bool render: false
    property bool shown: false
    property bool pointerInside: false
    property bool hoveredOnce: false
    property string feedback: ""
    property string actionAddress: ""
    property string targetOutput: ""
    property real clickX: 1200
    property real clickY: 30

    readonly property real popupWidth: 360
    readonly property real popupHeight: content.implicitHeight + Appearance.spacing.large * 2
    readonly property real popupX: Math.max(8, Math.min(screen.width - popupWidth - 8, clickX - popupWidth / 2))
    readonly property real popupY: Math.max(8, Math.min(screen.height - popupHeight - 8, clickY + 12))
    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property var devices: Bluetooth.devices?.values ?? []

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
    WlrLayershell.namespace: "waybar-bluetooth-popup"
    WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None

    function toggleAt(x: int, y: int, output: string): void {
        targetOutput = output;
        if (open) {
            closePopup();
            return;
        }
        clickX = x;
        clickY = y;
        hoveredOnce = false;
        pointerInside = false;
        render = true;
        open = true;
        showTimer.restart();
        if (adapter?.enabled) scanTimer.restart();
    }

    function closePopup(): void {
        open = false;
        shown = false;
        scanTimer.stop();
        scanProcess.running = false;
        Quickshell.execDetached([Quickshell.env("HOME") + "/.config/quickshell/waybar-popups/scripts/bluetooth-scan.sh", "off"]);
        closeTimer.restart();
    }

    function toggleAdapter(): void {
        if (!adapter) return;
        adapter.enabled = !adapter.enabled;
        if (adapter.enabled) scanTimer.restart();
        else {
            scanProcess.running = false;
            Quickshell.execDetached([Quickshell.env("HOME") + "/.config/quickshell/waybar-popups/scripts/bluetooth-scan.sh", "off"]);
        }
    }

    function requestScan(): void {
        if (!adapter?.enabled) return;
        if (scanProcess.running) return;
        feedback = "Buscando dispositivos…";
        feedbackTimer.restart();
        scanProcess.command = [Quickshell.env("HOME") + "/.config/quickshell/waybar-popups/scripts/bluetooth-scan.sh", "refresh"];
        scanProcess.running = true;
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
        id: scanTimer
        interval: 650
        onTriggered: {
            if (root.open && root.adapter?.enabled)
                root.startScan();
        }
    }
    Process {
        id: scanProcess
        onExited: code => {
            if (root.open && code !== 0) {
                root.feedback = "No se pudo iniciar la búsqueda";
                feedbackTimer.restart();
            }
        }
    }
    Process {
        id: deviceActionProcess
        property string action: "connect"
        onExited: code => {
            if (root.open) {
                root.feedback = code === 0
                    ? (deviceActionProcess.action === "disconnect" ? "Dispositivo desconectado" : "Dispositivo conectado")
                    : "No se pudo completar la conexión";
                feedbackTimer.restart();
            }
            root.actionAddress = "";
        }
    }
    Timer {
        id: feedbackTimer
        interval: 3500
        onTriggered: root.feedback = ""
    }
    Timer {
        id: hoverCloseTimer
        interval: 180
        onTriggered: {
            if (root.open && root.hoveredOnce && !root.pointerInside)
                root.closePopup();
        }
    }

    function startScan(): void {
        if (!adapter?.enabled || scanProcess.running) return;
        scanProcess.command = [Quickshell.env("HOME") + "/.config/quickshell/waybar-popups/scripts/bluetooth-scan.sh", "on"];
        scanProcess.running = true;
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
        Keys.onEscapePressed: root.closePopup()

        Rectangle {
            anchors.fill: parent
            radius: Appearance.radius.large
            color: "#a6090a0d"
            border.width: 1
            border.color: "#30ffffff"
            opacity: root.shown ? 1 : 0
            scale: root.shown ? 1 : 0.94
            Behavior on opacity { NumberAnimation { duration: Appearance.anim.durationNormal; easing.type: Easing.OutCubic } }
            Behavior on scale { NumberAnimation { duration: Appearance.anim.durationNormal; easing.type: Easing.OutCubic } }

            ColumnLayout {
                id: content
                anchors.fill: parent
                anchors.margins: Appearance.spacing.large
                spacing: Appearance.spacing.normal

                RowLayout {
                    Layout.fillWidth: true
                    spacing: Appearance.spacing.normal
                    Text {
                        Layout.fillWidth: true
                        text: "Bluetooth"
                        color: "#ffffff"
                        font.family: Appearance.font.sans
                        font.pixelSize: Appearance.font.sizeLarge
                        font.weight: Font.DemiBold
                    }
                    Text {
                        text: root.adapter?.enabled ? "Activado" : "Desactivado"
                        color: "#ffffff"
                        font.family: Appearance.font.sans
                        font.pixelSize: Appearance.font.sizeSmall
                    }
                    Rectangle {
                        Layout.preferredWidth: 44
                        Layout.preferredHeight: 26
                        radius: 13
                        color: root.adapter?.enabled ? "#d7d7dc" : "#38393e"
                        border.width: 1
                        border.color: "#45ffffff"
                        Rectangle {
                            width: 20
                            height: 20
                            radius: 10
                            y: 2
                            x: root.adapter?.enabled ? 21 : 2
                            color: "#ffffff"
                            Behavior on x { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }
                        }
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.toggleAdapter()
                        }
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 1
                    color: "#20ffffff"
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: Appearance.spacing.small
                    Text {
                        Layout.fillWidth: true
                        text: "DISPOSITIVOS"
                        color: "#ffffff"
                        font.family: Appearance.font.sans
                        font.pixelSize: Appearance.font.sizeSmall
                        font.weight: Font.DemiBold
                    }
                    Text {
                        visible: root.adapter?.discovering ?? false
                        text: root.adapter?.discovering ? "Buscando…" : ""
                        color: "#ffffff"
                        font.family: Appearance.font.sans
                        font.pixelSize: Appearance.font.sizeSmall
                    }
                    Rectangle {
                        Layout.preferredWidth: 70
                        Layout.preferredHeight: 28
                        radius: Appearance.radius.small
                        color: searchMouse.containsMouse ? "#38ffffff" : "#20ffffff"
                        Text {
                            anchors.centerIn: parent
                            text: scanProcess.running ? "…" : "Buscar"
                            color: "#ffffff"
                            font.family: Appearance.font.sans
                            font.pixelSize: Appearance.font.sizeSmall
                        }
                        MouseArea {
                            id: searchMouse
                            anchors.fill: parent
                            enabled: root.adapter?.enabled && !scanProcess.running
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.requestScan()
                        }
                    }
                }

                Text {
                    Layout.fillWidth: true
                    visible: root.feedback.length > 0
                    text: root.feedback
                    color: "#ffffff"
                    font.family: Appearance.font.sans
                    font.pixelSize: Appearance.font.sizeSmall
                    elide: Text.ElideRight
                }

                ScrollView {
                    Layout.fillWidth: true
                    Layout.preferredHeight: Math.min(deviceColumn.implicitHeight, 250)
                    Layout.minimumHeight: 40
                    clip: true
                    ScrollBar.vertical.policy: ScrollBar.AsNeeded

                    ColumnLayout {
                        id: deviceColumn
                        width: parent.width
                        spacing: 5

                        Repeater {
                            model: root.devices
                            delegate: Rectangle {
                                id: deviceRow
                                required property var modelData
                                property string pendingAction: "connect"
                                Layout.fillWidth: true
                                implicitHeight: 58
                                radius: Appearance.radius.small
                                color: modelData.connected ? "#32ffffff" : (deviceHover.hovered ? "#20ffffff" : "#0cffffff")
                                border.width: modelData.connected ? 1 : 0
                                border.color: "#35ffffff"

                                Rectangle {
                                    x: 10
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: 32
                                    height: 32
                                    radius: 16
                                    color: "#24ffffff"
                                    Text {
                                        anchors.centerIn: parent
                                        text: "ᛒ"
                                        color: "#ffffff"
                                        font.family: Appearance.font.sans
                                        font.pixelSize: 19
                                    }
                                }
                                Text {
                                    x: 50
                                    y: 8
                                    width: Math.max(40, parent.width - 160)
                                    height: 22
                                    text: deviceRow.modelData.name || deviceRow.modelData.deviceName || deviceRow.modelData.address
                                    color: "#ffffff"
                                    font.family: Appearance.font.sans
                                    font.pixelSize: Appearance.font.size
                                    elide: Text.ElideRight
                                    verticalAlignment: Text.AlignVCenter
                                }
                                Text {
                                    x: 50
                                    y: 31
                                    width: Math.max(40, parent.width - 160)
                                    height: 18
                                    text: deviceRow.modelData.connected ? "Conectado" : deviceRow.modelData.paired ? "Emparejado" : "Disponible"
                                    color: "#ffffff"
                                    font.family: Appearance.font.sans
                                    font.pixelSize: Appearance.font.sizeSmall
                                    verticalAlignment: Text.AlignVCenter
                                }
                                Rectangle {
                                    id: actionButton
                                    anchors.right: parent.right
                                    anchors.rightMargin: 8
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: 96
                                    height: 30
                                    radius: Appearance.radius.small
                                    color: actionMouse.containsMouse ? "#38ffffff" : "#20ffffff"
                                    Text {
                                        anchors.centerIn: parent
                                        text: deviceActionProcess.running && root.actionAddress === deviceRow.modelData.address
                                            ? (deviceRow.pendingAction === "disconnect" ? "Desconectando…" : "Conectando…")
                                            : deviceRow.modelData.connected ? "Desconectar" : "Conectar"
                                        color: "#ffffff"
                                        font.family: Appearance.font.sans
                                        font.pixelSize: Appearance.font.sizeSmall
                                    }
                                    MouseArea {
                                        id: actionMouse
                                        anchors.fill: parent
                                        enabled: !deviceActionProcess.running
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: {
                                            deviceRow.pendingAction = deviceRow.modelData.connected ? "disconnect" : "connect";
                                            root.actionAddress = deviceRow.modelData.address;
                                            deviceActionProcess.action = deviceRow.pendingAction;
                                            deviceActionProcess.command = [Quickshell.env("HOME") + "/.config/quickshell/waybar-popups/scripts/bluetooth-pair-connect.sh", deviceRow.pendingAction, deviceRow.modelData.address];
                                            deviceActionProcess.running = true;
                                        }
                                    }
                                }

                                HoverHandler {
                                    id: deviceHover
                                }
                            }
                        }

                        Text {
                            Layout.fillWidth: true
                            visible: root.devices.length === 0
                            text: root.adapter?.enabled ? "Buscando dispositivos Bluetooth…" : "Activa Bluetooth para buscar dispositivos."
                            color: "#ffffff"
                            font.family: Appearance.font.sans
                            font.pixelSize: Appearance.font.sizeSmall
                            wrapMode: Text.Wrap
                        }
                    }
                }
            }
        }
    }
}
