# StorageBar

Click the drive in the Mac menu bar to see how much room is left on the startup disk and connected drives. Removable and network volumes appear as they mount. The list refreshes every three seconds while the menu is open.

## Build and run

Use Xcode 26 or newer to build. The app runs on macOS 13 and later.

```sh
swift test
./build.sh
open dist/StorageBar.app
```

The script builds a locally signed app with no Dock icon. To keep it installed, copy the app to Applications.

## What the numbers mean

Used space is total capacity minus the free space reported by macOS. It includes purgeable space, so it can differ from System Settings. Used space and total capacity each use decimal units. A drive with 24 GB used out of 2 TB reads “24.0 GB / 2.0 TB used”. When both amounts use the same unit, it appears only once. The bars turn amber at 75% and red at 90%.

[StorageReading](Sources/StorageBar/StorageReading.swift) reads volume metadata off the UI thread. It does not index files. If a drive stops responding, the row reports that its storage is unavailable.
