/*
* Copyright (C) 2019-2022 The Kraken authors. All rights reserved.
* Copyright (C) 2022-present The WebF authors. All rights reserved.
 */
#include "core/html/html_image_element.h"
#include "core/html/canvas/html_canvas_element.h"
#include "core/html/canvas/canvas_gradient.h"
#include "qjs_union_dom_stringblob.h"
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
#include "qjs_blob.h"
namespace webf {
std::shared_ptr<QJSUnionDomStringBlob> QJSUnionDomStringBlob::Create(JSContext* ctx, JSValue value, ExceptionState& exception_state) {
    if (JS_IsString(value)) {
      auto&& v = Converter<IDLDOMString>::FromValue(ctx, value, exception_state);
      if (UNLIKELY(exception_state.HasException())) {
        return nullptr;
      }
      return std::make_shared<QJSUnionDomStringBlob>(v);
    }
    if (QJSBlob::HasInstance(ExecutingContext::From(ctx), value)) {
      auto&& v = Converter<Blob>::FromValue(ctx, value, exception_state);
      if (UNLIKELY(exception_state.HasException())) {
        return nullptr;
      }
      return std::make_shared<QJSUnionDomStringBlob>(v);
    }
  auto&& v = Converter<IDLDOMString>::FromValue(ctx, value, exception_state);
  if (UNLIKELY(exception_state.HasException())) {
    return nullptr;
  }
  return std::make_shared<QJSUnionDomStringBlob>(v);
}
QJSUnionDomStringBlob::QJSUnionDomStringBlob(const AtomicString& value): member_dom_string_(value), content_type_(ContentType::kDomString) {}
void QJSUnionDomStringBlob::Set(AtomicString&& value) {
  Clear();
  member_dom_string_ = value;
  content_type_ = ContentType::kDomString;
}
void QJSUnionDomStringBlob::Set(const AtomicString& value) {
  Clear();
  member_dom_string_ = value;
  content_type_ = ContentType::kDomString;
}
QJSUnionDomStringBlob::QJSUnionDomStringBlob(Blob* value): member_Blob_(value), content_type_(ContentType::kBlob) {}
void QJSUnionDomStringBlob::Set(Blob* value) {
  Clear();
  member_Blob_ = value;
  content_type_ = ContentType::kBlob;
}
QJSUnionDomStringBlob ::~QJSUnionDomStringBlob () {
}
JSValue QJSUnionDomStringBlob::ToQuickJSValue(JSContext* ctx, ExceptionState& exception_state) const {
  switch(content_type_) {
   case ContentType::kDomString: {
    return Converter<IDLDOMString>::ToValue(ctx, member_dom_string_);
   }
   case ContentType::kBlob: {
    return Converter<Blob>::ToValue(ctx, member_Blob_);
   }
  }
  return JS_NULL;
}
void QJSUnionDomStringBlob::Trace(GCVisitor* visitor) const {
  TraceIfNeeded<IDLDOMString>::Trace(visitor, member_dom_string_);
  TraceIfNeeded<Blob>::Trace(visitor, member_Blob_);
}
void QJSUnionDomStringBlob::Clear() {
  member_dom_string_= AtomicString::Empty();
  member_Blob_= nullptr;
}
}