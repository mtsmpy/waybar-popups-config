//@ pragma UseQApplication

import Quickshell
import Quickshell.Io
import "modules"

ShellRoot {
    AudioPopup { id: audioPopup }
    BluetoothPopup { id: bluetoothPopup }
    WifiPopup { id: wifiPopup }

    IpcHandler {
        target: "waybarVolume"
        function toggleAt(x: int, y: int, output: string): void {
            audioPopup.toggleAt(x, y, output)
        }
    }

    IpcHandler {
        target: "waybarBluetooth"
        function toggleAt(x: int, y: int, output: string): void {
            bluetoothPopup.toggleAt(x, y, output)
        }
    }

    IpcHandler {
        target: "waybarWifi"
        function toggleAt(x: int, y: int, output: string): void {
            wifiPopup.toggleAt(x, y, output)
        }
    }
}
