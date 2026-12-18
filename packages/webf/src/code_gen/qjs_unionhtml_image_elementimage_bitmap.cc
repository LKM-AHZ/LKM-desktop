/*
* Copyright (C) 2019-2022 The Kraken authors. All rights reserved.
* Copyright (C) 2022-present The WebF authors. All rights reserved.
 */
#include "core/html/html_image_element.h"
#include "core/html/canvas/html_canvas_element.h"
#include "core/html/canvas/canvas_gradient.h"
#include "qjs_unionhtml_image_elementimage_bitmap.h"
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
#include "qjs_html_image_element.h"
#include "qjs_image_bitmap.h"
namespace webf {
std::shared_ptr<QJSUnionHTMLImageElementImageBitmap> QJSUnionHTMLImageElementImageBitmap::Create(JSContext* ctx, JSValue value, ExceptionState& exception_state) {
    if (QJSHTMLImageElement::HasInstance(ExecutingContext::From(ctx), value)) {
      auto&& v = Converter<HTMLImageElement>::FromValue(ctx, value, exception_state);
      if (UNLIKELY(exception_state.HasException())) {
        return nullptr;
      }
      return std::make_shared<QJSUnionHTMLImageElementImageBitmap>(v);
    }
    if (QJSImageBitmap::HasInstance(ExecutingContext::From(ctx), value)) {
      auto&& v = Converter<ImageBitmap>::FromValue(ctx, value, exception_state);
      if (UNLIKELY(exception_state.HasException())) {
        return nullptr;
      }
      return std::make_shared<QJSUnionHTMLImageElementImageBitmap>(v);
    }
  return nullptr;
}
QJSUnionHTMLImageElementImageBitmap::QJSUnionHTMLImageElementImageBitmap(HTMLImageElement* value): member_HTMLImageElement_(value), content_type_(ContentType::kHTMLImageElement) {}
void QJSUnionHTMLImageElementImageBitmap::Set(HTMLImageElement* value) {
  Clear();
  member_HTMLImageElement_ = value;
  content_type_ = ContentType::kHTMLImageElement;
}
QJSUnionHTMLImageElementImageBitmap::QJSUnionHTMLImageElementImageBitmap(ImageBitmap* value): member_ImageBitmap_(value), content_type_(ContentType::kImageBitmap) {}
void QJSUnionHTMLImageElementImageBitmap::Set(ImageBitmap* value) {
  Clear();
  member_ImageBitmap_ = value;
  content_type_ = ContentType::kImageBitmap;
}
QJSUnionHTMLImageElementImageBitmap ::~QJSUnionHTMLImageElementImageBitmap () {
}
JSValue QJSUnionHTMLImageElementImageBitmap::ToQuickJSValue(JSContext* ctx, ExceptionState& exception_state) const {
  switch(content_type_) {
   case ContentType::kHTMLImageElement: {
    return Converter<HTMLImageElement>::ToValue(ctx, member_HTMLImageElement_);
   }
   case ContentType::kImageBitmap: {
    return Converter<ImageBitmap>::ToValue(ctx, member_ImageBitmap_);
   }
  }
  return JS_NULL;
}
void QJSUnionHTMLImageElementImageBitmap::Trace(GCVisitor* visitor) const {
  TraceIfNeeded<HTMLImageElement>::Trace(visitor, member_HTMLImageElement_);
  TraceIfNeeded<ImageBitmap>::Trace(visitor, member_ImageBitmap_);
}
void QJSUnionHTMLImageElementImageBitmap::Clear() {
  member_HTMLImageElement_= nullptr;
  member_ImageBitmap_= nullptr;
}
}