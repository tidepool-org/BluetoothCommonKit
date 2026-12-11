//
//  ACDataSendErrorTests.swift
//  BluetoothCommonKitTests
//
//  Created by Nathaniel Hamming on 2026-12-11.
//  Copyright © 2026 Tidepool Project. All rights reserved.
//

import XCTest
import CoreBluetooth
@testable import BluetoothCommonKit

/// A segment write that fails is a failed request: a missing acknowledgement is a procedure
/// timeout (the peripheral may still have taken the write), never a success.
class ACDataSendErrorTests: XCTestCase {

    private func makeHandler() -> ACDataDataHandler {
        ACDataDataHandler(securityManager: SecurityManager(), maxRequestSize: 19)
    }

    func testTimeoutIsProcedureTimeout() {
        XCTAssertEqual(makeHandler().commError(for: PeripheralManagerError.timeout), .procedureTimeout)
    }

    func testNotReadyIsDeviceNotReady() {
        XCTAssertEqual(makeHandler().commError(for: PeripheralManagerError.notReady), .deviceNotReady)
    }

    func testUnlistedATTErrorIsCommandFailed() {
        let attError = CBATTError(.writeNotPermitted)
        let error = makeHandler().commError(for: PeripheralManagerError.cbPeripheralError(attError))
        guard case .commandFailed = error else {
            return XCTFail("expected commandFailed, got \(error)")
        }
    }

    func testProcedureAlreadyInProgressIsReported() {
        let attError = CBATTError(CBATTError.Code.procedureAlreadyInProgress)
        XCTAssertEqual(makeHandler().commError(for: PeripheralManagerError.cbPeripheralError(attError)), .procedureInProgress)
    }

    func testUnknownCharacteristicIsCommandFailed() {
        let error = makeHandler().commError(for: PeripheralManagerError.unknownCharacteristic)
        guard case .commandFailed = error else {
            return XCTFail("expected commandFailed, got \(error)")
        }
    }
}
