#import <React/RCTViewManager.h>
#import <React/RCTUIManager.h>

// Expose the Swift manager to React
@interface RCT_EXTERN_MODULE(ArcGISMapViewManager, RCTViewManager)
// Props
RCT_EXPORT_VIEW_PROPERTY(portalUrl, NSString)
RCT_EXPORT_VIEW_PROPERTY(webMapId, NSString)
RCT_EXPORT_VIEW_PROPERTY(mmpkPath, NSString)
RCT_EXPORT_VIEW_PROPERTY(vtpkPath, NSString)
RCT_EXPORT_VIEW_PROPERTY(geodatabasePaths, NSArray)
RCT_EXPORT_VIEW_PROPERTY(initialViewpoint, NSDictionary)
RCT_EXPORT_VIEW_PROPERTY(enableLocationDisplay, NSNumber)
RCT_EXPORT_VIEW_PROPERTY(allowRotation, NSNumber)
RCT_EXPORT_VIEW_PROPERTY(allowZoom, NSNumber)

// Events
RCT_EXPORT_VIEW_PROPERTY(onMapReady, RCTBubblingEventBlock)
RCT_EXPORT_VIEW_PROPERTY(onTap, RCTBubblingEventBlock)
RCT_EXPORT_VIEW_PROPERTY(onLongPress, RCTBubblingEventBlock)
RCT_EXPORT_VIEW_PROPERTY(onCalloutPress, RCTBubblingEventBlock)

// Commands (use custom methods mapping to Swift instance methods)
RCT_EXTERN_METHOD(setViewpoint:(nonnull NSNumber*)reactTag payload:(NSDictionary *)payload)
RCT_EXTERN_METHOD(addGraphics:(nonnull NSNumber*)reactTag payload:(NSArray *)payload)
RCT_EXTERN_METHOD(updateGraphic:(nonnull NSNumber*)reactTag payload:(NSDictionary *)payload)
RCT_EXTERN_METHOD(removeGraphic:(nonnull NSNumber*)reactTag payload:(NSDictionary *)payload)
RCT_EXTERN_METHOD(showCallout:(nonnull NSNumber*)reactTag payload:(NSDictionary * _Nullable)payload)
RCT_EXTERN_METHOD(hideCallout:(nonnull NSNumber*)reactTag :(NSNull * _Nullable)payload)
RCT_EXTERN_METHOD(identify:(nonnull NSNumber*)reactTag payload:(NSDictionary *)payload)
@end
