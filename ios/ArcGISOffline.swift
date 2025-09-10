import Foundation
import React
#if canImport(ArcGIS)
import ArcGIS
#endif

@objc(ArcGISOffline)
class ArcGISOffline: RCTEventEmitter {
  private var jobs: [String: Any] = [:] // id -> JobBox
  #if canImport(ArcGIS)
  private var preplannedAreasById: [String: AGSPreplannedMapArea] = [:]
  #endif

  override class func requiresMainQueueSetup() -> Bool { false }
  override func supportedEvents() -> [String]! { ["ArcGISOfflineProgress", "ArcGISOfflineStatus"] }

  // MARK: API
  @objc func listPreplannedAreas(_ params: NSDictionary, resolver: @escaping RCTPromiseResolveBlock, rejecter reject: @escaping RCTPromiseRejectBlock) {
    #if canImport(ArcGIS)
    guard let portalUrl = params["portalUrl"] as? String,
          let webMapId = params["webMapId"] as? String,
          let url = URL(string: portalUrl) else { resolver([]); return }
    let portal = AGSPortal(url: url, loginRequired: false)
    let item = AGSPortalItem(portal: portal, itemID: webMapId)
    let task = AGSOfflineMapTask(portalItem: item)
    task.preplannedMapAreas { areas, error in
      if let _ = error { resolver([]); return }
      var result: [[String: Any]] = []
      for a in (areas ?? []) {
        let id = a.portalItem?.itemID ?? UUID().uuidString
        self.preplannedAreasById[id] = a
        result.append([
        "id": id,
        "title": a.portalItem?.title ?? "",
        "summary": a.portalItem?.snippet ?? "",
        ])
      }
      resolver(result)
    }
    #else
    resolver([])
    #endif
  }

  @objc func downloadPreplannedArea(_ params: NSDictionary) -> String {
    #if canImport(ArcGIS)
    let id = UUID().uuidString
    guard let areaId = params["areaId"] as? String,
          let targetPath = params["targetPath"] as? String,
          let area = preplannedAreasById[areaId] else { return id }
    let dirURL = URL(fileURLWithPath: targetPath, isDirectory: true)
    let job = AGSOfflineMapTask(preplannedMapArea: area).downloadPreplannedOfflineMapJob(with: dirURL)
    let box = JobBox(id: id, operation: "download-preplanned")
    jobs[id] = box
    box.job = job
    sendStatus(id: id, op: box.operation, status: "running")
    box.startProgress(using: self)
    job.start(statusHandler: nil) { [weak self] result, error in
      box.stop()
      if let e = error as NSError? {
        self?.sendStatus(id: id, op: box.operation, status: "failed", error: e)
      } else {
        self?.sendStatus(id: id, op: box.operation, status: "succeeded")
      }
    }
    return id
    #else
    let id = UUID().uuidString
    sendStatus(id: id, op: "download-preplanned", status: "queued")
    return id
    #endif
  }

  @objc func generateOnDemand(_ params: NSDictionary) -> String {
    #if canImport(ArcGIS)
    let id = UUID().uuidString
    guard let aoi = params["aoi"] as? NSDictionary,
          let xmin = aoi["xmin"] as? Double,
          let ymin = aoi["ymin"] as? Double,
          let xmax = aoi["xmax"] as? Double,
          let ymax = aoi["ymax"] as? Double,
          let targetPath = params["targetPath"] as? String else { return id }
    guard let portalUrl = params["portalUrl"] as? String, let webMapId = params["webMapId"] as? String, let url = URL(string: portalUrl) else {
      sendStatus(id: id, op: "generate-on-demand", status: "failed", error: NSError(domain: "ArcGIS", code: -1, userInfo: [NSLocalizedDescriptionKey: "portalUrl and webMapId required"]))
      return id
    }
    let portal = AGSPortal(url: url, loginRequired: false)
    let item = AGSPortalItem(portal: portal, itemID: webMapId)
    let task = AGSOfflineMapTask(portalItem: item)
    let rect = AGSEnvelope(xMin: xmin, yMin: ymin, xMax: xmax, yMax: ymax, spatialReference: .wgs84())
    task.defaultGenerateOfflineMapParameters(withAreaOfInterest: rect) { [weak self] params, error in
      guard let self = self, let params = params, error == nil else {
        self?.sendStatus(id: id, op: "generate-on-demand", status: "failed", error: error as NSError?)
        return
      }
      if let lod = params["levelOfDetail"] as? Int { _ = lod }
      if let include = params["includeBasemap"] as? Bool { params.includeBasemap = include }
      let job = task.generateOfflineMapJob(with: params, downloadDirectory: URL(fileURLWithPath: targetPath, isDirectory: true))
      let box = JobBox(id: id, operation: "generate-on-demand")
      box.job = job
      self.jobs[id] = box
      self.sendStatus(id: id, op: box.operation, status: "running")
      box.startProgress(using: self)
      job.start(statusHandler: nil) { result, error in
        box.stop()
        if let e = error as NSError? {
          self.sendStatus(id: id, op: box.operation, status: "failed", error: e)
        } else {
          self.sendStatus(id: id, op: box.operation, status: "succeeded")
        }
      }
    }
    return id
    #else
    let id = UUID().uuidString
    sendStatus(id: id, op: "generate-on-demand", status: "queued")
    return id
    #endif
  }

  @objc func sync(_ params: NSDictionary) -> String {
    let id = UUID().uuidString
    sendStatus(id: id, op: "sync", status: "queued")
    return id
  }

  @objc func enumerateDownloads(_ resolver: RCTPromiseResolveBlock, rejecter: RCTPromiseRejectBlock) {
    resolver(["maps": [], "basemaps": [], "geodatabases": []])
  }

  @objc func removeDownload(_ params: NSDictionary, resolver: RCTPromiseResolveBlock, rejecter: RCTPromiseRejectBlock) {
    resolver(nil)
  }

  @objc func getPaths(_ resolver: RCTPromiseResolveBlock, rejecter: RCTPromiseRejectBlock) {
    resolver(["maps": [], "basemaps": [], "geodatabases": []])
  }

  @objc func cancelJob(_ params: NSDictionary, resolver: RCTPromiseResolveBlock, rejecter: RCTPromiseRejectBlock) {
    if let id = params["id"] as? String, let box = jobs.removeValue(forKey: id) as? JobBox { box.cancel() }
    resolver(nil)
  }
}

fileprivate class JobBox {
  let id: String
  let operation: String
  #if canImport(ArcGIS)
  var job: AGSJob?
  #endif
  private var timer: Timer?
  init(id: String, operation: String) {
    self.id = id; self.operation = operation
  }
  func startProgress(using emitter: ArcGISOffline) {
    timer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { [weak self, weak emitter] _ in
      guard let self = self, let emitter = emitter else { return }
      #if canImport(ArcGIS)
      let progress = Int((self.job?.progress.fractionCompleted ?? 0) * 100)
      emitter.sendEvent(withName: "ArcGISOfflineProgress", body: ["jobId": self.id, "operation": self.operation, "progress": progress])
      #else
      emitter.sendEvent(withName: "ArcGISOfflineProgress", body: ["jobId": self.id, "operation": self.operation, "progress": 0])
      #endif
    }
  }
  func stop() { timer?.invalidate(); timer = nil }
  func cancel() { stop(); #if canImport(ArcGIS) ; job?.cancel() ; #endif }
}

extension ArcGISOffline {
  fileprivate func sendStatus(id: String, op: String, status: String, error: NSError? = nil) {
    var body: [String: Any] = ["jobId": id, "operation": op, "status": status]
    if let e = error { body["error"] = ["code": e.code, "message": e.localizedDescription] }
    sendEvent(withName: "ArcGISOfflineStatus", body: body)
  }
}
