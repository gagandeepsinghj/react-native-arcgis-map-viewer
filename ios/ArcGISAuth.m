#import <React/RCTBridgeModule.h>

@interface RCT_EXTERN_MODULE(ArcGISAuth, NSObject)
RCT_EXTERN_METHOD(setApiKey:(NSString *)apiKey)
RCT_EXTERN_METHOD(configureOAuth:(NSDictionary *)config)
RCT_EXTERN_METHOD(getApiKey:(RCTPromiseResolveBlock)resolve rejecter:(RCTPromiseRejectBlock)reject)
@end

