"""Small shared piece between the two apps and their QML screens."""
import subprocess, sys, threading
from PySide6.QtCore import QObject, QUrl, Property, Signal
from PySide6.QtGui import QGuiApplication, QIcon
from PySide6.QtQml import QQmlApplicationEngine
import rivalcore as core


class Bridge(QObject):
    changed = Signal()
    logLine = Signal(str)
    message = Signal(str, bool)     # text, is_error

    def __init__(self):
        super().__init__()
        self._busy = ""

    def _get_busy(self):
        return self._busy

    busy = Property(str, _get_busy, notify=changed)

    def job(self, label, fn, done=""):
        """Run slow work away from the window; one job at a time."""
        if self._busy:
            return
        self._busy = label
        self.changed.emit()

        def work():
            try:
                fn()
                if done:
                    self.message.emit(done, False)
            except core.Problem as e:
                self.message.emit(str(e), True)
            except Exception as e:     # show it instead of dying silently
                self.message.emit("%s: %s" % (type(e).__name__, e), True)
            finally:
                self._busy = ""
                self.changed.emit()
        threading.Thread(target=work, daemon=True).start()

    def stream(self, args):
        """Run a command and show its output line by line."""
        p = subprocess.Popen(args, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, errors="replace")
        for line in p.stdout:
            self.logLine.emit(line.rstrip())
        if p.wait():
            raise core.Problem("That did not finish (see the log). Cancelled password prompts also end up here."
                               if args[0] == "pkexec" else "That did not finish (see the log).")


def start(qml, bridge, title, desktop="rival-updates"):
    app = QGuiApplication(sys.argv)
    app.setApplicationName(title)
    app.setDesktopFileName(desktop)
    app.setWindowIcon(QIcon("/usr/share/rival-os/art/icon.png"))
    engine = QQmlApplicationEngine()
    engine.rootContext().setContextProperty("app", bridge)
    engine.load(QUrl.fromLocalFile(str(__import__("pathlib").Path(__file__).with_name(qml))))
    if not engine.rootObjects():
        sys.exit(1)
    sys.exit(app.exec())
