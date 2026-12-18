/*
 * (C) 1999-2003 Lars Knoll (knoll@kde.org)
 * Copyright (C) 2004, 2005, 2006, 2007, 2008 Apple Inc. All rights reserved.
 * Copyright (C) 2013 Intel Corporation. All rights reserved.
 *
 * This library is free software; you can redistribute it and/or
 * modify it under the terms of the GNU Library General Public
 * License as published by the Free Software Foundation; either
 * version 2 of the License, or (at your option) any later version.
 *
 * This library is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU
 * Library General Public License for more details.
 *
 * You should have received a copy of the GNU Library General Public License
 * along with this library; see the file COPYING.LIB.  If not, write to
 * the Free Software Foundation, Inc., 51 Franklin Street, Fifth Floor,
 * Boston, MA 02110-1301, USA.
 */
#include <iterator>
#include "css_property_instance.h"
#include "style_property_shorthand.h"
#include "longhands.h"
namespace webf {
const StylePropertyShorthand& animationShorthand() {
  static const CSSProperty* longhands[] = {
    &GetCSSPropertyAnimationDuration(),
    &GetCSSPropertyAnimationTimingFunction(),
    &GetCSSPropertyAnimationDelay(),
    &GetCSSPropertyAnimationIterationCount(),
    &GetCSSPropertyAnimationDirection(),
    &GetCSSPropertyAnimationFillMode(),
    &GetCSSPropertyAnimationPlayState(),
    &GetCSSPropertyAnimationName(),
  };
  static const StylePropertyShorthand shorthand(
      CSSPropertyID::kAnimation, longhands, std::size(longhands));
  return shorthand;
}
const StylePropertyShorthand& backgroundShorthand() {
  static const CSSProperty* longhands[] = {
    &GetCSSPropertyBackgroundImage(),
    &GetCSSPropertyBackgroundPositionX(),
    &GetCSSPropertyBackgroundPositionY(),
    &GetCSSPropertyBackgroundSize(),
    &GetCSSPropertyBackgroundRepeat(),
    &GetCSSPropertyBackgroundAttachment(),
    &GetCSSPropertyBackgroundOrigin(),
    &GetCSSPropertyBackgroundClip(),
    &GetCSSPropertyBackgroundColor(),
  };
  static const StylePropertyShorthand shorthand(
      CSSPropertyID::kBackground, longhands, std::size(longhands));
  return shorthand;
}
const StylePropertyShorthand& backgroundPositionShorthand() {
  static const CSSProperty* longhands[] = {
    &GetCSSPropertyBackgroundPositionX(),
    &GetCSSPropertyBackgroundPositionY(),
  };
  static const StylePropertyShorthand shorthand(
      CSSPropertyID::kBackgroundPosition, longhands, std::size(longhands));
  return shorthand;
}
const StylePropertyShorthand& borderShorthand() {
  static const CSSProperty* longhands[] = {
    &GetCSSPropertyBorderTopColor(),
    &GetCSSPropertyBorderTopStyle(),
    &GetCSSPropertyBorderTopWidth(),
    &GetCSSPropertyBorderRightColor(),
    &GetCSSPropertyBorderRightStyle(),
    &GetCSSPropertyBorderRightWidth(),
    &GetCSSPropertyBorderBottomColor(),
    &GetCSSPropertyBorderBottomStyle(),
    &GetCSSPropertyBorderBottomWidth(),
    &GetCSSPropertyBorderLeftColor(),
    &GetCSSPropertyBorderLeftStyle(),
    &GetCSSPropertyBorderLeftWidth(),
    &GetCSSPropertyBorderImageSource(),
    &GetCSSPropertyBorderImageSlice(),
    &GetCSSPropertyBorderImageWidth(),
    &GetCSSPropertyBorderImageOutset(),
    &GetCSSPropertyBorderImageRepeat(),
  };
  static const StylePropertyShorthand shorthand(
      CSSPropertyID::kBorder, longhands, std::size(longhands));
  return shorthand;
}
const StylePropertyShorthand& borderBlockShorthand() {
  static const CSSProperty* longhands[] = {
    &GetCSSPropertyBorderBlockStartColor(),
    &GetCSSPropertyBorderBlockStartStyle(),
    &GetCSSPropertyBorderBlockStartWidth(),
    &GetCSSPropertyBorderBlockEndColor(),
    &GetCSSPropertyBorderBlockEndStyle(),
    &GetCSSPropertyBorderBlockEndWidth(),
  };
  static const StylePropertyShorthand shorthand(
      CSSPropertyID::kBorderBlock, longhands, std::size(longhands));
  return shorthand;
}
const StylePropertyShorthand& borderBlockColorShorthand() {
  static const CSSProperty* longhands[] = {
    &GetCSSPropertyBorderBlockStartColor(),
    &GetCSSPropertyBorderBlockEndColor(),
  };
  static const StylePropertyShorthand shorthand(
      CSSPropertyID::kBorderBlockColor, longhands, std::size(longhands));
  return shorthand;
}
const StylePropertyShorthand& borderBlockEndShorthand() {
  static const CSSProperty* longhands[] = {
    &GetCSSPropertyBorderBlockEndWidth(),
    &GetCSSPropertyBorderBlockEndStyle(),
    &GetCSSPropertyBorderBlockEndColor(),
  };
  static const StylePropertyShorthand shorthand(
      CSSPropertyID::kBorderBlockEnd, longhands, std::size(longhands));
  return shorthand;
}
const StylePropertyShorthand& borderBlockStartShorthand() {
  static const CSSProperty* longhands[] = {
    &GetCSSPropertyBorderBlockStartWidth(),
    &GetCSSPropertyBorderBlockStartStyle(),
    &GetCSSPropertyBorderBlockStartColor(),
  };
  static const StylePropertyShorthand shorthand(
      CSSPropertyID::kBorderBlockStart, longhands, std::size(longhands));
  return shorthand;
}
const StylePropertyShorthand& borderBlockStyleShorthand() {
  static const CSSProperty* longhands[] = {
    &GetCSSPropertyBorderBlockStartStyle(),
    &GetCSSPropertyBorderBlockEndStyle(),
  };
  static const StylePropertyShorthand shorthand(
      CSSPropertyID::kBorderBlockStyle, longhands, std::size(longhands));
  return shorthand;
}
const StylePropertyShorthand& borderBlockWidthShorthand() {
  static const CSSProperty* longhands[] = {
    &GetCSSPropertyBorderBlockStartWidth(),
    &GetCSSPropertyBorderBlockEndWidth(),
  };
  static const StylePropertyShorthand shorthand(
      CSSPropertyID::kBorderBlockWidth, longhands, std::size(longhands));
  return shorthand;
}
const StylePropertyShorthand& borderBottomShorthand() {
  static const CSSProperty* longhands[] = {
    &GetCSSPropertyBorderBottomWidth(),
    &GetCSSPropertyBorderBottomStyle(),
    &GetCSSPropertyBorderBottomColor(),
  };
  static const StylePropertyShorthand shorthand(
      CSSPropertyID::kBorderBottom, longhands, std::size(longhands));
  return shorthand;
}
const StylePropertyShorthand& borderColorShorthand() {
  static const CSSProperty* longhands[] = {
    &GetCSSPropertyBorderTopColor(),
    &GetCSSPropertyBorderRightColor(),
    &GetCSSPropertyBorderBottomColor(),
    &GetCSSPropertyBorderLeftColor(),
  };
  static const StylePropertyShorthand shorthand(
      CSSPropertyID::kBorderColor, longhands, std::size(longhands));
  return shorthand;
}
const StylePropertyShorthand& borderImageShorthand() {
  static const CSSProperty* longhands[] = {
    &GetCSSPropertyBorderImageSource(),
    &GetCSSPropertyBorderImageSlice(),
    &GetCSSPropertyBorderImageWidth(),
    &GetCSSPropertyBorderImageOutset(),
    &GetCSSPropertyBorderImageRepeat(),
  };
  static const StylePropertyShorthand shorthand(
      CSSPropertyID::kBorderImage, longhands, std::size(longhands));
  return shorthand;
}
const StylePropertyShorthand& borderInlineShorthand() {
  static const CSSProperty* longhands[] = {
    &GetCSSPropertyBorderInlineStartColor(),
    &GetCSSPropertyBorderInlineStartStyle(),
    &GetCSSPropertyBorderInlineStartWidth(),
    &GetCSSPropertyBorderInlineEndColor(),
    &GetCSSPropertyBorderInlineEndStyle(),
    &GetCSSPropertyBorderInlineEndWidth(),
  };
  static const StylePropertyShorthand shorthand(
      CSSPropertyID::kBorderInline, longhands, std::size(longhands));
  return shorthand;
}
const StylePropertyShorthand& borderInlineColorShorthand() {
  static const CSSProperty* longhands[] = {
    &GetCSSPropertyBorderInlineStartColor(),
    &GetCSSPropertyBorderInlineEndColor(),
  };
  static const StylePropertyShorthand shorthand(
      CSSPropertyID::kBorderInlineColor, longhands, std::size(longhands));
  return shorthand;
}
const StylePropertyShorthand& borderInlineEndShorthand() {
  static const CSSProperty* longhands[] = {
    &GetCSSPropertyBorderInlineEndWidth(),
    &GetCSSPropertyBorderInlineEndStyle(),
    &GetCSSPropertyBorderInlineEndColor(),
  };
  static const StylePropertyShorthand shorthand(
      CSSPropertyID::kBorderInlineEnd, longhands, std::size(longhands));
  return shorthand;
}
const StylePropertyShorthand& borderInlineStartShorthand() {
  static const CSSProperty* longhands[] = {
    &GetCSSPropertyBorderInlineStartWidth(),
    &GetCSSPropertyBorderInlineStartStyle(),
    &GetCSSPropertyBorderInlineStartColor(),
  };
  static const StylePropertyShorthand shorthand(
      CSSPropertyID::kBorderInlineStart, longhands, std::size(longhands));
  return shorthand;
}
const StylePropertyShorthand& borderInlineStyleShorthand() {
  static const CSSProperty* longhands[] = {
    &GetCSSPropertyBorderInlineStartStyle(),
    &GetCSSPropertyBorderInlineEndStyle(),
  };
  static const StylePropertyShorthand shorthand(
      CSSPropertyID::kBorderInlineStyle, longhands, std::size(longhands));
  return shorthand;
}
const StylePropertyShorthand& borderInlineWidthShorthand() {
  static const CSSProperty* longhands[] = {
    &GetCSSPropertyBorderInlineStartWidth(),
    &GetCSSPropertyBorderInlineEndWidth(),
  };
  static const StylePropertyShorthand shorthand(
      CSSPropertyID::kBorderInlineWidth, longhands, std::size(longhands));
  return shorthand;
}
const StylePropertyShorthand& borderLeftShorthand() {
  static const CSSProperty* longhands[] = {
    &GetCSSPropertyBorderLeftWidth(),
    &GetCSSPropertyBorderLeftStyle(),
    &GetCSSPropertyBorderLeftColor(),
  };
  static const StylePropertyShorthand shorthand(
      CSSPropertyID::kBorderLeft, longhands, std::size(longhands));
  return shorthand;
}
const StylePropertyShorthand& borderRadiusShorthand() {
  static const CSSProperty* longhands[] = {
    &GetCSSPropertyBorderTopLeftRadius(),
    &GetCSSPropertyBorderTopRightRadius(),
    &GetCSSPropertyBorderBottomRightRadius(),
    &GetCSSPropertyBorderBottomLeftRadius(),
  };
  static const StylePropertyShorthand shorthand(
      CSSPropertyID::kBorderRadius, longhands, std::size(longhands));
  return shorthand;
}
const StylePropertyShorthand& borderRightShorthand() {
  static const CSSProperty* longhands[] = {
    &GetCSSPropertyBorderRightWidth(),
    &GetCSSPropertyBorderRightStyle(),
    &GetCSSPropertyBorderRightColor(),
  };
  static const StylePropertyShorthand shorthand(
      CSSPropertyID::kBorderRight, longhands, std::size(longhands));
  return shorthand;
}
const StylePropertyShorthand& borderSpacingShorthand() {
  static StylePropertyShorthand empty_shorthand;
  return empty_shorthand;
}
const StylePropertyShorthand& borderStyleShorthand() {
  static const CSSProperty* longhands[] = {
    &GetCSSPropertyBorderTopStyle(),
    &GetCSSPropertyBorderRightStyle(),
    &GetCSSPropertyBorderBottomStyle(),
    &GetCSSPropertyBorderLeftStyle(),
  };
  static const StylePropertyShorthand shorthand(
      CSSPropertyID::kBorderStyle, longhands, std::size(longhands));
  return shorthand;
}
const StylePropertyShorthand& borderTopShorthand() {
  static const CSSProperty* longhands[] = {
    &GetCSSPropertyBorderTopWidth(),
    &GetCSSPropertyBorderTopStyle(),
    &GetCSSPropertyBorderTopColor(),
  };
  static const StylePropertyShorthand shorthand(
      CSSPropertyID::kBorderTop, longhands, std::size(longhands));
  return shorthand;
}
const StylePropertyShorthand& borderWidthShorthand() {
  static const CSSProperty* longhands[] = {
    &GetCSSPropertyBorderTopWidth(),
    &GetCSSPropertyBorderRightWidth(),
    &GetCSSPropertyBorderBottomWidth(),
    &GetCSSPropertyBorderLeftWidth(),
  };
  static const StylePropertyShorthand shorthand(
      CSSPropertyID::kBorderWidth, longhands, std::size(longhands));
  return shorthand;
}
const StylePropertyShorthand& columnRuleShorthand() {
  static const CSSProperty* longhands[] = {
    &GetCSSPropertyColumnRuleWidth(),
    &GetCSSPropertyColumnRuleStyle(),
    &GetCSSPropertyColumnRuleColor(),
  };
  static const StylePropertyShorthand shorthand(
      CSSPropertyID::kColumnRule, longhands, std::size(longhands));
  return shorthand;
}
const StylePropertyShorthand& columnsShorthand() {
  static const CSSProperty* longhands[] = {
    &GetCSSPropertyColumnWidth(),
    &GetCSSPropertyColumnCount(),
  };
  static const StylePropertyShorthand shorthand(
      CSSPropertyID::kColumns, longhands, std::size(longhands));
  return shorthand;
}
const StylePropertyShorthand& containerShorthand() {
  static const CSSProperty* longhands[] = {
    &GetCSSPropertyContainerName(),
    &GetCSSPropertyContainerType(),
  };
  static const StylePropertyShorthand shorthand(
      CSSPropertyID::kContainer, longhands, std::size(longhands));
  return shorthand;
}
const StylePropertyShorthand& flexShorthand() {
  static const CSSProperty* longhands[] = {
    &GetCSSPropertyFlexGrow(),
    &GetCSSPropertyFlexShrink(),
    &GetCSSPropertyFlexBasis(),
  };
  static const StylePropertyShorthand shorthand(
      CSSPropertyID::kFlex, longhands, std::size(longhands));
  return shorthand;
}
const StylePropertyShorthand& flexFlowShorthand() {
  static const CSSProperty* longhands[] = {
    &GetCSSPropertyFlexDirection(),
    &GetCSSPropertyFlexWrap(),
  };
  static const StylePropertyShorthand shorthand(
      CSSPropertyID::kFlexFlow, longhands, std::size(longhands));
  return shorthand;
}
static const StylePropertyShorthand* fontShorthand1() {
  static const CSSProperty* longhands[] = {
    &GetCSSPropertyFontStyle(),
    &GetCSSPropertyFontVariantLigatures(),
    &GetCSSPropertyFontVariantCaps(),
    &GetCSSPropertyFontVariantNumeric(),
    &GetCSSPropertyFontVariantEastAsian(),
    &GetCSSPropertyFontVariantAlternates(),
    &GetCSSPropertyFontVariantPosition(),
    &GetCSSPropertyFontWeight(),
    &GetCSSPropertyFontStretch(),
    &GetCSSPropertyFontSize(),
    &GetCSSPropertyLineHeight(),
    &GetCSSPropertyFontFamily(),
    &GetCSSPropertyFontOpticalSizing(),
    &GetCSSPropertyFontSizeAdjust(),
    &GetCSSPropertyFontKerning(),
    &GetCSSPropertyFontFeatureSettings(),
    &GetCSSPropertyFontVariationSettings(),
  };
  static const StylePropertyShorthand shorthand(
      CSSPropertyID::kFont, longhands, std::size(longhands));
  return &shorthand;
}
static const StylePropertyShorthand* fontShorthand2() {
  static const CSSProperty* longhands[] = {
    &GetCSSPropertyFontStyle(),
    &GetCSSPropertyFontVariantLigatures(),
    &GetCSSPropertyFontVariantCaps(),
    &GetCSSPropertyFontVariantNumeric(),
    &GetCSSPropertyFontVariantEastAsian(),
    &GetCSSPropertyFontVariantAlternates(),
    &GetCSSPropertyFontVariantPosition(),
    &GetCSSPropertyFontVariantEmoji(),
    &GetCSSPropertyFontWeight(),
    &GetCSSPropertyFontStretch(),
    &GetCSSPropertyFontSize(),
    &GetCSSPropertyLineHeight(),
    &GetCSSPropertyFontFamily(),
    &GetCSSPropertyFontOpticalSizing(),
    &GetCSSPropertyFontKerning(),
    &GetCSSPropertyFontFeatureSettings(),
    &GetCSSPropertyFontVariationSettings(),
  };
  static const StylePropertyShorthand shorthand(
      CSSPropertyID::kFont, longhands, std::size(longhands));
  return &shorthand;
}
static const StylePropertyShorthand* fontShorthand3() {
  static const CSSProperty* longhands[] = {
    &GetCSSPropertyFontStyle(),
    &GetCSSPropertyFontVariantLigatures(),
    &GetCSSPropertyFontVariantCaps(),
    &GetCSSPropertyFontVariantNumeric(),
    &GetCSSPropertyFontVariantEastAsian(),
    &GetCSSPropertyFontVariantAlternates(),
    &GetCSSPropertyFontVariantPosition(),
    &GetCSSPropertyFontVariantEmoji(),
    &GetCSSPropertyFontWeight(),
    &GetCSSPropertyFontStretch(),
    &GetCSSPropertyFontSize(),
    &GetCSSPropertyLineHeight(),
    &GetCSSPropertyFontFamily(),
    &GetCSSPropertyFontOpticalSizing(),
    &GetCSSPropertyFontSizeAdjust(),
    &GetCSSPropertyFontKerning(),
    &GetCSSPropertyFontFeatureSettings(),
    &GetCSSPropertyFontVariationSettings(),
  };
  static const StylePropertyShorthand shorthand(
      CSSPropertyID::kFont, longhands, std::size(longhands));
  return &shorthand;
}
const StylePropertyShorthand& fontShorthand() {
  if (const auto* s = fontShorthand1())
   return *s;
  if (const auto* s = fontShorthand2())
   return *s;
  if (const auto* s = fontShorthand3())
   return *s;
  static const CSSProperty* longhands[] = {
    &GetCSSPropertyFontStyle(),
    &GetCSSPropertyFontVariantLigatures(),
    &GetCSSPropertyFontVariantCaps(),
    &GetCSSPropertyFontVariantNumeric(),
    &GetCSSPropertyFontVariantEastAsian(),
    &GetCSSPropertyFontVariantAlternates(),
    &GetCSSPropertyFontVariantPosition(),
    &GetCSSPropertyFontWeight(),
    &GetCSSPropertyFontStretch(),
    &GetCSSPropertyFontSize(),
    &GetCSSPropertyLineHeight(),
    &GetCSSPropertyFontFamily(),
    &GetCSSPropertyFontOpticalSizing(),
    &GetCSSPropertyFontKerning(),
    &GetCSSPropertyFontFeatureSettings(),
    &GetCSSPropertyFontVariationSettings(),
  };
  static const StylePropertyShorthand shorthand(
      CSSPropertyID::kFont, longhands, std::size(longhands));
  return shorthand;
}
const StylePropertyShorthand& fontSynthesisShorthand() {
  static const CSSProperty* longhands[] = {
    &GetCSSPropertyFontSynthesisWeight(),
    &GetCSSPropertyFontSynthesisStyle(),
    &GetCSSPropertyFontSynthesisSmallCaps(),
  };
  static const StylePropertyShorthand shorthand(
      CSSPropertyID::kFontSynthesis, longhands, std::size(longhands));
  return shorthand;
}
static const StylePropertyShorthand* fontVariantShorthand1() {
  static const CSSProperty* longhands[] = {
    &GetCSSPropertyFontVariantLigatures(),
    &GetCSSPropertyFontVariantCaps(),
    &GetCSSPropertyFontVariantAlternates(),
    &GetCSSPropertyFontVariantNumeric(),
    &GetCSSPropertyFontVariantEastAsian(),
    &GetCSSPropertyFontVariantPosition(),
    &GetCSSPropertyFontVariantEmoji(),
  };
  static const StylePropertyShorthand shorthand(
      CSSPropertyID::kFontVariant, longhands, std::size(longhands));
  return &shorthand;
}
const StylePropertyShorthand& fontVariantShorthand() {
  if (const auto* s = fontVariantShorthand1())
   return *s;
  static const CSSProperty* longhands[] = {
    &GetCSSPropertyFontVariantLigatures(),
    &GetCSSPropertyFontVariantCaps(),
    &GetCSSPropertyFontVariantAlternates(),
    &GetCSSPropertyFontVariantNumeric(),
    &GetCSSPropertyFontVariantEastAsian(),
    &GetCSSPropertyFontVariantPosition(),
  };
  static const StylePropertyShorthand shorthand(
      CSSPropertyID::kFontVariant, longhands, std::size(longhands));
  return shorthand;
}
const StylePropertyShorthand& gapShorthand() {
  static const CSSProperty* longhands[] = {
    &GetCSSPropertyRowGap(),
    &GetCSSPropertyColumnGap(),
  };
  static const StylePropertyShorthand shorthand(
      CSSPropertyID::kGap, longhands, std::size(longhands));
  return shorthand;
}
const StylePropertyShorthand& gridShorthand() {
  static const CSSProperty* longhands[] = {
    &GetCSSPropertyGridTemplateRows(),
    &GetCSSPropertyGridTemplateColumns(),
    &GetCSSPropertyGridTemplateAreas(),
    &GetCSSPropertyGridAutoFlow(),
    &GetCSSPropertyGridAutoRows(),
    &GetCSSPropertyGridAutoColumns(),
  };
  static const StylePropertyShorthand shorthand(
      CSSPropertyID::kGrid, longhands, std::size(longhands));
  return shorthand;
}
const StylePropertyShorthand& gridAreaShorthand() {
  static const CSSProperty* longhands[] = {
    &GetCSSPropertyGridRowStart(),
    &GetCSSPropertyGridColumnStart(),
    &GetCSSPropertyGridRowEnd(),
    &GetCSSPropertyGridColumnEnd(),
  };
  static const StylePropertyShorthand shorthand(
      CSSPropertyID::kGridArea, longhands, std::size(longhands));
  return shorthand;
}
const StylePropertyShorthand& gridColumnShorthand() {
  static const CSSProperty* longhands[] = {
    &GetCSSPropertyGridColumnStart(),
    &GetCSSPropertyGridColumnEnd(),
  };
  static const StylePropertyShorthand shorthand(
      CSSPropertyID::kGridColumn, longhands, std::size(longhands));
  return shorthand;
}
const StylePropertyShorthand& gridRowShorthand() {
  static const CSSProperty* longhands[] = {
    &GetCSSPropertyGridRowStart(),
    &GetCSSPropertyGridRowEnd(),
  };
  static const StylePropertyShorthand shorthand(
      CSSPropertyID::kGridRow, longhands, std::size(longhands));
  return shorthand;
}
const StylePropertyShorthand& gridTemplateShorthand() {
  static const CSSProperty* longhands[] = {
    &GetCSSPropertyGridTemplateRows(),
    &GetCSSPropertyGridTemplateColumns(),
    &GetCSSPropertyGridTemplateAreas(),
  };
  static const StylePropertyShorthand shorthand(
      CSSPropertyID::kGridTemplate, longhands, std::size(longhands));
  return shorthand;
}
const StylePropertyShorthand& insetShorthand() {
  static const CSSProperty* longhands[] = {
    &GetCSSPropertyTop(),
    &GetCSSPropertyRight(),
    &GetCSSPropertyBottom(),
    &GetCSSPropertyLeft(),
  };
  static const StylePropertyShorthand shorthand(
      CSSPropertyID::kInset, longhands, std::size(longhands));
  return shorthand;
}
const StylePropertyShorthand& insetBlockShorthand() {
  static const CSSProperty* longhands[] = {
    &GetCSSPropertyInsetBlockStart(),
    &GetCSSPropertyInsetBlockEnd(),
  };
  static const StylePropertyShorthand shorthand(
      CSSPropertyID::kInsetBlock, longhands, std::size(longhands));
  return shorthand;
}
const StylePropertyShorthand& insetInlineShorthand() {
  static const CSSProperty* longhands[] = {
    &GetCSSPropertyInsetInlineStart(),
    &GetCSSPropertyInsetInlineEnd(),
  };
  static const StylePropertyShorthand shorthand(
      CSSPropertyID::kInsetInline, longhands, std::size(longhands));
  return shorthand;
}
const StylePropertyShorthand& marginShorthand() {
  static const CSSProperty* longhands[] = {
    &GetCSSPropertyMarginTop(),
    &GetCSSPropertyMarginRight(),
    &GetCSSPropertyMarginBottom(),
    &GetCSSPropertyMarginLeft(),
  };
  static const StylePropertyShorthand shorthand(
      CSSPropertyID::kMargin, longhands, std::size(longhands));
  return shorthand;
}
const StylePropertyShorthand& marginBlockShorthand() {
  static const CSSProperty* longhands[] = {
    &GetCSSPropertyMarginBlockStart(),
    &GetCSSPropertyMarginBlockEnd(),
  };
  static const StylePropertyShorthand shorthand(
      CSSPropertyID::kMarginBlock, longhands, std::size(longhands));
  return shorthand;
}
const StylePropertyShorthand& marginInlineShorthand() {
  static const CSSProperty* longhands[] = {
    &GetCSSPropertyMarginInlineStart(),
    &GetCSSPropertyMarginInlineEnd(),
  };
  static const StylePropertyShorthand shorthand(
      CSSPropertyID::kMarginInline, longhands, std::size(longhands));
  return shorthand;
}
const StylePropertyShorthand& markerShorthand() {
  static const CSSProperty* longhands[] = {
    &GetCSSPropertyMarkerStart(),
    &GetCSSPropertyMarkerMid(),
    &GetCSSPropertyMarkerEnd(),
  };
  static const StylePropertyShorthand shorthand(
      CSSPropertyID::kMarker, longhands, std::size(longhands));
  return shorthand;
}
const StylePropertyShorthand& offsetShorthand() {
  static const CSSProperty* longhands[] = {
    &GetCSSPropertyOffsetPosition(),
    &GetCSSPropertyOffsetPath(),
    &GetCSSPropertyOffsetDistance(),
    &GetCSSPropertyOffsetRotate(),
    &GetCSSPropertyOffsetAnchor(),
  };
  static const StylePropertyShorthand shorthand(
      CSSPropertyID::kOffset, longhands, std::size(longhands));
  return shorthand;
}
const StylePropertyShorthand& outlineShorthand() {
  static const CSSProperty* longhands[] = {
    &GetCSSPropertyOutlineColor(),
    &GetCSSPropertyOutlineStyle(),
    &GetCSSPropertyOutlineWidth(),
  };
  static const StylePropertyShorthand shorthand(
      CSSPropertyID::kOutline, longhands, std::size(longhands));
  return shorthand;
}
const StylePropertyShorthand& overflowShorthand() {
  static const CSSProperty* longhands[] = {
    &GetCSSPropertyOverflowX(),
    &GetCSSPropertyOverflowY(),
  };
  static const StylePropertyShorthand shorthand(
      CSSPropertyID::kOverflow, longhands, std::size(longhands));
  return shorthand;
}
const StylePropertyShorthand& paddingShorthand() {
  static const CSSProperty* longhands[] = {
    &GetCSSPropertyPaddingTop(),
    &GetCSSPropertyPaddingRight(),
    &GetCSSPropertyPaddingBottom(),
    &GetCSSPropertyPaddingLeft(),
  };
  static const StylePropertyShorthand shorthand(
      CSSPropertyID::kPadding, longhands, std::size(longhands));
  return shorthand;
}
const StylePropertyShorthand& paddingBlockShorthand() {
  static const CSSProperty* longhands[] = {
    &GetCSSPropertyPaddingBlockStart(),
    &GetCSSPropertyPaddingBlockEnd(),
  };
  static const StylePropertyShorthand shorthand(
      CSSPropertyID::kPaddingBlock, longhands, std::size(longhands));
  return shorthand;
}
const StylePropertyShorthand& paddingInlineShorthand() {
  static const CSSProperty* longhands[] = {
    &GetCSSPropertyPaddingInlineStart(),
    &GetCSSPropertyPaddingInlineEnd(),
  };
  static const StylePropertyShorthand shorthand(
      CSSPropertyID::kPaddingInline, longhands, std::size(longhands));
  return shorthand;
}
const StylePropertyShorthand& pageBreakAfterShorthand() {
  static const CSSProperty* longhands[] = {
    &GetCSSPropertyBreakAfter(),
  };
  static const StylePropertyShorthand shorthand(
      CSSPropertyID::kPageBreakAfter, longhands, std::size(longhands));
  return shorthand;
}
const StylePropertyShorthand& pageBreakBeforeShorthand() {
  static const CSSProperty* longhands[] = {
    &GetCSSPropertyBreakBefore(),
  };
  static const StylePropertyShorthand shorthand(
      CSSPropertyID::kPageBreakBefore, longhands, std::size(longhands));
  return shorthand;
}
const StylePropertyShorthand& pageBreakInsideShorthand() {
  static const CSSProperty* longhands[] = {
    &GetCSSPropertyBreakInside(),
  };
  static const StylePropertyShorthand shorthand(
      CSSPropertyID::kPageBreakInside, longhands, std::size(longhands));
  return shorthand;
}
const StylePropertyShorthand& placeContentShorthand() {
  static const CSSProperty* longhands[] = {
    &GetCSSPropertyAlignContent(),
    &GetCSSPropertyJustifyContent(),
  };
  static const StylePropertyShorthand shorthand(
      CSSPropertyID::kPlaceContent, longhands, std::size(longhands));
  return shorthand;
}
const StylePropertyShorthand& placeItemsShorthand() {
  static const CSSProperty* longhands[] = {
    &GetCSSPropertyAlignItems(),
    &GetCSSPropertyJustifyItems(),
  };
  static const StylePropertyShorthand shorthand(
      CSSPropertyID::kPlaceItems, longhands, std::size(longhands));
  return shorthand;
}
const StylePropertyShorthand& placeSelfShorthand() {
  static const CSSProperty* longhands[] = {
    &GetCSSPropertyAlignSelf(),
    &GetCSSPropertyJustifySelf(),
  };
  static const StylePropertyShorthand shorthand(
      CSSPropertyID::kPlaceSelf, longhands, std::size(longhands));
  return shorthand;
}
const StylePropertyShorthand& textDecorationShorthand() {
  static const CSSProperty* longhands[] = {
    &GetCSSPropertyTextDecorationLine(),
    &GetCSSPropertyTextDecorationThickness(),
    &GetCSSPropertyTextDecorationStyle(),
    &GetCSSPropertyTextDecorationColor(),
  };
  static const StylePropertyShorthand shorthand(
      CSSPropertyID::kTextDecoration, longhands, std::size(longhands));
  return shorthand;
}
const StylePropertyShorthand& textEmphasisShorthand() {
  static const CSSProperty* longhands[] = {
    &GetCSSPropertyTextEmphasisStyle(),
    &GetCSSPropertyTextEmphasisColor(),
  };
  static const StylePropertyShorthand shorthand(
      CSSPropertyID::kTextEmphasis, longhands, std::size(longhands));
  return shorthand;
}
const StylePropertyShorthand& transitionShorthand() {
  static const CSSProperty* longhands[] = {
    &GetCSSPropertyTransitionProperty(),
    &GetCSSPropertyTransitionDuration(),
    &GetCSSPropertyTransitionTimingFunction(),
    &GetCSSPropertyTransitionDelay(),
    &GetCSSPropertyTransitionBehavior(),
  };
  static const StylePropertyShorthand shorthand(
      CSSPropertyID::kTransition, longhands, std::size(longhands));
  return shorthand;
}
const StylePropertyShorthand& webkitColumnBreakAfterShorthand() {
  static const CSSProperty* longhands[] = {
    &GetCSSPropertyBreakAfter(),
  };
  static const StylePropertyShorthand shorthand(
      CSSPropertyID::kWebkitColumnBreakAfter, longhands, std::size(longhands));
  return shorthand;
}
const StylePropertyShorthand& webkitColumnBreakBeforeShorthand() {
  static const CSSProperty* longhands[] = {
    &GetCSSPropertyBreakBefore(),
  };
  static const StylePropertyShorthand shorthand(
      CSSPropertyID::kWebkitColumnBreakBefore, longhands, std::size(longhands));
  return shorthand;
}
const StylePropertyShorthand& webkitColumnBreakInsideShorthand() {
  static const CSSProperty* longhands[] = {
    &GetCSSPropertyBreakInside(),
  };
  static const StylePropertyShorthand shorthand(
      CSSPropertyID::kWebkitColumnBreakInside, longhands, std::size(longhands));
  return shorthand;
}
const StylePropertyShorthand& whiteSpaceShorthand() {
  static const CSSProperty* longhands[] = {
    &GetCSSPropertyWhiteSpaceCollapse(),
    &GetCSSPropertyTextWrap(),
  };
  static const StylePropertyShorthand shorthand(
      CSSPropertyID::kWhiteSpace, longhands, std::size(longhands));
  return shorthand;
}
// Returns an empty list if the property is not a shorthand
const StylePropertyShorthand& shorthandForProperty(CSSPropertyID propertyID) {
  // FIXME: We shouldn't switch between shorthand/not shorthand based on a runtime flag
  static StylePropertyShorthand empty_shorthand;
  switch (propertyID) {
    case CSSPropertyID::kAnimation:
      return animationShorthand();
    case CSSPropertyID::kBackground:
      return backgroundShorthand();
    case CSSPropertyID::kBackgroundPosition:
      return backgroundPositionShorthand();
    case CSSPropertyID::kBorder:
      return borderShorthand();
    case CSSPropertyID::kBorderBlock:
      return borderBlockShorthand();
    case CSSPropertyID::kBorderBlockColor:
      return borderBlockColorShorthand();
    case CSSPropertyID::kBorderBlockEnd:
      return borderBlockEndShorthand();
    case CSSPropertyID::kBorderBlockStart:
      return borderBlockStartShorthand();
    case CSSPropertyID::kBorderBlockStyle:
      return borderBlockStyleShorthand();
    case CSSPropertyID::kBorderBlockWidth:
      return borderBlockWidthShorthand();
    case CSSPropertyID::kBorderBottom:
      return borderBottomShorthand();
    case CSSPropertyID::kBorderColor:
      return borderColorShorthand();
    case CSSPropertyID::kBorderImage:
      return borderImageShorthand();
    case CSSPropertyID::kBorderInline:
      return borderInlineShorthand();
    case CSSPropertyID::kBorderInlineColor:
      return borderInlineColorShorthand();
    case CSSPropertyID::kBorderInlineEnd:
      return borderInlineEndShorthand();
    case CSSPropertyID::kBorderInlineStart:
      return borderInlineStartShorthand();
    case CSSPropertyID::kBorderInlineStyle:
      return borderInlineStyleShorthand();
    case CSSPropertyID::kBorderInlineWidth:
      return borderInlineWidthShorthand();
    case CSSPropertyID::kBorderLeft:
      return borderLeftShorthand();
    case CSSPropertyID::kBorderRadius:
      return borderRadiusShorthand();
    case CSSPropertyID::kBorderRight:
      return borderRightShorthand();
    case CSSPropertyID::kBorderSpacing:
      return borderSpacingShorthand();
    case CSSPropertyID::kBorderStyle:
      return borderStyleShorthand();
    case CSSPropertyID::kBorderTop:
      return borderTopShorthand();
    case CSSPropertyID::kBorderWidth:
      return borderWidthShorthand();
    case CSSPropertyID::kColumnRule:
      return columnRuleShorthand();
    case CSSPropertyID::kColumns:
      return columnsShorthand();
    case CSSPropertyID::kContainer:
      return containerShorthand();
    case CSSPropertyID::kFlex:
      return flexShorthand();
    case CSSPropertyID::kFlexFlow:
      return flexFlowShorthand();
    case CSSPropertyID::kFont:
      return fontShorthand();
    case CSSPropertyID::kFontSynthesis:
      return fontSynthesisShorthand();
    case CSSPropertyID::kFontVariant:
      return fontVariantShorthand();
    case CSSPropertyID::kGap:
      return gapShorthand();
    case CSSPropertyID::kGrid:
      return gridShorthand();
    case CSSPropertyID::kGridArea:
      return gridAreaShorthand();
    case CSSPropertyID::kGridColumn:
      return gridColumnShorthand();
    case CSSPropertyID::kGridRow:
      return gridRowShorthand();
    case CSSPropertyID::kGridTemplate:
      return gridTemplateShorthand();
    case CSSPropertyID::kInset:
      return insetShorthand();
    case CSSPropertyID::kInsetBlock:
      return insetBlockShorthand();
    case CSSPropertyID::kInsetInline:
      return insetInlineShorthand();
    case CSSPropertyID::kMargin:
      return marginShorthand();
    case CSSPropertyID::kMarginBlock:
      return marginBlockShorthand();
    case CSSPropertyID::kMarginInline:
      return marginInlineShorthand();
    case CSSPropertyID::kMarker:
      return markerShorthand();
    case CSSPropertyID::kOffset:
      return offsetShorthand();
    case CSSPropertyID::kOutline:
      return outlineShorthand();
    case CSSPropertyID::kOverflow:
      return overflowShorthand();
    case CSSPropertyID::kPadding:
      return paddingShorthand();
    case CSSPropertyID::kPaddingBlock:
      return paddingBlockShorthand();
    case CSSPropertyID::kPaddingInline:
      return paddingInlineShorthand();
    case CSSPropertyID::kPageBreakAfter:
      return pageBreakAfterShorthand();
    case CSSPropertyID::kPageBreakBefore:
      return pageBreakBeforeShorthand();
    case CSSPropertyID::kPageBreakInside:
      return pageBreakInsideShorthand();
    case CSSPropertyID::kPlaceContent:
      return placeContentShorthand();
    case CSSPropertyID::kPlaceItems:
      return placeItemsShorthand();
    case CSSPropertyID::kPlaceSelf:
      return placeSelfShorthand();
    case CSSPropertyID::kTextDecoration:
      return textDecorationShorthand();
    case CSSPropertyID::kTextEmphasis:
      return textEmphasisShorthand();
    case CSSPropertyID::kTransition:
      return transitionShorthand();
    case CSSPropertyID::kWebkitColumnBreakAfter:
      return webkitColumnBreakAfterShorthand();
    case CSSPropertyID::kWebkitColumnBreakBefore:
      return webkitColumnBreakBeforeShorthand();
    case CSSPropertyID::kWebkitColumnBreakInside:
      return webkitColumnBreakInsideShorthand();
    case CSSPropertyID::kWhiteSpace:
      return whiteSpaceShorthand();
    default: {
      return empty_shorthand;
    }
  }
}
void getMatchingShorthandsForLonghand(
    CSSPropertyID propertyID, std::vector<StylePropertyShorthand>* result) {
  assert(!result->size());
  switch (propertyID) {
    case CSSPropertyID::kAnimationDuration: {
        assert(CSSProperty::Get(CSSPropertyID::kAnimation).IsWebExposed());
        result->emplace_back(animationShorthand());
      break;
    }
    case CSSPropertyID::kAnimationTimingFunction: {
        assert(CSSProperty::Get(CSSPropertyID::kAnimation).IsWebExposed());
        result->emplace_back(animationShorthand());
      break;
    }
    case CSSPropertyID::kAnimationDelay: {
        assert(CSSProperty::Get(CSSPropertyID::kAnimation).IsWebExposed());
        result->emplace_back(animationShorthand());
      break;
    }
    case CSSPropertyID::kAnimationIterationCount: {
        assert(CSSProperty::Get(CSSPropertyID::kAnimation).IsWebExposed());
        result->emplace_back(animationShorthand());
      break;
    }
    case CSSPropertyID::kAnimationDirection: {
        assert(CSSProperty::Get(CSSPropertyID::kAnimation).IsWebExposed());
        result->emplace_back(animationShorthand());
      break;
    }
    case CSSPropertyID::kAnimationFillMode: {
        assert(CSSProperty::Get(CSSPropertyID::kAnimation).IsWebExposed());
        result->emplace_back(animationShorthand());
      break;
    }
    case CSSPropertyID::kAnimationPlayState: {
        assert(CSSProperty::Get(CSSPropertyID::kAnimation).IsWebExposed());
        result->emplace_back(animationShorthand());
      break;
    }
    case CSSPropertyID::kAnimationName: {
        assert(CSSProperty::Get(CSSPropertyID::kAnimation).IsWebExposed());
        result->emplace_back(animationShorthand());
      break;
    }
    case CSSPropertyID::kBackgroundImage: {
        assert(CSSProperty::Get(CSSPropertyID::kBackground).IsWebExposed());
        result->emplace_back(backgroundShorthand());
      break;
    }
    case CSSPropertyID::kBackgroundPositionX: {
        assert(CSSProperty::Get(CSSPropertyID::kBackground).IsWebExposed());
        result->emplace_back(backgroundShorthand());
        assert(CSSProperty::Get(CSSPropertyID::kBackgroundPosition).IsWebExposed());
        result->emplace_back(backgroundPositionShorthand());
      break;
    }
    case CSSPropertyID::kBackgroundPositionY: {
        assert(CSSProperty::Get(CSSPropertyID::kBackground).IsWebExposed());
        result->emplace_back(backgroundShorthand());
        assert(CSSProperty::Get(CSSPropertyID::kBackgroundPosition).IsWebExposed());
        result->emplace_back(backgroundPositionShorthand());
      break;
    }
    case CSSPropertyID::kBackgroundSize: {
        assert(CSSProperty::Get(CSSPropertyID::kBackground).IsWebExposed());
        result->emplace_back(backgroundShorthand());
      break;
    }
    case CSSPropertyID::kBackgroundRepeat: {
        assert(CSSProperty::Get(CSSPropertyID::kBackground).IsWebExposed());
        result->emplace_back(backgroundShorthand());
      break;
    }
    case CSSPropertyID::kBackgroundAttachment: {
        assert(CSSProperty::Get(CSSPropertyID::kBackground).IsWebExposed());
        result->emplace_back(backgroundShorthand());
      break;
    }
    case CSSPropertyID::kBackgroundOrigin: {
        assert(CSSProperty::Get(CSSPropertyID::kBackground).IsWebExposed());
        result->emplace_back(backgroundShorthand());
      break;
    }
    case CSSPropertyID::kBackgroundClip: {
        assert(CSSProperty::Get(CSSPropertyID::kBackground).IsWebExposed());
        result->emplace_back(backgroundShorthand());
      break;
    }
    case CSSPropertyID::kBackgroundColor: {
        assert(CSSProperty::Get(CSSPropertyID::kBackground).IsWebExposed());
        result->emplace_back(backgroundShorthand());
      break;
    }
    case CSSPropertyID::kBorderTopColor: {
        assert(CSSProperty::Get(CSSPropertyID::kBorder).IsWebExposed());
        result->emplace_back(borderShorthand());
        assert(CSSProperty::Get(CSSPropertyID::kBorderColor).IsWebExposed());
        result->emplace_back(borderColorShorthand());
        assert(CSSProperty::Get(CSSPropertyID::kBorderTop).IsWebExposed());
        result->emplace_back(borderTopShorthand());
      break;
    }
    case CSSPropertyID::kBorderTopStyle: {
        assert(CSSProperty::Get(CSSPropertyID::kBorder).IsWebExposed());
        result->emplace_back(borderShorthand());
        assert(CSSProperty::Get(CSSPropertyID::kBorderStyle).IsWebExposed());
        result->emplace_back(borderStyleShorthand());
        assert(CSSProperty::Get(CSSPropertyID::kBorderTop).IsWebExposed());
        result->emplace_back(borderTopShorthand());
      break;
    }
    case CSSPropertyID::kBorderTopWidth: {
        assert(CSSProperty::Get(CSSPropertyID::kBorder).IsWebExposed());
        result->emplace_back(borderShorthand());
        assert(CSSProperty::Get(CSSPropertyID::kBorderWidth).IsWebExposed());
        result->emplace_back(borderWidthShorthand());
        assert(CSSProperty::Get(CSSPropertyID::kBorderTop).IsWebExposed());
        result->emplace_back(borderTopShorthand());
      break;
    }
    case CSSPropertyID::kBorderRightColor: {
        assert(CSSProperty::Get(CSSPropertyID::kBorder).IsWebExposed());
        result->emplace_back(borderShorthand());
        assert(CSSProperty::Get(CSSPropertyID::kBorderColor).IsWebExposed());
        result->emplace_back(borderColorShorthand());
        assert(CSSProperty::Get(CSSPropertyID::kBorderRight).IsWebExposed());
        result->emplace_back(borderRightShorthand());
      break;
    }
    case CSSPropertyID::kBorderRightStyle: {
        assert(CSSProperty::Get(CSSPropertyID::kBorder).IsWebExposed());
        result->emplace_back(borderShorthand());
        assert(CSSProperty::Get(CSSPropertyID::kBorderStyle).IsWebExposed());
        result->emplace_back(borderStyleShorthand());
        assert(CSSProperty::Get(CSSPropertyID::kBorderRight).IsWebExposed());
        result->emplace_back(borderRightShorthand());
      break;
    }
    case CSSPropertyID::kBorderRightWidth: {
        assert(CSSProperty::Get(CSSPropertyID::kBorder).IsWebExposed());
        result->emplace_back(borderShorthand());
        assert(CSSProperty::Get(CSSPropertyID::kBorderWidth).IsWebExposed());
        result->emplace_back(borderWidthShorthand());
        assert(CSSProperty::Get(CSSPropertyID::kBorderRight).IsWebExposed());
        result->emplace_back(borderRightShorthand());
      break;
    }
    case CSSPropertyID::kBorderBottomColor: {
        assert(CSSProperty::Get(CSSPropertyID::kBorder).IsWebExposed());
        result->emplace_back(borderShorthand());
        assert(CSSProperty::Get(CSSPropertyID::kBorderColor).IsWebExposed());
        result->emplace_back(borderColorShorthand());
        assert(CSSProperty::Get(CSSPropertyID::kBorderBottom).IsWebExposed());
        result->emplace_back(borderBottomShorthand());
      break;
    }
    case CSSPropertyID::kBorderBottomStyle: {
        assert(CSSProperty::Get(CSSPropertyID::kBorder).IsWebExposed());
        result->emplace_back(borderShorthand());
        assert(CSSProperty::Get(CSSPropertyID::kBorderStyle).IsWebExposed());
        result->emplace_back(borderStyleShorthand());
        assert(CSSProperty::Get(CSSPropertyID::kBorderBottom).IsWebExposed());
        result->emplace_back(borderBottomShorthand());
      break;
    }
    case CSSPropertyID::kBorderBottomWidth: {
        assert(CSSProperty::Get(CSSPropertyID::kBorder).IsWebExposed());
        result->emplace_back(borderShorthand());
        assert(CSSProperty::Get(CSSPropertyID::kBorderWidth).IsWebExposed());
        result->emplace_back(borderWidthShorthand());
        assert(CSSProperty::Get(CSSPropertyID::kBorderBottom).IsWebExposed());
        result->emplace_back(borderBottomShorthand());
      break;
    }
    case CSSPropertyID::kBorderLeftColor: {
        assert(CSSProperty::Get(CSSPropertyID::kBorder).IsWebExposed());
        result->emplace_back(borderShorthand());
        assert(CSSProperty::Get(CSSPropertyID::kBorderColor).IsWebExposed());
        result->emplace_back(borderColorShorthand());
        assert(CSSProperty::Get(CSSPropertyID::kBorderLeft).IsWebExposed());
        result->emplace_back(borderLeftShorthand());
      break;
    }
    case CSSPropertyID::kBorderLeftStyle: {
        assert(CSSProperty::Get(CSSPropertyID::kBorder).IsWebExposed());
        result->emplace_back(borderShorthand());
        assert(CSSProperty::Get(CSSPropertyID::kBorderStyle).IsWebExposed());
        result->emplace_back(borderStyleShorthand());
        assert(CSSProperty::Get(CSSPropertyID::kBorderLeft).IsWebExposed());
        result->emplace_back(borderLeftShorthand());
      break;
    }
    case CSSPropertyID::kBorderLeftWidth: {
        assert(CSSProperty::Get(CSSPropertyID::kBorder).IsWebExposed());
        result->emplace_back(borderShorthand());
        assert(CSSProperty::Get(CSSPropertyID::kBorderWidth).IsWebExposed());
        result->emplace_back(borderWidthShorthand());
        assert(CSSProperty::Get(CSSPropertyID::kBorderLeft).IsWebExposed());
        result->emplace_back(borderLeftShorthand());
      break;
    }
    case CSSPropertyID::kBorderImageSource: {
        assert(CSSProperty::Get(CSSPropertyID::kBorder).IsWebExposed());
        result->emplace_back(borderShorthand());
        assert(CSSProperty::Get(CSSPropertyID::kBorderImage).IsWebExposed());
        result->emplace_back(borderImageShorthand());
      break;
    }
    case CSSPropertyID::kBorderImageSlice: {
        assert(CSSProperty::Get(CSSPropertyID::kBorder).IsWebExposed());
        result->emplace_back(borderShorthand());
        assert(CSSProperty::Get(CSSPropertyID::kBorderImage).IsWebExposed());
        result->emplace_back(borderImageShorthand());
      break;
    }
    case CSSPropertyID::kBorderImageWidth: {
        assert(CSSProperty::Get(CSSPropertyID::kBorder).IsWebExposed());
        result->emplace_back(borderShorthand());
        assert(CSSProperty::Get(CSSPropertyID::kBorderImage).IsWebExposed());
        result->emplace_back(borderImageShorthand());
      break;
    }
    case CSSPropertyID::kBorderImageOutset: {
        assert(CSSProperty::Get(CSSPropertyID::kBorder).IsWebExposed());
        result->emplace_back(borderShorthand());
        assert(CSSProperty::Get(CSSPropertyID::kBorderImage).IsWebExposed());
        result->emplace_back(borderImageShorthand());
      break;
    }
    case CSSPropertyID::kBorderImageRepeat: {
        assert(CSSProperty::Get(CSSPropertyID::kBorder).IsWebExposed());
        result->emplace_back(borderShorthand());
        assert(CSSProperty::Get(CSSPropertyID::kBorderImage).IsWebExposed());
        result->emplace_back(borderImageShorthand());
      break;
    }
    case CSSPropertyID::kBorderBlockStartColor: {
        assert(CSSProperty::Get(CSSPropertyID::kBorderBlock).IsWebExposed());
        result->emplace_back(borderBlockShorthand());
        assert(CSSProperty::Get(CSSPropertyID::kBorderBlockStart).IsWebExposed());
        result->emplace_back(borderBlockStartShorthand());
        assert(CSSProperty::Get(CSSPropertyID::kBorderBlockColor).IsWebExposed());
        result->emplace_back(borderBlockColorShorthand());
      break;
    }
    case CSSPropertyID::kBorderBlockStartStyle: {
        assert(CSSProperty::Get(CSSPropertyID::kBorderBlock).IsWebExposed());
        result->emplace_back(borderBlockShorthand());
        assert(CSSProperty::Get(CSSPropertyID::kBorderBlockStart).IsWebExposed());
        result->emplace_back(borderBlockStartShorthand());
        assert(CSSProperty::Get(CSSPropertyID::kBorderBlockStyle).IsWebExposed());
        result->emplace_back(borderBlockStyleShorthand());
      break;
    }
    case CSSPropertyID::kBorderBlockStartWidth: {
        assert(CSSProperty::Get(CSSPropertyID::kBorderBlock).IsWebExposed());
        result->emplace_back(borderBlockShorthand());
        assert(CSSProperty::Get(CSSPropertyID::kBorderBlockStart).IsWebExposed());
        result->emplace_back(borderBlockStartShorthand());
        assert(CSSProperty::Get(CSSPropertyID::kBorderBlockWidth).IsWebExposed());
        result->emplace_back(borderBlockWidthShorthand());
      break;
    }
    case CSSPropertyID::kBorderBlockEndColor: {
        assert(CSSProperty::Get(CSSPropertyID::kBorderBlock).IsWebExposed());
        result->emplace_back(borderBlockShorthand());
        assert(CSSProperty::Get(CSSPropertyID::kBorderBlockEnd).IsWebExposed());
        result->emplace_back(borderBlockEndShorthand());
        assert(CSSProperty::Get(CSSPropertyID::kBorderBlockColor).IsWebExposed());
        result->emplace_back(borderBlockColorShorthand());
      break;
    }
    case CSSPropertyID::kBorderBlockEndStyle: {
        assert(CSSProperty::Get(CSSPropertyID::kBorderBlock).IsWebExposed());
        result->emplace_back(borderBlockShorthand());
        assert(CSSProperty::Get(CSSPropertyID::kBorderBlockEnd).IsWebExposed());
        result->emplace_back(borderBlockEndShorthand());
        assert(CSSProperty::Get(CSSPropertyID::kBorderBlockStyle).IsWebExposed());
        result->emplace_back(borderBlockStyleShorthand());
      break;
    }
    case CSSPropertyID::kBorderBlockEndWidth: {
        assert(CSSProperty::Get(CSSPropertyID::kBorderBlock).IsWebExposed());
        result->emplace_back(borderBlockShorthand());
        assert(CSSProperty::Get(CSSPropertyID::kBorderBlockEnd).IsWebExposed());
        result->emplace_back(borderBlockEndShorthand());
        assert(CSSProperty::Get(CSSPropertyID::kBorderBlockWidth).IsWebExposed());
        result->emplace_back(borderBlockWidthShorthand());
      break;
    }
    case CSSPropertyID::kBorderInlineStartColor: {
        assert(CSSProperty::Get(CSSPropertyID::kBorderInline).IsWebExposed());
        result->emplace_back(borderInlineShorthand());
        assert(CSSProperty::Get(CSSPropertyID::kBorderInlineStart).IsWebExposed());
        result->emplace_back(borderInlineStartShorthand());
        assert(CSSProperty::Get(CSSPropertyID::kBorderInlineColor).IsWebExposed());
        result->emplace_back(borderInlineColorShorthand());
      break;
    }
    case CSSPropertyID::kBorderInlineStartStyle: {
        assert(CSSProperty::Get(CSSPropertyID::kBorderInline).IsWebExposed());
        result->emplace_back(borderInlineShorthand());
        assert(CSSProperty::Get(CSSPropertyID::kBorderInlineStart).IsWebExposed());
        result->emplace_back(borderInlineStartShorthand());
        assert(CSSProperty::Get(CSSPropertyID::kBorderInlineStyle).IsWebExposed());
        result->emplace_back(borderInlineStyleShorthand());
      break;
    }
    case CSSPropertyID::kBorderInlineStartWidth: {
        assert(CSSProperty::Get(CSSPropertyID::kBorderInline).IsWebExposed());
        result->emplace_back(borderInlineShorthand());
        assert(CSSProperty::Get(CSSPropertyID::kBorderInlineStart).IsWebExposed());
        result->emplace_back(borderInlineStartShorthand());
        assert(CSSProperty::Get(CSSPropertyID::kBorderInlineWidth).IsWebExposed());
        result->emplace_back(borderInlineWidthShorthand());
      break;
    }
    case CSSPropertyID::kBorderInlineEndColor: {
        assert(CSSProperty::Get(CSSPropertyID::kBorderInline).IsWebExposed());
        result->emplace_back(borderInlineShorthand());
        assert(CSSProperty::Get(CSSPropertyID::kBorderInlineEnd).IsWebExposed());
        result->emplace_back(borderInlineEndShorthand());
        assert(CSSProperty::Get(CSSPropertyID::kBorderInlineColor).IsWebExposed());
        result->emplace_back(borderInlineColorShorthand());
      break;
    }
    case CSSPropertyID::kBorderInlineEndStyle: {
        assert(CSSProperty::Get(CSSPropertyID::kBorderInline).IsWebExposed());
        result->emplace_back(borderInlineShorthand());
        assert(CSSProperty::Get(CSSPropertyID::kBorderInlineEnd).IsWebExposed());
        result->emplace_back(borderInlineEndShorthand());
        assert(CSSProperty::Get(CSSPropertyID::kBorderInlineStyle).IsWebExposed());
        result->emplace_back(borderInlineStyleShorthand());
      break;
    }
    case CSSPropertyID::kBorderInlineEndWidth: {
        assert(CSSProperty::Get(CSSPropertyID::kBorderInline).IsWebExposed());
        result->emplace_back(borderInlineShorthand());
        assert(CSSProperty::Get(CSSPropertyID::kBorderInlineEnd).IsWebExposed());
        result->emplace_back(borderInlineEndShorthand());
        assert(CSSProperty::Get(CSSPropertyID::kBorderInlineWidth).IsWebExposed());
        result->emplace_back(borderInlineWidthShorthand());
      break;
    }
    case CSSPropertyID::kBorderTopLeftRadius: {
        assert(CSSProperty::Get(CSSPropertyID::kBorderRadius).IsWebExposed());
        result->emplace_back(borderRadiusShorthand());
      break;
    }
    case CSSPropertyID::kBorderTopRightRadius: {
        assert(CSSProperty::Get(CSSPropertyID::kBorderRadius).IsWebExposed());
        result->emplace_back(borderRadiusShorthand());
      break;
    }
    case CSSPropertyID::kBorderBottomRightRadius: {
        assert(CSSProperty::Get(CSSPropertyID::kBorderRadius).IsWebExposed());
        result->emplace_back(borderRadiusShorthand());
      break;
    }
    case CSSPropertyID::kBorderBottomLeftRadius: {
        assert(CSSProperty::Get(CSSPropertyID::kBorderRadius).IsWebExposed());
        result->emplace_back(borderRadiusShorthand());
      break;
    }
    case CSSPropertyID::kColumnRuleWidth: {
        assert(CSSProperty::Get(CSSPropertyID::kColumnRule).IsWebExposed());
        result->emplace_back(columnRuleShorthand());
      break;
    }
    case CSSPropertyID::kColumnRuleStyle: {
        assert(CSSProperty::Get(CSSPropertyID::kColumnRule).IsWebExposed());
        result->emplace_back(columnRuleShorthand());
      break;
    }
    case CSSPropertyID::kColumnRuleColor: {
        assert(CSSProperty::Get(CSSPropertyID::kColumnRule).IsWebExposed());
        result->emplace_back(columnRuleShorthand());
      break;
    }
    case CSSPropertyID::kColumnWidth: {
        assert(CSSProperty::Get(CSSPropertyID::kColumns).IsWebExposed());
        result->emplace_back(columnsShorthand());
      break;
    }
    case CSSPropertyID::kColumnCount: {
        assert(CSSProperty::Get(CSSPropertyID::kColumns).IsWebExposed());
        result->emplace_back(columnsShorthand());
      break;
    }
    case CSSPropertyID::kContainerName: {
        assert(CSSProperty::Get(CSSPropertyID::kContainer).IsWebExposed());
        result->emplace_back(containerShorthand());
      break;
    }
    case CSSPropertyID::kContainerType: {
        assert(CSSProperty::Get(CSSPropertyID::kContainer).IsWebExposed());
        result->emplace_back(containerShorthand());
      break;
    }
    case CSSPropertyID::kFlexGrow: {
        assert(CSSProperty::Get(CSSPropertyID::kFlex).IsWebExposed());
        result->emplace_back(flexShorthand());
      break;
    }
    case CSSPropertyID::kFlexShrink: {
        assert(CSSProperty::Get(CSSPropertyID::kFlex).IsWebExposed());
        result->emplace_back(flexShorthand());
      break;
    }
    case CSSPropertyID::kFlexBasis: {
        assert(CSSProperty::Get(CSSPropertyID::kFlex).IsWebExposed());
        result->emplace_back(flexShorthand());
      break;
    }
    case CSSPropertyID::kFlexDirection: {
        assert(CSSProperty::Get(CSSPropertyID::kFlexFlow).IsWebExposed());
        result->emplace_back(flexFlowShorthand());
      break;
    }
    case CSSPropertyID::kFlexWrap: {
        assert(CSSProperty::Get(CSSPropertyID::kFlexFlow).IsWebExposed());
        result->emplace_back(flexFlowShorthand());
      break;
    }
    case CSSPropertyID::kFontStyle: {
        assert(CSSProperty::Get(CSSPropertyID::kFont).IsWebExposed());
        result->emplace_back(fontShorthand());
      break;
    }
    case CSSPropertyID::kFontVariantLigatures: {
        assert(CSSProperty::Get(CSSPropertyID::kFont).IsWebExposed());
        result->emplace_back(fontShorthand());
        assert(CSSProperty::Get(CSSPropertyID::kFontVariant).IsWebExposed());
        result->emplace_back(fontVariantShorthand());
      break;
    }
    case CSSPropertyID::kFontVariantCaps: {
        assert(CSSProperty::Get(CSSPropertyID::kFont).IsWebExposed());
        result->emplace_back(fontShorthand());
        assert(CSSProperty::Get(CSSPropertyID::kFontVariant).IsWebExposed());
        result->emplace_back(fontVariantShorthand());
      break;
    }
    case CSSPropertyID::kFontVariantNumeric: {
        assert(CSSProperty::Get(CSSPropertyID::kFont).IsWebExposed());
        result->emplace_back(fontShorthand());
        assert(CSSProperty::Get(CSSPropertyID::kFontVariant).IsWebExposed());
        result->emplace_back(fontVariantShorthand());
      break;
    }
    case CSSPropertyID::kFontVariantEastAsian: {
        assert(CSSProperty::Get(CSSPropertyID::kFont).IsWebExposed());
        result->emplace_back(fontShorthand());
        assert(CSSProperty::Get(CSSPropertyID::kFontVariant).IsWebExposed());
        result->emplace_back(fontVariantShorthand());
      break;
    }
    case CSSPropertyID::kFontVariantAlternates: {
        assert(CSSProperty::Get(CSSPropertyID::kFont).IsWebExposed());
        result->emplace_back(fontShorthand());
        assert(CSSProperty::Get(CSSPropertyID::kFontVariant).IsWebExposed());
        result->emplace_back(fontVariantShorthand());
      break;
    }
    case CSSPropertyID::kFontVariantPosition: {
        assert(CSSProperty::Get(CSSPropertyID::kFont).IsWebExposed());
        result->emplace_back(fontShorthand());
        assert(CSSProperty::Get(CSSPropertyID::kFontVariant).IsWebExposed());
        result->emplace_back(fontVariantShorthand());
      break;
    }
    case CSSPropertyID::kFontVariantEmoji: {
        assert(CSSProperty::Get(CSSPropertyID::kFont).IsWebExposed());
        result->emplace_back(fontShorthand());
        assert(CSSProperty::Get(CSSPropertyID::kFontVariant).IsWebExposed());
        result->emplace_back(fontVariantShorthand());
      break;
    }
    case CSSPropertyID::kFontWeight: {
        assert(CSSProperty::Get(CSSPropertyID::kFont).IsWebExposed());
        result->emplace_back(fontShorthand());
      break;
    }
    case CSSPropertyID::kFontStretch: {
        assert(CSSProperty::Get(CSSPropertyID::kFont).IsWebExposed());
        result->emplace_back(fontShorthand());
      break;
    }
    case CSSPropertyID::kFontSize: {
        assert(CSSProperty::Get(CSSPropertyID::kFont).IsWebExposed());
        result->emplace_back(fontShorthand());
      break;
    }
    case CSSPropertyID::kLineHeight: {
        assert(CSSProperty::Get(CSSPropertyID::kFont).IsWebExposed());
        result->emplace_back(fontShorthand());
      break;
    }
    case CSSPropertyID::kFontFamily: {
        assert(CSSProperty::Get(CSSPropertyID::kFont).IsWebExposed());
        result->emplace_back(fontShorthand());
      break;
    }
    case CSSPropertyID::kFontOpticalSizing: {
        assert(CSSProperty::Get(CSSPropertyID::kFont).IsWebExposed());
        result->emplace_back(fontShorthand());
      break;
    }
    case CSSPropertyID::kFontSizeAdjust: {
        assert(CSSProperty::Get(CSSPropertyID::kFont).IsWebExposed());
        result->emplace_back(fontShorthand());
      break;
    }
    case CSSPropertyID::kFontKerning: {
        assert(CSSProperty::Get(CSSPropertyID::kFont).IsWebExposed());
        result->emplace_back(fontShorthand());
      break;
    }
    case CSSPropertyID::kFontFeatureSettings: {
        assert(CSSProperty::Get(CSSPropertyID::kFont).IsWebExposed());
        result->emplace_back(fontShorthand());
      break;
    }
    case CSSPropertyID::kFontVariationSettings: {
        assert(CSSProperty::Get(CSSPropertyID::kFont).IsWebExposed());
        result->emplace_back(fontShorthand());
      break;
    }
    case CSSPropertyID::kFontSynthesisWeight: {
        assert(CSSProperty::Get(CSSPropertyID::kFontSynthesis).IsWebExposed());
        result->emplace_back(fontSynthesisShorthand());
      break;
    }
    case CSSPropertyID::kFontSynthesisStyle: {
        assert(CSSProperty::Get(CSSPropertyID::kFontSynthesis).IsWebExposed());
        result->emplace_back(fontSynthesisShorthand());
      break;
    }
    case CSSPropertyID::kFontSynthesisSmallCaps: {
        assert(CSSProperty::Get(CSSPropertyID::kFontSynthesis).IsWebExposed());
        result->emplace_back(fontSynthesisShorthand());
      break;
    }
    case CSSPropertyID::kRowGap: {
        assert(CSSProperty::Get(CSSPropertyID::kGap).IsWebExposed());
        result->emplace_back(gapShorthand());
      break;
    }
    case CSSPropertyID::kColumnGap: {
        assert(CSSProperty::Get(CSSPropertyID::kGap).IsWebExposed());
        result->emplace_back(gapShorthand());
      break;
    }
    case CSSPropertyID::kGridTemplateRows: {
        assert(CSSProperty::Get(CSSPropertyID::kGrid).IsWebExposed());
        result->emplace_back(gridShorthand());
        assert(CSSProperty::Get(CSSPropertyID::kGridTemplate).IsWebExposed());
        result->emplace_back(gridTemplateShorthand());
      break;
    }
    case CSSPropertyID::kGridTemplateColumns: {
        assert(CSSProperty::Get(CSSPropertyID::kGrid).IsWebExposed());
        result->emplace_back(gridShorthand());
        assert(CSSProperty::Get(CSSPropertyID::kGridTemplate).IsWebExposed());
        result->emplace_back(gridTemplateShorthand());
      break;
    }
    case CSSPropertyID::kGridTemplateAreas: {
        assert(CSSProperty::Get(CSSPropertyID::kGrid).IsWebExposed());
        result->emplace_back(gridShorthand());
        assert(CSSProperty::Get(CSSPropertyID::kGridTemplate).IsWebExposed());
        result->emplace_back(gridTemplateShorthand());
      break;
    }
    case CSSPropertyID::kGridAutoFlow: {
        assert(CSSProperty::Get(CSSPropertyID::kGrid).IsWebExposed());
        result->emplace_back(gridShorthand());
      break;
    }
    case CSSPropertyID::kGridAutoRows: {
        assert(CSSProperty::Get(CSSPropertyID::kGrid).IsWebExposed());
        result->emplace_back(gridShorthand());
      break;
    }
    case CSSPropertyID::kGridAutoColumns: {
        assert(CSSProperty::Get(CSSPropertyID::kGrid).IsWebExposed());
        result->emplace_back(gridShorthand());
      break;
    }
    case CSSPropertyID::kGridRowStart: {
        assert(CSSProperty::Get(CSSPropertyID::kGridArea).IsWebExposed());
        result->emplace_back(gridAreaShorthand());
        assert(CSSProperty::Get(CSSPropertyID::kGridRow).IsWebExposed());
        result->emplace_back(gridRowShorthand());
      break;
    }
    case CSSPropertyID::kGridColumnStart: {
        assert(CSSProperty::Get(CSSPropertyID::kGridArea).IsWebExposed());
        result->emplace_back(gridAreaShorthand());
        assert(CSSProperty::Get(CSSPropertyID::kGridColumn).IsWebExposed());
        result->emplace_back(gridColumnShorthand());
      break;
    }
    case CSSPropertyID::kGridRowEnd: {
        assert(CSSProperty::Get(CSSPropertyID::kGridArea).IsWebExposed());
        result->emplace_back(gridAreaShorthand());
        assert(CSSProperty::Get(CSSPropertyID::kGridRow).IsWebExposed());
        result->emplace_back(gridRowShorthand());
      break;
    }
    case CSSPropertyID::kGridColumnEnd: {
        assert(CSSProperty::Get(CSSPropertyID::kGridArea).IsWebExposed());
        result->emplace_back(gridAreaShorthand());
        assert(CSSProperty::Get(CSSPropertyID::kGridColumn).IsWebExposed());
        result->emplace_back(gridColumnShorthand());
      break;
    }
    case CSSPropertyID::kTop: {
        assert(CSSProperty::Get(CSSPropertyID::kInset).IsWebExposed());
        result->emplace_back(insetShorthand());
      break;
    }
    case CSSPropertyID::kRight: {
        assert(CSSProperty::Get(CSSPropertyID::kInset).IsWebExposed());
        result->emplace_back(insetShorthand());
      break;
    }
    case CSSPropertyID::kBottom: {
        assert(CSSProperty::Get(CSSPropertyID::kInset).IsWebExposed());
        result->emplace_back(insetShorthand());
      break;
    }
    case CSSPropertyID::kLeft: {
        assert(CSSProperty::Get(CSSPropertyID::kInset).IsWebExposed());
        result->emplace_back(insetShorthand());
      break;
    }
    case CSSPropertyID::kInsetBlockStart: {
        assert(CSSProperty::Get(CSSPropertyID::kInsetBlock).IsWebExposed());
        result->emplace_back(insetBlockShorthand());
      break;
    }
    case CSSPropertyID::kInsetBlockEnd: {
        assert(CSSProperty::Get(CSSPropertyID::kInsetBlock).IsWebExposed());
        result->emplace_back(insetBlockShorthand());
      break;
    }
    case CSSPropertyID::kInsetInlineStart: {
        assert(CSSProperty::Get(CSSPropertyID::kInsetInline).IsWebExposed());
        result->emplace_back(insetInlineShorthand());
      break;
    }
    case CSSPropertyID::kInsetInlineEnd: {
        assert(CSSProperty::Get(CSSPropertyID::kInsetInline).IsWebExposed());
        result->emplace_back(insetInlineShorthand());
      break;
    }
    case CSSPropertyID::kMarginTop: {
        assert(CSSProperty::Get(CSSPropertyID::kMargin).IsWebExposed());
        result->emplace_back(marginShorthand());
      break;
    }
    case CSSPropertyID::kMarginRight: {
        assert(CSSProperty::Get(CSSPropertyID::kMargin).IsWebExposed());
        result->emplace_back(marginShorthand());
      break;
    }
    case CSSPropertyID::kMarginBottom: {
        assert(CSSProperty::Get(CSSPropertyID::kMargin).IsWebExposed());
        result->emplace_back(marginShorthand());
      break;
    }
    case CSSPropertyID::kMarginLeft: {
        assert(CSSProperty::Get(CSSPropertyID::kMargin).IsWebExposed());
        result->emplace_back(marginShorthand());
      break;
    }
    case CSSPropertyID::kMarginBlockStart: {
        assert(CSSProperty::Get(CSSPropertyID::kMarginBlock).IsWebExposed());
        result->emplace_back(marginBlockShorthand());
      break;
    }
    case CSSPropertyID::kMarginBlockEnd: {
        assert(CSSProperty::Get(CSSPropertyID::kMarginBlock).IsWebExposed());
        result->emplace_back(marginBlockShorthand());
      break;
    }
    case CSSPropertyID::kMarginInlineStart: {
        assert(CSSProperty::Get(CSSPropertyID::kMarginInline).IsWebExposed());
        result->emplace_back(marginInlineShorthand());
      break;
    }
    case CSSPropertyID::kMarginInlineEnd: {
        assert(CSSProperty::Get(CSSPropertyID::kMarginInline).IsWebExposed());
        result->emplace_back(marginInlineShorthand());
      break;
    }
    case CSSPropertyID::kMarkerStart: {
        assert(CSSProperty::Get(CSSPropertyID::kMarker).IsWebExposed());
        result->emplace_back(markerShorthand());
      break;
    }
    case CSSPropertyID::kMarkerMid: {
        assert(CSSProperty::Get(CSSPropertyID::kMarker).IsWebExposed());
        result->emplace_back(markerShorthand());
      break;
    }
    case CSSPropertyID::kMarkerEnd: {
        assert(CSSProperty::Get(CSSPropertyID::kMarker).IsWebExposed());
        result->emplace_back(markerShorthand());
      break;
    }
    case CSSPropertyID::kOffsetPosition: {
        assert(CSSProperty::Get(CSSPropertyID::kOffset).IsWebExposed());
        result->emplace_back(offsetShorthand());
      break;
    }
    case CSSPropertyID::kOffsetPath: {
        assert(CSSProperty::Get(CSSPropertyID::kOffset).IsWebExposed());
        result->emplace_back(offsetShorthand());
      break;
    }
    case CSSPropertyID::kOffsetDistance: {
        assert(CSSProperty::Get(CSSPropertyID::kOffset).IsWebExposed());
        result->emplace_back(offsetShorthand());
      break;
    }
    case CSSPropertyID::kOffsetRotate: {
        assert(CSSProperty::Get(CSSPropertyID::kOffset).IsWebExposed());
        result->emplace_back(offsetShorthand());
      break;
    }
    case CSSPropertyID::kOffsetAnchor: {
        assert(CSSProperty::Get(CSSPropertyID::kOffset).IsWebExposed());
        result->emplace_back(offsetShorthand());
      break;
    }
    case CSSPropertyID::kOutlineColor: {
        assert(CSSProperty::Get(CSSPropertyID::kOutline).IsWebExposed());
        result->emplace_back(outlineShorthand());
      break;
    }
    case CSSPropertyID::kOutlineStyle: {
        assert(CSSProperty::Get(CSSPropertyID::kOutline).IsWebExposed());
        result->emplace_back(outlineShorthand());
      break;
    }
    case CSSPropertyID::kOutlineWidth: {
        assert(CSSProperty::Get(CSSPropertyID::kOutline).IsWebExposed());
        result->emplace_back(outlineShorthand());
      break;
    }
    case CSSPropertyID::kOverflowX: {
        assert(CSSProperty::Get(CSSPropertyID::kOverflow).IsWebExposed());
        result->emplace_back(overflowShorthand());
      break;
    }
    case CSSPropertyID::kOverflowY: {
        assert(CSSProperty::Get(CSSPropertyID::kOverflow).IsWebExposed());
        result->emplace_back(overflowShorthand());
      break;
    }
    case CSSPropertyID::kPaddingTop: {
        assert(CSSProperty::Get(CSSPropertyID::kPadding).IsWebExposed());
        result->emplace_back(paddingShorthand());
      break;
    }
    case CSSPropertyID::kPaddingRight: {
        assert(CSSProperty::Get(CSSPropertyID::kPadding).IsWebExposed());
        result->emplace_back(paddingShorthand());
      break;
    }
    case CSSPropertyID::kPaddingBottom: {
        assert(CSSProperty::Get(CSSPropertyID::kPadding).IsWebExposed());
        result->emplace_back(paddingShorthand());
      break;
    }
    case CSSPropertyID::kPaddingLeft: {
        assert(CSSProperty::Get(CSSPropertyID::kPadding).IsWebExposed());
        result->emplace_back(paddingShorthand());
      break;
    }
    case CSSPropertyID::kPaddingBlockStart: {
        assert(CSSProperty::Get(CSSPropertyID::kPaddingBlock).IsWebExposed());
        result->emplace_back(paddingBlockShorthand());
      break;
    }
    case CSSPropertyID::kPaddingBlockEnd: {
        assert(CSSProperty::Get(CSSPropertyID::kPaddingBlock).IsWebExposed());
        result->emplace_back(paddingBlockShorthand());
      break;
    }
    case CSSPropertyID::kPaddingInlineStart: {
        assert(CSSProperty::Get(CSSPropertyID::kPaddingInline).IsWebExposed());
        result->emplace_back(paddingInlineShorthand());
      break;
    }
    case CSSPropertyID::kPaddingInlineEnd: {
        assert(CSSProperty::Get(CSSPropertyID::kPaddingInline).IsWebExposed());
        result->emplace_back(paddingInlineShorthand());
      break;
    }
    case CSSPropertyID::kBreakAfter: {
        assert(CSSProperty::Get(CSSPropertyID::kWebkitColumnBreakAfter).IsWebExposed());
        result->emplace_back(webkitColumnBreakAfterShorthand());
        assert(CSSProperty::Get(CSSPropertyID::kPageBreakAfter).IsWebExposed());
        result->emplace_back(pageBreakAfterShorthand());
      break;
    }
    case CSSPropertyID::kBreakBefore: {
        assert(CSSProperty::Get(CSSPropertyID::kWebkitColumnBreakBefore).IsWebExposed());
        result->emplace_back(webkitColumnBreakBeforeShorthand());
        assert(CSSProperty::Get(CSSPropertyID::kPageBreakBefore).IsWebExposed());
        result->emplace_back(pageBreakBeforeShorthand());
      break;
    }
    case CSSPropertyID::kBreakInside: {
        assert(CSSProperty::Get(CSSPropertyID::kWebkitColumnBreakInside).IsWebExposed());
        result->emplace_back(webkitColumnBreakInsideShorthand());
        assert(CSSProperty::Get(CSSPropertyID::kPageBreakInside).IsWebExposed());
        result->emplace_back(pageBreakInsideShorthand());
      break;
    }
    case CSSPropertyID::kAlignContent: {
        assert(CSSProperty::Get(CSSPropertyID::kPlaceContent).IsWebExposed());
        result->emplace_back(placeContentShorthand());
      break;
    }
    case CSSPropertyID::kJustifyContent: {
        assert(CSSProperty::Get(CSSPropertyID::kPlaceContent).IsWebExposed());
        result->emplace_back(placeContentShorthand());
      break;
    }
    case CSSPropertyID::kAlignItems: {
        assert(CSSProperty::Get(CSSPropertyID::kPlaceItems).IsWebExposed());
        result->emplace_back(placeItemsShorthand());
      break;
    }
    case CSSPropertyID::kJustifyItems: {
        assert(CSSProperty::Get(CSSPropertyID::kPlaceItems).IsWebExposed());
        result->emplace_back(placeItemsShorthand());
      break;
    }
    case CSSPropertyID::kAlignSelf: {
        assert(CSSProperty::Get(CSSPropertyID::kPlaceSelf).IsWebExposed());
        result->emplace_back(placeSelfShorthand());
      break;
    }
    case CSSPropertyID::kJustifySelf: {
        assert(CSSProperty::Get(CSSPropertyID::kPlaceSelf).IsWebExposed());
        result->emplace_back(placeSelfShorthand());
      break;
    }
    case CSSPropertyID::kTextDecorationLine: {
        assert(CSSProperty::Get(CSSPropertyID::kTextDecoration).IsWebExposed());
        result->emplace_back(textDecorationShorthand());
      break;
    }
    case CSSPropertyID::kTextDecorationThickness: {
        assert(CSSProperty::Get(CSSPropertyID::kTextDecoration).IsWebExposed());
        result->emplace_back(textDecorationShorthand());
      break;
    }
    case CSSPropertyID::kTextDecorationStyle: {
        assert(CSSProperty::Get(CSSPropertyID::kTextDecoration).IsWebExposed());
        result->emplace_back(textDecorationShorthand());
      break;
    }
    case CSSPropertyID::kTextDecorationColor: {
        assert(CSSProperty::Get(CSSPropertyID::kTextDecoration).IsWebExposed());
        result->emplace_back(textDecorationShorthand());
      break;
    }
    case CSSPropertyID::kTextEmphasisStyle: {
        assert(CSSProperty::Get(CSSPropertyID::kTextEmphasis).IsWebExposed());
        result->emplace_back(textEmphasisShorthand());
      break;
    }
    case CSSPropertyID::kTextEmphasisColor: {
        assert(CSSProperty::Get(CSSPropertyID::kTextEmphasis).IsWebExposed());
        result->emplace_back(textEmphasisShorthand());
      break;
    }
    case CSSPropertyID::kTransitionProperty: {
        assert(CSSProperty::Get(CSSPropertyID::kTransition).IsWebExposed());
        result->emplace_back(transitionShorthand());
      break;
    }
    case CSSPropertyID::kTransitionDuration: {
        assert(CSSProperty::Get(CSSPropertyID::kTransition).IsWebExposed());
        result->emplace_back(transitionShorthand());
      break;
    }
    case CSSPropertyID::kTransitionTimingFunction: {
        assert(CSSProperty::Get(CSSPropertyID::kTransition).IsWebExposed());
        result->emplace_back(transitionShorthand());
      break;
    }
    case CSSPropertyID::kTransitionDelay: {
        assert(CSSProperty::Get(CSSPropertyID::kTransition).IsWebExposed());
        result->emplace_back(transitionShorthand());
      break;
    }
    case CSSPropertyID::kTransitionBehavior: {
        assert(CSSProperty::Get(CSSPropertyID::kTransition).IsWebExposed());
        result->emplace_back(transitionShorthand());
      break;
    }
    case CSSPropertyID::kWhiteSpaceCollapse: {
        assert(CSSProperty::Get(CSSPropertyID::kWhiteSpace).IsWebExposed());
        result->emplace_back(whiteSpaceShorthand());
      break;
    }
    case CSSPropertyID::kTextWrap: {
        assert(CSSProperty::Get(CSSPropertyID::kWhiteSpace).IsWebExposed());
        result->emplace_back(whiteSpaceShorthand());
      break;
    }
    default:
      break;
  }
}
} // namespace webf