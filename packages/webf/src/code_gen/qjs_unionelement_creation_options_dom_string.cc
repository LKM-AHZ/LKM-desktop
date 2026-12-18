/*
* Copyright (C) 2019-2022 The Kraken authors. All rights reserved.
* Copyright (C) 2022-present The WebF authors. All rights reserved.
 */
#include "core/html/html_image_element.h"
#include "core/html/canvas/html_canvas_element.h"
#include "core/html/canvas/canvas_gradient.h"
#include "qjs_unionelement_creation_options_dom_string.h"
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
std::shared_ptr<QJSUnionElementCreationOptionsDomString> QJSUnionElementCreationOptionsDomString::Create(JSContext* ctx, JSValue value, ExceptionState& exception_state) {
    if (JS_IsObject(value)) {
      auto&& v = Converter<ElementCreationOptions>::FromValue(ctx, value, exception_state);
      if (UNLIKELY(exception_state.HasException())) {
        return nullptr;
      }
      return std::make_shared<QJSUnionElementCreationOptionsDomString>(v);
    }
    if (JS_IsString(value)) {
      auto&& v = Converter<IDLDOMString>::FromValue(ctx, value, exception_state);
      if (UNLIKELY(exception_state.HasException())) {
        return nullptr;
      }
      return std::make_shared<QJSUnionElementCreationOptionsDomString>(v);
    }
  auto&& v = Converter<IDLDOMString>::FromValue(ctx, value, exception_state);
  if (UNLIKELY(exception_state.HasException())) {
    return nullptr;
  }
  return std::make_shared<QJSUnionElementCreationOptionsDomString>(v);
}
QJSUnionElementCreationOptionsDomString::QJSUnionElementCreationOptionsDomString(std::shared_ptr<ElementCreationOptions> value): member_ElementCreationOptions_(value), content_type_(ContentType::kElementCreationOptions) {}
void QJSUnionElementCreationOptionsDomString::Set(std::shared_ptr<ElementCreationOptions> value) {
  Clear();
  member_ElementCreationOptions_ = value;
  content_type_ = ContentType::kElementCreationOptions;
}
QJSUnionElementCreationOptionsDomString::QJSUnionElementCreationOptionsDomString(const AtomicString& value): member_dom_string_(value), content_type_(ContentType::kDomString) {}
void QJSUnionElementCreationOptionsDomString::Set(AtomicString&& value) {
  Clear();
  member_dom_string_ = value;
  content_type_ = ContentType::kDomString;
}
void QJSUnionElementCreationOptionsDomString::Set(const AtomicString& value) {
  Clear();
  member_dom_string_ = value;
  content_type_ = ContentType::kDomString;
}
QJSUnionElementCreationOptionsDomString ::~QJSUnionElementCreationOptionsDomString () {
}
JSValue QJSUnionElementCreationOptionsDomString::ToQuickJSValue(JSContext* ctx, ExceptionState& exception_state) const {
  switch(content_type_) {
   case ContentType::kElementCreationOptions: {
    return Converter<ElementCreationOptions>::ToValue(ctx, member_ElementCreationOptions_);
   }
   case ContentType::kDomString: {
    return Converter<IDLDOMString>::ToValue(ctx, member_dom_string_);
   }
  }
  return JS_NULL;
}
void QJSUnionElementCreationOptionsDomString::Trace(GCVisitor* visitor) const {
  TraceIfNeeded<ElementCreationOptions>::Trace(visitor, member_ElementCreationOptions_);
  TraceIfNeeded<IDLDOMString>::Trace(visitor, member_dom_string_);
}
void QJSUnionElementCreationOptionsDomString::Clear() {
  member_ElementCreationOptions_= nullptr;
  member_dom_string_= AtomicString::Empty();
}
}