#!/usr/bin/env python3
"""Creator Control: load, test, revert, publish, build ISO, change password."""
import io, shutil, subprocess, tarfile
from pathlib import Path
from PySide6.QtCore import Property, Signal, Slot, QUrl
import rivalcore as core
from bridge import Bridge, start

HELPER = "/usr/libexec/rival-helper"


class Creator(Bridge):
    # must be its own signal: reusing the parent's one here crashes PySide
    refreshed = Signal()

    def __init__(self):
        super().__init__()
        self.changed.connect(self.refreshed)
        self._pw = ""
        self._who = ""
        self._files = []
        self._review = ""
        self._status = ""
        self._public = ""

    unlocked = Property(bool, lambda s: bool(s._pw), notify=refreshed)
    who = Property(str, lambda s: s._who, notify=refreshed)
    files = Property("QStringList", lambda s: s._files, notify=refreshed)
    review = Property(str, lambda s: s._review, notify=refreshed)
    history = Property("QVariantList", lambda s: core.history(), notify=refreshed)
    later = Property("QStringList", lambda s: core.not_testable(s._files), notify=refreshed)
    status = Property(str, lambda s: s._status, notify=refreshed)
    public = Property(str, lambda s: s._public, notify=refreshed)   # yes / no / ""

    def _need(self):
        if not self._pw:
            raise core.Problem("Locked.")

    def _reload(self):
        self._files = core.staged()
        self._review = core.review()

    def _whoami(self):
        self._who = core.signed_in_as()
        self._public = {True: "yes", False: "no", None: ""}[core.is_public()]

    @Slot(str)
    def unlock(self, password):
        def fn():
            core.unlock(password)
            self._pw = password
            self._reload()
            self.changed.emit()
            self._whoami()
        self.job("Opening...", fn)

    @Slot()
    def lock(self):
        self._pw, self._review, self._files = "", "", []
        self.changed.emit()

    @Slot(str, str)
    def changePassword(self, new, again):
        def fn():
            self._need()
            core.change_password(self._pw, new, again)
            self._pw = new
        self.job("Changing password...", fn,
                 "Password changed on this PC. It goes into new ISOs after your next Publish or ISO build.")

    @Slot(QUrl)
    def load(self, url):
        def fn():
            self._need()
            names = core.load(url.toLocalFile())
            self._reload()
            self.logLine.emit("Loaded: " + ", ".join(names))
        self.job("Reading the file...", fn, "Loaded. Read it through, then press Test.")

    @Slot()
    def clear(self):
        def fn():
            self._need()
            core.clear()
            self._reload()
        self.job("Clearing...", fn)

    def _refresh_desktop(self):
        for cmd in (["qdbus-qt6", "org.kde.KWin", "/KWin", "org.kde.KWin.reconfigure"],
                    ["systemctl", "--user", "restart", "plasma-plasmashell.service"]):
            if shutil.which(cmd[0]):
                subprocess.run(cmd, capture_output=True)

    @Slot()
    def test(self):
        def fn():
            self._need()
            if not core.staged():
                raise core.Problem("Load a change first.")
            self.stream(["pkexec", HELPER, "test", str(core.STAGE), core.label() or "change"])
            self._refresh_desktop()
        self.job("Applying the test version...", fn,
                 "Test version is live. Try it, then press Revert or Publish.")

    @Slot(str)
    def revert(self, ident):
        def fn():
            self._need()
            self.stream(["pkexec", HELPER, "revert", ident])
            self._refresh_desktop()
        self.job("Reverting...", fn, "Reverted. Restart the PC to finish.")

    @Slot()
    def signIn(self):
        def fn():
            self._need()
            self.stream(["konsole", "--nofork", "-e", "sh", "-c",
                         "gh auth login --hostname github.com --git-protocol https --web --scopes workflow;"
                         " echo; read -p 'Press Enter to close this window.' x"])
            self._whoami()
            if not self._who:
                raise core.Problem("Sign-in was not completed.")
        self.job("Follow the steps in the black window...", fn, "Signed in.")

    @Slot()
    def signOut(self):
        def fn():
            core.run(["gh", "auth", "logout", "--hostname", "github.com"])
            self._who = ""
        self.job("Signing out...", fn, "Signed out on this PC.")

    @Slot()
    def openPackage(self):
        subprocess.Popen(["xdg-open", "https://github.com/users/%s/packages/container/rival-os/settings" % core.OWNER])

    @Slot(str, str)
    def publish(self, title, notes):
        def fn():
            self._need()
            core.publish(title, notes)
            self._reload()
            self._status = "Publishing started. Press Check progress."
        self.job("Sending to GitHub...", fn,
                 "Sent. When the build turns green, everyone gets the notification.")

    @Slot(str)
    def buildIso(self, gpu):
        def fn():
            self._need()
            core.build_iso(gpu)
            self._status = "ISO build started. Press Check progress."
        self.job("Starting the ISO build...", fn, "ISO build started.")

    @Slot()
    def progress(self):
        def fn():
            lines = []
            for label, wf in (("Update", "release.yml"), ("ISO", "build.yml"), ("Bazzite refresh", "refresh.yml")):
                try:
                    r = core.last_run(wf)
                except core.Problem:
                    r = None
                if not r:
                    lines.append("%s: nothing yet" % label)
                    continue
                word = {"success": "FINISHED", "failure": "FAILED", "cancelled": "cancelled"}.get(
                    r["conclusion"], "still building")
                lines.append("%s: %s (started %s)" % (label, word, r["createdAt"][:16].replace("T", " ") + " UTC"))
            self._status = "\n".join(lines)
            self._public = {True: "yes", False: "no", None: ""}[core.is_public()]
        self.job("Checking...", fn)

    @Slot()
    def downloadIso(self):
        def fn():
            self._need()
            where = core.download_iso()
            self._status = "ISO saved in " + where
        self.job("Downloading the ISO (several GB)...", fn, "ISO downloaded.")

    @Slot()
    def manual(self):
        def fn():
            data = core.unlock(self._pw)
            dest = Path.home() / ".CREATOR"
            dest.mkdir(exist_ok=True)
            with tarfile.open(fileobj=io.BytesIO(data), mode="r:gz") as t:
                t.extractall(dest, filter="data")
            subprocess.Popen(["xdg-open", str(dest / "CREATOR.md")])
        self.job("Opening the manual...", fn)


if __name__ == "__main__":
    start("Creator.qml", Creator(), "Rival Creator Control", "creator-control")
