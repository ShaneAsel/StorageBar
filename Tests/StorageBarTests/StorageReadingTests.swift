import XCTest
@testable import StorageBar

final class StorageReadingTests: XCTestCase {
    func testMissingCapacityNeverDrawsANaNWidth() {
        XCTAssertEqual(StorageReading(total: 0, available: 0).fraction, 0)
    }

    func testAvailableBytesStayWithinCapacity() {
        XCTAssertEqual(StorageReading(total: 10, available: -1).fraction, 1)
        XCTAssertEqual(StorageReading(total: 10, available: 11).fraction, 0)
        XCTAssertEqual(StorageReading(total: 100, available: 25).fraction, 0.75)
    }

    func testDecimalTerabyteBoundary() {
        let tb: Int64 = 1_000_000_000_000
        XCTAssertTrue(StorageReading(total: tb - 1, available: 0).label.hasSuffix(" GB used"))
        XCTAssertTrue(StorageReading(total: tb, available: 0).label.hasSuffix(" TB used"))
    }

    func testLightlyUsedTerabyteDriveKeepsTheUsedGigabytes() {
        let drive = StorageReading(total: 2_000_000_000_000, available: 1_976_000_000_000)
        let used = 24.0.formatted(.number.precision(.fractionLength(1)))
        XCTAssertTrue(drive.label.hasPrefix("\(used) GB / "), drive.label)
        XCTAssertTrue(drive.label.hasSuffix(" TB used"))
    }

    func testSmallVolumeDoesNotRoundBothAmountsToZero() {
        let drive = StorageReading(total: 32_000_000, available: 16_000_000)
        let used = 16.0.formatted(.number.precision(.fractionLength(1)))
        let total = 32.0.formatted(.number.precision(.fractionLength(1)))
        XCTAssertEqual(drive.label, "\(used) / \(total) MB used")
    }

    func testOneByteAndZeroAreDistinctOnTheSameDrive() {
        let size: Int64 = 1_000_000_000
        let empty = StorageReading(total: size, available: size)
        let oneByte = StorageReading(total: size, available: size - 1)
        XCTAssertNotEqual(empty.label, oneByte.label)
        XCTAssertTrue(oneByte.label.hasPrefix("1 B / "), oneByte.label)
    }
}
