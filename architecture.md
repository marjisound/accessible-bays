# Accessible Bays — Architecture Blueprint

## Overview

Native iOS app (Swift + SwiftUI) displaying nearby disabled parking bays on a map.
**Stage 1 scope: London only.**

---

## Pattern: MVVM + Repository

MVVM pairs naturally with SwiftUI's reactive data binding. A repository layer sits between the network and the view models, keeping data-fetching logic decoupled and testable.

---

## Data Source

**OpenStreetMap via Overpass API** — free, community-maintained, queryable by bounding box.
Disabled bays are tagged as `amenity=parking` + `capacity:disabled`.

---

## Layers

```
┌─────────────────────────────────────────┐
│              Presentation               │
│  (SwiftUI Views + ViewModels)           │
├─────────────────────────────────────────┤
│              Domain                     │
│  (Models, Location Service,             │
│   Proximity Filtering)                  │
├─────────────────────────────────────────┤
│              Data                       │
│  (Repository, Network Client,           │
│   Local Cache)                          │
└─────────────────────────────────────────┘
```

### Data Layer
- `NetworkClient` — handles raw HTTP calls to the Overpass API
- `ParkingBayRepository` — single source of truth; fetches from network, falls back to cache
- `LocalCache` — stores the last successful fetch so the app works briefly offline

### Domain Layer
- `ParkingBay` model — id, coordinate, name/description, any restriction metadata
- `LocationService` — wraps CoreLocation; publishes the user's current location and authorization state
- Proximity filtering logic — filters/sorts bays by distance from the user

### Presentation Layer
- `MapViewModel` — owns the list of nearby bays, triggers fetches, publishes state to the view
- `MapView` — SwiftUI view using MapKit (`Map`) to render bay annotations
- `BayDetailSheet` — bottom sheet shown when a user taps an annotation
- `PermissionView` — shown if location access is denied

---

## Data Flow

```
App Launch
    │
    ▼
LocationService requests permission
    │
    ├── Denied → show PermissionView
    │
    └── Granted → publish user location
            │
            ▼
    MapViewModel receives location
            │
            ▼
    ParkingBayRepository.fetch(near: coordinate, radius: 1km)
            │
            ├── Network available → Overpass API query → parse → cache → return bays
            │
            └── Network unavailable → return cached bays (or empty state)
            │
            ▼
    MapViewModel publishes [ParkingBay] sorted by distance
            │
            ▼
    MapView renders annotations on MapKit map
            │
            ▼
    User taps annotation → BayDetailSheet appears
```

---

## MVP Design Decisions

| Decision | Choice |
|---|---|
| Search radius | 1 km |
| Fetch trigger | Manual refresh or significant location change (no map-pan auto-fetch) |
| Annotation style | Standard MapKit pins |
| Offline behaviour | Show an error banner |
| Minimum iOS version | iOS 17 (modern SwiftUI Map API) |
