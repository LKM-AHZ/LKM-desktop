/*
* Copyright (C) 2019-2022 The Kraken authors. All rights reserved.
* Copyright (C) 2022-present The WebF authors. All rights reserved.
 */
#ifndef qjs_union_dom_string_double_H_
#define qjs_union_dom_string_double_H_
#include <vector>
#include <cassert>
#include "bindings/qjs/union_base.h"
#include "foundation/string/atomic_string.h"
#include "bindings/qjs/cppgc/member.h"
namespace webf {
class QJSUnionDomStringDouble final : public UnionBase {
 public:
  using ImplType = std::shared_ptr<QJSUnionDomStringDouble>;
  // The type of the content value of this IDL union.
  enum class ContentType { kDomString,kDouble };
  static std::shared_ptr<QJSUnionDomStringDouble> Create(
      JSContext* ctx,
      JSValue value,
      ExceptionState& exception_state);
   explicit QJSUnionDomStringDouble(const AtomicString& value);
   explicit QJSUnionDomStringDouble(const double& value);
  ~QJSUnionDomStringDouble ();
  // Returns the type of the content value.
  ContentType GetContentType() const { return content_type_; }
  bool IsDomString() const { return content_type_ == ContentType::kDomString; }
  const AtomicString& GetAsDomString() const {
    assert(content_type_ == ContentType::kDomString);
    return member_dom_string_;
  }
  void Set(const AtomicString& value);
  void Set(AtomicString&& value);
  bool IsDouble() const { return content_type_ == ContentType::kDouble; }
  const double& GetAsDouble() const {
    assert(content_type_ == ContentType::kDouble);
    return member_double_;
  }
  void Set(const double& value);
  void Set(double&& value);
  JSValue ToQuickJSValue(JSContext* ctx, ExceptionState &exception_state) const override;
  void Trace(GCVisitor *visitor) const override;
 private:
  void Clear();
  ContentType content_type_;
  AtomicString member_dom_string_;
  double member_double_;
};
}
#endif  // WEBF_OUT_QJS_UNION_STRING_DOUBLESEQUENCE_H_