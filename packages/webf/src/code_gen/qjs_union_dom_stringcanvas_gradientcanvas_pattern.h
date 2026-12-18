/*
* Copyright (C) 2019-2022 The Kraken authors. All rights reserved.
* Copyright (C) 2022-present The WebF authors. All rights reserved.
 */
#ifndef qjs_union_dom_string_canvas_gradient_canvas_pattern_H_
#define qjs_union_dom_string_canvas_gradient_canvas_pattern_H_
#include <vector>
#include <cassert>
#include "bindings/qjs/union_base.h"
#include "foundation/string/atomic_string.h"
#include "bindings/qjs/cppgc/member.h"
namespace webf {
    class CanvasGradient;
    class CanvasPattern;
class QJSUnionDomStringCanvasGradientCanvasPattern final : public UnionBase {
 public:
  using ImplType = std::shared_ptr<QJSUnionDomStringCanvasGradientCanvasPattern>;
  // The type of the content value of this IDL union.
  enum class ContentType { kDomString,kCanvasGradient,kCanvasPattern };
  static std::shared_ptr<QJSUnionDomStringCanvasGradientCanvasPattern> Create(
      JSContext* ctx,
      JSValue value,
      ExceptionState& exception_state);
   explicit QJSUnionDomStringCanvasGradientCanvasPattern(const AtomicString& value);
   explicit QJSUnionDomStringCanvasGradientCanvasPattern(CanvasGradient*);
   explicit QJSUnionDomStringCanvasGradientCanvasPattern(CanvasPattern*);
   ;
  ~QJSUnionDomStringCanvasGradientCanvasPattern ();
  // Returns the type of the content value.
  ContentType GetContentType() const { return content_type_; }
  bool IsDomString() const { return content_type_ == ContentType::kDomString; }
  const AtomicString& GetAsDomString() const {
    assert(content_type_ == ContentType::kDomString);
    return member_dom_string_;
  }
  void Set(const AtomicString& value);
  void Set(AtomicString&& value);
  bool IsCanvasGradient() const { return content_type_ == ContentType::kCanvasGradient; }
  CanvasGradient* GetAsCanvasGradient() const {
    assert(content_type_ == ContentType::kCanvasGradient);
    return member_CanvasGradient_;
  }
  void Set(CanvasGradient* value);
  bool IsCanvasPattern() const { return content_type_ == ContentType::kCanvasPattern; }
  CanvasPattern* GetAsCanvasPattern() const {
    assert(content_type_ == ContentType::kCanvasPattern);
    return member_CanvasPattern_;
  }
  void Set(CanvasPattern* value);
  JSValue ToQuickJSValue(JSContext* ctx, ExceptionState &exception_state) const override;
  void Trace(GCVisitor *visitor) const override;
 private:
  void Clear();
  ContentType content_type_;
  AtomicString member_dom_string_;
  Member<CanvasGradient> member_CanvasGradient_;
  Member<CanvasPattern> member_CanvasPattern_;
};
}
#endif  // WEBF_OUT_QJS_UNION_STRING_DOUBLESEQUENCE_H_