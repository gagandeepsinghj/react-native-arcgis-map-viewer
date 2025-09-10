# Getting Started

- Install: `npm install @clariti/arcgis-rn-wrapper`
- iOS: Add ArcGIS Maps SDK for iOS via SPM in your Xcode project.
- Configure auth: `Auth.setApiKey('<api-key>')` or OAuth.
- Render the map:

```
<ArcGISMapView portalUrl="https://www.arcgis.com" webMapId="<id>" />
```

See `example/` for usage.
