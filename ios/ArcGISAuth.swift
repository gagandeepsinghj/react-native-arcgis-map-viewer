import Foundation
import React

#if canImport(ArcGIS)
import ArcGIS
#endif

@objc(ArcGISAuth)
class ArcGISAuth: NSObject {
  private static var apiKey: String?

  @objc static func requiresMainQueueSetup() -> Bool { false }

  @objc func setApiKey(_ apiKey: NSString) {
    Self.apiKey = apiKey as String
    #if canImport(ArcGIS)
    AGSArcGISRuntimeEnvironment.apiKey = AGSApiKey(rawValue: apiKey as String)
    #endif
  }

  @objc func configureOAuth(_ config: NSDictionary) {
    // Note: Full OAuth setup may require setting up an OAuth configuration in the app delegate.
    // This method exists as a placeholder for future expansion and documentation guidance.
  }

  @objc func getApiKey(_ resolve: RCTPromiseResolveBlock, rejecter reject: RCTPromiseRejectBlock) {
    resolve(Self.apiKey)
  }
}

