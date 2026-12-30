"""Logic behind "Rival OS Updates" and "Creator Control" (no GUI in here)."""
import json, os, shutil, subprocess, time, urllib.error, urllib.request, zipfile
from pathlib import Path

REPO = "Rival819/rival-os"
OWNER = "Rival819"
IMAGE = "ghcr.io/rival819/rival-os"
SHARE = Path(os.environ.get("RIVAL_SHARE", "/usr/share/rival-os"))
HOME = Path(os.environ.get("HOME") or "/nonexistent")
WORK = HOME / ".local/share/rival-creator"
STAGE = WORK / "change"          # files loaded but not published yet
CLONE = WORK / "repo"
LOCAL_ENC = HOME / ".CREATOR/creator.enc"
LABEL = WORK / "label"           # names of the loaded files, shown in the history
HISTORY = Path(os.environ.get("RIVAL_ROOT", "/")) / "var/lib/rival-test"
API = os.environ.get("RIVAL_API", "https://api.github.com")
ALLOWED = ("system_files/", "build_files/", "disk_config/")


class Problem(Exception):
    """Something the person should read, in plain words."""


def run(args, input=None, env=None, cwd=None):
    p = subprocess.run(args, input=input, capture_output=True, cwd=cwd,
                       env={**os.environ, **(env or {})}, text=not isinstance(input, bytes))
    if p.returncode:
        err = p.stderr if isinstance(p.stderr, str) else p.stderr.decode(errors="replace")
        raise Problem(err.strip() or "%s failed" % args[0])
    return p.stdout


# ---------------------------------------------------------------- versions
def installed_version():
    try:
        return int((SHARE / "version").read_text().strip())
    except (OSError, ValueError):
        return 0


def releases():
    """Published updates, newest first: [{version, title, notes, date}]."""
    req = urllib.request.Request("%s/repos/%s/releases?per_page=20" % (API, REPO),
                                 headers={"Accept": "application/vnd.github+json", "User-Agent": "rival-os"})
    with urllib.request.urlopen(req, timeout=20) as r:
        data = json.load(r)
    out = []
    for rel in data:
        tag = rel.get("tag_name", "")
        if rel.get("draft") or not (tag.startswith("v") and tag[1:].isdigit()):
            continue
        out.append({"version": int(tag[1:]), "title": rel.get("name") or tag,
                    "notes": rel.get("body") or "", "date": (rel.get("published_at") or "")[:10]})
    return sorted(out, key=lambda x: -x["version"])


def channel(version):
    """The image for one release, matching this PC's graphics build.
    It is rebuilt on new Bazzite versions, so automatic updates keep working while the features stay put."""
    try:
        base = (SHARE / "base").read_text()
    except OSError:
        base = ""
    return "%s:r%d-%s" % (IMAGE, version, "nvidia" if "nvidia" in base else "amd")


# ---------------------------------------------------------------- password
def enc_file():
    return LOCAL_ENC if LOCAL_ENC.exists() else SHARE / "creator.enc"


def _openssl(extra, password, data):
    return subprocess_bytes(["openssl", "enc", "-aes-256-cbc", "-pbkdf2", "-iter", "600000",
                             "-pass", "env:RPW"] + extra, data, {"RPW": password})


def subprocess_bytes(args, data, env):
    p = subprocess.run(args, input=data, capture_output=True, env={**os.environ, **env})
    if p.returncode:
        raise Problem(p.stderr.decode(errors="replace").strip())
    return p.stdout


def unlock(password):
    """Returns the decrypted creator manual (tar.gz bytes) or raises."""
    try:
        data = _openssl(["-d"], password, enc_file().read_bytes())
    except Problem:
        data = b""
    if data[:2] != b"\x1f\x8b":
        raise Problem("Wrong password.")
    return data


def change_password(old, new, again):
    if new != again:
        raise Problem("The two new passwords are not the same.")
    if len(new) < 8:
        raise Problem("Use at least 8 characters.")
    plain = unlock(old)
    sealed = _openssl(["-salt"], new, plain)
    if _openssl(["-d"], new, sealed) != plain:
        raise Problem("Could not verify the new password. Nothing was changed.")
    LOCAL_ENC.parent.mkdir(parents=True, exist_ok=True)
    tmp = LOCAL_ENC.with_suffix(".new")
    tmp.write_bytes(sealed)
    tmp.replace(LOCAL_ENC)


# ---------------------------------------------------------------- changes
def staged():
    if not STAGE.exists():
        return []
    return sorted(str(p.relative_to(STAGE)) for p in STAGE.rglob("*") if p.is_file())


def load(path):
    """Add a zip from Claude (repo layout), or a single .sh script, to the pending change."""
    path = Path(path)
    items = {}
    if path.suffix == ".zip":
        try:
            with zipfile.ZipFile(path) as z:
                for info in z.infolist():
                    if info.is_dir():
                        continue
                    name = info.filename
                    link = (info.external_attr >> 28) == 0xA
                    if not name.startswith(ALLOWED) or ".." in name.split("/") or link:
                        raise Problem("Refused: %s is not a normal Rival OS file." % name)
                    items[name] = z.read(info)
        except (OSError, zipfile.BadZipFile):
            raise Problem("That zip file cannot be opened.")
    elif path.suffix == ".sh":
        items["build_files/mods/90-%s" % path.name.replace(" ", "-")] = path.read_bytes()
    else:
        raise Problem("Choose a .zip or .sh file.")
    if not items:
        raise Problem("There is nothing in that file.")
    for name, data in items.items():
        dest = STAGE / name
        dest.parent.mkdir(parents=True, exist_ok=True)
        dest.write_bytes(data)
    LABEL.write_text(", ".join(filter(None, [label(), path.stem])))
    return sorted(items)


def label():
    try:
        return LABEL.read_text().strip()
    except OSError:
        return ""


def clear():
    shutil.rmtree(STAGE, ignore_errors=True)
    LABEL.unlink(missing_ok=True)


def history():
    """Changes that were tested on this PC and not reverted, newest first."""
    out = []
    for f in HISTORY.glob("[0-9]*/info.json"):
        try:
            d = json.loads(f.read_text())
            out.append({"id": d["id"], "name": d["name"], "date": d["date"]})
        except (OSError, ValueError, KeyError):
            pass
    return sorted(out, key=lambda x: x["id"], reverse=True)


def not_testable(files):
    """Parts that only show on a fresh install or a new ISO."""
    later = ("disk_config/", "system_files/etc/skel/", "system_files/usr/share/rival-os/layout.js",
             "system_files/usr/bin/rival-firstboot", "build_files/build.sh",
             "system_files/usr/share/rival-os/workflows/")
    return [f for f in files if f.startswith(later)]


def review():
    out = []
    for name in staged():
        data = (STAGE / name).read_bytes()
        out.append("==== %s ====" % name)
        try:
            out.append(data.decode()[:6000])
        except UnicodeDecodeError:
            out.append("(picture or other binary file, %d KB)" % (len(data) // 1024 + 1))
    return "\n".join(out)


# ---------------------------------------------------------------- GitHub
def signed_in_as():
    try:
        return run(["gh", "api", "user", "-q", ".login"]).strip()
    except (Problem, OSError):
        return ""


def need_owner():
    who = signed_in_as()
    if not who:
        raise Problem("Sign in to GitHub first.")
    if who.lower() != OWNER.lower():
        raise Problem("Signed in as %s. Only %s can publish." % (who, OWNER))


def is_public():
    """Can other PCs download updates? None = could not tell."""
    try:
        with urllib.request.urlopen("https://ghcr.io/token?scope=repository:%s:pull" % REPO.lower(), timeout=15) as r:
            token = json.load(r)["token"]
        req = urllib.request.Request("https://ghcr.io/v2/%s/tags/list" % REPO.lower(),
                                     headers={"Authorization": "Bearer " + token})
        urllib.request.urlopen(req, timeout=15).close()
        return True
    except urllib.error.HTTPError as e:
        return False if e.code in (401, 403, 404) else None
    except Exception:
        return None


def git(*args):
    return run(["git", "-C", str(CLONE)] + list(args))


def sync_repo():
    run(["gh", "auth", "setup-git"])
    if not (CLONE / ".git").exists():
        shutil.rmtree(CLONE, ignore_errors=True)
        CLONE.parent.mkdir(parents=True, exist_ok=True)
        run(["gh", "repo", "clone", REPO, str(CLONE)])
    git("fetch", "origin", "main")
    git("checkout", "-q", "-f", "-B", "main", "origin/main")
    git("clean", "-qfd")


def push_change(message):
    """Copy the pending change (and password file, build recipes) into the repo and push."""
    sync_repo()
    for name in staged():
        dest = CLONE / name
        dest.parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(STAGE / name, dest)
        if name.startswith(("system_files/usr/bin/", "system_files/usr/libexec/")):
            dest.chmod(0o755)
    if LOCAL_ENC.exists():
        shutil.copyfile(LOCAL_ENC, CLONE / "creator.enc")
    # the build recipes travel inside system_files; put them where GitHub runs them
    recipes = CLONE / "system_files/usr/share/rival-os/workflows"
    if not recipes.is_dir():
        recipes = SHARE / "workflows"
    (CLONE / ".github/workflows").mkdir(parents=True, exist_ok=True)
    for f in recipes.glob("*.yml"):
        shutil.copyfile(f, CLONE / ".github/workflows" / f.name)
    git("add", "-A")
    if git("status", "--porcelain").strip():
        uid = run(["gh", "api", "user", "-q", ".id"]).strip()
        git("-c", "user.name=RivalScriptz", "-c", "user.email=%s+%s@users.noreply.github.com" % (uid, OWNER),
            "commit", "-qm", message)
        git("push", "-q", "origin", "main")


def start_workflow(name, inputs, tries=6, wait=5):
    for i in range(tries):
        try:
            run(["gh", "workflow", "run", name, "-R", REPO, "--ref", "main", "--json"], input=json.dumps(inputs))
            return
        except Problem:
            if i == tries - 1:
                raise
            time.sleep(wait)     # GitHub needs a moment to notice a brand new recipe


def publish(title, notes):
    title, notes = title.strip(), notes.strip()
    if not title or not notes:
        raise Problem("Write a title and say what the update does.")
    need_owner()
    push_change("Update: " + title)
    start_workflow("release.yml", {"title": title, "notes": notes})
    clear()


def build_iso(gpu):
    need_owner()
    if staged():
        raise Problem("Publish or clear the loaded change first, so the ISO matches what you released.")
    if not releases():
        raise Problem("Publish your first update before building an ISO.")
    push_change("Prepare ISO")
    start_workflow("build.yml", {"gpu": gpu})


def last_run(workflow):
    rows = json.loads(run(["gh", "run", "list", "-R", REPO, "--workflow", workflow, "--limit", "1",
                           "--json", "databaseId,status,conclusion,createdAt,displayTitle"]) or "[]")
    return rows[0] if rows else None


def download_iso():
    r = last_run("build.yml")
    if not r or r["conclusion"] != "success":
        raise Problem("The newest ISO build has not finished successfully yet.")
    dest = HOME / "Downloads" / ("RivalOS-ISO-%s" % r["databaseId"])
    run(["gh", "run", "download", str(r["databaseId"]), "-R", REPO, "-n", "RivalOS-ISO", "-D", str(dest)])
    return str(dest)
