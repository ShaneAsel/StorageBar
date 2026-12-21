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
}
