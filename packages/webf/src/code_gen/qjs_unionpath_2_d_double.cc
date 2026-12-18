/*
* Copyright (C) 2019-2022 The Kraken authors. All rights reserved.
* Copyright (C) 2022-present The WebF authors. All rights reserved.
 */
#include "core/html/html_image_element.h"
#include "core/html/canvas/html_canvas_element.h"
#include "core/html/canvas/canvas_gradient.h"
#include "qjs_unionpath_2_d_double.h"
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
#include "qjs_path_2d.h"
namespace webf {
std::shared_ptr<QJSUnionPath2DDouble> QJSUnionPath2DDouble::Create(JSContext* ctx, JSValue value, ExceptionState& exception_state) {
    if (QJSPath2D::HasInstance(ExecutingContext::From(ctx), value)) {
      auto&& v = Converter<Path2D>::FromValue(ctx, value, exception_state);
      if (UNLIKELY(exception_state.HasException())) {
        return nullptr;
      }
      return std::make_shared<QJSUnionPath2DDouble>(v);
    }
    if (JS_IsNumber(value)) {
      auto&& v = Converter<IDLDouble>::FromValue(ctx, value, exception_state);
      if (UNLIKELY(exception_state.HasException())) {
        return nullptr;
      }
      return std::make_shared<QJSUnionPath2DDouble>(v);
    }
  return nullptr;
}
QJSUnionPath2DDouble::QJSUnionPath2DDouble(Path2D* value): member_Path2D_(value), content_type_(ContentType::kPath2D) {}
void QJSUnionPath2DDouble::Set(Path2D* value) {
  Clear();
  member_Path2D_ = value;
  content_type_ = ContentType::kPath2D;
}
QJSUnionPath2DDouble::QJSUnionPath2DDouble(const double& value): member_double_(value), content_type_(ContentType::kDouble) {}
void QJSUnionPath2DDouble::Set(double&& value) {
  Clear();
  member_double_ = value;
  content_type_ = ContentType::kDouble;
}
void QJSUnionPath2DDouble::Set(const double& value) {
  Clear();
  member_double_ = value;
  content_type_ = ContentType::kDouble;
}
QJSUnionPath2DDouble ::~QJSUnionPath2DDouble () {
}
JSValue QJSUnionPath2DDouble::ToQuickJSValue(JSContext* ctx, ExceptionState& exception_state) const {
  switch(content_type_) {
   case ContentType::kPath2D: {
    return Converter<Path2D>::ToValue(ctx, member_Path2D_);
   }
   case ContentType::kDouble: {
    return Converter<IDLDouble>::ToValue(ctx, member_double_);
   }
  }
  return JS_NULL;
}
void QJSUnionPath2DDouble::Trace(GCVisitor* visitor) const {
  TraceIfNeeded<Path2D>::Trace(visitor, member_Path2D_);
  TraceIfNeeded<IDLDouble>::Trace(visitor, member_double_);
}
void QJSUnionPath2DDouble::Clear() {
  member_Path2D_= nullptr;
  member_double_= 0.0;
}
}