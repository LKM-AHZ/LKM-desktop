#ifndef WEBF_CORE_CSS_CSS_VALUE_ID_MAPPINGS_GENERATED_H_
#define WEBF_CORE_CSS_CSS_VALUE_ID_MAPPINGS_GENERATED_H_
#include <cassert>
#include "css_value_keywords.h"
#include "foundation/macros.h"
#include "foundation/macros.h"
#include "core/style/computed_style_base_constants.h"
#include "core/platform/text/text_direction.h"
#include "core/platform/text/writing_mode.h"
#include "core/platform/graphics/graphic_types.h"
namespace webf {
// Do not use these functions directly, use the non-generated versions
// in CSSValueMappings.h
namespace detail {
template <class T>
T cssValueIDToPlatformEnumGenerated(CSSValueID);
template <>
inline EForcedColorAdjust cssValueIDToPlatformEnumGenerated(CSSValueID v) {
  switch (v) {
    case CSSValueID::kAuto:
      return EForcedColorAdjust::kAuto;
    case CSSValueID::kPreserveParentColor:
      return EForcedColorAdjust::kPreserveParentColor;
    default:
      DCHECK_GE(v, CSSValueID::kNone);
      DCHECK_LE(v, CSSValueID::kNone);
      return static_cast<EForcedColorAdjust>(static_cast<int>(v) - static_cast<int>(CSSValueID::kNone) + static_cast<int>(EForcedColorAdjust::kNone));
  }
}
inline CSSValueID platformEnumToCSSValueIDGenerated(EForcedColorAdjust v) {
  switch (v) {
    case EForcedColorAdjust::kAuto:
      return CSSValueID::kAuto;
    case EForcedColorAdjust::kPreserveParentColor:
      return CSSValueID::kPreserveParentColor;
    default:
      DCHECK_GE(v, EForcedColorAdjust::kNone);
      DCHECK_LE(v, EForcedColorAdjust::kNone);
      return static_cast<CSSValueID>(static_cast<int>(v) - static_cast<int>(EForcedColorAdjust::kNone) + static_cast<int>(CSSValueID::kNone));
  }
}
template <>
inline EPosition cssValueIDToPlatformEnumGenerated(CSSValueID v) {
  switch (v) {
    case CSSValueID::kFixed:
      return EPosition::kFixed;
    case CSSValueID::kRelative:
      return EPosition::kRelative;
    case CSSValueID::kStatic:
      return EPosition::kStatic;
    case CSSValueID::kSticky:
      return EPosition::kSticky;
    default:
      DCHECK_GE(v, CSSValueID::kAbsolute);
      DCHECK_LE(v, CSSValueID::kAbsolute);
      return static_cast<EPosition>(static_cast<int>(v) - static_cast<int>(CSSValueID::kAbsolute) + static_cast<int>(EPosition::kAbsolute));
  }
}
inline CSSValueID platformEnumToCSSValueIDGenerated(EPosition v) {
  switch (v) {
    case EPosition::kFixed:
      return CSSValueID::kFixed;
    case EPosition::kRelative:
      return CSSValueID::kRelative;
    case EPosition::kStatic:
      return CSSValueID::kStatic;
    case EPosition::kSticky:
      return CSSValueID::kSticky;
    default:
      DCHECK_GE(v, EPosition::kAbsolute);
      DCHECK_LE(v, EPosition::kAbsolute);
      return static_cast<CSSValueID>(static_cast<int>(v) - static_cast<int>(EPosition::kAbsolute) + static_cast<int>(CSSValueID::kAbsolute));
  }
}
template <>
inline TextDirection cssValueIDToPlatformEnumGenerated(CSSValueID v) {
  DCHECK_GE(v, CSSValueID::kLtr);
  DCHECK_LE(v, CSSValueID::kRtl);
  return static_cast<TextDirection>(static_cast<int>(v) - static_cast<int>(CSSValueID::kLtr) + static_cast<int>(TextDirection::kLtr));
}
inline CSSValueID platformEnumToCSSValueIDGenerated(TextDirection v) {
  DCHECK_GE(v, TextDirection::kLtr);
  DCHECK_LE(v, TextDirection::kRtl);
  return static_cast<CSSValueID>(static_cast<int>(v) - static_cast<int>(TextDirection::kLtr) + static_cast<int>(CSSValueID::kLtr));
}
template <>
inline ETextOrientation cssValueIDToPlatformEnumGenerated(CSSValueID v) {
  switch (v) {
    case CSSValueID::kSideways:
      return ETextOrientation::kSideways;
    case CSSValueID::kUpright:
      return ETextOrientation::kUpright;
    default:
      DCHECK_GE(v, CSSValueID::kMixed);
      DCHECK_LE(v, CSSValueID::kMixed);
      return static_cast<ETextOrientation>(static_cast<int>(v) - static_cast<int>(CSSValueID::kMixed) + static_cast<int>(ETextOrientation::kMixed));
  }
}
inline CSSValueID platformEnumToCSSValueIDGenerated(ETextOrientation v) {
  switch (v) {
    case ETextOrientation::kSideways:
      return CSSValueID::kSideways;
    case ETextOrientation::kUpright:
      return CSSValueID::kUpright;
    default:
      DCHECK_GE(v, ETextOrientation::kMixed);
      DCHECK_LE(v, ETextOrientation::kMixed);
      return static_cast<CSSValueID>(static_cast<int>(v) - static_cast<int>(ETextOrientation::kMixed) + static_cast<int>(CSSValueID::kMixed));
  }
}
template <>
inline WritingMode cssValueIDToPlatformEnumGenerated(CSSValueID v) {
  DCHECK_GE(v, CSSValueID::kHorizontalTb);
  DCHECK_LE(v, CSSValueID::kSidewaysLr);
  return static_cast<WritingMode>(static_cast<int>(v) - static_cast<int>(CSSValueID::kHorizontalTb) + static_cast<int>(WritingMode::kHorizontalTb));
}
inline CSSValueID platformEnumToCSSValueIDGenerated(WritingMode v) {
  DCHECK_GE(v, WritingMode::kHorizontalTb);
  DCHECK_LE(v, WritingMode::kSidewaysLr);
  return static_cast<CSSValueID>(static_cast<int>(v) - static_cast<int>(WritingMode::kHorizontalTb) + static_cast<int>(CSSValueID::kHorizontalTb));
}
template <>
inline EAlignmentBaseline cssValueIDToPlatformEnumGenerated(CSSValueID v) {
  switch (v) {
    case CSSValueID::kMiddle:
      return EAlignmentBaseline::kMiddle;
    case CSSValueID::kAuto:
      return EAlignmentBaseline::kAuto;
    case CSSValueID::kAlphabetic:
      return EAlignmentBaseline::kAlphabetic;
    case CSSValueID::kBeforeEdge:
      return EAlignmentBaseline::kBeforeEdge;
    case CSSValueID::kAfterEdge:
      return EAlignmentBaseline::kAfterEdge;
    case CSSValueID::kCentral:
      return EAlignmentBaseline::kCentral;
    case CSSValueID::kTextBeforeEdge:
      return EAlignmentBaseline::kTextBeforeEdge;
    case CSSValueID::kTextAfterEdge:
      return EAlignmentBaseline::kTextAfterEdge;
    case CSSValueID::kIdeographic:
      return EAlignmentBaseline::kIdeographic;
    case CSSValueID::kHanging:
      return EAlignmentBaseline::kHanging;
    case CSSValueID::kMathematical:
      return EAlignmentBaseline::kMathematical;
    default:
      DCHECK_GE(v, CSSValueID::kBaseline);
      DCHECK_LE(v, CSSValueID::kBaseline);
      return static_cast<EAlignmentBaseline>(static_cast<int>(v) - static_cast<int>(CSSValueID::kBaseline) + static_cast<int>(EAlignmentBaseline::kBaseline));
  }
}
inline CSSValueID platformEnumToCSSValueIDGenerated(EAlignmentBaseline v) {
  switch (v) {
    case EAlignmentBaseline::kMiddle:
      return CSSValueID::kMiddle;
    case EAlignmentBaseline::kAuto:
      return CSSValueID::kAuto;
    case EAlignmentBaseline::kAlphabetic:
      return CSSValueID::kAlphabetic;
    case EAlignmentBaseline::kBeforeEdge:
      return CSSValueID::kBeforeEdge;
    case EAlignmentBaseline::kAfterEdge:
      return CSSValueID::kAfterEdge;
    case EAlignmentBaseline::kCentral:
      return CSSValueID::kCentral;
    case EAlignmentBaseline::kTextBeforeEdge:
      return CSSValueID::kTextBeforeEdge;
    case EAlignmentBaseline::kTextAfterEdge:
      return CSSValueID::kTextAfterEdge;
    case EAlignmentBaseline::kIdeographic:
      return CSSValueID::kIdeographic;
    case EAlignmentBaseline::kHanging:
      return CSSValueID::kHanging;
    case EAlignmentBaseline::kMathematical:
      return CSSValueID::kMathematical;
    default:
      DCHECK_GE(v, EAlignmentBaseline::kBaseline);
      DCHECK_LE(v, EAlignmentBaseline::kBaseline);
      return static_cast<CSSValueID>(static_cast<int>(v) - static_cast<int>(EAlignmentBaseline::kBaseline) + static_cast<int>(CSSValueID::kBaseline));
  }
}
template <>
inline EBackfaceVisibility cssValueIDToPlatformEnumGenerated(CSSValueID v) {
  switch (v) {
    case CSSValueID::kVisible:
      return EBackfaceVisibility::kVisible;
    default:
      DCHECK_GE(v, CSSValueID::kHidden);
      DCHECK_LE(v, CSSValueID::kHidden);
      return static_cast<EBackfaceVisibility>(static_cast<int>(v) - static_cast<int>(CSSValueID::kHidden) + static_cast<int>(EBackfaceVisibility::kHidden));
  }
}
inline CSSValueID platformEnumToCSSValueIDGenerated(EBackfaceVisibility v) {
  switch (v) {
    case EBackfaceVisibility::kVisible:
      return CSSValueID::kVisible;
    default:
      DCHECK_GE(v, EBackfaceVisibility::kHidden);
      DCHECK_LE(v, EBackfaceVisibility::kHidden);
      return static_cast<CSSValueID>(static_cast<int>(v) - static_cast<int>(EBackfaceVisibility::kHidden) + static_cast<int>(CSSValueID::kHidden));
  }
}
template <>
inline EBorderStyle cssValueIDToPlatformEnumGenerated(CSSValueID v) {
  DCHECK_GE(v, CSSValueID::kNone);
  DCHECK_LE(v, CSSValueID::kDouble);
  return static_cast<EBorderStyle>(static_cast<int>(v) - static_cast<int>(CSSValueID::kNone) + static_cast<int>(EBorderStyle::kNone));
}
inline CSSValueID platformEnumToCSSValueIDGenerated(EBorderStyle v) {
  DCHECK_GE(v, EBorderStyle::kNone);
  DCHECK_LE(v, EBorderStyle::kDouble);
  return static_cast<CSSValueID>(static_cast<int>(v) - static_cast<int>(EBorderStyle::kNone) + static_cast<int>(CSSValueID::kNone));
}
template <>
inline EBorderCollapse cssValueIDToPlatformEnumGenerated(CSSValueID v) {
  switch (v) {
    case CSSValueID::kSeparate:
      return EBorderCollapse::kSeparate;
    default:
      DCHECK_GE(v, CSSValueID::kCollapse);
      DCHECK_LE(v, CSSValueID::kCollapse);
      return static_cast<EBorderCollapse>(static_cast<int>(v) - static_cast<int>(CSSValueID::kCollapse) + static_cast<int>(EBorderCollapse::kCollapse));
  }
}
inline CSSValueID platformEnumToCSSValueIDGenerated(EBorderCollapse v) {
  switch (v) {
    case EBorderCollapse::kSeparate:
      return CSSValueID::kSeparate;
    default:
      DCHECK_GE(v, EBorderCollapse::kCollapse);
      DCHECK_LE(v, EBorderCollapse::kCollapse);
      return static_cast<CSSValueID>(static_cast<int>(v) - static_cast<int>(EBorderCollapse::kCollapse) + static_cast<int>(CSSValueID::kCollapse));
  }
}
template <>
inline EBoxDecorationBreak cssValueIDToPlatformEnumGenerated(CSSValueID v) {
  switch (v) {
    case CSSValueID::kSlice:
      return EBoxDecorationBreak::kSlice;
    default:
      DCHECK_GE(v, CSSValueID::kClone);
      DCHECK_LE(v, CSSValueID::kClone);
      return static_cast<EBoxDecorationBreak>(static_cast<int>(v) - static_cast<int>(CSSValueID::kClone) + static_cast<int>(EBoxDecorationBreak::kClone));
  }
}
inline CSSValueID platformEnumToCSSValueIDGenerated(EBoxDecorationBreak v) {
  switch (v) {
    case EBoxDecorationBreak::kSlice:
      return CSSValueID::kSlice;
    default:
      DCHECK_GE(v, EBoxDecorationBreak::kClone);
      DCHECK_LE(v, EBoxDecorationBreak::kClone);
      return static_cast<CSSValueID>(static_cast<int>(v) - static_cast<int>(EBoxDecorationBreak::kClone) + static_cast<int>(CSSValueID::kClone));
  }
}
template <>
inline EBoxSizing cssValueIDToPlatformEnumGenerated(CSSValueID v) {
  switch (v) {
    case CSSValueID::kContentBox:
      return EBoxSizing::kContentBox;
    default:
      DCHECK_GE(v, CSSValueID::kBorderBox);
      DCHECK_LE(v, CSSValueID::kBorderBox);
      return static_cast<EBoxSizing>(static_cast<int>(v) - static_cast<int>(CSSValueID::kBorderBox) + static_cast<int>(EBoxSizing::kBorderBox));
  }
}
inline CSSValueID platformEnumToCSSValueIDGenerated(EBoxSizing v) {
  switch (v) {
    case EBoxSizing::kContentBox:
      return CSSValueID::kContentBox;
    default:
      DCHECK_GE(v, EBoxSizing::kBorderBox);
      DCHECK_LE(v, EBoxSizing::kBorderBox);
      return static_cast<CSSValueID>(static_cast<int>(v) - static_cast<int>(EBoxSizing::kBorderBox) + static_cast<int>(CSSValueID::kBorderBox));
  }
}
template <>
inline EBreakBetween cssValueIDToPlatformEnumGenerated(CSSValueID v) {
  switch (v) {
    case CSSValueID::kLeft:
      return EBreakBetween::kLeft;
    case CSSValueID::kRight:
      return EBreakBetween::kRight;
    case CSSValueID::kAuto:
      return EBreakBetween::kAuto;
    case CSSValueID::kAvoid:
      return EBreakBetween::kAvoid;
    case CSSValueID::kColumn:
      return EBreakBetween::kColumn;
    case CSSValueID::kAvoidPage:
      return EBreakBetween::kAvoidPage;
    case CSSValueID::kVerso:
      return EBreakBetween::kVerso;
    case CSSValueID::kAvoidColumn:
      return EBreakBetween::kAvoidColumn;
    default:
      DCHECK_GE(v, CSSValueID::kPage);
      DCHECK_LE(v, CSSValueID::kRecto);
      return static_cast<EBreakBetween>(static_cast<int>(v) - static_cast<int>(CSSValueID::kPage) + static_cast<int>(EBreakBetween::kPage));
  }
}
inline CSSValueID platformEnumToCSSValueIDGenerated(EBreakBetween v) {
  switch (v) {
    case EBreakBetween::kLeft:
      return CSSValueID::kLeft;
    case EBreakBetween::kRight:
      return CSSValueID::kRight;
    case EBreakBetween::kAuto:
      return CSSValueID::kAuto;
    case EBreakBetween::kAvoid:
      return CSSValueID::kAvoid;
    case EBreakBetween::kColumn:
      return CSSValueID::kColumn;
    case EBreakBetween::kAvoidPage:
      return CSSValueID::kAvoidPage;
    case EBreakBetween::kVerso:
      return CSSValueID::kVerso;
    case EBreakBetween::kAvoidColumn:
      return CSSValueID::kAvoidColumn;
    default:
      DCHECK_GE(v, EBreakBetween::kPage);
      DCHECK_LE(v, EBreakBetween::kRecto);
      return static_cast<CSSValueID>(static_cast<int>(v) - static_cast<int>(EBreakBetween::kPage) + static_cast<int>(CSSValueID::kPage));
  }
}
template <>
inline EBreakInside cssValueIDToPlatformEnumGenerated(CSSValueID v) {
  switch (v) {
    case CSSValueID::kAvoid:
      return EBreakInside::kAvoid;
    case CSSValueID::kAvoidPage:
      return EBreakInside::kAvoidPage;
    case CSSValueID::kAvoidColumn:
      return EBreakInside::kAvoidColumn;
    default:
      DCHECK_GE(v, CSSValueID::kAuto);
      DCHECK_LE(v, CSSValueID::kAuto);
      return static_cast<EBreakInside>(static_cast<int>(v) - static_cast<int>(CSSValueID::kAuto) + static_cast<int>(EBreakInside::kAuto));
  }
}
inline CSSValueID platformEnumToCSSValueIDGenerated(EBreakInside v) {
  switch (v) {
    case EBreakInside::kAvoid:
      return CSSValueID::kAvoid;
    case EBreakInside::kAvoidPage:
      return CSSValueID::kAvoidPage;
    case EBreakInside::kAvoidColumn:
      return CSSValueID::kAvoidColumn;
    default:
      DCHECK_GE(v, EBreakInside::kAuto);
      DCHECK_LE(v, EBreakInside::kAuto);
      return static_cast<CSSValueID>(static_cast<int>(v) - static_cast<int>(EBreakInside::kAuto) + static_cast<int>(CSSValueID::kAuto));
  }
}
template <>
inline EBufferedRendering cssValueIDToPlatformEnumGenerated(CSSValueID v) {
  switch (v) {
    case CSSValueID::kStatic:
      return EBufferedRendering::kStatic;
    case CSSValueID::kDynamic:
      return EBufferedRendering::kDynamic;
    default:
      DCHECK_GE(v, CSSValueID::kAuto);
      DCHECK_LE(v, CSSValueID::kAuto);
      return static_cast<EBufferedRendering>(static_cast<int>(v) - static_cast<int>(CSSValueID::kAuto) + static_cast<int>(EBufferedRendering::kAuto));
  }
}
inline CSSValueID platformEnumToCSSValueIDGenerated(EBufferedRendering v) {
  switch (v) {
    case EBufferedRendering::kStatic:
      return CSSValueID::kStatic;
    case EBufferedRendering::kDynamic:
      return CSSValueID::kDynamic;
    default:
      DCHECK_GE(v, EBufferedRendering::kAuto);
      DCHECK_LE(v, EBufferedRendering::kAuto);
      return static_cast<CSSValueID>(static_cast<int>(v) - static_cast<int>(EBufferedRendering::kAuto) + static_cast<int>(CSSValueID::kAuto));
  }
}
template <>
inline ECaptionSide cssValueIDToPlatformEnumGenerated(CSSValueID v) {
  DCHECK_GE(v, CSSValueID::kTop);
  DCHECK_LE(v, CSSValueID::kBottom);
  return static_cast<ECaptionSide>(static_cast<int>(v) - static_cast<int>(CSSValueID::kTop) + static_cast<int>(ECaptionSide::kTop));
}
inline CSSValueID platformEnumToCSSValueIDGenerated(ECaptionSide v) {
  DCHECK_GE(v, ECaptionSide::kTop);
  DCHECK_LE(v, ECaptionSide::kBottom);
  return static_cast<CSSValueID>(static_cast<int>(v) - static_cast<int>(ECaptionSide::kTop) + static_cast<int>(CSSValueID::kTop));
}
template <>
inline EClear cssValueIDToPlatformEnumGenerated(CSSValueID v) {
  switch (v) {
    case CSSValueID::kNone:
      return EClear::kNone;
    case CSSValueID::kInlineStart:
      return EClear::kInlineStart;
    case CSSValueID::kInlineEnd:
      return EClear::kInlineEnd;
    case CSSValueID::kBoth:
      return EClear::kBoth;
    default:
      DCHECK_GE(v, CSSValueID::kLeft);
      DCHECK_LE(v, CSSValueID::kRight);
      return static_cast<EClear>(static_cast<int>(v) - static_cast<int>(CSSValueID::kLeft) + static_cast<int>(EClear::kLeft));
  }
}
inline CSSValueID platformEnumToCSSValueIDGenerated(EClear v) {
  switch (v) {
    case EClear::kNone:
      return CSSValueID::kNone;
    case EClear::kInlineStart:
      return CSSValueID::kInlineStart;
    case EClear::kInlineEnd:
      return CSSValueID::kInlineEnd;
    case EClear::kBoth:
      return CSSValueID::kBoth;
    default:
      DCHECK_GE(v, EClear::kLeft);
      DCHECK_LE(v, EClear::kRight);
      return static_cast<CSSValueID>(static_cast<int>(v) - static_cast<int>(EClear::kLeft) + static_cast<int>(CSSValueID::kLeft));
  }
}
template <>
inline EColorInterpolation cssValueIDToPlatformEnumGenerated(CSSValueID v) {
  switch (v) {
    case CSSValueID::kAuto:
      return EColorInterpolation::kAuto;
    default:
      DCHECK_GE(v, CSSValueID::kSrgb);
      DCHECK_LE(v, CSSValueID::kLinearrgb);
      return static_cast<EColorInterpolation>(static_cast<int>(v) - static_cast<int>(CSSValueID::kSrgb) + static_cast<int>(EColorInterpolation::kSrgb));
  }
}
inline CSSValueID platformEnumToCSSValueIDGenerated(EColorInterpolation v) {
  switch (v) {
    case EColorInterpolation::kAuto:
      return CSSValueID::kAuto;
    default:
      DCHECK_GE(v, EColorInterpolation::kSrgb);
      DCHECK_LE(v, EColorInterpolation::kLinearrgb);
      return static_cast<CSSValueID>(static_cast<int>(v) - static_cast<int>(EColorInterpolation::kSrgb) + static_cast<int>(CSSValueID::kSrgb));
  }
}
template <>
inline EColorRendering cssValueIDToPlatformEnumGenerated(CSSValueID v) {
  switch (v) {
    case CSSValueID::kOptimizespeed:
      return EColorRendering::kOptimizespeed;
    case CSSValueID::kOptimizequality:
      return EColorRendering::kOptimizequality;
    default:
      DCHECK_GE(v, CSSValueID::kAuto);
      DCHECK_LE(v, CSSValueID::kAuto);
      return static_cast<EColorRendering>(static_cast<int>(v) - static_cast<int>(CSSValueID::kAuto) + static_cast<int>(EColorRendering::kAuto));
  }
}
inline CSSValueID platformEnumToCSSValueIDGenerated(EColorRendering v) {
  switch (v) {
    case EColorRendering::kOptimizespeed:
      return CSSValueID::kOptimizespeed;
    case EColorRendering::kOptimizequality:
      return CSSValueID::kOptimizequality;
    default:
      DCHECK_GE(v, EColorRendering::kAuto);
      DCHECK_LE(v, EColorRendering::kAuto);
      return static_cast<CSSValueID>(static_cast<int>(v) - static_cast<int>(EColorRendering::kAuto) + static_cast<int>(CSSValueID::kAuto));
  }
}
template <>
inline EColumnFill cssValueIDToPlatformEnumGenerated(CSSValueID v) {
  switch (v) {
    case CSSValueID::kBalance:
      return EColumnFill::kBalance;
    default:
      DCHECK_GE(v, CSSValueID::kAuto);
      DCHECK_LE(v, CSSValueID::kAuto);
      return static_cast<EColumnFill>(static_cast<int>(v) - static_cast<int>(CSSValueID::kAuto) + static_cast<int>(EColumnFill::kAuto));
  }
}
inline CSSValueID platformEnumToCSSValueIDGenerated(EColumnFill v) {
  switch (v) {
    case EColumnFill::kBalance:
      return CSSValueID::kBalance;
    default:
      DCHECK_GE(v, EColumnFill::kAuto);
      DCHECK_LE(v, EColumnFill::kAuto);
      return static_cast<CSSValueID>(static_cast<int>(v) - static_cast<int>(EColumnFill::kAuto) + static_cast<int>(CSSValueID::kAuto));
  }
}
template <>
inline EColumnSpan cssValueIDToPlatformEnumGenerated(CSSValueID v) {
  switch (v) {
    case CSSValueID::kAll:
      return EColumnSpan::kAll;
    default:
      DCHECK_GE(v, CSSValueID::kNone);
      DCHECK_LE(v, CSSValueID::kNone);
      return static_cast<EColumnSpan>(static_cast<int>(v) - static_cast<int>(CSSValueID::kNone) + static_cast<int>(EColumnSpan::kNone));
  }
}
inline CSSValueID platformEnumToCSSValueIDGenerated(EColumnSpan v) {
  switch (v) {
    case EColumnSpan::kAll:
      return CSSValueID::kAll;
    default:
      DCHECK_GE(v, EColumnSpan::kNone);
      DCHECK_LE(v, EColumnSpan::kNone);
      return static_cast<CSSValueID>(static_cast<int>(v) - static_cast<int>(EColumnSpan::kNone) + static_cast<int>(CSSValueID::kNone));
  }
}
template <>
inline EContentVisibility cssValueIDToPlatformEnumGenerated(CSSValueID v) {
  switch (v) {
    case CSSValueID::kAuto:
      return EContentVisibility::kAuto;
    case CSSValueID::kVisible:
      return EContentVisibility::kVisible;
    default:
      DCHECK_GE(v, CSSValueID::kHidden);
      DCHECK_LE(v, CSSValueID::kHidden);
      return static_cast<EContentVisibility>(static_cast<int>(v) - static_cast<int>(CSSValueID::kHidden) + static_cast<int>(EContentVisibility::kHidden));
  }
}
inline CSSValueID platformEnumToCSSValueIDGenerated(EContentVisibility v) {
  switch (v) {
    case EContentVisibility::kAuto:
      return CSSValueID::kAuto;
    case EContentVisibility::kVisible:
      return CSSValueID::kVisible;
    default:
      DCHECK_GE(v, EContentVisibility::kHidden);
      DCHECK_LE(v, EContentVisibility::kHidden);
      return static_cast<CSSValueID>(static_cast<int>(v) - static_cast<int>(EContentVisibility::kHidden) + static_cast<int>(CSSValueID::kHidden));
  }
}
template <>
inline EDominantBaseline cssValueIDToPlatformEnumGenerated(CSSValueID v) {
  switch (v) {
    case CSSValueID::kMiddle:
      return EDominantBaseline::kMiddle;
    case CSSValueID::kAuto:
      return EDominantBaseline::kAuto;
    case CSSValueID::kAlphabetic:
      return EDominantBaseline::kAlphabetic;
    case CSSValueID::kCentral:
      return EDominantBaseline::kCentral;
    case CSSValueID::kTextBeforeEdge:
      return EDominantBaseline::kTextBeforeEdge;
    case CSSValueID::kTextAfterEdge:
      return EDominantBaseline::kTextAfterEdge;
    case CSSValueID::kIdeographic:
      return EDominantBaseline::kIdeographic;
    case CSSValueID::kHanging:
      return EDominantBaseline::kHanging;
    case CSSValueID::kMathematical:
      return EDominantBaseline::kMathematical;
    default:
      DCHECK_GE(v, CSSValueID::kUseScript);
      DCHECK_LE(v, CSSValueID::kResetSize);
      return static_cast<EDominantBaseline>(static_cast<int>(v) - static_cast<int>(CSSValueID::kUseScript) + static_cast<int>(EDominantBaseline::kUseScript));
  }
}
inline CSSValueID platformEnumToCSSValueIDGenerated(EDominantBaseline v) {
  switch (v) {
    case EDominantBaseline::kMiddle:
      return CSSValueID::kMiddle;
    case EDominantBaseline::kAuto:
      return CSSValueID::kAuto;
    case EDominantBaseline::kAlphabetic:
      return CSSValueID::kAlphabetic;
    case EDominantBaseline::kCentral:
      return CSSValueID::kCentral;
    case EDominantBaseline::kTextBeforeEdge:
      return CSSValueID::kTextBeforeEdge;
    case EDominantBaseline::kTextAfterEdge:
      return CSSValueID::kTextAfterEdge;
    case EDominantBaseline::kIdeographic:
      return CSSValueID::kIdeographic;
    case EDominantBaseline::kHanging:
      return CSSValueID::kHanging;
    case EDominantBaseline::kMathematical:
      return CSSValueID::kMathematical;
    default:
      DCHECK_GE(v, EDominantBaseline::kUseScript);
      DCHECK_LE(v, EDominantBaseline::kResetSize);
      return static_cast<CSSValueID>(static_cast<int>(v) - static_cast<int>(EDominantBaseline::kUseScript) + static_cast<int>(CSSValueID::kUseScript));
  }
}
template <>
inline EEmptyCells cssValueIDToPlatformEnumGenerated(CSSValueID v) {
  switch (v) {
    case CSSValueID::kShow:
      return EEmptyCells::kShow;
    default:
      DCHECK_GE(v, CSSValueID::kHide);
      DCHECK_LE(v, CSSValueID::kHide);
      return static_cast<EEmptyCells>(static_cast<int>(v) - static_cast<int>(CSSValueID::kHide) + static_cast<int>(EEmptyCells::kHide));
  }
}
inline CSSValueID platformEnumToCSSValueIDGenerated(EEmptyCells v) {
  switch (v) {
    case EEmptyCells::kShow:
      return CSSValueID::kShow;
    default:
      DCHECK_GE(v, EEmptyCells::kHide);
      DCHECK_LE(v, EEmptyCells::kHide);
      return static_cast<CSSValueID>(static_cast<int>(v) - static_cast<int>(EEmptyCells::kHide) + static_cast<int>(CSSValueID::kHide));
  }
}
template <>
inline EFieldSizing cssValueIDToPlatformEnumGenerated(CSSValueID v) {
  switch (v) {
    case CSSValueID::kContent:
      return EFieldSizing::kContent;
    default:
      DCHECK_GE(v, CSSValueID::kFixed);
      DCHECK_LE(v, CSSValueID::kFixed);
      return static_cast<EFieldSizing>(static_cast<int>(v) - static_cast<int>(CSSValueID::kFixed) + static_cast<int>(EFieldSizing::kFixed));
  }
}
inline CSSValueID platformEnumToCSSValueIDGenerated(EFieldSizing v) {
  switch (v) {
    case EFieldSizing::kContent:
      return CSSValueID::kContent;
    default:
      DCHECK_GE(v, EFieldSizing::kFixed);
      DCHECK_LE(v, EFieldSizing::kFixed);
      return static_cast<CSSValueID>(static_cast<int>(v) - static_cast<int>(EFieldSizing::kFixed) + static_cast<int>(CSSValueID::kFixed));
  }
}
template <>
inline EFlexDirection cssValueIDToPlatformEnumGenerated(CSSValueID v) {
  DCHECK_GE(v, CSSValueID::kRow);
  DCHECK_LE(v, CSSValueID::kColumnReverse);
  return static_cast<EFlexDirection>(static_cast<int>(v) - static_cast<int>(CSSValueID::kRow) + static_cast<int>(EFlexDirection::kRow));
}
inline CSSValueID platformEnumToCSSValueIDGenerated(EFlexDirection v) {
  DCHECK_GE(v, EFlexDirection::kRow);
  DCHECK_LE(v, EFlexDirection::kColumnReverse);
  return static_cast<CSSValueID>(static_cast<int>(v) - static_cast<int>(EFlexDirection::kRow) + static_cast<int>(CSSValueID::kRow));
}
template <>
inline EFlexWrap cssValueIDToPlatformEnumGenerated(CSSValueID v) {
  switch (v) {
    case CSSValueID::kNowrap:
      return EFlexWrap::kNowrap;
    default:
      DCHECK_GE(v, CSSValueID::kWrap);
      DCHECK_LE(v, CSSValueID::kWrapReverse);
      return static_cast<EFlexWrap>(static_cast<int>(v) - static_cast<int>(CSSValueID::kWrap) + static_cast<int>(EFlexWrap::kWrap));
  }
}
inline CSSValueID platformEnumToCSSValueIDGenerated(EFlexWrap v) {
  switch (v) {
    case EFlexWrap::kNowrap:
      return CSSValueID::kNowrap;
    default:
      DCHECK_GE(v, EFlexWrap::kWrap);
      DCHECK_LE(v, EFlexWrap::kWrapReverse);
      return static_cast<CSSValueID>(static_cast<int>(v) - static_cast<int>(EFlexWrap::kWrap) + static_cast<int>(CSSValueID::kWrap));
  }
}
template <>
inline EFloat cssValueIDToPlatformEnumGenerated(CSSValueID v) {
  switch (v) {
    case CSSValueID::kNone:
      return EFloat::kNone;
    case CSSValueID::kInlineStart:
      return EFloat::kInlineStart;
    case CSSValueID::kInlineEnd:
      return EFloat::kInlineEnd;
    default:
      DCHECK_GE(v, CSSValueID::kLeft);
      DCHECK_LE(v, CSSValueID::kRight);
      return static_cast<EFloat>(static_cast<int>(v) - static_cast<int>(CSSValueID::kLeft) + static_cast<int>(EFloat::kLeft));
  }
}
inline CSSValueID platformEnumToCSSValueIDGenerated(EFloat v) {
  switch (v) {
    case EFloat::kNone:
      return CSSValueID::kNone;
    case EFloat::kInlineStart:
      return CSSValueID::kInlineStart;
    case EFloat::kInlineEnd:
      return CSSValueID::kInlineEnd;
    default:
      DCHECK_GE(v, EFloat::kLeft);
      DCHECK_LE(v, EFloat::kRight);
      return static_cast<CSSValueID>(static_cast<int>(v) - static_cast<int>(EFloat::kLeft) + static_cast<int>(CSSValueID::kLeft));
  }
}
template <>
inline EImageRendering cssValueIDToPlatformEnumGenerated(CSSValueID v) {
  switch (v) {
    case CSSValueID::kOptimizespeed:
      return EImageRendering::kOptimizespeed;
    case CSSValueID::kOptimizequality:
      return EImageRendering::kOptimizequality;
    case CSSValueID::kPixelated:
      return EImageRendering::kPixelated;
    case CSSValueID::kWebkitOptimizeContrast:
      return EImageRendering::kWebkitOptimizeContrast;
    default:
      DCHECK_GE(v, CSSValueID::kAuto);
      DCHECK_LE(v, CSSValueID::kAuto);
      return static_cast<EImageRendering>(static_cast<int>(v) - static_cast<int>(CSSValueID::kAuto) + static_cast<int>(EImageRendering::kAuto));
  }
}
inline CSSValueID platformEnumToCSSValueIDGenerated(EImageRendering v) {
  switch (v) {
    case EImageRendering::kOptimizespeed:
      return CSSValueID::kOptimizespeed;
    case EImageRendering::kOptimizequality:
      return CSSValueID::kOptimizequality;
    case EImageRendering::kPixelated:
      return CSSValueID::kPixelated;
    case EImageRendering::kWebkitOptimizeContrast:
      return CSSValueID::kWebkitOptimizeContrast;
    default:
      DCHECK_GE(v, EImageRendering::kAuto);
      DCHECK_LE(v, EImageRendering::kAuto);
      return static_cast<CSSValueID>(static_cast<int>(v) - static_cast<int>(EImageRendering::kAuto) + static_cast<int>(CSSValueID::kAuto));
  }
}
template <>
inline EIsolation cssValueIDToPlatformEnumGenerated(CSSValueID v) {
  switch (v) {
    case CSSValueID::kIsolate:
      return EIsolation::kIsolate;
    default:
      DCHECK_GE(v, CSSValueID::kAuto);
      DCHECK_LE(v, CSSValueID::kAuto);
      return static_cast<EIsolation>(static_cast<int>(v) - static_cast<int>(CSSValueID::kAuto) + static_cast<int>(EIsolation::kAuto));
  }
}
inline CSSValueID platformEnumToCSSValueIDGenerated(EIsolation v) {
  switch (v) {
    case EIsolation::kIsolate:
      return CSSValueID::kIsolate;
    default:
      DCHECK_GE(v, EIsolation::kAuto);
      DCHECK_LE(v, EIsolation::kAuto);
      return static_cast<CSSValueID>(static_cast<int>(v) - static_cast<int>(EIsolation::kAuto) + static_cast<int>(CSSValueID::kAuto));
  }
}
template <>
inline EListStyleType cssValueIDToPlatformEnumGenerated(CSSValueID v) {
  switch (v) {
    case CSSValueID::kNone:
      return EListStyleType::kNone;
    default:
      DCHECK_GE(v, CSSValueID::kDisc);
      DCHECK_LE(v, CSSValueID::kUpperRoman);
      return static_cast<EListStyleType>(static_cast<int>(v) - static_cast<int>(CSSValueID::kDisc) + static_cast<int>(EListStyleType::kDisc));
  }
}
inline CSSValueID platformEnumToCSSValueIDGenerated(EListStyleType v) {
  switch (v) {
    case EListStyleType::kNone:
      return CSSValueID::kNone;
    default:
      DCHECK_GE(v, EListStyleType::kDisc);
      DCHECK_LE(v, EListStyleType::kUpperRoman);
      return static_cast<CSSValueID>(static_cast<int>(v) - static_cast<int>(EListStyleType::kDisc) + static_cast<int>(CSSValueID::kDisc));
  }
}
template <>
inline EMathShift cssValueIDToPlatformEnumGenerated(CSSValueID v) {
  switch (v) {
    case CSSValueID::kCompact:
      return EMathShift::kCompact;
    default:
      DCHECK_GE(v, CSSValueID::kNormal);
      DCHECK_LE(v, CSSValueID::kNormal);
      return static_cast<EMathShift>(static_cast<int>(v) - static_cast<int>(CSSValueID::kNormal) + static_cast<int>(EMathShift::kNormal));
  }
}
inline CSSValueID platformEnumToCSSValueIDGenerated(EMathShift v) {
  switch (v) {
    case EMathShift::kCompact:
      return CSSValueID::kCompact;
    default:
      DCHECK_GE(v, EMathShift::kNormal);
      DCHECK_LE(v, EMathShift::kNormal);
      return static_cast<CSSValueID>(static_cast<int>(v) - static_cast<int>(EMathShift::kNormal) + static_cast<int>(CSSValueID::kNormal));
  }
}
template <>
inline EMathStyle cssValueIDToPlatformEnumGenerated(CSSValueID v) {
  switch (v) {
    case CSSValueID::kCompact:
      return EMathStyle::kCompact;
    default:
      DCHECK_GE(v, CSSValueID::kNormal);
      DCHECK_LE(v, CSSValueID::kNormal);
      return static_cast<EMathStyle>(static_cast<int>(v) - static_cast<int>(CSSValueID::kNormal) + static_cast<int>(EMathStyle::kNormal));
  }
}
inline CSSValueID platformEnumToCSSValueIDGenerated(EMathStyle v) {
  switch (v) {
    case EMathStyle::kCompact:
      return CSSValueID::kCompact;
    default:
      DCHECK_GE(v, EMathStyle::kNormal);
      DCHECK_LE(v, EMathStyle::kNormal);
      return static_cast<CSSValueID>(static_cast<int>(v) - static_cast<int>(EMathStyle::kNormal) + static_cast<int>(CSSValueID::kNormal));
  }
}
template <>
inline BlendMode cssValueIDToPlatformEnumGenerated(CSSValueID v) {
  switch (v) {
    case CSSValueID::kNormal:
      return BlendMode::kNormal;
    case CSSValueID::kPlusLighter:
      return BlendMode::kPlusLighter;
    case CSSValueID::kOverlay:
      return BlendMode::kOverlay;
    case CSSValueID::kMultiply:
      return BlendMode::kMultiply;
    case CSSValueID::kScreen:
      return BlendMode::kScreen;
    default:
      DCHECK_GE(v, CSSValueID::kDarken);
      DCHECK_LE(v, CSSValueID::kLuminosity);
      return static_cast<BlendMode>(static_cast<int>(v) - static_cast<int>(CSSValueID::kDarken) + static_cast<int>(BlendMode::kDarken));
  }
}
inline CSSValueID platformEnumToCSSValueIDGenerated(BlendMode v) {
  switch (v) {
    case BlendMode::kNormal:
      return CSSValueID::kNormal;
    case BlendMode::kPlusLighter:
      return CSSValueID::kPlusLighter;
    case BlendMode::kOverlay:
      return CSSValueID::kOverlay;
    case BlendMode::kMultiply:
      return CSSValueID::kMultiply;
    case BlendMode::kScreen:
      return CSSValueID::kScreen;
    default:
      DCHECK_GE(v, BlendMode::kDarken);
      DCHECK_LE(v, BlendMode::kLuminosity);
      return static_cast<CSSValueID>(static_cast<int>(v) - static_cast<int>(BlendMode::kDarken) + static_cast<int>(CSSValueID::kDarken));
  }
}
template <>
inline EObjectFit cssValueIDToPlatformEnumGenerated(CSSValueID v) {
  switch (v) {
    case CSSValueID::kNone:
      return EObjectFit::kNone;
    case CSSValueID::kFill:
      return EObjectFit::kFill;
    case CSSValueID::kScaleDown:
      return EObjectFit::kScaleDown;
    default:
      DCHECK_GE(v, CSSValueID::kContain);
      DCHECK_LE(v, CSSValueID::kCover);
      return static_cast<EObjectFit>(static_cast<int>(v) - static_cast<int>(CSSValueID::kContain) + static_cast<int>(EObjectFit::kContain));
  }
}
inline CSSValueID platformEnumToCSSValueIDGenerated(EObjectFit v) {
  switch (v) {
    case EObjectFit::kNone:
      return CSSValueID::kNone;
    case EObjectFit::kFill:
      return CSSValueID::kFill;
    case EObjectFit::kScaleDown:
      return CSSValueID::kScaleDown;
    default:
      DCHECK_GE(v, EObjectFit::kContain);
      DCHECK_LE(v, EObjectFit::kCover);
      return static_cast<CSSValueID>(static_cast<int>(v) - static_cast<int>(EObjectFit::kContain) + static_cast<int>(CSSValueID::kContain));
  }
}
template <>
inline EOriginTrialTestProperty cssValueIDToPlatformEnumGenerated(CSSValueID v) {
  switch (v) {
    case CSSValueID::kNormal:
      return EOriginTrialTestProperty::kNormal;
    default:
      DCHECK_GE(v, CSSValueID::kNone);
      DCHECK_LE(v, CSSValueID::kNone);
      return static_cast<EOriginTrialTestProperty>(static_cast<int>(v) - static_cast<int>(CSSValueID::kNone) + static_cast<int>(EOriginTrialTestProperty::kNone));
  }
}
inline CSSValueID platformEnumToCSSValueIDGenerated(EOriginTrialTestProperty v) {
  switch (v) {
    case EOriginTrialTestProperty::kNormal:
      return CSSValueID::kNormal;
    default:
      DCHECK_GE(v, EOriginTrialTestProperty::kNone);
      DCHECK_LE(v, EOriginTrialTestProperty::kNone);
      return static_cast<CSSValueID>(static_cast<int>(v) - static_cast<int>(EOriginTrialTestProperty::kNone) + static_cast<int>(CSSValueID::kNone));
  }
}
template <>
inline EOverflowAnchor cssValueIDToPlatformEnumGenerated(CSSValueID v) {
  switch (v) {
    case CSSValueID::kAuto:
      return EOverflowAnchor::kAuto;
    case CSSValueID::kVisible:
      return EOverflowAnchor::kVisible;
    default:
      DCHECK_GE(v, CSSValueID::kNone);
      DCHECK_LE(v, CSSValueID::kNone);
      return static_cast<EOverflowAnchor>(static_cast<int>(v) - static_cast<int>(CSSValueID::kNone) + static_cast<int>(EOverflowAnchor::kNone));
  }
}
inline CSSValueID platformEnumToCSSValueIDGenerated(EOverflowAnchor v) {
  switch (v) {
    case EOverflowAnchor::kAuto:
      return CSSValueID::kAuto;
    case EOverflowAnchor::kVisible:
      return CSSValueID::kVisible;
    default:
      DCHECK_GE(v, EOverflowAnchor::kNone);
      DCHECK_LE(v, EOverflowAnchor::kNone);
      return static_cast<CSSValueID>(static_cast<int>(v) - static_cast<int>(EOverflowAnchor::kNone) + static_cast<int>(CSSValueID::kNone));
  }
}
template <>
inline EOverflowWrap cssValueIDToPlatformEnumGenerated(CSSValueID v) {
  switch (v) {
    case CSSValueID::kBreakWord:
      return EOverflowWrap::kBreakWord;
    case CSSValueID::kAnywhere:
      return EOverflowWrap::kAnywhere;
    default:
      DCHECK_GE(v, CSSValueID::kNormal);
      DCHECK_LE(v, CSSValueID::kNormal);
      return static_cast<EOverflowWrap>(static_cast<int>(v) - static_cast<int>(CSSValueID::kNormal) + static_cast<int>(EOverflowWrap::kNormal));
  }
}
inline CSSValueID platformEnumToCSSValueIDGenerated(EOverflowWrap v) {
  switch (v) {
    case EOverflowWrap::kBreakWord:
      return CSSValueID::kBreakWord;
    case EOverflowWrap::kAnywhere:
      return CSSValueID::kAnywhere;
    default:
      DCHECK_GE(v, EOverflowWrap::kNormal);
      DCHECK_LE(v, EOverflowWrap::kNormal);
      return static_cast<CSSValueID>(static_cast<int>(v) - static_cast<int>(EOverflowWrap::kNormal) + static_cast<int>(CSSValueID::kNormal));
  }
}
template <>
inline EOverflow cssValueIDToPlatformEnumGenerated(CSSValueID v) {
  switch (v) {
    case CSSValueID::kAuto:
      return EOverflow::kAuto;
    case CSSValueID::kVisible:
      return EOverflow::kVisible;
    case CSSValueID::kOverlay:
      return EOverflow::kOverlay;
    case CSSValueID::kScroll:
      return EOverflow::kScroll;
    case CSSValueID::kClip:
      return EOverflow::kClip;
    default:
      DCHECK_GE(v, CSSValueID::kHidden);
      DCHECK_LE(v, CSSValueID::kHidden);
      return static_cast<EOverflow>(static_cast<int>(v) - static_cast<int>(CSSValueID::kHidden) + static_cast<int>(EOverflow::kHidden));
  }
}
inline CSSValueID platformEnumToCSSValueIDGenerated(EOverflow v) {
  switch (v) {
    case EOverflow::kAuto:
      return CSSValueID::kAuto;
    case EOverflow::kVisible:
      return CSSValueID::kVisible;
    case EOverflow::kOverlay:
      return CSSValueID::kOverlay;
    case EOverflow::kScroll:
      return CSSValueID::kScroll;
    case EOverflow::kClip:
      return CSSValueID::kClip;
    default:
      DCHECK_GE(v, EOverflow::kHidden);
      DCHECK_LE(v, EOverflow::kHidden);
      return static_cast<CSSValueID>(static_cast<int>(v) - static_cast<int>(EOverflow::kHidden) + static_cast<int>(CSSValueID::kHidden));
  }
}
template <>
inline EOverlay cssValueIDToPlatformEnumGenerated(CSSValueID v) {
  switch (v) {
    case CSSValueID::kAuto:
      return EOverlay::kAuto;
    default:
      DCHECK_GE(v, CSSValueID::kNone);
      DCHECK_LE(v, CSSValueID::kNone);
      return static_cast<EOverlay>(static_cast<int>(v) - static_cast<int>(CSSValueID::kNone) + static_cast<int>(EOverlay::kNone));
  }
}
inline CSSValueID platformEnumToCSSValueIDGenerated(EOverlay v) {
  switch (v) {
    case EOverlay::kAuto:
      return CSSValueID::kAuto;
    default:
      DCHECK_GE(v, EOverlay::kNone);
      DCHECK_LE(v, EOverlay::kNone);
      return static_cast<CSSValueID>(static_cast<int>(v) - static_cast<int>(EOverlay::kNone) + static_cast<int>(CSSValueID::kNone));
  }
}
template <>
inline EPointerEvents cssValueIDToPlatformEnumGenerated(CSSValueID v) {
  switch (v) {
    case CSSValueID::kAll:
      return EPointerEvents::kAll;
    case CSSValueID::kAuto:
      return EPointerEvents::kAuto;
    case CSSValueID::kVisible:
      return EPointerEvents::kVisible;
    case CSSValueID::kVisiblepainted:
      return EPointerEvents::kVisiblepainted;
    case CSSValueID::kVisiblefill:
      return EPointerEvents::kVisiblefill;
    case CSSValueID::kVisiblestroke:
      return EPointerEvents::kVisiblestroke;
    case CSSValueID::kPainted:
      return EPointerEvents::kPainted;
    case CSSValueID::kFill:
      return EPointerEvents::kFill;
    case CSSValueID::kStroke:
      return EPointerEvents::kStroke;
    case CSSValueID::kBoundingBox:
      return EPointerEvents::kBoundingBox;
    default:
      DCHECK_GE(v, CSSValueID::kNone);
      DCHECK_LE(v, CSSValueID::kNone);
      return static_cast<EPointerEvents>(static_cast<int>(v) - static_cast<int>(CSSValueID::kNone) + static_cast<int>(EPointerEvents::kNone));
  }
}
inline CSSValueID platformEnumToCSSValueIDGenerated(EPointerEvents v) {
  switch (v) {
    case EPointerEvents::kAll:
      return CSSValueID::kAll;
    case EPointerEvents::kAuto:
      return CSSValueID::kAuto;
    case EPointerEvents::kVisible:
      return CSSValueID::kVisible;
    case EPointerEvents::kVisiblepainted:
      return CSSValueID::kVisiblepainted;
    case EPointerEvents::kVisiblefill:
      return CSSValueID::kVisiblefill;
    case EPointerEvents::kVisiblestroke:
      return CSSValueID::kVisiblestroke;
    case EPointerEvents::kPainted:
      return CSSValueID::kPainted;
    case EPointerEvents::kFill:
      return CSSValueID::kFill;
    case EPointerEvents::kStroke:
      return CSSValueID::kStroke;
    case EPointerEvents::kBoundingBox:
      return CSSValueID::kBoundingBox;
    default:
      DCHECK_GE(v, EPointerEvents::kNone);
      DCHECK_LE(v, EPointerEvents::kNone);
      return static_cast<CSSValueID>(static_cast<int>(v) - static_cast<int>(EPointerEvents::kNone) + static_cast<int>(CSSValueID::kNone));
  }
}
template <>
inline EResize cssValueIDToPlatformEnumGenerated(CSSValueID v) {
  switch (v) {
    case CSSValueID::kNone:
      return EResize::kNone;
    case CSSValueID::kInline:
      return EResize::kInline;
    case CSSValueID::kBlock:
      return EResize::kBlock;
    case CSSValueID::kBoth:
      return EResize::kBoth;
    default:
      DCHECK_GE(v, CSSValueID::kHorizontal);
      DCHECK_LE(v, CSSValueID::kVertical);
      return static_cast<EResize>(static_cast<int>(v) - static_cast<int>(CSSValueID::kHorizontal) + static_cast<int>(EResize::kHorizontal));
  }
}
inline CSSValueID platformEnumToCSSValueIDGenerated(EResize v) {
  switch (v) {
    case EResize::kNone:
      return CSSValueID::kNone;
    case EResize::kInline:
      return CSSValueID::kInline;
    case EResize::kBlock:
      return CSSValueID::kBlock;
    case EResize::kBoth:
      return CSSValueID::kBoth;
    default:
      DCHECK_GE(v, EResize::kHorizontal);
      DCHECK_LE(v, EResize::kVertical);
      return static_cast<CSSValueID>(static_cast<int>(v) - static_cast<int>(EResize::kHorizontal) + static_cast<int>(CSSValueID::kHorizontal));
  }
}
template <>
inline ESpeak cssValueIDToPlatformEnumGenerated(CSSValueID v) {
  switch (v) {
    case CSSValueID::kNone:
      return ESpeak::kNone;
    case CSSValueID::kNormal:
      return ESpeak::kNormal;
    default:
      DCHECK_GE(v, CSSValueID::kSpellOut);
      DCHECK_LE(v, CSSValueID::kNoPunctuation);
      return static_cast<ESpeak>(static_cast<int>(v) - static_cast<int>(CSSValueID::kSpellOut) + static_cast<int>(ESpeak::kSpellOut));
  }
}
inline CSSValueID platformEnumToCSSValueIDGenerated(ESpeak v) {
  switch (v) {
    case ESpeak::kNone:
      return CSSValueID::kNone;
    case ESpeak::kNormal:
      return CSSValueID::kNormal;
    default:
      DCHECK_GE(v, ESpeak::kSpellOut);
      DCHECK_LE(v, ESpeak::kNoPunctuation);
      return static_cast<CSSValueID>(static_cast<int>(v) - static_cast<int>(ESpeak::kSpellOut) + static_cast<int>(CSSValueID::kSpellOut));
  }
}
template <>
inline ETableLayout cssValueIDToPlatformEnumGenerated(CSSValueID v) {
  switch (v) {
    case CSSValueID::kFixed:
      return ETableLayout::kFixed;
    default:
      DCHECK_GE(v, CSSValueID::kAuto);
      DCHECK_LE(v, CSSValueID::kAuto);
      return static_cast<ETableLayout>(static_cast<int>(v) - static_cast<int>(CSSValueID::kAuto) + static_cast<int>(ETableLayout::kAuto));
  }
}
inline CSSValueID platformEnumToCSSValueIDGenerated(ETableLayout v) {
  switch (v) {
    case ETableLayout::kFixed:
      return CSSValueID::kFixed;
    default:
      DCHECK_GE(v, ETableLayout::kAuto);
      DCHECK_LE(v, ETableLayout::kAuto);
      return static_cast<CSSValueID>(static_cast<int>(v) - static_cast<int>(ETableLayout::kAuto) + static_cast<int>(CSSValueID::kAuto));
  }
}
template <>
inline ETextAlign cssValueIDToPlatformEnumGenerated(CSSValueID v) {
  switch (v) {
    case CSSValueID::kStart:
      return ETextAlign::kStart;
    case CSSValueID::kEnd:
      return ETextAlign::kEnd;
    default:
      DCHECK_GE(v, CSSValueID::kLeft);
      DCHECK_LE(v, CSSValueID::kWebkitCenter);
      return static_cast<ETextAlign>(static_cast<int>(v) - static_cast<int>(CSSValueID::kLeft) + static_cast<int>(ETextAlign::kLeft));
  }
}
inline CSSValueID platformEnumToCSSValueIDGenerated(ETextAlign v) {
  switch (v) {
    case ETextAlign::kStart:
      return CSSValueID::kStart;
    case ETextAlign::kEnd:
      return CSSValueID::kEnd;
    default:
      DCHECK_GE(v, ETextAlign::kLeft);
      DCHECK_LE(v, ETextAlign::kWebkitCenter);
      return static_cast<CSSValueID>(static_cast<int>(v) - static_cast<int>(ETextAlign::kLeft) + static_cast<int>(CSSValueID::kLeft));
  }
}
template <>
inline ETextAlignLast cssValueIDToPlatformEnumGenerated(CSSValueID v) {
  switch (v) {
    case CSSValueID::kAuto:
      return ETextAlignLast::kAuto;
    case CSSValueID::kStart:
      return ETextAlignLast::kStart;
    case CSSValueID::kEnd:
      return ETextAlignLast::kEnd;
    default:
      DCHECK_GE(v, CSSValueID::kLeft);
      DCHECK_LE(v, CSSValueID::kJustify);
      return static_cast<ETextAlignLast>(static_cast<int>(v) - static_cast<int>(CSSValueID::kLeft) + static_cast<int>(ETextAlignLast::kLeft));
  }
}
inline CSSValueID platformEnumToCSSValueIDGenerated(ETextAlignLast v) {
  switch (v) {
    case ETextAlignLast::kAuto:
      return CSSValueID::kAuto;
    case ETextAlignLast::kStart:
      return CSSValueID::kStart;
    case ETextAlignLast::kEnd:
      return CSSValueID::kEnd;
    default:
      DCHECK_GE(v, ETextAlignLast::kLeft);
      DCHECK_LE(v, ETextAlignLast::kJustify);
      return static_cast<CSSValueID>(static_cast<int>(v) - static_cast<int>(ETextAlignLast::kLeft) + static_cast<int>(CSSValueID::kLeft));
  }
}
template <>
inline ETextAnchor cssValueIDToPlatformEnumGenerated(CSSValueID v) {
  switch (v) {
    case CSSValueID::kStart:
      return ETextAnchor::kStart;
    case CSSValueID::kEnd:
      return ETextAnchor::kEnd;
    default:
      DCHECK_GE(v, CSSValueID::kMiddle);
      DCHECK_LE(v, CSSValueID::kMiddle);
      return static_cast<ETextAnchor>(static_cast<int>(v) - static_cast<int>(CSSValueID::kMiddle) + static_cast<int>(ETextAnchor::kMiddle));
  }
}
inline CSSValueID platformEnumToCSSValueIDGenerated(ETextAnchor v) {
  switch (v) {
    case ETextAnchor::kStart:
      return CSSValueID::kStart;
    case ETextAnchor::kEnd:
      return CSSValueID::kEnd;
    default:
      DCHECK_GE(v, ETextAnchor::kMiddle);
      DCHECK_LE(v, ETextAnchor::kMiddle);
      return static_cast<CSSValueID>(static_cast<int>(v) - static_cast<int>(ETextAnchor::kMiddle) + static_cast<int>(CSSValueID::kMiddle));
  }
}
template <>
inline ETextBoxTrim cssValueIDToPlatformEnumGenerated(CSSValueID v) {
  switch (v) {
    case CSSValueID::kNone:
      return ETextBoxTrim::kNone;
    case CSSValueID::kBoth:
      return ETextBoxTrim::kBoth;
    default:
      DCHECK_GE(v, CSSValueID::kStart);
      DCHECK_LE(v, CSSValueID::kEnd);
      return static_cast<ETextBoxTrim>(static_cast<int>(v) - static_cast<int>(CSSValueID::kStart) + static_cast<int>(ETextBoxTrim::kStart));
  }
}
inline CSSValueID platformEnumToCSSValueIDGenerated(ETextBoxTrim v) {
  switch (v) {
    case ETextBoxTrim::kNone:
      return CSSValueID::kNone;
    case ETextBoxTrim::kBoth:
      return CSSValueID::kBoth;
    default:
      DCHECK_GE(v, ETextBoxTrim::kStart);
      DCHECK_LE(v, ETextBoxTrim::kEnd);
      return static_cast<CSSValueID>(static_cast<int>(v) - static_cast<int>(ETextBoxTrim::kStart) + static_cast<int>(CSSValueID::kStart));
  }
}
template <>
inline ETextCombine cssValueIDToPlatformEnumGenerated(CSSValueID v) {
  switch (v) {
    case CSSValueID::kAll:
      return ETextCombine::kAll;
    default:
      DCHECK_GE(v, CSSValueID::kNone);
      DCHECK_LE(v, CSSValueID::kNone);
      return static_cast<ETextCombine>(static_cast<int>(v) - static_cast<int>(CSSValueID::kNone) + static_cast<int>(ETextCombine::kNone));
  }
}
inline CSSValueID platformEnumToCSSValueIDGenerated(ETextCombine v) {
  switch (v) {
    case ETextCombine::kAll:
      return CSSValueID::kAll;
    default:
      DCHECK_GE(v, ETextCombine::kNone);
      DCHECK_LE(v, ETextCombine::kNone);
      return static_cast<CSSValueID>(static_cast<int>(v) - static_cast<int>(ETextCombine::kNone) + static_cast<int>(CSSValueID::kNone));
  }
}
template <>
inline TextDecorationLine cssValueIDToPlatformEnumGenerated(CSSValueID v) {
  switch (v) {
    case CSSValueID::kNone:
      return TextDecorationLine::kNone;
    case CSSValueID::kUnderline:
      return TextDecorationLine::kUnderline;
    case CSSValueID::kOverline:
      return TextDecorationLine::kOverline;
    case CSSValueID::kLineThrough:
      return TextDecorationLine::kLineThrough;
    case CSSValueID::kBlink:
      return TextDecorationLine::kBlink;
    case CSSValueID::kSpellingError:
      return TextDecorationLine::kSpellingError;
    case CSSValueID::kGrammarError:
      return TextDecorationLine::kGrammarError;
    default:
      NOTREACHED_IN_MIGRATION();
      return TextDecorationLine::kNone;
  }
}
inline CSSValueID platformEnumToCSSValueIDGenerated(TextDecorationLine v) {
  switch (v) {
    case TextDecorationLine::kNone:
      return CSSValueID::kNone;
    case TextDecorationLine::kUnderline:
      return CSSValueID::kUnderline;
    case TextDecorationLine::kOverline:
      return CSSValueID::kOverline;
    case TextDecorationLine::kLineThrough:
      return CSSValueID::kLineThrough;
    case TextDecorationLine::kBlink:
      return CSSValueID::kBlink;
    case TextDecorationLine::kSpellingError:
      return CSSValueID::kSpellingError;
    case TextDecorationLine::kGrammarError:
      return CSSValueID::kGrammarError;
    default:
      NOTREACHED_IN_MIGRATION();
      return CSSValueID::kNone;
  }
}
template <>
inline ETextDecorationSkipInk cssValueIDToPlatformEnumGenerated(CSSValueID v) {
  switch (v) {
    case CSSValueID::kAuto:
      return ETextDecorationSkipInk::kAuto;
    default:
      DCHECK_GE(v, CSSValueID::kNone);
      DCHECK_LE(v, CSSValueID::kNone);
      return static_cast<ETextDecorationSkipInk>(static_cast<int>(v) - static_cast<int>(CSSValueID::kNone) + static_cast<int>(ETextDecorationSkipInk::kNone));
  }
}
inline CSSValueID platformEnumToCSSValueIDGenerated(ETextDecorationSkipInk v) {
  switch (v) {
    case ETextDecorationSkipInk::kAuto:
      return CSSValueID::kAuto;
    default:
      DCHECK_GE(v, ETextDecorationSkipInk::kNone);
      DCHECK_LE(v, ETextDecorationSkipInk::kNone);
      return static_cast<CSSValueID>(static_cast<int>(v) - static_cast<int>(ETextDecorationSkipInk::kNone) + static_cast<int>(CSSValueID::kNone));
  }
}
template <>
inline ETextDecorationStyle cssValueIDToPlatformEnumGenerated(CSSValueID v) {
  switch (v) {
    case CSSValueID::kSolid:
      return ETextDecorationStyle::kSolid;
    case CSSValueID::kDouble:
      return ETextDecorationStyle::kDouble;
    case CSSValueID::kWavy:
      return ETextDecorationStyle::kWavy;
    default:
      DCHECK_GE(v, CSSValueID::kDotted);
      DCHECK_LE(v, CSSValueID::kDashed);
      return static_cast<ETextDecorationStyle>(static_cast<int>(v) - static_cast<int>(CSSValueID::kDotted) + static_cast<int>(ETextDecorationStyle::kDotted));
  }
}
inline CSSValueID platformEnumToCSSValueIDGenerated(ETextDecorationStyle v) {
  switch (v) {
    case ETextDecorationStyle::kSolid:
      return CSSValueID::kSolid;
    case ETextDecorationStyle::kDouble:
      return CSSValueID::kDouble;
    case ETextDecorationStyle::kWavy:
      return CSSValueID::kWavy;
    default:
      DCHECK_GE(v, ETextDecorationStyle::kDotted);
      DCHECK_LE(v, ETextDecorationStyle::kDashed);
      return static_cast<CSSValueID>(static_cast<int>(v) - static_cast<int>(ETextDecorationStyle::kDotted) + static_cast<int>(CSSValueID::kDotted));
  }
}
template <>
inline ETextOverflow cssValueIDToPlatformEnumGenerated(CSSValueID v) {
  DCHECK_GE(v, CSSValueID::kClip);
  DCHECK_LE(v, CSSValueID::kEllipsis);
  return static_cast<ETextOverflow>(static_cast<int>(v) - static_cast<int>(CSSValueID::kClip) + static_cast<int>(ETextOverflow::kClip));
}
inline CSSValueID platformEnumToCSSValueIDGenerated(ETextOverflow v) {
  DCHECK_GE(v, ETextOverflow::kClip);
  DCHECK_LE(v, ETextOverflow::kEllipsis);
  return static_cast<CSSValueID>(static_cast<int>(v) - static_cast<int>(ETextOverflow::kClip) + static_cast<int>(CSSValueID::kClip));
}
template <>
inline ETextTransform cssValueIDToPlatformEnumGenerated(CSSValueID v) {
  switch (v) {
    case CSSValueID::kNone:
      return ETextTransform::kNone;
    case CSSValueID::kMathAuto:
      return ETextTransform::kMathAuto;
    default:
      DCHECK_GE(v, CSSValueID::kCapitalize);
      DCHECK_LE(v, CSSValueID::kLowercase);
      return static_cast<ETextTransform>(static_cast<int>(v) - static_cast<int>(CSSValueID::kCapitalize) + static_cast<int>(ETextTransform::kCapitalize));
  }
}
inline CSSValueID platformEnumToCSSValueIDGenerated(ETextTransform v) {
  switch (v) {
    case ETextTransform::kNone:
      return CSSValueID::kNone;
    case ETextTransform::kMathAuto:
      return CSSValueID::kMathAuto;
    default:
      DCHECK_GE(v, ETextTransform::kCapitalize);
      DCHECK_LE(v, ETextTransform::kLowercase);
      return static_cast<CSSValueID>(static_cast<int>(v) - static_cast<int>(ETextTransform::kCapitalize) + static_cast<int>(CSSValueID::kCapitalize));
  }
}
template <>
inline ETransformBox cssValueIDToPlatformEnumGenerated(CSSValueID v) {
  switch (v) {
    case CSSValueID::kContentBox:
      return ETransformBox::kContentBox;
    case CSSValueID::kFillBox:
      return ETransformBox::kFillBox;
    case CSSValueID::kViewBox:
      return ETransformBox::kViewBox;
    case CSSValueID::kStrokeBox:
      return ETransformBox::kStrokeBox;
    default:
      DCHECK_GE(v, CSSValueID::kBorderBox);
      DCHECK_LE(v, CSSValueID::kBorderBox);
      return static_cast<ETransformBox>(static_cast<int>(v) - static_cast<int>(CSSValueID::kBorderBox) + static_cast<int>(ETransformBox::kBorderBox));
  }
}
inline CSSValueID platformEnumToCSSValueIDGenerated(ETransformBox v) {
  switch (v) {
    case ETransformBox::kContentBox:
      return CSSValueID::kContentBox;
    case ETransformBox::kFillBox:
      return CSSValueID::kFillBox;
    case ETransformBox::kViewBox:
      return CSSValueID::kViewBox;
    case ETransformBox::kStrokeBox:
      return CSSValueID::kStrokeBox;
    default:
      DCHECK_GE(v, ETransformBox::kBorderBox);
      DCHECK_LE(v, ETransformBox::kBorderBox);
      return static_cast<CSSValueID>(static_cast<int>(v) - static_cast<int>(ETransformBox::kBorderBox) + static_cast<int>(CSSValueID::kBorderBox));
  }
}
template <>
inline ETransformStyle3D cssValueIDToPlatformEnumGenerated(CSSValueID v) {
  DCHECK_GE(v, CSSValueID::kFlat);
  DCHECK_LE(v, CSSValueID::kPreserve3D);
  return static_cast<ETransformStyle3D>(static_cast<int>(v) - static_cast<int>(CSSValueID::kFlat) + static_cast<int>(ETransformStyle3D::kFlat));
}
inline CSSValueID platformEnumToCSSValueIDGenerated(ETransformStyle3D v) {
  DCHECK_GE(v, ETransformStyle3D::kFlat);
  DCHECK_LE(v, ETransformStyle3D::kPreserve3D);
  return static_cast<CSSValueID>(static_cast<int>(v) - static_cast<int>(ETransformStyle3D::kFlat) + static_cast<int>(CSSValueID::kFlat));
}
template <>
inline EUserSelect cssValueIDToPlatformEnumGenerated(CSSValueID v) {
  switch (v) {
    case CSSValueID::kAll:
      return EUserSelect::kAll;
    case CSSValueID::kAuto:
      return EUserSelect::kAuto;
    case CSSValueID::kText:
      return EUserSelect::kText;
    case CSSValueID::kContain:
      return EUserSelect::kContain;
    default:
      DCHECK_GE(v, CSSValueID::kNone);
      DCHECK_LE(v, CSSValueID::kNone);
      return static_cast<EUserSelect>(static_cast<int>(v) - static_cast<int>(CSSValueID::kNone) + static_cast<int>(EUserSelect::kNone));
  }
}
inline CSSValueID platformEnumToCSSValueIDGenerated(EUserSelect v) {
  switch (v) {
    case EUserSelect::kAll:
      return CSSValueID::kAll;
    case EUserSelect::kAuto:
      return CSSValueID::kAuto;
    case EUserSelect::kText:
      return CSSValueID::kText;
    case EUserSelect::kContain:
      return CSSValueID::kContain;
    default:
      DCHECK_GE(v, EUserSelect::kNone);
      DCHECK_LE(v, EUserSelect::kNone);
      return static_cast<CSSValueID>(static_cast<int>(v) - static_cast<int>(EUserSelect::kNone) + static_cast<int>(CSSValueID::kNone));
  }
}
template <>
inline EVisibility cssValueIDToPlatformEnumGenerated(CSSValueID v) {
  switch (v) {
    case CSSValueID::kVisible:
      return EVisibility::kVisible;
    case CSSValueID::kCollapse:
      return EVisibility::kCollapse;
    default:
      DCHECK_GE(v, CSSValueID::kHidden);
      DCHECK_LE(v, CSSValueID::kHidden);
      return static_cast<EVisibility>(static_cast<int>(v) - static_cast<int>(CSSValueID::kHidden) + static_cast<int>(EVisibility::kHidden));
  }
}
inline CSSValueID platformEnumToCSSValueIDGenerated(EVisibility v) {
  switch (v) {
    case EVisibility::kVisible:
      return CSSValueID::kVisible;
    case EVisibility::kCollapse:
      return CSSValueID::kCollapse;
    default:
      DCHECK_GE(v, EVisibility::kHidden);
      DCHECK_LE(v, EVisibility::kHidden);
      return static_cast<CSSValueID>(static_cast<int>(v) - static_cast<int>(EVisibility::kHidden) + static_cast<int>(CSSValueID::kHidden));
  }
}
template <>
inline LineBreak cssValueIDToPlatformEnumGenerated(CSSValueID v) {
  switch (v) {
    case CSSValueID::kNormal:
      return LineBreak::kNormal;
    case CSSValueID::kAuto:
      return LineBreak::kAuto;
    case CSSValueID::kLoose:
      return LineBreak::kLoose;
    default:
      DCHECK_GE(v, CSSValueID::kStrict);
      DCHECK_LE(v, CSSValueID::kAnywhere);
      return static_cast<LineBreak>(static_cast<int>(v) - static_cast<int>(CSSValueID::kStrict) + static_cast<int>(LineBreak::kStrict));
  }
}
inline CSSValueID platformEnumToCSSValueIDGenerated(LineBreak v) {
  switch (v) {
    case LineBreak::kNormal:
      return CSSValueID::kNormal;
    case LineBreak::kAuto:
      return CSSValueID::kAuto;
    case LineBreak::kLoose:
      return CSSValueID::kLoose;
    default:
      DCHECK_GE(v, LineBreak::kStrict);
      DCHECK_LE(v, LineBreak::kAnywhere);
      return static_cast<CSSValueID>(static_cast<int>(v) - static_cast<int>(LineBreak::kStrict) + static_cast<int>(CSSValueID::kStrict));
  }
}
template <>
inline EWordBreak cssValueIDToPlatformEnumGenerated(CSSValueID v) {
  switch (v) {
    case CSSValueID::kNormal:
      return EWordBreak::kNormal;
    default:
      DCHECK_GE(v, CSSValueID::kBreakAll);
      DCHECK_LE(v, CSSValueID::kBreakWord);
      return static_cast<EWordBreak>(static_cast<int>(v) - static_cast<int>(CSSValueID::kBreakAll) + static_cast<int>(EWordBreak::kBreakAll));
  }
}
inline CSSValueID platformEnumToCSSValueIDGenerated(EWordBreak v) {
  switch (v) {
    case EWordBreak::kNormal:
      return CSSValueID::kNormal;
    default:
      DCHECK_GE(v, EWordBreak::kBreakAll);
      DCHECK_LE(v, EWordBreak::kBreakWord);
      return static_cast<CSSValueID>(static_cast<int>(v) - static_cast<int>(EWordBreak::kBreakAll) + static_cast<int>(CSSValueID::kBreakAll));
  }
}
}  // namespace detail
}  // namespace blink
#endif  // WEBF_CORE_CSS_CSS_VALUE_ID_MAPPINGS_GENERATED_H_