/*
* Copyright (C) 2019-2022 The Kraken authors. All rights reserved.
* Copyright (C) 2022-present The WebF authors. All rights reserved.
 */
#include "core/html/html_image_element.h"
#include "core/html/canvas/html_canvas_element.h"
#include "core/html/canvas/canvas_gradient.h"
#include "qjs_union_dom_stringcanvas_gradientcanvas_pattern.h"
#include "bindings/qjs/converter_impl.h"
#include "core/fileapi/blob.h"
#include "core/html/html_image_element.h"
#include "core/css/media_list.h"
#include "core/html/canvas/html_canvas_element.h"
#include "core/html/canvas/path_2d.h"
#include "core/html/canvas/canvas_pattern.h"
#include "core/html/image_bitmap.h"
#include "qjs_canvas_gradient.h"
#include "qjs_canvas_pattern.h"
#include "qjs_dom_point_init.h"
#include "qjs_canvas_gradient.h"
#include "qjs_canvas_pattern.h"
namespace webf {
std::shared_ptr<QJSUnionDomStringCanvasGradientCanvasPattern> QJSUnionDomStringCanvasGradientCanvasPattern::Create(JSContext* ctx, JSValue value, ExceptionState& exception_state) {
    if (JS_IsString(value)) {
      auto&& v = Converter<IDLDOMString>::FromValue(ctx, value, exception_state);
      if (UNLIKELY(exception_state.HasException())) {
        return nullptr;
      }
      return std::make_shared<QJSUnionDomStringCanvasGradientCanvasPattern>(v);
    }
    if (QJSCanvasGradient::HasInstance(ExecutingContext::From(ctx), value)) {
      auto&& v = Converter<CanvasGradient>::FromValue(ctx, value, exception_state);
      if (UNLIKELY(exception_state.HasException())) {
        return nullptr;
      }
      return std::make_shared<QJSUnionDomStringCanvasGradientCanvasPattern>(v);
    }
    if (QJSCanvasPattern::HasInstance(ExecutingContext::From(ctx), value)) {
      auto&& v = Converter<CanvasPattern>::FromValue(ctx, value, exception_state);
      if (UNLIKELY(exception_state.HasException())) {
        return nullptr;
      }
      return std::make_shared<QJSUnionDomStringCanvasGradientCanvasPattern>(v);
    }
  auto&& v = Converter<IDLDOMString>::FromValue(ctx, value, exception_state);
  if (UNLIKELY(exception_state.HasException())) {
    return nullptr;
  }
  return std::make_shared<QJSUnionDomStringCanvasGradientCanvasPattern>(v);
}
QJSUnionDomStringCanvasGradientCanvasPattern::QJSUnionDomStringCanvasGradientCanvasPattern(const AtomicString& value): member_dom_string_(value), content_type_(ContentType::kDomString) {}
void QJSUnionDomStringCanvasGradientCanvasPattern::Set(AtomicString&& value) {
  Clear();
  member_dom_string_ = value;
  content_type_ = ContentType::kDomString;
}
void QJSUnionDomStringCanvasGradientCanvasPattern::Set(const AtomicString& value) {
  Clear();
  member_dom_string_ = value;
  content_type_ = ContentType::kDomString;
}
QJSUnionDomStringCanvasGradientCanvasPattern::QJSUnionDomStringCanvasGradientCanvasPattern(CanvasGradient* value): member_CanvasGradient_(value), content_type_(ContentType::kCanvasGradient) {}
void QJSUnionDomStringCanvasGradientCanvasPattern::Set(CanvasGradient* value) {
  Clear();
  member_CanvasGradient_ = value;
  content_type_ = ContentType::kCanvasGradient;
}
QJSUnionDomStringCanvasGradientCanvasPattern::QJSUnionDomStringCanvasGradientCanvasPattern(CanvasPattern* value): member_CanvasPattern_(value), content_type_(ContentType::kCanvasPattern) {}
void QJSUnionDomStringCanvasGradientCanvasPattern::Set(CanvasPattern* value) {
  Clear();
  member_CanvasPattern_ = value;
  content_type_ = ContentType::kCanvasPattern;
}
QJSUnionDomStringCanvasGradientCanvasPattern ::~QJSUnionDomStringCanvasGradientCanvasPattern () {
}
JSValue QJSUnionDomStringCanvasGradientCanvasPattern::ToQuickJSValue(JSContext* ctx, ExceptionState& exception_state) const {
  switch(content_type_) {
   case ContentType::kDomString: {
    return Converter<IDLDOMString>::ToValue(ctx, member_dom_string_);
   }
   case ContentType::kCanvasGradient: {
    return Converter<CanvasGradient>::ToValue(ctx, member_CanvasGradient_);
   }
   case ContentType::kCanvasPattern: {
    return Converter<CanvasPattern>::ToValue(ctx, member_CanvasPattern_);
   }
  }
  return JS_NULL;
}
void QJSUnionDomStringCanvasGradientCanvasPattern::Trace(GCVisitor* visitor) const {
  TraceIfNeeded<IDLDOMString>::Trace(visitor, member_dom_string_);
  TraceIfNeeded<CanvasGradient>::Trace(visitor, member_CanvasGradient_);
  TraceIfNeeded<CanvasPattern>::Trace(visitor, member_CanvasPattern_);
}
void QJSUnionDomStringCanvasGradientCanvasPattern::Clear() {
  member_dom_string_= AtomicString::Empty();
  member_CanvasGradient_= nullptr;
  member_CanvasPattern_= nullptr;
}
}