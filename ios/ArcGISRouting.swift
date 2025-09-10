import Foundation
import React
#if canImport(ArcGIS)
import ArcGIS
#endif

@objc(ArcGISRouting)
class ArcGISRouting: RCTEventEmitter {
  private var jobs: [String: String] = [:]
  override class func requiresMainQueueSetup() -> Bool { false }
  override func supportedEvents() -> [String]! { ["ArcGISRoutingProgress", "ArcGISRoutingStatus"] }

  @objc func solveRoute(_ params: NSDictionary, resolver: @escaping RCTPromiseResolveBlock, rejecter reject: @escaping RCTPromiseRejectBlock) {
    #if canImport(ArcGIS)
    // Use the world route service
    guard let url = URL(string: "https://route.arcgis.com/arcgis/rest/services/World/Route/NAServer/Route_World") else { resolver([:]); return }
    let task = AGSRouteTask(url: url)
    task.defaultRouteParameters { routeParams, error in
      guard let routeParams = routeParams, error == nil else { resolver([:]); return }
      if let stops = params["stops"] as? [[String: Any]] {
        routeParams.setStops((stops.compactMap { s -> AGSStop? in
          guard let lat = s["latitude"] as? Double, let lon = s["longitude"] as? Double else { return nil }
          return AGSStop(point: AGSPoint(clLocationCoordinate2D: CLLocationCoordinate2D(latitude: lat, longitude: lon)))
        }))
      }
      if let returnDir = params["returnDirections"] as? Bool { routeParams.returnDirections = returnDir }
      if let travelMode = params["travelMode"] as? String { routeParams.travelMode = AGSTravelMode(name: travelMode) }
      task.solveRoute(with: routeParams) { result, error in
        guard let result = result, error == nil, let route = result.routes.first else { resolver([:]); return }
        let legs = route.directionManeuvers.map { man in
          [
            "from": ["latitude": man.geometry?.extent.center.y ?? 0, "longitude": man.geometry?.extent.center.x ?? 0],
            "to": ["latitude": man.geometry?.extent.center.y ?? 0, "longitude": man.geometry?.extent.center.x ?? 0],
            "length": man.length?.doubleValue ?? 0,
            "time": man.duration?.doubleValue ?? 0,
            "directions": [man.directionText ?? ""]
          ] as [String: Any]
        }
        resolver([
          "totalLength": route.totalLength?.doubleValue ?? 0,
          "totalTime": route.travelTime?.doubleValue ?? 0,
          "legs": legs,
        ])
      }
    }
    #else
    resolver([:])
    #endif
  }

  @objc func optimizeAndSolve(_ params: NSDictionary, resolver: @escaping RCTPromiseResolveBlock, rejecter reject: @escaping RCTPromiseRejectBlock) {
    #if canImport(ArcGIS)
    guard let url = URL(string: "https://route.arcgis.com/arcgis/rest/services/World/Route/NAServer/Route_World") else { resolver([:]); return }
    let task = AGSRouteTask(url: url)
    task.defaultRouteParameters { routeParams, error in
      guard let routeParams = routeParams, error == nil else { resolver([:]); return }
      if let stops = params["stops"] as? [[String: Any]] {
        routeParams.setStops(stops.compactMap { s -> AGSStop? in
          guard let lat = s["latitude"] as? Double, let lon = s["longitude"] as? Double else { return nil }
          return AGSStop(point: AGSPoint(clLocationCoordinate2D: CLLocationCoordinate2D(latitude: lat, longitude: lon)))
        })
      }
      // Optimize order
      routeParams.findBestSequence = true
      task.solveRoute(with: routeParams) { result, error in
        guard let result = result, error == nil, let route = result.routes.first else { resolver([:]); return }
        let legs = route.directionManeuvers.map { man in
          [
            "from": ["latitude": man.geometry?.extent.center.y ?? 0, "longitude": man.geometry?.extent.center.x ?? 0],
            "to": ["latitude": man.geometry?.extent.center.y ?? 0, "longitude": man.geometry?.extent.center.x ?? 0],
            "length": man.length?.doubleValue ?? 0,
            "time": man.duration?.doubleValue ?? 0,
            "directions": [man.directionText ?? ""]
          ] as [String: Any]
        }
        resolver([
          "totalLength": route.totalLength?.doubleValue ?? 0,
          "totalTime": route.travelTime?.doubleValue ?? 0,
          "legs": legs,
        ])
      }
    }
    #else
    resolver([:])
    #endif
  }

  @objc func solveOffline(_ params: NSDictionary) -> String {
    let id = UUID().uuidString
    #if canImport(ArcGIS)
    guard let localPath = params["localNetworkPath"] as? String else {
      sendEvent(withName: "ArcGISRoutingStatus", body: ["jobId": id, "operation": "route", "status": "failed", "error": ["message": "localNetworkPath required"]])
      return id
    }
    // Attempt to open mobile map package at path and find network dataset
    let mmpk = AGSMobileMapPackage(fileURL: URL(fileURLWithPath: localPath))
    mmpk.load { [weak self] error in
      guard let self = self else { return }
      if let _ = error {
        self.sendEvent(withName: "ArcGISRoutingStatus", body: ["jobId": id, "operation": "route", "status": "failed", "error": ["message": "Failed to load local network"]])
        return
      }
      guard let tn = mmpk.transportationNetworks.first else {
        self.sendEvent(withName: "ArcGISRoutingStatus", body: ["jobId": id, "operation": "route", "status": "failed", "error": ["message": "No network dataset found"]])
        return
      }
      let task = AGSRouteTask(transportationNetworkDataset: tn)
      task.defaultRouteParameters { routeParams, error in
        guard let routeParams = routeParams, error == nil else {
          self.sendEvent(withName: "ArcGISRoutingStatus", body: ["jobId": id, "operation": "route", "status": "failed", "error": ["message": "Params error"]])
          return
        }
        if let stops = params["stops"] as? [[String: Any]] {
          routeParams.setStops(stops.compactMap { s -> AGSStop? in
            guard let lat = s["latitude"] as? Double, let lon = s["longitude"] as? Double else { return nil }
            return AGSStop(point: AGSPoint(clLocationCoordinate2D: CLLocationCoordinate2D(latitude: lat, longitude: lon)))
          })
        }
        task.solveRoute(with: routeParams) { result, error in
          if let e = error as NSError? {
            self.sendEvent(withName: "ArcGISRoutingStatus", body: ["jobId": id, "operation": "route", "status": "failed", "error": ["code": e.code, "message": e.localizedDescription]])
          } else if let route = result?.routes.first {
            self.sendEvent(withName: "ArcGISRoutingStatus", body: ["jobId": id, "operation": "route", "status": "succeeded"])            
          }
        }
      }
    }
    #else
    sendEvent(withName: "ArcGISRoutingStatus", body: ["jobId": id, "operation": "route", "status": "queued"]) 
    #endif
    return id
  }

  @objc func awaitJob(_ params: NSDictionary, resolver: RCTPromiseResolveBlock, rejecter: RCTPromiseRejectBlock) {
    // For offline routing above, results are emitted via status events; for simplicity return empty here.
    resolver([:])
  }

  @objc func cancelJob(_ params: NSDictionary, resolver: RCTPromiseResolveBlock, rejecter: RCTPromiseRejectBlock) {
    if let id = params["id"] as? String { jobs.removeValue(forKey: id) }
    resolver(nil)
  }
}
