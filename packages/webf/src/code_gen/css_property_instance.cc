// Copyright 2019 The Chromium Authors
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
// clang-format off
#include "css_property_instance.h"
#include "longhands.h"
#include "shorthands.h"
#include "core/css/properties/longhands/variable.h"
namespace webf {
// NOTE: Everything in here must be reinterpret_cast-able
// to CSSUnresolvedProperty! In particular, this means that
// multiple inheritance is forbidden. We enforce this through
// DCHECKs as much as we can; this also checks (compile-time)
// that everything inherits from CSSUnresolvedProperty.
union alignas(kCSSPropertyUnionBytes) CSSPropertyUnion {
  constexpr CSSPropertyUnion() {}  // For kInvalid.
  constexpr CSSPropertyUnion(Variable property)
    : variable_(std::move(property)) {
    assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
        static_cast<const CSSUnresolvedProperty *>(&variable_));
  }
  constexpr CSSPropertyUnion(::webf::css_longhand::ColorScheme property)
      : csspropertycolorscheme_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertycolorscheme_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::ForcedColorAdjust property)
      : csspropertyforcedcoloradjust_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyforcedcoloradjust_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::Position property)
      : csspropertyposition_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyposition_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::TextSizeAdjust property)
      : csspropertytextsizeadjust_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertytextsizeadjust_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::Color property)
      : csspropertycolor_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertycolor_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::Direction property)
      : csspropertydirection_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertydirection_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::FontFamily property)
      : csspropertyfontfamily_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyfontfamily_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::FontFeatureSettings property)
      : csspropertyfontfeaturesettings_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyfontfeaturesettings_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::FontKerning property)
      : csspropertyfontkerning_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyfontkerning_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::FontOpticalSizing property)
      : csspropertyfontopticalsizing_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyfontopticalsizing_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::FontPalette property)
      : csspropertyfontpalette_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyfontpalette_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::FontSize property)
      : csspropertyfontsize_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyfontsize_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::FontSizeAdjust property)
      : csspropertyfontsizeadjust_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyfontsizeadjust_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::FontStretch property)
      : csspropertyfontstretch_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyfontstretch_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::FontStyle property)
      : csspropertyfontstyle_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyfontstyle_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::FontSynthesisSmallCaps property)
      : csspropertyfontsynthesissmallcaps_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyfontsynthesissmallcaps_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::FontSynthesisStyle property)
      : csspropertyfontsynthesisstyle_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyfontsynthesisstyle_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::FontSynthesisWeight property)
      : csspropertyfontsynthesisweight_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyfontsynthesisweight_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::FontVariantAlternates property)
      : csspropertyfontvariantalternates_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyfontvariantalternates_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::FontVariantCaps property)
      : csspropertyfontvariantcaps_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyfontvariantcaps_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::FontVariantEastAsian property)
      : csspropertyfontvarianteastasian_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyfontvarianteastasian_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::FontVariantEmoji property)
      : csspropertyfontvariantemoji_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyfontvariantemoji_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::FontVariantLigatures property)
      : csspropertyfontvariantligatures_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyfontvariantligatures_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::FontVariantNumeric property)
      : csspropertyfontvariantnumeric_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyfontvariantnumeric_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::FontVariantPosition property)
      : csspropertyfontvariantposition_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyfontvariantposition_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::FontVariationSettings property)
      : csspropertyfontvariationsettings_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyfontvariationsettings_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::FontWeight property)
      : csspropertyfontweight_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyfontweight_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::TextOrientation property)
      : csspropertytextorientation_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertytextorientation_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::TextRendering property)
      : csspropertytextrendering_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertytextrendering_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::WebkitFontSmoothing property)
      : csspropertywebkitfontsmoothing_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertywebkitfontsmoothing_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::WebkitTextOrientation property)
      : csspropertywebkittextorientation_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertywebkittextorientation_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::WebkitWritingMode property)
      : csspropertywebkitwritingmode_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertywebkitwritingmode_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::WritingMode property)
      : csspropertywritingmode_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertywritingmode_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::Zoom property)
      : csspropertyzoom_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyzoom_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::AccentColor property)
      : csspropertyaccentcolor_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyaccentcolor_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::AdditiveSymbols property)
      : csspropertyadditivesymbols_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyadditivesymbols_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::AlignContent property)
      : csspropertyaligncontent_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyaligncontent_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::AlignItems property)
      : csspropertyalignitems_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyalignitems_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::AlignSelf property)
      : csspropertyalignself_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyalignself_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::AlignmentBaseline property)
      : csspropertyalignmentbaseline_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyalignmentbaseline_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::All property)
      : csspropertyall_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyall_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::AnchorName property)
      : csspropertyanchorname_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyanchorname_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::AnchorScope property)
      : csspropertyanchorscope_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyanchorscope_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::AnimationDelay property)
      : csspropertyanimationdelay_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyanimationdelay_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::AnimationDirection property)
      : csspropertyanimationdirection_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyanimationdirection_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::AnimationDuration property)
      : csspropertyanimationduration_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyanimationduration_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::AnimationFillMode property)
      : csspropertyanimationfillmode_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyanimationfillmode_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::AnimationIterationCount property)
      : csspropertyanimationiterationcount_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyanimationiterationcount_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::AnimationName property)
      : csspropertyanimationname_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyanimationname_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::AnimationPlayState property)
      : csspropertyanimationplaystate_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyanimationplaystate_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::AnimationTimingFunction property)
      : csspropertyanimationtimingfunction_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyanimationtimingfunction_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::AscentOverride property)
      : csspropertyascentoverride_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyascentoverride_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::AspectRatio property)
      : csspropertyaspectratio_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyaspectratio_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::BackdropFilter property)
      : csspropertybackdropfilter_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertybackdropfilter_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::BackfaceVisibility property)
      : csspropertybackfacevisibility_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertybackfacevisibility_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::BackgroundAttachment property)
      : csspropertybackgroundattachment_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertybackgroundattachment_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::BackgroundBlendMode property)
      : csspropertybackgroundblendmode_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertybackgroundblendmode_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::BackgroundClip property)
      : csspropertybackgroundclip_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertybackgroundclip_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::BackgroundColor property)
      : csspropertybackgroundcolor_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertybackgroundcolor_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::BackgroundImage property)
      : csspropertybackgroundimage_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertybackgroundimage_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::BackgroundOrigin property)
      : csspropertybackgroundorigin_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertybackgroundorigin_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::BackgroundPositionX property)
      : csspropertybackgroundpositionx_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertybackgroundpositionx_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::BackgroundPositionY property)
      : csspropertybackgroundpositiony_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertybackgroundpositiony_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::BackgroundRepeat property)
      : csspropertybackgroundrepeat_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertybackgroundrepeat_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::BackgroundSize property)
      : csspropertybackgroundsize_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertybackgroundsize_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::BasePalette property)
      : csspropertybasepalette_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertybasepalette_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::BlockSize property)
      : csspropertyblocksize_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyblocksize_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::BorderBlockEndColor property)
      : csspropertyborderblockendcolor_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyborderblockendcolor_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::BorderBlockEndStyle property)
      : csspropertyborderblockendstyle_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyborderblockendstyle_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::BorderBlockEndWidth property)
      : csspropertyborderblockendwidth_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyborderblockendwidth_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::BorderBlockStartColor property)
      : csspropertyborderblockstartcolor_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyborderblockstartcolor_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::BorderBlockStartStyle property)
      : csspropertyborderblockstartstyle_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyborderblockstartstyle_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::BorderBlockStartWidth property)
      : csspropertyborderblockstartwidth_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyborderblockstartwidth_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::BorderBottomColor property)
      : csspropertyborderbottomcolor_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyborderbottomcolor_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::BorderBottomLeftRadius property)
      : csspropertyborderbottomleftradius_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyborderbottomleftradius_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::BorderBottomRightRadius property)
      : csspropertyborderbottomrightradius_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyborderbottomrightradius_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::BorderBottomStyle property)
      : csspropertyborderbottomstyle_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyborderbottomstyle_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::BorderBottomWidth property)
      : csspropertyborderbottomwidth_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyborderbottomwidth_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::BorderCollapse property)
      : csspropertybordercollapse_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertybordercollapse_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::BorderEndEndRadius property)
      : csspropertyborderendendradius_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyborderendendradius_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::BorderEndStartRadius property)
      : csspropertyborderendstartradius_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyborderendstartradius_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::BorderImageOutset property)
      : csspropertyborderimageoutset_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyborderimageoutset_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::BorderImageRepeat property)
      : csspropertyborderimagerepeat_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyborderimagerepeat_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::BorderImageSlice property)
      : csspropertyborderimageslice_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyborderimageslice_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::BorderImageSource property)
      : csspropertyborderimagesource_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyborderimagesource_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::BorderImageWidth property)
      : csspropertyborderimagewidth_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyborderimagewidth_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::BorderInlineEndColor property)
      : csspropertyborderinlineendcolor_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyborderinlineendcolor_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::BorderInlineEndStyle property)
      : csspropertyborderinlineendstyle_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyborderinlineendstyle_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::BorderInlineEndWidth property)
      : csspropertyborderinlineendwidth_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyborderinlineendwidth_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::BorderInlineStartColor property)
      : csspropertyborderinlinestartcolor_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyborderinlinestartcolor_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::BorderInlineStartStyle property)
      : csspropertyborderinlinestartstyle_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyborderinlinestartstyle_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::BorderInlineStartWidth property)
      : csspropertyborderinlinestartwidth_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyborderinlinestartwidth_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::BorderLeftColor property)
      : csspropertyborderleftcolor_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyborderleftcolor_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::BorderLeftStyle property)
      : csspropertyborderleftstyle_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyborderleftstyle_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::BorderLeftWidth property)
      : csspropertyborderleftwidth_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyborderleftwidth_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::BorderRightColor property)
      : csspropertyborderrightcolor_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyborderrightcolor_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::BorderRightStyle property)
      : csspropertyborderrightstyle_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyborderrightstyle_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::BorderRightWidth property)
      : csspropertyborderrightwidth_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyborderrightwidth_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::BorderStartEndRadius property)
      : csspropertyborderstartendradius_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyborderstartendradius_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::BorderStartStartRadius property)
      : csspropertyborderstartstartradius_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyborderstartstartradius_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::BorderTopColor property)
      : csspropertybordertopcolor_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertybordertopcolor_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::BorderTopLeftRadius property)
      : csspropertybordertopleftradius_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertybordertopleftradius_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::BorderTopRightRadius property)
      : csspropertybordertoprightradius_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertybordertoprightradius_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::BorderTopStyle property)
      : csspropertybordertopstyle_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertybordertopstyle_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::BorderTopWidth property)
      : csspropertybordertopwidth_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertybordertopwidth_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::Bottom property)
      : csspropertybottom_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertybottom_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::BoxDecorationBreak property)
      : csspropertyboxdecorationbreak_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyboxdecorationbreak_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::BoxShadow property)
      : csspropertyboxshadow_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyboxshadow_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::BoxSizing property)
      : csspropertyboxsizing_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyboxsizing_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::BreakAfter property)
      : csspropertybreakafter_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertybreakafter_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::BreakBefore property)
      : csspropertybreakbefore_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertybreakbefore_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::BreakInside property)
      : csspropertybreakinside_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertybreakinside_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::BufferedRendering property)
      : csspropertybufferedrendering_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertybufferedrendering_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::CaptionSide property)
      : csspropertycaptionside_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertycaptionside_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::CaretColor property)
      : csspropertycaretcolor_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertycaretcolor_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::Clear property)
      : csspropertyclear_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyclear_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::Clip property)
      : csspropertyclip_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyclip_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::ClipPath property)
      : csspropertyclippath_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyclippath_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::ClipRule property)
      : csspropertycliprule_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertycliprule_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::ColorInterpolation property)
      : csspropertycolorinterpolation_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertycolorinterpolation_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::ColorInterpolationFilters property)
      : csspropertycolorinterpolationfilters_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertycolorinterpolationfilters_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::ColorRendering property)
      : csspropertycolorrendering_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertycolorrendering_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::ColumnCount property)
      : csspropertycolumncount_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertycolumncount_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::ColumnFill property)
      : csspropertycolumnfill_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertycolumnfill_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::ColumnGap property)
      : csspropertycolumngap_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertycolumngap_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::ColumnRuleColor property)
      : csspropertycolumnrulecolor_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertycolumnrulecolor_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::ColumnRuleStyle property)
      : csspropertycolumnrulestyle_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertycolumnrulestyle_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::ColumnRuleWidth property)
      : csspropertycolumnrulewidth_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertycolumnrulewidth_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::ColumnSpan property)
      : csspropertycolumnspan_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertycolumnspan_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::ColumnWidth property)
      : csspropertycolumnwidth_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertycolumnwidth_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::Contain property)
      : csspropertycontain_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertycontain_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::ContainIntrinsicHeight property)
      : csspropertycontainintrinsicheight_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertycontainintrinsicheight_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::ContainIntrinsicWidth property)
      : csspropertycontainintrinsicwidth_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertycontainintrinsicwidth_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::ContainerName property)
      : csspropertycontainername_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertycontainername_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::ContainerType property)
      : csspropertycontainertype_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertycontainertype_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::Content property)
      : csspropertycontent_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertycontent_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::ContentVisibility property)
      : csspropertycontentvisibility_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertycontentvisibility_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::CounterIncrement property)
      : csspropertycounterincrement_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertycounterincrement_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::CounterReset property)
      : csspropertycounterreset_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertycounterreset_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::DescentOverride property)
      : csspropertydescentoverride_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertydescentoverride_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::Display property)
      : csspropertydisplay_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertydisplay_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::DominantBaseline property)
      : csspropertydominantbaseline_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertydominantbaseline_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::EmptyCells property)
      : csspropertyemptycells_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyemptycells_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::Fallback property)
      : csspropertyfallback_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyfallback_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::FieldSizing property)
      : csspropertyfieldsizing_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyfieldsizing_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::FillOpacity property)
      : csspropertyfillopacity_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyfillopacity_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::FillRule property)
      : csspropertyfillrule_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyfillrule_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::Filter property)
      : csspropertyfilter_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyfilter_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::FlexBasis property)
      : csspropertyflexbasis_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyflexbasis_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::FlexDirection property)
      : csspropertyflexdirection_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyflexdirection_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::FlexGrow property)
      : csspropertyflexgrow_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyflexgrow_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::FlexShrink property)
      : csspropertyflexshrink_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyflexshrink_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::FlexWrap property)
      : csspropertyflexwrap_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyflexwrap_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::Float property)
      : csspropertyfloat_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyfloat_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::FloodColor property)
      : csspropertyfloodcolor_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyfloodcolor_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::FloodOpacity property)
      : csspropertyfloodopacity_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyfloodopacity_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::FontDisplay property)
      : csspropertyfontdisplay_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyfontdisplay_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::GridAutoColumns property)
      : csspropertygridautocolumns_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertygridautocolumns_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::GridAutoFlow property)
      : csspropertygridautoflow_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertygridautoflow_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::GridAutoRows property)
      : csspropertygridautorows_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertygridautorows_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::GridColumnEnd property)
      : csspropertygridcolumnend_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertygridcolumnend_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::GridColumnStart property)
      : csspropertygridcolumnstart_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertygridcolumnstart_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::GridRowEnd property)
      : csspropertygridrowend_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertygridrowend_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::GridRowStart property)
      : csspropertygridrowstart_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertygridrowstart_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::GridTemplateAreas property)
      : csspropertygridtemplateareas_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertygridtemplateareas_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::GridTemplateColumns property)
      : csspropertygridtemplatecolumns_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertygridtemplatecolumns_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::GridTemplateRows property)
      : csspropertygridtemplaterows_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertygridtemplaterows_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::Height property)
      : csspropertyheight_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyheight_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::ImageOrientation property)
      : csspropertyimageorientation_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyimageorientation_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::ImageRendering property)
      : csspropertyimagerendering_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyimagerendering_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::Inherits property)
      : csspropertyinherits_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyinherits_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::InitialLetter property)
      : csspropertyinitialletter_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyinitialletter_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::InitialValue property)
      : csspropertyinitialvalue_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyinitialvalue_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::InlineSize property)
      : csspropertyinlinesize_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyinlinesize_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::InsetBlockEnd property)
      : csspropertyinsetblockend_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyinsetblockend_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::InsetBlockStart property)
      : csspropertyinsetblockstart_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyinsetblockstart_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::InsetInlineEnd property)
      : csspropertyinsetinlineend_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyinsetinlineend_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::InsetInlineStart property)
      : csspropertyinsetinlinestart_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyinsetinlinestart_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::Isolation property)
      : csspropertyisolation_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyisolation_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::JustifyContent property)
      : csspropertyjustifycontent_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyjustifycontent_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::JustifyItems property)
      : csspropertyjustifyitems_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyjustifyitems_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::JustifySelf property)
      : csspropertyjustifyself_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyjustifyself_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::Left property)
      : csspropertyleft_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyleft_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::LetterSpacing property)
      : csspropertyletterspacing_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyletterspacing_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::LightingColor property)
      : csspropertylightingcolor_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertylightingcolor_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::LineBreak property)
      : csspropertylinebreak_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertylinebreak_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::LineClamp property)
      : csspropertylineclamp_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertylineclamp_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::LineGapOverride property)
      : csspropertylinegapoverride_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertylinegapoverride_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::LineHeight property)
      : csspropertylineheight_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertylineheight_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::ListStyleType property)
      : csspropertyliststyletype_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyliststyletype_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::MarginBlockEnd property)
      : csspropertymarginblockend_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertymarginblockend_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::MarginBlockStart property)
      : csspropertymarginblockstart_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertymarginblockstart_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::MarginBottom property)
      : csspropertymarginbottom_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertymarginbottom_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::MarginInlineEnd property)
      : csspropertymargininlineend_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertymargininlineend_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::MarginInlineStart property)
      : csspropertymargininlinestart_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertymargininlinestart_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::MarginLeft property)
      : csspropertymarginleft_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertymarginleft_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::MarginRight property)
      : csspropertymarginright_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertymarginright_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::MarginTop property)
      : csspropertymargintop_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertymargintop_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::MarkerEnd property)
      : csspropertymarkerend_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertymarkerend_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::MarkerMid property)
      : csspropertymarkermid_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertymarkermid_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::MarkerStart property)
      : csspropertymarkerstart_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertymarkerstart_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::MathShift property)
      : csspropertymathshift_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertymathshift_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::MathStyle property)
      : csspropertymathstyle_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertymathstyle_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::MaxBlockSize property)
      : csspropertymaxblocksize_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertymaxblocksize_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::MaxHeight property)
      : csspropertymaxheight_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertymaxheight_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::MaxInlineSize property)
      : csspropertymaxinlinesize_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertymaxinlinesize_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::MaxWidth property)
      : csspropertymaxwidth_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertymaxwidth_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::MinBlockSize property)
      : csspropertyminblocksize_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyminblocksize_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::MinHeight property)
      : csspropertyminheight_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyminheight_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::MinInlineSize property)
      : csspropertymininlinesize_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertymininlinesize_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::MinWidth property)
      : csspropertyminwidth_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyminwidth_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::MixBlendMode property)
      : csspropertymixblendmode_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertymixblendmode_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::Navigation property)
      : csspropertynavigation_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertynavigation_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::Negative property)
      : csspropertynegative_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertynegative_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::ObjectFit property)
      : csspropertyobjectfit_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyobjectfit_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::ObjectPosition property)
      : csspropertyobjectposition_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyobjectposition_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::ObjectViewBox property)
      : csspropertyobjectviewbox_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyobjectviewbox_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::OffsetAnchor property)
      : csspropertyoffsetanchor_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyoffsetanchor_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::OffsetDistance property)
      : csspropertyoffsetdistance_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyoffsetdistance_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::OffsetPath property)
      : csspropertyoffsetpath_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyoffsetpath_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::OffsetPosition property)
      : csspropertyoffsetposition_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyoffsetposition_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::OffsetRotate property)
      : csspropertyoffsetrotate_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyoffsetrotate_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::Opacity property)
      : csspropertyopacity_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyopacity_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::Order property)
      : csspropertyorder_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyorder_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::OriginTrialTestProperty property)
      : csspropertyorigintrialtestproperty_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyorigintrialtestproperty_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::Orphans property)
      : csspropertyorphans_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyorphans_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::OutlineColor property)
      : csspropertyoutlinecolor_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyoutlinecolor_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::OutlineOffset property)
      : csspropertyoutlineoffset_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyoutlineoffset_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::OutlineStyle property)
      : csspropertyoutlinestyle_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyoutlinestyle_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::OutlineWidth property)
      : csspropertyoutlinewidth_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyoutlinewidth_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::OverflowAnchor property)
      : csspropertyoverflowanchor_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyoverflowanchor_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::OverflowBlock property)
      : csspropertyoverflowblock_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyoverflowblock_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::OverflowClipMargin property)
      : csspropertyoverflowclipmargin_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyoverflowclipmargin_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::OverflowInline property)
      : csspropertyoverflowinline_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyoverflowinline_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::OverflowWrap property)
      : csspropertyoverflowwrap_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyoverflowwrap_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::OverflowX property)
      : csspropertyoverflowx_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyoverflowx_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::OverflowY property)
      : csspropertyoverflowy_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyoverflowy_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::Overlay property)
      : csspropertyoverlay_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyoverlay_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::OverrideColors property)
      : csspropertyoverridecolors_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyoverridecolors_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::Pad property)
      : csspropertypad_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertypad_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::PaddingBlockEnd property)
      : csspropertypaddingblockend_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertypaddingblockend_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::PaddingBlockStart property)
      : csspropertypaddingblockstart_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertypaddingblockstart_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::PaddingBottom property)
      : csspropertypaddingbottom_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertypaddingbottom_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::PaddingInlineEnd property)
      : csspropertypaddinginlineend_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertypaddinginlineend_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::PaddingInlineStart property)
      : csspropertypaddinginlinestart_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertypaddinginlinestart_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::PaddingLeft property)
      : csspropertypaddingleft_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertypaddingleft_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::PaddingRight property)
      : csspropertypaddingright_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertypaddingright_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::PaddingTop property)
      : csspropertypaddingtop_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertypaddingtop_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::Page property)
      : csspropertypage_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertypage_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::PageOrientation property)
      : csspropertypageorientation_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertypageorientation_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::Perspective property)
      : csspropertyperspective_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyperspective_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::PerspectiveOrigin property)
      : csspropertyperspectiveorigin_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyperspectiveorigin_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::PointerEvents property)
      : csspropertypointerevents_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertypointerevents_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::PopoverHideDelay property)
      : csspropertypopoverhidedelay_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertypopoverhidedelay_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::PopoverShowDelay property)
      : csspropertypopovershowdelay_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertypopovershowdelay_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::Prefix property)
      : csspropertyprefix_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyprefix_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::Quotes property)
      : csspropertyquotes_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyquotes_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::Range property)
      : csspropertyrange_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyrange_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::Resize property)
      : csspropertyresize_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyresize_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::Right property)
      : csspropertyright_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyright_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::Rotate property)
      : csspropertyrotate_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyrotate_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::RowGap property)
      : csspropertyrowgap_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyrowgap_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::Scale property)
      : csspropertyscale_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyscale_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::Size property)
      : csspropertysize_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertysize_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::SizeAdjust property)
      : csspropertysizeadjust_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertysizeadjust_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::Speak property)
      : csspropertyspeak_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyspeak_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::SpeakAs property)
      : csspropertyspeakas_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyspeakas_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::Src property)
      : csspropertysrc_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertysrc_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::StopOpacity property)
      : csspropertystopopacity_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertystopopacity_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::Suffix property)
      : csspropertysuffix_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertysuffix_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::Symbols property)
      : csspropertysymbols_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertysymbols_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::Syntax property)
      : csspropertysyntax_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertysyntax_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::System property)
      : csspropertysystem_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertysystem_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::TabSize property)
      : csspropertytabsize_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertytabsize_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::TableLayout property)
      : csspropertytablelayout_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertytablelayout_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::TextAlign property)
      : csspropertytextalign_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertytextalign_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::TextAlignLast property)
      : csspropertytextalignlast_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertytextalignlast_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::TextAnchor property)
      : csspropertytextanchor_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertytextanchor_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::TextBoxEdge property)
      : csspropertytextboxedge_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertytextboxedge_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::TextBoxTrim property)
      : csspropertytextboxtrim_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertytextboxtrim_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::TextCombineUpright property)
      : csspropertytextcombineupright_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertytextcombineupright_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::TextDecorationColor property)
      : csspropertytextdecorationcolor_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertytextdecorationcolor_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::TextDecorationLine property)
      : csspropertytextdecorationline_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertytextdecorationline_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::TextDecorationSkipInk property)
      : csspropertytextdecorationskipink_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertytextdecorationskipink_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::TextDecorationStyle property)
      : csspropertytextdecorationstyle_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertytextdecorationstyle_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::TextDecorationThickness property)
      : csspropertytextdecorationthickness_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertytextdecorationthickness_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::TextEmphasisColor property)
      : csspropertytextemphasiscolor_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertytextemphasiscolor_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::TextEmphasisPosition property)
      : csspropertytextemphasisposition_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertytextemphasisposition_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::TextEmphasisStyle property)
      : csspropertytextemphasisstyle_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertytextemphasisstyle_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::TextIndent property)
      : csspropertytextindent_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertytextindent_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::TextOverflow property)
      : csspropertytextoverflow_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertytextoverflow_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::TextShadow property)
      : csspropertytextshadow_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertytextshadow_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::TextTransform property)
      : csspropertytexttransform_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertytexttransform_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::TextUnderlineOffset property)
      : csspropertytextunderlineoffset_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertytextunderlineoffset_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::TextUnderlinePosition property)
      : csspropertytextunderlineposition_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertytextunderlineposition_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::TextWrap property)
      : csspropertytextwrap_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertytextwrap_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::TimelineScope property)
      : csspropertytimelinescope_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertytimelinescope_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::Top property)
      : csspropertytop_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertytop_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::TouchAction property)
      : csspropertytouchaction_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertytouchaction_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::Transform property)
      : csspropertytransform_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertytransform_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::TransformBox property)
      : csspropertytransformbox_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertytransformbox_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::TransformOrigin property)
      : csspropertytransformorigin_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertytransformorigin_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::TransformStyle property)
      : csspropertytransformstyle_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertytransformstyle_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::TransitionBehavior property)
      : csspropertytransitionbehavior_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertytransitionbehavior_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::TransitionDelay property)
      : csspropertytransitiondelay_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertytransitiondelay_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::TransitionDuration property)
      : csspropertytransitionduration_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertytransitionduration_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::TransitionProperty property)
      : csspropertytransitionproperty_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertytransitionproperty_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::TransitionTimingFunction property)
      : csspropertytransitiontimingfunction_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertytransitiontimingfunction_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::Types property)
      : csspropertytypes_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertytypes_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::UnicodeRange property)
      : csspropertyunicoderange_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyunicoderange_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::UserSelect property)
      : csspropertyuserselect_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyuserselect_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::VerticalAlign property)
      : csspropertyverticalalign_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyverticalalign_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::Visibility property)
      : csspropertyvisibility_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyvisibility_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::WebkitLineBreak property)
      : csspropertywebkitlinebreak_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertywebkitlinebreak_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::WebkitLineClamp property)
      : csspropertywebkitlineclamp_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertywebkitlineclamp_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::WhiteSpaceCollapse property)
      : csspropertywhitespacecollapse_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertywhitespacecollapse_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::Widows property)
      : csspropertywidows_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertywidows_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::Width property)
      : csspropertywidth_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertywidth_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::WillChange property)
      : csspropertywillchange_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertywillchange_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::WordBreak property)
      : csspropertywordbreak_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertywordbreak_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::WordSpacing property)
      : csspropertywordspacing_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertywordspacing_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::ZIndex property)
      : csspropertyzindex_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyzindex_));
    }
  constexpr CSSPropertyUnion(::webf::css_shorthand::Animation property)
      : csspropertyanimation_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyanimation_));
    }
  constexpr CSSPropertyUnion(::webf::css_shorthand::Background property)
      : csspropertybackground_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertybackground_));
    }
  constexpr CSSPropertyUnion(::webf::css_shorthand::BackgroundPosition property)
      : csspropertybackgroundposition_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertybackgroundposition_));
    }
  constexpr CSSPropertyUnion(::webf::css_shorthand::Border property)
      : csspropertyborder_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyborder_));
    }
  constexpr CSSPropertyUnion(::webf::css_shorthand::BorderBlock property)
      : csspropertyborderblock_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyborderblock_));
    }
  constexpr CSSPropertyUnion(::webf::css_shorthand::BorderBlockColor property)
      : csspropertyborderblockcolor_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyborderblockcolor_));
    }
  constexpr CSSPropertyUnion(::webf::css_shorthand::BorderBlockEnd property)
      : csspropertyborderblockend_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyborderblockend_));
    }
  constexpr CSSPropertyUnion(::webf::css_shorthand::BorderBlockStart property)
      : csspropertyborderblockstart_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyborderblockstart_));
    }
  constexpr CSSPropertyUnion(::webf::css_shorthand::BorderBlockStyle property)
      : csspropertyborderblockstyle_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyborderblockstyle_));
    }
  constexpr CSSPropertyUnion(::webf::css_shorthand::BorderBlockWidth property)
      : csspropertyborderblockwidth_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyborderblockwidth_));
    }
  constexpr CSSPropertyUnion(::webf::css_shorthand::BorderBottom property)
      : csspropertyborderbottom_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyborderbottom_));
    }
  constexpr CSSPropertyUnion(::webf::css_shorthand::BorderColor property)
      : csspropertybordercolor_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertybordercolor_));
    }
  constexpr CSSPropertyUnion(::webf::css_shorthand::BorderImage property)
      : csspropertyborderimage_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyborderimage_));
    }
  constexpr CSSPropertyUnion(::webf::css_shorthand::BorderInline property)
      : csspropertyborderinline_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyborderinline_));
    }
  constexpr CSSPropertyUnion(::webf::css_shorthand::BorderInlineColor property)
      : csspropertyborderinlinecolor_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyborderinlinecolor_));
    }
  constexpr CSSPropertyUnion(::webf::css_shorthand::BorderInlineEnd property)
      : csspropertyborderinlineend_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyborderinlineend_));
    }
  constexpr CSSPropertyUnion(::webf::css_shorthand::BorderInlineStart property)
      : csspropertyborderinlinestart_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyborderinlinestart_));
    }
  constexpr CSSPropertyUnion(::webf::css_shorthand::BorderInlineStyle property)
      : csspropertyborderinlinestyle_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyborderinlinestyle_));
    }
  constexpr CSSPropertyUnion(::webf::css_shorthand::BorderInlineWidth property)
      : csspropertyborderinlinewidth_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyborderinlinewidth_));
    }
  constexpr CSSPropertyUnion(::webf::css_shorthand::BorderLeft property)
      : csspropertyborderleft_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyborderleft_));
    }
  constexpr CSSPropertyUnion(::webf::css_shorthand::BorderRadius property)
      : csspropertyborderradius_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyborderradius_));
    }
  constexpr CSSPropertyUnion(::webf::css_shorthand::BorderRight property)
      : csspropertyborderright_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyborderright_));
    }
  constexpr CSSPropertyUnion(::webf::css_shorthand::BorderSpacing property)
      : csspropertyborderspacing_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyborderspacing_));
    }
  constexpr CSSPropertyUnion(::webf::css_shorthand::BorderStyle property)
      : csspropertyborderstyle_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyborderstyle_));
    }
  constexpr CSSPropertyUnion(::webf::css_shorthand::BorderTop property)
      : csspropertybordertop_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertybordertop_));
    }
  constexpr CSSPropertyUnion(::webf::css_shorthand::BorderWidth property)
      : csspropertyborderwidth_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyborderwidth_));
    }
  constexpr CSSPropertyUnion(::webf::css_shorthand::ColumnRule property)
      : csspropertycolumnrule_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertycolumnrule_));
    }
  constexpr CSSPropertyUnion(::webf::css_shorthand::Columns property)
      : csspropertycolumns_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertycolumns_));
    }
  constexpr CSSPropertyUnion(::webf::css_shorthand::Container property)
      : csspropertycontainer_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertycontainer_));
    }
  constexpr CSSPropertyUnion(::webf::css_shorthand::Flex property)
      : csspropertyflex_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyflex_));
    }
  constexpr CSSPropertyUnion(::webf::css_shorthand::FlexFlow property)
      : csspropertyflexflow_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyflexflow_));
    }
  constexpr CSSPropertyUnion(::webf::css_shorthand::Font property)
      : csspropertyfont_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyfont_));
    }
  constexpr CSSPropertyUnion(::webf::css_shorthand::FontSynthesis property)
      : csspropertyfontsynthesis_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyfontsynthesis_));
    }
  constexpr CSSPropertyUnion(::webf::css_shorthand::FontVariant property)
      : csspropertyfontvariant_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyfontvariant_));
    }
  constexpr CSSPropertyUnion(::webf::css_shorthand::Gap property)
      : csspropertygap_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertygap_));
    }
  constexpr CSSPropertyUnion(::webf::css_shorthand::Grid property)
      : csspropertygrid_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertygrid_));
    }
  constexpr CSSPropertyUnion(::webf::css_shorthand::GridArea property)
      : csspropertygridarea_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertygridarea_));
    }
  constexpr CSSPropertyUnion(::webf::css_shorthand::GridColumn property)
      : csspropertygridcolumn_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertygridcolumn_));
    }
  constexpr CSSPropertyUnion(::webf::css_shorthand::GridRow property)
      : csspropertygridrow_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertygridrow_));
    }
  constexpr CSSPropertyUnion(::webf::css_shorthand::GridTemplate property)
      : csspropertygridtemplate_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertygridtemplate_));
    }
  constexpr CSSPropertyUnion(::webf::css_shorthand::Inset property)
      : csspropertyinset_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyinset_));
    }
  constexpr CSSPropertyUnion(::webf::css_shorthand::InsetBlock property)
      : csspropertyinsetblock_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyinsetblock_));
    }
  constexpr CSSPropertyUnion(::webf::css_shorthand::InsetInline property)
      : csspropertyinsetinline_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyinsetinline_));
    }
  constexpr CSSPropertyUnion(::webf::css_shorthand::Margin property)
      : csspropertymargin_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertymargin_));
    }
  constexpr CSSPropertyUnion(::webf::css_shorthand::MarginBlock property)
      : csspropertymarginblock_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertymarginblock_));
    }
  constexpr CSSPropertyUnion(::webf::css_shorthand::MarginInline property)
      : csspropertymargininline_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertymargininline_));
    }
  constexpr CSSPropertyUnion(::webf::css_shorthand::Marker property)
      : csspropertymarker_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertymarker_));
    }
  constexpr CSSPropertyUnion(::webf::css_shorthand::Offset property)
      : csspropertyoffset_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyoffset_));
    }
  constexpr CSSPropertyUnion(::webf::css_shorthand::Outline property)
      : csspropertyoutline_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyoutline_));
    }
  constexpr CSSPropertyUnion(::webf::css_shorthand::Overflow property)
      : csspropertyoverflow_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyoverflow_));
    }
  constexpr CSSPropertyUnion(::webf::css_shorthand::Padding property)
      : csspropertypadding_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertypadding_));
    }
  constexpr CSSPropertyUnion(::webf::css_shorthand::PaddingBlock property)
      : csspropertypaddingblock_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertypaddingblock_));
    }
  constexpr CSSPropertyUnion(::webf::css_shorthand::PaddingInline property)
      : csspropertypaddinginline_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertypaddinginline_));
    }
  constexpr CSSPropertyUnion(::webf::css_shorthand::PageBreakAfter property)
      : csspropertypagebreakafter_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertypagebreakafter_));
    }
  constexpr CSSPropertyUnion(::webf::css_shorthand::PageBreakBefore property)
      : csspropertypagebreakbefore_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertypagebreakbefore_));
    }
  constexpr CSSPropertyUnion(::webf::css_shorthand::PageBreakInside property)
      : csspropertypagebreakinside_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertypagebreakinside_));
    }
  constexpr CSSPropertyUnion(::webf::css_shorthand::PlaceContent property)
      : csspropertyplacecontent_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyplacecontent_));
    }
  constexpr CSSPropertyUnion(::webf::css_shorthand::PlaceItems property)
      : csspropertyplaceitems_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyplaceitems_));
    }
  constexpr CSSPropertyUnion(::webf::css_shorthand::PlaceSelf property)
      : csspropertyplaceself_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyplaceself_));
    }
  constexpr CSSPropertyUnion(::webf::css_shorthand::TextDecoration property)
      : csspropertytextdecoration_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertytextdecoration_));
    }
  constexpr CSSPropertyUnion(::webf::css_shorthand::TextEmphasis property)
      : csspropertytextemphasis_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertytextemphasis_));
    }
  constexpr CSSPropertyUnion(::webf::css_shorthand::Transition property)
      : csspropertytransition_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertytransition_));
    }
  constexpr CSSPropertyUnion(::webf::css_shorthand::WebkitColumnBreakAfter property)
      : csspropertywebkitcolumnbreakafter_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertywebkitcolumnbreakafter_));
    }
  constexpr CSSPropertyUnion(::webf::css_shorthand::WebkitColumnBreakBefore property)
      : csspropertywebkitcolumnbreakbefore_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertywebkitcolumnbreakbefore_));
    }
  constexpr CSSPropertyUnion(::webf::css_shorthand::WebkitColumnBreakInside property)
      : csspropertywebkitcolumnbreakinside_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertywebkitcolumnbreakinside_));
    }
  constexpr CSSPropertyUnion(::webf::css_shorthand::WhiteSpace property)
      : csspropertywhitespace_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertywhitespace_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::WebkitBorderAfter property)
      : csspropertyaliaswebkitborderafter_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyaliaswebkitborderafter_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::WebkitBorderBefore property)
      : csspropertyaliaswebkitborderbefore_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyaliaswebkitborderbefore_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::WebkitBorderEnd property)
      : csspropertyaliaswebkitborderend_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyaliaswebkitborderend_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::WebkitBorderStart property)
      : csspropertyaliaswebkitborderstart_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyaliaswebkitborderstart_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::WebkitAlignContent property)
      : csspropertyaliaswebkitaligncontent_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyaliaswebkitaligncontent_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::WebkitAlignItems property)
      : csspropertyaliaswebkitalignitems_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyaliaswebkitalignitems_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::WebkitAlignSelf property)
      : csspropertyaliaswebkitalignself_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyaliaswebkitalignself_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::WebkitBackfaceVisibility property)
      : csspropertyaliaswebkitbackfacevisibility_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyaliaswebkitbackfacevisibility_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::WebkitBackgroundClip property)
      : csspropertyaliaswebkitbackgroundclip_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyaliaswebkitbackgroundclip_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::WebkitBackgroundOrigin property)
      : csspropertyaliaswebkitbackgroundorigin_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyaliaswebkitbackgroundorigin_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::WebkitBackgroundSize property)
      : csspropertyaliaswebkitbackgroundsize_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyaliaswebkitbackgroundsize_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::WebkitBorderBottomLeftRadius property)
      : csspropertyaliaswebkitborderbottomleftradius_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyaliaswebkitborderbottomleftradius_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::WebkitBorderBottomRightRadius property)
      : csspropertyaliaswebkitborderbottomrightradius_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyaliaswebkitborderbottomrightradius_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::WebkitBorderRadius property)
      : csspropertyaliaswebkitborderradius_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyaliaswebkitborderradius_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::WebkitBorderTopLeftRadius property)
      : csspropertyaliaswebkitbordertopleftradius_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyaliaswebkitbordertopleftradius_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::WebkitBorderTopRightRadius property)
      : csspropertyaliaswebkitbordertoprightradius_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyaliaswebkitbordertoprightradius_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::WebkitBoxShadow property)
      : csspropertyaliaswebkitboxshadow_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyaliaswebkitboxshadow_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::WebkitBoxSizing property)
      : csspropertyaliaswebkitboxsizing_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyaliaswebkitboxsizing_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::WebkitClipPath property)
      : csspropertyaliaswebkitclippath_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyaliaswebkitclippath_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::WebkitColumnCount property)
      : csspropertyaliaswebkitcolumncount_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyaliaswebkitcolumncount_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::WebkitColumnGap property)
      : csspropertyaliaswebkitcolumngap_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyaliaswebkitcolumngap_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::WebkitColumnRule property)
      : csspropertyaliaswebkitcolumnrule_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyaliaswebkitcolumnrule_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::WebkitColumnRuleColor property)
      : csspropertyaliaswebkitcolumnrulecolor_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyaliaswebkitcolumnrulecolor_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::WebkitColumnRuleStyle property)
      : csspropertyaliaswebkitcolumnrulestyle_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyaliaswebkitcolumnrulestyle_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::WebkitColumnRuleWidth property)
      : csspropertyaliaswebkitcolumnrulewidth_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyaliaswebkitcolumnrulewidth_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::WebkitColumnSpan property)
      : csspropertyaliaswebkitcolumnspan_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyaliaswebkitcolumnspan_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::WebkitColumnWidth property)
      : csspropertyaliaswebkitcolumnwidth_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyaliaswebkitcolumnwidth_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::WebkitColumns property)
      : csspropertyaliaswebkitcolumns_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyaliaswebkitcolumns_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::WebkitFilter property)
      : csspropertyaliaswebkitfilter_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyaliaswebkitfilter_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::WebkitFlex property)
      : csspropertyaliaswebkitflex_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyaliaswebkitflex_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::WebkitFlexBasis property)
      : csspropertyaliaswebkitflexbasis_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyaliaswebkitflexbasis_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::WebkitFlexDirection property)
      : csspropertyaliaswebkitflexdirection_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyaliaswebkitflexdirection_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::WebkitFlexFlow property)
      : csspropertyaliaswebkitflexflow_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyaliaswebkitflexflow_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::WebkitFlexGrow property)
      : csspropertyaliaswebkitflexgrow_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyaliaswebkitflexgrow_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::WebkitFlexShrink property)
      : csspropertyaliaswebkitflexshrink_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyaliaswebkitflexshrink_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::WebkitFlexWrap property)
      : csspropertyaliaswebkitflexwrap_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyaliaswebkitflexwrap_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::WebkitFontFeatureSettings property)
      : csspropertyaliaswebkitfontfeaturesettings_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyaliaswebkitfontfeaturesettings_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::WebkitJustifyContent property)
      : csspropertyaliaswebkitjustifycontent_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyaliaswebkitjustifycontent_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::WebkitOpacity property)
      : csspropertyaliaswebkitopacity_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyaliaswebkitopacity_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::WebkitOrder property)
      : csspropertyaliaswebkitorder_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyaliaswebkitorder_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::WebkitPerspective property)
      : csspropertyaliaswebkitperspective_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyaliaswebkitperspective_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::WebkitPerspectiveOrigin property)
      : csspropertyaliaswebkitperspectiveorigin_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyaliaswebkitperspectiveorigin_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::WebkitTextEmphasis property)
      : csspropertyaliaswebkittextemphasis_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyaliaswebkittextemphasis_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::WebkitTextEmphasisColor property)
      : csspropertyaliaswebkittextemphasiscolor_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyaliaswebkittextemphasiscolor_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::WebkitTextEmphasisPosition property)
      : csspropertyaliaswebkittextemphasisposition_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyaliaswebkittextemphasisposition_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::WebkitTextEmphasisStyle property)
      : csspropertyaliaswebkittextemphasisstyle_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyaliaswebkittextemphasisstyle_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::WebkitTextSizeAdjust property)
      : csspropertyaliaswebkittextsizeadjust_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyaliaswebkittextsizeadjust_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::WebkitTransformOrigin property)
      : csspropertyaliaswebkittransformorigin_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyaliaswebkittransformorigin_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::WebkitTransformStyle property)
      : csspropertyaliaswebkittransformstyle_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyaliaswebkittransformstyle_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::WebkitTransition property)
      : csspropertyaliaswebkittransition_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyaliaswebkittransition_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::WebkitTransitionDelay property)
      : csspropertyaliaswebkittransitiondelay_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyaliaswebkittransitiondelay_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::WebkitTransitionDuration property)
      : csspropertyaliaswebkittransitionduration_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyaliaswebkittransitionduration_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::WebkitTransitionProperty property)
      : csspropertyaliaswebkittransitionproperty_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyaliaswebkittransitionproperty_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::WebkitTransitionTimingFunction property)
      : csspropertyaliaswebkittransitiontimingfunction_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyaliaswebkittransitiontimingfunction_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::WebkitUserSelect property)
      : csspropertyaliaswebkituserselect_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyaliaswebkituserselect_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::WordWrap property)
      : csspropertyaliaswordwrap_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyaliaswordwrap_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::GridColumnGap property)
      : csspropertyaliasgridcolumngap_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyaliasgridcolumngap_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::GridRowGap property)
      : csspropertyaliasgridrowgap_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyaliasgridrowgap_));
    }
  constexpr CSSPropertyUnion(::webf::css_longhand::GridGap property)
      : csspropertyaliasgridgap_(std::move(property)) {
      assert(reinterpret_cast<const CSSUnresolvedProperty *>(this) ==
          static_cast<const CSSUnresolvedProperty *>(&csspropertyaliasgridgap_));
    }
  Variable variable_;
  ::webf::css_longhand::ColorScheme csspropertycolorscheme_;
  ::webf::css_longhand::ForcedColorAdjust csspropertyforcedcoloradjust_;
  ::webf::css_longhand::Position csspropertyposition_;
  ::webf::css_longhand::TextSizeAdjust csspropertytextsizeadjust_;
  ::webf::css_longhand::Color csspropertycolor_;
  ::webf::css_longhand::Direction csspropertydirection_;
  ::webf::css_longhand::FontFamily csspropertyfontfamily_;
  ::webf::css_longhand::FontFeatureSettings csspropertyfontfeaturesettings_;
  ::webf::css_longhand::FontKerning csspropertyfontkerning_;
  ::webf::css_longhand::FontOpticalSizing csspropertyfontopticalsizing_;
  ::webf::css_longhand::FontPalette csspropertyfontpalette_;
  ::webf::css_longhand::FontSize csspropertyfontsize_;
  ::webf::css_longhand::FontSizeAdjust csspropertyfontsizeadjust_;
  ::webf::css_longhand::FontStretch csspropertyfontstretch_;
  ::webf::css_longhand::FontStyle csspropertyfontstyle_;
  ::webf::css_longhand::FontSynthesisSmallCaps csspropertyfontsynthesissmallcaps_;
  ::webf::css_longhand::FontSynthesisStyle csspropertyfontsynthesisstyle_;
  ::webf::css_longhand::FontSynthesisWeight csspropertyfontsynthesisweight_;
  ::webf::css_longhand::FontVariantAlternates csspropertyfontvariantalternates_;
  ::webf::css_longhand::FontVariantCaps csspropertyfontvariantcaps_;
  ::webf::css_longhand::FontVariantEastAsian csspropertyfontvarianteastasian_;
  ::webf::css_longhand::FontVariantEmoji csspropertyfontvariantemoji_;
  ::webf::css_longhand::FontVariantLigatures csspropertyfontvariantligatures_;
  ::webf::css_longhand::FontVariantNumeric csspropertyfontvariantnumeric_;
  ::webf::css_longhand::FontVariantPosition csspropertyfontvariantposition_;
  ::webf::css_longhand::FontVariationSettings csspropertyfontvariationsettings_;
  ::webf::css_longhand::FontWeight csspropertyfontweight_;
  ::webf::css_longhand::TextOrientation csspropertytextorientation_;
  ::webf::css_longhand::TextRendering csspropertytextrendering_;
  ::webf::css_longhand::WebkitFontSmoothing csspropertywebkitfontsmoothing_;
  ::webf::css_longhand::WebkitTextOrientation csspropertywebkittextorientation_;
  ::webf::css_longhand::WebkitWritingMode csspropertywebkitwritingmode_;
  ::webf::css_longhand::WritingMode csspropertywritingmode_;
  ::webf::css_longhand::Zoom csspropertyzoom_;
  ::webf::css_longhand::AccentColor csspropertyaccentcolor_;
  ::webf::css_longhand::AdditiveSymbols csspropertyadditivesymbols_;
  ::webf::css_longhand::AlignContent csspropertyaligncontent_;
  ::webf::css_longhand::AlignItems csspropertyalignitems_;
  ::webf::css_longhand::AlignSelf csspropertyalignself_;
  ::webf::css_longhand::AlignmentBaseline csspropertyalignmentbaseline_;
  ::webf::css_longhand::All csspropertyall_;
  ::webf::css_longhand::AnchorName csspropertyanchorname_;
  ::webf::css_longhand::AnchorScope csspropertyanchorscope_;
  ::webf::css_longhand::AnimationDelay csspropertyanimationdelay_;
  ::webf::css_longhand::AnimationDirection csspropertyanimationdirection_;
  ::webf::css_longhand::AnimationDuration csspropertyanimationduration_;
  ::webf::css_longhand::AnimationFillMode csspropertyanimationfillmode_;
  ::webf::css_longhand::AnimationIterationCount csspropertyanimationiterationcount_;
  ::webf::css_longhand::AnimationName csspropertyanimationname_;
  ::webf::css_longhand::AnimationPlayState csspropertyanimationplaystate_;
  ::webf::css_longhand::AnimationTimingFunction csspropertyanimationtimingfunction_;
  ::webf::css_longhand::AscentOverride csspropertyascentoverride_;
  ::webf::css_longhand::AspectRatio csspropertyaspectratio_;
  ::webf::css_longhand::BackdropFilter csspropertybackdropfilter_;
  ::webf::css_longhand::BackfaceVisibility csspropertybackfacevisibility_;
  ::webf::css_longhand::BackgroundAttachment csspropertybackgroundattachment_;
  ::webf::css_longhand::BackgroundBlendMode csspropertybackgroundblendmode_;
  ::webf::css_longhand::BackgroundClip csspropertybackgroundclip_;
  ::webf::css_longhand::BackgroundColor csspropertybackgroundcolor_;
  ::webf::css_longhand::BackgroundImage csspropertybackgroundimage_;
  ::webf::css_longhand::BackgroundOrigin csspropertybackgroundorigin_;
  ::webf::css_longhand::BackgroundPositionX csspropertybackgroundpositionx_;
  ::webf::css_longhand::BackgroundPositionY csspropertybackgroundpositiony_;
  ::webf::css_longhand::BackgroundRepeat csspropertybackgroundrepeat_;
  ::webf::css_longhand::BackgroundSize csspropertybackgroundsize_;
  ::webf::css_longhand::BasePalette csspropertybasepalette_;
  ::webf::css_longhand::BlockSize csspropertyblocksize_;
  ::webf::css_longhand::BorderBlockEndColor csspropertyborderblockendcolor_;
  ::webf::css_longhand::BorderBlockEndStyle csspropertyborderblockendstyle_;
  ::webf::css_longhand::BorderBlockEndWidth csspropertyborderblockendwidth_;
  ::webf::css_longhand::BorderBlockStartColor csspropertyborderblockstartcolor_;
  ::webf::css_longhand::BorderBlockStartStyle csspropertyborderblockstartstyle_;
  ::webf::css_longhand::BorderBlockStartWidth csspropertyborderblockstartwidth_;
  ::webf::css_longhand::BorderBottomColor csspropertyborderbottomcolor_;
  ::webf::css_longhand::BorderBottomLeftRadius csspropertyborderbottomleftradius_;
  ::webf::css_longhand::BorderBottomRightRadius csspropertyborderbottomrightradius_;
  ::webf::css_longhand::BorderBottomStyle csspropertyborderbottomstyle_;
  ::webf::css_longhand::BorderBottomWidth csspropertyborderbottomwidth_;
  ::webf::css_longhand::BorderCollapse csspropertybordercollapse_;
  ::webf::css_longhand::BorderEndEndRadius csspropertyborderendendradius_;
  ::webf::css_longhand::BorderEndStartRadius csspropertyborderendstartradius_;
  ::webf::css_longhand::BorderImageOutset csspropertyborderimageoutset_;
  ::webf::css_longhand::BorderImageRepeat csspropertyborderimagerepeat_;
  ::webf::css_longhand::BorderImageSlice csspropertyborderimageslice_;
  ::webf::css_longhand::BorderImageSource csspropertyborderimagesource_;
  ::webf::css_longhand::BorderImageWidth csspropertyborderimagewidth_;
  ::webf::css_longhand::BorderInlineEndColor csspropertyborderinlineendcolor_;
  ::webf::css_longhand::BorderInlineEndStyle csspropertyborderinlineendstyle_;
  ::webf::css_longhand::BorderInlineEndWidth csspropertyborderinlineendwidth_;
  ::webf::css_longhand::BorderInlineStartColor csspropertyborderinlinestartcolor_;
  ::webf::css_longhand::BorderInlineStartStyle csspropertyborderinlinestartstyle_;
  ::webf::css_longhand::BorderInlineStartWidth csspropertyborderinlinestartwidth_;
  ::webf::css_longhand::BorderLeftColor csspropertyborderleftcolor_;
  ::webf::css_longhand::BorderLeftStyle csspropertyborderleftstyle_;
  ::webf::css_longhand::BorderLeftWidth csspropertyborderleftwidth_;
  ::webf::css_longhand::BorderRightColor csspropertyborderrightcolor_;
  ::webf::css_longhand::BorderRightStyle csspropertyborderrightstyle_;
  ::webf::css_longhand::BorderRightWidth csspropertyborderrightwidth_;
  ::webf::css_longhand::BorderStartEndRadius csspropertyborderstartendradius_;
  ::webf::css_longhand::BorderStartStartRadius csspropertyborderstartstartradius_;
  ::webf::css_longhand::BorderTopColor csspropertybordertopcolor_;
  ::webf::css_longhand::BorderTopLeftRadius csspropertybordertopleftradius_;
  ::webf::css_longhand::BorderTopRightRadius csspropertybordertoprightradius_;
  ::webf::css_longhand::BorderTopStyle csspropertybordertopstyle_;
  ::webf::css_longhand::BorderTopWidth csspropertybordertopwidth_;
  ::webf::css_longhand::Bottom csspropertybottom_;
  ::webf::css_longhand::BoxDecorationBreak csspropertyboxdecorationbreak_;
  ::webf::css_longhand::BoxShadow csspropertyboxshadow_;
  ::webf::css_longhand::BoxSizing csspropertyboxsizing_;
  ::webf::css_longhand::BreakAfter csspropertybreakafter_;
  ::webf::css_longhand::BreakBefore csspropertybreakbefore_;
  ::webf::css_longhand::BreakInside csspropertybreakinside_;
  ::webf::css_longhand::BufferedRendering csspropertybufferedrendering_;
  ::webf::css_longhand::CaptionSide csspropertycaptionside_;
  ::webf::css_longhand::CaretColor csspropertycaretcolor_;
  ::webf::css_longhand::Clear csspropertyclear_;
  ::webf::css_longhand::Clip csspropertyclip_;
  ::webf::css_longhand::ClipPath csspropertyclippath_;
  ::webf::css_longhand::ClipRule csspropertycliprule_;
  ::webf::css_longhand::ColorInterpolation csspropertycolorinterpolation_;
  ::webf::css_longhand::ColorInterpolationFilters csspropertycolorinterpolationfilters_;
  ::webf::css_longhand::ColorRendering csspropertycolorrendering_;
  ::webf::css_longhand::ColumnCount csspropertycolumncount_;
  ::webf::css_longhand::ColumnFill csspropertycolumnfill_;
  ::webf::css_longhand::ColumnGap csspropertycolumngap_;
  ::webf::css_longhand::ColumnRuleColor csspropertycolumnrulecolor_;
  ::webf::css_longhand::ColumnRuleStyle csspropertycolumnrulestyle_;
  ::webf::css_longhand::ColumnRuleWidth csspropertycolumnrulewidth_;
  ::webf::css_longhand::ColumnSpan csspropertycolumnspan_;
  ::webf::css_longhand::ColumnWidth csspropertycolumnwidth_;
  ::webf::css_longhand::Contain csspropertycontain_;
  ::webf::css_longhand::ContainIntrinsicHeight csspropertycontainintrinsicheight_;
  ::webf::css_longhand::ContainIntrinsicWidth csspropertycontainintrinsicwidth_;
  ::webf::css_longhand::ContainerName csspropertycontainername_;
  ::webf::css_longhand::ContainerType csspropertycontainertype_;
  ::webf::css_longhand::Content csspropertycontent_;
  ::webf::css_longhand::ContentVisibility csspropertycontentvisibility_;
  ::webf::css_longhand::CounterIncrement csspropertycounterincrement_;
  ::webf::css_longhand::CounterReset csspropertycounterreset_;
  ::webf::css_longhand::DescentOverride csspropertydescentoverride_;
  ::webf::css_longhand::Display csspropertydisplay_;
  ::webf::css_longhand::DominantBaseline csspropertydominantbaseline_;
  ::webf::css_longhand::EmptyCells csspropertyemptycells_;
  ::webf::css_longhand::Fallback csspropertyfallback_;
  ::webf::css_longhand::FieldSizing csspropertyfieldsizing_;
  ::webf::css_longhand::FillOpacity csspropertyfillopacity_;
  ::webf::css_longhand::FillRule csspropertyfillrule_;
  ::webf::css_longhand::Filter csspropertyfilter_;
  ::webf::css_longhand::FlexBasis csspropertyflexbasis_;
  ::webf::css_longhand::FlexDirection csspropertyflexdirection_;
  ::webf::css_longhand::FlexGrow csspropertyflexgrow_;
  ::webf::css_longhand::FlexShrink csspropertyflexshrink_;
  ::webf::css_longhand::FlexWrap csspropertyflexwrap_;
  ::webf::css_longhand::Float csspropertyfloat_;
  ::webf::css_longhand::FloodColor csspropertyfloodcolor_;
  ::webf::css_longhand::FloodOpacity csspropertyfloodopacity_;
  ::webf::css_longhand::FontDisplay csspropertyfontdisplay_;
  ::webf::css_longhand::GridAutoColumns csspropertygridautocolumns_;
  ::webf::css_longhand::GridAutoFlow csspropertygridautoflow_;
  ::webf::css_longhand::GridAutoRows csspropertygridautorows_;
  ::webf::css_longhand::GridColumnEnd csspropertygridcolumnend_;
  ::webf::css_longhand::GridColumnStart csspropertygridcolumnstart_;
  ::webf::css_longhand::GridRowEnd csspropertygridrowend_;
  ::webf::css_longhand::GridRowStart csspropertygridrowstart_;
  ::webf::css_longhand::GridTemplateAreas csspropertygridtemplateareas_;
  ::webf::css_longhand::GridTemplateColumns csspropertygridtemplatecolumns_;
  ::webf::css_longhand::GridTemplateRows csspropertygridtemplaterows_;
  ::webf::css_longhand::Height csspropertyheight_;
  ::webf::css_longhand::ImageOrientation csspropertyimageorientation_;
  ::webf::css_longhand::ImageRendering csspropertyimagerendering_;
  ::webf::css_longhand::Inherits csspropertyinherits_;
  ::webf::css_longhand::InitialLetter csspropertyinitialletter_;
  ::webf::css_longhand::InitialValue csspropertyinitialvalue_;
  ::webf::css_longhand::InlineSize csspropertyinlinesize_;
  ::webf::css_longhand::InsetBlockEnd csspropertyinsetblockend_;
  ::webf::css_longhand::InsetBlockStart csspropertyinsetblockstart_;
  ::webf::css_longhand::InsetInlineEnd csspropertyinsetinlineend_;
  ::webf::css_longhand::InsetInlineStart csspropertyinsetinlinestart_;
  ::webf::css_longhand::Isolation csspropertyisolation_;
  ::webf::css_longhand::JustifyContent csspropertyjustifycontent_;
  ::webf::css_longhand::JustifyItems csspropertyjustifyitems_;
  ::webf::css_longhand::JustifySelf csspropertyjustifyself_;
  ::webf::css_longhand::Left csspropertyleft_;
  ::webf::css_longhand::LetterSpacing csspropertyletterspacing_;
  ::webf::css_longhand::LightingColor csspropertylightingcolor_;
  ::webf::css_longhand::LineBreak csspropertylinebreak_;
  ::webf::css_longhand::LineClamp csspropertylineclamp_;
  ::webf::css_longhand::LineGapOverride csspropertylinegapoverride_;
  ::webf::css_longhand::LineHeight csspropertylineheight_;
  ::webf::css_longhand::ListStyleType csspropertyliststyletype_;
  ::webf::css_longhand::MarginBlockEnd csspropertymarginblockend_;
  ::webf::css_longhand::MarginBlockStart csspropertymarginblockstart_;
  ::webf::css_longhand::MarginBottom csspropertymarginbottom_;
  ::webf::css_longhand::MarginInlineEnd csspropertymargininlineend_;
  ::webf::css_longhand::MarginInlineStart csspropertymargininlinestart_;
  ::webf::css_longhand::MarginLeft csspropertymarginleft_;
  ::webf::css_longhand::MarginRight csspropertymarginright_;
  ::webf::css_longhand::MarginTop csspropertymargintop_;
  ::webf::css_longhand::MarkerEnd csspropertymarkerend_;
  ::webf::css_longhand::MarkerMid csspropertymarkermid_;
  ::webf::css_longhand::MarkerStart csspropertymarkerstart_;
  ::webf::css_longhand::MathShift csspropertymathshift_;
  ::webf::css_longhand::MathStyle csspropertymathstyle_;
  ::webf::css_longhand::MaxBlockSize csspropertymaxblocksize_;
  ::webf::css_longhand::MaxHeight csspropertymaxheight_;
  ::webf::css_longhand::MaxInlineSize csspropertymaxinlinesize_;
  ::webf::css_longhand::MaxWidth csspropertymaxwidth_;
  ::webf::css_longhand::MinBlockSize csspropertyminblocksize_;
  ::webf::css_longhand::MinHeight csspropertyminheight_;
  ::webf::css_longhand::MinInlineSize csspropertymininlinesize_;
  ::webf::css_longhand::MinWidth csspropertyminwidth_;
  ::webf::css_longhand::MixBlendMode csspropertymixblendmode_;
  ::webf::css_longhand::Navigation csspropertynavigation_;
  ::webf::css_longhand::Negative csspropertynegative_;
  ::webf::css_longhand::ObjectFit csspropertyobjectfit_;
  ::webf::css_longhand::ObjectPosition csspropertyobjectposition_;
  ::webf::css_longhand::ObjectViewBox csspropertyobjectviewbox_;
  ::webf::css_longhand::OffsetAnchor csspropertyoffsetanchor_;
  ::webf::css_longhand::OffsetDistance csspropertyoffsetdistance_;
  ::webf::css_longhand::OffsetPath csspropertyoffsetpath_;
  ::webf::css_longhand::OffsetPosition csspropertyoffsetposition_;
  ::webf::css_longhand::OffsetRotate csspropertyoffsetrotate_;
  ::webf::css_longhand::Opacity csspropertyopacity_;
  ::webf::css_longhand::Order csspropertyorder_;
  ::webf::css_longhand::OriginTrialTestProperty csspropertyorigintrialtestproperty_;
  ::webf::css_longhand::Orphans csspropertyorphans_;
  ::webf::css_longhand::OutlineColor csspropertyoutlinecolor_;
  ::webf::css_longhand::OutlineOffset csspropertyoutlineoffset_;
  ::webf::css_longhand::OutlineStyle csspropertyoutlinestyle_;
  ::webf::css_longhand::OutlineWidth csspropertyoutlinewidth_;
  ::webf::css_longhand::OverflowAnchor csspropertyoverflowanchor_;
  ::webf::css_longhand::OverflowBlock csspropertyoverflowblock_;
  ::webf::css_longhand::OverflowClipMargin csspropertyoverflowclipmargin_;
  ::webf::css_longhand::OverflowInline csspropertyoverflowinline_;
  ::webf::css_longhand::OverflowWrap csspropertyoverflowwrap_;
  ::webf::css_longhand::OverflowX csspropertyoverflowx_;
  ::webf::css_longhand::OverflowY csspropertyoverflowy_;
  ::webf::css_longhand::Overlay csspropertyoverlay_;
  ::webf::css_longhand::OverrideColors csspropertyoverridecolors_;
  ::webf::css_longhand::Pad csspropertypad_;
  ::webf::css_longhand::PaddingBlockEnd csspropertypaddingblockend_;
  ::webf::css_longhand::PaddingBlockStart csspropertypaddingblockstart_;
  ::webf::css_longhand::PaddingBottom csspropertypaddingbottom_;
  ::webf::css_longhand::PaddingInlineEnd csspropertypaddinginlineend_;
  ::webf::css_longhand::PaddingInlineStart csspropertypaddinginlinestart_;
  ::webf::css_longhand::PaddingLeft csspropertypaddingleft_;
  ::webf::css_longhand::PaddingRight csspropertypaddingright_;
  ::webf::css_longhand::PaddingTop csspropertypaddingtop_;
  ::webf::css_longhand::Page csspropertypage_;
  ::webf::css_longhand::PageOrientation csspropertypageorientation_;
  ::webf::css_longhand::Perspective csspropertyperspective_;
  ::webf::css_longhand::PerspectiveOrigin csspropertyperspectiveorigin_;
  ::webf::css_longhand::PointerEvents csspropertypointerevents_;
  ::webf::css_longhand::PopoverHideDelay csspropertypopoverhidedelay_;
  ::webf::css_longhand::PopoverShowDelay csspropertypopovershowdelay_;
  ::webf::css_longhand::Prefix csspropertyprefix_;
  ::webf::css_longhand::Quotes csspropertyquotes_;
  ::webf::css_longhand::Range csspropertyrange_;
  ::webf::css_longhand::Resize csspropertyresize_;
  ::webf::css_longhand::Right csspropertyright_;
  ::webf::css_longhand::Rotate csspropertyrotate_;
  ::webf::css_longhand::RowGap csspropertyrowgap_;
  ::webf::css_longhand::Scale csspropertyscale_;
  ::webf::css_longhand::Size csspropertysize_;
  ::webf::css_longhand::SizeAdjust csspropertysizeadjust_;
  ::webf::css_longhand::Speak csspropertyspeak_;
  ::webf::css_longhand::SpeakAs csspropertyspeakas_;
  ::webf::css_longhand::Src csspropertysrc_;
  ::webf::css_longhand::StopOpacity csspropertystopopacity_;
  ::webf::css_longhand::Suffix csspropertysuffix_;
  ::webf::css_longhand::Symbols csspropertysymbols_;
  ::webf::css_longhand::Syntax csspropertysyntax_;
  ::webf::css_longhand::System csspropertysystem_;
  ::webf::css_longhand::TabSize csspropertytabsize_;
  ::webf::css_longhand::TableLayout csspropertytablelayout_;
  ::webf::css_longhand::TextAlign csspropertytextalign_;
  ::webf::css_longhand::TextAlignLast csspropertytextalignlast_;
  ::webf::css_longhand::TextAnchor csspropertytextanchor_;
  ::webf::css_longhand::TextBoxEdge csspropertytextboxedge_;
  ::webf::css_longhand::TextBoxTrim csspropertytextboxtrim_;
  ::webf::css_longhand::TextCombineUpright csspropertytextcombineupright_;
  ::webf::css_longhand::TextDecorationColor csspropertytextdecorationcolor_;
  ::webf::css_longhand::TextDecorationLine csspropertytextdecorationline_;
  ::webf::css_longhand::TextDecorationSkipInk csspropertytextdecorationskipink_;
  ::webf::css_longhand::TextDecorationStyle csspropertytextdecorationstyle_;
  ::webf::css_longhand::TextDecorationThickness csspropertytextdecorationthickness_;
  ::webf::css_longhand::TextEmphasisColor csspropertytextemphasiscolor_;
  ::webf::css_longhand::TextEmphasisPosition csspropertytextemphasisposition_;
  ::webf::css_longhand::TextEmphasisStyle csspropertytextemphasisstyle_;
  ::webf::css_longhand::TextIndent csspropertytextindent_;
  ::webf::css_longhand::TextOverflow csspropertytextoverflow_;
  ::webf::css_longhand::TextShadow csspropertytextshadow_;
  ::webf::css_longhand::TextTransform csspropertytexttransform_;
  ::webf::css_longhand::TextUnderlineOffset csspropertytextunderlineoffset_;
  ::webf::css_longhand::TextUnderlinePosition csspropertytextunderlineposition_;
  ::webf::css_longhand::TextWrap csspropertytextwrap_;
  ::webf::css_longhand::TimelineScope csspropertytimelinescope_;
  ::webf::css_longhand::Top csspropertytop_;
  ::webf::css_longhand::TouchAction csspropertytouchaction_;
  ::webf::css_longhand::Transform csspropertytransform_;
  ::webf::css_longhand::TransformBox csspropertytransformbox_;
  ::webf::css_longhand::TransformOrigin csspropertytransformorigin_;
  ::webf::css_longhand::TransformStyle csspropertytransformstyle_;
  ::webf::css_longhand::TransitionBehavior csspropertytransitionbehavior_;
  ::webf::css_longhand::TransitionDelay csspropertytransitiondelay_;
  ::webf::css_longhand::TransitionDuration csspropertytransitionduration_;
  ::webf::css_longhand::TransitionProperty csspropertytransitionproperty_;
  ::webf::css_longhand::TransitionTimingFunction csspropertytransitiontimingfunction_;
  ::webf::css_longhand::Types csspropertytypes_;
  ::webf::css_longhand::UnicodeRange csspropertyunicoderange_;
  ::webf::css_longhand::UserSelect csspropertyuserselect_;
  ::webf::css_longhand::VerticalAlign csspropertyverticalalign_;
  ::webf::css_longhand::Visibility csspropertyvisibility_;
  ::webf::css_longhand::WebkitLineBreak csspropertywebkitlinebreak_;
  ::webf::css_longhand::WebkitLineClamp csspropertywebkitlineclamp_;
  ::webf::css_longhand::WhiteSpaceCollapse csspropertywhitespacecollapse_;
  ::webf::css_longhand::Widows csspropertywidows_;
  ::webf::css_longhand::Width csspropertywidth_;
  ::webf::css_longhand::WillChange csspropertywillchange_;
  ::webf::css_longhand::WordBreak csspropertywordbreak_;
  ::webf::css_longhand::WordSpacing csspropertywordspacing_;
  ::webf::css_longhand::ZIndex csspropertyzindex_;
  ::webf::css_shorthand::Animation csspropertyanimation_;
  ::webf::css_shorthand::Background csspropertybackground_;
  ::webf::css_shorthand::BackgroundPosition csspropertybackgroundposition_;
  ::webf::css_shorthand::Border csspropertyborder_;
  ::webf::css_shorthand::BorderBlock csspropertyborderblock_;
  ::webf::css_shorthand::BorderBlockColor csspropertyborderblockcolor_;
  ::webf::css_shorthand::BorderBlockEnd csspropertyborderblockend_;
  ::webf::css_shorthand::BorderBlockStart csspropertyborderblockstart_;
  ::webf::css_shorthand::BorderBlockStyle csspropertyborderblockstyle_;
  ::webf::css_shorthand::BorderBlockWidth csspropertyborderblockwidth_;
  ::webf::css_shorthand::BorderBottom csspropertyborderbottom_;
  ::webf::css_shorthand::BorderColor csspropertybordercolor_;
  ::webf::css_shorthand::BorderImage csspropertyborderimage_;
  ::webf::css_shorthand::BorderInline csspropertyborderinline_;
  ::webf::css_shorthand::BorderInlineColor csspropertyborderinlinecolor_;
  ::webf::css_shorthand::BorderInlineEnd csspropertyborderinlineend_;
  ::webf::css_shorthand::BorderInlineStart csspropertyborderinlinestart_;
  ::webf::css_shorthand::BorderInlineStyle csspropertyborderinlinestyle_;
  ::webf::css_shorthand::BorderInlineWidth csspropertyborderinlinewidth_;
  ::webf::css_shorthand::BorderLeft csspropertyborderleft_;
  ::webf::css_shorthand::BorderRadius csspropertyborderradius_;
  ::webf::css_shorthand::BorderRight csspropertyborderright_;
  ::webf::css_shorthand::BorderSpacing csspropertyborderspacing_;
  ::webf::css_shorthand::BorderStyle csspropertyborderstyle_;
  ::webf::css_shorthand::BorderTop csspropertybordertop_;
  ::webf::css_shorthand::BorderWidth csspropertyborderwidth_;
  ::webf::css_shorthand::ColumnRule csspropertycolumnrule_;
  ::webf::css_shorthand::Columns csspropertycolumns_;
  ::webf::css_shorthand::Container csspropertycontainer_;
  ::webf::css_shorthand::Flex csspropertyflex_;
  ::webf::css_shorthand::FlexFlow csspropertyflexflow_;
  ::webf::css_shorthand::Font csspropertyfont_;
  ::webf::css_shorthand::FontSynthesis csspropertyfontsynthesis_;
  ::webf::css_shorthand::FontVariant csspropertyfontvariant_;
  ::webf::css_shorthand::Gap csspropertygap_;
  ::webf::css_shorthand::Grid csspropertygrid_;
  ::webf::css_shorthand::GridArea csspropertygridarea_;
  ::webf::css_shorthand::GridColumn csspropertygridcolumn_;
  ::webf::css_shorthand::GridRow csspropertygridrow_;
  ::webf::css_shorthand::GridTemplate csspropertygridtemplate_;
  ::webf::css_shorthand::Inset csspropertyinset_;
  ::webf::css_shorthand::InsetBlock csspropertyinsetblock_;
  ::webf::css_shorthand::InsetInline csspropertyinsetinline_;
  ::webf::css_shorthand::Margin csspropertymargin_;
  ::webf::css_shorthand::MarginBlock csspropertymarginblock_;
  ::webf::css_shorthand::MarginInline csspropertymargininline_;
  ::webf::css_shorthand::Marker csspropertymarker_;
  ::webf::css_shorthand::Offset csspropertyoffset_;
  ::webf::css_shorthand::Outline csspropertyoutline_;
  ::webf::css_shorthand::Overflow csspropertyoverflow_;
  ::webf::css_shorthand::Padding csspropertypadding_;
  ::webf::css_shorthand::PaddingBlock csspropertypaddingblock_;
  ::webf::css_shorthand::PaddingInline csspropertypaddinginline_;
  ::webf::css_shorthand::PageBreakAfter csspropertypagebreakafter_;
  ::webf::css_shorthand::PageBreakBefore csspropertypagebreakbefore_;
  ::webf::css_shorthand::PageBreakInside csspropertypagebreakinside_;
  ::webf::css_shorthand::PlaceContent csspropertyplacecontent_;
  ::webf::css_shorthand::PlaceItems csspropertyplaceitems_;
  ::webf::css_shorthand::PlaceSelf csspropertyplaceself_;
  ::webf::css_shorthand::TextDecoration csspropertytextdecoration_;
  ::webf::css_shorthand::TextEmphasis csspropertytextemphasis_;
  ::webf::css_shorthand::Transition csspropertytransition_;
  ::webf::css_shorthand::WebkitColumnBreakAfter csspropertywebkitcolumnbreakafter_;
  ::webf::css_shorthand::WebkitColumnBreakBefore csspropertywebkitcolumnbreakbefore_;
  ::webf::css_shorthand::WebkitColumnBreakInside csspropertywebkitcolumnbreakinside_;
  ::webf::css_shorthand::WhiteSpace csspropertywhitespace_;
  ::webf::css_longhand::WebkitBorderAfter csspropertyaliaswebkitborderafter_;
  ::webf::css_longhand::WebkitBorderBefore csspropertyaliaswebkitborderbefore_;
  ::webf::css_longhand::WebkitBorderEnd csspropertyaliaswebkitborderend_;
  ::webf::css_longhand::WebkitBorderStart csspropertyaliaswebkitborderstart_;
  ::webf::css_longhand::WebkitAlignContent csspropertyaliaswebkitaligncontent_;
  ::webf::css_longhand::WebkitAlignItems csspropertyaliaswebkitalignitems_;
  ::webf::css_longhand::WebkitAlignSelf csspropertyaliaswebkitalignself_;
  ::webf::css_longhand::WebkitBackfaceVisibility csspropertyaliaswebkitbackfacevisibility_;
  ::webf::css_longhand::WebkitBackgroundClip csspropertyaliaswebkitbackgroundclip_;
  ::webf::css_longhand::WebkitBackgroundOrigin csspropertyaliaswebkitbackgroundorigin_;
  ::webf::css_longhand::WebkitBackgroundSize csspropertyaliaswebkitbackgroundsize_;
  ::webf::css_longhand::WebkitBorderBottomLeftRadius csspropertyaliaswebkitborderbottomleftradius_;
  ::webf::css_longhand::WebkitBorderBottomRightRadius csspropertyaliaswebkitborderbottomrightradius_;
  ::webf::css_longhand::WebkitBorderRadius csspropertyaliaswebkitborderradius_;
  ::webf::css_longhand::WebkitBorderTopLeftRadius csspropertyaliaswebkitbordertopleftradius_;
  ::webf::css_longhand::WebkitBorderTopRightRadius csspropertyaliaswebkitbordertoprightradius_;
  ::webf::css_longhand::WebkitBoxShadow csspropertyaliaswebkitboxshadow_;
  ::webf::css_longhand::WebkitBoxSizing csspropertyaliaswebkitboxsizing_;
  ::webf::css_longhand::WebkitClipPath csspropertyaliaswebkitclippath_;
  ::webf::css_longhand::WebkitColumnCount csspropertyaliaswebkitcolumncount_;
  ::webf::css_longhand::WebkitColumnGap csspropertyaliaswebkitcolumngap_;
  ::webf::css_longhand::WebkitColumnRule csspropertyaliaswebkitcolumnrule_;
  ::webf::css_longhand::WebkitColumnRuleColor csspropertyaliaswebkitcolumnrulecolor_;
  ::webf::css_longhand::WebkitColumnRuleStyle csspropertyaliaswebkitcolumnrulestyle_;
  ::webf::css_longhand::WebkitColumnRuleWidth csspropertyaliaswebkitcolumnrulewidth_;
  ::webf::css_longhand::WebkitColumnSpan csspropertyaliaswebkitcolumnspan_;
  ::webf::css_longhand::WebkitColumnWidth csspropertyaliaswebkitcolumnwidth_;
  ::webf::css_longhand::WebkitColumns csspropertyaliaswebkitcolumns_;
  ::webf::css_longhand::WebkitFilter csspropertyaliaswebkitfilter_;
  ::webf::css_longhand::WebkitFlex csspropertyaliaswebkitflex_;
  ::webf::css_longhand::WebkitFlexBasis csspropertyaliaswebkitflexbasis_;
  ::webf::css_longhand::WebkitFlexDirection csspropertyaliaswebkitflexdirection_;
  ::webf::css_longhand::WebkitFlexFlow csspropertyaliaswebkitflexflow_;
  ::webf::css_longhand::WebkitFlexGrow csspropertyaliaswebkitflexgrow_;
  ::webf::css_longhand::WebkitFlexShrink csspropertyaliaswebkitflexshrink_;
  ::webf::css_longhand::WebkitFlexWrap csspropertyaliaswebkitflexwrap_;
  ::webf::css_longhand::WebkitFontFeatureSettings csspropertyaliaswebkitfontfeaturesettings_;
  ::webf::css_longhand::WebkitJustifyContent csspropertyaliaswebkitjustifycontent_;
  ::webf::css_longhand::WebkitOpacity csspropertyaliaswebkitopacity_;
  ::webf::css_longhand::WebkitOrder csspropertyaliaswebkitorder_;
  ::webf::css_longhand::WebkitPerspective csspropertyaliaswebkitperspective_;
  ::webf::css_longhand::WebkitPerspectiveOrigin csspropertyaliaswebkitperspectiveorigin_;
  ::webf::css_longhand::WebkitTextEmphasis csspropertyaliaswebkittextemphasis_;
  ::webf::css_longhand::WebkitTextEmphasisColor csspropertyaliaswebkittextemphasiscolor_;
  ::webf::css_longhand::WebkitTextEmphasisPosition csspropertyaliaswebkittextemphasisposition_;
  ::webf::css_longhand::WebkitTextEmphasisStyle csspropertyaliaswebkittextemphasisstyle_;
  ::webf::css_longhand::WebkitTextSizeAdjust csspropertyaliaswebkittextsizeadjust_;
  ::webf::css_longhand::WebkitTransformOrigin csspropertyaliaswebkittransformorigin_;
  ::webf::css_longhand::WebkitTransformStyle csspropertyaliaswebkittransformstyle_;
  ::webf::css_longhand::WebkitTransition csspropertyaliaswebkittransition_;
  ::webf::css_longhand::WebkitTransitionDelay csspropertyaliaswebkittransitiondelay_;
  ::webf::css_longhand::WebkitTransitionDuration csspropertyaliaswebkittransitionduration_;
  ::webf::css_longhand::WebkitTransitionProperty csspropertyaliaswebkittransitionproperty_;
  ::webf::css_longhand::WebkitTransitionTimingFunction csspropertyaliaswebkittransitiontimingfunction_;
  ::webf::css_longhand::WebkitUserSelect csspropertyaliaswebkituserselect_;
  ::webf::css_longhand::WordWrap csspropertyaliaswordwrap_;
  ::webf::css_longhand::GridColumnGap csspropertyaliasgridcolumngap_;
  ::webf::css_longhand::GridRowGap csspropertyaliasgridrowgap_;
  ::webf::css_longhand::GridGap csspropertyaliasgridgap_;
};
static_assert(sizeof(CSSPropertyUnion) == kCSSPropertyUnionBytes);
const CSSPropertyUnion kCssProperties[] = {
  {},  // kInvalid.
  Variable(),
  ::webf::css_longhand::ColorScheme(),
  ::webf::css_longhand::ForcedColorAdjust(),
  ::webf::css_longhand::Position(),
  ::webf::css_longhand::TextSizeAdjust(),
  ::webf::css_longhand::Color(),
  ::webf::css_longhand::Direction(),
  ::webf::css_longhand::FontFamily(),
  ::webf::css_longhand::FontFeatureSettings(),
  ::webf::css_longhand::FontKerning(),
  ::webf::css_longhand::FontOpticalSizing(),
  ::webf::css_longhand::FontPalette(),
  ::webf::css_longhand::FontSize(),
  ::webf::css_longhand::FontSizeAdjust(),
  ::webf::css_longhand::FontStretch(),
  ::webf::css_longhand::FontStyle(),
  ::webf::css_longhand::FontSynthesisSmallCaps(),
  ::webf::css_longhand::FontSynthesisStyle(),
  ::webf::css_longhand::FontSynthesisWeight(),
  ::webf::css_longhand::FontVariantAlternates(),
  ::webf::css_longhand::FontVariantCaps(),
  ::webf::css_longhand::FontVariantEastAsian(),
  ::webf::css_longhand::FontVariantEmoji(),
  ::webf::css_longhand::FontVariantLigatures(),
  ::webf::css_longhand::FontVariantNumeric(),
  ::webf::css_longhand::FontVariantPosition(),
  ::webf::css_longhand::FontVariationSettings(),
  ::webf::css_longhand::FontWeight(),
  ::webf::css_longhand::TextOrientation(),
  ::webf::css_longhand::TextRendering(),
  ::webf::css_longhand::WebkitFontSmoothing(),
  ::webf::css_longhand::WebkitTextOrientation(),
  ::webf::css_longhand::WebkitWritingMode(),
  ::webf::css_longhand::WritingMode(),
  ::webf::css_longhand::Zoom(),
  ::webf::css_longhand::AccentColor(),
  ::webf::css_longhand::AdditiveSymbols(),
  ::webf::css_longhand::AlignContent(),
  ::webf::css_longhand::AlignItems(),
  ::webf::css_longhand::AlignSelf(),
  ::webf::css_longhand::AlignmentBaseline(),
  ::webf::css_longhand::All(),
  ::webf::css_longhand::AnchorName(),
  ::webf::css_longhand::AnchorScope(),
  ::webf::css_longhand::AnimationDelay(),
  ::webf::css_longhand::AnimationDirection(),
  ::webf::css_longhand::AnimationDuration(),
  ::webf::css_longhand::AnimationFillMode(),
  ::webf::css_longhand::AnimationIterationCount(),
  ::webf::css_longhand::AnimationName(),
  ::webf::css_longhand::AnimationPlayState(),
  ::webf::css_longhand::AnimationTimingFunction(),
  ::webf::css_longhand::AscentOverride(),
  ::webf::css_longhand::AspectRatio(),
  ::webf::css_longhand::BackdropFilter(),
  ::webf::css_longhand::BackfaceVisibility(),
  ::webf::css_longhand::BackgroundAttachment(),
  ::webf::css_longhand::BackgroundBlendMode(),
  ::webf::css_longhand::BackgroundClip(),
  ::webf::css_longhand::BackgroundColor(),
  ::webf::css_longhand::BackgroundImage(),
  ::webf::css_longhand::BackgroundOrigin(),
  ::webf::css_longhand::BackgroundPositionX(),
  ::webf::css_longhand::BackgroundPositionY(),
  ::webf::css_longhand::BackgroundRepeat(),
  ::webf::css_longhand::BackgroundSize(),
  ::webf::css_longhand::BasePalette(),
  ::webf::css_longhand::BlockSize(),
  ::webf::css_longhand::BorderBlockEndColor(),
  ::webf::css_longhand::BorderBlockEndStyle(),
  ::webf::css_longhand::BorderBlockEndWidth(),
  ::webf::css_longhand::BorderBlockStartColor(),
  ::webf::css_longhand::BorderBlockStartStyle(),
  ::webf::css_longhand::BorderBlockStartWidth(),
  ::webf::css_longhand::BorderBottomColor(),
  ::webf::css_longhand::BorderBottomLeftRadius(),
  ::webf::css_longhand::BorderBottomRightRadius(),
  ::webf::css_longhand::BorderBottomStyle(),
  ::webf::css_longhand::BorderBottomWidth(),
  ::webf::css_longhand::BorderCollapse(),
  ::webf::css_longhand::BorderEndEndRadius(),
  ::webf::css_longhand::BorderEndStartRadius(),
  ::webf::css_longhand::BorderImageOutset(),
  ::webf::css_longhand::BorderImageRepeat(),
  ::webf::css_longhand::BorderImageSlice(),
  ::webf::css_longhand::BorderImageSource(),
  ::webf::css_longhand::BorderImageWidth(),
  ::webf::css_longhand::BorderInlineEndColor(),
  ::webf::css_longhand::BorderInlineEndStyle(),
  ::webf::css_longhand::BorderInlineEndWidth(),
  ::webf::css_longhand::BorderInlineStartColor(),
  ::webf::css_longhand::BorderInlineStartStyle(),
  ::webf::css_longhand::BorderInlineStartWidth(),
  ::webf::css_longhand::BorderLeftColor(),
  ::webf::css_longhand::BorderLeftStyle(),
  ::webf::css_longhand::BorderLeftWidth(),
  ::webf::css_longhand::BorderRightColor(),
  ::webf::css_longhand::BorderRightStyle(),
  ::webf::css_longhand::BorderRightWidth(),
  ::webf::css_longhand::BorderStartEndRadius(),
  ::webf::css_longhand::BorderStartStartRadius(),
  ::webf::css_longhand::BorderTopColor(),
  ::webf::css_longhand::BorderTopLeftRadius(),
  ::webf::css_longhand::BorderTopRightRadius(),
  ::webf::css_longhand::BorderTopStyle(),
  ::webf::css_longhand::BorderTopWidth(),
  ::webf::css_longhand::Bottom(),
  ::webf::css_longhand::BoxDecorationBreak(),
  ::webf::css_longhand::BoxShadow(),
  ::webf::css_longhand::BoxSizing(),
  ::webf::css_longhand::BreakAfter(),
  ::webf::css_longhand::BreakBefore(),
  ::webf::css_longhand::BreakInside(),
  ::webf::css_longhand::BufferedRendering(),
  ::webf::css_longhand::CaptionSide(),
  ::webf::css_longhand::CaretColor(),
  ::webf::css_longhand::Clear(),
  ::webf::css_longhand::Clip(),
  ::webf::css_longhand::ClipPath(),
  ::webf::css_longhand::ClipRule(),
  ::webf::css_longhand::ColorInterpolation(),
  ::webf::css_longhand::ColorInterpolationFilters(),
  ::webf::css_longhand::ColorRendering(),
  ::webf::css_longhand::ColumnCount(),
  ::webf::css_longhand::ColumnFill(),
  ::webf::css_longhand::ColumnGap(),
  ::webf::css_longhand::ColumnRuleColor(),
  ::webf::css_longhand::ColumnRuleStyle(),
  ::webf::css_longhand::ColumnRuleWidth(),
  ::webf::css_longhand::ColumnSpan(),
  ::webf::css_longhand::ColumnWidth(),
  ::webf::css_longhand::Contain(),
  ::webf::css_longhand::ContainIntrinsicHeight(),
  ::webf::css_longhand::ContainIntrinsicWidth(),
  ::webf::css_longhand::ContainerName(),
  ::webf::css_longhand::ContainerType(),
  ::webf::css_longhand::Content(),
  ::webf::css_longhand::ContentVisibility(),
  ::webf::css_longhand::CounterIncrement(),
  ::webf::css_longhand::CounterReset(),
  ::webf::css_longhand::DescentOverride(),
  ::webf::css_longhand::Display(),
  ::webf::css_longhand::DominantBaseline(),
  ::webf::css_longhand::EmptyCells(),
  ::webf::css_longhand::Fallback(),
  ::webf::css_longhand::FieldSizing(),
  ::webf::css_longhand::FillOpacity(),
  ::webf::css_longhand::FillRule(),
  ::webf::css_longhand::Filter(),
  ::webf::css_longhand::FlexBasis(),
  ::webf::css_longhand::FlexDirection(),
  ::webf::css_longhand::FlexGrow(),
  ::webf::css_longhand::FlexShrink(),
  ::webf::css_longhand::FlexWrap(),
  ::webf::css_longhand::Float(),
  ::webf::css_longhand::FloodColor(),
  ::webf::css_longhand::FloodOpacity(),
  ::webf::css_longhand::FontDisplay(),
  ::webf::css_longhand::GridAutoColumns(),
  ::webf::css_longhand::GridAutoFlow(),
  ::webf::css_longhand::GridAutoRows(),
  ::webf::css_longhand::GridColumnEnd(),
  ::webf::css_longhand::GridColumnStart(),
  ::webf::css_longhand::GridRowEnd(),
  ::webf::css_longhand::GridRowStart(),
  ::webf::css_longhand::GridTemplateAreas(),
  ::webf::css_longhand::GridTemplateColumns(),
  ::webf::css_longhand::GridTemplateRows(),
  ::webf::css_longhand::Height(),
  ::webf::css_longhand::ImageOrientation(),
  ::webf::css_longhand::ImageRendering(),
  ::webf::css_longhand::Inherits(),
  ::webf::css_longhand::InitialLetter(),
  ::webf::css_longhand::InitialValue(),
  ::webf::css_longhand::InlineSize(),
  ::webf::css_longhand::InsetBlockEnd(),
  ::webf::css_longhand::InsetBlockStart(),
  ::webf::css_longhand::InsetInlineEnd(),
  ::webf::css_longhand::InsetInlineStart(),
  ::webf::css_longhand::Isolation(),
  ::webf::css_longhand::JustifyContent(),
  ::webf::css_longhand::JustifyItems(),
  ::webf::css_longhand::JustifySelf(),
  ::webf::css_longhand::Left(),
  ::webf::css_longhand::LetterSpacing(),
  ::webf::css_longhand::LightingColor(),
  ::webf::css_longhand::LineBreak(),
  ::webf::css_longhand::LineClamp(),
  ::webf::css_longhand::LineGapOverride(),
  ::webf::css_longhand::LineHeight(),
  ::webf::css_longhand::ListStyleType(),
  ::webf::css_longhand::MarginBlockEnd(),
  ::webf::css_longhand::MarginBlockStart(),
  ::webf::css_longhand::MarginBottom(),
  ::webf::css_longhand::MarginInlineEnd(),
  ::webf::css_longhand::MarginInlineStart(),
  ::webf::css_longhand::MarginLeft(),
  ::webf::css_longhand::MarginRight(),
  ::webf::css_longhand::MarginTop(),
  ::webf::css_longhand::MarkerEnd(),
  ::webf::css_longhand::MarkerMid(),
  ::webf::css_longhand::MarkerStart(),
  ::webf::css_longhand::MathShift(),
  ::webf::css_longhand::MathStyle(),
  ::webf::css_longhand::MaxBlockSize(),
  ::webf::css_longhand::MaxHeight(),
  ::webf::css_longhand::MaxInlineSize(),
  ::webf::css_longhand::MaxWidth(),
  ::webf::css_longhand::MinBlockSize(),
  ::webf::css_longhand::MinHeight(),
  ::webf::css_longhand::MinInlineSize(),
  ::webf::css_longhand::MinWidth(),
  ::webf::css_longhand::MixBlendMode(),
  ::webf::css_longhand::Navigation(),
  ::webf::css_longhand::Negative(),
  ::webf::css_longhand::ObjectFit(),
  ::webf::css_longhand::ObjectPosition(),
  ::webf::css_longhand::ObjectViewBox(),
  ::webf::css_longhand::OffsetAnchor(),
  ::webf::css_longhand::OffsetDistance(),
  ::webf::css_longhand::OffsetPath(),
  ::webf::css_longhand::OffsetPosition(),
  ::webf::css_longhand::OffsetRotate(),
  ::webf::css_longhand::Opacity(),
  ::webf::css_longhand::Order(),
  ::webf::css_longhand::OriginTrialTestProperty(),
  ::webf::css_longhand::Orphans(),
  ::webf::css_longhand::OutlineColor(),
  ::webf::css_longhand::OutlineOffset(),
  ::webf::css_longhand::OutlineStyle(),
  ::webf::css_longhand::OutlineWidth(),
  ::webf::css_longhand::OverflowAnchor(),
  ::webf::css_longhand::OverflowBlock(),
  ::webf::css_longhand::OverflowClipMargin(),
  ::webf::css_longhand::OverflowInline(),
  ::webf::css_longhand::OverflowWrap(),
  ::webf::css_longhand::OverflowX(),
  ::webf::css_longhand::OverflowY(),
  ::webf::css_longhand::Overlay(),
  ::webf::css_longhand::OverrideColors(),
  ::webf::css_longhand::Pad(),
  ::webf::css_longhand::PaddingBlockEnd(),
  ::webf::css_longhand::PaddingBlockStart(),
  ::webf::css_longhand::PaddingBottom(),
  ::webf::css_longhand::PaddingInlineEnd(),
  ::webf::css_longhand::PaddingInlineStart(),
  ::webf::css_longhand::PaddingLeft(),
  ::webf::css_longhand::PaddingRight(),
  ::webf::css_longhand::PaddingTop(),
  ::webf::css_longhand::Page(),
  ::webf::css_longhand::PageOrientation(),
  ::webf::css_longhand::Perspective(),
  ::webf::css_longhand::PerspectiveOrigin(),
  ::webf::css_longhand::PointerEvents(),
  ::webf::css_longhand::PopoverHideDelay(),
  ::webf::css_longhand::PopoverShowDelay(),
  ::webf::css_longhand::Prefix(),
  ::webf::css_longhand::Quotes(),
  ::webf::css_longhand::Range(),
  ::webf::css_longhand::Resize(),
  ::webf::css_longhand::Right(),
  ::webf::css_longhand::Rotate(),
  ::webf::css_longhand::RowGap(),
  ::webf::css_longhand::Scale(),
  ::webf::css_longhand::Size(),
  ::webf::css_longhand::SizeAdjust(),
  ::webf::css_longhand::Speak(),
  ::webf::css_longhand::SpeakAs(),
  ::webf::css_longhand::Src(),
  ::webf::css_longhand::StopOpacity(),
  ::webf::css_longhand::Suffix(),
  ::webf::css_longhand::Symbols(),
  ::webf::css_longhand::Syntax(),
  ::webf::css_longhand::System(),
  ::webf::css_longhand::TabSize(),
  ::webf::css_longhand::TableLayout(),
  ::webf::css_longhand::TextAlign(),
  ::webf::css_longhand::TextAlignLast(),
  ::webf::css_longhand::TextAnchor(),
  ::webf::css_longhand::TextBoxEdge(),
  ::webf::css_longhand::TextBoxTrim(),
  ::webf::css_longhand::TextCombineUpright(),
  ::webf::css_longhand::TextDecorationColor(),
  ::webf::css_longhand::TextDecorationLine(),
  ::webf::css_longhand::TextDecorationSkipInk(),
  ::webf::css_longhand::TextDecorationStyle(),
  ::webf::css_longhand::TextDecorationThickness(),
  ::webf::css_longhand::TextEmphasisColor(),
  ::webf::css_longhand::TextEmphasisPosition(),
  ::webf::css_longhand::TextEmphasisStyle(),
  ::webf::css_longhand::TextIndent(),
  ::webf::css_longhand::TextOverflow(),
  ::webf::css_longhand::TextShadow(),
  ::webf::css_longhand::TextTransform(),
  ::webf::css_longhand::TextUnderlineOffset(),
  ::webf::css_longhand::TextUnderlinePosition(),
  ::webf::css_longhand::TextWrap(),
  ::webf::css_longhand::TimelineScope(),
  ::webf::css_longhand::Top(),
  ::webf::css_longhand::TouchAction(),
  ::webf::css_longhand::Transform(),
  ::webf::css_longhand::TransformBox(),
  ::webf::css_longhand::TransformOrigin(),
  ::webf::css_longhand::TransformStyle(),
  ::webf::css_longhand::TransitionBehavior(),
  ::webf::css_longhand::TransitionDelay(),
  ::webf::css_longhand::TransitionDuration(),
  ::webf::css_longhand::TransitionProperty(),
  ::webf::css_longhand::TransitionTimingFunction(),
  ::webf::css_longhand::Types(),
  ::webf::css_longhand::UnicodeRange(),
  ::webf::css_longhand::UserSelect(),
  ::webf::css_longhand::VerticalAlign(),
  ::webf::css_longhand::Visibility(),
  ::webf::css_longhand::WebkitLineBreak(),
  ::webf::css_longhand::WebkitLineClamp(),
  ::webf::css_longhand::WhiteSpaceCollapse(),
  ::webf::css_longhand::Widows(),
  ::webf::css_longhand::Width(),
  ::webf::css_longhand::WillChange(),
  ::webf::css_longhand::WordBreak(),
  ::webf::css_longhand::WordSpacing(),
  ::webf::css_longhand::ZIndex(),
  ::webf::css_shorthand::Animation(),
  ::webf::css_shorthand::Background(),
  ::webf::css_shorthand::BackgroundPosition(),
  ::webf::css_shorthand::Border(),
  ::webf::css_shorthand::BorderBlock(),
  ::webf::css_shorthand::BorderBlockColor(),
  ::webf::css_shorthand::BorderBlockEnd(),
  ::webf::css_shorthand::BorderBlockStart(),
  ::webf::css_shorthand::BorderBlockStyle(),
  ::webf::css_shorthand::BorderBlockWidth(),
  ::webf::css_shorthand::BorderBottom(),
  ::webf::css_shorthand::BorderColor(),
  ::webf::css_shorthand::BorderImage(),
  ::webf::css_shorthand::BorderInline(),
  ::webf::css_shorthand::BorderInlineColor(),
  ::webf::css_shorthand::BorderInlineEnd(),
  ::webf::css_shorthand::BorderInlineStart(),
  ::webf::css_shorthand::BorderInlineStyle(),
  ::webf::css_shorthand::BorderInlineWidth(),
  ::webf::css_shorthand::BorderLeft(),
  ::webf::css_shorthand::BorderRadius(),
  ::webf::css_shorthand::BorderRight(),
  ::webf::css_shorthand::BorderSpacing(),
  ::webf::css_shorthand::BorderStyle(),
  ::webf::css_shorthand::BorderTop(),
  ::webf::css_shorthand::BorderWidth(),
  ::webf::css_shorthand::ColumnRule(),
  ::webf::css_shorthand::Columns(),
  ::webf::css_shorthand::Container(),
  ::webf::css_shorthand::Flex(),
  ::webf::css_shorthand::FlexFlow(),
  ::webf::css_shorthand::Font(),
  ::webf::css_shorthand::FontSynthesis(),
  ::webf::css_shorthand::FontVariant(),
  ::webf::css_shorthand::Gap(),
  ::webf::css_shorthand::Grid(),
  ::webf::css_shorthand::GridArea(),
  ::webf::css_shorthand::GridColumn(),
  ::webf::css_shorthand::GridRow(),
  ::webf::css_shorthand::GridTemplate(),
  ::webf::css_shorthand::Inset(),
  ::webf::css_shorthand::InsetBlock(),
  ::webf::css_shorthand::InsetInline(),
  ::webf::css_shorthand::Margin(),
  ::webf::css_shorthand::MarginBlock(),
  ::webf::css_shorthand::MarginInline(),
  ::webf::css_shorthand::Marker(),
  ::webf::css_shorthand::Offset(),
  ::webf::css_shorthand::Outline(),
  ::webf::css_shorthand::Overflow(),
  ::webf::css_shorthand::Padding(),
  ::webf::css_shorthand::PaddingBlock(),
  ::webf::css_shorthand::PaddingInline(),
  ::webf::css_shorthand::PageBreakAfter(),
  ::webf::css_shorthand::PageBreakBefore(),
  ::webf::css_shorthand::PageBreakInside(),
  ::webf::css_shorthand::PlaceContent(),
  ::webf::css_shorthand::PlaceItems(),
  ::webf::css_shorthand::PlaceSelf(),
  ::webf::css_shorthand::TextDecoration(),
  ::webf::css_shorthand::TextEmphasis(),
  ::webf::css_shorthand::Transition(),
  ::webf::css_shorthand::WebkitColumnBreakAfter(),
  ::webf::css_shorthand::WebkitColumnBreakBefore(),
  ::webf::css_shorthand::WebkitColumnBreakInside(),
  ::webf::css_shorthand::WhiteSpace(),
  ::webf::css_longhand::WebkitBorderAfter(),
  ::webf::css_longhand::WebkitBorderBefore(),
  ::webf::css_longhand::WebkitBorderEnd(),
  ::webf::css_longhand::WebkitBorderStart(),
  ::webf::css_longhand::WebkitAlignContent(),
  ::webf::css_longhand::WebkitAlignItems(),
  ::webf::css_longhand::WebkitAlignSelf(),
  ::webf::css_longhand::WebkitBackfaceVisibility(),
  ::webf::css_longhand::WebkitBackgroundClip(),
  ::webf::css_longhand::WebkitBackgroundOrigin(),
  ::webf::css_longhand::WebkitBackgroundSize(),
  ::webf::css_longhand::WebkitBorderBottomLeftRadius(),
  ::webf::css_longhand::WebkitBorderBottomRightRadius(),
  ::webf::css_longhand::WebkitBorderRadius(),
  ::webf::css_longhand::WebkitBorderTopLeftRadius(),
  ::webf::css_longhand::WebkitBorderTopRightRadius(),
  ::webf::css_longhand::WebkitBoxShadow(),
  ::webf::css_longhand::WebkitBoxSizing(),
  ::webf::css_longhand::WebkitClipPath(),
  ::webf::css_longhand::WebkitColumnCount(),
  ::webf::css_longhand::WebkitColumnGap(),
  ::webf::css_longhand::WebkitColumnRule(),
  ::webf::css_longhand::WebkitColumnRuleColor(),
  ::webf::css_longhand::WebkitColumnRuleStyle(),
  ::webf::css_longhand::WebkitColumnRuleWidth(),
  ::webf::css_longhand::WebkitColumnSpan(),
  ::webf::css_longhand::WebkitColumnWidth(),
  ::webf::css_longhand::WebkitColumns(),
  ::webf::css_longhand::WebkitFilter(),
  ::webf::css_longhand::WebkitFlex(),
  ::webf::css_longhand::WebkitFlexBasis(),
  ::webf::css_longhand::WebkitFlexDirection(),
  ::webf::css_longhand::WebkitFlexFlow(),
  ::webf::css_longhand::WebkitFlexGrow(),
  ::webf::css_longhand::WebkitFlexShrink(),
  ::webf::css_longhand::WebkitFlexWrap(),
  ::webf::css_longhand::WebkitFontFeatureSettings(),
  ::webf::css_longhand::WebkitJustifyContent(),
  ::webf::css_longhand::WebkitOpacity(),
  ::webf::css_longhand::WebkitOrder(),
  ::webf::css_longhand::WebkitPerspective(),
  ::webf::css_longhand::WebkitPerspectiveOrigin(),
  ::webf::css_longhand::WebkitTextEmphasis(),
  ::webf::css_longhand::WebkitTextEmphasisColor(),
  ::webf::css_longhand::WebkitTextEmphasisPosition(),
  ::webf::css_longhand::WebkitTextEmphasisStyle(),
  ::webf::css_longhand::WebkitTextSizeAdjust(),
  ::webf::css_longhand::WebkitTransformOrigin(),
  ::webf::css_longhand::WebkitTransformStyle(),
  ::webf::css_longhand::WebkitTransition(),
  ::webf::css_longhand::WebkitTransitionDelay(),
  ::webf::css_longhand::WebkitTransitionDuration(),
  ::webf::css_longhand::WebkitTransitionProperty(),
  ::webf::css_longhand::WebkitTransitionTimingFunction(),
  ::webf::css_longhand::WebkitUserSelect(),
  ::webf::css_longhand::WordWrap(),
  ::webf::css_longhand::GridColumnGap(),
  ::webf::css_longhand::GridRowGap(),
  ::webf::css_longhand::GridGap(),
};
// Mapping from a property's ID to that of its visited counterpart,
// or kInvalid if it has none.
const uint8_t kPropertyVisitedIDs[] = {
  static_cast<uint8_t>(CSSPropertyID::kInvalid),
  static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kVariable.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kColorScheme.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kForcedColorAdjust.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kPosition.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kTextSizeAdjust.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kColor.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kDirection.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kFontFamily.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kFontFeatureSettings.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kFontKerning.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kFontOpticalSizing.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kFontPalette.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kFontSize.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kFontSizeAdjust.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kFontStretch.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kFontStyle.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kFontSynthesisSmallCaps.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kFontSynthesisStyle.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kFontSynthesisWeight.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kFontVariantAlternates.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kFontVariantCaps.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kFontVariantEastAsian.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kFontVariantEmoji.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kFontVariantLigatures.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kFontVariantNumeric.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kFontVariantPosition.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kFontVariationSettings.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kFontWeight.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kTextOrientation.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kTextRendering.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kWebkitFontSmoothing.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kWebkitTextOrientation.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kWebkitWritingMode.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kWritingMode.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kZoom.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kAccentColor.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kAdditiveSymbols.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kAlignContent.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kAlignItems.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kAlignSelf.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kAlignmentBaseline.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kAll.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kAnchorName.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kAnchorScope.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kAnimationDelay.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kAnimationDirection.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kAnimationDuration.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kAnimationFillMode.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kAnimationIterationCount.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kAnimationName.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kAnimationPlayState.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kAnimationTimingFunction.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kAscentOverride.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kAspectRatio.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kBackdropFilter.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kBackfaceVisibility.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kBackgroundAttachment.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kBackgroundBlendMode.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kBackgroundClip.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kBackgroundColor.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kBackgroundImage.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kBackgroundOrigin.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kBackgroundPositionX.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kBackgroundPositionY.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kBackgroundRepeat.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kBackgroundSize.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kBasePalette.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kBlockSize.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kBorderBlockEndColor.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kBorderBlockEndStyle.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kBorderBlockEndWidth.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kBorderBlockStartColor.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kBorderBlockStartStyle.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kBorderBlockStartWidth.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kBorderBottomColor.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kBorderBottomLeftRadius.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kBorderBottomRightRadius.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kBorderBottomStyle.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kBorderBottomWidth.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kBorderCollapse.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kBorderEndEndRadius.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kBorderEndStartRadius.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kBorderImageOutset.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kBorderImageRepeat.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kBorderImageSlice.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kBorderImageSource.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kBorderImageWidth.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kBorderInlineEndColor.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kBorderInlineEndStyle.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kBorderInlineEndWidth.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kBorderInlineStartColor.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kBorderInlineStartStyle.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kBorderInlineStartWidth.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kBorderLeftColor.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kBorderLeftStyle.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kBorderLeftWidth.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kBorderRightColor.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kBorderRightStyle.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kBorderRightWidth.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kBorderStartEndRadius.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kBorderStartStartRadius.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kBorderTopColor.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kBorderTopLeftRadius.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kBorderTopRightRadius.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kBorderTopStyle.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kBorderTopWidth.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kBottom.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kBoxDecorationBreak.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kBoxShadow.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kBoxSizing.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kBreakAfter.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kBreakBefore.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kBreakInside.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kBufferedRendering.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kCaptionSide.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kCaretColor.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kClear.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kClip.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kClipPath.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kClipRule.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kColorInterpolation.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kColorInterpolationFilters.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kColorRendering.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kColumnCount.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kColumnFill.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kColumnGap.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kColumnRuleColor.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kColumnRuleStyle.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kColumnRuleWidth.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kColumnSpan.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kColumnWidth.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kContain.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kContainIntrinsicHeight.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kContainIntrinsicWidth.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kContainerName.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kContainerType.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kContent.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kContentVisibility.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kCounterIncrement.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kCounterReset.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kDescentOverride.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kDisplay.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kDominantBaseline.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kEmptyCells.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kFallback.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kFieldSizing.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kFillOpacity.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kFillRule.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kFilter.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kFlexBasis.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kFlexDirection.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kFlexGrow.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kFlexShrink.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kFlexWrap.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kFloat.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kFloodColor.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kFloodOpacity.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kFontDisplay.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kGridAutoColumns.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kGridAutoFlow.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kGridAutoRows.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kGridColumnEnd.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kGridColumnStart.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kGridRowEnd.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kGridRowStart.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kGridTemplateAreas.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kGridTemplateColumns.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kGridTemplateRows.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kHeight.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kImageOrientation.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kImageRendering.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kInherits.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kInitialLetter.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kInitialValue.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kInlineSize.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kInsetBlockEnd.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kInsetBlockStart.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kInsetInlineEnd.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kInsetInlineStart.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kIsolation.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kJustifyContent.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kJustifyItems.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kJustifySelf.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kLeft.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kLetterSpacing.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kLightingColor.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kLineBreak.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kLineClamp.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kLineGapOverride.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kLineHeight.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kListStyleType.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kMarginBlockEnd.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kMarginBlockStart.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kMarginBottom.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kMarginInlineEnd.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kMarginInlineStart.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kMarginLeft.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kMarginRight.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kMarginTop.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kMarkerEnd.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kMarkerMid.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kMarkerStart.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kMathShift.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kMathStyle.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kMaxBlockSize.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kMaxHeight.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kMaxInlineSize.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kMaxWidth.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kMinBlockSize.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kMinHeight.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kMinInlineSize.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kMinWidth.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kMixBlendMode.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kNavigation.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kNegative.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kObjectFit.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kObjectPosition.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kObjectViewBox.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kOffsetAnchor.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kOffsetDistance.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kOffsetPath.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kOffsetPosition.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kOffsetRotate.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kOpacity.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kOrder.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kOriginTrialTestProperty.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kOrphans.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kOutlineColor.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kOutlineOffset.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kOutlineStyle.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kOutlineWidth.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kOverflowAnchor.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kOverflowBlock.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kOverflowClipMargin.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kOverflowInline.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kOverflowWrap.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kOverflowX.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kOverflowY.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kOverlay.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kOverrideColors.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kPad.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kPaddingBlockEnd.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kPaddingBlockStart.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kPaddingBottom.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kPaddingInlineEnd.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kPaddingInlineStart.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kPaddingLeft.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kPaddingRight.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kPaddingTop.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kPage.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kPageOrientation.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kPerspective.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kPerspectiveOrigin.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kPointerEvents.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kPopoverHideDelay.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kPopoverShowDelay.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kPrefix.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kQuotes.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kRange.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kResize.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kRight.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kRotate.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kRowGap.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kScale.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kSize.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kSizeAdjust.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kSpeak.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kSpeakAs.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kSrc.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kStopOpacity.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kSuffix.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kSymbols.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kSyntax.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kSystem.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kTabSize.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kTableLayout.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kTextAlign.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kTextAlignLast.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kTextAnchor.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kTextBoxEdge.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kTextBoxTrim.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kTextCombineUpright.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kTextDecorationColor.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kTextDecorationLine.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kTextDecorationSkipInk.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kTextDecorationStyle.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kTextDecorationThickness.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kTextEmphasisColor.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kTextEmphasisPosition.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kTextEmphasisStyle.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kTextIndent.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kTextOverflow.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kTextShadow.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kTextTransform.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kTextUnderlineOffset.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kTextUnderlinePosition.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kTextWrap.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kTimelineScope.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kTop.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kTouchAction.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kTransform.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kTransformBox.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kTransformOrigin.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kTransformStyle.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kTransitionBehavior.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kTransitionDelay.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kTransitionDuration.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kTransitionProperty.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kTransitionTimingFunction.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kTypes.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kUnicodeRange.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kUserSelect.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kVerticalAlign.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kVisibility.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kWebkitLineBreak.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kWebkitLineClamp.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kWhiteSpaceCollapse.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kWidows.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kWidth.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kWillChange.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kWordBreak.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kWordSpacing.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kZIndex.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kAnimation.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kBackground.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kBackgroundPosition.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kBorder.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kBorderBlock.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kBorderBlockColor.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kBorderBlockEnd.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kBorderBlockStart.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kBorderBlockStyle.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kBorderBlockWidth.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kBorderBottom.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kBorderColor.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kBorderImage.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kBorderInline.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kBorderInlineColor.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kBorderInlineEnd.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kBorderInlineStart.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kBorderInlineStyle.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kBorderInlineWidth.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kBorderLeft.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kBorderRadius.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kBorderRight.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kBorderSpacing.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kBorderStyle.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kBorderTop.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kBorderWidth.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kColumnRule.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kColumns.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kContainer.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kFlex.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kFlexFlow.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kFont.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kFontSynthesis.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kFontVariant.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kGap.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kGrid.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kGridArea.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kGridColumn.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kGridRow.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kGridTemplate.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kInset.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kInsetBlock.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kInsetInline.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kMargin.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kMarginBlock.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kMarginInline.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kMarker.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kOffset.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kOutline.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kOverflow.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kPadding.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kPaddingBlock.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kPaddingInline.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kPageBreakAfter.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kPageBreakBefore.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kPageBreakInside.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kPlaceContent.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kPlaceItems.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kPlaceSelf.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kTextDecoration.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kTextEmphasis.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kTransition.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kWebkitColumnBreakAfter.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kWebkitColumnBreakBefore.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kWebkitColumnBreakInside.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kWhiteSpace.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kAliasWebkitBorderAfter.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kAliasWebkitBorderBefore.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kAliasWebkitBorderEnd.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kAliasWebkitBorderStart.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kAliasWebkitAlignContent.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kAliasWebkitAlignItems.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kAliasWebkitAlignSelf.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kAliasWebkitBackfaceVisibility.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kAliasWebkitBackgroundClip.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kAliasWebkitBackgroundOrigin.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kAliasWebkitBackgroundSize.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kAliasWebkitBorderBottomLeftRadius.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kAliasWebkitBorderBottomRightRadius.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kAliasWebkitBorderRadius.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kAliasWebkitBorderTopLeftRadius.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kAliasWebkitBorderTopRightRadius.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kAliasWebkitBoxShadow.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kAliasWebkitBoxSizing.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kAliasWebkitClipPath.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kAliasWebkitColumnCount.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kAliasWebkitColumnGap.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kAliasWebkitColumnRule.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kAliasWebkitColumnRuleColor.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kAliasWebkitColumnRuleStyle.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kAliasWebkitColumnRuleWidth.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kAliasWebkitColumnSpan.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kAliasWebkitColumnWidth.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kAliasWebkitColumns.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kAliasWebkitFilter.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kAliasWebkitFlex.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kAliasWebkitFlexBasis.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kAliasWebkitFlexDirection.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kAliasWebkitFlexFlow.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kAliasWebkitFlexGrow.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kAliasWebkitFlexShrink.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kAliasWebkitFlexWrap.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kAliasWebkitFontFeatureSettings.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kAliasWebkitJustifyContent.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kAliasWebkitOpacity.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kAliasWebkitOrder.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kAliasWebkitPerspective.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kAliasWebkitPerspectiveOrigin.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kAliasWebkitTextEmphasis.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kAliasWebkitTextEmphasisColor.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kAliasWebkitTextEmphasisPosition.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kAliasWebkitTextEmphasisStyle.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kAliasWebkitTextSizeAdjust.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kAliasWebkitTransformOrigin.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kAliasWebkitTransformStyle.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kAliasWebkitTransition.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kAliasWebkitTransitionDelay.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kAliasWebkitTransitionDuration.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kAliasWebkitTransitionProperty.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kAliasWebkitTransitionTimingFunction.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kAliasWebkitUserSelect.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kAliasWordWrap.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kAliasGridColumnGap.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kAliasGridRowGap.
    static_cast<uint8_t>(CSSPropertyID::kInvalid),  // kAliasGridGap.
};
// Verify that all properties (used in the array) fit into a uint8_t.
// If this stops holding, we'll either need to switch types of
// kPropertyVisitedIDs, or reorganize the ordering of the enum
// so that the kInternalVisited* ones are earlier.
static_assert(static_cast<size_t>(CSSPropertyID::kInvalid) < 256);
// Similar, for unvisited IDs. Note that this array is much less
// hot than kPropertyVisitedIDs, so it's definitely fine that it's uint16_t.
const uint16_t kPropertyUnvisitedIDs[] = {
  static_cast<uint16_t>(CSSPropertyID::kInvalid),
  static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kVariable.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kColorScheme.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kForcedColorAdjust.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kPosition.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kTextSizeAdjust.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kColor.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kDirection.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kFontFamily.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kFontFeatureSettings.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kFontKerning.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kFontOpticalSizing.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kFontPalette.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kFontSize.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kFontSizeAdjust.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kFontStretch.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kFontStyle.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kFontSynthesisSmallCaps.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kFontSynthesisStyle.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kFontSynthesisWeight.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kFontVariantAlternates.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kFontVariantCaps.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kFontVariantEastAsian.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kFontVariantEmoji.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kFontVariantLigatures.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kFontVariantNumeric.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kFontVariantPosition.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kFontVariationSettings.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kFontWeight.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kTextOrientation.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kTextRendering.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kWebkitFontSmoothing.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kWebkitTextOrientation.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kWebkitWritingMode.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kWritingMode.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kZoom.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kAccentColor.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kAdditiveSymbols.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kAlignContent.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kAlignItems.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kAlignSelf.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kAlignmentBaseline.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kAll.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kAnchorName.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kAnchorScope.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kAnimationDelay.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kAnimationDirection.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kAnimationDuration.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kAnimationFillMode.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kAnimationIterationCount.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kAnimationName.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kAnimationPlayState.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kAnimationTimingFunction.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kAscentOverride.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kAspectRatio.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kBackdropFilter.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kBackfaceVisibility.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kBackgroundAttachment.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kBackgroundBlendMode.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kBackgroundClip.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kBackgroundColor.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kBackgroundImage.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kBackgroundOrigin.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kBackgroundPositionX.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kBackgroundPositionY.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kBackgroundRepeat.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kBackgroundSize.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kBasePalette.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kBlockSize.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kBorderBlockEndColor.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kBorderBlockEndStyle.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kBorderBlockEndWidth.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kBorderBlockStartColor.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kBorderBlockStartStyle.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kBorderBlockStartWidth.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kBorderBottomColor.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kBorderBottomLeftRadius.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kBorderBottomRightRadius.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kBorderBottomStyle.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kBorderBottomWidth.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kBorderCollapse.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kBorderEndEndRadius.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kBorderEndStartRadius.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kBorderImageOutset.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kBorderImageRepeat.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kBorderImageSlice.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kBorderImageSource.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kBorderImageWidth.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kBorderInlineEndColor.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kBorderInlineEndStyle.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kBorderInlineEndWidth.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kBorderInlineStartColor.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kBorderInlineStartStyle.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kBorderInlineStartWidth.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kBorderLeftColor.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kBorderLeftStyle.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kBorderLeftWidth.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kBorderRightColor.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kBorderRightStyle.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kBorderRightWidth.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kBorderStartEndRadius.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kBorderStartStartRadius.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kBorderTopColor.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kBorderTopLeftRadius.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kBorderTopRightRadius.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kBorderTopStyle.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kBorderTopWidth.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kBottom.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kBoxDecorationBreak.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kBoxShadow.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kBoxSizing.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kBreakAfter.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kBreakBefore.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kBreakInside.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kBufferedRendering.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kCaptionSide.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kCaretColor.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kClear.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kClip.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kClipPath.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kClipRule.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kColorInterpolation.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kColorInterpolationFilters.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kColorRendering.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kColumnCount.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kColumnFill.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kColumnGap.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kColumnRuleColor.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kColumnRuleStyle.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kColumnRuleWidth.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kColumnSpan.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kColumnWidth.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kContain.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kContainIntrinsicHeight.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kContainIntrinsicWidth.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kContainerName.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kContainerType.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kContent.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kContentVisibility.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kCounterIncrement.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kCounterReset.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kDescentOverride.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kDisplay.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kDominantBaseline.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kEmptyCells.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kFallback.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kFieldSizing.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kFillOpacity.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kFillRule.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kFilter.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kFlexBasis.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kFlexDirection.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kFlexGrow.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kFlexShrink.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kFlexWrap.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kFloat.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kFloodColor.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kFloodOpacity.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kFontDisplay.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kGridAutoColumns.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kGridAutoFlow.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kGridAutoRows.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kGridColumnEnd.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kGridColumnStart.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kGridRowEnd.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kGridRowStart.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kGridTemplateAreas.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kGridTemplateColumns.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kGridTemplateRows.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kHeight.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kImageOrientation.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kImageRendering.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kInherits.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kInitialLetter.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kInitialValue.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kInlineSize.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kInsetBlockEnd.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kInsetBlockStart.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kInsetInlineEnd.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kInsetInlineStart.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kIsolation.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kJustifyContent.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kJustifyItems.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kJustifySelf.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kLeft.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kLetterSpacing.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kLightingColor.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kLineBreak.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kLineClamp.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kLineGapOverride.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kLineHeight.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kListStyleType.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kMarginBlockEnd.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kMarginBlockStart.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kMarginBottom.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kMarginInlineEnd.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kMarginInlineStart.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kMarginLeft.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kMarginRight.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kMarginTop.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kMarkerEnd.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kMarkerMid.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kMarkerStart.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kMathShift.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kMathStyle.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kMaxBlockSize.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kMaxHeight.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kMaxInlineSize.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kMaxWidth.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kMinBlockSize.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kMinHeight.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kMinInlineSize.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kMinWidth.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kMixBlendMode.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kNavigation.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kNegative.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kObjectFit.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kObjectPosition.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kObjectViewBox.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kOffsetAnchor.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kOffsetDistance.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kOffsetPath.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kOffsetPosition.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kOffsetRotate.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kOpacity.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kOrder.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kOriginTrialTestProperty.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kOrphans.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kOutlineColor.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kOutlineOffset.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kOutlineStyle.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kOutlineWidth.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kOverflowAnchor.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kOverflowBlock.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kOverflowClipMargin.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kOverflowInline.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kOverflowWrap.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kOverflowX.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kOverflowY.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kOverlay.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kOverrideColors.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kPad.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kPaddingBlockEnd.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kPaddingBlockStart.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kPaddingBottom.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kPaddingInlineEnd.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kPaddingInlineStart.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kPaddingLeft.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kPaddingRight.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kPaddingTop.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kPage.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kPageOrientation.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kPerspective.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kPerspectiveOrigin.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kPointerEvents.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kPopoverHideDelay.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kPopoverShowDelay.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kPrefix.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kQuotes.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kRange.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kResize.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kRight.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kRotate.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kRowGap.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kScale.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kSize.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kSizeAdjust.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kSpeak.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kSpeakAs.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kSrc.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kStopOpacity.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kSuffix.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kSymbols.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kSyntax.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kSystem.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kTabSize.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kTableLayout.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kTextAlign.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kTextAlignLast.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kTextAnchor.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kTextBoxEdge.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kTextBoxTrim.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kTextCombineUpright.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kTextDecorationColor.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kTextDecorationLine.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kTextDecorationSkipInk.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kTextDecorationStyle.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kTextDecorationThickness.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kTextEmphasisColor.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kTextEmphasisPosition.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kTextEmphasisStyle.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kTextIndent.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kTextOverflow.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kTextShadow.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kTextTransform.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kTextUnderlineOffset.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kTextUnderlinePosition.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kTextWrap.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kTimelineScope.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kTop.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kTouchAction.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kTransform.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kTransformBox.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kTransformOrigin.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kTransformStyle.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kTransitionBehavior.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kTransitionDelay.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kTransitionDuration.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kTransitionProperty.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kTransitionTimingFunction.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kTypes.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kUnicodeRange.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kUserSelect.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kVerticalAlign.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kVisibility.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kWebkitLineBreak.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kWebkitLineClamp.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kWhiteSpaceCollapse.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kWidows.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kWidth.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kWillChange.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kWordBreak.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kWordSpacing.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kZIndex.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kAnimation.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kBackground.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kBackgroundPosition.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kBorder.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kBorderBlock.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kBorderBlockColor.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kBorderBlockEnd.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kBorderBlockStart.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kBorderBlockStyle.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kBorderBlockWidth.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kBorderBottom.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kBorderColor.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kBorderImage.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kBorderInline.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kBorderInlineColor.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kBorderInlineEnd.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kBorderInlineStart.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kBorderInlineStyle.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kBorderInlineWidth.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kBorderLeft.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kBorderRadius.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kBorderRight.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kBorderSpacing.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kBorderStyle.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kBorderTop.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kBorderWidth.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kColumnRule.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kColumns.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kContainer.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kFlex.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kFlexFlow.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kFont.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kFontSynthesis.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kFontVariant.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kGap.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kGrid.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kGridArea.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kGridColumn.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kGridRow.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kGridTemplate.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kInset.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kInsetBlock.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kInsetInline.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kMargin.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kMarginBlock.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kMarginInline.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kMarker.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kOffset.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kOutline.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kOverflow.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kPadding.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kPaddingBlock.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kPaddingInline.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kPageBreakAfter.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kPageBreakBefore.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kPageBreakInside.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kPlaceContent.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kPlaceItems.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kPlaceSelf.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kTextDecoration.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kTextEmphasis.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kTransition.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kWebkitColumnBreakAfter.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kWebkitColumnBreakBefore.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kWebkitColumnBreakInside.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kWhiteSpace.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kAliasWebkitBorderAfter.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kAliasWebkitBorderBefore.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kAliasWebkitBorderEnd.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kAliasWebkitBorderStart.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kAliasWebkitAlignContent.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kAliasWebkitAlignItems.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kAliasWebkitAlignSelf.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kAliasWebkitBackfaceVisibility.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kAliasWebkitBackgroundClip.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kAliasWebkitBackgroundOrigin.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kAliasWebkitBackgroundSize.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kAliasWebkitBorderBottomLeftRadius.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kAliasWebkitBorderBottomRightRadius.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kAliasWebkitBorderRadius.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kAliasWebkitBorderTopLeftRadius.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kAliasWebkitBorderTopRightRadius.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kAliasWebkitBoxShadow.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kAliasWebkitBoxSizing.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kAliasWebkitClipPath.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kAliasWebkitColumnCount.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kAliasWebkitColumnGap.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kAliasWebkitColumnRule.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kAliasWebkitColumnRuleColor.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kAliasWebkitColumnRuleStyle.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kAliasWebkitColumnRuleWidth.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kAliasWebkitColumnSpan.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kAliasWebkitColumnWidth.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kAliasWebkitColumns.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kAliasWebkitFilter.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kAliasWebkitFlex.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kAliasWebkitFlexBasis.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kAliasWebkitFlexDirection.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kAliasWebkitFlexFlow.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kAliasWebkitFlexGrow.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kAliasWebkitFlexShrink.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kAliasWebkitFlexWrap.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kAliasWebkitFontFeatureSettings.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kAliasWebkitJustifyContent.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kAliasWebkitOpacity.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kAliasWebkitOrder.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kAliasWebkitPerspective.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kAliasWebkitPerspectiveOrigin.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kAliasWebkitTextEmphasis.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kAliasWebkitTextEmphasisColor.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kAliasWebkitTextEmphasisPosition.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kAliasWebkitTextEmphasisStyle.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kAliasWebkitTextSizeAdjust.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kAliasWebkitTransformOrigin.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kAliasWebkitTransformStyle.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kAliasWebkitTransition.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kAliasWebkitTransitionDelay.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kAliasWebkitTransitionDuration.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kAliasWebkitTransitionProperty.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kAliasWebkitTransitionTimingFunction.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kAliasWebkitUserSelect.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kAliasWordWrap.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kAliasGridColumnGap.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kAliasGridRowGap.
      static_cast<uint16_t>(CSSPropertyID::kInvalid),  // kAliasGridGap.
};
// Same check as for kPropertyVisitedIDs.
static_assert(static_cast<size_t>(CSSPropertyID::kInvalid) < 65536);
}  // namespace blink