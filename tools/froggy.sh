#!/bin/bash
# Opens the game on a Mac under its own name:   tools/froggy.sh . [arguments of the game]
# macOS takes the name in the Dock and the menu bar from the app that runs, so this runs a copy of love.app with the
# name and icon changed. The copy is made the first time, and again when LÖVE, the icon or this script changes.
NAME=froggy
love=/Applications/love.app
icon="$(dirname "$0")/../sprites/icon.png"
app="$HOME/Library/Caches/$NAME/$NAME.app"
run="$app/Contents/MacOS/$NAME"

build() {
  local tmp plist
  mkdir -p "$(dirname "$app")" && tmp=$(mktemp -d "$(dirname "$app")/new.XXXXXX") || return 1
  plist="$tmp/$NAME.app/Contents/Info.plist"
  cp -R "$love" "$tmp/$NAME.app" &&
    mv "$tmp/$NAME.app/Contents/MacOS/love" "$tmp/$NAME.app/Contents/MacOS/$NAME" &&
    sips -s format icns "$icon" --out "$tmp/$NAME.app/Contents/Resources/$NAME.icns" &&
    plutil -replace CFBundleName -string "$NAME" "$plist" &&
    plutil -replace CFBundleDisplayName -string "$NAME" "$plist" &&
    plutil -replace CFBundleExecutable -string "$NAME" "$plist" &&
    plutil -replace CFBundleIdentifier -string "local.$NAME" "$plist" &&
    plutil -replace CFBundleIconFile -string "$NAME" "$plist" &&
    plutil -remove CFBundleIconName "$plist" &&
    plutil -remove CFBundleDocumentTypes "$plist" && # or .love files could open with the copy
    plutil -remove UTExportedTypeDeclarations "$plist" &&
    xattr -cr "$tmp/$NAME.app" &&
    codesign --force --deep --sign - "$tmp/$NAME.app" && # macOS doesn't run an app changed after it was signed
    touch "$tmp/$NAME.app/Contents/MacOS/$NAME" &&
    rm -rf "$app" && mv "$tmp/$NAME.app" "$app"
  local ok=$?
  rm -rf "$tmp"
  return $ok
}

if [ ! -x "$run" ] || [ "$love/Contents/Info.plist" -nt "$run" ] || [ "$icon" -nt "$run" ] || [ "$0" -nt "$run" ]; then
  if ! log=$(build 2>&1); then
    echo "Could not make $NAME.app, so the game opens as LÖVE: $log" >&2
    run="$love/Contents/MacOS/love"
  fi
fi
exec "$run" "$@"
