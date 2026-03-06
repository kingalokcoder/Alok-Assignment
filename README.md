# MatchMate - Matrimonial Card Interface (iOS)

A SwiftUI-based iOS app that simulates a matrimonial platform by displaying match profile cards. Users can browse profiles, accept or decline matches, and their decisions persist locally — even in offline mode.

## Features

- Browse user profiles displayed as cards with images, details, and action buttons
- Accept or decline matches with animated status updates
- Offline support — cached profiles are displayed and decisions persist without internet
- Auto-sync with server when connectivity is restored
- Pull-to-refresh for manual data reload
- Distinct error states for no internet, server errors, and empty data

## Architecture

**MVVM + Repository Pattern**

```
Views (SwiftUI)
  └── MatchListView, MatchCardView, ErrorStateView, LoadingStateView
ViewModels
  └── MatchListViewModel (@Observable, ViewState enum)
Repository
  └── MatchRepository (coordinates network + persistence)
Services
  ├── NetworkService (URLSession, protocol-based)
  └── NetworkMonitor (NWPathMonitor wrapper)
CoreData
  ├── PersistenceController (programmatic NSManagedObjectModel)
  └── CDUserProfile (NSManagedObject subclass)
Models
  ├── User (API Codable model)
  └── UserProfile (domain model)
```

All layers communicate through **protocols** (`NetworkServiceProtocol`, `MatchRepositoryProtocol`) enabling easy mocking and unit testing.

## Libraries & Frameworks

| Purpose              | Library / Framework              |
|----------------------|----------------------------------|
| UI                   | SwiftUI                          |
| API Calls            | URLSession (native)              |
| Image Loading        | AsyncImage (native SwiftUI)      |
| Local Database       | Core Data (programmatic model)   |
| Data Flow            | Observation framework (`@Observable`) + async/await |
| Network Monitoring   | Network framework (`NWPathMonitor`) |

No third-party dependencies — the project uses Apple's native frameworks throughout.

## API

User data is fetched from [JSONPlaceholder](https://jsonplaceholder.typicode.com/users). Profile images are sourced from [RandomUser.me](https://randomuser.me) portraits.

## Offline Mode

- On first launch, profiles are fetched from the API and cached in Core Data
- When offline, cached profiles are displayed seamlessly
- Accept/decline decisions update Core Data directly and persist across launches
- When connectivity is restored, the app automatically re-fetches from the server while **preserving** local accept/decline decisions

## Error Handling

Errors are handled at every layer:

- **NetworkService** → throws typed `MatchMateError` (`.noInternet`, `.serverError(statusCode:)`, `.decodingFailed`)
- **Repository** → catches network errors, falls back to cache, throws `.noData` / `.noInternet` when cache is empty
- **ViewModel** → maps domain errors to `AppError` presentation enum with `ViewState`
- **Views** → dedicated `ErrorStateView` renders context-specific UI (icon, title, message, retry button) for each error type

## Requirements

- Xcode 26+
- iOS 26.0+
- Swift 5

## How to Run

1. Clone the repository
2. Open `Alok Assignment.xcodeproj` in Xcode
3. Select a simulator or device (iOS 26.0+)
4. Build and run (⌘R)
