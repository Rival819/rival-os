# Rival OS  (by RivalScriptz)
Version 0.1. Not yet build-tested.

## Make the ISO (free, on GitHub)
1. Create a free account on github.com, then a new **public** repository named `rival-os`.
2. Upload everything inside this folder, including the hidden `.github` folder
   (on the upload page, drag the folder contents; on Windows turn on "Hidden items" first).
3. Open the **Actions** tab > **Build Rival OS ISO** > **Run workflow** > pick your graphics card.
4. Wait (roughly 30-60+ min). Download **RivalOS-ISO** at the bottom of the finished run and unzip it.
5. If it fails, copy the red error text and send it to Claude.

## Or make the ISO on your own PC (no GitHub)
Needs about 80 GB free and good internet.
Windows: open PowerShell as administrator, run `wsl --install -d Ubuntu`, restart if asked, open Ubuntu, then:

    sudo apt update && sudo apt install -y podman unzip
    cp /mnt/c/Users/YOUR_NAME/Downloads/Rival-OS.zip ~ && cd ~ && unzip -o Rival-OS.zip && cd rival-os
    ./make-iso.sh nvidia        # or: ./make-iso.sh amd
    cp RivalOS.iso /mnt/c/Users/YOUR_NAME/Downloads/

On Linux, install podman and run `./make-iso.sh` from this folder.

## Put it on USB
Use Fedora Media Writer, Ventoy or Rufus (DD mode). USB stick of 16 GB or more.
Boot from it and install. **Back up first. The installer can erase drives: pick the right disk.**
To run Rival OS "from USB", install it ONTO a fast external SSD (select that drive as the target).
Secure Boot: Bazzite's key may need enrolling (password `universalblue`), or turn Secure Boot off.

## First login
A setup window installs OBS, GE-Proton, Visual C++ and DirectX files (needs internet).
