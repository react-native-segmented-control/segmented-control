/* eslint-env jest */

import React from 'react';
import {Platform, TouchableOpacity} from 'react-native';
import renderer, {act} from 'react-test-renderer';
import SegmentedControl from '../SegmentedControl.js';

describe('Segment accessibility labels on Android', () => {
  let tree;

  beforeEach(() => {
    jest
      .spyOn(Platform, 'select')
      .mockImplementation((options) => options.android ?? options.default);
  });

  afterEach(() => {
    act(() => tree?.unmount());
    jest.restoreAllMocks();
  });

  function labels(props) {
    act(() => {
      tree = renderer.create(<SegmentedControl {...props} />);
    });
    return tree.root
      .findAllByType(TouchableOpacity)
      .map((segment) => segment.props.accessibilityLabel);
  }

  it('reads the text of each segment', () => {
    expect(labels({values: ['One', 'Two']})).toEqual(['One', 'Two']);
  });

  it('keeps a custom testID as the label', () => {
    expect(labels({values: ['One', 'Two'], testIDS: ['first']})).toEqual([
      'first',
      'Two',
    ]);
  });

  it('does not read out the data of a base64 image', () => {
    const image = 'data:image/png;base64,iVBORw0KGgo=';
    expect(labels({values: [image, 'Two']})).toEqual(['0', 'Two']);
  });
});
