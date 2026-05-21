//
//  LocationServiceTests.swift
//  CoffeeNyamTests
//
//  Created by Zaitsev Vladislav on 16.05.2026.
//

import XCTest
import CoreLocation
@testable import CoffeeNyam

final class LocationServiceTests: XCTestCase {
    func test_requestCurrentLocation_returnsFreshCachedLocation() {
        let cachedLocation = CLLocation(
            coordinate: CLLocationCoordinate2D(latitude: 55.75, longitude: 37.62),
            altitude: 0,
            horizontalAccuracy: 10,
            verticalAccuracy: 10,
            timestamp: Date()
        )
        let locationManager = LocationManagerSpy(
            location: cachedLocation,
            authorizationStatus: .denied
        )
        let sut = LocationService(locationManager: locationManager)
        var receivedLocation: CLLocation?

        sut.requestCurrentLocation { location in
            receivedLocation = location
        }

        XCTAssertTrue(receivedLocation === cachedLocation)
        XCTAssertEqual(locationManager.requestWhenInUseAuthorizationCallCount, 0)
        XCTAssertEqual(locationManager.requestLocationCallCount, 0)
    }

    func test_requestCurrentLocation_requestsAuthorizationWhenNotDetermined() {
        let locationManager = LocationManagerSpy(authorizationStatus: .notDetermined)
        let sut = LocationService(locationManager: locationManager)
        var didCallCompletion = false

        sut.requestCurrentLocation { _ in
            didCallCompletion = true
        }

        XCTAssertEqual(locationManager.requestWhenInUseAuthorizationCallCount, 1)
        XCTAssertEqual(locationManager.requestLocationCallCount, 0)
        XCTAssertFalse(didCallCompletion)
    }

    func test_requestCurrentLocation_returnsNilWhenDenied() {
        let locationManager = LocationManagerSpy(authorizationStatus: .denied)
        let sut = LocationService(locationManager: locationManager)
        var receivedLocation: CLLocation? = CLLocation(latitude: 1, longitude: 1)

        sut.requestCurrentLocation { location in
            receivedLocation = location
        }

        XCTAssertNil(receivedLocation)
        XCTAssertEqual(locationManager.requestWhenInUseAuthorizationCallCount, 0)
        XCTAssertEqual(locationManager.requestLocationCallCount, 0)
    }

    func test_didUpdateLocations_returnsLastLocation() {
        let locationManager = LocationManagerSpy(authorizationStatus: .authorizedWhenInUse)
        let sut = LocationService(locationManager: locationManager)
        let firstLocation = CLLocation(latitude: 10, longitude: 20)
        let lastLocation = CLLocation(latitude: 30, longitude: 40)
        var receivedLocation: CLLocation?

        sut.requestCurrentLocation { location in
            receivedLocation = location
        }
        locationManager.simulateUpdateLocations([firstLocation, lastLocation])

        XCTAssertEqual(locationManager.requestLocationCallCount, 1)
        XCTAssertTrue(receivedLocation === lastLocation)
    }

    func test_didFailWithError_returnsNil() {
        let locationManager = LocationManagerSpy(authorizationStatus: .authorizedWhenInUse)
        let sut = LocationService(locationManager: locationManager)
        var receivedLocation: CLLocation? = CLLocation(latitude: 1, longitude: 1)

        sut.requestCurrentLocation { location in
            receivedLocation = location
        }
        locationManager.simulateFailure(CancellationError())

        XCTAssertNil(receivedLocation)
    }
}

private final class LocationManagerSpy: LocationManaging {
    weak var delegate: LocationManagingDelegate?
    var desiredAccuracy: CLLocationAccuracy = 0
    var location: CLLocation?
    var authorizationStatus: CLAuthorizationStatus

    private(set) var requestWhenInUseAuthorizationCallCount = 0
    private(set) var requestLocationCallCount = 0

    init(
        location: CLLocation? = nil,
        authorizationStatus: CLAuthorizationStatus
    ) {
        self.location = location
        self.authorizationStatus = authorizationStatus
    }

    func requestWhenInUseAuthorization() {
        requestWhenInUseAuthorizationCallCount += 1
    }

    func requestLocation() {
        requestLocationCallCount += 1
    }

    func simulateAuthorizationChange(_ authorizationStatus: CLAuthorizationStatus) {
        self.authorizationStatus = authorizationStatus
        delegate?.locationManagerDidChangeAuthorization(self)
    }

    func simulateUpdateLocations(_ locations: [CLLocation]) {
        delegate?.locationManager(self, didUpdateLocations: locations)
    }

    func simulateFailure(_ error: Error) {
        delegate?.locationManager(self, didFailWithError: error)
    }
}
