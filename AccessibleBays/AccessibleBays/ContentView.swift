//
//  ContentView.swift
//  AccessibleBays
//
//  Created by Marjan Kalanaki on 14/06/2026.
//

import SwiftUI
import MapKit

struct DeveloperPin: Identifiable {
    let id = UUID()
    let name: String
    let coordinate: CLLocationCoordinate2D
}

struct ContentView: View {
    private let londonCenter = CLLocationCoordinate2D(
        latitude: 51.5074,
        longitude: -0.1278
    )

    private let pins: [DeveloperPin] = [
        DeveloperPin(name: "Trafalgar Square", coordinate: CLLocationCoordinate2D(latitude: 51.5080, longitude: -0.1281)),
        DeveloperPin(name: "Westminster Bridge", coordinate: CLLocationCoordinate2D(latitude: 51.5009, longitude: -0.1219)),
        DeveloperPin(name: "Covent Garden", coordinate: CLLocationCoordinate2D(latitude: 51.5117, longitude: -0.1234)),
    ]

    @State private var cameraPosition: MapCameraPosition

    init() {
        _cameraPosition = State(initialValue: .region(MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: 51.5074, longitude: -0.1278),
            latitudinalMeters: 2000,
            longitudinalMeters: 2000
        )))
    }

    var body: some View {
        Map(position: $cameraPosition) {
            ForEach(pins) { pin in
                Marker(pin.name, coordinate: pin.coordinate)
            }
        }
        .ignoresSafeArea()
    }
}

#Preview {
    ContentView()
}
