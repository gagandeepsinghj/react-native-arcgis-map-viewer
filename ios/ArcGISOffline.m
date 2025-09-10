#import <React/RCTBridgeModule.h>
#import <React/RCTEventEmitter.h>

@interface RCT_EXTERN_MODULE(ArcGISOffline, RCTEventEmitter)
RCT_EXTERN_METHOD(listPreplannedAreas:(NSDictionary *)params resolver:(RCTPromiseResolveBlock)resolver rejecter:(RCTPromiseRejectBlock)rejecter)
RCT_EXTERN_METHOD(downloadPreplannedArea:(NSDictionary *)params)
RCT_EXTERN_METHOD(generateOnDemand:(NSDictionary *)params)
RCT_EXTERN_METHOD(sync:(NSDictionary *)params)
RCT_EXTERN_METHOD(enumerateDownloads:(RCTPromiseResolveBlock)resolver rejecter:(RCTPromiseRejectBlock)rejecter)
RCT_EXTERN_METHOD(removeDownload:(NSDictionary *)params resolver:(RCTPromiseResolveBlock)resolver rejecter:(RCTPromiseRejectBlock)rejecter)
RCT_EXTERN_METHOD(getPaths:(RCTPromiseResolveBlock)resolver rejecter:(RCTPromiseRejectBlock)rejecter)
RCT_EXTERN_METHOD(cancelJob:(NSDictionary *)params resolver:(RCTPromiseResolveBlock)resolver rejecter:(RCTPromiseRejectBlock)rejecter)
@end

