import Foundation

struct StorageReading: Sendable {
    let total: Int64
    let available: Int64

    init(total: Int64, available: Int64) {
        self.total = max(0, total)
        self.available = min(max(0, available), self.total)
    }

    var used: Int64 { total - available }
    var fraction: Double { total > 0 ? Double(used) / Double(total) : 0 }
    var label: String {
        let usesTerabytes = total >= 1_000_000_000_000
        let divisor: Double = usesTerabytes ? 1_000_000_000_000 : 1_000_000_000
        let unit = usesTerabytes ? "TB" : "GB"
        let usedCapacity = Double(used) / divisor
        let totalCapacity = Double(total) / divisor
        return "\(usedCapacity.formatted(.number.precision(.fractionLength(1)))) / \(totalCapacity.formatted(.number.precision(.fractionLength(1)))) \(unit) used"
    }

    static func read(volume: URL) throws -> StorageReading {
        let values = try volume.resourceValues(forKeys: [
            .volumeTotalCapacityKey, .volumeAvailableCapacityKey
        ])
        guard let total = values.volumeTotalCapacity, total > 0,
              let available = values.volumeAvailableCapacity else {
            throw CocoaError(.fileReadUnknown)
        }
        return StorageReading(total: Int64(total), available: Int64(available))
    }
}

struct StorageDrive: Identifiable, Sendable {
    let id: String
    let name: String
    let isStartup: Bool
    let reading: StorageReading?

    static func readAll() -> [StorageDrive] {
        let startup = URL(fileURLWithPath: "/System/Volumes/Data", isDirectory: true)
        let mounted = FileManager.default.mountedVolumeURLs(
            includingResourceValuesForKeys: [.volumeNameKey], options: []
        ) ?? []
        // Finder-mounted drives live under /Volumes. Omit macOS helper and simulator volumes.
        let connected = mounted.filter { $0.path.hasPrefix("/Volumes/") }
            .sorted { $0.lastPathComponent.localizedStandardCompare($1.lastPathComponent) == .orderedAscending }
        return ([startup] + connected).map { volume in
            let isStartup = volume == startup
            let name = (try? volume.resourceValues(forKeys: [.volumeNameKey]))?.volumeName
            return StorageDrive(
                id: volume.path,
                name: isStartup ? "Mac Storage" : (name ?? volume.lastPathComponent),
                isStartup: isStartup,
                reading: try? StorageReading.read(volume: volume)
            )
        }
    }
}
