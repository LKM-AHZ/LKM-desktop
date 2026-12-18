// Copyright 2019 The Chromium Authors
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
#include "longhands.h"
#include "core/css/properties/longhand.h"
#include "core/css/css_custom_ident_value.h"
#include "core/css/css_identifier_value.h"
#include "core/css/css_primitive_value.h"
// #include "core/css/css_primitive_value_mappings.h"
#include "core/css/css_value_list.h"
#include "core/css/css_value_pair.h"
#include "core/css/resolver/style_resolver_state.h"
#include "core/css/resolver/css_to_style_map.h"
#include "core/platform/std_lib_extras.h"
#include "computed_style_initial_values.h"
#include "core/css/resolver/style_builder_converter.h"
namespace webf {
namespace css_longhand {
  // color-scheme
const char* ColorScheme::GetPropertyName() const {
  return "color-scheme";
}
const AtomicString& ColorScheme::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("color-scheme"_s));
  return name;
}
const char* ColorScheme::GetJSPropertyName() const {
  return "colorScheme";
}
  // forced-color-adjust
const char* ForcedColorAdjust::GetPropertyName() const {
  return "forced-color-adjust";
}
const AtomicString& ForcedColorAdjust::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("forced-color-adjust"_s));
  return name;
}
const char* ForcedColorAdjust::GetJSPropertyName() const {
  return "forcedColorAdjust";
}
    void ForcedColorAdjust::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetForcedColorAdjust(ComputedStyleInitialValues::InitialForcedColorAdjust());
}
void ForcedColorAdjust::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetForcedColorAdjust(state.ParentStyle()->ForcedColorAdjust());
}
void ForcedColorAdjust::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetForcedColorAdjust(To<CSSIdentifierValue>(value).ConvertTo<webf::EForcedColorAdjust>());
}
  // position
const char* Position::GetPropertyName() const {
  return "position";
}
const AtomicString& Position::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("position"_s));
  return name;
}
const char* Position::GetJSPropertyName() const {
  return "position";
}
    void Position::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetPosition(ComputedStyleInitialValues::InitialPosition());
}
void Position::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetPosition(state.ParentStyle()->Position());
}
void Position::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetPosition(To<CSSIdentifierValue>(value).ConvertTo<webf::EPosition>());
}
  // text-size-adjust
const char* TextSizeAdjust::GetPropertyName() const {
  return "text-size-adjust";
}
const AtomicString& TextSizeAdjust::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("text-size-adjust"_s));
  return name;
}
const char* TextSizeAdjust::GetJSPropertyName() const {
  return "textSizeAdjust";
}
  // color
const char* Color::GetPropertyName() const {
  return "color";
}
const AtomicString& Color::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("color"_s));
  return name;
}
const char* Color::GetJSPropertyName() const {
  return "color";
}
  // direction
const char* Direction::GetPropertyName() const {
  return "direction";
}
const AtomicString& Direction::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("direction"_s));
  return name;
}
const char* Direction::GetJSPropertyName() const {
  return "direction";
}
    void Direction::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetDirection(ComputedStyleInitialValues::InitialDirection());
}
void Direction::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetDirection(state.ParentStyle()->Direction());
}
  // font-family
const char* FontFamily::GetPropertyName() const {
  return "font-family";
}
const AtomicString& FontFamily::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("font-family"_s));
  return name;
}
const char* FontFamily::GetJSPropertyName() const {
  return "fontFamily";
}
void FontFamily::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.GetFontBuilder().SetFamilyDescription(StyleBuilderConverter::ConvertFontFamily(state, value));
}
  // font-feature-settings
const char* FontFeatureSettings::GetPropertyName() const {
  return "font-feature-settings";
}
const AtomicString& FontFeatureSettings::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("font-feature-settings"_s));
  return name;
}
const char* FontFeatureSettings::GetJSPropertyName() const {
  return "fontFeatureSettings";
}
    void FontFeatureSettings::ApplyInitial(StyleResolverState& state) const {
  state.GetFontBuilder().SetFeatureSettings(FontBuilder::InitialFeatureSettings());
}
void FontFeatureSettings::ApplyInherit(StyleResolverState& state) const {
  state.GetFontBuilder().SetFeatureSettings(state.ParentFontDescription().FeatureSettings());
}
void FontFeatureSettings::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.GetFontBuilder().SetFeatureSettings(StyleBuilderConverter::ConvertFontFeatureSettings(state, value));
}
  // font-kerning
const char* FontKerning::GetPropertyName() const {
  return "font-kerning";
}
const AtomicString& FontKerning::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("font-kerning"_s));
  return name;
}
const char* FontKerning::GetJSPropertyName() const {
  return "fontKerning";
}
    void FontKerning::ApplyInitial(StyleResolverState& state) const {
  state.GetFontBuilder().SetKerning(FontBuilder::InitialKerning());
}
void FontKerning::ApplyInherit(StyleResolverState& state) const {
  state.GetFontBuilder().SetKerning(state.ParentFontDescription().GetKerning());
}
void FontKerning::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.GetFontBuilder().SetKerning(StyleBuilderConverter::ConvertFontKerning(state, value));
}
  // font-optical-sizing
const char* FontOpticalSizing::GetPropertyName() const {
  return "font-optical-sizing";
}
const AtomicString& FontOpticalSizing::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("font-optical-sizing"_s));
  return name;
}
const char* FontOpticalSizing::GetJSPropertyName() const {
  return "fontOpticalSizing";
}
    void FontOpticalSizing::ApplyInitial(StyleResolverState& state) const {
  state.GetFontBuilder().SetFontOpticalSizing(FontBuilder::InitialFontOpticalSizing());
}
void FontOpticalSizing::ApplyInherit(StyleResolverState& state) const {
  state.GetFontBuilder().SetFontOpticalSizing(state.ParentFontDescription().FontOpticalSizing());
}
void FontOpticalSizing::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.GetFontBuilder().SetFontOpticalSizing(StyleBuilderConverter::ConvertFontOpticalSizing(state, value));
}
  // font-palette
const char* FontPalette::GetPropertyName() const {
  return "font-palette";
}
const AtomicString& FontPalette::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("font-palette"_s));
  return name;
}
const char* FontPalette::GetJSPropertyName() const {
  return "fontPalette";
}
    void FontPalette::ApplyInitial(StyleResolverState& state) const {
  state.GetFontBuilder().SetFontPalette(FontBuilder::InitialFontPalette());
}
void FontPalette::ApplyInherit(StyleResolverState& state) const {
  state.GetFontBuilder().SetFontPalette(state.ParentFontDescription().GetFontPalette());
}
void FontPalette::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.GetFontBuilder().SetFontPalette(StyleBuilderConverter::ConvertFontPalette(state, value));
}
  // font-size
const char* FontSize::GetPropertyName() const {
  return "font-size";
}
const AtomicString& FontSize::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("font-size"_s));
  return name;
}
const char* FontSize::GetJSPropertyName() const {
  return "fontSize";
}
    void FontSize::ApplyInitial(StyleResolverState& state) const {
  state.GetFontBuilder().SetSize(FontBuilder::InitialSize());
}
void FontSize::ApplyInherit(StyleResolverState& state) const {
  state.GetFontBuilder().SetSize(state.ParentFontDescription().GetSize());
}
void FontSize::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.GetFontBuilder().SetSize(StyleBuilderConverter::ConvertFontSize(state, value));
}
  // font-size-adjust
const char* FontSizeAdjust::GetPropertyName() const {
  return "font-size-adjust";
}
const AtomicString& FontSizeAdjust::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("font-size-adjust"_s));
  return name;
}
const char* FontSizeAdjust::GetJSPropertyName() const {
  return "fontSizeAdjust";
}
    void FontSizeAdjust::ApplyInitial(StyleResolverState& state) const {
  state.GetFontBuilder().SetSizeAdjust(FontBuilder::InitialSizeAdjust());
}
void FontSizeAdjust::ApplyInherit(StyleResolverState& state) const {
  state.GetFontBuilder().SetSizeAdjust(state.ParentFontDescription().SizeAdjust());
}
void FontSizeAdjust::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.GetFontBuilder().SetSizeAdjust(StyleBuilderConverter::ConvertFontSizeAdjust(state, value));
}
  // font-stretch
const char* FontStretch::GetPropertyName() const {
  return "font-stretch";
}
const AtomicString& FontStretch::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("font-stretch"_s));
  return name;
}
const char* FontStretch::GetJSPropertyName() const {
  return "fontStretch";
}
    void FontStretch::ApplyInitial(StyleResolverState& state) const {
  state.GetFontBuilder().SetStretch(FontBuilder::InitialStretch());
}
void FontStretch::ApplyInherit(StyleResolverState& state) const {
  state.GetFontBuilder().SetStretch(state.ParentFontDescription().Stretch());
}
void FontStretch::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.GetFontBuilder().SetStretch(StyleBuilderConverter::ConvertFontStretch(state, value));
}
  // font-style
const char* FontStyle::GetPropertyName() const {
  return "font-style";
}
const AtomicString& FontStyle::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("font-style"_s));
  return name;
}
const char* FontStyle::GetJSPropertyName() const {
  return "fontStyle";
}
    void FontStyle::ApplyInitial(StyleResolverState& state) const {
  state.GetFontBuilder().SetStyle(FontBuilder::InitialStyle());
}
void FontStyle::ApplyInherit(StyleResolverState& state) const {
  state.GetFontBuilder().SetStyle(state.ParentFontDescription().Style());
}
void FontStyle::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.GetFontBuilder().SetStyle(StyleBuilderConverter::ConvertFontStyle(state, value));
}
  // font-synthesis-small-caps
const char* FontSynthesisSmallCaps::GetPropertyName() const {
  return "font-synthesis-small-caps";
}
const AtomicString& FontSynthesisSmallCaps::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("font-synthesis-small-caps"_s));
  return name;
}
const char* FontSynthesisSmallCaps::GetJSPropertyName() const {
  return "fontSynthesisSmallCaps";
}
    void FontSynthesisSmallCaps::ApplyInitial(StyleResolverState& state) const {
  state.GetFontBuilder().SetFontSynthesisSmallCaps(FontBuilder::InitialFontSynthesisSmallCaps());
}
void FontSynthesisSmallCaps::ApplyInherit(StyleResolverState& state) const {
  state.GetFontBuilder().SetFontSynthesisSmallCaps(state.ParentFontDescription().GetFontSynthesisSmallCaps());
}
void FontSynthesisSmallCaps::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.GetFontBuilder().SetFontSynthesisSmallCaps(To<CSSIdentifierValue>(value).ConvertTo<webf::FontDescription::FontSynthesisSmallCaps>());
}
  // font-synthesis-style
const char* FontSynthesisStyle::GetPropertyName() const {
  return "font-synthesis-style";
}
const AtomicString& FontSynthesisStyle::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("font-synthesis-style"_s));
  return name;
}
const char* FontSynthesisStyle::GetJSPropertyName() const {
  return "fontSynthesisStyle";
}
    void FontSynthesisStyle::ApplyInitial(StyleResolverState& state) const {
  state.GetFontBuilder().SetFontSynthesisStyle(FontBuilder::InitialFontSynthesisStyle());
}
void FontSynthesisStyle::ApplyInherit(StyleResolverState& state) const {
  state.GetFontBuilder().SetFontSynthesisStyle(state.ParentFontDescription().GetFontSynthesisStyle());
}
void FontSynthesisStyle::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.GetFontBuilder().SetFontSynthesisStyle(To<CSSIdentifierValue>(value).ConvertTo<webf::FontDescription::FontSynthesisStyle>());
}
  // font-synthesis-weight
const char* FontSynthesisWeight::GetPropertyName() const {
  return "font-synthesis-weight";
}
const AtomicString& FontSynthesisWeight::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("font-synthesis-weight"_s));
  return name;
}
const char* FontSynthesisWeight::GetJSPropertyName() const {
  return "fontSynthesisWeight";
}
    void FontSynthesisWeight::ApplyInitial(StyleResolverState& state) const {
  state.GetFontBuilder().SetFontSynthesisWeight(FontBuilder::InitialFontSynthesisWeight());
}
void FontSynthesisWeight::ApplyInherit(StyleResolverState& state) const {
  state.GetFontBuilder().SetFontSynthesisWeight(state.ParentFontDescription().GetFontSynthesisWeight());
}
void FontSynthesisWeight::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.GetFontBuilder().SetFontSynthesisWeight(To<CSSIdentifierValue>(value).ConvertTo<webf::FontDescription::FontSynthesisWeight>());
}
  // font-variant-alternates
const char* FontVariantAlternates::GetPropertyName() const {
  return "font-variant-alternates";
}
const AtomicString& FontVariantAlternates::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("font-variant-alternates"_s));
  return name;
}
const char* FontVariantAlternates::GetJSPropertyName() const {
  return "fontVariantAlternates";
}
    void FontVariantAlternates::ApplyInitial(StyleResolverState& state) const {
  state.GetFontBuilder().SetFontVariantAlternates(FontBuilder::InitialFontVariantAlternates());
}
void FontVariantAlternates::ApplyInherit(StyleResolverState& state) const {
  state.GetFontBuilder().SetFontVariantAlternates(state.ParentFontDescription().GetFontVariantAlternates());
}
void FontVariantAlternates::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.GetFontBuilder().SetFontVariantAlternates(StyleBuilderConverter::ConvertFontVariantAlternates(state, value));
}
  // font-variant-caps
const char* FontVariantCaps::GetPropertyName() const {
  return "font-variant-caps";
}
const AtomicString& FontVariantCaps::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("font-variant-caps"_s));
  return name;
}
const char* FontVariantCaps::GetJSPropertyName() const {
  return "fontVariantCaps";
}
    void FontVariantCaps::ApplyInitial(StyleResolverState& state) const {
  state.GetFontBuilder().SetVariantCaps(FontBuilder::InitialVariantCaps());
}
void FontVariantCaps::ApplyInherit(StyleResolverState& state) const {
  state.GetFontBuilder().SetVariantCaps(state.ParentFontDescription().VariantCaps());
}
void FontVariantCaps::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.GetFontBuilder().SetVariantCaps(StyleBuilderConverter::ConvertFontVariantCaps(state, value));
}
  // font-variant-east-asian
const char* FontVariantEastAsian::GetPropertyName() const {
  return "font-variant-east-asian";
}
const AtomicString& FontVariantEastAsian::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("font-variant-east-asian"_s));
  return name;
}
const char* FontVariantEastAsian::GetJSPropertyName() const {
  return "fontVariantEastAsian";
}
    void FontVariantEastAsian::ApplyInitial(StyleResolverState& state) const {
  state.GetFontBuilder().SetVariantEastAsian(FontBuilder::InitialVariantEastAsian());
}
void FontVariantEastAsian::ApplyInherit(StyleResolverState& state) const {
  state.GetFontBuilder().SetVariantEastAsian(state.ParentFontDescription().VariantEastAsian());
}
void FontVariantEastAsian::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.GetFontBuilder().SetVariantEastAsian(StyleBuilderConverter::ConvertFontVariantEastAsian(state, value));
}
  // font-variant-emoji
const char* FontVariantEmoji::GetPropertyName() const {
  return "font-variant-emoji";
}
const AtomicString& FontVariantEmoji::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("font-variant-emoji"_s));
  return name;
}
const char* FontVariantEmoji::GetJSPropertyName() const {
  return "fontVariantEmoji";
}
    void FontVariantEmoji::ApplyInitial(StyleResolverState& state) const {
  state.GetFontBuilder().SetVariantEmoji(FontBuilder::InitialVariantEmoji());
}
void FontVariantEmoji::ApplyInherit(StyleResolverState& state) const {
  state.GetFontBuilder().SetVariantEmoji(state.ParentFontDescription().VariantEmoji());
}
void FontVariantEmoji::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.GetFontBuilder().SetVariantEmoji(StyleBuilderConverter::ConvertFontVariantEmoji(state, value));
}
  // font-variant-ligatures
const char* FontVariantLigatures::GetPropertyName() const {
  return "font-variant-ligatures";
}
const AtomicString& FontVariantLigatures::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("font-variant-ligatures"_s));
  return name;
}
const char* FontVariantLigatures::GetJSPropertyName() const {
  return "fontVariantLigatures";
}
    void FontVariantLigatures::ApplyInitial(StyleResolverState& state) const {
  state.GetFontBuilder().SetVariantLigatures(FontBuilder::InitialVariantLigatures());
}
void FontVariantLigatures::ApplyInherit(StyleResolverState& state) const {
  state.GetFontBuilder().SetVariantLigatures(state.ParentFontDescription().GetVariantLigatures());
}
void FontVariantLigatures::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.GetFontBuilder().SetVariantLigatures(StyleBuilderConverter::ConvertFontVariantLigatures(state, value));
}
  // font-variant-numeric
const char* FontVariantNumeric::GetPropertyName() const {
  return "font-variant-numeric";
}
const AtomicString& FontVariantNumeric::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("font-variant-numeric"_s));
  return name;
}
const char* FontVariantNumeric::GetJSPropertyName() const {
  return "fontVariantNumeric";
}
    void FontVariantNumeric::ApplyInitial(StyleResolverState& state) const {
  state.GetFontBuilder().SetVariantNumeric(FontBuilder::InitialVariantNumeric());
}
void FontVariantNumeric::ApplyInherit(StyleResolverState& state) const {
  state.GetFontBuilder().SetVariantNumeric(state.ParentFontDescription().VariantNumeric());
}
void FontVariantNumeric::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.GetFontBuilder().SetVariantNumeric(StyleBuilderConverter::ConvertFontVariantNumeric(state, value));
}
  // font-variant-position
const char* FontVariantPosition::GetPropertyName() const {
  return "font-variant-position";
}
const AtomicString& FontVariantPosition::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("font-variant-position"_s));
  return name;
}
const char* FontVariantPosition::GetJSPropertyName() const {
  return "fontVariantPosition";
}
    void FontVariantPosition::ApplyInitial(StyleResolverState& state) const {
  state.GetFontBuilder().SetVariantPosition(FontBuilder::InitialVariantPosition());
}
void FontVariantPosition::ApplyInherit(StyleResolverState& state) const {
  state.GetFontBuilder().SetVariantPosition(state.ParentFontDescription().VariantPosition());
}
void FontVariantPosition::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.GetFontBuilder().SetVariantPosition(StyleBuilderConverter::ConvertFontVariantPosition(state, value));
}
  // font-variation-settings
const char* FontVariationSettings::GetPropertyName() const {
  return "font-variation-settings";
}
const AtomicString& FontVariationSettings::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("font-variation-settings"_s));
  return name;
}
const char* FontVariationSettings::GetJSPropertyName() const {
  return "fontVariationSettings";
}
    void FontVariationSettings::ApplyInitial(StyleResolverState& state) const {
  state.GetFontBuilder().SetVariationSettings(FontBuilder::InitialVariationSettings());
}
void FontVariationSettings::ApplyInherit(StyleResolverState& state) const {
  state.GetFontBuilder().SetVariationSettings(state.ParentFontDescription().VariationSettings());
}
void FontVariationSettings::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.GetFontBuilder().SetVariationSettings(StyleBuilderConverter::ConvertFontVariationSettings(state, value));
}
  // font-weight
const char* FontWeight::GetPropertyName() const {
  return "font-weight";
}
const AtomicString& FontWeight::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("font-weight"_s));
  return name;
}
const char* FontWeight::GetJSPropertyName() const {
  return "fontWeight";
}
    void FontWeight::ApplyInitial(StyleResolverState& state) const {
  state.GetFontBuilder().SetWeight(FontBuilder::InitialWeight());
}
void FontWeight::ApplyInherit(StyleResolverState& state) const {
  state.GetFontBuilder().SetWeight(state.ParentFontDescription().Weight());
}
void FontWeight::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.GetFontBuilder().SetWeight(StyleBuilderConverter::ConvertFontWeight(state, value));
}
  // text-orientation
const char* TextOrientation::GetPropertyName() const {
  return "text-orientation";
}
const AtomicString& TextOrientation::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("text-orientation"_s));
  return name;
}
const char* TextOrientation::GetJSPropertyName() const {
  return "textOrientation";
}
  // text-rendering
const char* TextRendering::GetPropertyName() const {
  return "text-rendering";
}
const AtomicString& TextRendering::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("text-rendering"_s));
  return name;
}
const char* TextRendering::GetJSPropertyName() const {
  return "textRendering";
}
    void TextRendering::ApplyInitial(StyleResolverState& state) const {
  state.GetFontBuilder().SetTextRendering(FontBuilder::InitialTextRendering());
}
void TextRendering::ApplyInherit(StyleResolverState& state) const {
  state.GetFontBuilder().SetTextRendering(state.ParentFontDescription().TextRendering());
}
void TextRendering::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.GetFontBuilder().SetTextRendering(To<CSSIdentifierValue>(value).ConvertTo<webf::TextRenderingMode>());
}
  // -webkit-font-smoothing
const char* WebkitFontSmoothing::GetPropertyName() const {
  return "-webkit-font-smoothing";
}
const AtomicString& WebkitFontSmoothing::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("-webkit-font-smoothing"_s));
  return name;
}
const char* WebkitFontSmoothing::GetJSPropertyName() const {
  return "webkitFontSmoothing";
}
    void WebkitFontSmoothing::ApplyInitial(StyleResolverState& state) const {
  state.GetFontBuilder().SetFontSmoothing(FontBuilder::InitialFontSmoothing());
}
void WebkitFontSmoothing::ApplyInherit(StyleResolverState& state) const {
  state.GetFontBuilder().SetFontSmoothing(state.ParentFontDescription().FontSmoothing());
}
void WebkitFontSmoothing::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.GetFontBuilder().SetFontSmoothing(To<CSSIdentifierValue>(value).ConvertTo<webf::FontSmoothingMode>());
}
  // -webkit-text-orientation
const char* WebkitTextOrientation::GetPropertyName() const {
  return "-webkit-text-orientation";
}
const AtomicString& WebkitTextOrientation::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("-webkit-text-orientation"_s));
  return name;
}
const char* WebkitTextOrientation::GetJSPropertyName() const {
  return "webkitTextOrientation";
}
const CSSProperty* WebkitTextOrientation::SurrogateFor(WritingDirectionMode) const {
  return &GetCSSPropertyTextOrientation();
}
  // -webkit-writing-mode
const char* WebkitWritingMode::GetPropertyName() const {
  return "-webkit-writing-mode";
}
const AtomicString& WebkitWritingMode::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("-webkit-writing-mode"_s));
  return name;
}
const char* WebkitWritingMode::GetJSPropertyName() const {
  return "webkitWritingMode";
}
const CSSProperty* WebkitWritingMode::SurrogateFor(WritingDirectionMode) const {
  return &GetCSSPropertyWritingMode();
}
  // writing-mode
const char* WritingMode::GetPropertyName() const {
  return "writing-mode";
}
const AtomicString& WritingMode::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("writing-mode"_s));
  return name;
}
const char* WritingMode::GetJSPropertyName() const {
  return "writingMode";
}
  // zoom
const char* Zoom::GetPropertyName() const {
  return "zoom";
}
const AtomicString& Zoom::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("zoom"_s));
  return name;
}
const char* Zoom::GetJSPropertyName() const {
  return "zoom";
}
  // accent-color
const char* AccentColor::GetPropertyName() const {
  return "accent-color";
}
const AtomicString& AccentColor::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("accent-color"_s));
  return name;
}
const char* AccentColor::GetJSPropertyName() const {
  return "accentColor";
}
    void AccentColor::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetAccentColor(ComputedStyleInitialValues::InitialAccentColor());
}
void AccentColor::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetAccentColor(state.ParentStyle()->AccentColor());
}
void AccentColor::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetAccentColor(StyleBuilderConverter::ConvertStyleAutoColor(state, value));
}
  // additive-symbols
const char* AdditiveSymbols::GetPropertyName() const {
  return "additive-symbols";
}
const AtomicString& AdditiveSymbols::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("additive-symbols"_s));
  return name;
}
const char* AdditiveSymbols::GetJSPropertyName() const {
  return "additiveSymbols";
}
  // align-content
const char* AlignContent::GetPropertyName() const {
  return "align-content";
}
const AtomicString& AlignContent::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("align-content"_s));
  return name;
}
const char* AlignContent::GetJSPropertyName() const {
  return "alignContent";
}
    void AlignContent::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetAlignContent(ComputedStyleInitialValues::InitialAlignContent());
}
void AlignContent::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetAlignContent(state.ParentStyle()->AlignContent());
}
void AlignContent::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetAlignContent(StyleBuilderConverter::ConvertContentAlignmentData(state, value));
}
  // align-items
const char* AlignItems::GetPropertyName() const {
  return "align-items";
}
const AtomicString& AlignItems::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("align-items"_s));
  return name;
}
const char* AlignItems::GetJSPropertyName() const {
  return "alignItems";
}
    void AlignItems::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetAlignItems(ComputedStyleInitialValues::InitialAlignItems());
}
void AlignItems::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetAlignItems(state.ParentStyle()->AlignItems());
}
void AlignItems::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetAlignItems(StyleBuilderConverter::ConvertSelfOrDefaultAlignmentData(state, value));
}
  // align-self
const char* AlignSelf::GetPropertyName() const {
  return "align-self";
}
const AtomicString& AlignSelf::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("align-self"_s));
  return name;
}
const char* AlignSelf::GetJSPropertyName() const {
  return "alignSelf";
}
    void AlignSelf::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetAlignSelf(ComputedStyleInitialValues::InitialAlignSelf());
}
void AlignSelf::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetAlignSelf(state.ParentStyle()->AlignSelf());
}
void AlignSelf::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetAlignSelf(StyleBuilderConverter::ConvertSelfOrDefaultAlignmentData(state, value));
}
  // alignment-baseline
const char* AlignmentBaseline::GetPropertyName() const {
  return "alignment-baseline";
}
const AtomicString& AlignmentBaseline::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("alignment-baseline"_s));
  return name;
}
const char* AlignmentBaseline::GetJSPropertyName() const {
  return "alignmentBaseline";
}
    void AlignmentBaseline::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetAlignmentBaseline(ComputedStyleInitialValues::InitialAlignmentBaseline());
}
void AlignmentBaseline::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetAlignmentBaseline(state.ParentStyle()->AlignmentBaseline());
}
void AlignmentBaseline::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetAlignmentBaseline(To<CSSIdentifierValue>(value).ConvertTo<webf::EAlignmentBaseline>());
}
  // all
const char* All::GetPropertyName() const {
  return "all";
}
const AtomicString& All::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("all"_s));
  return name;
}
const char* All::GetJSPropertyName() const {
  return "all";
}
  // anchor-name
const char* AnchorName::GetPropertyName() const {
  return "anchor-name";
}
const AtomicString& AnchorName::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("anchor-name"_s));
  return name;
}
const char* AnchorName::GetJSPropertyName() const {
  return "anchorName";
}
    void AnchorName::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetAnchorName(ComputedStyleInitialValues::InitialAnchorName());
}
void AnchorName::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetAnchorName(state.ParentStyle()->AnchorName());
}
void AnchorName::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetAnchorName(StyleBuilderConverter::ConvertAnchorName(state, value));
}
  // anchor-scope
const char* AnchorScope::GetPropertyName() const {
  return "anchor-scope";
}
const AtomicString& AnchorScope::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("anchor-scope"_s));
  return name;
}
const char* AnchorScope::GetJSPropertyName() const {
  return "anchorScope";
}
    void AnchorScope::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetAnchorScope(ComputedStyleInitialValues::InitialAnchorScope());
}
void AnchorScope::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetAnchorScope(state.ParentStyle()->AnchorScope());
}
void AnchorScope::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetAnchorScope(StyleBuilderConverter::ConvertAnchorScope(state, value));
}
  // animation-delay
const char* AnimationDelay::GetPropertyName() const {
  return "animation-delay";
}
const AtomicString& AnimationDelay::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("animation-delay"_s));
  return name;
}
const char* AnimationDelay::GetJSPropertyName() const {
  return "animationDelay";
}
  // animation-direction
const char* AnimationDirection::GetPropertyName() const {
  return "animation-direction";
}
const AtomicString& AnimationDirection::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("animation-direction"_s));
  return name;
}
const char* AnimationDirection::GetJSPropertyName() const {
  return "animationDirection";
}
  // animation-duration
const char* AnimationDuration::GetPropertyName() const {
  return "animation-duration";
}
const AtomicString& AnimationDuration::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("animation-duration"_s));
  return name;
}
const char* AnimationDuration::GetJSPropertyName() const {
  return "animationDuration";
}
  // animation-fill-mode
const char* AnimationFillMode::GetPropertyName() const {
  return "animation-fill-mode";
}
const AtomicString& AnimationFillMode::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("animation-fill-mode"_s));
  return name;
}
const char* AnimationFillMode::GetJSPropertyName() const {
  return "animationFillMode";
}
  // animation-iteration-count
const char* AnimationIterationCount::GetPropertyName() const {
  return "animation-iteration-count";
}
const AtomicString& AnimationIterationCount::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("animation-iteration-count"_s));
  return name;
}
const char* AnimationIterationCount::GetJSPropertyName() const {
  return "animationIterationCount";
}
  // animation-name
const char* AnimationName::GetPropertyName() const {
  return "animation-name";
}
const AtomicString& AnimationName::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("animation-name"_s));
  return name;
}
const char* AnimationName::GetJSPropertyName() const {
  return "animationName";
}
  // animation-play-state
const char* AnimationPlayState::GetPropertyName() const {
  return "animation-play-state";
}
const AtomicString& AnimationPlayState::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("animation-play-state"_s));
  return name;
}
const char* AnimationPlayState::GetJSPropertyName() const {
  return "animationPlayState";
}
  // animation-timing-function
const char* AnimationTimingFunction::GetPropertyName() const {
  return "animation-timing-function";
}
const AtomicString& AnimationTimingFunction::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("animation-timing-function"_s));
  return name;
}
const char* AnimationTimingFunction::GetJSPropertyName() const {
  return "animationTimingFunction";
}
  // ascent-override
const char* AscentOverride::GetPropertyName() const {
  return "ascent-override";
}
const AtomicString& AscentOverride::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("ascent-override"_s));
  return name;
}
const char* AscentOverride::GetJSPropertyName() const {
  return "ascentOverride";
}
  // aspect-ratio
const char* AspectRatio::GetPropertyName() const {
  return "aspect-ratio";
}
const AtomicString& AspectRatio::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("aspect-ratio"_s));
  return name;
}
const char* AspectRatio::GetJSPropertyName() const {
  return "aspectRatio";
}
    void AspectRatio::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetAspectRatio(ComputedStyleInitialValues::InitialAspectRatio());
}
void AspectRatio::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetAspectRatio(state.ParentStyle()->AspectRatio());
}
void AspectRatio::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetAspectRatio(StyleBuilderConverter::ConvertAspectRatio(state, value));
}
  // backdrop-filter
const char* BackdropFilter::GetPropertyName() const {
  return "backdrop-filter";
}
const AtomicString& BackdropFilter::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("backdrop-filter"_s));
  return name;
}
const char* BackdropFilter::GetJSPropertyName() const {
  return "backdropFilter";
}
    void BackdropFilter::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetBackdropFilter(ComputedStyleInitialValues::InitialBackdropFilter());
}
void BackdropFilter::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetBackdropFilter(state.ParentStyle()->BackdropFilter());
}
  // backface-visibility
const char* BackfaceVisibility::GetPropertyName() const {
  return "backface-visibility";
}
const AtomicString& BackfaceVisibility::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("backface-visibility"_s));
  return name;
}
const char* BackfaceVisibility::GetJSPropertyName() const {
  return "backfaceVisibility";
}
    void BackfaceVisibility::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetBackfaceVisibility(ComputedStyleInitialValues::InitialBackfaceVisibility());
}
void BackfaceVisibility::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetBackfaceVisibility(state.ParentStyle()->BackfaceVisibility());
}
void BackfaceVisibility::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetBackfaceVisibility(To<CSSIdentifierValue>(value).ConvertTo<webf::EBackfaceVisibility>());
}
  // background-attachment
const char* BackgroundAttachment::GetPropertyName() const {
  return "background-attachment";
}
const AtomicString& BackgroundAttachment::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("background-attachment"_s));
  return name;
}
const char* BackgroundAttachment::GetJSPropertyName() const {
  return "backgroundAttachment";
}
  // background-blend-mode
const char* BackgroundBlendMode::GetPropertyName() const {
  return "background-blend-mode";
}
const AtomicString& BackgroundBlendMode::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("background-blend-mode"_s));
  return name;
}
const char* BackgroundBlendMode::GetJSPropertyName() const {
  return "backgroundBlendMode";
}
  // background-clip
const char* BackgroundClip::GetPropertyName() const {
  return "background-clip";
}
const AtomicString& BackgroundClip::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("background-clip"_s));
  return name;
}
const char* BackgroundClip::GetJSPropertyName() const {
  return "backgroundClip";
}
  // background-color
const char* BackgroundColor::GetPropertyName() const {
  return "background-color";
}
const AtomicString& BackgroundColor::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("background-color"_s));
  return name;
}
const char* BackgroundColor::GetJSPropertyName() const {
  return "backgroundColor";
}
    void BackgroundColor::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetBackgroundColor(ComputedStyleInitialValues::InitialBackgroundColor());
}
void BackgroundColor::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetBackgroundColor(state.ParentStyle()->BackgroundColor());
}
void BackgroundColor::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetBackgroundColor(StyleBuilderConverter::ConvertStyleColor(state, value, false));
}
  // background-image
const char* BackgroundImage::GetPropertyName() const {
  return "background-image";
}
const AtomicString& BackgroundImage::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("background-image"_s));
  return name;
}
const char* BackgroundImage::GetJSPropertyName() const {
  return "backgroundImage";
}
  // background-origin
const char* BackgroundOrigin::GetPropertyName() const {
  return "background-origin";
}
const AtomicString& BackgroundOrigin::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("background-origin"_s));
  return name;
}
const char* BackgroundOrigin::GetJSPropertyName() const {
  return "backgroundOrigin";
}
  // background-position-x
const char* BackgroundPositionX::GetPropertyName() const {
  return "background-position-x";
}
const AtomicString& BackgroundPositionX::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("background-position-x"_s));
  return name;
}
const char* BackgroundPositionX::GetJSPropertyName() const {
  return "backgroundPositionX";
}
  // background-position-y
const char* BackgroundPositionY::GetPropertyName() const {
  return "background-position-y";
}
const AtomicString& BackgroundPositionY::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("background-position-y"_s));
  return name;
}
const char* BackgroundPositionY::GetJSPropertyName() const {
  return "backgroundPositionY";
}
  // background-repeat
const char* BackgroundRepeat::GetPropertyName() const {
  return "background-repeat";
}
const AtomicString& BackgroundRepeat::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("background-repeat"_s));
  return name;
}
const char* BackgroundRepeat::GetJSPropertyName() const {
  return "backgroundRepeat";
}
  // background-size
const char* BackgroundSize::GetPropertyName() const {
  return "background-size";
}
const AtomicString& BackgroundSize::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("background-size"_s));
  return name;
}
const char* BackgroundSize::GetJSPropertyName() const {
  return "backgroundSize";
}
  // base-palette
const char* BasePalette::GetPropertyName() const {
  return "base-palette";
}
const AtomicString& BasePalette::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("base-palette"_s));
  return name;
}
const char* BasePalette::GetJSPropertyName() const {
  return "basePalette";
}
  // block-size
const char* BlockSize::GetPropertyName() const {
  return "block-size";
}
const AtomicString& BlockSize::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("block-size"_s));
  return name;
}
const char* BlockSize::GetJSPropertyName() const {
  return "blockSize";
}
const CSSProperty* BlockSize::SurrogateFor(WritingDirectionMode writing_direction) const {
  return &ResolveDirectionAwarePropertyInternal(writing_direction);
}
const CSSProperty& BlockSize::ResolveDirectionAwarePropertyInternal(
    WritingDirectionMode writing_direction) const {
  return CSSDirectionAwareResolver::ResolveBlock(writing_direction,
      CSSDirectionAwareResolver::PhysicalSizeMapping());
}
bool BlockSize::IsInSameLogicalPropertyGroupWithDifferentMappingLogic(
    CSSPropertyID id) const {
  return CSSDirectionAwareResolver::PhysicalSizeMapping().Contains(id);
}
  // border-block-end-color
const char* BorderBlockEndColor::GetPropertyName() const {
  return "border-block-end-color";
}
const AtomicString& BorderBlockEndColor::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("border-block-end-color"_s));
  return name;
}
const char* BorderBlockEndColor::GetJSPropertyName() const {
  return "borderBlockEndColor";
}
const CSSProperty* BorderBlockEndColor::SurrogateFor(WritingDirectionMode writing_direction) const {
  return &ResolveDirectionAwarePropertyInternal(writing_direction);
}
const CSSProperty& BorderBlockEndColor::ResolveDirectionAwarePropertyInternal(
    WritingDirectionMode writing_direction) const {
  return CSSDirectionAwareResolver::ResolveBlockEnd(writing_direction,
      CSSDirectionAwareResolver::PhysicalBorderColorMapping());
}
bool BorderBlockEndColor::IsInSameLogicalPropertyGroupWithDifferentMappingLogic(
    CSSPropertyID id) const {
  return CSSDirectionAwareResolver::PhysicalBorderColorMapping().Contains(id);
}
  // border-block-end-style
const char* BorderBlockEndStyle::GetPropertyName() const {
  return "border-block-end-style";
}
const AtomicString& BorderBlockEndStyle::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("border-block-end-style"_s));
  return name;
}
const char* BorderBlockEndStyle::GetJSPropertyName() const {
  return "borderBlockEndStyle";
}
const CSSProperty* BorderBlockEndStyle::SurrogateFor(WritingDirectionMode writing_direction) const {
  return &ResolveDirectionAwarePropertyInternal(writing_direction);
}
const CSSProperty& BorderBlockEndStyle::ResolveDirectionAwarePropertyInternal(
    WritingDirectionMode writing_direction) const {
  return CSSDirectionAwareResolver::ResolveBlockEnd(writing_direction,
      CSSDirectionAwareResolver::PhysicalBorderStyleMapping());
}
bool BorderBlockEndStyle::IsInSameLogicalPropertyGroupWithDifferentMappingLogic(
    CSSPropertyID id) const {
  return CSSDirectionAwareResolver::PhysicalBorderStyleMapping().Contains(id);
}
  // border-block-end-width
const char* BorderBlockEndWidth::GetPropertyName() const {
  return "border-block-end-width";
}
const AtomicString& BorderBlockEndWidth::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("border-block-end-width"_s));
  return name;
}
const char* BorderBlockEndWidth::GetJSPropertyName() const {
  return "borderBlockEndWidth";
}
const CSSProperty* BorderBlockEndWidth::SurrogateFor(WritingDirectionMode writing_direction) const {
  return &ResolveDirectionAwarePropertyInternal(writing_direction);
}
const CSSProperty& BorderBlockEndWidth::ResolveDirectionAwarePropertyInternal(
    WritingDirectionMode writing_direction) const {
  return CSSDirectionAwareResolver::ResolveBlockEnd(writing_direction,
      CSSDirectionAwareResolver::PhysicalBorderWidthMapping());
}
bool BorderBlockEndWidth::IsInSameLogicalPropertyGroupWithDifferentMappingLogic(
    CSSPropertyID id) const {
  return CSSDirectionAwareResolver::PhysicalBorderWidthMapping().Contains(id);
}
  // border-block-start-color
const char* BorderBlockStartColor::GetPropertyName() const {
  return "border-block-start-color";
}
const AtomicString& BorderBlockStartColor::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("border-block-start-color"_s));
  return name;
}
const char* BorderBlockStartColor::GetJSPropertyName() const {
  return "borderBlockStartColor";
}
const CSSProperty* BorderBlockStartColor::SurrogateFor(WritingDirectionMode writing_direction) const {
  return &ResolveDirectionAwarePropertyInternal(writing_direction);
}
const CSSProperty& BorderBlockStartColor::ResolveDirectionAwarePropertyInternal(
    WritingDirectionMode writing_direction) const {
  return CSSDirectionAwareResolver::ResolveBlockStart(writing_direction,
      CSSDirectionAwareResolver::PhysicalBorderColorMapping());
}
bool BorderBlockStartColor::IsInSameLogicalPropertyGroupWithDifferentMappingLogic(
    CSSPropertyID id) const {
  return CSSDirectionAwareResolver::PhysicalBorderColorMapping().Contains(id);
}
  // border-block-start-style
const char* BorderBlockStartStyle::GetPropertyName() const {
  return "border-block-start-style";
}
const AtomicString& BorderBlockStartStyle::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("border-block-start-style"_s));
  return name;
}
const char* BorderBlockStartStyle::GetJSPropertyName() const {
  return "borderBlockStartStyle";
}
const CSSProperty* BorderBlockStartStyle::SurrogateFor(WritingDirectionMode writing_direction) const {
  return &ResolveDirectionAwarePropertyInternal(writing_direction);
}
const CSSProperty& BorderBlockStartStyle::ResolveDirectionAwarePropertyInternal(
    WritingDirectionMode writing_direction) const {
  return CSSDirectionAwareResolver::ResolveBlockStart(writing_direction,
      CSSDirectionAwareResolver::PhysicalBorderStyleMapping());
}
bool BorderBlockStartStyle::IsInSameLogicalPropertyGroupWithDifferentMappingLogic(
    CSSPropertyID id) const {
  return CSSDirectionAwareResolver::PhysicalBorderStyleMapping().Contains(id);
}
  // border-block-start-width
const char* BorderBlockStartWidth::GetPropertyName() const {
  return "border-block-start-width";
}
const AtomicString& BorderBlockStartWidth::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("border-block-start-width"_s));
  return name;
}
const char* BorderBlockStartWidth::GetJSPropertyName() const {
  return "borderBlockStartWidth";
}
const CSSProperty* BorderBlockStartWidth::SurrogateFor(WritingDirectionMode writing_direction) const {
  return &ResolveDirectionAwarePropertyInternal(writing_direction);
}
const CSSProperty& BorderBlockStartWidth::ResolveDirectionAwarePropertyInternal(
    WritingDirectionMode writing_direction) const {
  return CSSDirectionAwareResolver::ResolveBlockStart(writing_direction,
      CSSDirectionAwareResolver::PhysicalBorderWidthMapping());
}
bool BorderBlockStartWidth::IsInSameLogicalPropertyGroupWithDifferentMappingLogic(
    CSSPropertyID id) const {
  return CSSDirectionAwareResolver::PhysicalBorderWidthMapping().Contains(id);
}
  // border-bottom-color
const char* BorderBottomColor::GetPropertyName() const {
  return "border-bottom-color";
}
const AtomicString& BorderBottomColor::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("border-bottom-color"_s));
  return name;
}
const char* BorderBottomColor::GetJSPropertyName() const {
  return "borderBottomColor";
}
bool BorderBottomColor::IsInSameLogicalPropertyGroupWithDifferentMappingLogic(
    CSSPropertyID id) const {
  return CSSDirectionAwareResolver::LogicalBorderColorMapping().Contains(id);
}
    void BorderBottomColor::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetBorderBottomColor(ComputedStyleInitialValues::InitialBorderBottomColor());
}
void BorderBottomColor::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetBorderBottomColor(state.ParentStyle()->BorderBottomColor());
}
void BorderBottomColor::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetBorderBottomColor(StyleBuilderConverter::ConvertStyleColor(state, value, false));
}
  // border-bottom-left-radius
const char* BorderBottomLeftRadius::GetPropertyName() const {
  return "border-bottom-left-radius";
}
const AtomicString& BorderBottomLeftRadius::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("border-bottom-left-radius"_s));
  return name;
}
const char* BorderBottomLeftRadius::GetJSPropertyName() const {
  return "borderBottomLeftRadius";
}
bool BorderBottomLeftRadius::IsInSameLogicalPropertyGroupWithDifferentMappingLogic(
    CSSPropertyID id) const {
  return CSSDirectionAwareResolver::LogicalBorderRadiusMapping().Contains(id);
}
    void BorderBottomLeftRadius::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetBorderBottomLeftRadius(ComputedStyleInitialValues::InitialBorderBottomLeftRadius());
}
void BorderBottomLeftRadius::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetBorderBottomLeftRadius(state.ParentStyle()->BorderBottomLeftRadius());
}
void BorderBottomLeftRadius::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetBorderBottomLeftRadius(StyleBuilderConverter::ConvertRadius(state, value));
}
  // border-bottom-right-radius
const char* BorderBottomRightRadius::GetPropertyName() const {
  return "border-bottom-right-radius";
}
const AtomicString& BorderBottomRightRadius::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("border-bottom-right-radius"_s));
  return name;
}
const char* BorderBottomRightRadius::GetJSPropertyName() const {
  return "borderBottomRightRadius";
}
bool BorderBottomRightRadius::IsInSameLogicalPropertyGroupWithDifferentMappingLogic(
    CSSPropertyID id) const {
  return CSSDirectionAwareResolver::LogicalBorderRadiusMapping().Contains(id);
}
    void BorderBottomRightRadius::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetBorderBottomRightRadius(ComputedStyleInitialValues::InitialBorderBottomRightRadius());
}
void BorderBottomRightRadius::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetBorderBottomRightRadius(state.ParentStyle()->BorderBottomRightRadius());
}
void BorderBottomRightRadius::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetBorderBottomRightRadius(StyleBuilderConverter::ConvertRadius(state, value));
}
  // border-bottom-style
const char* BorderBottomStyle::GetPropertyName() const {
  return "border-bottom-style";
}
const AtomicString& BorderBottomStyle::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("border-bottom-style"_s));
  return name;
}
const char* BorderBottomStyle::GetJSPropertyName() const {
  return "borderBottomStyle";
}
bool BorderBottomStyle::IsInSameLogicalPropertyGroupWithDifferentMappingLogic(
    CSSPropertyID id) const {
  return CSSDirectionAwareResolver::LogicalBorderStyleMapping().Contains(id);
}
    void BorderBottomStyle::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetBorderBottomStyle(ComputedStyleInitialValues::InitialBorderBottomStyle());
}
void BorderBottomStyle::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetBorderBottomStyle(state.ParentStyle()->BorderBottomStyle());
}
void BorderBottomStyle::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetBorderBottomStyle(To<CSSIdentifierValue>(value).ConvertTo<webf::EBorderStyle>());
}
  // border-bottom-width
const char* BorderBottomWidth::GetPropertyName() const {
  return "border-bottom-width";
}
const AtomicString& BorderBottomWidth::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("border-bottom-width"_s));
  return name;
}
const char* BorderBottomWidth::GetJSPropertyName() const {
  return "borderBottomWidth";
}
bool BorderBottomWidth::IsInSameLogicalPropertyGroupWithDifferentMappingLogic(
    CSSPropertyID id) const {
  return CSSDirectionAwareResolver::LogicalBorderWidthMapping().Contains(id);
}
    void BorderBottomWidth::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetBorderBottomWidth(ComputedStyleInitialValues::InitialBorderBottomWidth());
}
void BorderBottomWidth::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetBorderBottomWidth(state.ParentStyle()->BorderBottomWidth());
}
void BorderBottomWidth::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetBorderBottomWidth(StyleBuilderConverter::ConvertBorderWidth(state, value));
}
  // border-collapse
const char* BorderCollapse::GetPropertyName() const {
  return "border-collapse";
}
const AtomicString& BorderCollapse::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("border-collapse"_s));
  return name;
}
const char* BorderCollapse::GetJSPropertyName() const {
  return "borderCollapse";
}
    void BorderCollapse::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetBorderCollapse(ComputedStyleInitialValues::InitialBorderCollapse());
state.StyleBuilder().SetBorderCollapseIsInherited(false);
}
void BorderCollapse::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetBorderCollapse(state.ParentStyle()->BorderCollapse());
state.StyleBuilder().SetBorderCollapseIsInherited(true);
}
void BorderCollapse::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetBorderCollapse(To<CSSIdentifierValue>(value).ConvertTo<webf::EBorderCollapse>());
state.StyleBuilder().SetBorderCollapseIsInherited(false);
}
  // border-end-end-radius
const char* BorderEndEndRadius::GetPropertyName() const {
  return "border-end-end-radius";
}
const AtomicString& BorderEndEndRadius::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("border-end-end-radius"_s));
  return name;
}
const char* BorderEndEndRadius::GetJSPropertyName() const {
  return "borderEndEndRadius";
}
const CSSProperty* BorderEndEndRadius::SurrogateFor(WritingDirectionMode writing_direction) const {
  return &ResolveDirectionAwarePropertyInternal(writing_direction);
}
const CSSProperty& BorderEndEndRadius::ResolveDirectionAwarePropertyInternal(
    WritingDirectionMode writing_direction) const {
  return CSSDirectionAwareResolver::ResolveEndEnd(writing_direction,
      CSSDirectionAwareResolver::PhysicalBorderRadiusMapping());
}
bool BorderEndEndRadius::IsInSameLogicalPropertyGroupWithDifferentMappingLogic(
    CSSPropertyID id) const {
  return CSSDirectionAwareResolver::PhysicalBorderRadiusMapping().Contains(id);
}
  // border-end-start-radius
const char* BorderEndStartRadius::GetPropertyName() const {
  return "border-end-start-radius";
}
const AtomicString& BorderEndStartRadius::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("border-end-start-radius"_s));
  return name;
}
const char* BorderEndStartRadius::GetJSPropertyName() const {
  return "borderEndStartRadius";
}
const CSSProperty* BorderEndStartRadius::SurrogateFor(WritingDirectionMode writing_direction) const {
  return &ResolveDirectionAwarePropertyInternal(writing_direction);
}
const CSSProperty& BorderEndStartRadius::ResolveDirectionAwarePropertyInternal(
    WritingDirectionMode writing_direction) const {
  return CSSDirectionAwareResolver::ResolveEndStart(writing_direction,
      CSSDirectionAwareResolver::PhysicalBorderRadiusMapping());
}
bool BorderEndStartRadius::IsInSameLogicalPropertyGroupWithDifferentMappingLogic(
    CSSPropertyID id) const {
  return CSSDirectionAwareResolver::PhysicalBorderRadiusMapping().Contains(id);
}
  // border-image-outset
const char* BorderImageOutset::GetPropertyName() const {
  return "border-image-outset";
}
const AtomicString& BorderImageOutset::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("border-image-outset"_s));
  return name;
}
const char* BorderImageOutset::GetJSPropertyName() const {
  return "borderImageOutset";
}
    void BorderImageOutset::ApplyInitial(StyleResolverState& state) const {
  const NinePieceImage& current_image = state.StyleBuilder().BorderImage();
  if (style_building_utils::BorderImageLengthMatchesAllSides(current_image.Outset(),
    BorderImageLength(0)))
    return;
NinePieceImage image(current_image);
image.SetOutset(0);
state.StyleBuilder().SetBorderImage(image);
}
  // border-image-repeat
const char* BorderImageRepeat::GetPropertyName() const {
  return "border-image-repeat";
}
const AtomicString& BorderImageRepeat::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("border-image-repeat"_s));
  return name;
}
const char* BorderImageRepeat::GetJSPropertyName() const {
  return "borderImageRepeat";
}
    void BorderImageRepeat::ApplyInitial(StyleResolverState& state) const {
  const NinePieceImage& current_image = state.StyleBuilder().BorderImage();
  if (current_image.HorizontalRule() == kStretchImageRule &&
    current_image.VerticalRule() == kStretchImageRule)
    return;
NinePieceImage image(current_image);
  image.SetHorizontalRule(kStretchImageRule);
  image.SetVerticalRule(kStretchImageRule);
state.StyleBuilder().SetBorderImage(image);
}
  // border-image-slice
const char* BorderImageSlice::GetPropertyName() const {
  return "border-image-slice";
}
const AtomicString& BorderImageSlice::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("border-image-slice"_s));
  return name;
}
const char* BorderImageSlice::GetJSPropertyName() const {
  return "borderImageSlice";
}
    void BorderImageSlice::ApplyInitial(StyleResolverState& state) const {
  const NinePieceImage& current_image = state.StyleBuilder().BorderImage();
  if (current_image.Fill() == false &&
    style_building_utils::LengthMatchesAllSides(current_image.ImageSlices(), Length::Percent(100)))
  return;
NinePieceImage image(current_image);
  image.SetImageSlices(LengthBox(Length::Percent(100), Length::Percent(100), Length::Percent(100), Length::Percent(100)));
  image.SetFill(false);
state.StyleBuilder().SetBorderImage(image);
}
  // border-image-source
const char* BorderImageSource::GetPropertyName() const {
  return "border-image-source";
}
const AtomicString& BorderImageSource::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("border-image-source"_s));
  return name;
}
const char* BorderImageSource::GetJSPropertyName() const {
  return "borderImageSource";
}
    void BorderImageSource::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetBorderImageSource(ComputedStyleInitialValues::InitialBorderImageSource());
}
void BorderImageSource::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetBorderImageSource(state.ParentStyle()->BorderImageSource());
}
  // border-image-width
const char* BorderImageWidth::GetPropertyName() const {
  return "border-image-width";
}
const AtomicString& BorderImageWidth::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("border-image-width"_s));
  return name;
}
const char* BorderImageWidth::GetJSPropertyName() const {
  return "borderImageWidth";
}
    void BorderImageWidth::ApplyInitial(StyleResolverState& state) const {
  const NinePieceImage& current_image = state.StyleBuilder().BorderImage();
  if (style_building_utils::BorderImageLengthMatchesAllSides(current_image.BorderSlices(),
    BorderImageLength(1.0)))
    return;
NinePieceImage image(current_image);
  image.SetBorderSlices(BorderImageLength(1));
state.StyleBuilder().SetBorderImage(image);
}
  // border-inline-end-color
const char* BorderInlineEndColor::GetPropertyName() const {
  return "border-inline-end-color";
}
const AtomicString& BorderInlineEndColor::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("border-inline-end-color"_s));
  return name;
}
const char* BorderInlineEndColor::GetJSPropertyName() const {
  return "borderInlineEndColor";
}
const CSSProperty* BorderInlineEndColor::SurrogateFor(WritingDirectionMode writing_direction) const {
  return &ResolveDirectionAwarePropertyInternal(writing_direction);
}
const CSSProperty& BorderInlineEndColor::ResolveDirectionAwarePropertyInternal(
    WritingDirectionMode writing_direction) const {
  return CSSDirectionAwareResolver::ResolveInlineEnd(writing_direction,
      CSSDirectionAwareResolver::PhysicalBorderColorMapping());
}
bool BorderInlineEndColor::IsInSameLogicalPropertyGroupWithDifferentMappingLogic(
    CSSPropertyID id) const {
  return CSSDirectionAwareResolver::PhysicalBorderColorMapping().Contains(id);
}
  // border-inline-end-style
const char* BorderInlineEndStyle::GetPropertyName() const {
  return "border-inline-end-style";
}
const AtomicString& BorderInlineEndStyle::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("border-inline-end-style"_s));
  return name;
}
const char* BorderInlineEndStyle::GetJSPropertyName() const {
  return "borderInlineEndStyle";
}
const CSSProperty* BorderInlineEndStyle::SurrogateFor(WritingDirectionMode writing_direction) const {
  return &ResolveDirectionAwarePropertyInternal(writing_direction);
}
const CSSProperty& BorderInlineEndStyle::ResolveDirectionAwarePropertyInternal(
    WritingDirectionMode writing_direction) const {
  return CSSDirectionAwareResolver::ResolveInlineEnd(writing_direction,
      CSSDirectionAwareResolver::PhysicalBorderStyleMapping());
}
bool BorderInlineEndStyle::IsInSameLogicalPropertyGroupWithDifferentMappingLogic(
    CSSPropertyID id) const {
  return CSSDirectionAwareResolver::PhysicalBorderStyleMapping().Contains(id);
}
  // border-inline-end-width
const char* BorderInlineEndWidth::GetPropertyName() const {
  return "border-inline-end-width";
}
const AtomicString& BorderInlineEndWidth::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("border-inline-end-width"_s));
  return name;
}
const char* BorderInlineEndWidth::GetJSPropertyName() const {
  return "borderInlineEndWidth";
}
const CSSProperty* BorderInlineEndWidth::SurrogateFor(WritingDirectionMode writing_direction) const {
  return &ResolveDirectionAwarePropertyInternal(writing_direction);
}
const CSSProperty& BorderInlineEndWidth::ResolveDirectionAwarePropertyInternal(
    WritingDirectionMode writing_direction) const {
  return CSSDirectionAwareResolver::ResolveInlineEnd(writing_direction,
      CSSDirectionAwareResolver::PhysicalBorderWidthMapping());
}
bool BorderInlineEndWidth::IsInSameLogicalPropertyGroupWithDifferentMappingLogic(
    CSSPropertyID id) const {
  return CSSDirectionAwareResolver::PhysicalBorderWidthMapping().Contains(id);
}
  // border-inline-start-color
const char* BorderInlineStartColor::GetPropertyName() const {
  return "border-inline-start-color";
}
const AtomicString& BorderInlineStartColor::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("border-inline-start-color"_s));
  return name;
}
const char* BorderInlineStartColor::GetJSPropertyName() const {
  return "borderInlineStartColor";
}
const CSSProperty* BorderInlineStartColor::SurrogateFor(WritingDirectionMode writing_direction) const {
  return &ResolveDirectionAwarePropertyInternal(writing_direction);
}
const CSSProperty& BorderInlineStartColor::ResolveDirectionAwarePropertyInternal(
    WritingDirectionMode writing_direction) const {
  return CSSDirectionAwareResolver::ResolveInlineStart(writing_direction,
      CSSDirectionAwareResolver::PhysicalBorderColorMapping());
}
bool BorderInlineStartColor::IsInSameLogicalPropertyGroupWithDifferentMappingLogic(
    CSSPropertyID id) const {
  return CSSDirectionAwareResolver::PhysicalBorderColorMapping().Contains(id);
}
  // border-inline-start-style
const char* BorderInlineStartStyle::GetPropertyName() const {
  return "border-inline-start-style";
}
const AtomicString& BorderInlineStartStyle::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("border-inline-start-style"_s));
  return name;
}
const char* BorderInlineStartStyle::GetJSPropertyName() const {
  return "borderInlineStartStyle";
}
const CSSProperty* BorderInlineStartStyle::SurrogateFor(WritingDirectionMode writing_direction) const {
  return &ResolveDirectionAwarePropertyInternal(writing_direction);
}
const CSSProperty& BorderInlineStartStyle::ResolveDirectionAwarePropertyInternal(
    WritingDirectionMode writing_direction) const {
  return CSSDirectionAwareResolver::ResolveInlineStart(writing_direction,
      CSSDirectionAwareResolver::PhysicalBorderStyleMapping());
}
bool BorderInlineStartStyle::IsInSameLogicalPropertyGroupWithDifferentMappingLogic(
    CSSPropertyID id) const {
  return CSSDirectionAwareResolver::PhysicalBorderStyleMapping().Contains(id);
}
  // border-inline-start-width
const char* BorderInlineStartWidth::GetPropertyName() const {
  return "border-inline-start-width";
}
const AtomicString& BorderInlineStartWidth::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("border-inline-start-width"_s));
  return name;
}
const char* BorderInlineStartWidth::GetJSPropertyName() const {
  return "borderInlineStartWidth";
}
const CSSProperty* BorderInlineStartWidth::SurrogateFor(WritingDirectionMode writing_direction) const {
  return &ResolveDirectionAwarePropertyInternal(writing_direction);
}
const CSSProperty& BorderInlineStartWidth::ResolveDirectionAwarePropertyInternal(
    WritingDirectionMode writing_direction) const {
  return CSSDirectionAwareResolver::ResolveInlineStart(writing_direction,
      CSSDirectionAwareResolver::PhysicalBorderWidthMapping());
}
bool BorderInlineStartWidth::IsInSameLogicalPropertyGroupWithDifferentMappingLogic(
    CSSPropertyID id) const {
  return CSSDirectionAwareResolver::PhysicalBorderWidthMapping().Contains(id);
}
  // border-left-color
const char* BorderLeftColor::GetPropertyName() const {
  return "border-left-color";
}
const AtomicString& BorderLeftColor::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("border-left-color"_s));
  return name;
}
const char* BorderLeftColor::GetJSPropertyName() const {
  return "borderLeftColor";
}
bool BorderLeftColor::IsInSameLogicalPropertyGroupWithDifferentMappingLogic(
    CSSPropertyID id) const {
  return CSSDirectionAwareResolver::LogicalBorderColorMapping().Contains(id);
}
    void BorderLeftColor::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetBorderLeftColor(ComputedStyleInitialValues::InitialBorderLeftColor());
}
void BorderLeftColor::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetBorderLeftColor(state.ParentStyle()->BorderLeftColor());
}
void BorderLeftColor::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetBorderLeftColor(StyleBuilderConverter::ConvertStyleColor(state, value, false));
}
  // border-left-style
const char* BorderLeftStyle::GetPropertyName() const {
  return "border-left-style";
}
const AtomicString& BorderLeftStyle::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("border-left-style"_s));
  return name;
}
const char* BorderLeftStyle::GetJSPropertyName() const {
  return "borderLeftStyle";
}
bool BorderLeftStyle::IsInSameLogicalPropertyGroupWithDifferentMappingLogic(
    CSSPropertyID id) const {
  return CSSDirectionAwareResolver::LogicalBorderStyleMapping().Contains(id);
}
    void BorderLeftStyle::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetBorderLeftStyle(ComputedStyleInitialValues::InitialBorderLeftStyle());
}
void BorderLeftStyle::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetBorderLeftStyle(state.ParentStyle()->BorderLeftStyle());
}
void BorderLeftStyle::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetBorderLeftStyle(To<CSSIdentifierValue>(value).ConvertTo<webf::EBorderStyle>());
}
  // border-left-width
const char* BorderLeftWidth::GetPropertyName() const {
  return "border-left-width";
}
const AtomicString& BorderLeftWidth::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("border-left-width"_s));
  return name;
}
const char* BorderLeftWidth::GetJSPropertyName() const {
  return "borderLeftWidth";
}
bool BorderLeftWidth::IsInSameLogicalPropertyGroupWithDifferentMappingLogic(
    CSSPropertyID id) const {
  return CSSDirectionAwareResolver::LogicalBorderWidthMapping().Contains(id);
}
    void BorderLeftWidth::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetBorderLeftWidth(ComputedStyleInitialValues::InitialBorderLeftWidth());
}
void BorderLeftWidth::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetBorderLeftWidth(state.ParentStyle()->BorderLeftWidth());
}
void BorderLeftWidth::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetBorderLeftWidth(StyleBuilderConverter::ConvertBorderWidth(state, value));
}
  // border-right-color
const char* BorderRightColor::GetPropertyName() const {
  return "border-right-color";
}
const AtomicString& BorderRightColor::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("border-right-color"_s));
  return name;
}
const char* BorderRightColor::GetJSPropertyName() const {
  return "borderRightColor";
}
bool BorderRightColor::IsInSameLogicalPropertyGroupWithDifferentMappingLogic(
    CSSPropertyID id) const {
  return CSSDirectionAwareResolver::LogicalBorderColorMapping().Contains(id);
}
    void BorderRightColor::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetBorderRightColor(ComputedStyleInitialValues::InitialBorderRightColor());
}
void BorderRightColor::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetBorderRightColor(state.ParentStyle()->BorderRightColor());
}
void BorderRightColor::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetBorderRightColor(StyleBuilderConverter::ConvertStyleColor(state, value, false));
}
  // border-right-style
const char* BorderRightStyle::GetPropertyName() const {
  return "border-right-style";
}
const AtomicString& BorderRightStyle::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("border-right-style"_s));
  return name;
}
const char* BorderRightStyle::GetJSPropertyName() const {
  return "borderRightStyle";
}
bool BorderRightStyle::IsInSameLogicalPropertyGroupWithDifferentMappingLogic(
    CSSPropertyID id) const {
  return CSSDirectionAwareResolver::LogicalBorderStyleMapping().Contains(id);
}
    void BorderRightStyle::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetBorderRightStyle(ComputedStyleInitialValues::InitialBorderRightStyle());
}
void BorderRightStyle::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetBorderRightStyle(state.ParentStyle()->BorderRightStyle());
}
void BorderRightStyle::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetBorderRightStyle(To<CSSIdentifierValue>(value).ConvertTo<webf::EBorderStyle>());
}
  // border-right-width
const char* BorderRightWidth::GetPropertyName() const {
  return "border-right-width";
}
const AtomicString& BorderRightWidth::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("border-right-width"_s));
  return name;
}
const char* BorderRightWidth::GetJSPropertyName() const {
  return "borderRightWidth";
}
bool BorderRightWidth::IsInSameLogicalPropertyGroupWithDifferentMappingLogic(
    CSSPropertyID id) const {
  return CSSDirectionAwareResolver::LogicalBorderWidthMapping().Contains(id);
}
    void BorderRightWidth::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetBorderRightWidth(ComputedStyleInitialValues::InitialBorderRightWidth());
}
void BorderRightWidth::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetBorderRightWidth(state.ParentStyle()->BorderRightWidth());
}
void BorderRightWidth::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetBorderRightWidth(StyleBuilderConverter::ConvertBorderWidth(state, value));
}
  // border-start-end-radius
const char* BorderStartEndRadius::GetPropertyName() const {
  return "border-start-end-radius";
}
const AtomicString& BorderStartEndRadius::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("border-start-end-radius"_s));
  return name;
}
const char* BorderStartEndRadius::GetJSPropertyName() const {
  return "borderStartEndRadius";
}
const CSSProperty* BorderStartEndRadius::SurrogateFor(WritingDirectionMode writing_direction) const {
  return &ResolveDirectionAwarePropertyInternal(writing_direction);
}
const CSSProperty& BorderStartEndRadius::ResolveDirectionAwarePropertyInternal(
    WritingDirectionMode writing_direction) const {
  return CSSDirectionAwareResolver::ResolveStartEnd(writing_direction,
      CSSDirectionAwareResolver::PhysicalBorderRadiusMapping());
}
bool BorderStartEndRadius::IsInSameLogicalPropertyGroupWithDifferentMappingLogic(
    CSSPropertyID id) const {
  return CSSDirectionAwareResolver::PhysicalBorderRadiusMapping().Contains(id);
}
  // border-start-start-radius
const char* BorderStartStartRadius::GetPropertyName() const {
  return "border-start-start-radius";
}
const AtomicString& BorderStartStartRadius::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("border-start-start-radius"_s));
  return name;
}
const char* BorderStartStartRadius::GetJSPropertyName() const {
  return "borderStartStartRadius";
}
const CSSProperty* BorderStartStartRadius::SurrogateFor(WritingDirectionMode writing_direction) const {
  return &ResolveDirectionAwarePropertyInternal(writing_direction);
}
const CSSProperty& BorderStartStartRadius::ResolveDirectionAwarePropertyInternal(
    WritingDirectionMode writing_direction) const {
  return CSSDirectionAwareResolver::ResolveStartStart(writing_direction,
      CSSDirectionAwareResolver::PhysicalBorderRadiusMapping());
}
bool BorderStartStartRadius::IsInSameLogicalPropertyGroupWithDifferentMappingLogic(
    CSSPropertyID id) const {
  return CSSDirectionAwareResolver::PhysicalBorderRadiusMapping().Contains(id);
}
  // border-top-color
const char* BorderTopColor::GetPropertyName() const {
  return "border-top-color";
}
const AtomicString& BorderTopColor::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("border-top-color"_s));
  return name;
}
const char* BorderTopColor::GetJSPropertyName() const {
  return "borderTopColor";
}
bool BorderTopColor::IsInSameLogicalPropertyGroupWithDifferentMappingLogic(
    CSSPropertyID id) const {
  return CSSDirectionAwareResolver::LogicalBorderColorMapping().Contains(id);
}
    void BorderTopColor::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetBorderTopColor(ComputedStyleInitialValues::InitialBorderTopColor());
}
void BorderTopColor::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetBorderTopColor(state.ParentStyle()->BorderTopColor());
}
void BorderTopColor::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetBorderTopColor(StyleBuilderConverter::ConvertStyleColor(state, value, false));
}
  // border-top-left-radius
const char* BorderTopLeftRadius::GetPropertyName() const {
  return "border-top-left-radius";
}
const AtomicString& BorderTopLeftRadius::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("border-top-left-radius"_s));
  return name;
}
const char* BorderTopLeftRadius::GetJSPropertyName() const {
  return "borderTopLeftRadius";
}
bool BorderTopLeftRadius::IsInSameLogicalPropertyGroupWithDifferentMappingLogic(
    CSSPropertyID id) const {
  return CSSDirectionAwareResolver::LogicalBorderRadiusMapping().Contains(id);
}
    void BorderTopLeftRadius::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetBorderTopLeftRadius(ComputedStyleInitialValues::InitialBorderTopLeftRadius());
}
void BorderTopLeftRadius::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetBorderTopLeftRadius(state.ParentStyle()->BorderTopLeftRadius());
}
void BorderTopLeftRadius::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetBorderTopLeftRadius(StyleBuilderConverter::ConvertRadius(state, value));
}
  // border-top-right-radius
const char* BorderTopRightRadius::GetPropertyName() const {
  return "border-top-right-radius";
}
const AtomicString& BorderTopRightRadius::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("border-top-right-radius"_s));
  return name;
}
const char* BorderTopRightRadius::GetJSPropertyName() const {
  return "borderTopRightRadius";
}
bool BorderTopRightRadius::IsInSameLogicalPropertyGroupWithDifferentMappingLogic(
    CSSPropertyID id) const {
  return CSSDirectionAwareResolver::LogicalBorderRadiusMapping().Contains(id);
}
    void BorderTopRightRadius::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetBorderTopRightRadius(ComputedStyleInitialValues::InitialBorderTopRightRadius());
}
void BorderTopRightRadius::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetBorderTopRightRadius(state.ParentStyle()->BorderTopRightRadius());
}
void BorderTopRightRadius::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetBorderTopRightRadius(StyleBuilderConverter::ConvertRadius(state, value));
}
  // border-top-style
const char* BorderTopStyle::GetPropertyName() const {
  return "border-top-style";
}
const AtomicString& BorderTopStyle::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("border-top-style"_s));
  return name;
}
const char* BorderTopStyle::GetJSPropertyName() const {
  return "borderTopStyle";
}
bool BorderTopStyle::IsInSameLogicalPropertyGroupWithDifferentMappingLogic(
    CSSPropertyID id) const {
  return CSSDirectionAwareResolver::LogicalBorderStyleMapping().Contains(id);
}
    void BorderTopStyle::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetBorderTopStyle(ComputedStyleInitialValues::InitialBorderTopStyle());
}
void BorderTopStyle::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetBorderTopStyle(state.ParentStyle()->BorderTopStyle());
}
void BorderTopStyle::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetBorderTopStyle(To<CSSIdentifierValue>(value).ConvertTo<webf::EBorderStyle>());
}
  // border-top-width
const char* BorderTopWidth::GetPropertyName() const {
  return "border-top-width";
}
const AtomicString& BorderTopWidth::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("border-top-width"_s));
  return name;
}
const char* BorderTopWidth::GetJSPropertyName() const {
  return "borderTopWidth";
}
bool BorderTopWidth::IsInSameLogicalPropertyGroupWithDifferentMappingLogic(
    CSSPropertyID id) const {
  return CSSDirectionAwareResolver::LogicalBorderWidthMapping().Contains(id);
}
    void BorderTopWidth::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetBorderTopWidth(ComputedStyleInitialValues::InitialBorderTopWidth());
}
void BorderTopWidth::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetBorderTopWidth(state.ParentStyle()->BorderTopWidth());
}
void BorderTopWidth::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetBorderTopWidth(StyleBuilderConverter::ConvertBorderWidth(state, value));
}
  // bottom
const char* Bottom::GetPropertyName() const {
  return "bottom";
}
const AtomicString& Bottom::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("bottom"_s));
  return name;
}
const char* Bottom::GetJSPropertyName() const {
  return "bottom";
}
bool Bottom::IsInSameLogicalPropertyGroupWithDifferentMappingLogic(
    CSSPropertyID id) const {
  return CSSDirectionAwareResolver::LogicalInsetMapping().Contains(id);
}
    void Bottom::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetBottom(ComputedStyleInitialValues::InitialBottom());
}
void Bottom::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetBottom(state.ParentStyle()->Bottom());
}
void Bottom::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetBottom(StyleBuilderConverter::ConvertLengthOrAuto(state, value));
}
  // box-decoration-break
const char* BoxDecorationBreak::GetPropertyName() const {
  return "box-decoration-break";
}
const AtomicString& BoxDecorationBreak::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("box-decoration-break"_s));
  return name;
}
const char* BoxDecorationBreak::GetJSPropertyName() const {
  return "boxDecorationBreak";
}
    void BoxDecorationBreak::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetBoxDecorationBreak(ComputedStyleInitialValues::InitialBoxDecorationBreak());
}
void BoxDecorationBreak::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetBoxDecorationBreak(state.ParentStyle()->BoxDecorationBreak());
}
void BoxDecorationBreak::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetBoxDecorationBreak(To<CSSIdentifierValue>(value).ConvertTo<webf::EBoxDecorationBreak>());
}
  // box-shadow
const char* BoxShadow::GetPropertyName() const {
  return "box-shadow";
}
const AtomicString& BoxShadow::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("box-shadow"_s));
  return name;
}
const char* BoxShadow::GetJSPropertyName() const {
  return "boxShadow";
}
    void BoxShadow::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetBoxShadow(ComputedStyleInitialValues::InitialBoxShadow());
}
void BoxShadow::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetBoxShadow(state.ParentStyle()->BoxShadow());
}
void BoxShadow::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetBoxShadow(StyleBuilderConverter::ConvertShadowList(state, value));
}
  // box-sizing
const char* BoxSizing::GetPropertyName() const {
  return "box-sizing";
}
const AtomicString& BoxSizing::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("box-sizing"_s));
  return name;
}
const char* BoxSizing::GetJSPropertyName() const {
  return "boxSizing";
}
    void BoxSizing::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetBoxSizing(ComputedStyleInitialValues::InitialBoxSizing());
}
void BoxSizing::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetBoxSizing(state.ParentStyle()->BoxSizing());
}
void BoxSizing::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetBoxSizing(To<CSSIdentifierValue>(value).ConvertTo<webf::EBoxSizing>());
}
  // break-after
const char* BreakAfter::GetPropertyName() const {
  return "break-after";
}
const AtomicString& BreakAfter::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("break-after"_s));
  return name;
}
const char* BreakAfter::GetJSPropertyName() const {
  return "breakAfter";
}
    void BreakAfter::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetBreakAfter(ComputedStyleInitialValues::InitialBreakAfter());
}
void BreakAfter::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetBreakAfter(state.ParentStyle()->BreakAfter());
}
void BreakAfter::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetBreakAfter(To<CSSIdentifierValue>(value).ConvertTo<webf::EBreakBetween>());
}
  // break-before
const char* BreakBefore::GetPropertyName() const {
  return "break-before";
}
const AtomicString& BreakBefore::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("break-before"_s));
  return name;
}
const char* BreakBefore::GetJSPropertyName() const {
  return "breakBefore";
}
    void BreakBefore::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetBreakBefore(ComputedStyleInitialValues::InitialBreakBefore());
}
void BreakBefore::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetBreakBefore(state.ParentStyle()->BreakBefore());
}
void BreakBefore::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetBreakBefore(To<CSSIdentifierValue>(value).ConvertTo<webf::EBreakBetween>());
}
  // break-inside
const char* BreakInside::GetPropertyName() const {
  return "break-inside";
}
const AtomicString& BreakInside::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("break-inside"_s));
  return name;
}
const char* BreakInside::GetJSPropertyName() const {
  return "breakInside";
}
    void BreakInside::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetBreakInside(ComputedStyleInitialValues::InitialBreakInside());
}
void BreakInside::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetBreakInside(state.ParentStyle()->BreakInside());
}
void BreakInside::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetBreakInside(To<CSSIdentifierValue>(value).ConvertTo<webf::EBreakInside>());
}
  // buffered-rendering
const char* BufferedRendering::GetPropertyName() const {
  return "buffered-rendering";
}
const AtomicString& BufferedRendering::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("buffered-rendering"_s));
  return name;
}
const char* BufferedRendering::GetJSPropertyName() const {
  return "bufferedRendering";
}
    void BufferedRendering::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetBufferedRendering(ComputedStyleInitialValues::InitialBufferedRendering());
}
void BufferedRendering::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetBufferedRendering(state.ParentStyle()->BufferedRendering());
}
void BufferedRendering::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetBufferedRendering(To<CSSIdentifierValue>(value).ConvertTo<webf::EBufferedRendering>());
}
  // caption-side
const char* CaptionSide::GetPropertyName() const {
  return "caption-side";
}
const AtomicString& CaptionSide::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("caption-side"_s));
  return name;
}
const char* CaptionSide::GetJSPropertyName() const {
  return "captionSide";
}
    void CaptionSide::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetCaptionSide(ComputedStyleInitialValues::InitialCaptionSide());
state.StyleBuilder().SetCaptionSideIsInherited(false);
}
void CaptionSide::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetCaptionSide(state.ParentStyle()->CaptionSide());
state.StyleBuilder().SetCaptionSideIsInherited(true);
}
void CaptionSide::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetCaptionSide(To<CSSIdentifierValue>(value).ConvertTo<webf::ECaptionSide>());
state.StyleBuilder().SetCaptionSideIsInherited(false);
}
  // caret-color
const char* CaretColor::GetPropertyName() const {
  return "caret-color";
}
const AtomicString& CaretColor::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("caret-color"_s));
  return name;
}
const char* CaretColor::GetJSPropertyName() const {
  return "caretColor";
}
    void CaretColor::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetCaretColor(ComputedStyleInitialValues::InitialCaretColor());
}
void CaretColor::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetCaretColor(state.ParentStyle()->CaretColor());
}
void CaretColor::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetCaretColor(StyleBuilderConverter::ConvertStyleAutoColor(state, value));
}
  // clear
const char* Clear::GetPropertyName() const {
  return "clear";
}
const AtomicString& Clear::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("clear"_s));
  return name;
}
const char* Clear::GetJSPropertyName() const {
  return "clear";
}
    void Clear::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetClear(ComputedStyleInitialValues::InitialClear());
}
void Clear::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetClear(state.ParentStyle()->Clear());
}
void Clear::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetClear(To<CSSIdentifierValue>(value).ConvertTo<webf::EClear>());
}
  // clip
const char* Clip::GetPropertyName() const {
  return "clip";
}
const AtomicString& Clip::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("clip"_s));
  return name;
}
const char* Clip::GetJSPropertyName() const {
  return "clip";
}
    void Clip::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetHasAutoClip();
}
void Clip::ApplyInherit(StyleResolverState& state) const {
  if (state.ParentStyle()->HasAutoClip())
    state.StyleBuilder().SetHasAutoClip();
  else
    state.StyleBuilder().SetClip(state.ParentStyle()->Clip());
}
void Clip::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  auto* identifier_value = DynamicTo<CSSIdentifierValue>(value);
  if (identifier_value && identifier_value->GetValueID() == CSSValueID::kAuto)
    state.StyleBuilder().SetHasAutoClip();
  else
    state.StyleBuilder().SetClip(StyleBuilderConverter::ConvertClip(state, value));
}
  // clip-path
const char* ClipPath::GetPropertyName() const {
  return "clip-path";
}
const AtomicString& ClipPath::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("clip-path"_s));
  return name;
}
const char* ClipPath::GetJSPropertyName() const {
  return "clipPath";
}
    void ClipPath::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetClipPath(ComputedStyleInitialValues::InitialClipPath());
}
void ClipPath::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetClipPath(state.ParentStyle()->ClipPath());
}
void ClipPath::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetClipPath(StyleBuilderConverter::ConvertClipPath(state, value));
}
  // clip-rule
const char* ClipRule::GetPropertyName() const {
  return "clip-rule";
}
const AtomicString& ClipRule::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("clip-rule"_s));
  return name;
}
const char* ClipRule::GetJSPropertyName() const {
  return "clipRule";
}
    void ClipRule::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetClipRule(ComputedStyleInitialValues::InitialClipRule());
}
void ClipRule::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetClipRule(state.ParentStyle()->ClipRule());
}
void ClipRule::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetClipRule(To<CSSIdentifierValue>(value).ConvertTo<webf::WindRule>());
}
  // color-interpolation
const char* ColorInterpolation::GetPropertyName() const {
  return "color-interpolation";
}
const AtomicString& ColorInterpolation::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("color-interpolation"_s));
  return name;
}
const char* ColorInterpolation::GetJSPropertyName() const {
  return "colorInterpolation";
}
    void ColorInterpolation::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetColorInterpolation(ComputedStyleInitialValues::InitialColorInterpolation());
}
void ColorInterpolation::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetColorInterpolation(state.ParentStyle()->ColorInterpolation());
}
void ColorInterpolation::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetColorInterpolation(To<CSSIdentifierValue>(value).ConvertTo<webf::EColorInterpolation>());
}
  // color-interpolation-filters
const char* ColorInterpolationFilters::GetPropertyName() const {
  return "color-interpolation-filters";
}
const AtomicString& ColorInterpolationFilters::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("color-interpolation-filters"_s));
  return name;
}
const char* ColorInterpolationFilters::GetJSPropertyName() const {
  return "colorInterpolationFilters";
}
    void ColorInterpolationFilters::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetColorInterpolationFilters(ComputedStyleInitialValues::InitialColorInterpolationFilters());
}
void ColorInterpolationFilters::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetColorInterpolationFilters(state.ParentStyle()->ColorInterpolationFilters());
}
void ColorInterpolationFilters::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetColorInterpolationFilters(To<CSSIdentifierValue>(value).ConvertTo<webf::EColorInterpolation>());
}
  // color-rendering
const char* ColorRendering::GetPropertyName() const {
  return "color-rendering";
}
const AtomicString& ColorRendering::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("color-rendering"_s));
  return name;
}
const char* ColorRendering::GetJSPropertyName() const {
  return "colorRendering";
}
    void ColorRendering::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetColorRendering(ComputedStyleInitialValues::InitialColorRendering());
}
void ColorRendering::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetColorRendering(state.ParentStyle()->ColorRendering());
}
void ColorRendering::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetColorRendering(To<CSSIdentifierValue>(value).ConvertTo<webf::EColorRendering>());
}
  // column-count
const char* ColumnCount::GetPropertyName() const {
  return "column-count";
}
const AtomicString& ColumnCount::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("column-count"_s));
  return name;
}
const char* ColumnCount::GetJSPropertyName() const {
  return "columnCount";
}
    void ColumnCount::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetHasAutoColumnCount();
}
void ColumnCount::ApplyInherit(StyleResolverState& state) const {
  if (state.ParentStyle()->HasAutoColumnCount())
    state.StyleBuilder().SetHasAutoColumnCount();
  else
    state.StyleBuilder().SetColumnCount(state.ParentStyle()->ColumnCount());
}
void ColumnCount::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  auto* identifier_value = DynamicTo<CSSIdentifierValue>(value);
  if (identifier_value && identifier_value->GetValueID() == CSSValueID::kAuto)
    state.StyleBuilder().SetHasAutoColumnCount();
  else
    state.StyleBuilder().SetColumnCount(To<CSSPrimitiveValue>(value).ConvertTo<unsigned short>(state.CssToLengthConversionData()));
}
  // column-fill
const char* ColumnFill::GetPropertyName() const {
  return "column-fill";
}
const AtomicString& ColumnFill::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("column-fill"_s));
  return name;
}
const char* ColumnFill::GetJSPropertyName() const {
  return "columnFill";
}
    void ColumnFill::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetColumnFill(ComputedStyleInitialValues::InitialColumnFill());
}
void ColumnFill::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetColumnFill(state.ParentStyle()->GetColumnFill());
}
void ColumnFill::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetColumnFill(To<CSSIdentifierValue>(value).ConvertTo<webf::EColumnFill>());
}
  // column-gap
const char* ColumnGap::GetPropertyName() const {
  return "column-gap";
}
const AtomicString& ColumnGap::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("column-gap"_s));
  return name;
}
const char* ColumnGap::GetJSPropertyName() const {
  return "columnGap";
}
    void ColumnGap::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetColumnGap(ComputedStyleInitialValues::InitialColumnGap());
}
void ColumnGap::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetColumnGap(state.ParentStyle()->ColumnGap());
}
void ColumnGap::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetColumnGap(StyleBuilderConverter::ConvertGapLength(state, value));
}
  // column-rule-color
const char* ColumnRuleColor::GetPropertyName() const {
  return "column-rule-color";
}
const AtomicString& ColumnRuleColor::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("column-rule-color"_s));
  return name;
}
const char* ColumnRuleColor::GetJSPropertyName() const {
  return "columnRuleColor";
}
    void ColumnRuleColor::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetColumnRuleColor(ComputedStyleInitialValues::InitialColumnRuleColor());
}
void ColumnRuleColor::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetColumnRuleColor(state.ParentStyle()->ColumnRuleColor());
}
void ColumnRuleColor::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetColumnRuleColor(StyleBuilderConverter::ConvertStyleColor(state, value, false));
}
  // column-rule-style
const char* ColumnRuleStyle::GetPropertyName() const {
  return "column-rule-style";
}
const AtomicString& ColumnRuleStyle::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("column-rule-style"_s));
  return name;
}
const char* ColumnRuleStyle::GetJSPropertyName() const {
  return "columnRuleStyle";
}
    void ColumnRuleStyle::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetColumnRuleStyle(ComputedStyleInitialValues::InitialColumnRuleStyle());
}
void ColumnRuleStyle::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetColumnRuleStyle(state.ParentStyle()->ColumnRuleStyle());
}
void ColumnRuleStyle::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetColumnRuleStyle(To<CSSIdentifierValue>(value).ConvertTo<webf::EBorderStyle>());
}
  // column-rule-width
const char* ColumnRuleWidth::GetPropertyName() const {
  return "column-rule-width";
}
const AtomicString& ColumnRuleWidth::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("column-rule-width"_s));
  return name;
}
const char* ColumnRuleWidth::GetJSPropertyName() const {
  return "columnRuleWidth";
}
    void ColumnRuleWidth::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetColumnRuleWidth(ComputedStyleInitialValues::InitialColumnRuleWidth());
}
void ColumnRuleWidth::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetColumnRuleWidth(state.ParentStyle()->ColumnRuleWidth());
}
void ColumnRuleWidth::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetColumnRuleWidth(StyleBuilderConverter::ConvertColumnRuleWidth(state, value));
}
  // column-span
const char* ColumnSpan::GetPropertyName() const {
  return "column-span";
}
const AtomicString& ColumnSpan::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("column-span"_s));
  return name;
}
const char* ColumnSpan::GetJSPropertyName() const {
  return "columnSpan";
}
    void ColumnSpan::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetColumnSpan(ComputedStyleInitialValues::InitialColumnSpan());
}
void ColumnSpan::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetColumnSpan(state.ParentStyle()->GetColumnSpan());
}
void ColumnSpan::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetColumnSpan(To<CSSIdentifierValue>(value).ConvertTo<webf::EColumnSpan>());
}
  // column-width
const char* ColumnWidth::GetPropertyName() const {
  return "column-width";
}
const AtomicString& ColumnWidth::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("column-width"_s));
  return name;
}
const char* ColumnWidth::GetJSPropertyName() const {
  return "columnWidth";
}
    void ColumnWidth::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetHasAutoColumnWidth();
}
void ColumnWidth::ApplyInherit(StyleResolverState& state) const {
  if (state.ParentStyle()->HasAutoColumnWidth())
    state.StyleBuilder().SetHasAutoColumnWidth();
  else
    state.StyleBuilder().SetColumnWidth(state.ParentStyle()->ColumnWidth());
}
void ColumnWidth::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  auto* identifier_value = DynamicTo<CSSIdentifierValue>(value);
  if (identifier_value && identifier_value->GetValueID() == CSSValueID::kAuto)
    state.StyleBuilder().SetHasAutoColumnWidth();
  else
    state.StyleBuilder().SetColumnWidth(StyleBuilderConverter::ConvertComputedLength<float>(state, value));
}
  // contain
const char* Contain::GetPropertyName() const {
  return "contain";
}
const AtomicString& Contain::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("contain"_s));
  return name;
}
const char* Contain::GetJSPropertyName() const {
  return "contain";
}
    void Contain::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetContain(ComputedStyleInitialValues::InitialContain());
}
void Contain::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetContain(state.ParentStyle()->Contain());
}
void Contain::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetContain(StyleBuilderConverter::ConvertFlags<Containment>(state, value));
}
  // contain-intrinsic-height
const char* ContainIntrinsicHeight::GetPropertyName() const {
  return "contain-intrinsic-height";
}
const AtomicString& ContainIntrinsicHeight::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("contain-intrinsic-height"_s));
  return name;
}
const char* ContainIntrinsicHeight::GetJSPropertyName() const {
  return "containIntrinsicHeight";
}
    void ContainIntrinsicHeight::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetContainIntrinsicHeight(ComputedStyleInitialValues::InitialContainIntrinsicHeight());
}
void ContainIntrinsicHeight::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetContainIntrinsicHeight(state.ParentStyle()->ContainIntrinsicHeight());
}
void ContainIntrinsicHeight::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetContainIntrinsicHeight(StyleBuilderConverter::ConvertIntrinsicDimension(state, value));
}
  // contain-intrinsic-width
const char* ContainIntrinsicWidth::GetPropertyName() const {
  return "contain-intrinsic-width";
}
const AtomicString& ContainIntrinsicWidth::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("contain-intrinsic-width"_s));
  return name;
}
const char* ContainIntrinsicWidth::GetJSPropertyName() const {
  return "containIntrinsicWidth";
}
    void ContainIntrinsicWidth::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetContainIntrinsicWidth(ComputedStyleInitialValues::InitialContainIntrinsicWidth());
}
void ContainIntrinsicWidth::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetContainIntrinsicWidth(state.ParentStyle()->ContainIntrinsicWidth());
}
void ContainIntrinsicWidth::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetContainIntrinsicWidth(StyleBuilderConverter::ConvertIntrinsicDimension(state, value));
}
  // container-name
const char* ContainerName::GetPropertyName() const {
  return "container-name";
}
const AtomicString& ContainerName::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("container-name"_s));
  return name;
}
const char* ContainerName::GetJSPropertyName() const {
  return "containerName";
}
    void ContainerName::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetContainerName(ComputedStyleInitialValues::InitialContainerName());
}
void ContainerName::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetContainerName(state.ParentStyle()->ContainerName());
}
void ContainerName::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetContainerName(StyleBuilderConverter::ConvertContainerName(state, value));
}
  // container-type
const char* ContainerType::GetPropertyName() const {
  return "container-type";
}
const AtomicString& ContainerType::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("container-type"_s));
  return name;
}
const char* ContainerType::GetJSPropertyName() const {
  return "containerType";
}
    void ContainerType::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetContainerType(ComputedStyleInitialValues::InitialContainerType());
}
void ContainerType::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetContainerType(state.ParentStyle()->ContainerType());
}
void ContainerType::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetContainerType(StyleBuilderConverter::ConvertFlags<EContainerType, CSSValueID::kNormal>(state, value));
}
  // content
const char* Content::GetPropertyName() const {
  return "content";
}
const AtomicString& Content::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("content"_s));
  return name;
}
const char* Content::GetJSPropertyName() const {
  return "content";
}
  // content-visibility
const char* ContentVisibility::GetPropertyName() const {
  return "content-visibility";
}
const AtomicString& ContentVisibility::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("content-visibility"_s));
  return name;
}
const char* ContentVisibility::GetJSPropertyName() const {
  return "contentVisibility";
}
    void ContentVisibility::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetContentVisibility(ComputedStyleInitialValues::InitialContentVisibility());
}
void ContentVisibility::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetContentVisibility(state.ParentStyle()->ContentVisibility());
}
void ContentVisibility::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetContentVisibility(To<CSSIdentifierValue>(value).ConvertTo<webf::EContentVisibility>());
}
  // counter-increment
const char* CounterIncrement::GetPropertyName() const {
  return "counter-increment";
}
const AtomicString& CounterIncrement::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("counter-increment"_s));
  return name;
}
const char* CounterIncrement::GetJSPropertyName() const {
  return "counterIncrement";
}
  // counter-reset
const char* CounterReset::GetPropertyName() const {
  return "counter-reset";
}
const AtomicString& CounterReset::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("counter-reset"_s));
  return name;
}
const char* CounterReset::GetJSPropertyName() const {
  return "counterReset";
}
  // descent-override
const char* DescentOverride::GetPropertyName() const {
  return "descent-override";
}
const AtomicString& DescentOverride::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("descent-override"_s));
  return name;
}
const char* DescentOverride::GetJSPropertyName() const {
  return "descentOverride";
}
  // display
const char* Display::GetPropertyName() const {
  return "display";
}
const AtomicString& Display::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("display"_s));
  return name;
}
const char* Display::GetJSPropertyName() const {
  return "display";
}
  // dominant-baseline
const char* DominantBaseline::GetPropertyName() const {
  return "dominant-baseline";
}
const AtomicString& DominantBaseline::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("dominant-baseline"_s));
  return name;
}
const char* DominantBaseline::GetJSPropertyName() const {
  return "dominantBaseline";
}
    void DominantBaseline::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetDominantBaseline(ComputedStyleInitialValues::InitialDominantBaseline());
}
void DominantBaseline::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetDominantBaseline(state.ParentStyle()->DominantBaseline());
}
void DominantBaseline::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetDominantBaseline(To<CSSIdentifierValue>(value).ConvertTo<webf::EDominantBaseline>());
}
  // empty-cells
const char* EmptyCells::GetPropertyName() const {
  return "empty-cells";
}
const AtomicString& EmptyCells::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("empty-cells"_s));
  return name;
}
const char* EmptyCells::GetJSPropertyName() const {
  return "emptyCells";
}
    void EmptyCells::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetEmptyCells(ComputedStyleInitialValues::InitialEmptyCells());
state.StyleBuilder().SetEmptyCellsIsInherited(false);
}
void EmptyCells::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetEmptyCells(state.ParentStyle()->EmptyCells());
state.StyleBuilder().SetEmptyCellsIsInherited(true);
}
void EmptyCells::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetEmptyCells(To<CSSIdentifierValue>(value).ConvertTo<webf::EEmptyCells>());
state.StyleBuilder().SetEmptyCellsIsInherited(false);
}
  // fallback
const char* Fallback::GetPropertyName() const {
  return "fallback";
}
const AtomicString& Fallback::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("fallback"_s));
  return name;
}
const char* Fallback::GetJSPropertyName() const {
  return "fallback";
}
  // field-sizing
const char* FieldSizing::GetPropertyName() const {
  return "field-sizing";
}
const AtomicString& FieldSizing::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("field-sizing"_s));
  return name;
}
const char* FieldSizing::GetJSPropertyName() const {
  return "fieldSizing";
}
    void FieldSizing::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetFieldSizing(ComputedStyleInitialValues::InitialFieldSizing());
}
void FieldSizing::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetFieldSizing(state.ParentStyle()->FieldSizing());
}
void FieldSizing::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetFieldSizing(To<CSSIdentifierValue>(value).ConvertTo<webf::EFieldSizing>());
}
  // fill-opacity
const char* FillOpacity::GetPropertyName() const {
  return "fill-opacity";
}
const AtomicString& FillOpacity::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("fill-opacity"_s));
  return name;
}
const char* FillOpacity::GetJSPropertyName() const {
  return "fillOpacity";
}
    void FillOpacity::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetFillOpacity(ComputedStyleInitialValues::InitialFillOpacity());
}
void FillOpacity::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetFillOpacity(state.ParentStyle()->FillOpacity());
}
void FillOpacity::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetFillOpacity(StyleBuilderConverter::ConvertAlpha(state, value));
}
  // fill-rule
const char* FillRule::GetPropertyName() const {
  return "fill-rule";
}
const AtomicString& FillRule::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("fill-rule"_s));
  return name;
}
const char* FillRule::GetJSPropertyName() const {
  return "fillRule";
}
    void FillRule::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetFillRule(ComputedStyleInitialValues::InitialFillRule());
}
void FillRule::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetFillRule(state.ParentStyle()->FillRule());
}
void FillRule::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetFillRule(To<CSSIdentifierValue>(value).ConvertTo<webf::WindRule>());
}
  // filter
const char* Filter::GetPropertyName() const {
  return "filter";
}
const AtomicString& Filter::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("filter"_s));
  return name;
}
const char* Filter::GetJSPropertyName() const {
  return "filter";
}
    void Filter::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetFilter(ComputedStyleInitialValues::InitialFilter());
}
void Filter::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetFilter(state.ParentStyle()->Filter());
}
  // flex-basis
const char* FlexBasis::GetPropertyName() const {
  return "flex-basis";
}
const AtomicString& FlexBasis::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("flex-basis"_s));
  return name;
}
const char* FlexBasis::GetJSPropertyName() const {
  return "flexBasis";
}
    void FlexBasis::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetFlexBasis(ComputedStyleInitialValues::InitialFlexBasis());
}
void FlexBasis::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetFlexBasis(state.ParentStyle()->FlexBasis());
}
void FlexBasis::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetFlexBasis(StyleBuilderConverter::ConvertLengthSizing(state, value));
}
  // flex-direction
const char* FlexDirection::GetPropertyName() const {
  return "flex-direction";
}
const AtomicString& FlexDirection::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("flex-direction"_s));
  return name;
}
const char* FlexDirection::GetJSPropertyName() const {
  return "flexDirection";
}
    void FlexDirection::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetFlexDirection(ComputedStyleInitialValues::InitialFlexDirection());
}
void FlexDirection::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetFlexDirection(state.ParentStyle()->FlexDirection());
}
void FlexDirection::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetFlexDirection(To<CSSIdentifierValue>(value).ConvertTo<webf::EFlexDirection>());
}
  // flex-grow
const char* FlexGrow::GetPropertyName() const {
  return "flex-grow";
}
const AtomicString& FlexGrow::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("flex-grow"_s));
  return name;
}
const char* FlexGrow::GetJSPropertyName() const {
  return "flexGrow";
}
    void FlexGrow::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetFlexGrow(ComputedStyleInitialValues::InitialFlexGrow());
}
void FlexGrow::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetFlexGrow(state.ParentStyle()->FlexGrow());
}
void FlexGrow::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetFlexGrow(To<CSSPrimitiveValue>(value).ConvertTo<float>(state.CssToLengthConversionData()));
}
  // flex-shrink
const char* FlexShrink::GetPropertyName() const {
  return "flex-shrink";
}
const AtomicString& FlexShrink::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("flex-shrink"_s));
  return name;
}
const char* FlexShrink::GetJSPropertyName() const {
  return "flexShrink";
}
    void FlexShrink::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetFlexShrink(ComputedStyleInitialValues::InitialFlexShrink());
}
void FlexShrink::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetFlexShrink(state.ParentStyle()->FlexShrink());
}
void FlexShrink::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetFlexShrink(To<CSSPrimitiveValue>(value).ConvertTo<float>(state.CssToLengthConversionData()));
}
  // flex-wrap
const char* FlexWrap::GetPropertyName() const {
  return "flex-wrap";
}
const AtomicString& FlexWrap::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("flex-wrap"_s));
  return name;
}
const char* FlexWrap::GetJSPropertyName() const {
  return "flexWrap";
}
    void FlexWrap::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetFlexWrap(ComputedStyleInitialValues::InitialFlexWrap());
}
void FlexWrap::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetFlexWrap(state.ParentStyle()->FlexWrap());
}
void FlexWrap::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetFlexWrap(To<CSSIdentifierValue>(value).ConvertTo<webf::EFlexWrap>());
}
  // float
const char* Float::GetPropertyName() const {
  return "float";
}
const AtomicString& Float::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("float"_s));
  return name;
}
const char* Float::GetJSPropertyName() const {
  return "float";
}
    void Float::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetFloating(ComputedStyleInitialValues::InitialFloating());
}
void Float::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetFloating(state.ParentStyle()->Floating());
}
void Float::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetFloating(To<CSSIdentifierValue>(value).ConvertTo<webf::EFloat>());
}
  // flood-color
const char* FloodColor::GetPropertyName() const {
  return "flood-color";
}
const AtomicString& FloodColor::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("flood-color"_s));
  return name;
}
const char* FloodColor::GetJSPropertyName() const {
  return "floodColor";
}
    void FloodColor::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetFloodColor(ComputedStyleInitialValues::InitialFloodColor());
}
void FloodColor::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetFloodColor(state.ParentStyle()->FloodColor());
}
void FloodColor::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetFloodColor(StyleBuilderConverter::ConvertStyleColor(state, value, false));
}
  // flood-opacity
const char* FloodOpacity::GetPropertyName() const {
  return "flood-opacity";
}
const AtomicString& FloodOpacity::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("flood-opacity"_s));
  return name;
}
const char* FloodOpacity::GetJSPropertyName() const {
  return "floodOpacity";
}
    void FloodOpacity::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetFloodOpacity(ComputedStyleInitialValues::InitialFloodOpacity());
}
void FloodOpacity::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetFloodOpacity(state.ParentStyle()->FloodOpacity());
}
void FloodOpacity::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetFloodOpacity(StyleBuilderConverter::ConvertAlpha(state, value));
}
  // font-display
const char* FontDisplay::GetPropertyName() const {
  return "font-display";
}
const AtomicString& FontDisplay::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("font-display"_s));
  return name;
}
const char* FontDisplay::GetJSPropertyName() const {
  return "fontDisplay";
}
  // grid-auto-columns
const char* GridAutoColumns::GetPropertyName() const {
  return "grid-auto-columns";
}
const AtomicString& GridAutoColumns::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("grid-auto-columns"_s));
  return name;
}
const char* GridAutoColumns::GetJSPropertyName() const {
  return "gridAutoColumns";
}
    void GridAutoColumns::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetGridAutoColumns(ComputedStyleInitialValues::InitialGridAutoColumns());
}
void GridAutoColumns::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetGridAutoColumns(state.ParentStyle()->GridAutoColumns());
}
void GridAutoColumns::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetGridAutoColumns(StyleBuilderConverter::ConvertGridTrackSizeList(state, value));
}
  // grid-auto-flow
const char* GridAutoFlow::GetPropertyName() const {
  return "grid-auto-flow";
}
const AtomicString& GridAutoFlow::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("grid-auto-flow"_s));
  return name;
}
const char* GridAutoFlow::GetJSPropertyName() const {
  return "gridAutoFlow";
}
    void GridAutoFlow::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetGridAutoFlow(ComputedStyleInitialValues::InitialGridAutoFlow());
}
void GridAutoFlow::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetGridAutoFlow(state.ParentStyle()->GetGridAutoFlow());
}
void GridAutoFlow::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetGridAutoFlow(StyleBuilderConverter::ConvertGridAutoFlow(state, value));
}
  // grid-auto-rows
const char* GridAutoRows::GetPropertyName() const {
  return "grid-auto-rows";
}
const AtomicString& GridAutoRows::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("grid-auto-rows"_s));
  return name;
}
const char* GridAutoRows::GetJSPropertyName() const {
  return "gridAutoRows";
}
    void GridAutoRows::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetGridAutoRows(ComputedStyleInitialValues::InitialGridAutoRows());
}
void GridAutoRows::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetGridAutoRows(state.ParentStyle()->GridAutoRows());
}
void GridAutoRows::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetGridAutoRows(StyleBuilderConverter::ConvertGridTrackSizeList(state, value));
}
  // grid-column-end
const char* GridColumnEnd::GetPropertyName() const {
  return "grid-column-end";
}
const AtomicString& GridColumnEnd::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("grid-column-end"_s));
  return name;
}
const char* GridColumnEnd::GetJSPropertyName() const {
  return "gridColumnEnd";
}
    void GridColumnEnd::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetGridColumnEnd(ComputedStyleInitialValues::InitialGridColumnEnd());
}
void GridColumnEnd::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetGridColumnEnd(state.ParentStyle()->GridColumnEnd());
}
void GridColumnEnd::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetGridColumnEnd(StyleBuilderConverter::ConvertGridPosition(state, value));
}
  // grid-column-start
const char* GridColumnStart::GetPropertyName() const {
  return "grid-column-start";
}
const AtomicString& GridColumnStart::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("grid-column-start"_s));
  return name;
}
const char* GridColumnStart::GetJSPropertyName() const {
  return "gridColumnStart";
}
    void GridColumnStart::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetGridColumnStart(ComputedStyleInitialValues::InitialGridColumnStart());
}
void GridColumnStart::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetGridColumnStart(state.ParentStyle()->GridColumnStart());
}
void GridColumnStart::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetGridColumnStart(StyleBuilderConverter::ConvertGridPosition(state, value));
}
  // grid-row-end
const char* GridRowEnd::GetPropertyName() const {
  return "grid-row-end";
}
const AtomicString& GridRowEnd::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("grid-row-end"_s));
  return name;
}
const char* GridRowEnd::GetJSPropertyName() const {
  return "gridRowEnd";
}
    void GridRowEnd::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetGridRowEnd(ComputedStyleInitialValues::InitialGridRowEnd());
}
void GridRowEnd::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetGridRowEnd(state.ParentStyle()->GridRowEnd());
}
void GridRowEnd::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetGridRowEnd(StyleBuilderConverter::ConvertGridPosition(state, value));
}
  // grid-row-start
const char* GridRowStart::GetPropertyName() const {
  return "grid-row-start";
}
const AtomicString& GridRowStart::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("grid-row-start"_s));
  return name;
}
const char* GridRowStart::GetJSPropertyName() const {
  return "gridRowStart";
}
    void GridRowStart::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetGridRowStart(ComputedStyleInitialValues::InitialGridRowStart());
}
void GridRowStart::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetGridRowStart(state.ParentStyle()->GridRowStart());
}
void GridRowStart::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetGridRowStart(StyleBuilderConverter::ConvertGridPosition(state, value));
}
  // grid-template-areas
const char* GridTemplateAreas::GetPropertyName() const {
  return "grid-template-areas";
}
const AtomicString& GridTemplateAreas::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("grid-template-areas"_s));
  return name;
}
const char* GridTemplateAreas::GetJSPropertyName() const {
  return "gridTemplateAreas";
}
    void GridTemplateAreas::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetGridTemplateAreas(ComputedStyleInitialValues::InitialGridTemplateAreas());
}
void GridTemplateAreas::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetGridTemplateAreas(state.ParentStyle()->GridTemplateAreas());
}
void GridTemplateAreas::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetGridTemplateAreas(StyleBuilderConverter::ConvertGridTemplateAreas(state, value));
}
  // grid-template-columns
const char* GridTemplateColumns::GetPropertyName() const {
  return "grid-template-columns";
}
const AtomicString& GridTemplateColumns::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("grid-template-columns"_s));
  return name;
}
const char* GridTemplateColumns::GetJSPropertyName() const {
  return "gridTemplateColumns";
}
    void GridTemplateColumns::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetGridTemplateColumns(ComputedStyleInitialValues::InitialGridTemplateColumns());
}
void GridTemplateColumns::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetGridTemplateColumns(state.ParentStyle()->GridTemplateColumns());
}
void GridTemplateColumns::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  ComputedGridTrackList computed_grid_track_list;
  StyleBuilderConverter::ConvertGridTrackList(value, computed_grid_track_list, state);
  state.StyleBuilder().SetGridTemplateColumns(computed_grid_track_list);
}
  // grid-template-rows
const char* GridTemplateRows::GetPropertyName() const {
  return "grid-template-rows";
}
const AtomicString& GridTemplateRows::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("grid-template-rows"_s));
  return name;
}
const char* GridTemplateRows::GetJSPropertyName() const {
  return "gridTemplateRows";
}
    void GridTemplateRows::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetGridTemplateRows(ComputedStyleInitialValues::InitialGridTemplateRows());
}
void GridTemplateRows::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetGridTemplateRows(state.ParentStyle()->GridTemplateRows());
}
void GridTemplateRows::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  ComputedGridTrackList computed_grid_track_list;
  StyleBuilderConverter::ConvertGridTrackList(value, computed_grid_track_list, state);
  state.StyleBuilder().SetGridTemplateRows(computed_grid_track_list);
}
  // height
const char* Height::GetPropertyName() const {
  return "height";
}
const AtomicString& Height::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("height"_s));
  return name;
}
const char* Height::GetJSPropertyName() const {
  return "height";
}
bool Height::IsInSameLogicalPropertyGroupWithDifferentMappingLogic(
    CSSPropertyID id) const {
  return CSSDirectionAwareResolver::LogicalSizeMapping().Contains(id);
}
    void Height::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetHeight(ComputedStyleInitialValues::InitialHeight());
}
void Height::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetHeight(state.ParentStyle()->Height());
}
void Height::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetHeight(StyleBuilderConverter::ConvertLengthSizing(state, value));
}
  // image-orientation
const char* ImageOrientation::GetPropertyName() const {
  return "image-orientation";
}
const AtomicString& ImageOrientation::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("image-orientation"_s));
  return name;
}
const char* ImageOrientation::GetJSPropertyName() const {
  return "imageOrientation";
}
    void ImageOrientation::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetImageOrientation(ComputedStyleInitialValues::InitialImageOrientation());
}
void ImageOrientation::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetImageOrientation(state.ParentStyle()->ImageOrientation());
}
void ImageOrientation::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetImageOrientation(StyleBuilderConverter::ConvertImageOrientation(state, value));
}
  // image-rendering
const char* ImageRendering::GetPropertyName() const {
  return "image-rendering";
}
const AtomicString& ImageRendering::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("image-rendering"_s));
  return name;
}
const char* ImageRendering::GetJSPropertyName() const {
  return "imageRendering";
}
    void ImageRendering::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetImageRendering(ComputedStyleInitialValues::InitialImageRendering());
}
void ImageRendering::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetImageRendering(state.ParentStyle()->ImageRendering());
}
void ImageRendering::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetImageRendering(To<CSSIdentifierValue>(value).ConvertTo<webf::EImageRendering>());
}
  // inherits
const char* Inherits::GetPropertyName() const {
  return "inherits";
}
const AtomicString& Inherits::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("inherits"_s));
  return name;
}
const char* Inherits::GetJSPropertyName() const {
  return "inherits";
}
  // initial-letter
const char* InitialLetter::GetPropertyName() const {
  return "initial-letter";
}
const AtomicString& InitialLetter::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("initial-letter"_s));
  return name;
}
const char* InitialLetter::GetJSPropertyName() const {
  return "initialLetter";
}
    void InitialLetter::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetInitialLetter(ComputedStyleInitialValues::InitialInitialLetter());
}
void InitialLetter::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetInitialLetter(state.ParentStyle()->InitialLetter());
}
void InitialLetter::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetInitialLetter(StyleBuilderConverter::ConvertInitialLetter(state, value));
}
  // initial-value
const char* InitialValue::GetPropertyName() const {
  return "initial-value";
}
const AtomicString& InitialValue::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("initial-value"_s));
  return name;
}
const char* InitialValue::GetJSPropertyName() const {
  return "initialValue";
}
  // inline-size
const char* InlineSize::GetPropertyName() const {
  return "inline-size";
}
const AtomicString& InlineSize::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("inline-size"_s));
  return name;
}
const char* InlineSize::GetJSPropertyName() const {
  return "inlineSize";
}
const CSSProperty* InlineSize::SurrogateFor(WritingDirectionMode writing_direction) const {
  return &ResolveDirectionAwarePropertyInternal(writing_direction);
}
const CSSProperty& InlineSize::ResolveDirectionAwarePropertyInternal(
    WritingDirectionMode writing_direction) const {
  return CSSDirectionAwareResolver::ResolveInline(writing_direction,
      CSSDirectionAwareResolver::PhysicalSizeMapping());
}
bool InlineSize::IsInSameLogicalPropertyGroupWithDifferentMappingLogic(
    CSSPropertyID id) const {
  return CSSDirectionAwareResolver::PhysicalSizeMapping().Contains(id);
}
  // inset-block-end
const char* InsetBlockEnd::GetPropertyName() const {
  return "inset-block-end";
}
const AtomicString& InsetBlockEnd::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("inset-block-end"_s));
  return name;
}
const char* InsetBlockEnd::GetJSPropertyName() const {
  return "insetBlockEnd";
}
const CSSProperty* InsetBlockEnd::SurrogateFor(WritingDirectionMode writing_direction) const {
  return &ResolveDirectionAwarePropertyInternal(writing_direction);
}
const CSSProperty& InsetBlockEnd::ResolveDirectionAwarePropertyInternal(
    WritingDirectionMode writing_direction) const {
  return CSSDirectionAwareResolver::ResolveBlockEnd(writing_direction,
      CSSDirectionAwareResolver::PhysicalInsetMapping());
}
bool InsetBlockEnd::IsInSameLogicalPropertyGroupWithDifferentMappingLogic(
    CSSPropertyID id) const {
  return CSSDirectionAwareResolver::PhysicalInsetMapping().Contains(id);
}
  // inset-block-start
const char* InsetBlockStart::GetPropertyName() const {
  return "inset-block-start";
}
const AtomicString& InsetBlockStart::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("inset-block-start"_s));
  return name;
}
const char* InsetBlockStart::GetJSPropertyName() const {
  return "insetBlockStart";
}
const CSSProperty* InsetBlockStart::SurrogateFor(WritingDirectionMode writing_direction) const {
  return &ResolveDirectionAwarePropertyInternal(writing_direction);
}
const CSSProperty& InsetBlockStart::ResolveDirectionAwarePropertyInternal(
    WritingDirectionMode writing_direction) const {
  return CSSDirectionAwareResolver::ResolveBlockStart(writing_direction,
      CSSDirectionAwareResolver::PhysicalInsetMapping());
}
bool InsetBlockStart::IsInSameLogicalPropertyGroupWithDifferentMappingLogic(
    CSSPropertyID id) const {
  return CSSDirectionAwareResolver::PhysicalInsetMapping().Contains(id);
}
  // inset-inline-end
const char* InsetInlineEnd::GetPropertyName() const {
  return "inset-inline-end";
}
const AtomicString& InsetInlineEnd::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("inset-inline-end"_s));
  return name;
}
const char* InsetInlineEnd::GetJSPropertyName() const {
  return "insetInlineEnd";
}
const CSSProperty* InsetInlineEnd::SurrogateFor(WritingDirectionMode writing_direction) const {
  return &ResolveDirectionAwarePropertyInternal(writing_direction);
}
const CSSProperty& InsetInlineEnd::ResolveDirectionAwarePropertyInternal(
    WritingDirectionMode writing_direction) const {
  return CSSDirectionAwareResolver::ResolveInlineEnd(writing_direction,
      CSSDirectionAwareResolver::PhysicalInsetMapping());
}
bool InsetInlineEnd::IsInSameLogicalPropertyGroupWithDifferentMappingLogic(
    CSSPropertyID id) const {
  return CSSDirectionAwareResolver::PhysicalInsetMapping().Contains(id);
}
  // inset-inline-start
const char* InsetInlineStart::GetPropertyName() const {
  return "inset-inline-start";
}
const AtomicString& InsetInlineStart::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("inset-inline-start"_s));
  return name;
}
const char* InsetInlineStart::GetJSPropertyName() const {
  return "insetInlineStart";
}
const CSSProperty* InsetInlineStart::SurrogateFor(WritingDirectionMode writing_direction) const {
  return &ResolveDirectionAwarePropertyInternal(writing_direction);
}
const CSSProperty& InsetInlineStart::ResolveDirectionAwarePropertyInternal(
    WritingDirectionMode writing_direction) const {
  return CSSDirectionAwareResolver::ResolveInlineStart(writing_direction,
      CSSDirectionAwareResolver::PhysicalInsetMapping());
}
bool InsetInlineStart::IsInSameLogicalPropertyGroupWithDifferentMappingLogic(
    CSSPropertyID id) const {
  return CSSDirectionAwareResolver::PhysicalInsetMapping().Contains(id);
}
  // isolation
const char* Isolation::GetPropertyName() const {
  return "isolation";
}
const AtomicString& Isolation::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("isolation"_s));
  return name;
}
const char* Isolation::GetJSPropertyName() const {
  return "isolation";
}
    void Isolation::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetIsolation(ComputedStyleInitialValues::InitialIsolation());
}
void Isolation::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetIsolation(state.ParentStyle()->Isolation());
}
void Isolation::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetIsolation(To<CSSIdentifierValue>(value).ConvertTo<webf::EIsolation>());
}
  // justify-content
const char* JustifyContent::GetPropertyName() const {
  return "justify-content";
}
const AtomicString& JustifyContent::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("justify-content"_s));
  return name;
}
const char* JustifyContent::GetJSPropertyName() const {
  return "justifyContent";
}
    void JustifyContent::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetJustifyContent(ComputedStyleInitialValues::InitialJustifyContent());
}
void JustifyContent::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetJustifyContent(state.ParentStyle()->JustifyContent());
}
void JustifyContent::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetJustifyContent(StyleBuilderConverter::ConvertContentAlignmentData(state, value));
}
  // justify-items
const char* JustifyItems::GetPropertyName() const {
  return "justify-items";
}
const AtomicString& JustifyItems::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("justify-items"_s));
  return name;
}
const char* JustifyItems::GetJSPropertyName() const {
  return "justifyItems";
}
    void JustifyItems::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetJustifyItems(ComputedStyleInitialValues::InitialJustifyItems());
}
void JustifyItems::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetJustifyItems(state.ParentStyle()->JustifyItems());
}
void JustifyItems::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetJustifyItems(StyleBuilderConverter::ConvertSelfOrDefaultAlignmentData(state, value));
}
  // justify-self
const char* JustifySelf::GetPropertyName() const {
  return "justify-self";
}
const AtomicString& JustifySelf::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("justify-self"_s));
  return name;
}
const char* JustifySelf::GetJSPropertyName() const {
  return "justifySelf";
}
    void JustifySelf::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetJustifySelf(ComputedStyleInitialValues::InitialJustifySelf());
}
void JustifySelf::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetJustifySelf(state.ParentStyle()->JustifySelf());
}
void JustifySelf::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetJustifySelf(StyleBuilderConverter::ConvertSelfOrDefaultAlignmentData(state, value));
}
  // left
const char* Left::GetPropertyName() const {
  return "left";
}
const AtomicString& Left::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("left"_s));
  return name;
}
const char* Left::GetJSPropertyName() const {
  return "left";
}
bool Left::IsInSameLogicalPropertyGroupWithDifferentMappingLogic(
    CSSPropertyID id) const {
  return CSSDirectionAwareResolver::LogicalInsetMapping().Contains(id);
}
    void Left::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetLeft(ComputedStyleInitialValues::InitialLeft());
}
void Left::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetLeft(state.ParentStyle()->Left());
}
void Left::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetLeft(StyleBuilderConverter::ConvertLengthOrAuto(state, value));
}
  // letter-spacing
const char* LetterSpacing::GetPropertyName() const {
  return "letter-spacing";
}
const AtomicString& LetterSpacing::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("letter-spacing"_s));
  return name;
}
const char* LetterSpacing::GetJSPropertyName() const {
  return "letterSpacing";
}
    void LetterSpacing::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetLetterSpacing(ComputedStyleInitialValues::InitialLetterSpacing());
}
void LetterSpacing::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetLetterSpacing(state.ParentStyle()->LetterSpacing());
}
void LetterSpacing::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetLetterSpacing(StyleBuilderConverter::ConvertSpacing(state, value));
}
  // lighting-color
const char* LightingColor::GetPropertyName() const {
  return "lighting-color";
}
const AtomicString& LightingColor::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("lighting-color"_s));
  return name;
}
const char* LightingColor::GetJSPropertyName() const {
  return "lightingColor";
}
    void LightingColor::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetLightingColor(ComputedStyleInitialValues::InitialLightingColor());
}
void LightingColor::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetLightingColor(state.ParentStyle()->LightingColor());
}
void LightingColor::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetLightingColor(StyleBuilderConverter::ConvertStyleColor(state, value, false));
}
  // line-break
const char* LineBreak::GetPropertyName() const {
  return "line-break";
}
const AtomicString& LineBreak::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("line-break"_s));
  return name;
}
const char* LineBreak::GetJSPropertyName() const {
  return "lineBreak";
}
const CSSProperty* LineBreak::SurrogateFor(WritingDirectionMode) const {
  return &GetCSSPropertyWebkitLineBreak();
}
  // line-clamp
const char* LineClamp::GetPropertyName() const {
  return "line-clamp";
}
const AtomicString& LineClamp::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("line-clamp"_s));
  return name;
}
const char* LineClamp::GetJSPropertyName() const {
  return "lineClamp";
}
void LineClamp::ApplyInherit(StyleResolverState& state) const {
  if (state.ParentStyle()->HasAutoStandardLineClamp())
    state.StyleBuilder().SetHasAutoStandardLineClamp();
  else
    state.StyleBuilder().SetStandardLineClamp(state.ParentStyle()->StandardLineClamp());
}
void LineClamp::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  auto* identifier_value = DynamicTo<CSSIdentifierValue>(value);
  if (identifier_value && identifier_value->GetValueID() == CSSValueID::kAuto)
    state.StyleBuilder().SetHasAutoStandardLineClamp();
  else
    state.StyleBuilder().SetStandardLineClamp(StyleBuilderConverter::ConvertIntegerOrNone<0>(state, value));
}
  // line-gap-override
const char* LineGapOverride::GetPropertyName() const {
  return "line-gap-override";
}
const AtomicString& LineGapOverride::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("line-gap-override"_s));
  return name;
}
const char* LineGapOverride::GetJSPropertyName() const {
  return "lineGapOverride";
}
  // line-height
const char* LineHeight::GetPropertyName() const {
  return "line-height";
}
const AtomicString& LineHeight::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("line-height"_s));
  return name;
}
const char* LineHeight::GetJSPropertyName() const {
  return "lineHeight";
}
    void LineHeight::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetLineHeight(ComputedStyleInitialValues::InitialLineHeight());
}
void LineHeight::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetLineHeight(state.ParentStyle()->SpecifiedLineHeight());
}
void LineHeight::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetLineHeight(StyleBuilderConverter::ConvertLineHeight(state, value));
}
  // list-style-type
const char* ListStyleType::GetPropertyName() const {
  return "list-style-type";
}
const AtomicString& ListStyleType::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("list-style-type"_s));
  return name;
}
const char* ListStyleType::GetJSPropertyName() const {
  return "listStyleType";
}
  // margin-block-end
const char* MarginBlockEnd::GetPropertyName() const {
  return "margin-block-end";
}
const AtomicString& MarginBlockEnd::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("margin-block-end"_s));
  return name;
}
const char* MarginBlockEnd::GetJSPropertyName() const {
  return "marginBlockEnd";
}
const CSSProperty* MarginBlockEnd::SurrogateFor(WritingDirectionMode writing_direction) const {
  return &ResolveDirectionAwarePropertyInternal(writing_direction);
}
const CSSProperty& MarginBlockEnd::ResolveDirectionAwarePropertyInternal(
    WritingDirectionMode writing_direction) const {
  return CSSDirectionAwareResolver::ResolveBlockEnd(writing_direction,
      CSSDirectionAwareResolver::PhysicalMarginMapping());
}
bool MarginBlockEnd::IsInSameLogicalPropertyGroupWithDifferentMappingLogic(
    CSSPropertyID id) const {
  return CSSDirectionAwareResolver::PhysicalMarginMapping().Contains(id);
}
  // margin-block-start
const char* MarginBlockStart::GetPropertyName() const {
  return "margin-block-start";
}
const AtomicString& MarginBlockStart::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("margin-block-start"_s));
  return name;
}
const char* MarginBlockStart::GetJSPropertyName() const {
  return "marginBlockStart";
}
const CSSProperty* MarginBlockStart::SurrogateFor(WritingDirectionMode writing_direction) const {
  return &ResolveDirectionAwarePropertyInternal(writing_direction);
}
const CSSProperty& MarginBlockStart::ResolveDirectionAwarePropertyInternal(
    WritingDirectionMode writing_direction) const {
  return CSSDirectionAwareResolver::ResolveBlockStart(writing_direction,
      CSSDirectionAwareResolver::PhysicalMarginMapping());
}
bool MarginBlockStart::IsInSameLogicalPropertyGroupWithDifferentMappingLogic(
    CSSPropertyID id) const {
  return CSSDirectionAwareResolver::PhysicalMarginMapping().Contains(id);
}
  // margin-bottom
const char* MarginBottom::GetPropertyName() const {
  return "margin-bottom";
}
const AtomicString& MarginBottom::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("margin-bottom"_s));
  return name;
}
const char* MarginBottom::GetJSPropertyName() const {
  return "marginBottom";
}
bool MarginBottom::IsInSameLogicalPropertyGroupWithDifferentMappingLogic(
    CSSPropertyID id) const {
  return CSSDirectionAwareResolver::LogicalMarginMapping().Contains(id);
}
    void MarginBottom::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetMarginBottom(ComputedStyleInitialValues::InitialMarginBottom());
}
void MarginBottom::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetMarginBottom(state.ParentStyle()->MarginBottom());
}
void MarginBottom::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetMarginBottom(StyleBuilderConverter::ConvertQuirkyLength(state, value));
}
  // margin-inline-end
const char* MarginInlineEnd::GetPropertyName() const {
  return "margin-inline-end";
}
const AtomicString& MarginInlineEnd::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("margin-inline-end"_s));
  return name;
}
const char* MarginInlineEnd::GetJSPropertyName() const {
  return "marginInlineEnd";
}
const CSSProperty* MarginInlineEnd::SurrogateFor(WritingDirectionMode writing_direction) const {
  return &ResolveDirectionAwarePropertyInternal(writing_direction);
}
const CSSProperty& MarginInlineEnd::ResolveDirectionAwarePropertyInternal(
    WritingDirectionMode writing_direction) const {
  return CSSDirectionAwareResolver::ResolveInlineEnd(writing_direction,
      CSSDirectionAwareResolver::PhysicalMarginMapping());
}
bool MarginInlineEnd::IsInSameLogicalPropertyGroupWithDifferentMappingLogic(
    CSSPropertyID id) const {
  return CSSDirectionAwareResolver::PhysicalMarginMapping().Contains(id);
}
  // margin-inline-start
const char* MarginInlineStart::GetPropertyName() const {
  return "margin-inline-start";
}
const AtomicString& MarginInlineStart::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("margin-inline-start"_s));
  return name;
}
const char* MarginInlineStart::GetJSPropertyName() const {
  return "marginInlineStart";
}
const CSSProperty* MarginInlineStart::SurrogateFor(WritingDirectionMode writing_direction) const {
  return &ResolveDirectionAwarePropertyInternal(writing_direction);
}
const CSSProperty& MarginInlineStart::ResolveDirectionAwarePropertyInternal(
    WritingDirectionMode writing_direction) const {
  return CSSDirectionAwareResolver::ResolveInlineStart(writing_direction,
      CSSDirectionAwareResolver::PhysicalMarginMapping());
}
bool MarginInlineStart::IsInSameLogicalPropertyGroupWithDifferentMappingLogic(
    CSSPropertyID id) const {
  return CSSDirectionAwareResolver::PhysicalMarginMapping().Contains(id);
}
  // margin-left
const char* MarginLeft::GetPropertyName() const {
  return "margin-left";
}
const AtomicString& MarginLeft::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("margin-left"_s));
  return name;
}
const char* MarginLeft::GetJSPropertyName() const {
  return "marginLeft";
}
bool MarginLeft::IsInSameLogicalPropertyGroupWithDifferentMappingLogic(
    CSSPropertyID id) const {
  return CSSDirectionAwareResolver::LogicalMarginMapping().Contains(id);
}
    void MarginLeft::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetMarginLeft(ComputedStyleInitialValues::InitialMarginLeft());
}
void MarginLeft::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetMarginLeft(state.ParentStyle()->MarginLeft());
}
void MarginLeft::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetMarginLeft(StyleBuilderConverter::ConvertQuirkyLength(state, value));
}
  // margin-right
const char* MarginRight::GetPropertyName() const {
  return "margin-right";
}
const AtomicString& MarginRight::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("margin-right"_s));
  return name;
}
const char* MarginRight::GetJSPropertyName() const {
  return "marginRight";
}
bool MarginRight::IsInSameLogicalPropertyGroupWithDifferentMappingLogic(
    CSSPropertyID id) const {
  return CSSDirectionAwareResolver::LogicalMarginMapping().Contains(id);
}
    void MarginRight::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetMarginRight(ComputedStyleInitialValues::InitialMarginRight());
}
void MarginRight::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetMarginRight(state.ParentStyle()->MarginRight());
}
void MarginRight::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetMarginRight(StyleBuilderConverter::ConvertQuirkyLength(state, value));
}
  // margin-top
const char* MarginTop::GetPropertyName() const {
  return "margin-top";
}
const AtomicString& MarginTop::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("margin-top"_s));
  return name;
}
const char* MarginTop::GetJSPropertyName() const {
  return "marginTop";
}
bool MarginTop::IsInSameLogicalPropertyGroupWithDifferentMappingLogic(
    CSSPropertyID id) const {
  return CSSDirectionAwareResolver::LogicalMarginMapping().Contains(id);
}
    void MarginTop::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetMarginTop(ComputedStyleInitialValues::InitialMarginTop());
}
void MarginTop::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetMarginTop(state.ParentStyle()->MarginTop());
}
void MarginTop::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetMarginTop(StyleBuilderConverter::ConvertQuirkyLength(state, value));
}
  // marker-end
const char* MarkerEnd::GetPropertyName() const {
  return "marker-end";
}
const AtomicString& MarkerEnd::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("marker-end"_s));
  return name;
}
const char* MarkerEnd::GetJSPropertyName() const {
  return "markerEnd";
}
    void MarkerEnd::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetMarkerEndResource(ComputedStyleInitialValues::InitialMarkerEndResource());
}
void MarkerEnd::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetMarkerEndResource(state.ParentStyle()->MarkerEndResource());
}
void MarkerEnd::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetMarkerEndResource(StyleBuilderConverter::ConvertElementReference(state, value));
}
  // marker-mid
const char* MarkerMid::GetPropertyName() const {
  return "marker-mid";
}
const AtomicString& MarkerMid::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("marker-mid"_s));
  return name;
}
const char* MarkerMid::GetJSPropertyName() const {
  return "markerMid";
}
    void MarkerMid::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetMarkerMidResource(ComputedStyleInitialValues::InitialMarkerMidResource());
}
void MarkerMid::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetMarkerMidResource(state.ParentStyle()->MarkerMidResource());
}
void MarkerMid::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetMarkerMidResource(StyleBuilderConverter::ConvertElementReference(state, value));
}
  // marker-start
const char* MarkerStart::GetPropertyName() const {
  return "marker-start";
}
const AtomicString& MarkerStart::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("marker-start"_s));
  return name;
}
const char* MarkerStart::GetJSPropertyName() const {
  return "markerStart";
}
    void MarkerStart::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetMarkerStartResource(ComputedStyleInitialValues::InitialMarkerStartResource());
}
void MarkerStart::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetMarkerStartResource(state.ParentStyle()->MarkerStartResource());
}
void MarkerStart::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetMarkerStartResource(StyleBuilderConverter::ConvertElementReference(state, value));
}
  // math-shift
const char* MathShift::GetPropertyName() const {
  return "math-shift";
}
const AtomicString& MathShift::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("math-shift"_s));
  return name;
}
const char* MathShift::GetJSPropertyName() const {
  return "mathShift";
}
    void MathShift::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetMathShift(ComputedStyleInitialValues::InitialMathShift());
}
void MathShift::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetMathShift(state.ParentStyle()->MathShift());
}
void MathShift::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetMathShift(To<CSSIdentifierValue>(value).ConvertTo<webf::EMathShift>());
}
  // math-style
const char* MathStyle::GetPropertyName() const {
  return "math-style";
}
const AtomicString& MathStyle::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("math-style"_s));
  return name;
}
const char* MathStyle::GetJSPropertyName() const {
  return "mathStyle";
}
    void MathStyle::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetMathStyle(ComputedStyleInitialValues::InitialMathStyle());
}
void MathStyle::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetMathStyle(state.ParentStyle()->MathStyle());
}
void MathStyle::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetMathStyle(To<CSSIdentifierValue>(value).ConvertTo<webf::EMathStyle>());
}
  // max-block-size
const char* MaxBlockSize::GetPropertyName() const {
  return "max-block-size";
}
const AtomicString& MaxBlockSize::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("max-block-size"_s));
  return name;
}
const char* MaxBlockSize::GetJSPropertyName() const {
  return "maxBlockSize";
}
const CSSProperty* MaxBlockSize::SurrogateFor(WritingDirectionMode writing_direction) const {
  return &ResolveDirectionAwarePropertyInternal(writing_direction);
}
const CSSProperty& MaxBlockSize::ResolveDirectionAwarePropertyInternal(
    WritingDirectionMode writing_direction) const {
  return CSSDirectionAwareResolver::ResolveBlock(writing_direction,
      CSSDirectionAwareResolver::PhysicalMaxSizeMapping());
}
bool MaxBlockSize::IsInSameLogicalPropertyGroupWithDifferentMappingLogic(
    CSSPropertyID id) const {
  return CSSDirectionAwareResolver::PhysicalMaxSizeMapping().Contains(id);
}
  // max-height
const char* MaxHeight::GetPropertyName() const {
  return "max-height";
}
const AtomicString& MaxHeight::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("max-height"_s));
  return name;
}
const char* MaxHeight::GetJSPropertyName() const {
  return "maxHeight";
}
bool MaxHeight::IsInSameLogicalPropertyGroupWithDifferentMappingLogic(
    CSSPropertyID id) const {
  return CSSDirectionAwareResolver::LogicalMaxSizeMapping().Contains(id);
}
    void MaxHeight::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetMaxHeight(ComputedStyleInitialValues::InitialMaxHeight());
}
void MaxHeight::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetMaxHeight(state.ParentStyle()->MaxHeight());
}
void MaxHeight::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetMaxHeight(StyleBuilderConverter::ConvertLengthMaxSizing(state, value));
}
  // max-inline-size
const char* MaxInlineSize::GetPropertyName() const {
  return "max-inline-size";
}
const AtomicString& MaxInlineSize::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("max-inline-size"_s));
  return name;
}
const char* MaxInlineSize::GetJSPropertyName() const {
  return "maxInlineSize";
}
const CSSProperty* MaxInlineSize::SurrogateFor(WritingDirectionMode writing_direction) const {
  return &ResolveDirectionAwarePropertyInternal(writing_direction);
}
const CSSProperty& MaxInlineSize::ResolveDirectionAwarePropertyInternal(
    WritingDirectionMode writing_direction) const {
  return CSSDirectionAwareResolver::ResolveInline(writing_direction,
      CSSDirectionAwareResolver::PhysicalMaxSizeMapping());
}
bool MaxInlineSize::IsInSameLogicalPropertyGroupWithDifferentMappingLogic(
    CSSPropertyID id) const {
  return CSSDirectionAwareResolver::PhysicalMaxSizeMapping().Contains(id);
}
  // max-width
const char* MaxWidth::GetPropertyName() const {
  return "max-width";
}
const AtomicString& MaxWidth::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("max-width"_s));
  return name;
}
const char* MaxWidth::GetJSPropertyName() const {
  return "maxWidth";
}
bool MaxWidth::IsInSameLogicalPropertyGroupWithDifferentMappingLogic(
    CSSPropertyID id) const {
  return CSSDirectionAwareResolver::LogicalMaxSizeMapping().Contains(id);
}
    void MaxWidth::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetMaxWidth(ComputedStyleInitialValues::InitialMaxWidth());
}
void MaxWidth::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetMaxWidth(state.ParentStyle()->MaxWidth());
}
void MaxWidth::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetMaxWidth(StyleBuilderConverter::ConvertLengthMaxSizing(state, value));
}
  // min-block-size
const char* MinBlockSize::GetPropertyName() const {
  return "min-block-size";
}
const AtomicString& MinBlockSize::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("min-block-size"_s));
  return name;
}
const char* MinBlockSize::GetJSPropertyName() const {
  return "minBlockSize";
}
const CSSProperty* MinBlockSize::SurrogateFor(WritingDirectionMode writing_direction) const {
  return &ResolveDirectionAwarePropertyInternal(writing_direction);
}
const CSSProperty& MinBlockSize::ResolveDirectionAwarePropertyInternal(
    WritingDirectionMode writing_direction) const {
  return CSSDirectionAwareResolver::ResolveBlock(writing_direction,
      CSSDirectionAwareResolver::PhysicalMinSizeMapping());
}
bool MinBlockSize::IsInSameLogicalPropertyGroupWithDifferentMappingLogic(
    CSSPropertyID id) const {
  return CSSDirectionAwareResolver::PhysicalMinSizeMapping().Contains(id);
}
  // min-height
const char* MinHeight::GetPropertyName() const {
  return "min-height";
}
const AtomicString& MinHeight::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("min-height"_s));
  return name;
}
const char* MinHeight::GetJSPropertyName() const {
  return "minHeight";
}
bool MinHeight::IsInSameLogicalPropertyGroupWithDifferentMappingLogic(
    CSSPropertyID id) const {
  return CSSDirectionAwareResolver::LogicalMinSizeMapping().Contains(id);
}
    void MinHeight::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetMinHeight(ComputedStyleInitialValues::InitialMinHeight());
}
void MinHeight::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetMinHeight(state.ParentStyle()->MinHeight());
}
void MinHeight::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetMinHeight(StyleBuilderConverter::ConvertLengthSizing(state, value));
}
  // min-inline-size
const char* MinInlineSize::GetPropertyName() const {
  return "min-inline-size";
}
const AtomicString& MinInlineSize::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("min-inline-size"_s));
  return name;
}
const char* MinInlineSize::GetJSPropertyName() const {
  return "minInlineSize";
}
const CSSProperty* MinInlineSize::SurrogateFor(WritingDirectionMode writing_direction) const {
  return &ResolveDirectionAwarePropertyInternal(writing_direction);
}
const CSSProperty& MinInlineSize::ResolveDirectionAwarePropertyInternal(
    WritingDirectionMode writing_direction) const {
  return CSSDirectionAwareResolver::ResolveInline(writing_direction,
      CSSDirectionAwareResolver::PhysicalMinSizeMapping());
}
bool MinInlineSize::IsInSameLogicalPropertyGroupWithDifferentMappingLogic(
    CSSPropertyID id) const {
  return CSSDirectionAwareResolver::PhysicalMinSizeMapping().Contains(id);
}
  // min-width
const char* MinWidth::GetPropertyName() const {
  return "min-width";
}
const AtomicString& MinWidth::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("min-width"_s));
  return name;
}
const char* MinWidth::GetJSPropertyName() const {
  return "minWidth";
}
bool MinWidth::IsInSameLogicalPropertyGroupWithDifferentMappingLogic(
    CSSPropertyID id) const {
  return CSSDirectionAwareResolver::LogicalMinSizeMapping().Contains(id);
}
    void MinWidth::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetMinWidth(ComputedStyleInitialValues::InitialMinWidth());
}
void MinWidth::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetMinWidth(state.ParentStyle()->MinWidth());
}
void MinWidth::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetMinWidth(StyleBuilderConverter::ConvertLengthSizing(state, value));
}
  // mix-blend-mode
const char* MixBlendMode::GetPropertyName() const {
  return "mix-blend-mode";
}
const AtomicString& MixBlendMode::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("mix-blend-mode"_s));
  return name;
}
const char* MixBlendMode::GetJSPropertyName() const {
  return "mixBlendMode";
}
    void MixBlendMode::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetBlendMode(ComputedStyleInitialValues::InitialBlendMode());
}
void MixBlendMode::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetBlendMode(state.ParentStyle()->GetBlendMode());
}
void MixBlendMode::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetBlendMode(To<CSSIdentifierValue>(value).ConvertTo<webf::BlendMode>());
}
  // navigation
const char* Navigation::GetPropertyName() const {
  return "navigation";
}
const AtomicString& Navigation::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("navigation"_s));
  return name;
}
const char* Navigation::GetJSPropertyName() const {
  return "navigation";
}
  // negative
const char* Negative::GetPropertyName() const {
  return "negative";
}
const AtomicString& Negative::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("negative"_s));
  return name;
}
const char* Negative::GetJSPropertyName() const {
  return "negative";
}
  // object-fit
const char* ObjectFit::GetPropertyName() const {
  return "object-fit";
}
const AtomicString& ObjectFit::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("object-fit"_s));
  return name;
}
const char* ObjectFit::GetJSPropertyName() const {
  return "objectFit";
}
    void ObjectFit::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetObjectFit(ComputedStyleInitialValues::InitialObjectFit());
}
void ObjectFit::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetObjectFit(state.ParentStyle()->GetObjectFit());
}
void ObjectFit::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetObjectFit(To<CSSIdentifierValue>(value).ConvertTo<webf::EObjectFit>());
}
  // object-position
const char* ObjectPosition::GetPropertyName() const {
  return "object-position";
}
const AtomicString& ObjectPosition::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("object-position"_s));
  return name;
}
const char* ObjectPosition::GetJSPropertyName() const {
  return "objectPosition";
}
    void ObjectPosition::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetObjectPosition(ComputedStyleInitialValues::InitialObjectPosition());
}
void ObjectPosition::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetObjectPosition(state.ParentStyle()->ObjectPosition());
}
void ObjectPosition::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetObjectPosition(StyleBuilderConverter::ConvertPosition(state, value));
}
  // object-view-box
const char* ObjectViewBox::GetPropertyName() const {
  return "object-view-box";
}
const AtomicString& ObjectViewBox::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("object-view-box"_s));
  return name;
}
const char* ObjectViewBox::GetJSPropertyName() const {
  return "objectViewBox";
}
    void ObjectViewBox::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetObjectViewBox(ComputedStyleInitialValues::InitialObjectViewBox());
}
void ObjectViewBox::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetObjectViewBox(state.ParentStyle()->ObjectViewBox());
}
void ObjectViewBox::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetObjectViewBox(StyleBuilderConverter::ConvertObjectViewBox(state, value));
}
  // offset-anchor
const char* OffsetAnchor::GetPropertyName() const {
  return "offset-anchor";
}
const AtomicString& OffsetAnchor::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("offset-anchor"_s));
  return name;
}
const char* OffsetAnchor::GetJSPropertyName() const {
  return "offsetAnchor";
}
    void OffsetAnchor::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetOffsetAnchor(ComputedStyleInitialValues::InitialOffsetAnchor());
}
void OffsetAnchor::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetOffsetAnchor(state.ParentStyle()->OffsetAnchor());
}
void OffsetAnchor::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetOffsetAnchor(StyleBuilderConverter::ConvertPositionOrAuto(state, value));
}
  // offset-distance
const char* OffsetDistance::GetPropertyName() const {
  return "offset-distance";
}
const AtomicString& OffsetDistance::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("offset-distance"_s));
  return name;
}
const char* OffsetDistance::GetJSPropertyName() const {
  return "offsetDistance";
}
    void OffsetDistance::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetOffsetDistance(ComputedStyleInitialValues::InitialOffsetDistance());
}
void OffsetDistance::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetOffsetDistance(state.ParentStyle()->OffsetDistance());
}
void OffsetDistance::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetOffsetDistance(StyleBuilderConverter::ConvertLength(state, value));
}
  // offset-path
const char* OffsetPath::GetPropertyName() const {
  return "offset-path";
}
const AtomicString& OffsetPath::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("offset-path"_s));
  return name;
}
const char* OffsetPath::GetJSPropertyName() const {
  return "offsetPath";
}
    void OffsetPath::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetOffsetPath(ComputedStyleInitialValues::InitialOffsetPath());
}
void OffsetPath::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetOffsetPath(state.ParentStyle()->OffsetPath());
}
void OffsetPath::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetOffsetPath(StyleBuilderConverter::ConvertOffsetPath(state, value));
}
  // offset-position
const char* OffsetPosition::GetPropertyName() const {
  return "offset-position";
}
const AtomicString& OffsetPosition::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("offset-position"_s));
  return name;
}
const char* OffsetPosition::GetJSPropertyName() const {
  return "offsetPosition";
}
    void OffsetPosition::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetOffsetPosition(ComputedStyleInitialValues::InitialOffsetPosition());
}
void OffsetPosition::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetOffsetPosition(state.ParentStyle()->OffsetPosition());
}
void OffsetPosition::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetOffsetPosition(StyleBuilderConverter::ConvertOffsetPosition(state, value));
}
  // offset-rotate
const char* OffsetRotate::GetPropertyName() const {
  return "offset-rotate";
}
const AtomicString& OffsetRotate::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("offset-rotate"_s));
  return name;
}
const char* OffsetRotate::GetJSPropertyName() const {
  return "offsetRotate";
}
    void OffsetRotate::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetOffsetRotate(ComputedStyleInitialValues::InitialOffsetRotate());
}
void OffsetRotate::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetOffsetRotate(state.ParentStyle()->OffsetRotate());
}
void OffsetRotate::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetOffsetRotate(StyleBuilderConverter::ConvertOffsetRotate(state, value));
}
  // opacity
const char* Opacity::GetPropertyName() const {
  return "opacity";
}
const AtomicString& Opacity::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("opacity"_s));
  return name;
}
const char* Opacity::GetJSPropertyName() const {
  return "opacity";
}
    void Opacity::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetOpacity(ComputedStyleInitialValues::InitialOpacity());
}
void Opacity::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetOpacity(state.ParentStyle()->Opacity());
}
void Opacity::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetOpacity(To<CSSPrimitiveValue>(value).ConvertTo<float>(state.CssToLengthConversionData()));
}
  // order
const char* Order::GetPropertyName() const {
  return "order";
}
const AtomicString& Order::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("order"_s));
  return name;
}
const char* Order::GetJSPropertyName() const {
  return "order";
}
    void Order::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetOrder(ComputedStyleInitialValues::InitialOrder());
}
void Order::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetOrder(state.ParentStyle()->Order());
}
void Order::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetOrder(To<CSSPrimitiveValue>(value).ConvertTo<int>(state.CssToLengthConversionData()));
}
  // origin-trial-test-property
const char* OriginTrialTestProperty::GetPropertyName() const {
  return "origin-trial-test-property";
}
const AtomicString& OriginTrialTestProperty::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("origin-trial-test-property"_s));
  return name;
}
const char* OriginTrialTestProperty::GetJSPropertyName() const {
  return "originTrialTestProperty";
}
    void OriginTrialTestProperty::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetOriginTrialTestProperty(ComputedStyleInitialValues::InitialOriginTrialTestProperty());
}
void OriginTrialTestProperty::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetOriginTrialTestProperty(state.ParentStyle()->OriginTrialTestProperty());
}
void OriginTrialTestProperty::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetOriginTrialTestProperty(To<CSSIdentifierValue>(value).ConvertTo<webf::EOriginTrialTestProperty>());
}
  // orphans
const char* Orphans::GetPropertyName() const {
  return "orphans";
}
const AtomicString& Orphans::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("orphans"_s));
  return name;
}
const char* Orphans::GetJSPropertyName() const {
  return "orphans";
}
    void Orphans::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetOrphans(ComputedStyleInitialValues::InitialOrphans());
}
void Orphans::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetOrphans(state.ParentStyle()->Orphans());
}
void Orphans::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetOrphans(To<CSSPrimitiveValue>(value).ConvertTo<short>(state.CssToLengthConversionData()));
}
  // outline-color
const char* OutlineColor::GetPropertyName() const {
  return "outline-color";
}
const AtomicString& OutlineColor::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("outline-color"_s));
  return name;
}
const char* OutlineColor::GetJSPropertyName() const {
  return "outlineColor";
}
    void OutlineColor::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetOutlineColor(ComputedStyleInitialValues::InitialOutlineColor());
}
void OutlineColor::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetOutlineColor(state.ParentStyle()->OutlineColor());
}
void OutlineColor::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetOutlineColor(StyleBuilderConverter::ConvertStyleColor(state, value, false));
}
  // outline-offset
const char* OutlineOffset::GetPropertyName() const {
  return "outline-offset";
}
const AtomicString& OutlineOffset::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("outline-offset"_s));
  return name;
}
const char* OutlineOffset::GetJSPropertyName() const {
  return "outlineOffset";
}
    void OutlineOffset::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetOutlineOffset(ComputedStyleInitialValues::InitialOutlineOffset());
}
void OutlineOffset::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetOutlineOffset(state.ParentStyle()->OutlineOffset());
}
void OutlineOffset::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetOutlineOffset(StyleBuilderConverter::ConvertLayoutUnit(state, value));
}
  // outline-style
const char* OutlineStyle::GetPropertyName() const {
  return "outline-style";
}
const AtomicString& OutlineStyle::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("outline-style"_s));
  return name;
}
const char* OutlineStyle::GetJSPropertyName() const {
  return "outlineStyle";
}
  // outline-width
const char* OutlineWidth::GetPropertyName() const {
  return "outline-width";
}
const AtomicString& OutlineWidth::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("outline-width"_s));
  return name;
}
const char* OutlineWidth::GetJSPropertyName() const {
  return "outlineWidth";
}
    void OutlineWidth::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetOutlineWidth(ComputedStyleInitialValues::InitialOutlineWidth());
}
void OutlineWidth::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetOutlineWidth(state.ParentStyle()->OutlineWidth());
}
void OutlineWidth::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetOutlineWidth(StyleBuilderConverter::ConvertBorderWidth(state, value));
}
  // overflow-anchor
const char* OverflowAnchor::GetPropertyName() const {
  return "overflow-anchor";
}
const AtomicString& OverflowAnchor::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("overflow-anchor"_s));
  return name;
}
const char* OverflowAnchor::GetJSPropertyName() const {
  return "overflowAnchor";
}
    void OverflowAnchor::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetOverflowAnchor(ComputedStyleInitialValues::InitialOverflowAnchor());
}
void OverflowAnchor::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetOverflowAnchor(state.ParentStyle()->OverflowAnchor());
}
void OverflowAnchor::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetOverflowAnchor(To<CSSIdentifierValue>(value).ConvertTo<webf::EOverflowAnchor>());
}
  // overflow-block
const char* OverflowBlock::GetPropertyName() const {
  return "overflow-block";
}
const AtomicString& OverflowBlock::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("overflow-block"_s));
  return name;
}
const char* OverflowBlock::GetJSPropertyName() const {
  return "overflowBlock";
}
const CSSProperty* OverflowBlock::SurrogateFor(WritingDirectionMode writing_direction) const {
  return &ResolveDirectionAwarePropertyInternal(writing_direction);
}
const CSSProperty& OverflowBlock::ResolveDirectionAwarePropertyInternal(
    WritingDirectionMode writing_direction) const {
  return CSSDirectionAwareResolver::ResolveBlock(writing_direction,
      CSSDirectionAwareResolver::PhysicalOverflowMapping());
}
bool OverflowBlock::IsInSameLogicalPropertyGroupWithDifferentMappingLogic(
    CSSPropertyID id) const {
  return CSSDirectionAwareResolver::PhysicalOverflowMapping().Contains(id);
}
  // overflow-clip-margin
const char* OverflowClipMargin::GetPropertyName() const {
  return "overflow-clip-margin";
}
const AtomicString& OverflowClipMargin::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("overflow-clip-margin"_s));
  return name;
}
const char* OverflowClipMargin::GetJSPropertyName() const {
  return "overflowClipMargin";
}
    void OverflowClipMargin::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetOverflowClipMargin(ComputedStyleInitialValues::InitialOverflowClipMargin());
}
void OverflowClipMargin::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetOverflowClipMargin(state.ParentStyle()->OverflowClipMargin());
}
void OverflowClipMargin::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetOverflowClipMargin(StyleBuilderConverter::ConvertOverflowClipMargin(state, value));
}
  // overflow-inline
const char* OverflowInline::GetPropertyName() const {
  return "overflow-inline";
}
const AtomicString& OverflowInline::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("overflow-inline"_s));
  return name;
}
const char* OverflowInline::GetJSPropertyName() const {
  return "overflowInline";
}
const CSSProperty* OverflowInline::SurrogateFor(WritingDirectionMode writing_direction) const {
  return &ResolveDirectionAwarePropertyInternal(writing_direction);
}
const CSSProperty& OverflowInline::ResolveDirectionAwarePropertyInternal(
    WritingDirectionMode writing_direction) const {
  return CSSDirectionAwareResolver::ResolveInline(writing_direction,
      CSSDirectionAwareResolver::PhysicalOverflowMapping());
}
bool OverflowInline::IsInSameLogicalPropertyGroupWithDifferentMappingLogic(
    CSSPropertyID id) const {
  return CSSDirectionAwareResolver::PhysicalOverflowMapping().Contains(id);
}
  // overflow-wrap
const char* OverflowWrap::GetPropertyName() const {
  return "overflow-wrap";
}
const AtomicString& OverflowWrap::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("overflow-wrap"_s));
  return name;
}
const char* OverflowWrap::GetJSPropertyName() const {
  return "overflowWrap";
}
    void OverflowWrap::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetOverflowWrap(ComputedStyleInitialValues::InitialOverflowWrap());
}
void OverflowWrap::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetOverflowWrap(state.ParentStyle()->OverflowWrap());
}
void OverflowWrap::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetOverflowWrap(To<CSSIdentifierValue>(value).ConvertTo<webf::EOverflowWrap>());
}
  // overflow-x
const char* OverflowX::GetPropertyName() const {
  return "overflow-x";
}
const AtomicString& OverflowX::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("overflow-x"_s));
  return name;
}
const char* OverflowX::GetJSPropertyName() const {
  return "overflowX";
}
bool OverflowX::IsInSameLogicalPropertyGroupWithDifferentMappingLogic(
    CSSPropertyID id) const {
  return CSSDirectionAwareResolver::LogicalOverflowMapping().Contains(id);
}
  // overflow-y
const char* OverflowY::GetPropertyName() const {
  return "overflow-y";
}
const AtomicString& OverflowY::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("overflow-y"_s));
  return name;
}
const char* OverflowY::GetJSPropertyName() const {
  return "overflowY";
}
bool OverflowY::IsInSameLogicalPropertyGroupWithDifferentMappingLogic(
    CSSPropertyID id) const {
  return CSSDirectionAwareResolver::LogicalOverflowMapping().Contains(id);
}
  // overlay
const char* Overlay::GetPropertyName() const {
  return "overlay";
}
const AtomicString& Overlay::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("overlay"_s));
  return name;
}
const char* Overlay::GetJSPropertyName() const {
  return "overlay";
}
    void Overlay::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetOverlay(ComputedStyleInitialValues::InitialOverlay());
}
void Overlay::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetOverlay(state.ParentStyle()->Overlay());
}
void Overlay::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetOverlay(To<CSSIdentifierValue>(value).ConvertTo<webf::EOverlay>());
}
  // override-colors
const char* OverrideColors::GetPropertyName() const {
  return "override-colors";
}
const AtomicString& OverrideColors::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("override-colors"_s));
  return name;
}
const char* OverrideColors::GetJSPropertyName() const {
  return "overrideColors";
}
  // pad
const char* Pad::GetPropertyName() const {
  return "pad";
}
const AtomicString& Pad::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("pad"_s));
  return name;
}
const char* Pad::GetJSPropertyName() const {
  return "pad";
}
  // padding-block-end
const char* PaddingBlockEnd::GetPropertyName() const {
  return "padding-block-end";
}
const AtomicString& PaddingBlockEnd::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("padding-block-end"_s));
  return name;
}
const char* PaddingBlockEnd::GetJSPropertyName() const {
  return "paddingBlockEnd";
}
const CSSProperty* PaddingBlockEnd::SurrogateFor(WritingDirectionMode writing_direction) const {
  return &ResolveDirectionAwarePropertyInternal(writing_direction);
}
const CSSProperty& PaddingBlockEnd::ResolveDirectionAwarePropertyInternal(
    WritingDirectionMode writing_direction) const {
  return CSSDirectionAwareResolver::ResolveBlockEnd(writing_direction,
      CSSDirectionAwareResolver::PhysicalPaddingMapping());
}
bool PaddingBlockEnd::IsInSameLogicalPropertyGroupWithDifferentMappingLogic(
    CSSPropertyID id) const {
  return CSSDirectionAwareResolver::PhysicalPaddingMapping().Contains(id);
}
  // padding-block-start
const char* PaddingBlockStart::GetPropertyName() const {
  return "padding-block-start";
}
const AtomicString& PaddingBlockStart::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("padding-block-start"_s));
  return name;
}
const char* PaddingBlockStart::GetJSPropertyName() const {
  return "paddingBlockStart";
}
const CSSProperty* PaddingBlockStart::SurrogateFor(WritingDirectionMode writing_direction) const {
  return &ResolveDirectionAwarePropertyInternal(writing_direction);
}
const CSSProperty& PaddingBlockStart::ResolveDirectionAwarePropertyInternal(
    WritingDirectionMode writing_direction) const {
  return CSSDirectionAwareResolver::ResolveBlockStart(writing_direction,
      CSSDirectionAwareResolver::PhysicalPaddingMapping());
}
bool PaddingBlockStart::IsInSameLogicalPropertyGroupWithDifferentMappingLogic(
    CSSPropertyID id) const {
  return CSSDirectionAwareResolver::PhysicalPaddingMapping().Contains(id);
}
  // padding-bottom
const char* PaddingBottom::GetPropertyName() const {
  return "padding-bottom";
}
const AtomicString& PaddingBottom::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("padding-bottom"_s));
  return name;
}
const char* PaddingBottom::GetJSPropertyName() const {
  return "paddingBottom";
}
bool PaddingBottom::IsInSameLogicalPropertyGroupWithDifferentMappingLogic(
    CSSPropertyID id) const {
  return CSSDirectionAwareResolver::LogicalPaddingMapping().Contains(id);
}
    void PaddingBottom::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetPaddingBottom(ComputedStyleInitialValues::InitialPaddingBottom());
}
void PaddingBottom::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetPaddingBottom(state.ParentStyle()->PaddingBottom());
}
void PaddingBottom::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetPaddingBottom(StyleBuilderConverter::ConvertLength(state, value));
}
  // padding-inline-end
const char* PaddingInlineEnd::GetPropertyName() const {
  return "padding-inline-end";
}
const AtomicString& PaddingInlineEnd::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("padding-inline-end"_s));
  return name;
}
const char* PaddingInlineEnd::GetJSPropertyName() const {
  return "paddingInlineEnd";
}
const CSSProperty* PaddingInlineEnd::SurrogateFor(WritingDirectionMode writing_direction) const {
  return &ResolveDirectionAwarePropertyInternal(writing_direction);
}
const CSSProperty& PaddingInlineEnd::ResolveDirectionAwarePropertyInternal(
    WritingDirectionMode writing_direction) const {
  return CSSDirectionAwareResolver::ResolveInlineEnd(writing_direction,
      CSSDirectionAwareResolver::PhysicalPaddingMapping());
}
bool PaddingInlineEnd::IsInSameLogicalPropertyGroupWithDifferentMappingLogic(
    CSSPropertyID id) const {
  return CSSDirectionAwareResolver::PhysicalPaddingMapping().Contains(id);
}
  // padding-inline-start
const char* PaddingInlineStart::GetPropertyName() const {
  return "padding-inline-start";
}
const AtomicString& PaddingInlineStart::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("padding-inline-start"_s));
  return name;
}
const char* PaddingInlineStart::GetJSPropertyName() const {
  return "paddingInlineStart";
}
const CSSProperty* PaddingInlineStart::SurrogateFor(WritingDirectionMode writing_direction) const {
  return &ResolveDirectionAwarePropertyInternal(writing_direction);
}
const CSSProperty& PaddingInlineStart::ResolveDirectionAwarePropertyInternal(
    WritingDirectionMode writing_direction) const {
  return CSSDirectionAwareResolver::ResolveInlineStart(writing_direction,
      CSSDirectionAwareResolver::PhysicalPaddingMapping());
}
bool PaddingInlineStart::IsInSameLogicalPropertyGroupWithDifferentMappingLogic(
    CSSPropertyID id) const {
  return CSSDirectionAwareResolver::PhysicalPaddingMapping().Contains(id);
}
  // padding-left
const char* PaddingLeft::GetPropertyName() const {
  return "padding-left";
}
const AtomicString& PaddingLeft::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("padding-left"_s));
  return name;
}
const char* PaddingLeft::GetJSPropertyName() const {
  return "paddingLeft";
}
bool PaddingLeft::IsInSameLogicalPropertyGroupWithDifferentMappingLogic(
    CSSPropertyID id) const {
  return CSSDirectionAwareResolver::LogicalPaddingMapping().Contains(id);
}
    void PaddingLeft::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetPaddingLeft(ComputedStyleInitialValues::InitialPaddingLeft());
}
void PaddingLeft::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetPaddingLeft(state.ParentStyle()->PaddingLeft());
}
void PaddingLeft::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetPaddingLeft(StyleBuilderConverter::ConvertLength(state, value));
}
  // padding-right
const char* PaddingRight::GetPropertyName() const {
  return "padding-right";
}
const AtomicString& PaddingRight::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("padding-right"_s));
  return name;
}
const char* PaddingRight::GetJSPropertyName() const {
  return "paddingRight";
}
bool PaddingRight::IsInSameLogicalPropertyGroupWithDifferentMappingLogic(
    CSSPropertyID id) const {
  return CSSDirectionAwareResolver::LogicalPaddingMapping().Contains(id);
}
    void PaddingRight::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetPaddingRight(ComputedStyleInitialValues::InitialPaddingRight());
}
void PaddingRight::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetPaddingRight(state.ParentStyle()->PaddingRight());
}
void PaddingRight::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetPaddingRight(StyleBuilderConverter::ConvertLength(state, value));
}
  // padding-top
const char* PaddingTop::GetPropertyName() const {
  return "padding-top";
}
const AtomicString& PaddingTop::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("padding-top"_s));
  return name;
}
const char* PaddingTop::GetJSPropertyName() const {
  return "paddingTop";
}
bool PaddingTop::IsInSameLogicalPropertyGroupWithDifferentMappingLogic(
    CSSPropertyID id) const {
  return CSSDirectionAwareResolver::LogicalPaddingMapping().Contains(id);
}
    void PaddingTop::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetPaddingTop(ComputedStyleInitialValues::InitialPaddingTop());
}
void PaddingTop::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetPaddingTop(state.ParentStyle()->PaddingTop());
}
void PaddingTop::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetPaddingTop(StyleBuilderConverter::ConvertLength(state, value));
}
  // page
const char* Page::GetPropertyName() const {
  return "page";
}
const AtomicString& Page::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("page"_s));
  return name;
}
const char* Page::GetJSPropertyName() const {
  return "page";
}
    void Page::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetPage(ComputedStyleInitialValues::InitialPage());
}
void Page::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetPage(state.ParentStyle()->Page());
}
void Page::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetPage(StyleBuilderConverter::ConvertPage(state, value));
}
  // page-orientation
const char* PageOrientation::GetPropertyName() const {
  return "page-orientation";
}
const AtomicString& PageOrientation::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("page-orientation"_s));
  return name;
}
const char* PageOrientation::GetJSPropertyName() const {
  return "pageOrientation";
}
    void PageOrientation::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetPageOrientation(ComputedStyleInitialValues::InitialPageOrientation());
}
void PageOrientation::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetPageOrientation(state.ParentStyle()->GetPageOrientation());
}
void PageOrientation::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetPageOrientation(To<CSSIdentifierValue>(value).ConvertTo<webf::PageOrientation>());
}
  // perspective
const char* Perspective::GetPropertyName() const {
  return "perspective";
}
const AtomicString& Perspective::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("perspective"_s));
  return name;
}
const char* Perspective::GetJSPropertyName() const {
  return "perspective";
}
    void Perspective::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetPerspective(ComputedStyleInitialValues::InitialPerspective());
}
void Perspective::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetPerspective(state.ParentStyle()->Perspective());
}
void Perspective::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetPerspective(StyleBuilderConverter::ConvertPerspective(state, value));
}
  // perspective-origin
const char* PerspectiveOrigin::GetPropertyName() const {
  return "perspective-origin";
}
const AtomicString& PerspectiveOrigin::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("perspective-origin"_s));
  return name;
}
const char* PerspectiveOrigin::GetJSPropertyName() const {
  return "perspectiveOrigin";
}
    void PerspectiveOrigin::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetPerspectiveOrigin(ComputedStyleInitialValues::InitialPerspectiveOrigin());
}
void PerspectiveOrigin::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetPerspectiveOrigin(state.ParentStyle()->PerspectiveOrigin());
}
void PerspectiveOrigin::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetPerspectiveOrigin(StyleBuilderConverter::ConvertPosition(state, value));
}
  // pointer-events
const char* PointerEvents::GetPropertyName() const {
  return "pointer-events";
}
const AtomicString& PointerEvents::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("pointer-events"_s));
  return name;
}
const char* PointerEvents::GetJSPropertyName() const {
  return "pointerEvents";
}
    void PointerEvents::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetPointerEvents(ComputedStyleInitialValues::InitialPointerEvents());
state.StyleBuilder().SetPointerEventsIsInherited(false);
}
void PointerEvents::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetPointerEvents(state.ParentStyle()->PointerEvents());
state.StyleBuilder().SetPointerEventsIsInherited(true);
}
void PointerEvents::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetPointerEvents(To<CSSIdentifierValue>(value).ConvertTo<webf::EPointerEvents>());
state.StyleBuilder().SetPointerEventsIsInherited(false);
}
  // popover-hide-delay
const char* PopoverHideDelay::GetPropertyName() const {
  return "popover-hide-delay";
}
const AtomicString& PopoverHideDelay::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("popover-hide-delay"_s));
  return name;
}
const char* PopoverHideDelay::GetJSPropertyName() const {
  return "popoverHideDelay";
}
    void PopoverHideDelay::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetPopoverHideDelay(ComputedStyleInitialValues::InitialPopoverHideDelay());
}
void PopoverHideDelay::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetPopoverHideDelay(state.ParentStyle()->PopoverHideDelay());
}
void PopoverHideDelay::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetPopoverHideDelay(StyleBuilderConverter::ConvertTimeValue(state, value));
}
  // popover-show-delay
const char* PopoverShowDelay::GetPropertyName() const {
  return "popover-show-delay";
}
const AtomicString& PopoverShowDelay::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("popover-show-delay"_s));
  return name;
}
const char* PopoverShowDelay::GetJSPropertyName() const {
  return "popoverShowDelay";
}
    void PopoverShowDelay::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetPopoverShowDelay(ComputedStyleInitialValues::InitialPopoverShowDelay());
}
void PopoverShowDelay::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetPopoverShowDelay(state.ParentStyle()->PopoverShowDelay());
}
void PopoverShowDelay::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetPopoverShowDelay(StyleBuilderConverter::ConvertTimeValue(state, value));
}
  // prefix
const char* Prefix::GetPropertyName() const {
  return "prefix";
}
const AtomicString& Prefix::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("prefix"_s));
  return name;
}
const char* Prefix::GetJSPropertyName() const {
  return "prefix";
}
  // quotes
const char* Quotes::GetPropertyName() const {
  return "quotes";
}
const AtomicString& Quotes::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("quotes"_s));
  return name;
}
const char* Quotes::GetJSPropertyName() const {
  return "quotes";
}
    void Quotes::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetQuotes(ComputedStyleInitialValues::InitialQuotes());
}
void Quotes::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetQuotes(state.ParentStyle()->Quotes());
}
void Quotes::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetQuotes(StyleBuilderConverter::ConvertQuotes(state, value));
}
  // range
const char* Range::GetPropertyName() const {
  return "range";
}
const AtomicString& Range::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("range"_s));
  return name;
}
const char* Range::GetJSPropertyName() const {
  return "range";
}
  // resize
const char* Resize::GetPropertyName() const {
  return "resize";
}
const AtomicString& Resize::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("resize"_s));
  return name;
}
const char* Resize::GetJSPropertyName() const {
  return "resize";
}
    void Resize::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetResize(ComputedStyleInitialValues::InitialResize());
}
void Resize::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetResize(state.ParentStyle()->Resize());
}
  // right
const char* Right::GetPropertyName() const {
  return "right";
}
const AtomicString& Right::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("right"_s));
  return name;
}
const char* Right::GetJSPropertyName() const {
  return "right";
}
bool Right::IsInSameLogicalPropertyGroupWithDifferentMappingLogic(
    CSSPropertyID id) const {
  return CSSDirectionAwareResolver::LogicalInsetMapping().Contains(id);
}
    void Right::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetRight(ComputedStyleInitialValues::InitialRight());
}
void Right::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetRight(state.ParentStyle()->Right());
}
void Right::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetRight(StyleBuilderConverter::ConvertLengthOrAuto(state, value));
}
  // rotate
const char* Rotate::GetPropertyName() const {
  return "rotate";
}
const AtomicString& Rotate::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("rotate"_s));
  return name;
}
const char* Rotate::GetJSPropertyName() const {
  return "rotate";
}
    void Rotate::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetRotate(ComputedStyleInitialValues::InitialRotate());
}
void Rotate::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetRotate(state.ParentStyle()->Rotate());
}
void Rotate::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetRotate(StyleBuilderConverter::ConvertRotate(state, value));
}
  // row-gap
const char* RowGap::GetPropertyName() const {
  return "row-gap";
}
const AtomicString& RowGap::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("row-gap"_s));
  return name;
}
const char* RowGap::GetJSPropertyName() const {
  return "rowGap";
}
    void RowGap::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetRowGap(ComputedStyleInitialValues::InitialRowGap());
}
void RowGap::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetRowGap(state.ParentStyle()->RowGap());
}
void RowGap::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetRowGap(StyleBuilderConverter::ConvertGapLength(state, value));
}
  // scale
const char* Scale::GetPropertyName() const {
  return "scale";
}
const AtomicString& Scale::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("scale"_s));
  return name;
}
const char* Scale::GetJSPropertyName() const {
  return "scale";
}
    void Scale::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetScale(ComputedStyleInitialValues::InitialScale());
}
void Scale::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetScale(state.ParentStyle()->Scale());
}
void Scale::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetScale(StyleBuilderConverter::ConvertScale(state, value));
}
  // size
const char* Size::GetPropertyName() const {
  return "size";
}
const AtomicString& Size::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("size"_s));
  return name;
}
const char* Size::GetJSPropertyName() const {
  return "size";
}
  // size-adjust
const char* SizeAdjust::GetPropertyName() const {
  return "size-adjust";
}
const AtomicString& SizeAdjust::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("size-adjust"_s));
  return name;
}
const char* SizeAdjust::GetJSPropertyName() const {
  return "sizeAdjust";
}
  // speak
const char* Speak::GetPropertyName() const {
  return "speak";
}
const AtomicString& Speak::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("speak"_s));
  return name;
}
const char* Speak::GetJSPropertyName() const {
  return "speak";
}
    void Speak::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetSpeak(ComputedStyleInitialValues::InitialSpeak());
}
void Speak::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetSpeak(state.ParentStyle()->Speak());
}
void Speak::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetSpeak(To<CSSIdentifierValue>(value).ConvertTo<webf::ESpeak>());
}
  // speak-as
const char* SpeakAs::GetPropertyName() const {
  return "speak-as";
}
const AtomicString& SpeakAs::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("speak-as"_s));
  return name;
}
const char* SpeakAs::GetJSPropertyName() const {
  return "speakAs";
}
  // src
const char* Src::GetPropertyName() const {
  return "src";
}
const AtomicString& Src::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("src"_s));
  return name;
}
const char* Src::GetJSPropertyName() const {
  return "src";
}
  // stop-opacity
const char* StopOpacity::GetPropertyName() const {
  return "stop-opacity";
}
const AtomicString& StopOpacity::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("stop-opacity"_s));
  return name;
}
const char* StopOpacity::GetJSPropertyName() const {
  return "stopOpacity";
}
    void StopOpacity::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetStopOpacity(ComputedStyleInitialValues::InitialStopOpacity());
}
void StopOpacity::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetStopOpacity(state.ParentStyle()->StopOpacity());
}
void StopOpacity::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetStopOpacity(StyleBuilderConverter::ConvertAlpha(state, value));
}
  // suffix
const char* Suffix::GetPropertyName() const {
  return "suffix";
}
const AtomicString& Suffix::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("suffix"_s));
  return name;
}
const char* Suffix::GetJSPropertyName() const {
  return "suffix";
}
  // symbols
const char* Symbols::GetPropertyName() const {
  return "symbols";
}
const AtomicString& Symbols::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("symbols"_s));
  return name;
}
const char* Symbols::GetJSPropertyName() const {
  return "symbols";
}
  // syntax
const char* Syntax::GetPropertyName() const {
  return "syntax";
}
const AtomicString& Syntax::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("syntax"_s));
  return name;
}
const char* Syntax::GetJSPropertyName() const {
  return "syntax";
}
  // system
const char* System::GetPropertyName() const {
  return "system";
}
const AtomicString& System::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("system"_s));
  return name;
}
const char* System::GetJSPropertyName() const {
  return "system";
}
  // tab-size
const char* TabSize::GetPropertyName() const {
  return "tab-size";
}
const AtomicString& TabSize::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("tab-size"_s));
  return name;
}
const char* TabSize::GetJSPropertyName() const {
  return "tabSize";
}
    void TabSize::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetTabSize(ComputedStyleInitialValues::InitialTabSize());
}
void TabSize::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetTabSize(state.ParentStyle()->GetTabSize());
}
void TabSize::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetTabSize(StyleBuilderConverter::ConvertLengthOrTabSpaces(state, value));
}
  // table-layout
const char* TableLayout::GetPropertyName() const {
  return "table-layout";
}
const AtomicString& TableLayout::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("table-layout"_s));
  return name;
}
const char* TableLayout::GetJSPropertyName() const {
  return "tableLayout";
}
    void TableLayout::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetTableLayout(ComputedStyleInitialValues::InitialTableLayout());
}
void TableLayout::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetTableLayout(state.ParentStyle()->TableLayout());
}
void TableLayout::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetTableLayout(To<CSSIdentifierValue>(value).ConvertTo<webf::ETableLayout>());
}
  // text-align
const char* TextAlign::GetPropertyName() const {
  return "text-align";
}
const AtomicString& TextAlign::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("text-align"_s));
  return name;
}
const char* TextAlign::GetJSPropertyName() const {
  return "textAlign";
}
    void TextAlign::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetTextAlign(ComputedStyleInitialValues::InitialTextAlign());
}
void TextAlign::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetTextAlign(state.ParentStyle()->GetTextAlign());
}
  // text-align-last
const char* TextAlignLast::GetPropertyName() const {
  return "text-align-last";
}
const AtomicString& TextAlignLast::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("text-align-last"_s));
  return name;
}
const char* TextAlignLast::GetJSPropertyName() const {
  return "textAlignLast";
}
    void TextAlignLast::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetTextAlignLast(ComputedStyleInitialValues::InitialTextAlignLast());
}
void TextAlignLast::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetTextAlignLast(state.ParentStyle()->TextAlignLast());
}
void TextAlignLast::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetTextAlignLast(To<CSSIdentifierValue>(value).ConvertTo<webf::ETextAlignLast>());
}
  // text-anchor
const char* TextAnchor::GetPropertyName() const {
  return "text-anchor";
}
const AtomicString& TextAnchor::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("text-anchor"_s));
  return name;
}
const char* TextAnchor::GetJSPropertyName() const {
  return "textAnchor";
}
    void TextAnchor::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetTextAnchor(ComputedStyleInitialValues::InitialTextAnchor());
}
void TextAnchor::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetTextAnchor(state.ParentStyle()->TextAnchor());
}
void TextAnchor::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetTextAnchor(To<CSSIdentifierValue>(value).ConvertTo<webf::ETextAnchor>());
}
  // text-box-edge
const char* TextBoxEdge::GetPropertyName() const {
  return "text-box-edge";
}
const AtomicString& TextBoxEdge::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("text-box-edge"_s));
  return name;
}
const char* TextBoxEdge::GetJSPropertyName() const {
  return "textBoxEdge";
}
    void TextBoxEdge::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetTextBoxEdge(ComputedStyleInitialValues::InitialTextBoxEdge());
}
void TextBoxEdge::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetTextBoxEdge(state.ParentStyle()->GetTextBoxEdge());
}
void TextBoxEdge::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetTextBoxEdge(StyleBuilderConverter::ConvertTextBoxEdge(state, value));
}
  // text-box-trim
const char* TextBoxTrim::GetPropertyName() const {
  return "text-box-trim";
}
const AtomicString& TextBoxTrim::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("text-box-trim"_s));
  return name;
}
const char* TextBoxTrim::GetJSPropertyName() const {
  return "textBoxTrim";
}
    void TextBoxTrim::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetTextBoxTrim(ComputedStyleInitialValues::InitialTextBoxTrim());
}
void TextBoxTrim::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetTextBoxTrim(state.ParentStyle()->TextBoxTrim());
}
void TextBoxTrim::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetTextBoxTrim(To<CSSIdentifierValue>(value).ConvertTo<webf::ETextBoxTrim>());
}
  // text-combine-upright
const char* TextCombineUpright::GetPropertyName() const {
  return "text-combine-upright";
}
const AtomicString& TextCombineUpright::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("text-combine-upright"_s));
  return name;
}
const char* TextCombineUpright::GetJSPropertyName() const {
  return "textCombineUpright";
}
    void TextCombineUpright::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetTextCombine(ComputedStyleInitialValues::InitialTextCombine());
}
void TextCombineUpright::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetTextCombine(state.ParentStyle()->TextCombine());
}
void TextCombineUpright::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetTextCombine(To<CSSIdentifierValue>(value).ConvertTo<webf::ETextCombine>());
}
  // text-decoration-color
const char* TextDecorationColor::GetPropertyName() const {
  return "text-decoration-color";
}
const AtomicString& TextDecorationColor::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("text-decoration-color"_s));
  return name;
}
const char* TextDecorationColor::GetJSPropertyName() const {
  return "textDecorationColor";
}
    void TextDecorationColor::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetTextDecorationColor(ComputedStyleInitialValues::InitialTextDecorationColor());
}
void TextDecorationColor::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetTextDecorationColor(state.ParentStyle()->TextDecorationColor());
}
void TextDecorationColor::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetTextDecorationColor(StyleBuilderConverter::ConvertStyleColor(state, value, false));
}
  // text-decoration-line
const char* TextDecorationLine::GetPropertyName() const {
  return "text-decoration-line";
}
const AtomicString& TextDecorationLine::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("text-decoration-line"_s));
  return name;
}
const char* TextDecorationLine::GetJSPropertyName() const {
  return "textDecorationLine";
}
    void TextDecorationLine::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetTextDecorationLine(ComputedStyleInitialValues::InitialTextDecorationLine());
}
void TextDecorationLine::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetTextDecorationLine(state.ParentStyle()->GetTextDecorationLine());
}
void TextDecorationLine::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetTextDecorationLine(StyleBuilderConverter::ConvertFlags<webf::TextDecorationLine>(state, value));
}
  // text-decoration-skip-ink
const char* TextDecorationSkipInk::GetPropertyName() const {
  return "text-decoration-skip-ink";
}
const AtomicString& TextDecorationSkipInk::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("text-decoration-skip-ink"_s));
  return name;
}
const char* TextDecorationSkipInk::GetJSPropertyName() const {
  return "textDecorationSkipInk";
}
    void TextDecorationSkipInk::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetTextDecorationSkipInk(ComputedStyleInitialValues::InitialTextDecorationSkipInk());
}
void TextDecorationSkipInk::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetTextDecorationSkipInk(state.ParentStyle()->TextDecorationSkipInk());
}
void TextDecorationSkipInk::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetTextDecorationSkipInk(To<CSSIdentifierValue>(value).ConvertTo<webf::ETextDecorationSkipInk>());
}
  // text-decoration-style
const char* TextDecorationStyle::GetPropertyName() const {
  return "text-decoration-style";
}
const AtomicString& TextDecorationStyle::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("text-decoration-style"_s));
  return name;
}
const char* TextDecorationStyle::GetJSPropertyName() const {
  return "textDecorationStyle";
}
    void TextDecorationStyle::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetTextDecorationStyle(ComputedStyleInitialValues::InitialTextDecorationStyle());
}
void TextDecorationStyle::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetTextDecorationStyle(state.ParentStyle()->TextDecorationStyle());
}
void TextDecorationStyle::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetTextDecorationStyle(To<CSSIdentifierValue>(value).ConvertTo<webf::ETextDecorationStyle>());
}
  // text-decoration-thickness
const char* TextDecorationThickness::GetPropertyName() const {
  return "text-decoration-thickness";
}
const AtomicString& TextDecorationThickness::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("text-decoration-thickness"_s));
  return name;
}
const char* TextDecorationThickness::GetJSPropertyName() const {
  return "textDecorationThickness";
}
    void TextDecorationThickness::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetTextDecorationThickness(ComputedStyleInitialValues::InitialTextDecorationThickness());
}
void TextDecorationThickness::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetTextDecorationThickness(state.ParentStyle()->GetTextDecorationThickness());
}
void TextDecorationThickness::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetTextDecorationThickness(StyleBuilderConverter::ConvertTextDecorationThickness(state, value));
}
  // text-emphasis-color
const char* TextEmphasisColor::GetPropertyName() const {
  return "text-emphasis-color";
}
const AtomicString& TextEmphasisColor::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("text-emphasis-color"_s));
  return name;
}
const char* TextEmphasisColor::GetJSPropertyName() const {
  return "textEmphasisColor";
}
    void TextEmphasisColor::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetTextEmphasisColor(ComputedStyleInitialValues::InitialTextEmphasisColor());
}
void TextEmphasisColor::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetTextEmphasisColor(state.ParentStyle()->TextEmphasisColor());
}
void TextEmphasisColor::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetTextEmphasisColor(StyleBuilderConverter::ConvertStyleColor(state, value, false));
}
  // text-emphasis-position
const char* TextEmphasisPosition::GetPropertyName() const {
  return "text-emphasis-position";
}
const AtomicString& TextEmphasisPosition::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("text-emphasis-position"_s));
  return name;
}
const char* TextEmphasisPosition::GetJSPropertyName() const {
  return "textEmphasisPosition";
}
    void TextEmphasisPosition::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetTextEmphasisPosition(ComputedStyleInitialValues::InitialTextEmphasisPosition());
}
void TextEmphasisPosition::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetTextEmphasisPosition(state.ParentStyle()->GetTextEmphasisPosition());
}
void TextEmphasisPosition::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetTextEmphasisPosition(StyleBuilderConverter::ConvertTextTextEmphasisPosition(state, value));
}
  // text-emphasis-style
const char* TextEmphasisStyle::GetPropertyName() const {
  return "text-emphasis-style";
}
const AtomicString& TextEmphasisStyle::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("text-emphasis-style"_s));
  return name;
}
const char* TextEmphasisStyle::GetJSPropertyName() const {
  return "textEmphasisStyle";
}
  // text-indent
const char* TextIndent::GetPropertyName() const {
  return "text-indent";
}
const AtomicString& TextIndent::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("text-indent"_s));
  return name;
}
const char* TextIndent::GetJSPropertyName() const {
  return "textIndent";
}
    void TextIndent::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetTextIndent(ComputedStyleInitialValues::InitialTextIndent());
}
void TextIndent::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetTextIndent(state.ParentStyle()->TextIndent());
}
  // text-overflow
const char* TextOverflow::GetPropertyName() const {
  return "text-overflow";
}
const AtomicString& TextOverflow::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("text-overflow"_s));
  return name;
}
const char* TextOverflow::GetJSPropertyName() const {
  return "textOverflow";
}
    void TextOverflow::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetTextOverflow(ComputedStyleInitialValues::InitialTextOverflow());
}
void TextOverflow::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetTextOverflow(state.ParentStyle()->TextOverflow());
}
void TextOverflow::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetTextOverflow(To<CSSIdentifierValue>(value).ConvertTo<webf::ETextOverflow>());
}
  // text-shadow
const char* TextShadow::GetPropertyName() const {
  return "text-shadow";
}
const AtomicString& TextShadow::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("text-shadow"_s));
  return name;
}
const char* TextShadow::GetJSPropertyName() const {
  return "textShadow";
}
    void TextShadow::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetTextShadow(ComputedStyleInitialValues::InitialTextShadow());
}
void TextShadow::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetTextShadow(state.ParentStyle()->TextShadow());
}
void TextShadow::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetTextShadow(StyleBuilderConverter::ConvertShadowList(state, value));
}
  // text-transform
const char* TextTransform::GetPropertyName() const {
  return "text-transform";
}
const AtomicString& TextTransform::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("text-transform"_s));
  return name;
}
const char* TextTransform::GetJSPropertyName() const {
  return "textTransform";
}
    void TextTransform::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetTextTransform(ComputedStyleInitialValues::InitialTextTransform());
state.StyleBuilder().SetTextTransformIsInherited(false);
}
void TextTransform::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetTextTransform(state.ParentStyle()->TextTransform());
state.StyleBuilder().SetTextTransformIsInherited(true);
}
void TextTransform::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetTextTransform(To<CSSIdentifierValue>(value).ConvertTo<webf::ETextTransform>());
state.StyleBuilder().SetTextTransformIsInherited(false);
}
  // text-underline-offset
const char* TextUnderlineOffset::GetPropertyName() const {
  return "text-underline-offset";
}
const AtomicString& TextUnderlineOffset::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("text-underline-offset"_s));
  return name;
}
const char* TextUnderlineOffset::GetJSPropertyName() const {
  return "textUnderlineOffset";
}
    void TextUnderlineOffset::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetTextUnderlineOffset(ComputedStyleInitialValues::InitialTextUnderlineOffset());
}
void TextUnderlineOffset::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetTextUnderlineOffset(state.ParentStyle()->TextUnderlineOffset());
}
void TextUnderlineOffset::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetTextUnderlineOffset(StyleBuilderConverter::ConvertTextUnderlineOffset(state, value));
}
  // text-underline-position
const char* TextUnderlinePosition::GetPropertyName() const {
  return "text-underline-position";
}
const AtomicString& TextUnderlinePosition::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("text-underline-position"_s));
  return name;
}
const char* TextUnderlinePosition::GetJSPropertyName() const {
  return "textUnderlinePosition";
}
    void TextUnderlinePosition::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetTextUnderlinePosition(ComputedStyleInitialValues::InitialTextUnderlinePosition());
}
void TextUnderlinePosition::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetTextUnderlinePosition(state.ParentStyle()->GetTextUnderlinePosition());
}
void TextUnderlinePosition::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetTextUnderlinePosition(StyleBuilderConverter::ConvertTextUnderlinePosition(state, value));
}
  // text-wrap
const char* TextWrap::GetPropertyName() const {
  return "text-wrap";
}
const AtomicString& TextWrap::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("text-wrap"_s));
  return name;
}
const char* TextWrap::GetJSPropertyName() const {
  return "textWrap";
}
    void TextWrap::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetTextWrap(ComputedStyleInitialValues::InitialTextWrap());
}
void TextWrap::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetTextWrap(state.ParentStyle()->GetTextWrap());
}
void TextWrap::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetTextWrap(To<CSSIdentifierValue>(value).ConvertTo<webf::TextWrap>());
}
  // timeline-scope
const char* TimelineScope::GetPropertyName() const {
  return "timeline-scope";
}
const AtomicString& TimelineScope::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("timeline-scope"_s));
  return name;
}
const char* TimelineScope::GetJSPropertyName() const {
  return "timelineScope";
}
    void TimelineScope::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetTimelineScope(ComputedStyleInitialValues::InitialTimelineScope());
}
void TimelineScope::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetTimelineScope(state.ParentStyle()->TimelineScope());
}
void TimelineScope::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetTimelineScope(StyleBuilderConverter::ConvertTimelineScope(state, value));
}
  // top
const char* Top::GetPropertyName() const {
  return "top";
}
const AtomicString& Top::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("top"_s));
  return name;
}
const char* Top::GetJSPropertyName() const {
  return "top";
}
bool Top::IsInSameLogicalPropertyGroupWithDifferentMappingLogic(
    CSSPropertyID id) const {
  return CSSDirectionAwareResolver::LogicalInsetMapping().Contains(id);
}
    void Top::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetTop(ComputedStyleInitialValues::InitialTop());
}
void Top::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetTop(state.ParentStyle()->Top());
}
void Top::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetTop(StyleBuilderConverter::ConvertLengthOrAuto(state, value));
}
  // touch-action
const char* TouchAction::GetPropertyName() const {
  return "touch-action";
}
const AtomicString& TouchAction::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("touch-action"_s));
  return name;
}
const char* TouchAction::GetJSPropertyName() const {
  return "touchAction";
}
    void TouchAction::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetTouchAction(ComputedStyleInitialValues::InitialTouchAction());
}
void TouchAction::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetTouchAction(state.ParentStyle()->GetTouchAction());
}
void TouchAction::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetTouchAction(StyleBuilderConverter::ConvertFlags<webf::TouchAction>(state, value));
}
  // transform
const char* Transform::GetPropertyName() const {
  return "transform";
}
const AtomicString& Transform::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("transform"_s));
  return name;
}
const char* Transform::GetJSPropertyName() const {
  return "transform";
}
    void Transform::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetTransform(ComputedStyleInitialValues::InitialTransform());
}
void Transform::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetTransform(state.ParentStyle()->Transform());
}
void Transform::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetTransform(StyleBuilderConverter::ConvertTransformOperations(state, value));
}
  // transform-box
const char* TransformBox::GetPropertyName() const {
  return "transform-box";
}
const AtomicString& TransformBox::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("transform-box"_s));
  return name;
}
const char* TransformBox::GetJSPropertyName() const {
  return "transformBox";
}
    void TransformBox::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetTransformBox(ComputedStyleInitialValues::InitialTransformBox());
}
void TransformBox::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetTransformBox(state.ParentStyle()->TransformBox());
}
void TransformBox::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetTransformBox(To<CSSIdentifierValue>(value).ConvertTo<webf::ETransformBox>());
}
  // transform-origin
const char* TransformOrigin::GetPropertyName() const {
  return "transform-origin";
}
const AtomicString& TransformOrigin::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("transform-origin"_s));
  return name;
}
const char* TransformOrigin::GetJSPropertyName() const {
  return "transformOrigin";
}
    void TransformOrigin::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetTransformOrigin(ComputedStyleInitialValues::InitialTransformOrigin());
}
void TransformOrigin::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetTransformOrigin(state.ParentStyle()->GetTransformOrigin());
}
void TransformOrigin::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetTransformOrigin(StyleBuilderConverter::ConvertTransformOrigin(state, value));
}
  // transform-style
const char* TransformStyle::GetPropertyName() const {
  return "transform-style";
}
const AtomicString& TransformStyle::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("transform-style"_s));
  return name;
}
const char* TransformStyle::GetJSPropertyName() const {
  return "transformStyle";
}
    void TransformStyle::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetTransformStyle3D(ComputedStyleInitialValues::InitialTransformStyle3D());
}
void TransformStyle::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetTransformStyle3D(state.ParentStyle()->TransformStyle3D());
}
void TransformStyle::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetTransformStyle3D(To<CSSIdentifierValue>(value).ConvertTo<webf::ETransformStyle3D>());
}
  // transition-behavior
const char* TransitionBehavior::GetPropertyName() const {
  return "transition-behavior";
}
const AtomicString& TransitionBehavior::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("transition-behavior"_s));
  return name;
}
const char* TransitionBehavior::GetJSPropertyName() const {
  return "transitionBehavior";
}
    void TransitionBehavior::ApplyInitial(StyleResolverState& state) const {
  if (!state.StyleBuilder().Transitions())
    return;
  CSSTransitionData& data = state.StyleBuilder().AccessTransitions();
  data.BehaviorList().clear();
  data.BehaviorList().push_back(CSSTransitionData::InitialBehavior());
}
void TransitionBehavior::ApplyInherit(StyleResolverState& state) const {
  const CSSTransitionData* parent_data = state.ParentStyle()->Transitions();
  if (!parent_data)
    ApplyInitial(state);
  else
    state.StyleBuilder().AccessTransitions().BehaviorList() = parent_data->BehaviorList();
}
void TransitionBehavior::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  const CSSValueList& list = To<CSSValueList>(value);
  CSSTransitionData& data = state.StyleBuilder().AccessTransitions();
  data.BehaviorList().clear();
  data.BehaviorList().reserve(list.length());
  for (const auto& list_value : list) {
    const auto& item = *list_value;
    data.BehaviorList().push_back(CSSToStyleMap::MapAnimationBehavior(state, item));
  }
}
  // transition-delay
const char* TransitionDelay::GetPropertyName() const {
  return "transition-delay";
}
const AtomicString& TransitionDelay::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("transition-delay"_s));
  return name;
}
const char* TransitionDelay::GetJSPropertyName() const {
  return "transitionDelay";
}
    void TransitionDelay::ApplyInitial(StyleResolverState& state) const {
  if (!state.StyleBuilder().Transitions())
    return;
  CSSTransitionData& data = state.StyleBuilder().AccessTransitions();
  data.DelayStartList().clear();
  data.DelayStartList().push_back(CSSTransitionData::InitialDelayStart());
}
void TransitionDelay::ApplyInherit(StyleResolverState& state) const {
  const CSSTransitionData* parent_data = state.ParentStyle()->Transitions();
  if (!parent_data)
    ApplyInitial(state);
  else
    state.StyleBuilder().AccessTransitions().DelayStartList() = parent_data->DelayStartList();
}
void TransitionDelay::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  const CSSValueList& list = To<CSSValueList>(value);
  CSSTransitionData& data = state.StyleBuilder().AccessTransitions();
  data.DelayStartList().clear();
  data.DelayStartList().reserve(list.length());
  for (const auto& list_value : list) {
    const auto& item = *list_value;
    data.DelayStartList().push_back(CSSToStyleMap::MapAnimationDelayStart(state, item));
  }
}
  // transition-duration
const char* TransitionDuration::GetPropertyName() const {
  return "transition-duration";
}
const AtomicString& TransitionDuration::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("transition-duration"_s));
  return name;
}
const char* TransitionDuration::GetJSPropertyName() const {
  return "transitionDuration";
}
    void TransitionDuration::ApplyInitial(StyleResolverState& state) const {
  if (!state.StyleBuilder().Transitions())
    return;
  CSSTransitionData& data = state.StyleBuilder().AccessTransitions();
  data.DurationList().clear();
  data.DurationList().push_back(CSSTransitionData::InitialDuration());
}
void TransitionDuration::ApplyInherit(StyleResolverState& state) const {
  const CSSTransitionData* parent_data = state.ParentStyle()->Transitions();
  if (!parent_data)
    ApplyInitial(state);
  else
    state.StyleBuilder().AccessTransitions().DurationList() = parent_data->DurationList();
}
void TransitionDuration::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  const CSSValueList& list = To<CSSValueList>(value);
  CSSTransitionData& data = state.StyleBuilder().AccessTransitions();
  data.DurationList().clear();
  data.DurationList().reserve(list.length());
  for (const auto& list_value : list) {
    const auto& item = *list_value;
    data.DurationList().push_back(CSSToStyleMap::MapAnimationDuration(state, item));
  }
}
  // transition-property
const char* TransitionProperty::GetPropertyName() const {
  return "transition-property";
}
const AtomicString& TransitionProperty::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("transition-property"_s));
  return name;
}
const char* TransitionProperty::GetJSPropertyName() const {
  return "transitionProperty";
}
    void TransitionProperty::ApplyInitial(StyleResolverState& state) const {
  if (!state.StyleBuilder().Transitions())
    return;
  CSSTransitionData& data = state.StyleBuilder().AccessTransitions();
  data.PropertyList().clear();
  data.PropertyList().push_back(CSSTransitionData::InitialProperty());
}
void TransitionProperty::ApplyInherit(StyleResolverState& state) const {
  const CSSTransitionData* parent_data = state.ParentStyle()->Transitions();
  if (!parent_data)
    ApplyInitial(state);
  else
    state.StyleBuilder().AccessTransitions().PropertyList() = parent_data->PropertyList();
}
void TransitionProperty::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  const CSSValueList& list = To<CSSValueList>(value);
  CSSTransitionData& data = state.StyleBuilder().AccessTransitions();
  data.PropertyList().clear();
  data.PropertyList().reserve(list.length());
  for (const auto& list_value : list) {
    const auto& item = *list_value;
    data.PropertyList().push_back(CSSToStyleMap::MapAnimationProperty(state, item));
  }
}
  // transition-timing-function
const char* TransitionTimingFunction::GetPropertyName() const {
  return "transition-timing-function";
}
const AtomicString& TransitionTimingFunction::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("transition-timing-function"_s));
  return name;
}
const char* TransitionTimingFunction::GetJSPropertyName() const {
  return "transitionTimingFunction";
}
    void TransitionTimingFunction::ApplyInitial(StyleResolverState& state) const {
  if (!state.StyleBuilder().Transitions())
    return;
  CSSTransitionData& data = state.StyleBuilder().AccessTransitions();
  data.TimingFunctionList().clear();
  data.TimingFunctionList().push_back(CSSTransitionData::InitialTimingFunction());
}
void TransitionTimingFunction::ApplyInherit(StyleResolverState& state) const {
  const CSSTransitionData* parent_data = state.ParentStyle()->Transitions();
  if (!parent_data)
    ApplyInitial(state);
  else
    state.StyleBuilder().AccessTransitions().TimingFunctionList() = parent_data->TimingFunctionList();
}
void TransitionTimingFunction::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  const CSSValueList& list = To<CSSValueList>(value);
  CSSTransitionData& data = state.StyleBuilder().AccessTransitions();
  data.TimingFunctionList().clear();
  data.TimingFunctionList().reserve(list.length());
  for (const auto& list_value : list) {
    const auto& item = *list_value;
    data.TimingFunctionList().push_back(CSSToStyleMap::MapAnimationTimingFunction(state, item));
  }
}
  // types
const char* Types::GetPropertyName() const {
  return "types";
}
const AtomicString& Types::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("types"_s));
  return name;
}
const char* Types::GetJSPropertyName() const {
  return "types";
}
  // unicode-range
const char* UnicodeRange::GetPropertyName() const {
  return "unicode-range";
}
const AtomicString& UnicodeRange::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("unicode-range"_s));
  return name;
}
const char* UnicodeRange::GetJSPropertyName() const {
  return "unicodeRange";
}
  // user-select
const char* UserSelect::GetPropertyName() const {
  return "user-select";
}
const AtomicString& UserSelect::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("user-select"_s));
  return name;
}
const char* UserSelect::GetJSPropertyName() const {
  return "userSelect";
}
    void UserSelect::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetUserSelect(ComputedStyleInitialValues::InitialUserSelect());
}
void UserSelect::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetUserSelect(state.ParentStyle()->UserSelect());
}
void UserSelect::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetUserSelect(To<CSSIdentifierValue>(value).ConvertTo<webf::EUserSelect>());
}
  // vertical-align
const char* VerticalAlign::GetPropertyName() const {
  return "vertical-align";
}
const AtomicString& VerticalAlign::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("vertical-align"_s));
  return name;
}
const char* VerticalAlign::GetJSPropertyName() const {
  return "verticalAlign";
}
  // visibility
const char* Visibility::GetPropertyName() const {
  return "visibility";
}
const AtomicString& Visibility::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("visibility"_s));
  return name;
}
const char* Visibility::GetJSPropertyName() const {
  return "visibility";
}
    void Visibility::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetVisibility(ComputedStyleInitialValues::InitialVisibility());
state.StyleBuilder().SetVisibilityIsInherited(false);
}
void Visibility::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetVisibility(state.ParentStyle()->Visibility());
state.StyleBuilder().SetVisibilityIsInherited(true);
}
void Visibility::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetVisibility(To<CSSIdentifierValue>(value).ConvertTo<webf::EVisibility>());
state.StyleBuilder().SetVisibilityIsInherited(false);
}
  // -webkit-line-break
const char* WebkitLineBreak::GetPropertyName() const {
  return "-webkit-line-break";
}
const AtomicString& WebkitLineBreak::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("-webkit-line-break"_s));
  return name;
}
const char* WebkitLineBreak::GetJSPropertyName() const {
  return "webkitLineBreak";
}
    void WebkitLineBreak::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetLineBreak(ComputedStyleInitialValues::InitialLineBreak());
}
void WebkitLineBreak::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetLineBreak(state.ParentStyle()->GetLineBreak());
}
void WebkitLineBreak::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetLineBreak(To<CSSIdentifierValue>(value).ConvertTo<webf::LineBreak>());
}
  // -webkit-line-clamp
const char* WebkitLineClamp::GetPropertyName() const {
  return "-webkit-line-clamp";
}
const AtomicString& WebkitLineClamp::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("-webkit-line-clamp"_s));
  return name;
}
const char* WebkitLineClamp::GetJSPropertyName() const {
  return "webkitLineClamp";
}
    void WebkitLineClamp::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetWebkitLineClamp(ComputedStyleInitialValues::InitialWebkitLineClamp());
}
void WebkitLineClamp::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetWebkitLineClamp(state.ParentStyle()->WebkitLineClamp());
}
void WebkitLineClamp::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetWebkitLineClamp(To<CSSPrimitiveValue>(value).ConvertTo<int>(state.CssToLengthConversionData()));
}
  // white-space-collapse
const char* WhiteSpaceCollapse::GetPropertyName() const {
  return "white-space-collapse";
}
const AtomicString& WhiteSpaceCollapse::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("white-space-collapse"_s));
  return name;
}
const char* WhiteSpaceCollapse::GetJSPropertyName() const {
  return "whiteSpaceCollapse";
}
    void WhiteSpaceCollapse::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetWhiteSpaceCollapse(ComputedStyleInitialValues::InitialWhiteSpaceCollapse());
}
void WhiteSpaceCollapse::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetWhiteSpaceCollapse(state.ParentStyle()->GetWhiteSpaceCollapse());
}
void WhiteSpaceCollapse::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetWhiteSpaceCollapse(To<CSSIdentifierValue>(value).ConvertTo<webf::WhiteSpaceCollapse>());
}
  // widows
const char* Widows::GetPropertyName() const {
  return "widows";
}
const AtomicString& Widows::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("widows"_s));
  return name;
}
const char* Widows::GetJSPropertyName() const {
  return "widows";
}
    void Widows::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetWidows(ComputedStyleInitialValues::InitialWidows());
}
void Widows::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetWidows(state.ParentStyle()->Widows());
}
void Widows::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetWidows(To<CSSPrimitiveValue>(value).ConvertTo<short>(state.CssToLengthConversionData()));
}
  // width
const char* Width::GetPropertyName() const {
  return "width";
}
const AtomicString& Width::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("width"_s));
  return name;
}
const char* Width::GetJSPropertyName() const {
  return "width";
}
bool Width::IsInSameLogicalPropertyGroupWithDifferentMappingLogic(
    CSSPropertyID id) const {
  return CSSDirectionAwareResolver::LogicalSizeMapping().Contains(id);
}
  // will-change
const char* WillChange::GetPropertyName() const {
  return "will-change";
}
const AtomicString& WillChange::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("will-change"_s));
  return name;
}
const char* WillChange::GetJSPropertyName() const {
  return "willChange";
}
  // word-break
const char* WordBreak::GetPropertyName() const {
  return "word-break";
}
const AtomicString& WordBreak::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("word-break"_s));
  return name;
}
const char* WordBreak::GetJSPropertyName() const {
  return "wordBreak";
}
    void WordBreak::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetWordBreak(ComputedStyleInitialValues::InitialWordBreak());
}
void WordBreak::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetWordBreak(state.ParentStyle()->WordBreak());
}
void WordBreak::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetWordBreak(To<CSSIdentifierValue>(value).ConvertTo<webf::EWordBreak>());
}
  // word-spacing
const char* WordSpacing::GetPropertyName() const {
  return "word-spacing";
}
const AtomicString& WordSpacing::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("word-spacing"_s));
  return name;
}
const char* WordSpacing::GetJSPropertyName() const {
  return "wordSpacing";
}
    void WordSpacing::ApplyInitial(StyleResolverState& state) const {
  state.StyleBuilder().SetWordSpacing(ComputedStyleInitialValues::InitialWordSpacing());
}
void WordSpacing::ApplyInherit(StyleResolverState& state) const {
  state.StyleBuilder().SetWordSpacing(state.ParentStyle()->WordSpacing());
}
void WordSpacing::ApplyValue(StyleResolverState& state, const CSSValue& value, ValueMode) const {
  state.StyleBuilder().SetWordSpacing(StyleBuilderConverter::ConvertSpacing(state, value));
}
  // z-index
const char* ZIndex::GetPropertyName() const {
  return "z-index";
}
const AtomicString& ZIndex::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("z-index"_s));
  return name;
}
const char* ZIndex::GetJSPropertyName() const {
  return "zIndex";
}
  // -webkit-border-after
const char* WebkitBorderAfter::GetPropertyName() const {
  return "-webkit-border-after";
}
const AtomicString& WebkitBorderAfter::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("-webkit-border-after"_s));
  return name;
}
const char* WebkitBorderAfter::GetJSPropertyName() const {
  return "webkitBorderAfter";
}
  // -webkit-border-before
const char* WebkitBorderBefore::GetPropertyName() const {
  return "-webkit-border-before";
}
const AtomicString& WebkitBorderBefore::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("-webkit-border-before"_s));
  return name;
}
const char* WebkitBorderBefore::GetJSPropertyName() const {
  return "webkitBorderBefore";
}
  // -webkit-border-end
const char* WebkitBorderEnd::GetPropertyName() const {
  return "-webkit-border-end";
}
const AtomicString& WebkitBorderEnd::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("-webkit-border-end"_s));
  return name;
}
const char* WebkitBorderEnd::GetJSPropertyName() const {
  return "webkitBorderEnd";
}
  // -webkit-border-start
const char* WebkitBorderStart::GetPropertyName() const {
  return "-webkit-border-start";
}
const AtomicString& WebkitBorderStart::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("-webkit-border-start"_s));
  return name;
}
const char* WebkitBorderStart::GetJSPropertyName() const {
  return "webkitBorderStart";
}
  // -webkit-align-content
const char* WebkitAlignContent::GetPropertyName() const {
  return "-webkit-align-content";
}
const AtomicString& WebkitAlignContent::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("-webkit-align-content"_s));
  return name;
}
const char* WebkitAlignContent::GetJSPropertyName() const {
  return "webkitAlignContent";
}
  // -webkit-align-items
const char* WebkitAlignItems::GetPropertyName() const {
  return "-webkit-align-items";
}
const AtomicString& WebkitAlignItems::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("-webkit-align-items"_s));
  return name;
}
const char* WebkitAlignItems::GetJSPropertyName() const {
  return "webkitAlignItems";
}
  // -webkit-align-self
const char* WebkitAlignSelf::GetPropertyName() const {
  return "-webkit-align-self";
}
const AtomicString& WebkitAlignSelf::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("-webkit-align-self"_s));
  return name;
}
const char* WebkitAlignSelf::GetJSPropertyName() const {
  return "webkitAlignSelf";
}
  // -webkit-backface-visibility
const char* WebkitBackfaceVisibility::GetPropertyName() const {
  return "-webkit-backface-visibility";
}
const AtomicString& WebkitBackfaceVisibility::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("-webkit-backface-visibility"_s));
  return name;
}
const char* WebkitBackfaceVisibility::GetJSPropertyName() const {
  return "webkitBackfaceVisibility";
}
  // -webkit-background-clip
const char* WebkitBackgroundClip::GetPropertyName() const {
  return "-webkit-background-clip";
}
const AtomicString& WebkitBackgroundClip::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("-webkit-background-clip"_s));
  return name;
}
const char* WebkitBackgroundClip::GetJSPropertyName() const {
  return "webkitBackgroundClip";
}
  // -webkit-background-origin
const char* WebkitBackgroundOrigin::GetPropertyName() const {
  return "-webkit-background-origin";
}
const AtomicString& WebkitBackgroundOrigin::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("-webkit-background-origin"_s));
  return name;
}
const char* WebkitBackgroundOrigin::GetJSPropertyName() const {
  return "webkitBackgroundOrigin";
}
  // -webkit-background-size
const char* WebkitBackgroundSize::GetPropertyName() const {
  return "-webkit-background-size";
}
const AtomicString& WebkitBackgroundSize::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("-webkit-background-size"_s));
  return name;
}
const char* WebkitBackgroundSize::GetJSPropertyName() const {
  return "webkitBackgroundSize";
}
  // -webkit-border-bottom-left-radius
const char* WebkitBorderBottomLeftRadius::GetPropertyName() const {
  return "-webkit-border-bottom-left-radius";
}
const AtomicString& WebkitBorderBottomLeftRadius::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("-webkit-border-bottom-left-radius"_s));
  return name;
}
const char* WebkitBorderBottomLeftRadius::GetJSPropertyName() const {
  return "webkitBorderBottomLeftRadius";
}
  // -webkit-border-bottom-right-radius
const char* WebkitBorderBottomRightRadius::GetPropertyName() const {
  return "-webkit-border-bottom-right-radius";
}
const AtomicString& WebkitBorderBottomRightRadius::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("-webkit-border-bottom-right-radius"_s));
  return name;
}
const char* WebkitBorderBottomRightRadius::GetJSPropertyName() const {
  return "webkitBorderBottomRightRadius";
}
  // -webkit-border-radius
const char* WebkitBorderRadius::GetPropertyName() const {
  return "-webkit-border-radius";
}
const AtomicString& WebkitBorderRadius::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("-webkit-border-radius"_s));
  return name;
}
const char* WebkitBorderRadius::GetJSPropertyName() const {
  return "webkitBorderRadius";
}
  // -webkit-border-top-left-radius
const char* WebkitBorderTopLeftRadius::GetPropertyName() const {
  return "-webkit-border-top-left-radius";
}
const AtomicString& WebkitBorderTopLeftRadius::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("-webkit-border-top-left-radius"_s));
  return name;
}
const char* WebkitBorderTopLeftRadius::GetJSPropertyName() const {
  return "webkitBorderTopLeftRadius";
}
  // -webkit-border-top-right-radius
const char* WebkitBorderTopRightRadius::GetPropertyName() const {
  return "-webkit-border-top-right-radius";
}
const AtomicString& WebkitBorderTopRightRadius::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("-webkit-border-top-right-radius"_s));
  return name;
}
const char* WebkitBorderTopRightRadius::GetJSPropertyName() const {
  return "webkitBorderTopRightRadius";
}
  // -webkit-box-shadow
const char* WebkitBoxShadow::GetPropertyName() const {
  return "-webkit-box-shadow";
}
const AtomicString& WebkitBoxShadow::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("-webkit-box-shadow"_s));
  return name;
}
const char* WebkitBoxShadow::GetJSPropertyName() const {
  return "webkitBoxShadow";
}
  // -webkit-box-sizing
const char* WebkitBoxSizing::GetPropertyName() const {
  return "-webkit-box-sizing";
}
const AtomicString& WebkitBoxSizing::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("-webkit-box-sizing"_s));
  return name;
}
const char* WebkitBoxSizing::GetJSPropertyName() const {
  return "webkitBoxSizing";
}
  // -webkit-clip-path
const char* WebkitClipPath::GetPropertyName() const {
  return "-webkit-clip-path";
}
const AtomicString& WebkitClipPath::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("-webkit-clip-path"_s));
  return name;
}
const char* WebkitClipPath::GetJSPropertyName() const {
  return "webkitClipPath";
}
  // -webkit-column-count
const char* WebkitColumnCount::GetPropertyName() const {
  return "-webkit-column-count";
}
const AtomicString& WebkitColumnCount::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("-webkit-column-count"_s));
  return name;
}
const char* WebkitColumnCount::GetJSPropertyName() const {
  return "webkitColumnCount";
}
  // -webkit-column-gap
const char* WebkitColumnGap::GetPropertyName() const {
  return "-webkit-column-gap";
}
const AtomicString& WebkitColumnGap::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("-webkit-column-gap"_s));
  return name;
}
const char* WebkitColumnGap::GetJSPropertyName() const {
  return "webkitColumnGap";
}
  // -webkit-column-rule
const char* WebkitColumnRule::GetPropertyName() const {
  return "-webkit-column-rule";
}
const AtomicString& WebkitColumnRule::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("-webkit-column-rule"_s));
  return name;
}
const char* WebkitColumnRule::GetJSPropertyName() const {
  return "webkitColumnRule";
}
  // -webkit-column-rule-color
const char* WebkitColumnRuleColor::GetPropertyName() const {
  return "-webkit-column-rule-color";
}
const AtomicString& WebkitColumnRuleColor::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("-webkit-column-rule-color"_s));
  return name;
}
const char* WebkitColumnRuleColor::GetJSPropertyName() const {
  return "webkitColumnRuleColor";
}
  // -webkit-column-rule-style
const char* WebkitColumnRuleStyle::GetPropertyName() const {
  return "-webkit-column-rule-style";
}
const AtomicString& WebkitColumnRuleStyle::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("-webkit-column-rule-style"_s));
  return name;
}
const char* WebkitColumnRuleStyle::GetJSPropertyName() const {
  return "webkitColumnRuleStyle";
}
  // -webkit-column-rule-width
const char* WebkitColumnRuleWidth::GetPropertyName() const {
  return "-webkit-column-rule-width";
}
const AtomicString& WebkitColumnRuleWidth::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("-webkit-column-rule-width"_s));
  return name;
}
const char* WebkitColumnRuleWidth::GetJSPropertyName() const {
  return "webkitColumnRuleWidth";
}
  // -webkit-column-span
const char* WebkitColumnSpan::GetPropertyName() const {
  return "-webkit-column-span";
}
const AtomicString& WebkitColumnSpan::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("-webkit-column-span"_s));
  return name;
}
const char* WebkitColumnSpan::GetJSPropertyName() const {
  return "webkitColumnSpan";
}
  // -webkit-column-width
const char* WebkitColumnWidth::GetPropertyName() const {
  return "-webkit-column-width";
}
const AtomicString& WebkitColumnWidth::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("-webkit-column-width"_s));
  return name;
}
const char* WebkitColumnWidth::GetJSPropertyName() const {
  return "webkitColumnWidth";
}
  // -webkit-columns
const char* WebkitColumns::GetPropertyName() const {
  return "-webkit-columns";
}
const AtomicString& WebkitColumns::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("-webkit-columns"_s));
  return name;
}
const char* WebkitColumns::GetJSPropertyName() const {
  return "webkitColumns";
}
  // -webkit-filter
const char* WebkitFilter::GetPropertyName() const {
  return "-webkit-filter";
}
const AtomicString& WebkitFilter::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("-webkit-filter"_s));
  return name;
}
const char* WebkitFilter::GetJSPropertyName() const {
  return "webkitFilter";
}
  // -webkit-flex
const char* WebkitFlex::GetPropertyName() const {
  return "-webkit-flex";
}
const AtomicString& WebkitFlex::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("-webkit-flex"_s));
  return name;
}
const char* WebkitFlex::GetJSPropertyName() const {
  return "webkitFlex";
}
  // -webkit-flex-basis
const char* WebkitFlexBasis::GetPropertyName() const {
  return "-webkit-flex-basis";
}
const AtomicString& WebkitFlexBasis::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("-webkit-flex-basis"_s));
  return name;
}
const char* WebkitFlexBasis::GetJSPropertyName() const {
  return "webkitFlexBasis";
}
  // -webkit-flex-direction
const char* WebkitFlexDirection::GetPropertyName() const {
  return "-webkit-flex-direction";
}
const AtomicString& WebkitFlexDirection::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("-webkit-flex-direction"_s));
  return name;
}
const char* WebkitFlexDirection::GetJSPropertyName() const {
  return "webkitFlexDirection";
}
  // -webkit-flex-flow
const char* WebkitFlexFlow::GetPropertyName() const {
  return "-webkit-flex-flow";
}
const AtomicString& WebkitFlexFlow::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("-webkit-flex-flow"_s));
  return name;
}
const char* WebkitFlexFlow::GetJSPropertyName() const {
  return "webkitFlexFlow";
}
  // -webkit-flex-grow
const char* WebkitFlexGrow::GetPropertyName() const {
  return "-webkit-flex-grow";
}
const AtomicString& WebkitFlexGrow::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("-webkit-flex-grow"_s));
  return name;
}
const char* WebkitFlexGrow::GetJSPropertyName() const {
  return "webkitFlexGrow";
}
  // -webkit-flex-shrink
const char* WebkitFlexShrink::GetPropertyName() const {
  return "-webkit-flex-shrink";
}
const AtomicString& WebkitFlexShrink::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("-webkit-flex-shrink"_s));
  return name;
}
const char* WebkitFlexShrink::GetJSPropertyName() const {
  return "webkitFlexShrink";
}
  // -webkit-flex-wrap
const char* WebkitFlexWrap::GetPropertyName() const {
  return "-webkit-flex-wrap";
}
const AtomicString& WebkitFlexWrap::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("-webkit-flex-wrap"_s));
  return name;
}
const char* WebkitFlexWrap::GetJSPropertyName() const {
  return "webkitFlexWrap";
}
  // -webkit-font-feature-settings
const char* WebkitFontFeatureSettings::GetPropertyName() const {
  return "-webkit-font-feature-settings";
}
const AtomicString& WebkitFontFeatureSettings::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("-webkit-font-feature-settings"_s));
  return name;
}
const char* WebkitFontFeatureSettings::GetJSPropertyName() const {
  return "webkitFontFeatureSettings";
}
  // -webkit-justify-content
const char* WebkitJustifyContent::GetPropertyName() const {
  return "-webkit-justify-content";
}
const AtomicString& WebkitJustifyContent::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("-webkit-justify-content"_s));
  return name;
}
const char* WebkitJustifyContent::GetJSPropertyName() const {
  return "webkitJustifyContent";
}
  // -webkit-opacity
const char* WebkitOpacity::GetPropertyName() const {
  return "-webkit-opacity";
}
const AtomicString& WebkitOpacity::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("-webkit-opacity"_s));
  return name;
}
const char* WebkitOpacity::GetJSPropertyName() const {
  return "webkitOpacity";
}
  // -webkit-order
const char* WebkitOrder::GetPropertyName() const {
  return "-webkit-order";
}
const AtomicString& WebkitOrder::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("-webkit-order"_s));
  return name;
}
const char* WebkitOrder::GetJSPropertyName() const {
  return "webkitOrder";
}
  // -webkit-perspective
const char* WebkitPerspective::GetPropertyName() const {
  return "-webkit-perspective";
}
const AtomicString& WebkitPerspective::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("-webkit-perspective"_s));
  return name;
}
const char* WebkitPerspective::GetJSPropertyName() const {
  return "webkitPerspective";
}
  // -webkit-perspective-origin
const char* WebkitPerspectiveOrigin::GetPropertyName() const {
  return "-webkit-perspective-origin";
}
const AtomicString& WebkitPerspectiveOrigin::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("-webkit-perspective-origin"_s));
  return name;
}
const char* WebkitPerspectiveOrigin::GetJSPropertyName() const {
  return "webkitPerspectiveOrigin";
}
  // -webkit-text-emphasis
const char* WebkitTextEmphasis::GetPropertyName() const {
  return "-webkit-text-emphasis";
}
const AtomicString& WebkitTextEmphasis::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("-webkit-text-emphasis"_s));
  return name;
}
const char* WebkitTextEmphasis::GetJSPropertyName() const {
  return "webkitTextEmphasis";
}
  // -webkit-text-emphasis-color
const char* WebkitTextEmphasisColor::GetPropertyName() const {
  return "-webkit-text-emphasis-color";
}
const AtomicString& WebkitTextEmphasisColor::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("-webkit-text-emphasis-color"_s));
  return name;
}
const char* WebkitTextEmphasisColor::GetJSPropertyName() const {
  return "webkitTextEmphasisColor";
}
  // -webkit-text-emphasis-position
const char* WebkitTextEmphasisPosition::GetPropertyName() const {
  return "-webkit-text-emphasis-position";
}
const AtomicString& WebkitTextEmphasisPosition::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("-webkit-text-emphasis-position"_s));
  return name;
}
const char* WebkitTextEmphasisPosition::GetJSPropertyName() const {
  return "webkitTextEmphasisPosition";
}
  // -webkit-text-emphasis-style
const char* WebkitTextEmphasisStyle::GetPropertyName() const {
  return "-webkit-text-emphasis-style";
}
const AtomicString& WebkitTextEmphasisStyle::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("-webkit-text-emphasis-style"_s));
  return name;
}
const char* WebkitTextEmphasisStyle::GetJSPropertyName() const {
  return "webkitTextEmphasisStyle";
}
  // -webkit-text-size-adjust
const char* WebkitTextSizeAdjust::GetPropertyName() const {
  return "-webkit-text-size-adjust";
}
const AtomicString& WebkitTextSizeAdjust::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("-webkit-text-size-adjust"_s));
  return name;
}
const char* WebkitTextSizeAdjust::GetJSPropertyName() const {
  return "webkitTextSizeAdjust";
}
  // -webkit-transform-origin
const char* WebkitTransformOrigin::GetPropertyName() const {
  return "-webkit-transform-origin";
}
const AtomicString& WebkitTransformOrigin::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("-webkit-transform-origin"_s));
  return name;
}
const char* WebkitTransformOrigin::GetJSPropertyName() const {
  return "webkitTransformOrigin";
}
  // -webkit-transform-style
const char* WebkitTransformStyle::GetPropertyName() const {
  return "-webkit-transform-style";
}
const AtomicString& WebkitTransformStyle::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("-webkit-transform-style"_s));
  return name;
}
const char* WebkitTransformStyle::GetJSPropertyName() const {
  return "webkitTransformStyle";
}
  // -webkit-transition
const char* WebkitTransition::GetPropertyName() const {
  return "-webkit-transition";
}
const AtomicString& WebkitTransition::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("-webkit-transition"_s));
  return name;
}
const char* WebkitTransition::GetJSPropertyName() const {
  return "webkitTransition";
}
  // -webkit-transition-delay
const char* WebkitTransitionDelay::GetPropertyName() const {
  return "-webkit-transition-delay";
}
const AtomicString& WebkitTransitionDelay::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("-webkit-transition-delay"_s));
  return name;
}
const char* WebkitTransitionDelay::GetJSPropertyName() const {
  return "webkitTransitionDelay";
}
  // -webkit-transition-duration
const char* WebkitTransitionDuration::GetPropertyName() const {
  return "-webkit-transition-duration";
}
const AtomicString& WebkitTransitionDuration::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("-webkit-transition-duration"_s));
  return name;
}
const char* WebkitTransitionDuration::GetJSPropertyName() const {
  return "webkitTransitionDuration";
}
  // -webkit-transition-property
const char* WebkitTransitionProperty::GetPropertyName() const {
  return "-webkit-transition-property";
}
const AtomicString& WebkitTransitionProperty::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("-webkit-transition-property"_s));
  return name;
}
const char* WebkitTransitionProperty::GetJSPropertyName() const {
  return "webkitTransitionProperty";
}
  // -webkit-transition-timing-function
const char* WebkitTransitionTimingFunction::GetPropertyName() const {
  return "-webkit-transition-timing-function";
}
const AtomicString& WebkitTransitionTimingFunction::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("-webkit-transition-timing-function"_s));
  return name;
}
const char* WebkitTransitionTimingFunction::GetJSPropertyName() const {
  return "webkitTransitionTimingFunction";
}
  // -webkit-user-select
const char* WebkitUserSelect::GetPropertyName() const {
  return "-webkit-user-select";
}
const AtomicString& WebkitUserSelect::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("-webkit-user-select"_s));
  return name;
}
const char* WebkitUserSelect::GetJSPropertyName() const {
  return "webkitUserSelect";
}
  // word-wrap
const char* WordWrap::GetPropertyName() const {
  return "word-wrap";
}
const AtomicString& WordWrap::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("word-wrap"_s));
  return name;
}
const char* WordWrap::GetJSPropertyName() const {
  return "wordWrap";
}
  // grid-column-gap
const char* GridColumnGap::GetPropertyName() const {
  return "grid-column-gap";
}
const AtomicString& GridColumnGap::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("grid-column-gap"_s));
  return name;
}
const char* GridColumnGap::GetJSPropertyName() const {
  return "gridColumnGap";
}
  // grid-row-gap
const char* GridRowGap::GetPropertyName() const {
  return "grid-row-gap";
}
const AtomicString& GridRowGap::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("grid-row-gap"_s));
  return name;
}
const char* GridRowGap::GetJSPropertyName() const {
  return "gridRowGap";
}
  // grid-gap
const char* GridGap::GetPropertyName() const {
  return "grid-gap";
}
const AtomicString& GridGap::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("grid-gap"_s));
  return name;
}
const char* GridGap::GetJSPropertyName() const {
  return "gridGap";
}
}  // longhand
}  // namespace webf