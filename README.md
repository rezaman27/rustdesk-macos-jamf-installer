# RustDesk macOS Jamf Installer

A simple, reliable **silent installer** for RustDesk on macOS — designed for
Jamf Pro and other MDM tools.

This script:

✅ Detects CPU architecture (Intel / Apple Silicon)  
✅ Downloads the correct RustDesk DMG  
✅ Installs or upgrades only when needed  
✅ Cleans up DMG + mount points  
✅ Works great in automated deployment environments  

---

## How It Works

The script:

1️⃣ Detects whether the Mac is **Intel (`x86_64`)** or **Apple Silicon (`arm64`)**  
2️⃣ Selects the correct RustDesk download URL  
3️⃣ Checks the currently installed version (if any)  
4️⃣ Installs or upgrades RustDesk silently into `/Applications`  
5️⃣ Cleans up temporary files and unmounts the DMG

If RustDesk is already the target version, the script exits safely.

---

## Usage (Manual)

Download and run:

```bash
sudo bash install_rustdesk.sh
