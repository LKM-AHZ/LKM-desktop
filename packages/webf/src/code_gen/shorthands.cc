// Copyright 2019 The Chromium Authors
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
#include "shorthands.h"
#include "core/css/properties/shorthand.h"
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
namespace css_shorthand {
  // animation
const char* Animation::GetPropertyName() const {
  return "animation";
}
const AtomicString& Animation::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("animation"_s));
  return name;
}
const char* Animation::GetJSPropertyName() const {
  return "animation";
}
  // background
const char* Background::GetPropertyName() const {
  return "background";
}
const AtomicString& Background::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("background"_s));
  return name;
}
const char* Background::GetJSPropertyName() const {
  return "background";
}
  // background-position
const char* BackgroundPosition::GetPropertyName() const {
  return "background-position";
}
const AtomicString& BackgroundPosition::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("background-position"_s));
  return name;
}
const char* BackgroundPosition::GetJSPropertyName() const {
  return "backgroundPosition";
}
  // border
const char* Border::GetPropertyName() const {
  return "border";
}
const AtomicString& Border::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("border"_s));
  return name;
}
const char* Border::GetJSPropertyName() const {
  return "border";
}
  // border-block
const char* BorderBlock::GetPropertyName() const {
  return "border-block";
}
const AtomicString& BorderBlock::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("border-block"_s));
  return name;
}
const char* BorderBlock::GetJSPropertyName() const {
  return "borderBlock";
}
  // border-block-color
const char* BorderBlockColor::GetPropertyName() const {
  return "border-block-color";
}
const AtomicString& BorderBlockColor::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("border-block-color"_s));
  return name;
}
const char* BorderBlockColor::GetJSPropertyName() const {
  return "borderBlockColor";
}
  // border-block-end
const char* BorderBlockEnd::GetPropertyName() const {
  return "border-block-end";
}
const AtomicString& BorderBlockEnd::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("border-block-end"_s));
  return name;
}
const char* BorderBlockEnd::GetJSPropertyName() const {
  return "borderBlockEnd";
}
const CSSProperty* BorderBlockEnd::SurrogateFor(WritingDirectionMode writing_direction) const {
  return &ResolveDirectionAwarePropertyInternal(writing_direction);
}
const CSSProperty& BorderBlockEnd::ResolveDirectionAwarePropertyInternal(
    WritingDirectionMode writing_direction) const {
  return CSSDirectionAwareResolver::ResolveBlockEnd(writing_direction,
      CSSDirectionAwareResolver::PhysicalBorderMapping());
}
bool BorderBlockEnd::IsInSameLogicalPropertyGroupWithDifferentMappingLogic(
    CSSPropertyID id) const {
  return CSSDirectionAwareResolver::PhysicalBorderMapping().Contains(id);
}
  // border-block-start
const char* BorderBlockStart::GetPropertyName() const {
  return "border-block-start";
}
const AtomicString& BorderBlockStart::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("border-block-start"_s));
  return name;
}
const char* BorderBlockStart::GetJSPropertyName() const {
  return "borderBlockStart";
}
const CSSProperty* BorderBlockStart::SurrogateFor(WritingDirectionMode writing_direction) const {
  return &ResolveDirectionAwarePropertyInternal(writing_direction);
}
const CSSProperty& BorderBlockStart::ResolveDirectionAwarePropertyInternal(
    WritingDirectionMode writing_direction) const {
  return CSSDirectionAwareResolver::ResolveBlockStart(writing_direction,
      CSSDirectionAwareResolver::PhysicalBorderMapping());
}
bool BorderBlockStart::IsInSameLogicalPropertyGroupWithDifferentMappingLogic(
    CSSPropertyID id) const {
  return CSSDirectionAwareResolver::PhysicalBorderMapping().Contains(id);
}
  // border-block-style
const char* BorderBlockStyle::GetPropertyName() const {
  return "border-block-style";
}
const AtomicString& BorderBlockStyle::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("border-block-style"_s));
  return name;
}
const char* BorderBlockStyle::GetJSPropertyName() const {
  return "borderBlockStyle";
}
  // border-block-width
const char* BorderBlockWidth::GetPropertyName() const {
  return "border-block-width";
}
const AtomicString& BorderBlockWidth::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("border-block-width"_s));
  return name;
}
const char* BorderBlockWidth::GetJSPropertyName() const {
  return "borderBlockWidth";
}
  // border-bottom
const char* BorderBottom::GetPropertyName() const {
  return "border-bottom";
}
const AtomicString& BorderBottom::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("border-bottom"_s));
  return name;
}
const char* BorderBottom::GetJSPropertyName() const {
  return "borderBottom";
}
bool BorderBottom::IsInSameLogicalPropertyGroupWithDifferentMappingLogic(
    CSSPropertyID id) const {
  return CSSDirectionAwareResolver::LogicalBorderMapping().Contains(id);
}
  // border-color
const char* BorderColor::GetPropertyName() const {
  return "border-color";
}
const AtomicString& BorderColor::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("border-color"_s));
  return name;
}
const char* BorderColor::GetJSPropertyName() const {
  return "borderColor";
}
  // border-image
const char* BorderImage::GetPropertyName() const {
  return "border-image";
}
const AtomicString& BorderImage::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("border-image"_s));
  return name;
}
const char* BorderImage::GetJSPropertyName() const {
  return "borderImage";
}
  // border-inline
const char* BorderInline::GetPropertyName() const {
  return "border-inline";
}
const AtomicString& BorderInline::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("border-inline"_s));
  return name;
}
const char* BorderInline::GetJSPropertyName() const {
  return "borderInline";
}
  // border-inline-color
const char* BorderInlineColor::GetPropertyName() const {
  return "border-inline-color";
}
const AtomicString& BorderInlineColor::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("border-inline-color"_s));
  return name;
}
const char* BorderInlineColor::GetJSPropertyName() const {
  return "borderInlineColor";
}
  // border-inline-end
const char* BorderInlineEnd::GetPropertyName() const {
  return "border-inline-end";
}
const AtomicString& BorderInlineEnd::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("border-inline-end"_s));
  return name;
}
const char* BorderInlineEnd::GetJSPropertyName() const {
  return "borderInlineEnd";
}
const CSSProperty* BorderInlineEnd::SurrogateFor(WritingDirectionMode writing_direction) const {
  return &ResolveDirectionAwarePropertyInternal(writing_direction);
}
const CSSProperty& BorderInlineEnd::ResolveDirectionAwarePropertyInternal(
    WritingDirectionMode writing_direction) const {
  return CSSDirectionAwareResolver::ResolveInlineEnd(writing_direction,
      CSSDirectionAwareResolver::PhysicalBorderMapping());
}
bool BorderInlineEnd::IsInSameLogicalPropertyGroupWithDifferentMappingLogic(
    CSSPropertyID id) const {
  return CSSDirectionAwareResolver::PhysicalBorderMapping().Contains(id);
}
  // border-inline-start
const char* BorderInlineStart::GetPropertyName() const {
  return "border-inline-start";
}
const AtomicString& BorderInlineStart::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("border-inline-start"_s));
  return name;
}
const char* BorderInlineStart::GetJSPropertyName() const {
  return "borderInlineStart";
}
const CSSProperty* BorderInlineStart::SurrogateFor(WritingDirectionMode writing_direction) const {
  return &ResolveDirectionAwarePropertyInternal(writing_direction);
}
const CSSProperty& BorderInlineStart::ResolveDirectionAwarePropertyInternal(
    WritingDirectionMode writing_direction) const {
  return CSSDirectionAwareResolver::ResolveInlineStart(writing_direction,
      CSSDirectionAwareResolver::PhysicalBorderMapping());
}
bool BorderInlineStart::IsInSameLogicalPropertyGroupWithDifferentMappingLogic(
    CSSPropertyID id) const {
  return CSSDirectionAwareResolver::PhysicalBorderMapping().Contains(id);
}
  // border-inline-style
const char* BorderInlineStyle::GetPropertyName() const {
  return "border-inline-style";
}
const AtomicString& BorderInlineStyle::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("border-inline-style"_s));
  return name;
}
const char* BorderInlineStyle::GetJSPropertyName() const {
  return "borderInlineStyle";
}
  // border-inline-width
const char* BorderInlineWidth::GetPropertyName() const {
  return "border-inline-width";
}
const AtomicString& BorderInlineWidth::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("border-inline-width"_s));
  return name;
}
const char* BorderInlineWidth::GetJSPropertyName() const {
  return "borderInlineWidth";
}
  // border-left
const char* BorderLeft::GetPropertyName() const {
  return "border-left";
}
const AtomicString& BorderLeft::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("border-left"_s));
  return name;
}
const char* BorderLeft::GetJSPropertyName() const {
  return "borderLeft";
}
bool BorderLeft::IsInSameLogicalPropertyGroupWithDifferentMappingLogic(
    CSSPropertyID id) const {
  return CSSDirectionAwareResolver::LogicalBorderMapping().Contains(id);
}
  // border-radius
const char* BorderRadius::GetPropertyName() const {
  return "border-radius";
}
const AtomicString& BorderRadius::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("border-radius"_s));
  return name;
}
const char* BorderRadius::GetJSPropertyName() const {
  return "borderRadius";
}
  // border-right
const char* BorderRight::GetPropertyName() const {
  return "border-right";
}
const AtomicString& BorderRight::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("border-right"_s));
  return name;
}
const char* BorderRight::GetJSPropertyName() const {
  return "borderRight";
}
bool BorderRight::IsInSameLogicalPropertyGroupWithDifferentMappingLogic(
    CSSPropertyID id) const {
  return CSSDirectionAwareResolver::LogicalBorderMapping().Contains(id);
}
  // border-spacing
const char* BorderSpacing::GetPropertyName() const {
  return "border-spacing";
}
const AtomicString& BorderSpacing::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("border-spacing"_s));
  return name;
}
const char* BorderSpacing::GetJSPropertyName() const {
  return "borderSpacing";
}
  // border-style
const char* BorderStyle::GetPropertyName() const {
  return "border-style";
}
const AtomicString& BorderStyle::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("border-style"_s));
  return name;
}
const char* BorderStyle::GetJSPropertyName() const {
  return "borderStyle";
}
  // border-top
const char* BorderTop::GetPropertyName() const {
  return "border-top";
}
const AtomicString& BorderTop::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("border-top"_s));
  return name;
}
const char* BorderTop::GetJSPropertyName() const {
  return "borderTop";
}
bool BorderTop::IsInSameLogicalPropertyGroupWithDifferentMappingLogic(
    CSSPropertyID id) const {
  return CSSDirectionAwareResolver::LogicalBorderMapping().Contains(id);
}
  // border-width
const char* BorderWidth::GetPropertyName() const {
  return "border-width";
}
const AtomicString& BorderWidth::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("border-width"_s));
  return name;
}
const char* BorderWidth::GetJSPropertyName() const {
  return "borderWidth";
}
  // column-rule
const char* ColumnRule::GetPropertyName() const {
  return "column-rule";
}
const AtomicString& ColumnRule::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("column-rule"_s));
  return name;
}
const char* ColumnRule::GetJSPropertyName() const {
  return "columnRule";
}
  // columns
const char* Columns::GetPropertyName() const {
  return "columns";
}
const AtomicString& Columns::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("columns"_s));
  return name;
}
const char* Columns::GetJSPropertyName() const {
  return "columns";
}
  // container
const char* Container::GetPropertyName() const {
  return "container";
}
const AtomicString& Container::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("container"_s));
  return name;
}
const char* Container::GetJSPropertyName() const {
  return "container";
}
  // flex
const char* Flex::GetPropertyName() const {
  return "flex";
}
const AtomicString& Flex::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("flex"_s));
  return name;
}
const char* Flex::GetJSPropertyName() const {
  return "flex";
}
  // flex-flow
const char* FlexFlow::GetPropertyName() const {
  return "flex-flow";
}
const AtomicString& FlexFlow::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("flex-flow"_s));
  return name;
}
const char* FlexFlow::GetJSPropertyName() const {
  return "flexFlow";
}
  // font
const char* Font::GetPropertyName() const {
  return "font";
}
const AtomicString& Font::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("font"_s));
  return name;
}
const char* Font::GetJSPropertyName() const {
  return "font";
}
  // font-synthesis
const char* FontSynthesis::GetPropertyName() const {
  return "font-synthesis";
}
const AtomicString& FontSynthesis::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("font-synthesis"_s));
  return name;
}
const char* FontSynthesis::GetJSPropertyName() const {
  return "fontSynthesis";
}
  // font-variant
const char* FontVariant::GetPropertyName() const {
  return "font-variant";
}
const AtomicString& FontVariant::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("font-variant"_s));
  return name;
}
const char* FontVariant::GetJSPropertyName() const {
  return "fontVariant";
}
  // gap
const char* Gap::GetPropertyName() const {
  return "gap";
}
const AtomicString& Gap::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("gap"_s));
  return name;
}
const char* Gap::GetJSPropertyName() const {
  return "gap";
}
  // grid
const char* Grid::GetPropertyName() const {
  return "grid";
}
const AtomicString& Grid::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("grid"_s));
  return name;
}
const char* Grid::GetJSPropertyName() const {
  return "grid";
}
  // grid-area
const char* GridArea::GetPropertyName() const {
  return "grid-area";
}
const AtomicString& GridArea::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("grid-area"_s));
  return name;
}
const char* GridArea::GetJSPropertyName() const {
  return "gridArea";
}
  // grid-column
const char* GridColumn::GetPropertyName() const {
  return "grid-column";
}
const AtomicString& GridColumn::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("grid-column"_s));
  return name;
}
const char* GridColumn::GetJSPropertyName() const {
  return "gridColumn";
}
  // grid-row
const char* GridRow::GetPropertyName() const {
  return "grid-row";
}
const AtomicString& GridRow::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("grid-row"_s));
  return name;
}
const char* GridRow::GetJSPropertyName() const {
  return "gridRow";
}
  // grid-template
const char* GridTemplate::GetPropertyName() const {
  return "grid-template";
}
const AtomicString& GridTemplate::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("grid-template"_s));
  return name;
}
const char* GridTemplate::GetJSPropertyName() const {
  return "gridTemplate";
}
  // inset
const char* Inset::GetPropertyName() const {
  return "inset";
}
const AtomicString& Inset::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("inset"_s));
  return name;
}
const char* Inset::GetJSPropertyName() const {
  return "inset";
}
  // inset-block
const char* InsetBlock::GetPropertyName() const {
  return "inset-block";
}
const AtomicString& InsetBlock::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("inset-block"_s));
  return name;
}
const char* InsetBlock::GetJSPropertyName() const {
  return "insetBlock";
}
  // inset-inline
const char* InsetInline::GetPropertyName() const {
  return "inset-inline";
}
const AtomicString& InsetInline::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("inset-inline"_s));
  return name;
}
const char* InsetInline::GetJSPropertyName() const {
  return "insetInline";
}
  // margin
const char* Margin::GetPropertyName() const {
  return "margin";
}
const AtomicString& Margin::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("margin"_s));
  return name;
}
const char* Margin::GetJSPropertyName() const {
  return "margin";
}
  // margin-block
const char* MarginBlock::GetPropertyName() const {
  return "margin-block";
}
const AtomicString& MarginBlock::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("margin-block"_s));
  return name;
}
const char* MarginBlock::GetJSPropertyName() const {
  return "marginBlock";
}
  // margin-inline
const char* MarginInline::GetPropertyName() const {
  return "margin-inline";
}
const AtomicString& MarginInline::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("margin-inline"_s));
  return name;
}
const char* MarginInline::GetJSPropertyName() const {
  return "marginInline";
}
  // marker
const char* Marker::GetPropertyName() const {
  return "marker";
}
const AtomicString& Marker::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("marker"_s));
  return name;
}
const char* Marker::GetJSPropertyName() const {
  return "marker";
}
  // offset
const char* Offset::GetPropertyName() const {
  return "offset";
}
const AtomicString& Offset::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("offset"_s));
  return name;
}
const char* Offset::GetJSPropertyName() const {
  return "offset";
}
  // outline
const char* Outline::GetPropertyName() const {
  return "outline";
}
const AtomicString& Outline::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("outline"_s));
  return name;
}
const char* Outline::GetJSPropertyName() const {
  return "outline";
}
  // overflow
const char* Overflow::GetPropertyName() const {
  return "overflow";
}
const AtomicString& Overflow::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("overflow"_s));
  return name;
}
const char* Overflow::GetJSPropertyName() const {
  return "overflow";
}
  // padding
const char* Padding::GetPropertyName() const {
  return "padding";
}
const AtomicString& Padding::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("padding"_s));
  return name;
}
const char* Padding::GetJSPropertyName() const {
  return "padding";
}
  // padding-block
const char* PaddingBlock::GetPropertyName() const {
  return "padding-block";
}
const AtomicString& PaddingBlock::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("padding-block"_s));
  return name;
}
const char* PaddingBlock::GetJSPropertyName() const {
  return "paddingBlock";
}
  // padding-inline
const char* PaddingInline::GetPropertyName() const {
  return "padding-inline";
}
const AtomicString& PaddingInline::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("padding-inline"_s));
  return name;
}
const char* PaddingInline::GetJSPropertyName() const {
  return "paddingInline";
}
  // page-break-after
const char* PageBreakAfter::GetPropertyName() const {
  return "page-break-after";
}
const AtomicString& PageBreakAfter::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("page-break-after"_s));
  return name;
}
const char* PageBreakAfter::GetJSPropertyName() const {
  return "pageBreakAfter";
}
  // page-break-before
const char* PageBreakBefore::GetPropertyName() const {
  return "page-break-before";
}
const AtomicString& PageBreakBefore::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("page-break-before"_s));
  return name;
}
const char* PageBreakBefore::GetJSPropertyName() const {
  return "pageBreakBefore";
}
  // page-break-inside
const char* PageBreakInside::GetPropertyName() const {
  return "page-break-inside";
}
const AtomicString& PageBreakInside::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("page-break-inside"_s));
  return name;
}
const char* PageBreakInside::GetJSPropertyName() const {
  return "pageBreakInside";
}
  // place-content
const char* PlaceContent::GetPropertyName() const {
  return "place-content";
}
const AtomicString& PlaceContent::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("place-content"_s));
  return name;
}
const char* PlaceContent::GetJSPropertyName() const {
  return "placeContent";
}
  // place-items
const char* PlaceItems::GetPropertyName() const {
  return "place-items";
}
const AtomicString& PlaceItems::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("place-items"_s));
  return name;
}
const char* PlaceItems::GetJSPropertyName() const {
  return "placeItems";
}
  // place-self
const char* PlaceSelf::GetPropertyName() const {
  return "place-self";
}
const AtomicString& PlaceSelf::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("place-self"_s));
  return name;
}
const char* PlaceSelf::GetJSPropertyName() const {
  return "placeSelf";
}
  // text-decoration
const char* TextDecoration::GetPropertyName() const {
  return "text-decoration";
}
const AtomicString& TextDecoration::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("text-decoration"_s));
  return name;
}
const char* TextDecoration::GetJSPropertyName() const {
  return "textDecoration";
}
  // text-emphasis
const char* TextEmphasis::GetPropertyName() const {
  return "text-emphasis";
}
const AtomicString& TextEmphasis::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("text-emphasis"_s));
  return name;
}
const char* TextEmphasis::GetJSPropertyName() const {
  return "textEmphasis";
}
  // transition
const char* Transition::GetPropertyName() const {
  return "transition";
}
const AtomicString& Transition::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("transition"_s));
  return name;
}
const char* Transition::GetJSPropertyName() const {
  return "transition";
}
  // -webkit-column-break-after
const char* WebkitColumnBreakAfter::GetPropertyName() const {
  return "-webkit-column-break-after";
}
const AtomicString& WebkitColumnBreakAfter::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("-webkit-column-break-after"_s));
  return name;
}
const char* WebkitColumnBreakAfter::GetJSPropertyName() const {
  return "webkitColumnBreakAfter";
}
  // -webkit-column-break-before
const char* WebkitColumnBreakBefore::GetPropertyName() const {
  return "-webkit-column-break-before";
}
const AtomicString& WebkitColumnBreakBefore::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("-webkit-column-break-before"_s));
  return name;
}
const char* WebkitColumnBreakBefore::GetJSPropertyName() const {
  return "webkitColumnBreakBefore";
}
  // -webkit-column-break-inside
const char* WebkitColumnBreakInside::GetPropertyName() const {
  return "-webkit-column-break-inside";
}
const AtomicString& WebkitColumnBreakInside::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("-webkit-column-break-inside"_s));
  return name;
}
const char* WebkitColumnBreakInside::GetJSPropertyName() const {
  return "webkitColumnBreakInside";
}
  // white-space
const char* WhiteSpace::GetPropertyName() const {
  return "white-space";
}
const AtomicString& WhiteSpace::GetPropertyNameAtomicString() const {
  DEFINE_STATIC_LOCAL(const AtomicString, name, ("white-space"_s));
  return name;
}
const char* WhiteSpace::GetJSPropertyName() const {
  return "whiteSpace";
}
}  // shorthand
}  // namespace webf