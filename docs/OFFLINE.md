# Offline Guide

## Preplanned

1. `listPreplannedAreas({ portalUrl, webMapId })`
2. Choose an area and call `downloadPreplannedArea({ areaId, targetPath })`
3. Subscribe to `onProgress` and `onStatus`
4. Open the offline map (update `mmpkPath` props)

## On-demand

1. Define AOI and LOD
2. `generateOnDemand({ aoi, levelOfDetail, includeBasemap, targetPath })`
3. Monitor progress/status; open output

## Storage Layout

Default suggestion:

```
Library/Application Support/ArcGIS/<org>/<app>/
  maps/<webMapId or areaId>/
  basemaps/
  geodatabases/
```

Use `Offline.getPaths()` to inspect and manage.
