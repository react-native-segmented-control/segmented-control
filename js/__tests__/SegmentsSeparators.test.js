/* eslint-env jest */

import React from 'react';
import {StyleSheet, View, useColorScheme} from 'react-native';
import renderer, {act} from 'react-test-renderer';
import SegmentedControl from '../SegmentedControl.js';
import {SegmentsSeparators} from '../SegmentsSeparators.js';

jest.mock('react-native/Libraries/Utilities/useColorScheme', () => ({
  __esModule: true,
  default: jest.fn(),
}));

const LIGHT = '#D1D1D4';
const DARK = '#3F3F42';

describe('Android and web separators', () => {
  let tree;

  afterEach(() => {
    act(() => tree?.unmount());
    tree = undefined;
  });

  function render(props) {
    act(() => {
      tree = renderer.create(<SegmentedControl {...props} />);
    });
  }

  function separators() {
    return tree.root
      .findByType(SegmentsSeparators)
      .findAllByType(View)
      .map((node) => StyleSheet.flatten(node.props.style))
      .filter((style) => style.width === 1);
  }

  it.each([
    [[], 0],
    [['One'], 0],
    [['One', 'Two', 'Three'], 2],
  ])('draws one separator between neighbours for %j', (values, count) => {
    render({values});
    expect(separators()).toHaveLength(count);
  });

  it.each([
    ['light', 'dark', DARK],
    ['dark', 'light', LIGHT],
    ['light', undefined, LIGHT],
    ['dark', undefined, DARK],
  ])(
    'with a %s system and appearance %s uses %s',
    (system, appearance, color) => {
      useColorScheme.mockReturnValue(system);
      render({values: ['One', 'Two', 'Three'], appearance});
      expect(separators().map((style) => style.backgroundColor)).toEqual([
        color,
        color,
      ]);
    },
  );
});
