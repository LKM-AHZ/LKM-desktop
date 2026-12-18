// Copyright 2017 The Chromium Authors
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
#ifndef THIRD_PARTY_BLINK_RENDERER_CORE_CSS_PARSER_AT_RULE_DESCRIPTORS_H_
#define THIRD_PARTY_BLINK_RENDERER_CORE_CSS_PARSER_AT_RULE_DESCRIPTORS_H_
#include "css_property_names.h"
#include "foundation/string/string_view.h"
#include <string.h>
namespace webf {
enum class AtRuleDescriptorID {
  Invalid = 0,
  AscentOverride = 1,
  BasePalette = 2,
  DescentOverride = 3,
  FontDisplay = 4,
  FontFamily = 5,
  FontFeatureSettings = 6,
  FontStretch = 7,
  FontStyle = 8,
  FontVariant = 9,
  FontWeight = 10,
  Inherits = 11,
  InitialValue = 12,
  LineGapOverride = 13,
  OverrideColors = 14,
  Navigation = 15,
  Types = 16,
  SizeAdjust = 17,
  Src = 18,
  Syntax = 19,
  UnicodeRange = 20,
  System = 21,
  Negative = 22,
  Prefix = 23,
  Suffix = 24,
  Range = 25,
  Pad = 26,
  Fallback = 27,
  Symbols = 28,
  AdditiveSymbols = 29,
  SpeakAs = 30,
};
const int numAtRuleDescriptors = 31;
const char* getValueName(AtRuleDescriptorID);
AtRuleDescriptorID AsAtRuleDescriptorID(std::string_view string);
CSSPropertyID AtRuleDescriptorIDAsCSSPropertyID(AtRuleDescriptorID);
AtRuleDescriptorID CSSPropertyIDAsAtRuleDescriptor(CSSPropertyID id);
}  // namespace webf
#endif  // THIRD_PARTY_BLINK_RENDERER_CORE_CSS_PARSER_AT_RULE_DESCRIPTORS_H_