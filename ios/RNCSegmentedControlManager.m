/**
 * Copyright (c) Facebook, Inc. and its affiliates.
 *
 * This source code is licensed under the MIT license found in the
 * LICENSE file in the root directory of this source tree.
 */

#import "RNCSegmentedControlManager.h"

#import "RNCSegmentedControl.h"
#import <React/RCTBridge.h>
#import <React/RCTConvert.h>
#import <React/RCTFont.h>

// Resolves the font of a `fontStyle` or `activeFontStyle` prop the way React
// Native resolves it for <Text>: `fontFamily` can be a family name ("Optima")
// or a font name ("Optima-Bold"), and `fontWeight` picks the closest weight
// available in that family. Anything that isn't set comes from `defaultFont`.
static UIFont *RNCSegmentedControlFont(NSDictionary *json,
                                       UIFont *defaultFont) {
  // React Native accepts numeric weights (600) as well as strings ("600"), but
  // RCTFont only understands strings.
  id fontWeight = json[@"fontWeight"];
  if ([fontWeight isKindOfClass:[NSNumber class]]) {
    fontWeight = [fontWeight stringValue];
  }
  return [RCTFont updateFont:defaultFont
                  withFamily:[RCTConvert NSString:json[@"fontFamily"]]
                        size:[RCTConvert NSNumber:json[@"fontSize"]]
                      weight:[RCTConvert NSString:fontWeight]
                       style:nil
                     variant:nil
             scaleMultiplier:1];
}

@implementation RNCSegmentedControlManager

RCT_EXPORT_MODULE()

- (UIView *)view {
  return [RNCSegmentedControl new];
}

RCT_EXPORT_VIEW_PROPERTY(values, NSArray)
RCT_EXPORT_VIEW_PROPERTY(selectedIndex, NSInteger)
RCT_EXPORT_VIEW_PROPERTY(tintColor, UIColor)
RCT_EXPORT_VIEW_PROPERTY(backgroundColor, UIColor)
RCT_EXPORT_VIEW_PROPERTY(momentary, BOOL)
RCT_EXPORT_VIEW_PROPERTY(enabled, BOOL)
RCT_EXPORT_VIEW_PROPERTY(onChange, RCTBubblingEventBlock)
RCT_EXPORT_VIEW_PROPERTY(appearance, NSString)
RCT_EXPORT_VIEW_PROPERTY(testIDS, NSArray)
RCT_EXPORT_VIEW_PROPERTY(disabledIndices, NSArray)
RCT_EXPORT_VIEW_PROPERTY(apportionsSegmentWidthsByContent, BOOL)

RCT_CUSTOM_VIEW_PROPERTY(fontStyle, NSObject, RNCSegmentedControl) {
#if defined(__IPHONE_OS_VERSION_MAX_ALLOWED) && defined(__IPHONE_13_0) &&      \
    __IPHONE_OS_VERSION_MAX_ALLOWED >= __IPHONE_13_0
  if (@available(iOS 13.0, *)) {
    if (json) {
      UIColor *color = json[@"color"] ? [RCTConvert UIColor:json[@"color"]]
                                      : UIColor.labelColor;
      UIFont *font =
          RNCSegmentedControlFont(json, [UIFont systemFontOfSize:13.0]);

      NSDictionary *attributes = [NSDictionary
          dictionaryWithObjectsAndKeys:font, NSFontAttributeName, color,
                                       NSForegroundColorAttributeName, nil];
      [view setTitleTextAttributes:attributes forState:UIControlStateNormal];
    }
  }
#endif
}

RCT_CUSTOM_VIEW_PROPERTY(activeFontStyle, NSObject, RNCSegmentedControl) {
#if defined(__IPHONE_OS_VERSION_MAX_ALLOWED) && defined(__IPHONE_13_0) &&      \
    __IPHONE_OS_VERSION_MAX_ALLOWED >= __IPHONE_13_0
  if (@available(iOS 13.0, *)) {
    if (json) {
      UIColor *color = json[@"color"] ? [RCTConvert UIColor:json[@"color"]]
                                      : UIColor.labelColor;
      UIFont *font =
          RNCSegmentedControlFont(json, [UIFont boldSystemFontOfSize:13.0]);
      NSDictionary *attributes = [NSDictionary
          dictionaryWithObjectsAndKeys:font, NSFontAttributeName, color,
                                       NSForegroundColorAttributeName, nil];
      [view setTitleTextAttributes:attributes forState:UIControlStateSelected];
    }
  }
#endif
}

@end
