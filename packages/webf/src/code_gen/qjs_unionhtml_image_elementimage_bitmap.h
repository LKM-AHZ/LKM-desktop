/*
* Copyright (C) 2019-2022 The Kraken authors. All rights reserved.
* Copyright (C) 2022-present The WebF authors. All rights reserved.
 */
#ifndef qjs_union_html_image_element_image_bitmap_H_
#define qjs_union_html_image_element_image_bitmap_H_
#include <vector>
#include <cassert>
#include "bindings/qjs/union_base.h"
#include "foundation/string/atomic_string.h"
#include "bindings/qjs/cppgc/member.h"
namespace webf {
    class HTMLImageElement;
    class ImageBitmap;
class QJSUnionHTMLImageElementImageBitmap final : public UnionBase {
 public:
  using ImplType = std::shared_ptr<QJSUnionHTMLImageElementImageBitmap>;
  // The type of the content value of this IDL union.
  enum class ContentType { kHTMLImageElement,kImageBitmap };
  static std::shared_ptr<QJSUnionHTMLImageElementImageBitmap> Create(
      JSContext* ctx,
      JSValue value,
      ExceptionState& exception_state);
   explicit QJSUnionHTMLImageElementImageBitmap(HTMLImageElement*);
   explicit QJSUnionHTMLImageElementImageBitmap(ImageBitmap*);
  ~QJSUnionHTMLImageElementImageBitmap ();
  // Returns the type of the content value.
  ContentType GetContentType() const { return content_type_; }
  bool IsHTMLImageElement() const { return content_type_ == ContentType::kHTMLImageElement; }
  HTMLImageElement* GetAsHTMLImageElement() const {
    assert(content_type_ == ContentType::kHTMLImageElement);
    return member_HTMLImageElement_;
  }
  void Set(HTMLImageElement* value);
  bool IsImageBitmap() const { return content_type_ == ContentType::kImageBitmap; }
  ImageBitmap* GetAsImageBitmap() const {
    assert(content_type_ == ContentType::kImageBitmap);
    return member_ImageBitmap_;
  }
  void Set(ImageBitmap* value);
  JSValue ToQuickJSValue(JSContext* ctx, ExceptionState &exception_state) const override;
  void Trace(GCVisitor *visitor) const override;
 private:
  void Clear();
  ContentType content_type_;
  Member<HTMLImageElement> member_HTMLImageElement_;
  Member<ImageBitmap> member_ImageBitmap_;
};
}
#endif  // WEBF_OUT_QJS_UNION_STRING_DOUBLESEQUENCE_H_