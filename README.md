# Porsche Showroom

An iOS app for browsing Porsche models: model list from the NHTSA API, safety recalls for each model, photos and descriptions from Wikipedia, filters and a favorites list.

**Team**
- Partner A — Tamerlan Issakhanov ([@timafida999-star](https://github.com/timafida999-star))
- Partner B — Yerassyl Sabitov ([@etozheerassyl](https://github.com/etozheerassyl))

## Features

- Porsche models list for the selected model year, with search by name
- Loading, empty and error states with a Try Again button
- Detail screen: photo, description, model year and safety recalls
- Filters screen (modal): model year, sort order A–Z / Z–A, only favorites
- Favorites tab: saved models, swipe to remove
- Favorites are stored on the device and stay after restart

## APIs

| API | Used for | Documentation |
|---|---|---|
| NHTSA vPIC | List of Porsche models for a model year | https://vpic.nhtsa.dot.gov/api/ |
| NHTSA Recalls | Safety recalls by make, model and year | https://www.nhtsa.gov/nhtsa-datasets-and-apis |
| Wikipedia REST API | Model photo and short description | https://en.wikipedia.org/api/rest_v1/ |

No API keys are needed.

## Swift Packages

| Package | Why |
|---|---|
| [Kingfisher](https://github.com/onevcat/Kingfisher) | Loads images from a URL with caching, cancels downloads when a cell is reused, so rows never show the wrong photo after fast scrolling. Also downsamples large Wikipedia photos to save memory. |

## Screenshots

| Launch | Models | Loading |
|---|---|---|
| <img src="Screenshots/01-launch.png" width="220"> | <img src="Screenshots/02-models.png" width="220"> | <img src="Screenshots/03-loading.png" width="220"> |

| Error | Empty search | Detail |
|---|---|---|
| <img src="Screenshots/04-error.png" width="220"> | <img src="Screenshots/05-empty-search.png" width="220"> | <img src="Screenshots/06-detail.png" width="220"> |

| Detail — recalls | Filters | Favorites |
|---|---|---|
| <img src="Screenshots/07-detail-recalls.png" width="220"> | <img src="Screenshots/08-filters.png" width="220"> | <img src="Screenshots/09-favorites.png" width="220"> |

| Favorites — empty |
|---|
| <img src="Screenshots/10-favorites-empty.png" width="220"> |

## Topics each partner owns

**Partner A**
- Project setup, tab bar and navigation
- Networking service: `CarService`, `CarServicing` protocol, `MockCarService`, `NetworkError`
- Models list: custom cell, search, loading / empty / error states (`ViewState`)
- Filters screen: modal presentation and the custom `FiltersViewControllerDelegate`
- Favorites tab and hearts in the list
- Photos in list cells with Kingfisher, app icon and launch screen

**Partner B**
- Detail screen: layout in `Detail.storyboard`, passing the model forward
- Safety recalls request and recall cards
- `FavoritesStore` (UserDefaults) and the favorite button
- Kingfisher via Swift Package Manager, Wikipedia photo and description
- README and screenshots

## Project structure

```
PorscheShowroom/
├── Models/        CarModel, Recall, WikiSummary, FilterOptions, ViewState
├── Networking/    CarService, MockCarService, NetworkError
├── Storage/       FavoritesStore
└── Screens/
    ├── Models/    ModelsViewController, CarCell
    ├── Detail/    DetailViewController, Detail.storyboard
    ├── Filters/   FiltersViewController, Filters.storyboard
    └── Favorites/ FavoritesViewController
```

## How to run

1. Clone the repository.
2. Open `PorscheShowroom.xcodeproj` in Xcode. Kingfisher is resolved automatically by Swift Package Manager.
3. Choose an iPhone simulator (iOS 17 or later) and press **Cmd+R**.
