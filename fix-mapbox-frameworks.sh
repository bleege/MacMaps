#!/bin/sh
# Mapbox's Catalyst zips ship real directories where a macOS framework needs symlinks, so the app can't be signed.
# shortcut: patches the embedded copies, delete once Mapbox ships proper symlinks.
set -e
for name in MapboxCommon MapboxCoreMaps; do
  framework="$TARGET_BUILD_DIR/$FRAMEWORKS_FOLDER_PATH/$name.framework"
  [ -d "$framework" ] || { echo "error: $framework is not embedded yet"; exit 1; }
  if [ ! -L "$framework/Versions/Current" ]; then
    rm -rf "$framework/Versions/Current"
    ln -s A "$framework/Versions/Current"
    for item in "$framework"/*; do
      item=$(basename "$item")
      [ "$item" = Versions ] && continue
      rm -rf "${framework:?}/$item"
      ln -s "Versions/Current/$item" "$framework/$item"
    done
  fi
  codesign --force --sign "${EXPANDED_CODE_SIGN_IDENTITY:--}" "$framework"
done
