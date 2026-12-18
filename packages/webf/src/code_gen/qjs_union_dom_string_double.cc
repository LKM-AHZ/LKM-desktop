/*
* Copyright (C) 2019-2022 The Kraken authors. All rights reserved.
* Copyright (C) 2022-present The WebF authors. All rights reserved.
 */
#include "core/html/html_image_element.h"
#include "core/html/canvas/html_canvas_element.h"
#include "core/html/canvas/canvas_gradient.h"
#include "qjs_union_dom_string_double.h"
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
namespace webf {
std::shared_ptr<QJSUnionDomStringDouble> QJSUnionDomStringDouble::Create(JSContext* ctx, JSValue value, ExceptionState& exception_state) {
    if (JS_IsString(value)) {
      auto&& v = Converter<IDLDOMString>::FromValue(ctx, value, exception_state);
      if (UNLIKELY(exception_state.HasException())) {
        return nullptr;
      }
      return std::make_shared<QJSUnionDomStringDouble>(v);
    }
    if (JS_IsNumber(value)) {
      auto&& v = Converter<IDLDouble>::FromValue(ctx, value, exception_state);
      if (UNLIKELY(exception_state.HasException())) {
        return nullptr;
      }
      return std::make_shared<QJSUnionDomStringDouble>(v);
    }
  auto&& v = Converter<IDLDOMString>::FromValue(ctx, value, exception_state);
  if (UNLIKELY(exception_state.HasException())) {
    return nullptr;
  }
  return std::make_shared<QJSUnionDomStringDouble>(v);
}
QJSUnionDomStringDouble::QJSUnionDomStringDouble(const AtomicString& value): member_dom_string_(value), content_type_(ContentType::kDomString) {}
void QJSUnionDomStringDouble::Set(AtomicString&& value) {
  Clear();
  member_dom_string_ = value;
  content_type_ = ContentType::kDomString;
}
void QJSUnionDomStringDouble::Set(const AtomicString& value) {
  Clear();
  member_dom_string_ = value;
  content_type_ = ContentType::kDomString;
}
QJSUnionDomStringDouble::QJSUnionDomStringDouble(const double& value): member_double_(value), content_type_(ContentType::kDouble) {}
void QJSUnionDomStringDouble::Set(double&& value) {
  Clear();
  member_double_ = value;
  content_type_ = ContentType::kDouble;
}
void QJSUnionDomStringDouble::Set(const double& value) {
  Clear();
  member_double_ = value;
  content_type_ = ContentType::kDouble;
}
QJSUnionDomStringDouble ::~QJSUnionDomStringDouble () {
}
JSValue QJSUnionDomStringDouble::ToQuickJSValue(JSContext* ctx, ExceptionState& exception_state) const {
  switch(content_type_) {
   case ContentType::kDomString: {
    return Converter<IDLDOMString>::ToValue(ctx, member_dom_string_);
   }
   case ContentType::kDouble: {
    return Converter<IDLDouble>::ToValue(ctx, member_double_);
   }
  }
  return JS_NULL;
}
void QJSUnionDomStringDouble::Trace(GCVisitor* visitor) const {
  TraceIfNeeded<IDLDOMString>::Trace(visitor, member_dom_string_);
  TraceIfNeeded<IDLDouble>::Trace(visitor, member_double_);
}
void QJSUnionDomStringDouble::Clear() {
  member_dom_string_= AtomicString::Empty();
  member_double_= 0.0;
}
}