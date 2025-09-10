# ArcGIS React Native Wrapper (iOS first)

A React Native library that wraps ArcGIS Maps SDK for Native Apps to provide a native `ArcGISMapView` and offline/routing workflows. Initial release targets iOS; Android to follow.

## Features (Phase 1)

- Native `ArcGISMapView` component (AGSMapView host)
- Load web map by `webMapId` or local MMPK/VTPK/Geodatabases
- Add/update/remove graphics (pins) and show native callouts
- Offline: list and download preplanned areas; generate on-demand
- Routing: online solve and optimized routes (offline when data available)

## Installation

- Install the package:

```
npm install @clariti/arcgis-rn-wrapper
```

- iOS setup:
  - Open your app in Xcode and add the ArcGIS Maps SDK via Swift Package Manager:
    - File > Add Package Dependencies…
    - Use the ArcGIS Maps SDK for iOS package URL from Esri (requires appropriate license)
  - In your app `ios/Podfile`, ensure React Native pods install; this library’s podspec is auto-linked.
  - Minimum iOS 14.

- Auth:

```
import { Auth } from '@clariti/arcgis-rn-wrapper'
Auth.setApiKey('YOUR_API_KEY')
// or Auth.configureOAuth({ clientId, redirectUri })
```

## Usage

```
import { ArcGISMapView } from '@clariti/arcgis-rn-wrapper'

<ArcGISMapView
  portalUrl="https://www.arcgis.com"
  webMapId="YOUR_WEBMAP_ID"
  enableLocationDisplay
  onMapReady={() => {}}
  onTap={({ nativeEvent }) => console.log(nativeEvent)}
/>
```

See `example/App.tsx` for more scenarios.

## API

- Component: `<ArcGISMapView />`
  - Props: `portalUrl`, `webMapId`, `mmpkPath`, `vtpkPath`, `geodatabasePaths`, `initialViewpoint`, `enableLocationDisplay`, `allowRotation`, `allowZoom`.
  - Events: `onMapReady`, `onTap({ mapPoint, screenPoint })`, `onLongPress(...)`, `onCalloutPress({ id })`.
  - Methods: `setViewpoint`, `addGraphics`, `updateGraphic`, `removeGraphic`, `identify`, `showCalloutAt`, `hideCallout`.

- Module: `Offline`
  - `listPreplannedAreas({ portalUrl, webMapId }): Promise<AreaInfo[]>`
  - `downloadPreplannedArea({ areaId, targetPath }): JobHandle`
  - `generateOnDemand({ aoi, levelOfDetail?, includeBasemap?, targetPath }): JobHandle`
  - `sync({ geodatabasePath, direction }): JobHandle`
  - `enumerateDownloads(): Promise<LocalPackages>`
  - `removeDownload({ id }): Promise<void>`
  - `getPaths(): Promise<LocalPackages>`

- Module: `Routing`
  - `solveRoute({ stops, travelMode?, returnDirections? }): Promise<RouteResult>`
  - `optimizeAndSolve({ stops, timeWindow?, constraints? }): Promise<RouteResult>`
  - `solveOffline({ stops, localNetworkPath }): JobHandle`

## Offline Guide (overview)

- Preplanned: Use `listPreplannedAreas` to show areas from a portal, then `downloadPreplannedArea` to fetch with progress; open by setting `mmpkPath`/local resources on the map.
- On-demand: Build AOI, call `generateOnDemand`, track status/progress via `JobHandle`, and open output.
- Storage: Default suggested layout under `Library/Application Support/ArcGIS/<org>/<app>/`.

## Routing Guide (overview)

- Online: Uses Esri routing services (API key or OAuth).
- Offline: Requires network dataset included in local packages; call `solveOffline`.

## Callouts/Popups

- Native callout for simple info via `showCalloutAt`. For custom UI, listen to events and render your own popover anchored to the map coordinates.

## New Architecture

- The initial bridge uses the stable architecture (RCTViewManager + RCTBridgeModule). The API is designed for parity and future Fabric/Turbo migration.

## CI and Release

- GitHub Actions run lint, typecheck, and build on PRs.
- `semantic-release` manages versions and publishes to npm on tagged releases.

## Limitations

- iOS-only in initial release.
- Native iOS code currently ships as functional stubs; full ArcGIS functionality requires linking the ArcGIS Maps SDK via SPM and completing native integrations (identify, callouts, jobs).
- Offline routing requires a local network dataset.

## License

MIT
