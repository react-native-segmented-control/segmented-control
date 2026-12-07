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
  NSString *fontFamily = [RCTConvert NSString:json[@"fontFamily"]];
  CGFloat fontSize =
      [RCTConvert CGFloat:json[@"fontSize"]] ?: defaultFont.pointSize;
  // React Native accepts numeric weights (600) as well as strings ("600"), but
  // RCTFont only understands strings.
  id fontWeight = json[@"fontWeight"];
  if ([fontWeight isKindOfClass:[NSNumber class]]) {
    fontWeight = [fontWeight stringValue];
  }
  fontWeight = [RCTConvert NSString:fontWeight];

  NSArray<NSString *> *familyFontNames =
      fontFamily ? [UIFont fontNamesForFamilyName:fontFamily] : @[];
  // A font name means that exact font unless `fontWeight` asks for another
  // weight. RCTFont would take the first font of the family with the closest
  // weight, so "Avenir-Oblique" could become "Avenir-BookOblique".
  if (fontFamily && familyFontNames.count == 0 && !fontWeight) {
    UIFont *font = [UIFont fontWithName:fontFamily size:fontSize];
    if (font) {
      return font;
    }
  }

  UIFont *font = [RCTFont updateFont:defaultFont
                          withFamily:fontFamily
                                size:@(fontSize)
                              weight:fontWeight
                               style:nil
                             variant:nil
                     scaleMultiplier:1];
  // When none of the family's fonts has the italic and condensed traits of
  // `defaultFont`, RCTFont returns `defaultFont` unchanged (e.g. for Impact or
  // Avenir Next Condensed, whose fonts are all condensed). Without
  // `fontWeight`, use the font that `fontWithName:` resolves the family name
  // to, so styles without a weight keep their font. Otherwise use the family's
  // first font, as <Text> does.
  if (familyFontNames.count > 0 &&
      [font.familyName caseInsensitiveCompare:fontFamily] != NSOrderedSame) {
    UIFont *familyFont =
        fontWeight ? nil : [UIFont fontWithName:fontFamily size:fontSize];
    if (!familyFont) {
      familyFont = [UIFont fontWithName:familyFontNames[0] size:fontSize];
    }
    font = familyFont ?: font;
  }
  return font;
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
    } else {
      // The prop was removed, so go back to the control's default.
      NSDictionary *attributes =
          [defaultView titleTextAttributesForState:UIControlStateNormal];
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
    } else {
      // The prop was removed, so go back to the control's default.
      NSDictionary *attributes =
          [defaultView titleTextAttributesForState:UIControlStateSelected];
      [view setTitleTextAttributes:attributes forState:UIControlStateSelected];
    }
  }
#endif
}

@end
