/**
 * @flow
 */

'use strict';

import * as React from 'react';

import {StyleSheet, View, useColorScheme} from 'react-native';

type Props = Readonly<{|
  values: number,
  selectedIndex: ?number,
  appearance?: 'dark' | 'light' | null,
|}>;

export const SegmentsSeparators = ({
  values,
  selectedIndex,
  appearance,
}: Props): React.Node => {
  const colorSchemeHook = useColorScheme();
  const colorScheme = appearance || colorSchemeHook;
  const hide = (val: number) => {
    return selectedIndex === val || selectedIndex === val + 1;
  };

  return (
    <View style={styles.separatorsContainer}>
      {[...Array(Math.max(values - 1, 0)).keys()].map((val) => {
        return (
          <View
            key={val}
            style={[
              styles.separator,
              colorScheme === 'dark' && styles.darkSeparator,
              hide(val) && styles.hide,
            ]}
          />
        );
      })}
    </View>
  );
};

const styles = StyleSheet.create({
  separatorsContainer: {
    position: 'absolute',
    top: 0,
    left: 0,
    right: 0,
    bottom: 0,
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'space-evenly',
  },
  separator: {
    width: 1,
    height: '50%',
    backgroundColor: '#D1D1D4',
  },
  darkSeparator: {
    backgroundColor: '#3F3F42',
  },
  hide: {
    backgroundColor: 'transparent',
  },
});
