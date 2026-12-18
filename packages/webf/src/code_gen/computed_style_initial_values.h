// Copyright 2017 The Chromium Authors
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
#ifndef WEBF_CORE_STYLE_COMPUTED_STYLE_INITIAL_VALUES_H_
#define WEBF_CORE_STYLE_COMPUTED_STYLE_INITIAL_VALUES_H_
#include <vector>
#include "core/css/css_value_list.h"
#include "core/css/css_identifier_value.h"
#include "core/style/computed_style_constants.h"
#include "core/style/grid_enums.h"
#include "core/style/style_content_alignment_data.h"
#include "core/style/style_self_alignment_data.h"
#include "core/style/style_auto_color.h"
#include "core/style/style_aspect_ratio.h"
#include "core/style/text_size_adjust.h"
#include "core/style/style_stubs.h"
#include "core/style/filter_operations.h"
#include "core/platform/geometry/length_size.h"
#include "core/platform/geometry/length_box.h"
#include "core/platform/geometry/length_point.h"
#include "core/platform/geometry/path_types.h"
#include "core/platform/std_lib_extras.h"
#include "foundation/macros.h"
// Type aliases for compatibility with Blink
template<typename T>
using Vector = std::vector<T>;
#include "core/platform/graphics/touch_action.h"
namespace webf {
class StyleImage;
class BasicShape;
class ClipPathOperation;
class ComputedGridTemplateAreas;
class ContentData;
class OffsetPathOperation;
class QuotesData;
class RotateTransformOperation;
class ScaleTransformOperation;
class ScopedCSSNameList;
class ShadowList;
class StyleSVGResource;
/**
 * A set of functions that return the initial value for each field on ComputedStyle.
 * This includes both properties defined in css_properties.json5 and the extra
 * fields defined in computed_style_extra_fields.json5.
 */
class ComputedStyleInitialValues {
  WEBF_STATIC_ONLY(ComputedStyleInitialValues);
 public:
  // Hand-written methods.
  static FilterOperations InitialBackdropFilter() {
    return FilterOperations();
  }
  static int InitialColumnRuleWidth() {
    return 3;
  }
  static FilterOperations InitialFilter() {
    return FilterOperations();
  }
  static StyleContentAlignmentData InitialContentAlignment() {
    return StyleContentAlignmentData(ContentPosition::kNormal,
                                     ContentDistributionType::kDefault,
                                     OverflowAlignment::kDefault);
  }
  static StyleSelfAlignmentData InitialDefaultAlignment() {
    return StyleSelfAlignmentData(ItemPosition::kNormal,
                                  OverflowAlignment::kDefault);
  }
  static StyleImage* InitialBorderImageSource() { return nullptr; }
  static float InitialBorderWidth() { return 3; }
  // Grid properties.
  static size_t InitialGridAutoRepeatInsertionPoint() { return 0; }
  static AutoRepeatType InitialGridAutoRepeatType() {
    return AutoRepeatType::kNoAutoRepeat;
  }
  static GridAxisType InitialGridAxisType() {
    return GridAxisType::kStandaloneAxis;
  }
  // FIXME: Remove letter-spacing/word-spacing and replace them with respective
  // FontBuilder calls.
  static float InitialWordSpacing() { return 0.0f; }
  static float InitialLetterSpacing() { return 0.0f; }
  static EVerticalAlign InitialVerticalAlign() {
    return EVerticalAlign::kBaseline;
  }
  // -webkit-perspective-origin-x
  static Length InitialPerspectiveOriginX() { return Length::Percent(50.0); }
  // -webkit-perspective-origin-y
  static Length InitialPerspectiveOriginY() { return Length::Percent(50.0); }
  // -webkit-transform-origin-x
  static Length InitialTransformOriginX() { return Length::Percent(50.0); }
  // -webkit-transform-origin-y
  static Length InitialTransformOriginY() { return Length::Percent(50.0); }
  // -webkit-transform-origin-z
  static float InitialTransformOriginZ() { return 0; }
  // Generated methods below.
  static Vector<AtomicString> InitialColorScheme() {
    return Vector<AtomicString>();
  }
  static EForcedColorAdjust InitialForcedColorAdjust() {
    return EForcedColorAdjust::kAuto;
  }
  static EPosition InitialPosition() {
    return EPosition::kStatic;
  }
  static TextSizeAdjust InitialTextSizeAdjust() {
    return TextSizeAdjust::AdjustAuto();
  }
  static StyleColor InitialColor() {
    return StyleColor(Color::kBlack);
  }
  static TextDirection InitialDirection() {
    return TextDirection::kLtr;
  }
  static ETextOrientation InitialTextOrientation() {
    return ETextOrientation::kMixed;
  }
  static WritingMode InitialWritingMode() {
    return WritingMode::kHorizontalTb;
  }
  static float InitialZoom() {
    return 1.0;
  }
  static StyleAutoColor InitialAccentColor() {
    return StyleAutoColor::AutoColor();
  }
  static StyleContentAlignmentData InitialAlignContent() {
    return StyleContentAlignmentData(ContentPosition::kNormal, ContentDistributionType::kDefault, OverflowAlignment::kDefault);
  }
  static StyleSelfAlignmentData InitialAlignItems() {
    return StyleSelfAlignmentData(ItemPosition::kNormal, OverflowAlignment::kDefault);
  }
  static StyleSelfAlignmentData InitialAlignSelf() {
    return StyleSelfAlignmentData(ItemPosition::kAuto, OverflowAlignment::kDefault);
  }
  static EAlignmentBaseline InitialAlignmentBaseline() {
    return EAlignmentBaseline::kAuto;
  }
  static ScopedCSSNameList* InitialAnchorName() {
    return nullptr;
  }
  static ScopedCSSNameList* InitialAnchorScope() {
    return nullptr;
  }
  static StyleAspectRatio InitialAspectRatio() {
    return StyleAspectRatio(EAspectRatioType::kAuto, gfx::SizeF());
  }
  static EBackfaceVisibility InitialBackfaceVisibility() {
    return EBackfaceVisibility::kVisible;
  }
  static StyleColor InitialBackgroundColor() {
    return StyleColor(Color::kTransparent);
  }
  static StyleColor InitialBorderBottomColor() {
    return StyleColor::CurrentColor();
  }
  static LengthSize InitialBorderBottomLeftRadius() {
    return LengthSize(Length::Fixed(0), Length::Fixed(0));
  }
  static LengthSize InitialBorderBottomRightRadius() {
    return LengthSize(Length::Fixed(0), Length::Fixed(0));
  }
  static EBorderStyle InitialBorderBottomStyle() {
    return EBorderStyle::kNone;
  }
  static int InitialBorderBottomWidth() {
    return 3;
  }
  static EBorderCollapse InitialBorderCollapse() {
    return EBorderCollapse::kSeparate;
  }
  static StyleColor InitialBorderLeftColor() {
    return StyleColor::CurrentColor();
  }
  static EBorderStyle InitialBorderLeftStyle() {
    return EBorderStyle::kNone;
  }
  static int InitialBorderLeftWidth() {
    return 3;
  }
  static StyleColor InitialBorderRightColor() {
    return StyleColor::CurrentColor();
  }
  static EBorderStyle InitialBorderRightStyle() {
    return EBorderStyle::kNone;
  }
  static int InitialBorderRightWidth() {
    return 3;
  }
  static StyleColor InitialBorderTopColor() {
    return StyleColor::CurrentColor();
  }
  static LengthSize InitialBorderTopLeftRadius() {
    return LengthSize(Length::Fixed(0), Length::Fixed(0));
  }
  static LengthSize InitialBorderTopRightRadius() {
    return LengthSize(Length::Fixed(0), Length::Fixed(0));
  }
  static EBorderStyle InitialBorderTopStyle() {
    return EBorderStyle::kNone;
  }
  static int InitialBorderTopWidth() {
    return 3;
  }
  static Length InitialBottom() {
    return Length();
  }
  static EBoxDecorationBreak InitialBoxDecorationBreak() {
    return EBoxDecorationBreak::kSlice;
  }
  static ShadowList* InitialBoxShadow() {
    return nullptr;
  }
  static EBoxSizing InitialBoxSizing() {
    return EBoxSizing::kContentBox;
  }
  static EBreakBetween InitialBreakAfter() {
    return EBreakBetween::kAuto;
  }
  static EBreakBetween InitialBreakBefore() {
    return EBreakBetween::kAuto;
  }
  static EBreakInside InitialBreakInside() {
    return EBreakInside::kAuto;
  }
  static EBufferedRendering InitialBufferedRendering() {
    return EBufferedRendering::kAuto;
  }
  static ECaptionSide InitialCaptionSide() {
    return ECaptionSide::kTop;
  }
  static StyleAutoColor InitialCaretColor() {
    return StyleAutoColor::AutoColor();
  }
  static EClear InitialClear() {
    return EClear::kNone;
  }
  static LengthBox InitialClip() {
    return LengthBox();
  }
  static ClipPathOperation* InitialClipPath() {
    return nullptr;
  }
  static WindRule InitialClipRule() {
    return RULE_NONZERO;
  }
  static EColorInterpolation InitialColorInterpolation() {
    return EColorInterpolation::kSrgb;
  }
  static EColorInterpolation InitialColorInterpolationFilters() {
    return EColorInterpolation::kLinearrgb;
  }
  static EColorRendering InitialColorRendering() {
    return EColorRendering::kAuto;
  }
  static unsigned short InitialColumnCount() {
    return 1;
  }
  static EColumnFill InitialColumnFill() {
    return EColumnFill::kBalance;
  }
  static Length InitialColumnGap() {
    return Length::Normal();
  }
  static StyleColor InitialColumnRuleColor() {
    return StyleColor::CurrentColor();
  }
  static EBorderStyle InitialColumnRuleStyle() {
    return EBorderStyle::kNone;
  }
  static EColumnSpan InitialColumnSpan() {
    return EColumnSpan::kNone;
  }
  static float InitialColumnWidth() {
    return 0.0f;
  }
  static unsigned InitialContain() {
    return kContainsNone;
  }
  static StyleIntrinsicLength InitialContainIntrinsicHeight() {
    return StyleIntrinsicLength();
  }
  static StyleIntrinsicLength InitialContainIntrinsicWidth() {
    return StyleIntrinsicLength();
  }
  static ScopedCSSNameList* InitialContainerName() {
    return nullptr;
  }
  static unsigned InitialContainerType() {
    return kContainerTypeNormal;
  }
  static ContentData* InitialContent() {
    return nullptr;
  }
  static EContentVisibility InitialContentVisibility() {
    return EContentVisibility::kVisible;
  }
  static EDominantBaseline InitialDominantBaseline() {
    return EDominantBaseline::kAuto;
  }
  static EEmptyCells InitialEmptyCells() {
    return EEmptyCells::kShow;
  }
  static EFieldSizing InitialFieldSizing() {
    return EFieldSizing::kFixed;
  }
  static float InitialFillOpacity() {
    return 1;
  }
  static WindRule InitialFillRule() {
    return RULE_NONZERO;
  }
  static Length InitialFlexBasis() {
    return Length::Auto();
  }
  static EFlexDirection InitialFlexDirection() {
    return EFlexDirection::kRow;
  }
  static float InitialFlexGrow() {
    return 0.0f;
  }
  static float InitialFlexShrink() {
    return 1.0f;
  }
  static EFlexWrap InitialFlexWrap() {
    return EFlexWrap::kNowrap;
  }
  static EFloat InitialFloating() {
    return EFloat::kNone;
  }
  static StyleColor InitialFloodColor() {
    return StyleColor(Color::kBlack);
  }
  static float InitialFloodOpacity() {
    return 1;
  }
  static ComputedGridTrackList InitialGridAutoColumns() {
    return ComputedGridTrackList::CreateDefault();
  }
  static GridAutoFlow InitialGridAutoFlow() {
    return kAutoFlowRow;
  }
  static ComputedGridTrackList InitialGridAutoRows() {
    return ComputedGridTrackList::CreateDefault();
  }
  static GridPosition InitialGridColumnEnd() {
    return GridPosition();
  }
  static GridPosition InitialGridColumnStart() {
    return GridPosition();
  }
  static GridPosition InitialGridRowEnd() {
    return GridPosition();
  }
  static GridPosition InitialGridRowStart() {
    return GridPosition();
  }
  static ComputedGridTemplateAreas* InitialGridTemplateAreas() {
    return nullptr;
  }
  static ComputedGridTrackList InitialGridTemplateColumns() {
    return ComputedGridTrackList();
  }
  static ComputedGridTrackList InitialGridTemplateRows() {
    return ComputedGridTrackList();
  }
  static Length InitialHeight() {
    return Length();
  }
  static RespectImageOrientationEnum InitialImageOrientation() {
    return kRespectImageOrientation;
  }
  static EImageRendering InitialImageRendering() {
    return EImageRendering::kAuto;
  }
  static StyleInitialLetter InitialInitialLetter() {
    return StyleInitialLetter();
  }
  static EIsolation InitialIsolation() {
    return EIsolation::kAuto;
  }
  static StyleContentAlignmentData InitialJustifyContent() {
    return StyleContentAlignmentData(ContentPosition::kNormal, ContentDistributionType::kDefault, OverflowAlignment::kDefault);
  }
  static StyleSelfAlignmentData InitialJustifyItems() {
    return StyleSelfAlignmentData(ItemPosition::kLegacy, OverflowAlignment::kDefault);
  }
  static StyleSelfAlignmentData InitialJustifySelf() {
    return StyleSelfAlignmentData(ItemPosition::kAuto, OverflowAlignment::kDefault);
  }
  static Length InitialLeft() {
    return Length();
  }
  static StyleColor InitialLightingColor() {
    return StyleColor(Color::kWhite);
  }
  static int InitialStandardLineClamp() {
    return 0;
  }
  static Length InitialLineHeight() {
    return Length::Auto();
  }
  static EListStyleType InitialListStyleType() {
    return EListStyleType::kDisc;
  }
  static Length InitialMarginBottom() {
    return Length::Fixed();
  }
  static Length InitialMarginLeft() {
    return Length::Fixed();
  }
  static Length InitialMarginRight() {
    return Length::Fixed();
  }
  static Length InitialMarginTop() {
    return Length::Fixed();
  }
  static StyleSVGResource* InitialMarkerEndResource() {
    return nullptr;
  }
  static StyleSVGResource* InitialMarkerMidResource() {
    return nullptr;
  }
  static StyleSVGResource* InitialMarkerStartResource() {
    return nullptr;
  }
  static EMathShift InitialMathShift() {
    return EMathShift::kNormal;
  }
  static EMathStyle InitialMathStyle() {
    return EMathStyle::kNormal;
  }
  static Length InitialMaxHeight() {
    return Length::None();
  }
  static Length InitialMaxWidth() {
    return Length::None();
  }
  static Length InitialMinHeight() {
    return Length();
  }
  static Length InitialMinWidth() {
    return Length();
  }
  static BlendMode InitialBlendMode() {
    return BlendMode::kNormal;
  }
  static EObjectFit InitialObjectFit() {
    return EObjectFit::kFill;
  }
  static LengthPoint InitialObjectPosition() {
    return LengthPoint(Length::Percent(50.0), Length::Percent(50.0));
  }
  static BasicShape* InitialObjectViewBox() {
    return nullptr;
  }
  static LengthPoint InitialOffsetAnchor() {
    return LengthPoint(Length::Auto(), Length::Auto());
  }
  static Length InitialOffsetDistance() {
    return Length::Fixed(0);
  }
  static OffsetPathOperation* InitialOffsetPath() {
    return nullptr;
  }
  static LengthPoint InitialOffsetPosition() {
    return LengthPoint(Length::None(), Length::None());
  }
  static StyleOffsetRotation InitialOffsetRotate() {
    return StyleOffsetRotation(0, OffsetRotationType::kAuto);
  }
  static float InitialOpacity() {
    return 1.0;
  }
  static int InitialOrder() {
    return 0;
  }
  static EOriginTrialTestProperty InitialOriginTrialTestProperty() {
    return EOriginTrialTestProperty::kNormal;
  }
  static short InitialOrphans() {
    return 2;
  }
  static StyleColor InitialOutlineColor() {
    return StyleColor::CurrentColor();
  }
  static LayoutUnit InitialOutlineOffset() {
    return LayoutUnit();
  }
  static EBorderStyle InitialOutlineStyle() {
    return EBorderStyle::kNone;
  }
  static int InitialOutlineWidth() {
    return 3;
  }
  static EOverflowAnchor InitialOverflowAnchor() {
    return EOverflowAnchor::kAuto;
  }
  static std::optional<StyleOverflowClipMargin> InitialOverflowClipMargin() {
    return std::nullopt;
  }
  static EOverflowWrap InitialOverflowWrap() {
    return EOverflowWrap::kNormal;
  }
  static EOverflow InitialOverflowX() {
    return EOverflow::kVisible;
  }
  static EOverflow InitialOverflowY() {
    return EOverflow::kVisible;
  }
  static EOverlay InitialOverlay() {
    return EOverlay::kNone;
  }
  static Length InitialPaddingBottom() {
    return Length::Fixed();
  }
  static Length InitialPaddingLeft() {
    return Length::Fixed();
  }
  static Length InitialPaddingRight() {
    return Length::Fixed();
  }
  static Length InitialPaddingTop() {
    return Length::Fixed();
  }
  static AtomicString InitialPage() {
    return AtomicString();
  }
  static PageOrientation InitialPageOrientation() {
    return PageOrientation::kUpright;
  }
  static float InitialPerspective() {
    return -1.0;
  }
  static LengthPoint InitialPerspectiveOrigin() {
    return LengthPoint(Length::Percent(50.0), Length::Percent(50.0));
  }
  static EPointerEvents InitialPointerEvents() {
    return EPointerEvents::kAuto;
  }
  static float InitialPopoverHideDelay() {
    return HUGE_VALF;
  }
  static float InitialPopoverShowDelay() {
    return 0.5;
  }
  static QuotesData* InitialQuotes() {
    return nullptr;
  }
  static EResize InitialResize() {
    return EResize::kNone;
  }
  static Length InitialRight() {
    return Length();
  }
  static RotateTransformOperation* InitialRotate() {
    return nullptr;
  }
  static std::optional<Length> InitialRowGap() {
    return std::nullopt;
  }
  static ScaleTransformOperation* InitialScale() {
    return nullptr;
  }
  static ESpeak InitialSpeak() {
    return ESpeak::kNormal;
  }
  static float InitialStopOpacity() {
    return 1;
  }
  static TabSize InitialTabSize() {
    return TabSize(8);
  }
  static ETableLayout InitialTableLayout() {
    return ETableLayout::kAuto;
  }
  static ETextAlign InitialTextAlign() {
    return ETextAlign::kStart;
  }
  static ETextAlignLast InitialTextAlignLast() {
    return ETextAlignLast::kAuto;
  }
  static ETextAnchor InitialTextAnchor() {
    return ETextAnchor::kStart;
  }
  static TextBoxEdge InitialTextBoxEdge() {
    return TextBoxEdge();
  }
  static ETextBoxTrim InitialTextBoxTrim() {
    return ETextBoxTrim::kNone;
  }
  static ETextCombine InitialTextCombine() {
    return ETextCombine::kNone;
  }
  static StyleColor InitialTextDecorationColor() {
    return StyleColor::CurrentColor();
  }
  static TextDecorationLine InitialTextDecorationLine() {
    return TextDecorationLine::kNone;
  }
  static ETextDecorationSkipInk InitialTextDecorationSkipInk() {
    return ETextDecorationSkipInk::kAuto;
  }
  static ETextDecorationStyle InitialTextDecorationStyle() {
    return ETextDecorationStyle::kSolid;
  }
  static TextDecorationThickness InitialTextDecorationThickness() {
    return TextDecorationThickness(Length::Auto());
  }
  static StyleColor InitialTextEmphasisColor() {
    return StyleColor::CurrentColor();
  }
  static TextEmphasisPosition InitialTextEmphasisPosition() {
    return TextEmphasisPosition::kOverRight;
  }
  static Length InitialTextIndent() {
    return Length::Fixed();
  }
  static ETextOverflow InitialTextOverflow() {
    return ETextOverflow::kClip;
  }
  static ShadowList* InitialTextShadow() {
    return nullptr;
  }
  static ETextTransform InitialTextTransform() {
    return ETextTransform::kNone;
  }
  static Length InitialTextUnderlineOffset() {
    return Length();
  }
  static TextUnderlinePosition InitialTextUnderlinePosition() {
    return TextUnderlinePosition::kAuto;
  }
  static TextWrap InitialTextWrap() {
    return TextWrap::kWrap;
  }
  static ScopedCSSNameList* InitialTimelineScope() {
    return nullptr;
  }
  static Length InitialTop() {
    return Length();
  }
  static TouchAction InitialTouchAction() {
    return TouchAction::kAuto;
  }
  static TransformOperations InitialTransform() {
    return EmptyTransformOperations();
  }
  static ETransformBox InitialTransformBox() {
    return ETransformBox::kViewBox;
  }
  static TransformOrigin InitialTransformOrigin() {
    return TransformOrigin(Length::Percent(50.0), Length::Percent(50.0), 0);
  }
  static ETransformStyle3D InitialTransformStyle3D() {
    return ETransformStyle3D::kFlat;
  }
  static EUserSelect InitialUserSelect() {
    return EUserSelect::kAuto;
  }
  static EVisibility InitialVisibility() {
    return EVisibility::kVisible;
  }
  static LineBreak InitialLineBreak() {
    return LineBreak::kAuto;
  }
  static int InitialWebkitLineClamp() {
    return 0;
  }
  static WhiteSpaceCollapse InitialWhiteSpaceCollapse() {
    return WhiteSpaceCollapse::kCollapse;
  }
  static short InitialWidows() {
    return 2;
  }
  static Length InitialWidth() {
    return Length();
  }
  static EWordBreak InitialWordBreak() {
    return EWordBreak::kNormal;
  }
  static int InitialZIndex() {
    return 0;
  }
};
}  // namespace webf
#endif  // WEBF_CORE_STYLE_COMPUTED_STYLE_INITIAL_VALUES_H_