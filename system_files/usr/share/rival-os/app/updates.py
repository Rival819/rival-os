#!/usr/bin/env python3
"""Rival OS Updates: what is new, update now, go back."""
from PySide6.QtCore import Property, Signal, Slot
import rivalcore as core
from bridge import Bridge, start

HELPER = "/usr/libexec/rival-helper"


class Updates(Bridge):
    # must be its own signal: reusing the parent's one here crashes PySide
    refreshed = Signal()

    def __init__(self):
        super().__init__()
        self.changed.connect(self.refreshed)
        self._list, self._state = [], "checking"
        self._newest, self._old = 0, False

    installed = Property("QVariant", lambda s: str(core.installed_version()), notify=refreshed)
    releases = Property("QVariantList", lambda s: s._list, notify=refreshed)
    state = Property(str, lambda s: s._state, notify=refreshed)   # checking new current offline restart

    old = Property(bool, lambda s: s._old, notify=refreshed)

    @Slot()
    def check(self):
        def fn():
            try:
                rows = core.releases()
            except Exception:
                self._state = "offline"
                raise core.Problem("Could not check for updates. Are you connected to the internet?")
            have = core.installed_version()
            # versions are too long for QML numbers, so compare here
            self._list = [{"title": r["title"], "notes": r["notes"], "date": r["date"],
                           "isNew": r["version"] > have, "isMine": r["version"] == have} for r in rows]
            self._newest = rows[0]["version"] if rows else 0
            # only the three newest releases are kept up to date with Bazzite
            self._old = len(rows) > 3 and have < rows[2]["version"]
            if self._state != "restart":
                self._state = "new" if any(r["version"] > have for r in rows) else "current"
        self.job("Checking for updates...", fn)

    @Slot()
    def update(self):
        def fn():
            self.stream(["pkexec", HELPER, "update", core.channel(self._newest)])
            self._state = "restart"
        self.job("Downloading the update. This can take a while...", fn, "Update ready. Restart to finish.")

    @Slot()
    def goBack(self):
        def fn():
            self.stream(["pkexec", HELPER, "goback"])
            self._state = "restart"
        self.job("Going back...", fn, "Done. Restart to use the previous version.")

    @Slot()
    def restart(self):
        self.job("Restarting...", lambda: core.run(["systemctl", "reboot"]))


if __name__ == "__main__":
    start("Updates.qml", Updates(), "Rival OS Updates")
