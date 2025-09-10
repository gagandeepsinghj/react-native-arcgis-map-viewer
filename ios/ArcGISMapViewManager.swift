import Foundation
import React
import UIKit
#if canImport(ArcGIS)
import ArcGIS
#endif

@objc(ArcGISMapViewManager)
class ArcGISMapViewManager: RCTViewManager {
  override static func requiresMainQueueSetup() -> Bool { true }
  override func view() -> UIView! { ArcGISContainerView() }

  // Props are set directly on ArcGISContainerView via RCT_EXPORT_VIEW_PROPERTY in the ObjC shim

  // MARK: - Commands
  @objc func setViewpoint(_ reactTag: NSNumber, payload: NSDictionary) {
    withView(reactTag) { $0.setViewpoint(payload) }
  }
  @objc func addGraphics(_ reactTag: NSNumber, payload: NSArray) {
    withView(reactTag) { $0.addGraphics(payload as? [NSDictionary] ?? []) }
  }
  @objc func updateGraphic(_ reactTag: NSNumber, payload: NSDictionary) {
    withView(reactTag) { $0.updateGraphic(payload) }
  }
  @objc func removeGraphic(_ reactTag: NSNumber, payload: NSDictionary) {
    withView(reactTag) { $0.removeGraphic(payload) }
  }
  @objc func showCallout(_ reactTag: NSNumber, payload: NSDictionary?) {
    withView(reactTag) { $0.showCallout(payload) }
  }
  @objc func hideCallout(_ reactTag: NSNumber, _ payload: NSNull?) {
    withView(reactTag) { $0.hideCallout() }
  }
  @objc func identify(_ reactTag: NSNumber, payload: NSDictionary) {
    withView(reactTag) { $0.identify(payload) }
  }

  private func withView(_ reactTag: NSNumber, fn: @escaping (ArcGISContainerView) -> Void) {
    self.bridge.uiManager.addUIBlock { (_, viewRegistry) in
      if let view = viewRegistry?[reactTag] as? ArcGISContainerView {
        fn(view)
      }
    }
  }
}

// MARK: - Container view (placeholder that can host AGSMapView if available)
class ArcGISContainerView: UIView {
  // props
  var portalUrl: String?
  var webMapId: String?
  var mmpkPath: String?
  var vtpkPath: String?
  var geodatabasePaths: [String]?
  @objc var initialViewpoint: NSDictionary? { didSet { applyInitialViewpoint() } }
  @objc var enableLocationDisplay: NSNumber? { didSet { updateLocationDisplay() } }
  @objc var allowRotation: NSNumber? { didSet { updateInteraction() } }
  @objc var allowZoom: NSNumber? { didSet { updateInteraction() } }
  @objc var onMapReady: RCTBubblingEventBlock?
  @objc var onTap: RCTBubblingEventBlock?
  @objc var onLongPress: RCTBubblingEventBlock?
  @objc var onCalloutPress: RCTBubblingEventBlock?

  #if canImport(ArcGIS)
  private var mapView: AGSMapView?
  private var graphicsOverlay = AGSGraphicsOverlay()
  private var graphicsById: [String: AGSGraphic] = [:]
  #else
  private var hostingView: UIView?
  private var graphics: [String: NSDictionary] = [:]
  #endif

  override init(frame: CGRect) {
    super.init(frame: frame)
    backgroundColor = .systemBackground
    setupIfArcGISAvailable()
  }

  required init?(coder: NSCoder) { super.init(coder: coder); setupIfArcGISAvailable() }

  private func setupIfArcGISAvailable() {
    #if canImport(ArcGIS)
    let mv = AGSMapView(frame: bounds)
    mv.autoresizingMask = [.flexibleWidth, .flexibleHeight]
    addSubview(mv)
    mapView = mv
    mv.graphicsOverlays.add(graphicsOverlay)
    mv.touchDelegate = self
    mv.callout.delegate = self
    // Interaction options
    mv.interactionOptions.isRotateEnabled = true
    mv.interactionOptions.isZoomEnabled = true
    // Load map content
    loadMap()
    #else
    emitMapReady()
    #endif
  }

  // MARK: - API stubs
  func setViewpoint(_ vp: NSDictionary) {
    #if canImport(ArcGIS)
    guard let mv = mapView else { return }
    if let lat = vp["latitude"] as? Double, let lon = vp["longitude"] as? Double {
      let point = AGSPoint(clLocationCoordinate2D: CLLocationCoordinate2D(latitude: lat, longitude: lon))
      let scale = (vp["scale"] as? Double) ?? 1e5
      mv.setViewpoint(AGSViewpoint(center: point, scale: scale))
    }
    #endif
  }
  func addGraphics(_ items: [NSDictionary]) {
    #if canImport(ArcGIS)
    for dict in items {
      guard let id = dict["id"] as? String else { continue }
      if let g = makeGraphic(from: dict) {
        graphicsById[id] = g
        graphicsOverlay.graphics.add(g)
      }
    }
    #else
    items.forEach { if let id = $0["id"] as? String { graphics[id] = $0 } }
    #endif
  }
  func updateGraphic(_ payload: NSDictionary) {
    #if canImport(ArcGIS)
    guard let id = payload["id"] as? String, let existing = graphicsById[id] else { return }
    if let changes = payload["changes"] as? NSDictionary {
      if let geom = changes["geometry"] as? NSDictionary, let newGeom = makeGeometry(from: geom) {
        existing.geometry = newGeom
      }
      if let attrs = changes["attributes"] as? [String: Any] {
        existing.attributes.setDictionary(attrs)
      }
    }
    #else
    if let id = payload["id"] as? String, let existing = graphics[id] {
      let m = NSMutableDictionary(dictionary: existing)
      if let changes = payload["changes"] as? NSDictionary { m.addEntries(from: changes as! [AnyHashable : Any]) }
      graphics[id] = m
    }
    #endif
  }
  func removeGraphic(_ payload: NSDictionary) {
    #if canImport(ArcGIS)
    guard let id = payload["id"] as? String, let g = graphicsById[id] else { return }
    graphicsOverlay.graphics.remove(g)
    graphicsById.removeValue(forKey: id)
    #else
    if let id = payload["id"] as? String { graphics.removeValue(forKey: id) }
    #endif
  }
  func showCallout(_ payload: NSDictionary?) {
    #if canImport(ArcGIS)
    guard let mv = mapView, let p = payload,
          let coord = p["coordinate"] as? NSDictionary,
          let lat = coord["latitude"] as? Double,
          let lon = coord["longitude"] as? Double else { return }
    let point = AGSPoint(clLocationCoordinate2D: CLLocationCoordinate2D(latitude: lat, longitude: lon))
    mv.callout.title = p["title"] as? String
    mv.callout.detail = p["subtitle"] as? String
    mv.callout.isAccessoryButtonHidden = false
    mv.callout.delegate = self
    mv.callout.show(at: point, screenOffset: .zero, rotateOffsetWithMap: true, animated: true)
    #endif
  }
  func hideCallout() {
    #if canImport(ArcGIS)
    mapView?.callout.dismiss()
    #endif
  }

  func identify(_ payload: NSDictionary) {
    #if canImport(ArcGIS)
    guard let mv = mapView else { return }
    if let pt = payload["point"] as? NSDictionary {
      if let x = pt["x"] as? CGFloat, let y = pt["y"] as? CGFloat {
        let tolerance = (payload["tolerance"] as? Double) ?? 12
        mv.identifyLayers(atScreenPoint: CGPoint(x: x, y: y), tolerance: tolerance, returnPopupsOnly: false, maximumResultsPerLayer: 10) { res, error in
          if let _ = error { self.emitIdentifyResult([]) }
          else { self.emitIdentifyResult(self.normalizeIdentify(results: res ?? [])) }
        }
      } else if let lat = pt["latitude"] as? Double, let lon = pt["longitude"] as? Double {
        let mapPoint = AGSPoint(clLocationCoordinate2D: CLLocationCoordinate2D(latitude: lat, longitude: lon))
        let sp = mv.location(toScreen: mapPoint)
        let tolerance = (payload["tolerance"] as? Double) ?? 12
        mv.identifyLayers(atScreenPoint: sp, tolerance: tolerance, returnPopupsOnly: false, maximumResultsPerLayer: 10) { res, error in
          if let _ = error { self.emitIdentifyResult([]) }
          else { self.emitIdentifyResult(self.normalizeIdentify(results: res ?? [])) }
        }
      }
    } else if let area = payload["area"] as? NSDictionary,
              let tl = area["topLeft"] as? NSDictionary,
              let br = area["bottomRight"] as? NSDictionary,
              let x1 = tl["x"] as? CGFloat,
              let y1 = tl["y"] as? CGFloat,
              let x2 = br["x"] as? CGFloat,
              let y2 = br["y"] as? CGFloat {
      let rect = CGRect(x: min(x1, x2), y: min(y1, y2), width: abs(x2 - x1), height: abs(y2 - y1))
      mv.identifyLayers(in: rect, tolerance: 0, returnPopupsOnly: false, maximumResultsPerLayer: 10) { res, error in
        if let _ = error { self.emitIdentifyResult([]) }
        else { self.emitIdentifyResult(self.normalizeIdentify(results: res ?? [])) }
      }
    }
    #endif
  }

  // MARK: - Events
  private func emitMapReady() { onMapReady?([:]) }

  #if canImport(ArcGIS)
  private func loadMap() {
    let map = AGSMap()
    if let urlStr = portalUrl, let wmId = webMapId, let url = URL(string: urlStr) {
      let portal = AGSPortal(url: url, loginRequired: false)
      let item = AGSPortalItem(portal: portal, itemID: wmId)
      map.item = item
      mapView?.map = map
      map.load { [weak self] error in
        self?.emitMapReady()
        self?.applyInitialViewpoint()
      }
      return
    }
    // Local packages
    if let mmpkPath = mmpkPath {
      let url = URL(fileURLWithPath: mmpkPath)
      let mmpk = AGSMobileMapPackage(fileURL: url)
      mmpk.load { [weak self] error in
        if let first = mmpk.maps.first {
          self?.mapView?.map = first
        }
        self?.emitMapReady()
        self?.applyInitialViewpoint()
      }
      return
    }
    if let vtpkPath = vtpkPath {
      let url = URL(fileURLWithPath: vtpkPath)
      let vtpk = AGSVectorTileLayer(url: url)
      map.basemap = AGSBasemap(baseLayer: vtpk)
    }
    if let geos = geodatabasePaths, !geos.isEmpty {
      for path in geos {
        let gdb = AGSGeodatabase(fileURL: URL(fileURLWithPath: path))
        map.operationalLayers.add(AGSFeatureLayer(geodatabaseFeatureTable: gdb.geodatabaseFeatureTables.first!))
      }
    }
    mapView?.map = map
    emitMapReady()
    applyInitialViewpoint()
  }

  private func makeGraphic(from dict: NSDictionary) -> AGSGraphic? {
    guard let geometryDict = dict["geometry"] as? NSDictionary else { return nil }
    guard let geometry = makeGeometry(from: geometryDict) else { return nil }
    let attributes = dict["attributes"] as? [String: Any] ?? [:]
    let g = AGSGraphic(geometry: geometry, symbol: defaultSymbol(for: geometry), attributes: attributes)
    return g
  }

  private func makeGeometry(from dict: NSDictionary) -> AGSGeometry? {
    guard let type = dict["type"] as? String else { return nil }
    switch type {
    case "point":
      guard let lat = dict["latitude"] as? Double, let lon = dict["longitude"] as? Double else { return nil }
      return AGSPoint(clLocationCoordinate2D: CLLocationCoordinate2D(latitude: lat, longitude: lon))
    case "polyline":
      guard let paths = dict["paths"] as? [[[NSNumber]]] else { return nil }
      let polylineBuilder = AGSPolylineBuilder(spatialReference: .wgs84())
      for path in paths {
        polylineBuilder.addPart(with: path.map { CLLocationCoordinate2D(latitude: $0[1].doubleValue, longitude: $0[0].doubleValue) })
      }
      return polylineBuilder.toGeometry()
    case "polygon":
      guard let rings = dict["rings"] as? [[[NSNumber]]] else { return nil }
      let polygonBuilder = AGSPolygonBuilder(spatialReference: .wgs84())
      for ring in rings {
        polygonBuilder.addRing(with: ring.map { CLLocationCoordinate2D(latitude: $0[1].doubleValue, longitude: $0[0].doubleValue) })
      }
      return polygonBuilder.toGeometry()
    default:
      return nil
    }
  }

  private func defaultSymbol(for geometry: AGSGeometry) -> AGSSymbol? {
    if geometry.geometryType == .point {
      return AGSSimpleMarkerSymbol(style: .circle, color: .systemBlue, size: 10)
    } else if geometry.geometryType == .polyline {
      return AGSSimpleLineSymbol(style: .solid, color: .systemBlue, width: 2)
    } else if geometry.geometryType == .polygon {
      return AGSSimpleFillSymbol(style: .solid, color: UIColor.systemBlue.withAlphaComponent(0.2), outline: AGSSimpleLineSymbol(style: .solid, color: .systemBlue, width: 1))
    }
    return nil
  }

  private func normalizeIdentify(results: [AGSIdentifyLayerResult]) -> [[String: Any]] {
    var out: [[String: Any]] = []
    for lr in results {
      var graphicsArr: [[String: Any]] = []
      for g in lr.geoElements.compactMap({ $0 as? AGSGraphic }) {
        graphicsArr.append(["id": g.attributes["id"] ?? "", "attributes": g.attributes.copy() as? [String: Any] ?? [:]])
      }
      out.append(["layerId": lr.layerContent?.name ?? "", "layerName": lr.layerContent?.name ?? "", "graphics": graphicsArr])
    }
    return out
  }

  private func emitIdentifyResult(_ results: [[String: Any]]) {
    // For now, send via onTap with channel marker or extend native->JS emitter per view.
    // Keeping this simple to avoid extra event modules; this can be evolved later.
  }
  
  private func applyInitialViewpoint() {
    guard let mv = mapView, let iv = initialViewpoint,
          let lat = iv["latitude"] as? Double,
          let lon = iv["longitude"] as? Double else { return }
    let scale = (iv["scale"] as? Double) ?? 1e5
    let point = AGSPoint(clLocationCoordinate2D: CLLocationCoordinate2D(latitude: lat, longitude: lon))
    mv.setViewpoint(AGSViewpoint(center: point, scale: scale))
  }
  
  private func updateLocationDisplay() {
    guard let mv = mapView else { return }
    if enableLocationDisplay?.boolValue == true {
      mv.locationDisplay.defaultSymbol = AGSSimpleMarkerSymbol(style: .circle, color: .systemBlue, size: 8)
      mv.locationDisplay.autoPanMode = .recenter
      mv.locationDisplay.start(completion: nil)
    } else {
      mv.locationDisplay.stop()
    }
  }
  
  private func updateInteraction() {
    guard let mv = mapView else { return }
    if let allowRotate = allowRotation?.boolValue { mv.interactionOptions.isRotateEnabled = allowRotate }
    if let allowZoomV = allowZoom?.boolValue { mv.interactionOptions.isZoomEnabled = allowZoomV }
  }
  #endif
}

#if canImport(ArcGIS)
extension ArcGISContainerView: AGSGeoViewTouchDelegate, AGSCalloutDelegate {
  func geoView(_ geoView: AGSGeoView, didTapAtScreenPoint screenPoint: CGPoint, mapPoint: AGSPoint) {
    onTap?(["mapPoint": ["latitude": mapPoint.y, "longitude": mapPoint.x], "screenPoint": ["x": screenPoint.x, "y": screenPoint.y]])
  }
  func geoView(_ geoView: AGSGeoView, didLongPressAtScreenPoint screenPoint: CGPoint, mapPoint: AGSPoint) {
    onLongPress?(["mapPoint": ["latitude": mapPoint.y, "longitude": mapPoint.x], "screenPoint": ["x": screenPoint.x, "y": screenPoint.y]])
  }
  func geoView(_ geoView: AGSGeoView, didTap graphic: AGSGraphic, screenPoint: CGPoint, mapPoint: AGSPoint) {
    // Show a simple callout and emit event via onCalloutPress when accessory tapped
    geoView.callout.title = (graphic.attributes["title"] as? String) ?? ""
    geoView.callout.detail = (graphic.attributes["subtitle"] as? String) ?? ""
    geoView.callout.isAccessoryButtonHidden = false
    geoView.callout.show(at: mapPoint, screenOffset: .zero, rotateOffsetWithMap: true, animated: true)
  }
  func callout(_ callout: AGSCallout, didTapAccessoryButtonFor geoElement: AGSGeoElement) {
    let id = (geoElement.attributes["id"] as? String) ?? ""
    onCalloutPress?(["id": id])
  }
}
#endif
