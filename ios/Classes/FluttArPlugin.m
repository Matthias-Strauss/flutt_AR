#import "FluttArPlugin.h"
#if __has_include(<flutt_ar/flutt_ar-Swift.h>)
#import <flutt_ar/flutt_ar-Swift.h>
#else
// Support project import fallback if the generated compatibility header
// is not copied when this plugin is created as a library.
// https://forums.swift.org/t/swift-static-libraries-dont-copy-generated-objective-c-header/19816
#import "flutt_ar-Swift.h"
#endif

@implementation FluttArPlugin
+ (void)registerWithRegistrar:(NSObject<FlutterPluginRegistrar>*)registrar {
  [SwiftFluttArPlugin registerWithRegistrar:registrar];
}
@end
