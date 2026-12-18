/*
* Copyright (C) 2019-2022 The Kraken authors. All rights reserved.
* Copyright (C) 2022-present The WebF authors. All rights reserved.
 */
#ifndef qjs_union_dom_string_media_list_H_
#define qjs_union_dom_string_media_list_H_
#include <vector>
#include <cassert>
#include "bindings/qjs/union_base.h"
#include "foundation/string/atomic_string.h"
#include "bindings/qjs/cppgc/member.h"
namespace webf {
    class MediaList;
class QJSUnionDomStringMediaList final : public UnionBase {
 public:
  using ImplType = std::shared_ptr<QJSUnionDomStringMediaList>;
  // The type of the content value of this IDL union.
  enum class ContentType { kDomString,kMediaList };
  static std::shared_ptr<QJSUnionDomStringMediaList> Create(
      JSContext* ctx,
      JSValue value,
      ExceptionState& exception_state);
   explicit QJSUnionDomStringMediaList(const AtomicString& value);
   explicit QJSUnionDomStringMediaList(MediaList*);
  ~QJSUnionDomStringMediaList ();
  // Returns the type of the content value.
  ContentType GetContentType() const { return content_type_; }
  bool IsDomString() const { return content_type_ == ContentType::kDomString; }
  const AtomicString& GetAsDomString() const {
    assert(content_type_ == ContentType::kDomString);
    return member_dom_string_;
  }
  void Set(const AtomicString& value);
  void Set(AtomicString&& value);
  bool IsMediaList() const { return content_type_ == ContentType::kMediaList; }
  MediaList* GetAsMediaList() const {
    assert(content_type_ == ContentType::kMediaList);
    return member_MediaList_;
  }
  void Set(MediaList* value);
  JSValue ToQuickJSValue(JSContext* ctx, ExceptionState &exception_state) const override;
  void Trace(GCVisitor *visitor) const override;
 private:
  void Clear();
  ContentType content_type_;
  AtomicString member_dom_string_;
  Member<MediaList> member_MediaList_;
};
}
#endif  // WEBF_OUT_QJS_UNION_STRING_DOUBLESEQUENCE_H_