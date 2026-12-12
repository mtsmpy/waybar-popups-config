import Quickshell
import Quickshell.Wayland
import Quickshell.Io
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
    property bool wifiEnabled: false
    property bool scanning: false
    property string wifiDevice: ""
    property string currentProfile: ""
    property string currentSsid: ""
    property string selectedSsid: ""
    property string selectedSecurity: ""
    property string selectedBssid: ""
    property string pendingPassword: ""
    property string feedback: ""
    property string targetOutput: ""
    property real clickX: 1200
    property real clickY: 30

    readonly property real popupWidth: 390
    readonly property real popupHeight: Math.min(content.implicitHeight + Appearance.spacing.large * 2, screen.height - 16)
    readonly property real popupX: Math.max(8, Math.min(screen.width - popupWidth - 8, clickX - popupWidth / 2))
    readonly property real popupY: Math.max(8, Math.min(screen.height - popupHeight - 8, clickY + 12))
    property var networks: []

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
    WlrLayershell.namespace: "waybar-wifi-popup"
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
        refreshTimer.start();
        refreshNetworks();
    }

    function closePopup(): void {
        open = false;
        shown = false;
        refreshTimer.stop();
        selectedSsid = "";
        selectedBssid = "";
        passwordField.clear();
        if (!connectProcess.running) pendingPassword = "";
        closeTimer.restart();
    }

    function refreshNetworks(): void {
        if (!scanProcess.running) {
            scanning = true;
            scanProcess.running = true;
        }
    }

    function toggleWifi(): void {
        if (radioProcess.running) return;
        const newState = !wifiEnabled;
        wifiEnabled = newState;
        feedback = newState ? "Activando Wi-Fi…" : "Desactivando Wi-Fi…";
        radioProcess.command = [Quickshell.env("HOME") + "/.config/quickshell/waybar-popups/scripts/wifi-radio.sh", newState ? "on" : "off"];
        radioProcess.running = true;
    }

    function chooseNetwork(network): void {
        if (network.connected) return;
        if (network.profile) {
            connectSavedNetwork(network.profile);
            return;
        }
        if (!network.security || network.security === "--") {
            connectNetwork(network.ssid, network.security, "", network.bssid);
            return;
        }
        selectedSsid = network.ssid;
        selectedSecurity = network.security;
        selectedBssid = network.bssid || "";
        feedback = "";
        Qt.callLater(() => passwordField.forceActiveFocus());
    }

    function connectSelected(): void {
        if (!selectedSsid || connectProcess.running) return;
        connectNetwork(selectedSsid, selectedSecurity, passwordField.text, selectedBssid);
    }

    function connectNetwork(ssid: string, security: string, password: string, bssid: string): void {
        if (connectProcess.running) return;
        pendingPassword = password;
        selectedSsid = "";
        passwordField.clear();
        feedback = `Conectando a ${ssid}…`;
        connectProcess.command = [Quickshell.env("HOME") + "/.config/quickshell/waybar-popups/scripts/wifi-connect.sh", ssid, security, bssid];
        connectProcess.running = true;
    }

    function connectSavedNetwork(profile: string): void {
        if (connectProcess.running) return;
        pendingPassword = "";
        feedback = "Conectando…";
        connectProcess.command = [Quickshell.env("HOME") + "/.config/quickshell/waybar-popups/scripts/wifi-connect-saved.sh", profile];
        connectProcess.running = true;
    }

    function disconnectWifi(): void {
        if (!wifiDevice || disconnectProcess.running) return;
        feedback = "Desconectando Wi-Fi…";
        disconnectProcess.command = [Quickshell.env("HOME") + "/.config/quickshell/waybar-popups/scripts/wifi-disconnect.sh", wifiDevice, currentProfile];
        disconnectProcess.running = true;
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
        id: refreshTimer
        interval: 12000
        repeat: true
        onTriggered: root.refreshNetworks()
    }
    Timer {
        id: feedbackTimer
        interval: 4000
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

    Process {
        id: scanProcess
        command: [Quickshell.env("HOME") + "/.config/quickshell/waybar-popups/scripts/wifi-scan.py"]
        stdout: StdioCollector { id: scanOutput }
        stderr: StdioCollector { id: scanError }
        onExited: code => {
            root.scanning = false;
            try {
                const data = JSON.parse(scanOutput.text || "{}");
                if (typeof data.enabled === "boolean") root.wifiEnabled = data.enabled;
                if (!data.error) {
                    root.networks = data.networks || [];
                    root.wifiDevice = data.device || "";
                    root.currentProfile = data.profile || "";
                    root.currentSsid = data.current || "";
                }
                if (code !== 0 || data.error)
                    root.feedback = data.error || scanError.text || "No se pudieron buscar redes";
                if (root.feedback) feedbackTimer.restart();
            } catch (error) {
                root.feedback = "No se pudo leer la lista de redes";
                feedbackTimer.restart();
            }
        }
    }

    Process {
        id: radioProcess
        onExited: code => {
            root.feedback = code === 0 ? "" : "No se pudo cambiar el estado del Wi-Fi";
            if (root.feedback) feedbackTimer.restart();
            root.refreshNetworks();
        }
    }

    Process {
        id: connectProcess
        stdinEnabled: true
        stderr: StdioCollector { id: connectError }
        onStarted: {
            connectProcess.write(root.pendingPassword + "\n");
            root.pendingPassword = "";
        }
        onExited: code => {
            const detail = (connectError.text || "").trim().split("\n").filter(line => line.length > 0).pop() || "";
            root.feedback = code === 0 ? "Conexión establecida" : (detail || "No se pudo conectar; revisa la contraseña y la señal");
            feedbackTimer.restart();
            root.refreshNetworks();
        }
    }

    Process {
        id: disconnectProcess
        stderr: StdioCollector { id: disconnectError }
        onExited: code => {
            root.feedback = code === 0 ? "Wi-Fi desconectado" : "No se pudo desconectar el Wi-Fi";
            feedbackTimer.restart();
            root.refreshNetworks();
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
                        text: "Wi-Fi"
                        color: "#ffffff"
                        font.family: Appearance.font.sans
                        font.pixelSize: Appearance.font.sizeLarge
                        font.weight: Font.DemiBold
                    }
                    Text {
                        text: root.wifiEnabled ? "Activado" : "Desactivado"
                        color: "#ffffff"
                        font.family: Appearance.font.sans
                        font.pixelSize: Appearance.font.sizeSmall
                    }
                    Rectangle {
                        Layout.preferredWidth: 44
                        Layout.preferredHeight: 26
                        radius: 13
                        color: root.wifiEnabled ? "#d7d7dc" : "#38393e"
                        border.width: 1
                        border.color: "#45ffffff"
                        Rectangle {
                            width: 20
                            height: 20
                            radius: 10
                            y: 2
                            x: root.wifiEnabled ? 21 : 2
                            color: "#ffffff"
                            Behavior on x { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }
                        }
                        MouseArea {
                            anchors.fill: parent
                            enabled: !radioProcess.running
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.toggleWifi()
                        }
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: Appearance.spacing.small
                    Text {
                        Layout.fillWidth: true
                        text: root.currentSsid ? `Conectado a ${root.currentSsid}` : (root.wifiEnabled ? "Sin conexión Wi-Fi" : "Wi-Fi apagado")
                        color: "#ffffff"
                        font.family: Appearance.font.sans
                        font.pixelSize: Appearance.font.sizeSmall
                        elide: Text.ElideRight
                    }
                    Rectangle {
                        visible: root.currentSsid.length > 0
                        Layout.preferredWidth: 92
                        Layout.preferredHeight: 28
                        radius: Appearance.radius.small
                        color: disconnectMouse.containsMouse ? "#38ffffff" : "#20ffffff"
                        Text {
                            anchors.centerIn: parent
                            text: "Desconectar"
                            color: "#ffffff"
                            font.family: Appearance.font.sans
                            font.pixelSize: Appearance.font.sizeSmall
                        }
                        MouseArea {
                            id: disconnectMouse
                            anchors.fill: parent
                            enabled: !disconnectProcess.running
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.disconnectWifi()
                        }
                    }
                }

                Rectangle { Layout.fillWidth: true; Layout.preferredHeight: 1; color: "#20ffffff" }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: Appearance.spacing.small
                    Text {
                        Layout.fillWidth: true
                        text: "REDES WI-FI"
                        color: "#ffffff"
                        font.family: Appearance.font.sans
                        font.pixelSize: Appearance.font.sizeSmall
                        font.weight: Font.DemiBold
                    }
                    Text {
                        visible: root.scanning
                        text: "Buscando…"
                        color: "#ffffff"
                        font.family: Appearance.font.sans
                        font.pixelSize: Appearance.font.sizeSmall
                    }
                    Rectangle {
                        Layout.preferredWidth: 70
                        Layout.preferredHeight: 28
                        radius: Appearance.radius.small
                        color: scanMouse.containsMouse ? "#38ffffff" : "#20ffffff"
                        Text {
                            anchors.centerIn: parent
                            text: root.scanning ? "…" : "Buscar"
                            color: "#ffffff"
                            font.family: Appearance.font.sans
                            font.pixelSize: Appearance.font.sizeSmall
                        }
                        MouseArea {
                            id: scanMouse
                            anchors.fill: parent
                            enabled: root.wifiEnabled && !root.scanning
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.refreshNetworks()
                        }
                    }
                }

                Item {
                    id: networkArea
                    Layout.fillWidth: true
                    Layout.preferredHeight: Math.max(42, Math.min(networkList.contentHeight, 260))

                    ListView {
                        id: networkList
                        anchors.fill: parent
                        clip: true
                        spacing: 5
                        model: root.networks
                        ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }
                        delegate: Rectangle {
                            id: networkRow
                            required property var modelData
                            width: networkList.width
                            height: 56
                            radius: Appearance.radius.small
                            color: modelData.connected ? "#32ffffff" : (rowHover.hovered ? "#20ffffff" : "#0cffffff")
                            border.width: modelData.connected ? 1 : 0
                            border.color: "#35ffffff"

                        Item {
                            x: 12
                            y: 14
                            width: 30
                            height: 28
                            Repeater {
                                model: [8, 14, 20, 26]
                                delegate: Rectangle {
                                    required property int modelData
                                    x: (index * 6)
                                    width: 4
                                    height: modelData
                                    y: 28 - height
                                    radius: 2
                                    color: networkRow.modelData.signal >= [0, 25, 50, 75][index] ? "#ffffff" : "#50ffffff"
                                }
                            }
                        }
                        Text {
                            x: 48
                            y: 7
                            width: Math.max(50, parent.width - 160)
                            height: 22
                            text: networkRow.modelData.ssid
                            color: "#ffffff"
                            font.family: Appearance.font.sans
                            font.pixelSize: Appearance.font.size
                            elide: Text.ElideRight
                            verticalAlignment: Text.AlignVCenter
                        }
                        Text {
                            x: 48
                            y: 30
                            width: Math.max(50, parent.width - 160)
                            height: 18
                            text: `${networkRow.modelData.signal}% · ${networkRow.modelData.security || "Abierta"} · ${networkRow.modelData.frequency >= 5000 ? "5 GHz" : "2.4 GHz"} · ${networkRow.modelData.bssid.slice(-5)}`
                            color: "#ffffff"
                            font.family: Appearance.font.sans
                            font.pixelSize: Appearance.font.sizeSmall
                            elide: Text.ElideRight
                            verticalAlignment: Text.AlignVCenter
                        }
                        Rectangle {
                            anchors.right: parent.right
                            anchors.rightMargin: 8
                            anchors.verticalCenter: parent.verticalCenter
                            width: 96
                            height: 30
                            radius: Appearance.radius.small
                            color: connectMouse.containsMouse ? "#38ffffff" : "#20ffffff"
                            opacity: networkRow.modelData.connected ? 0.6 : 1
                            Text {
                                anchors.centerIn: parent
                                text: networkRow.modelData.connected ? "Conectada" : "Conectar"
                                color: "#ffffff"
                                font.family: Appearance.font.sans
                                font.pixelSize: Appearance.font.sizeSmall
                            }
                            MouseArea {
                                id: connectMouse
                                anchors.fill: parent
                                enabled: !networkRow.modelData.connected && !connectProcess.running
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.chooseNetwork(networkRow.modelData)
                            }
                        }
                        HoverHandler { id: rowHover }
                        }
                    }
                    Text {
                        anchors.centerIn: networkArea
                        visible: root.networks.length === 0 && !root.scanning
                        text: root.wifiEnabled ? "No se encontraron redes." : "Activa Wi-Fi para buscar redes."
                        color: "#ffffff"
                        font.family: Appearance.font.sans
                        font.pixelSize: Appearance.font.sizeSmall
                    }
                }

                RowLayout {
                    visible: root.selectedSsid.length > 0
                    Layout.fillWidth: true
                    spacing: Appearance.spacing.small
                    TextField {
                        id: passwordField
                        Layout.fillWidth: true
                        placeholderText: `Contraseña para ${root.selectedSsid}`
                        echoMode: TextInput.Password
                        color: "#ffffff"
                        placeholderTextColor: "#aeb0b8"
                        selectedTextColor: "#111111"
                        selectionColor: "#d7d7dc"
                        onAccepted: root.connectSelected()
                        background: Rectangle {
                            color: "#38000000"
                            radius: Appearance.radius.small
                            border.width: 1
                            border.color: "#45ffffff"
                        }
                    }
                    Rectangle {
                        Layout.preferredWidth: 76
                        Layout.preferredHeight: 36
                        radius: Appearance.radius.small
                        color: connectNowMouse.containsMouse ? "#42ffffff" : "#25ffffff"
                        Text {
                            anchors.centerIn: parent
                            text: connectProcess.running ? "Conectando…" : "Conectar"
                            color: "#ffffff"
                            font.family: Appearance.font.sans
                            font.pixelSize: Appearance.font.sizeSmall
                        }
                        MouseArea {
                            id: connectNowMouse
                            anchors.fill: parent
                            enabled: !connectProcess.running
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.connectSelected()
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
            }
        }
    }
}
