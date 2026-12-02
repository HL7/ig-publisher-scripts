#!/bin/bash

# _fhirbuild-install.sh: on Linux and macOS, associates .fhirbuild and .fhirbuildonce files with _fhirbuild.sh,
# for the current user (no admin rights). Optional: _fhirbuild.sh also works without it, from a terminal.
#   _fhirbuild-install.sh [install] [path of _fhirbuild.sh]   default: the _fhirbuild.sh next to this script
#   _fhirbuild-install.sh uninstall
# Opening a .fhirbuild file then runs _fhirbuild.sh in a terminal on the folder of that file, with the menu;
# a .fhirbuildonce file runs the build directly. Run install again after moving _fhirbuild.sh.
#   Linux: MIME types and a desktop entry in ~/.local/share
#   macOS: a small AppleScript app, ~/Applications/FHIR IG build.app, as macOS sends opened files to an app,
#          not to a script

set -e

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
app_name="FHIR IG build"
app_id="org.hl7.fhir.igbuild"
mac_app="$HOME/Applications/${app_name}.app"
lsregister="/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister"


function install_linux() {
  local data="${XDG_DATA_HOME:-$HOME/.local/share}"
  mkdir -p "$data/mime/packages" "$data/applications"
  cat > "$data/mime/packages/${app_id}.xml" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<mime-info xmlns="http://www.freedesktop.org/standards/shared-mime-info">
  <mime-type type="application/x-fhirbuild">
    <comment>FHIR IG build</comment>
    <glob pattern="*.fhirbuild"/>
  </mime-type>
  <mime-type type="application/x-fhirbuildonce">
    <comment>FHIR IG build (once)</comment>
    <glob pattern="*.fhirbuildonce"/>
  </mime-type>
</mime-info>
EOF
  # Quoting rules of desktop entries: escape \ " ` $ inside the double quotes
  local exec_path
  exec_path=$(printf '%s' "$target" | sed -e 's/[\\"`$]/\\&/g')
  cat > "$data/applications/${app_id}.desktop" <<EOF
[Desktop Entry]
Type=Application
Name=${app_name}
Comment=Runs the FHIR IG Publisher on the folder of the file
Exec="${exec_path}" %f
Terminal=true
NoDisplay=true
MimeType=application/x-fhirbuild;application/x-fhirbuildonce;
EOF
  update-mime-database "$data/mime" > /dev/null 2>&1 || echo "Warning: update-mime-database failed or is not installed"
  if command -v update-desktop-database > /dev/null 2>&1; then
    update-desktop-database "$data/applications" > /dev/null 2>&1 || true
  fi
  if command -v xdg-mime > /dev/null 2>&1; then
    xdg-mime default "${app_id}.desktop" application/x-fhirbuild application/x-fhirbuildonce
  elif command -v gio > /dev/null 2>&1; then
    gio mime application/x-fhirbuild "${app_id}.desktop" > /dev/null
    gio mime application/x-fhirbuildonce "${app_id}.desktop" > /dev/null
  else
    echo "Warning: neither xdg-mime nor gio is installed, so ${app_name} may not be the default for these files"
  fi
}

function uninstall_linux() {
  local data="${XDG_DATA_HOME:-$HOME/.local/share}"
  local config="${XDG_CONFIG_HOME:-$HOME/.config}"
  rm -f "$data/mime/packages/${app_id}.xml" "$data/applications/${app_id}.desktop"
  update-mime-database "$data/mime" > /dev/null 2>&1 || true
  if command -v update-desktop-database > /dev/null 2>&1; then
    update-desktop-database "$data/applications" > /dev/null 2>&1 || true
  fi
  # Default set by xdg-mime
  for list in "$config/mimeapps.list" "$data/applications/mimeapps.list"; do
    if [ -f "$list" ]; then
      sed -i -e '/^application\/x-fhirbuild\(once\)\?=/d' "$list"
    fi
  done
}

function install_mac() {
  local tmp script_literal
  tmp="$(mktemp -d)"
  # AppleScript string literal: escape \ and "
  script_literal=$(printf '%s' "$target" | sed -e 's/[\\"]/\\&/g')
  cat > "$tmp/app.applescript" <<EOF
on open theFiles
  repeat with f in theFiles
    tell application "Terminal"
      activate
      do script (quoted form of "${script_literal}") & " " & (quoted form of POSIX path of f)
    end tell
  end repeat
end open

on run
  display dialog "Open a .fhirbuild or .fhirbuildonce file to build the IG in its folder." buttons {"OK"} default button 1
end run
EOF
  rm -rf "$mac_app"
  mkdir -p "$(dirname "$mac_app")"
  osacompile -o "$mac_app" "$tmp/app.applescript"
  rm -rf "$tmp"

  local plist="$mac_app/Contents/Info.plist"
  plutil -replace CFBundleIdentifier -string "$app_id" "$plist"
  plutil -replace UTExportedTypeDeclarations -json '[
    {"UTTypeIdentifier": "org.hl7.fhir.fhirbuild", "UTTypeDescription": "FHIR IG build",
     "UTTypeConformsTo": ["public.data"], "UTTypeTagSpecification": {"public.filename-extension": ["fhirbuild"]}},
    {"UTTypeIdentifier": "org.hl7.fhir.fhirbuildonce", "UTTypeDescription": "FHIR IG build (once)",
     "UTTypeConformsTo": ["public.data"], "UTTypeTagSpecification": {"public.filename-extension": ["fhirbuildonce"]}}
  ]' "$plist"
  plutil -replace CFBundleDocumentTypes -json '[
    {"CFBundleTypeName": "FHIR IG build", "CFBundleTypeRole": "Viewer", "LSHandlerRank": "Owner",
     "LSItemContentTypes": ["org.hl7.fhir.fhirbuild", "org.hl7.fhir.fhirbuildonce"]}
  ]' "$plist"
  # Changing Info.plist invalidates the signature that osacompile made
  codesign --force --sign - "$mac_app" > /dev/null 2>&1 || true
  "$lsregister" -f "$mac_app"
  echo "Created ${mac_app}. The first time, macOS asks whether \"${app_name}\" may control Terminal."
}

function uninstall_mac() {
  if [ -d "$mac_app" ]; then
    "$lsregister" -u "$mac_app" > /dev/null 2>&1 || true
    rm -rf "$mac_app"
  fi
}


system="$(uname -s)"
if [ "$system" != "Linux" ] && [ "$system" != "Darwin" ]; then
  echo "This script is for Linux and macOS. On Windows, run: _fhirbuild.bat install"
  exit 1
fi

case "${1:-install}" in
  install)
    target="${2:-${script_dir}/_fhirbuild.sh}"
    if [ ! -f "$target" ]; then
      echo "_fhirbuild.sh was not found at ${target}. Give its path: $0 install <path of _fhirbuild.sh>"
      exit 1
    fi
    target="$(cd "$(dirname "$target")" && pwd)/$(basename "$target")"
    chmod +x "$target"
    if [ "$system" = "Darwin" ]; then install_mac; else install_linux; fi
    echo "Opening a .fhirbuild file now runs ${target} in a terminal, in the folder that contains the file."
    echo "Opening a .fhirbuildonce file runs the build directly, without the menu."
    echo "If you move _fhirbuild.sh, run install again."
    ;;
  uninstall)
    if [ "$system" = "Darwin" ]; then uninstall_mac; else uninstall_linux; fi
    echo "Removed the .fhirbuild and .fhirbuildonce associations. _fhirbuild.sh and the publisher are not touched."
    ;;
  *)
    echo "Usage: $0 [install [path of _fhirbuild.sh] | uninstall]"
    exit 1
    ;;
esac
