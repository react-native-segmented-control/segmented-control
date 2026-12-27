/**
 * @flow
 */

'use strict';

import * as React from 'react';

import {
  Image,
  StyleSheet,
  Text,
  TouchableOpacity,
  View,
  useColorScheme,
  Platform,
} from 'react-native';

import type {TextStyle} from 'react-native';
import type {FontStyle, ViewStyle} from './types';

type Props = Readonly<{|
  value: string | number | Object,
  tintColor?: ?string,
  backgroundColor?: ?string,
  onSelect: () => void,
  selected: boolean,
  enabled: boolean,
  dimmed?: boolean,
  fontStyle?: FontStyle,
  activeFontStyle?: FontStyle,
  tabStyle?: ViewStyle,
  appearance?: 'dark' | 'light' | null,
  accessibilityHint?: string,
  testID?: string,
  // Whether the testID is one the app chose, rather than the segment's index
  hasCustomTestID?: boolean,
|}>;

function isBase64(str: unknown): boolean {
  const regex =
    /^data:image\/(?:gif|png|jpeg|bmp|webp)(?:;charset=utf-8)?;base64,(?:[A-Za-z0-9]|[+/])+={0,2}/;
  return typeof str === 'string' && regex.test(str);
}

export const SegmentedControlTab = ({
  onSelect,
  value,
  enabled,
  dimmed = false,
  selected,
  tintColor,
  backgroundColor,
  fontStyle = {},
  activeFontStyle = {},
  appearance,
  tabStyle,
  accessibilityHint,
  testID,
  hasCustomTestID = false,
}: Props): React.Node => {
  const colorSchemeHook = useColorScheme();
  const colorScheme = appearance || colorSchemeHook;
  const {color: textColor, fontSize, fontFamily, fontWeight} = fontStyle;

  const {
    color: activeColor,
    fontSize: activeFontSize,
    fontFamily: activeFontFamily,
    fontWeight: activeFontWeight,
  } = activeFontStyle;

  const getColor = () => {
    if (textColor) {
      return textColor;
    }
    // The selected label sits on the tintColor slider, so it is white.
    // Unselected labels sit on the control's background: they stay white on a
    // custom backgroundColor, but not on the default light grey one, where
    // white can't be read.
    if (tintColor && (selected || backgroundColor)) {
      return 'white';
    }
    return colorScheme === 'dark' ? '#FFF' : '#000';
  };
  const color = getColor();

  const activeStyle: TextStyle = {
    ...styles.activeText,
    fontFamily: activeFontFamily || fontFamily,
    fontSize: activeFontSize || fontSize,
    color: activeColor || color,
    fontWeight: activeFontWeight || fontWeight || styles.activeText.fontWeight,
  };

  const idleStyle: TextStyle = {
    color,
    fontSize: fontSize,
    fontFamily: fontFamily,
    fontWeight: fontWeight,
  };

  const textLabel =
    typeof value === 'string' && !isBase64(value) ? value : testID;

  return (
    <TouchableOpacity
      style={[styles.container, tabStyle, dimmed && styles.dimmed]}
      disabled={!enabled}
      onPress={onSelect}
      accessibilityHint={accessibilityHint}
      accessibilityRole="button"
      accessibilityState={{selected: selected, disabled: !enabled}}
      testID={testID}
      accessible={true}
      accessibilityLabel={Platform.select({
        // A custom testID doubles as an accessibility id locator for UI tests
        android: hasCustomTestID ? testID : textLabel,
        ios: textLabel,
      })}>
      <View style={styles.default}>
        {typeof value === 'number' || typeof value === 'object' ? (
          <Image source={value} style={styles.segmentImage} />
        ) : isBase64(value) ? (
          <Image source={{uri: value}} style={styles.segmentImage} />
        ) : (
          <Text style={[idleStyle, selected && activeStyle]}>{value}</Text>
        )}
      </View>
    </TouchableOpacity>
  );
};

const styles = StyleSheet.create({
  container: {flex: 1, borderRadius: 5},
  dimmed: {opacity: 0.4},
  default: {
    flex: 1,
    justifyContent: 'center',
    alignItems: 'center',
    margin: 2,
    borderRadius: 5,
  },
  activeText: {
    fontWeight: '700',
  },
  segmentImage: {
    width: 17,
    height: 17,
    resizeMode: 'contain',
  },
});
