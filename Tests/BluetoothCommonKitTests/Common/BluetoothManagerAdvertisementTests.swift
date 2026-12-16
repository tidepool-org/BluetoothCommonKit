//
//  BluetoothManagerAdvertisementTests.swift
//  BluetoothCommonKit
//
//  Created by Nathaniel Hamming on 2025-12-15.
//  Copyright © 2025 Tidepool Project. All rights reserved.
//

import XCTest
import CoreBluetooth
@testable import BluetoothCommonKit

class BluetoothManagerAdvertisementTests: XCTestCase {

    private let manufacturerData = Data([0x01, 0x02, 0x03])

    func testRepeatWithOnlyPerPacketEntriesChangedIsEqual() {
        let first = BluetoothManager.reportableAdvertisement([
            CBAdvertisementDataManufacturerDataKey: manufacturerData,
            CBAdvertisementDataIsConnectable: NSNumber(value: true),
            "kCBAdvDataTimestamp": NSNumber(value: 1_000.0),
            "kCBAdvDataRxPrimaryPHY": NSNumber(value: 1),
        ])
        let repeated = BluetoothManager.reportableAdvertisement([
            CBAdvertisementDataManufacturerDataKey: manufacturerData,
            CBAdvertisementDataIsConnectable: NSNumber(value: true),
            "kCBAdvDataTimestamp": NSNumber(value: 1_001.5),
            "kCBAdvDataRxPrimaryPHY": NSNumber(value: 2),
        ])

        XCTAssertEqual(first, repeated)
    }

    func testChangedManufacturerDataIsNotEqual() {
        let onDock = BluetoothManager.reportableAdvertisement([
            CBAdvertisementDataManufacturerDataKey: manufacturerData,
        ])
        let offDock = BluetoothManager.reportableAdvertisement([
            CBAdvertisementDataManufacturerDataKey: Data([0x01, 0x02, 0x04]),
        ])

        XCTAssertNotEqual(onDock, offDock)
    }

    func testChangedNameServiceDataAndServiceUUIDsAreNotEqual() {
        let base: [String: Any] = [
            CBAdvertisementDataLocalNameKey: "Pump",
            CBAdvertisementDataServiceDataKey: [CBUUID(string: "180A"): Data([0x00])],
            CBAdvertisementDataServiceUUIDsKey: [CBUUID(string: "180A")],
        ]
        let reference = BluetoothManager.reportableAdvertisement(base)

        var renamed = base
        renamed[CBAdvertisementDataLocalNameKey] = "Other"
        XCTAssertNotEqual(reference, BluetoothManager.reportableAdvertisement(renamed))

        var newServiceData = base
        newServiceData[CBAdvertisementDataServiceDataKey] = [CBUUID(string: "180A"): Data([0x01])]
        XCTAssertNotEqual(reference, BluetoothManager.reportableAdvertisement(newServiceData))

        var newServices = base
        newServices[CBAdvertisementDataServiceUUIDsKey] = [CBUUID(string: "180A"), CBUUID(string: "180F")]
        XCTAssertNotEqual(reference, BluetoothManager.reportableAdvertisement(newServices))
    }

    func testMissingFieldDiffersFromPresentField() {
        let withName = BluetoothManager.reportableAdvertisement([CBAdvertisementDataLocalNameKey: "Pump"])
        let withoutName = BluetoothManager.reportableAdvertisement([:])

        XCTAssertNotEqual(withName, withoutName)
    }
}
