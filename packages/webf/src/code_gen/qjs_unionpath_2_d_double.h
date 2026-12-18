/*
* Copyright (C) 2019-2022 The Kraken authors. All rights reserved.
* Copyright (C) 2022-present The WebF authors. All rights reserved.
 */
#ifndef qjs_union_path_2_d_double_H_
#define qjs_union_path_2_d_double_H_
#include <vector>
#include <cassert>
#include "bindings/qjs/union_base.h"
#include "foundation/string/atomic_string.h"
#include "bindings/qjs/cppgc/member.h"
namespace webf {
    class Path2D;
class QJSUnionPath2DDouble final : public UnionBase {
 public:
  using ImplType = std::shared_ptr<QJSUnionPath2DDouble>;
  // The type of the content value of this IDL union.
  enum class ContentType { kPath2D,kDouble };
  static std::shared_ptr<QJSUnionPath2DDouble> Create(
      JSContext* ctx,
      JSValue value,
      ExceptionState& exception_state);
   explicit QJSUnionPath2DDouble(Path2D*);
   explicit QJSUnionPath2DDouble(const double& value);
  ~QJSUnionPath2DDouble ();
  // Returns the type of the content value.
  ContentType GetContentType() const { return content_type_; }
  bool IsPath2D() const { return content_type_ == ContentType::kPath2D; }
  Path2D* GetAsPath2D() const {
    assert(content_type_ == ContentType::kPath2D);
    return member_Path2D_;
  }
  void Set(Path2D* value);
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
  Member<Path2D> member_Path2D_;
  double member_double_;
};
}
#endif  // WEBF_OUT_QJS_UNION_STRING_DOUBLESEQUENCE_H_