/*
* Copyright (C) 2019-2022 The Kraken authors. All rights reserved.
* Copyright (C) 2022-present The WebF authors. All rights reserved.
 */
#include "core/html/html_image_element.h"
#include "core/html/canvas/html_canvas_element.h"
#include "core/html/canvas/canvas_gradient.h"
#include "qjs_union_dom_stringmedia_list.h"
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
#include "qjs_media_list.h"
namespace webf {
std::shared_ptr<QJSUnionDomStringMediaList> QJSUnionDomStringMediaList::Create(JSContext* ctx, JSValue value, ExceptionState& exception_state) {
    if (JS_IsString(value)) {
      auto&& v = Converter<IDLDOMString>::FromValue(ctx, value, exception_state);
      if (UNLIKELY(exception_state.HasException())) {
        return nullptr;
      }
      return std::make_shared<QJSUnionDomStringMediaList>(v);
    }
    if (QJSMediaList::HasInstance(ExecutingContext::From(ctx), value)) {
      auto&& v = Converter<MediaList>::FromValue(ctx, value, exception_state);
      if (UNLIKELY(exception_state.HasException())) {
        return nullptr;
      }
      return std::make_shared<QJSUnionDomStringMediaList>(v);
    }
  auto&& v = Converter<IDLDOMString>::FromValue(ctx, value, exception_state);
  if (UNLIKELY(exception_state.HasException())) {
    return nullptr;
  }
  return std::make_shared<QJSUnionDomStringMediaList>(v);
}
QJSUnionDomStringMediaList::QJSUnionDomStringMediaList(const AtomicString& value): member_dom_string_(value), content_type_(ContentType::kDomString) {}
void QJSUnionDomStringMediaList::Set(AtomicString&& value) {
  Clear();
  member_dom_string_ = value;
  content_type_ = ContentType::kDomString;
}
void QJSUnionDomStringMediaList::Set(const AtomicString& value) {
  Clear();
  member_dom_string_ = value;
  content_type_ = ContentType::kDomString;
}
QJSUnionDomStringMediaList::QJSUnionDomStringMediaList(MediaList* value): member_MediaList_(value), content_type_(ContentType::kMediaList) {}
void QJSUnionDomStringMediaList::Set(MediaList* value) {
  Clear();
  member_MediaList_ = value;
  content_type_ = ContentType::kMediaList;
}
QJSUnionDomStringMediaList ::~QJSUnionDomStringMediaList () {
}
JSValue QJSUnionDomStringMediaList::ToQuickJSValue(JSContext* ctx, ExceptionState& exception_state) const {
  switch(content_type_) {
   case ContentType::kDomString: {
    return Converter<IDLDOMString>::ToValue(ctx, member_dom_string_);
   }
   case ContentType::kMediaList: {
    return Converter<MediaList>::ToValue(ctx, member_MediaList_);
   }
  }
  return JS_NULL;
}
void QJSUnionDomStringMediaList::Trace(GCVisitor* visitor) const {
  TraceIfNeeded<IDLDOMString>::Trace(visitor, member_dom_string_);
  TraceIfNeeded<MediaList>::Trace(visitor, member_MediaList_);
}
void QJSUnionDomStringMediaList::Clear() {
  member_dom_string_= AtomicString::Empty();
  member_MediaList_= nullptr;
}
}