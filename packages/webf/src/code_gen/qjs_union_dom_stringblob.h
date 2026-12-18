/*
* Copyright (C) 2019-2022 The Kraken authors. All rights reserved.
* Copyright (C) 2022-present The WebF authors. All rights reserved.
 */
#ifndef qjs_union_dom_string_blob_H_
#define qjs_union_dom_string_blob_H_
#include <vector>
#include <cassert>
#include "bindings/qjs/union_base.h"
#include "foundation/string/atomic_string.h"
#include "bindings/qjs/cppgc/member.h"
namespace webf {
    class Blob;
class QJSUnionDomStringBlob final : public UnionBase {
 public:
  using ImplType = std::shared_ptr<QJSUnionDomStringBlob>;
  // The type of the content value of this IDL union.
  enum class ContentType { kDomString,kBlob };
  static std::shared_ptr<QJSUnionDomStringBlob> Create(
      JSContext* ctx,
      JSValue value,
      ExceptionState& exception_state);
   explicit QJSUnionDomStringBlob(const AtomicString& value);
   explicit QJSUnionDomStringBlob(Blob*);
  ~QJSUnionDomStringBlob ();
  // Returns the type of the content value.
  ContentType GetContentType() const { return content_type_; }
  bool IsDomString() const { return content_type_ == ContentType::kDomString; }
  const AtomicString& GetAsDomString() const {
    assert(content_type_ == ContentType::kDomString);
    return member_dom_string_;
  }
  void Set(const AtomicString& value);
  void Set(AtomicString&& value);
  bool IsBlob() const { return content_type_ == ContentType::kBlob; }
  Blob* GetAsBlob() const {
    assert(content_type_ == ContentType::kBlob);
    return member_Blob_;
  }
  void Set(Blob* value);
  JSValue ToQuickJSValue(JSContext* ctx, ExceptionState &exception_state) const override;
  void Trace(GCVisitor *visitor) const override;
 private:
  void Clear();
  ContentType content_type_;
  AtomicString member_dom_string_;
  Member<Blob> member_Blob_;
};
}
#endif  // WEBF_OUT_QJS_UNION_STRING_DOUBLESEQUENCE_H_