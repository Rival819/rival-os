import QtQuick
import QtQuick.Window
import "../kwin/effects/rivalcube/contents/ui"
import "../kwin/effects/rivalcube/contents/ui/cube.js" as C

Window {
  id: win
  visible: true; visibility: Window.FullScreen; width: 1280; height: 800; color: "#0c0810"; title: "Rival OS Guide"
  flags: Qt.Window | Qt.FramelessWindowHint | Qt.WindowStaysOnTopHint
  function done() { Qt.quit() }
  Timer { property int n: 0; interval: 1000; repeat: true; running: n < 8; onTriggered: { n++; win.raise(); win.requestActivate() } }
  Shortcut { sequence: "Escape"; onActivated: win.done() }
  Image { anchors.fill: parent; source: "art/wall.jpg"; fillMode: Image.PreserveAspectCrop }

  component Card: Rectangle {
    default property alias inner: col.data
    property string head
    width: page.w; height: col.height + 44; radius: 14; color: "#ee06030c"; border.color: "#9d4edd"; border.width: 2
    Column { id: col; x: 24; y: 20; width: parent.width - 48; spacing: 12
      Text { text: head; color: "#d68cff"; font.pixelSize: 26; font.bold: true; width: parent.width; wrapMode: Text.Wrap } }
  }
  component Say: Text { width: parent.width; wrapMode: Text.Wrap; color: "white"; font.pixelSize: 17; lineHeight: 1.25 }
  component Key: Row {
    property string k; property string what; spacing: 14; width: parent.width
    Rectangle { width: 230; height: 32; radius: 7; color: "#2a1545"; border.color: "#00ff5a"
      Text { anchors.centerIn: parent; text: k; color: "#00ff5a"; font.family: "monospace"; font.pixelSize: 15; font.bold: true } }
    Text { width: parent.width - 244; wrapMode: Text.Wrap; text: what; color: "white"; font.pixelSize: 17; y: 5 }
  }

  Flickable {
    id: flick
    anchors.fill: parent; contentHeight: page.height + 120; clip: true; boundsBehavior: Flickable.StopAtBounds
    Column {
      id: page
      readonly property real w: Math.min(980, win.width - 80)
      x: (win.width - w) / 2; y: 24; spacing: 22
      Image { source: "art/title.png"; anchors.horizontalCenter: parent.horizontalCenter; width: 520; height: 190; fillMode: Image.PreserveAspectFit
        SequentialAnimation on scale { loops: Animation.Infinite
          NumberAnimation { to: 1.06; duration: 1200; easing.type: Easing.InOutSine } NumberAnimation { to: 1; duration: 1200; easing.type: Easing.InOutSine } } }
      Text { anchors.horizontalCenter: parent.horizontalCenter; text: "Welcome home. Scroll down - 3 minutes and you own this place."; color: "white"; font.pixelSize: 22 }

      Card { head: "1.  Six worlds on one cube"
        Say { text: "You have 6 desktops, one per face: four sides, the top and the bottom. Each has its own apps, taskbar entries and Alt+Tab. Game on one, stream tools on another, chat on a third." }
        Cube { id: demo; anchors.horizontalCenter: parent.horizontalCenter; width: 340; height: 200; m: 1
          property real a: 0
          NumberAnimation on a { from: 0; to: 6.283; duration: 9000; loops: Animation.Infinite }
          q: C.drag(C.drag([1, 0, 0, 0], a, 0), 0, Math.sin(a) * 0.9)
          face: Component { Rectangle { color: ["#3c1361","#52307c","#2a0f4a","#6a2c91","#7b2cbf","#240a40"][parent.faceIndex]; border.color: "#d68cff"; border.width: 3
            Text { anchors.centerIn: parent; text: ["GAME","STREAM","CHAT","CHILL","WORK","SECRET"][parent.parent.faceIndex]; color: "white"; font.pixelSize: 40; font.bold: true } } } }
        Key { k: "Click a preview"; what: "The mini screens in the taskbar show what is on each desktop. Click one and the cube flips to it" }
        Key { k: "Meta + C"; what: "Grab the cube: hold left mouse, drag it in any direction, release to land (or use the cube button in the dock)" }
        Key { k: "Ctrl + Meta + Left/Right"; what: "Flip to the next desktop" }
        Key { k: "Meta + W"; what: "See all desktops at once and move windows between them" }
      }
      Card { head: "2.  The Rival dock"
        Say { text: "Hover and icons grow. Launch an app and it jumps, spins and bursts with a water-drop ding. Right-click to pin or close. Right-click the panel > Show Panel Configuration to move it to any screen edge." }
        Say { text: "The open-apps cube on your desktop lists everything running (Apps tab) and every system process (System tab), so your taskbar stays clean. Want the screen back? Press Minimize and it pours into the taskbar as an Apps button. Click Apps to bring it back." }
      }
      Card { head: "3.  Shortcuts that make life easy"
        Key { k: "Meta"; what: "Start menu: just type to find anything" }
        Key { k: "Alt + Tab"; what: "Switch apps on THIS desktop only" }
        Key { k: "Meta + Left/Right"; what: "Snap a window to half the screen" }
        Key { k: "Meta + PageUp"; what: "Maximize the window" }
        Key { k: "Alt + F4"; what: "Close the window" }
        Key { k: "Meta + E"; what: "Files (Dolphin)" }
        Key { k: "Meta + D"; what: "Show the desktop" }
        Key { k: "Meta + V"; what: "Clipboard history" }
        Key { k: "Meta + ."; what: "Emoji picker" }
        Key { k: "PrintScreen"; what: "Screenshot and screen recording (Spectacle)" }
        Key { k: "Meta + L"; what: "Lock the screen" }
        Key { k: "Meta + Ctrl + Esc"; what: "Click a frozen window to kill it" }
        Say { text: "Meta is the Windows key." }
      }
      Card { head: "Screen lock shows"
        Say { text: "Leave the PC alone for 5 minutes and it locks into a show: a virus blob war that wrecks a fake desktop, a four-base tank war, and a saber penguin runner. Each plays 5 minutes. Press a key to get the password box." }
        Key { k: "Meta + L"; what: "Lock now and enjoy the show" }
      }
      Card { head: "4.  Already on board"
        Say { text: "Find any of these by pressing Meta and typing its name. The main apps also have an icon on your desktop." }
        Key { k: "Rival OS Updates"; what: "In the taskbar and in the start menu. You get a notification when there is something new, read what it does, and choose whether to install it. You can also go back" }
        Key { k: "Steam"; what: "Your games. For Windows titles: Settings > Compatibility > enable Steam Play" }
        Key { k: "Brave"; what: "Your web browser, with built-in ad blocking. It is also in the dock" }
        Key { k: "Discord"; what: "Chat, voice and video with friends" }
        Key { k: "OBS Studio"; what: "Streaming and recording. Add Streamlabs widgets as Browser Sources" }
        Key { k: "Lutris"; what: "Runs games and launchers from outside Steam" }
        Key { k: "RetroDECK"; what: "Retro consoles in one app. It comes with no games: add your own game files to the retrodeck folder it creates" }
        Key { k: "Haruna"; what: "Video player. Double-click a video or open it from the app" }
        Key { k: "Elisa"; what: "Music player. It collects the songs in your Music folder" }
        Key { k: "Bazaar"; what: "The app store: search, click Install" }
        Key { k: "Dolphin"; what: "Your files and drives" }
        Key { k: "Konsole"; what: "The terminal" }
        Key { k: "System Settings"; what: "Everything: screens, sound, mouse, themes" }
        Key { k: "Clock"; what: "Bottom taskbar. Click it for the calendar" }
      }
      Card { head: "5.  Windows apps and games"
        Say { text: "Double-click a .exe or .msi and it runs through GE-Proton with DirectX translation. Installed programs are added to your start menu when possible. A .rpm installs the same way, after asking you." }
        Say { text: "Honest note: many Windows programs work, not all. Some online games with anti-cheat will not run on Linux." }
      }
      Card { head: "6.  Why this beats a stock PC"
        Say { text: "No bloatware and no ads.\nSecurity and Bazzite updates install by themselves. You choose new Rival OS features, and can Go back in Rival OS Updates.\nTuned for gaming out of the box (Bazzite).\nThe boot menu detects other systems, so multiboot is easy.\nMake it yours: right-click desktop > Desktop and Wallpaper > Wallpaper type to play a VIDEO as your background." }
      }
      Rectangle { anchors.horizontalCenter: parent.horizontalCenter; width: 340; height: 64; radius: 32; color: go.containsMouse ? "#33ff7d" : "#00e551"
        Text { anchors.centerIn: parent; text: "LET'S PLAY"; font.pixelSize: 28; font.bold: true; color: "#04140a" }
        MouseArea { id: go; anchors.fill: parent; hoverEnabled: true; onClicked: win.done() } }
      Text { anchors.horizontalCenter: parent.horizontalCenter; text: "Open this guide again any time: Start menu > Rival Guide"; color: "#c9b8e8"; font.pixelSize: 15 }
    }
  }
  Rectangle { anchors { right: parent.right; bottom: parent.bottom; rightMargin: 24; bottomMargin: 110 } width: 110; height: 38; radius: 8; color: "#cc2a1545"; border.color: "#d68cff"
    Text { anchors.centerIn: parent; text: "SKIP"; color: "white"; font.bold: true }
    MouseArea { anchors.fill: parent; onClicked: win.done() } }
  Image { anchors { right: parent.right; bottom: parent.bottom; margins: 8 } source: "art/brand.png" }
  Rectangle { anchors.right: parent.right; width: 6; radius: 3; color: "#d68cff"; y: flick.visibleArea.yPosition * win.height; height: flick.visibleArea.heightRatio * win.height }
}
