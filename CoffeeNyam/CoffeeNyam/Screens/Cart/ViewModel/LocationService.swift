//
//  LocationService.swift
//  CoffeeNyam
//
//  Created by Zaitsev Vladislav on 21.03.2026.
//

import CoreLocation

protocol LocationServiceProtocol: AnyObject {
    func requestCurrentLocation(completion: @escaping (CLLocation?) -> Void)
}

protocol LocationManaging: AnyObject {
    var delegate: LocationManagingDelegate? { get set }
    var desiredAccuracy: CLLocationAccuracy { get set }
    var location: CLLocation? { get }
    var authorizationStatus: CLAuthorizationStatus { get }

    func requestWhenInUseAuthorization()
    func requestLocation()
}

protocol LocationManagingDelegate: AnyObject {
    func locationManagerDidChangeAuthorization(_ manager: LocationManaging)
    func locationManager(_ manager: LocationManaging, didUpdateLocations locations: [CLLocation])
    func locationManager(_ manager: LocationManaging, didFailWithError error: Error)
}

final class CoreLocationManager: NSObject, LocationManaging {
    private let manager: CLLocationManager
    weak var delegate: LocationManagingDelegate?

    var desiredAccuracy: CLLocationAccuracy {
        get { manager.desiredAccuracy }
        set { manager.desiredAccuracy = newValue }
    }

    var location: CLLocation? {
        manager.location
    }

    var authorizationStatus: CLAuthorizationStatus {
        manager.authorizationStatus
    }

    init(manager: CLLocationManager = CLLocationManager()) {
        self.manager = manager
        super.init()
        manager.delegate = self
    }

    func requestWhenInUseAuthorization() {
        manager.requestWhenInUseAuthorization()
    }

    func requestLocation() {
        manager.requestLocation()
    }
}

extension CoreLocationManager: CLLocationManagerDelegate {
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        delegate?.locationManagerDidChangeAuthorization(self)
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        delegate?.locationManager(self, didUpdateLocations: locations)
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        delegate?.locationManager(self, didFailWithError: error)
    }
}

final class LocationService: LocationServiceProtocol, LocationManagingDelegate {
    private let locationManager: LocationManaging
    private var completion: ((CLLocation?) -> Void)?

    init(locationManager: LocationManaging = CoreLocationManager()) {
        self.locationManager = locationManager
        self.locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyHundredMeters
    }

    func requestCurrentLocation(completion: @escaping (CLLocation?) -> Void) {
        guard !AppLaunchConfiguration.shouldUseMockMenu else {
            completion(CLLocation(latitude: 56.752222, longitude: 37.615556))
            return
        }
        
        if let cachedLocation = locationManager.location,
           abs(cachedLocation.timestamp.timeIntervalSinceNow) < 30 {
            completion(cachedLocation)
            return
        }

        self.completion = completion

        switch locationManager.authorizationStatus {
        case .notDetermined:
            locationManager.requestWhenInUseAuthorization()

        case .authorizedWhenInUse, .authorizedAlways:
            locationManager.requestLocation()

        case .denied, .restricted:
            completion(nil)
            self.completion = nil

        @unknown default:
            completion(nil)
            self.completion = nil
        }
    }

    func locationManagerDidChangeAuthorization(_ manager: LocationManaging) {
        switch manager.authorizationStatus {
        case .authorizedWhenInUse, .authorizedAlways:
            manager.requestLocation()

        case .denied, .restricted:
            completion?(nil)
            completion = nil

        case .notDetermined:
            break

        @unknown default:
            completion?(nil)
            completion = nil
        }
    }

    func locationManager(_ manager: LocationManaging, didUpdateLocations locations: [CLLocation]) {
        completion?(locations.last)
        completion = nil
    }

    func locationManager(_ manager: LocationManaging, didFailWithError error: Error) {
        completion?(nil)
        completion = nil
    }
}
