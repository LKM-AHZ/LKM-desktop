/*
* Copyright (C) 2019-2022 The Kraken authors. All rights reserved.
* Copyright (C) 2022-present The WebF authors. All rights reserved.
 */
#ifndef qjs_union_element_creation_options_dom_string_H_
#define qjs_union_element_creation_options_dom_string_H_
#include <vector>
#include <cassert>
#include "bindings/qjs/union_base.h"
#include "foundation/string/atomic_string.h"
#include "bindings/qjs/cppgc/member.h"
namespace webf {
    class ElementCreationOptions;
class QJSUnionElementCreationOptionsDomString final : public UnionBase {
 public:
  using ImplType = std::shared_ptr<QJSUnionElementCreationOptionsDomString>;
  // The type of the content value of this IDL union.
  enum class ContentType { kElementCreationOptions,kDomString };
  static std::shared_ptr<QJSUnionElementCreationOptionsDomString> Create(
      JSContext* ctx,
      JSValue value,
      ExceptionState& exception_state);
   explicit QJSUnionElementCreationOptionsDomString(std::shared_ptr<ElementCreationOptions>);
   explicit QJSUnionElementCreationOptionsDomString(const AtomicString& value);
   ;
  ~QJSUnionElementCreationOptionsDomString ();
  // Returns the type of the content value.
  ContentType GetContentType() const { return content_type_; }
  bool IsElementCreationOptions() const { return content_type_ == ContentType::kElementCreationOptions; }
  std::shared_ptr<ElementCreationOptions> GetAsElementCreationOptions() const {
    assert(content_type_ == ContentType::kElementCreationOptions);
    return member_ElementCreationOptions_;
  }
  void Set(std::shared_ptr<ElementCreationOptions> value);
  bool IsDomString() const { return content_type_ == ContentType::kDomString; }
  const AtomicString& GetAsDomString() const {
    assert(content_type_ == ContentType::kDomString);
    return member_dom_string_;
  }
  void Set(const AtomicString& value);
  void Set(AtomicString&& value);
  JSValue ToQuickJSValue(JSContext* ctx, ExceptionState &exception_state) const override;
  void Trace(GCVisitor *visitor) const override;
 private:
  void Clear();
  ContentType content_type_;
  std::shared_ptr<ElementCreationOptions> member_ElementCreationOptions_;
  AtomicString member_dom_string_;
};
}
#endif  // WEBF_OUT_QJS_UNION_STRING_DOUBLESEQUENCE_H_