 // Generated from template:
 //   code_generator/src/json/templates/element_type_helper.h.tpl
 // and input files:
 //   E:\work\4.31\3.41_jiagu\webf\fluttertpc_webf_lj_br_3.41_dev_jiagu\src\core\html\html_tag_names.json5
#ifndef BRIDGE_CORE_HTML_TYPE_HELPER_H_
#define BRIDGE_CORE_HTML_TYPE_HELPER_H_
#include "core/dom/element.h"
#include "html_names.h"
#include "core/html/canvas/html_canvas_element.h"
#include "core/html/html_anchor_element.h"
#include "core/html/html_html_element.h"
#include "core/html/html_body_element.h"
#include "core/html/html_head_element.h"
#include "core/html/html_div_element.h"
#include "core/html/html_style_element.h"
#include "core/html/html_link_element.h"
#include "core/html/forms/html_textarea_element.h"
#include "core/html/forms/html_form_element.h"
#include "core/html/forms/html_button_element.h"
#include "core/html/forms/html_input_element.h"
#include "core/html/forms/html_select_element.h"
#include "core/html/forms/html_optgroup_element.h"
#include "core/html/forms/html_option_element.h"
#include "core/html/html_br_element.h"
#include "core/html/html_template_element.h"
#include "core/html/html_image_element.h"
#include "core/html/html_script_element.h"
#include "core/html/html_iframe_element.h"
#include "core/html/html_paragraph_element.h"
#include "core/html/html_pre_element.h"
#include "core/html/html_span_element.h"
#include "core/html/html_ulist_element.h"
#include "core/html/html_olist_element.h"
#include "core/html/html_li_element.h"
#include "core/html/html_header_element.h"
#include "core/html/html_footer_element.h"
#include "core/html/html_nav_element.h"
#include "core/html/html_section_element.h"
#include "core/html/html_article_element.h"
#include "core/html/html_strong_element.h"
#include "core/html/html_em_element.h"
#include "core/html/html_code_element.h"
#include "core/html/html_bold_element.h"
#include "core/html/html_italic_element.h"
#include "core/html/html_underline_element.h"
#include "core/html/html_strikethrough_element.h"
#include "core/html/html_mark_element.h"
#include "core/html/html_small_element.h"
#include "core/html/html_hr_element.h"
#include "core/html/html_dl_element.h"
#include "core/html/html_dt_element.h"
#include "core/html/html_dd_element.h"
#include "core/html/html_figure_element.h"
#include "core/html/html_figcaption_element.h"
#include "core/html/html_address_element.h"
#include "core/html/html_aside_element.h"
#include "core/html/html_main_element.h"
#include "core/html/forms/html_label_element.h"
#include "core/html/html_del_element.h"
#include "core/html/html_ins_element.h"
#include "core/html/html_title_element.h"
#include "core/html/html_meta_element.h"
#include "core/html/html_noscript_element.h"
namespace webf {
class HTMLCanvasElement;
template <>
inline bool IsElementOfType<const HTMLCanvasElement>(const Node& node) {
 return IsA<HTMLCanvasElement>(node);
}
template <>
inline bool IsElementOfType<const HTMLCanvasElement>(const HTMLElement& element) {
 return IsA<HTMLCanvasElement>(element);
}
template <>
struct DowncastTraits<HTMLCanvasElement> {
 static bool AllowFrom(const Element& element) {
   return element.HasTagName(html_names::kCanvas);
 }
 static bool AllowFrom(const Node& node) {
   return node.IsElementNode() && IsA<HTMLCanvasElement>(To<Element>(node));
 }
 static bool AllowFrom(const EventTarget& event_target) {
    return event_target.IsNode() && To<Node>(event_target).IsElementNode() &&
            To<Element>(event_target).HasTagName(html_names::kCanvas);
 }
 static bool AllowFrom(const BindingObject& binding_object) {
    return binding_object.IsEventTarget() && To<EventTarget>(binding_object).IsNode() && To<Node>(binding_object).IsElementNode() &&
   To<HTMLElement>(binding_object).HasTagName(html_names::kCanvas);
 }
};
class HTMLAnchorElement;
template <>
inline bool IsElementOfType<const HTMLAnchorElement>(const Node& node) {
 return IsA<HTMLAnchorElement>(node);
}
template <>
inline bool IsElementOfType<const HTMLAnchorElement>(const HTMLElement& element) {
 return IsA<HTMLAnchorElement>(element);
}
template <>
struct DowncastTraits<HTMLAnchorElement> {
 static bool AllowFrom(const Element& element) {
   return element.HasTagName(html_names::kA);
 }
 static bool AllowFrom(const Node& node) {
   return node.IsElementNode() && IsA<HTMLAnchorElement>(To<Element>(node));
 }
 static bool AllowFrom(const EventTarget& event_target) {
    return event_target.IsNode() && To<Node>(event_target).IsElementNode() &&
            To<Element>(event_target).HasTagName(html_names::kA);
 }
 static bool AllowFrom(const BindingObject& binding_object) {
    return binding_object.IsEventTarget() && To<EventTarget>(binding_object).IsNode() && To<Node>(binding_object).IsElementNode() &&
   To<HTMLElement>(binding_object).HasTagName(html_names::kA);
 }
};
class HTMLHtmlElement;
template <>
inline bool IsElementOfType<const HTMLHtmlElement>(const Node& node) {
 return IsA<HTMLHtmlElement>(node);
}
template <>
inline bool IsElementOfType<const HTMLHtmlElement>(const HTMLElement& element) {
 return IsA<HTMLHtmlElement>(element);
}
template <>
struct DowncastTraits<HTMLHtmlElement> {
 static bool AllowFrom(const Element& element) {
   return element.HasTagName(html_names::kHtml);
 }
 static bool AllowFrom(const Node& node) {
   return node.IsElementNode() && IsA<HTMLHtmlElement>(To<Element>(node));
 }
 static bool AllowFrom(const EventTarget& event_target) {
    return event_target.IsNode() && To<Node>(event_target).IsElementNode() &&
            To<Element>(event_target).HasTagName(html_names::kHtml);
 }
 static bool AllowFrom(const BindingObject& binding_object) {
    return binding_object.IsEventTarget() && To<EventTarget>(binding_object).IsNode() && To<Node>(binding_object).IsElementNode() &&
   To<HTMLElement>(binding_object).HasTagName(html_names::kHtml);
 }
};
class HTMLBodyElement;
template <>
inline bool IsElementOfType<const HTMLBodyElement>(const Node& node) {
 return IsA<HTMLBodyElement>(node);
}
template <>
inline bool IsElementOfType<const HTMLBodyElement>(const HTMLElement& element) {
 return IsA<HTMLBodyElement>(element);
}
template <>
struct DowncastTraits<HTMLBodyElement> {
 static bool AllowFrom(const Element& element) {
   return element.HasTagName(html_names::kBody);
 }
 static bool AllowFrom(const Node& node) {
   return node.IsElementNode() && IsA<HTMLBodyElement>(To<Element>(node));
 }
 static bool AllowFrom(const EventTarget& event_target) {
    return event_target.IsNode() && To<Node>(event_target).IsElementNode() &&
            To<Element>(event_target).HasTagName(html_names::kBody);
 }
 static bool AllowFrom(const BindingObject& binding_object) {
    return binding_object.IsEventTarget() && To<EventTarget>(binding_object).IsNode() && To<Node>(binding_object).IsElementNode() &&
   To<HTMLElement>(binding_object).HasTagName(html_names::kBody);
 }
};
class HTMLHeadElement;
template <>
inline bool IsElementOfType<const HTMLHeadElement>(const Node& node) {
 return IsA<HTMLHeadElement>(node);
}
template <>
inline bool IsElementOfType<const HTMLHeadElement>(const HTMLElement& element) {
 return IsA<HTMLHeadElement>(element);
}
template <>
struct DowncastTraits<HTMLHeadElement> {
 static bool AllowFrom(const Element& element) {
   return element.HasTagName(html_names::kHead);
 }
 static bool AllowFrom(const Node& node) {
   return node.IsElementNode() && IsA<HTMLHeadElement>(To<Element>(node));
 }
 static bool AllowFrom(const EventTarget& event_target) {
    return event_target.IsNode() && To<Node>(event_target).IsElementNode() &&
            To<Element>(event_target).HasTagName(html_names::kHead);
 }
 static bool AllowFrom(const BindingObject& binding_object) {
    return binding_object.IsEventTarget() && To<EventTarget>(binding_object).IsNode() && To<Node>(binding_object).IsElementNode() &&
   To<HTMLElement>(binding_object).HasTagName(html_names::kHead);
 }
};
class HTMLDivElement;
template <>
inline bool IsElementOfType<const HTMLDivElement>(const Node& node) {
 return IsA<HTMLDivElement>(node);
}
template <>
inline bool IsElementOfType<const HTMLDivElement>(const HTMLElement& element) {
 return IsA<HTMLDivElement>(element);
}
template <>
struct DowncastTraits<HTMLDivElement> {
 static bool AllowFrom(const Element& element) {
   return element.HasTagName(html_names::kDiv);
 }
 static bool AllowFrom(const Node& node) {
   return node.IsElementNode() && IsA<HTMLDivElement>(To<Element>(node));
 }
 static bool AllowFrom(const EventTarget& event_target) {
    return event_target.IsNode() && To<Node>(event_target).IsElementNode() &&
            To<Element>(event_target).HasTagName(html_names::kDiv);
 }
 static bool AllowFrom(const BindingObject& binding_object) {
    return binding_object.IsEventTarget() && To<EventTarget>(binding_object).IsNode() && To<Node>(binding_object).IsElementNode() &&
   To<HTMLElement>(binding_object).HasTagName(html_names::kDiv);
 }
};
class HTMLStyleElement;
template <>
inline bool IsElementOfType<const HTMLStyleElement>(const Node& node) {
 return IsA<HTMLStyleElement>(node);
}
template <>
inline bool IsElementOfType<const HTMLStyleElement>(const HTMLElement& element) {
 return IsA<HTMLStyleElement>(element);
}
template <>
struct DowncastTraits<HTMLStyleElement> {
 static bool AllowFrom(const Element& element) {
   return element.HasTagName(html_names::kStyle);
 }
 static bool AllowFrom(const Node& node) {
   return node.IsElementNode() && IsA<HTMLStyleElement>(To<Element>(node));
 }
 static bool AllowFrom(const EventTarget& event_target) {
    return event_target.IsNode() && To<Node>(event_target).IsElementNode() &&
            To<Element>(event_target).HasTagName(html_names::kStyle);
 }
 static bool AllowFrom(const BindingObject& binding_object) {
    return binding_object.IsEventTarget() && To<EventTarget>(binding_object).IsNode() && To<Node>(binding_object).IsElementNode() &&
   To<HTMLElement>(binding_object).HasTagName(html_names::kStyle);
 }
};
class HTMLLinkElement;
template <>
inline bool IsElementOfType<const HTMLLinkElement>(const Node& node) {
 return IsA<HTMLLinkElement>(node);
}
template <>
inline bool IsElementOfType<const HTMLLinkElement>(const HTMLElement& element) {
 return IsA<HTMLLinkElement>(element);
}
template <>
struct DowncastTraits<HTMLLinkElement> {
 static bool AllowFrom(const Element& element) {
   return element.HasTagName(html_names::kLink);
 }
 static bool AllowFrom(const Node& node) {
   return node.IsElementNode() && IsA<HTMLLinkElement>(To<Element>(node));
 }
 static bool AllowFrom(const EventTarget& event_target) {
    return event_target.IsNode() && To<Node>(event_target).IsElementNode() &&
            To<Element>(event_target).HasTagName(html_names::kLink);
 }
 static bool AllowFrom(const BindingObject& binding_object) {
    return binding_object.IsEventTarget() && To<EventTarget>(binding_object).IsNode() && To<Node>(binding_object).IsElementNode() &&
   To<HTMLElement>(binding_object).HasTagName(html_names::kLink);
 }
};
class HTMLTextareaElement;
template <>
inline bool IsElementOfType<const HTMLTextareaElement>(const Node& node) {
 return IsA<HTMLTextareaElement>(node);
}
template <>
inline bool IsElementOfType<const HTMLTextareaElement>(const HTMLElement& element) {
 return IsA<HTMLTextareaElement>(element);
}
template <>
struct DowncastTraits<HTMLTextareaElement> {
 static bool AllowFrom(const Element& element) {
   return element.HasTagName(html_names::kTextarea);
 }
 static bool AllowFrom(const Node& node) {
   return node.IsElementNode() && IsA<HTMLTextareaElement>(To<Element>(node));
 }
 static bool AllowFrom(const EventTarget& event_target) {
    return event_target.IsNode() && To<Node>(event_target).IsElementNode() &&
            To<Element>(event_target).HasTagName(html_names::kTextarea);
 }
 static bool AllowFrom(const BindingObject& binding_object) {
    return binding_object.IsEventTarget() && To<EventTarget>(binding_object).IsNode() && To<Node>(binding_object).IsElementNode() &&
   To<HTMLElement>(binding_object).HasTagName(html_names::kTextarea);
 }
};
class HTMLFormElement;
template <>
inline bool IsElementOfType<const HTMLFormElement>(const Node& node) {
 return IsA<HTMLFormElement>(node);
}
template <>
inline bool IsElementOfType<const HTMLFormElement>(const HTMLElement& element) {
 return IsA<HTMLFormElement>(element);
}
template <>
struct DowncastTraits<HTMLFormElement> {
 static bool AllowFrom(const Element& element) {
   return element.HasTagName(html_names::kForm);
 }
 static bool AllowFrom(const Node& node) {
   return node.IsElementNode() && IsA<HTMLFormElement>(To<Element>(node));
 }
 static bool AllowFrom(const EventTarget& event_target) {
    return event_target.IsNode() && To<Node>(event_target).IsElementNode() &&
            To<Element>(event_target).HasTagName(html_names::kForm);
 }
 static bool AllowFrom(const BindingObject& binding_object) {
    return binding_object.IsEventTarget() && To<EventTarget>(binding_object).IsNode() && To<Node>(binding_object).IsElementNode() &&
   To<HTMLElement>(binding_object).HasTagName(html_names::kForm);
 }
};
class HTMLButtonElement;
template <>
inline bool IsElementOfType<const HTMLButtonElement>(const Node& node) {
 return IsA<HTMLButtonElement>(node);
}
template <>
inline bool IsElementOfType<const HTMLButtonElement>(const HTMLElement& element) {
 return IsA<HTMLButtonElement>(element);
}
template <>
struct DowncastTraits<HTMLButtonElement> {
 static bool AllowFrom(const Element& element) {
   return element.HasTagName(html_names::kButton);
 }
 static bool AllowFrom(const Node& node) {
   return node.IsElementNode() && IsA<HTMLButtonElement>(To<Element>(node));
 }
 static bool AllowFrom(const EventTarget& event_target) {
    return event_target.IsNode() && To<Node>(event_target).IsElementNode() &&
            To<Element>(event_target).HasTagName(html_names::kButton);
 }
 static bool AllowFrom(const BindingObject& binding_object) {
    return binding_object.IsEventTarget() && To<EventTarget>(binding_object).IsNode() && To<Node>(binding_object).IsElementNode() &&
   To<HTMLElement>(binding_object).HasTagName(html_names::kButton);
 }
};
class HTMLInputElement;
template <>
inline bool IsElementOfType<const HTMLInputElement>(const Node& node) {
 return IsA<HTMLInputElement>(node);
}
template <>
inline bool IsElementOfType<const HTMLInputElement>(const HTMLElement& element) {
 return IsA<HTMLInputElement>(element);
}
template <>
struct DowncastTraits<HTMLInputElement> {
 static bool AllowFrom(const Element& element) {
   return element.HasTagName(html_names::kInput);
 }
 static bool AllowFrom(const Node& node) {
   return node.IsElementNode() && IsA<HTMLInputElement>(To<Element>(node));
 }
 static bool AllowFrom(const EventTarget& event_target) {
    return event_target.IsNode() && To<Node>(event_target).IsElementNode() &&
            To<Element>(event_target).HasTagName(html_names::kInput);
 }
 static bool AllowFrom(const BindingObject& binding_object) {
    return binding_object.IsEventTarget() && To<EventTarget>(binding_object).IsNode() && To<Node>(binding_object).IsElementNode() &&
   To<HTMLElement>(binding_object).HasTagName(html_names::kInput);
 }
};
class HTMLSelectElement;
template <>
inline bool IsElementOfType<const HTMLSelectElement>(const Node& node) {
 return IsA<HTMLSelectElement>(node);
}
template <>
inline bool IsElementOfType<const HTMLSelectElement>(const HTMLElement& element) {
 return IsA<HTMLSelectElement>(element);
}
template <>
struct DowncastTraits<HTMLSelectElement> {
 static bool AllowFrom(const Element& element) {
   return element.HasTagName(html_names::kSelect);
 }
 static bool AllowFrom(const Node& node) {
   return node.IsElementNode() && IsA<HTMLSelectElement>(To<Element>(node));
 }
 static bool AllowFrom(const EventTarget& event_target) {
    return event_target.IsNode() && To<Node>(event_target).IsElementNode() &&
            To<Element>(event_target).HasTagName(html_names::kSelect);
 }
 static bool AllowFrom(const BindingObject& binding_object) {
    return binding_object.IsEventTarget() && To<EventTarget>(binding_object).IsNode() && To<Node>(binding_object).IsElementNode() &&
   To<HTMLElement>(binding_object).HasTagName(html_names::kSelect);
 }
};
class HTMLOptgroupElement;
template <>
inline bool IsElementOfType<const HTMLOptgroupElement>(const Node& node) {
 return IsA<HTMLOptgroupElement>(node);
}
template <>
inline bool IsElementOfType<const HTMLOptgroupElement>(const HTMLElement& element) {
 return IsA<HTMLOptgroupElement>(element);
}
template <>
struct DowncastTraits<HTMLOptgroupElement> {
 static bool AllowFrom(const Element& element) {
   return element.HasTagName(html_names::kOptgroup);
 }
 static bool AllowFrom(const Node& node) {
   return node.IsElementNode() && IsA<HTMLOptgroupElement>(To<Element>(node));
 }
 static bool AllowFrom(const EventTarget& event_target) {
    return event_target.IsNode() && To<Node>(event_target).IsElementNode() &&
            To<Element>(event_target).HasTagName(html_names::kOptgroup);
 }
 static bool AllowFrom(const BindingObject& binding_object) {
    return binding_object.IsEventTarget() && To<EventTarget>(binding_object).IsNode() && To<Node>(binding_object).IsElementNode() &&
   To<HTMLElement>(binding_object).HasTagName(html_names::kOptgroup);
 }
};
class HTMLOptionElement;
template <>
inline bool IsElementOfType<const HTMLOptionElement>(const Node& node) {
 return IsA<HTMLOptionElement>(node);
}
template <>
inline bool IsElementOfType<const HTMLOptionElement>(const HTMLElement& element) {
 return IsA<HTMLOptionElement>(element);
}
template <>
struct DowncastTraits<HTMLOptionElement> {
 static bool AllowFrom(const Element& element) {
   return element.HasTagName(html_names::kOption);
 }
 static bool AllowFrom(const Node& node) {
   return node.IsElementNode() && IsA<HTMLOptionElement>(To<Element>(node));
 }
 static bool AllowFrom(const EventTarget& event_target) {
    return event_target.IsNode() && To<Node>(event_target).IsElementNode() &&
            To<Element>(event_target).HasTagName(html_names::kOption);
 }
 static bool AllowFrom(const BindingObject& binding_object) {
    return binding_object.IsEventTarget() && To<EventTarget>(binding_object).IsNode() && To<Node>(binding_object).IsElementNode() &&
   To<HTMLElement>(binding_object).HasTagName(html_names::kOption);
 }
};
class HTMLBrElement;
template <>
inline bool IsElementOfType<const HTMLBrElement>(const Node& node) {
 return IsA<HTMLBrElement>(node);
}
template <>
inline bool IsElementOfType<const HTMLBrElement>(const HTMLElement& element) {
 return IsA<HTMLBrElement>(element);
}
template <>
struct DowncastTraits<HTMLBrElement> {
 static bool AllowFrom(const Element& element) {
   return element.HasTagName(html_names::kBr);
 }
 static bool AllowFrom(const Node& node) {
   return node.IsElementNode() && IsA<HTMLBrElement>(To<Element>(node));
 }
 static bool AllowFrom(const EventTarget& event_target) {
    return event_target.IsNode() && To<Node>(event_target).IsElementNode() &&
            To<Element>(event_target).HasTagName(html_names::kBr);
 }
 static bool AllowFrom(const BindingObject& binding_object) {
    return binding_object.IsEventTarget() && To<EventTarget>(binding_object).IsNode() && To<Node>(binding_object).IsElementNode() &&
   To<HTMLElement>(binding_object).HasTagName(html_names::kBr);
 }
};
class HTMLTemplateElement;
template <>
inline bool IsElementOfType<const HTMLTemplateElement>(const Node& node) {
 return IsA<HTMLTemplateElement>(node);
}
template <>
inline bool IsElementOfType<const HTMLTemplateElement>(const HTMLElement& element) {
 return IsA<HTMLTemplateElement>(element);
}
template <>
struct DowncastTraits<HTMLTemplateElement> {
 static bool AllowFrom(const Element& element) {
   return element.HasTagName(html_names::kTemplate);
 }
 static bool AllowFrom(const Node& node) {
   return node.IsElementNode() && IsA<HTMLTemplateElement>(To<Element>(node));
 }
 static bool AllowFrom(const EventTarget& event_target) {
    return event_target.IsNode() && To<Node>(event_target).IsElementNode() &&
            To<Element>(event_target).HasTagName(html_names::kTemplate);
 }
 static bool AllowFrom(const BindingObject& binding_object) {
    return binding_object.IsEventTarget() && To<EventTarget>(binding_object).IsNode() && To<Node>(binding_object).IsElementNode() &&
   To<HTMLElement>(binding_object).HasTagName(html_names::kTemplate);
 }
};
class HTMLImageElement;
template <>
inline bool IsElementOfType<const HTMLImageElement>(const Node& node) {
 return IsA<HTMLImageElement>(node);
}
template <>
inline bool IsElementOfType<const HTMLImageElement>(const HTMLElement& element) {
 return IsA<HTMLImageElement>(element);
}
template <>
struct DowncastTraits<HTMLImageElement> {
 static bool AllowFrom(const Element& element) {
   return element.HasTagName(html_names::kImg);
 }
 static bool AllowFrom(const Node& node) {
   return node.IsElementNode() && IsA<HTMLImageElement>(To<Element>(node));
 }
 static bool AllowFrom(const EventTarget& event_target) {
    return event_target.IsNode() && To<Node>(event_target).IsElementNode() &&
            To<Element>(event_target).HasTagName(html_names::kImg);
 }
 static bool AllowFrom(const BindingObject& binding_object) {
    return binding_object.IsEventTarget() && To<EventTarget>(binding_object).IsNode() && To<Node>(binding_object).IsElementNode() &&
   To<HTMLElement>(binding_object).HasTagName(html_names::kImg);
 }
};
class HTMLScriptElement;
template <>
inline bool IsElementOfType<const HTMLScriptElement>(const Node& node) {
 return IsA<HTMLScriptElement>(node);
}
template <>
inline bool IsElementOfType<const HTMLScriptElement>(const HTMLElement& element) {
 return IsA<HTMLScriptElement>(element);
}
template <>
struct DowncastTraits<HTMLScriptElement> {
 static bool AllowFrom(const Element& element) {
   return element.HasTagName(html_names::kScript);
 }
 static bool AllowFrom(const Node& node) {
   return node.IsElementNode() && IsA<HTMLScriptElement>(To<Element>(node));
 }
 static bool AllowFrom(const EventTarget& event_target) {
    return event_target.IsNode() && To<Node>(event_target).IsElementNode() &&
            To<Element>(event_target).HasTagName(html_names::kScript);
 }
 static bool AllowFrom(const BindingObject& binding_object) {
    return binding_object.IsEventTarget() && To<EventTarget>(binding_object).IsNode() && To<Node>(binding_object).IsElementNode() &&
   To<HTMLElement>(binding_object).HasTagName(html_names::kScript);
 }
};
class HTMLIFrameElement;
template <>
inline bool IsElementOfType<const HTMLIFrameElement>(const Node& node) {
 return IsA<HTMLIFrameElement>(node);
}
template <>
inline bool IsElementOfType<const HTMLIFrameElement>(const HTMLElement& element) {
 return IsA<HTMLIFrameElement>(element);
}
template <>
struct DowncastTraits<HTMLIFrameElement> {
 static bool AllowFrom(const Element& element) {
   return element.HasTagName(html_names::kIframe);
 }
 static bool AllowFrom(const Node& node) {
   return node.IsElementNode() && IsA<HTMLIFrameElement>(To<Element>(node));
 }
 static bool AllowFrom(const EventTarget& event_target) {
    return event_target.IsNode() && To<Node>(event_target).IsElementNode() &&
            To<Element>(event_target).HasTagName(html_names::kIframe);
 }
 static bool AllowFrom(const BindingObject& binding_object) {
    return binding_object.IsEventTarget() && To<EventTarget>(binding_object).IsNode() && To<Node>(binding_object).IsElementNode() &&
   To<HTMLElement>(binding_object).HasTagName(html_names::kIframe);
 }
};
class HTMLParagraphElement;
template <>
inline bool IsElementOfType<const HTMLParagraphElement>(const Node& node) {
 return IsA<HTMLParagraphElement>(node);
}
template <>
inline bool IsElementOfType<const HTMLParagraphElement>(const HTMLElement& element) {
 return IsA<HTMLParagraphElement>(element);
}
template <>
struct DowncastTraits<HTMLParagraphElement> {
 static bool AllowFrom(const Element& element) {
   return element.HasTagName(html_names::kP);
 }
 static bool AllowFrom(const Node& node) {
   return node.IsElementNode() && IsA<HTMLParagraphElement>(To<Element>(node));
 }
 static bool AllowFrom(const EventTarget& event_target) {
    return event_target.IsNode() && To<Node>(event_target).IsElementNode() &&
            To<Element>(event_target).HasTagName(html_names::kP);
 }
 static bool AllowFrom(const BindingObject& binding_object) {
    return binding_object.IsEventTarget() && To<EventTarget>(binding_object).IsNode() && To<Node>(binding_object).IsElementNode() &&
   To<HTMLElement>(binding_object).HasTagName(html_names::kP);
 }
};
class HTMLPreElement;
template <>
inline bool IsElementOfType<const HTMLPreElement>(const Node& node) {
 return IsA<HTMLPreElement>(node);
}
template <>
inline bool IsElementOfType<const HTMLPreElement>(const HTMLElement& element) {
 return IsA<HTMLPreElement>(element);
}
template <>
struct DowncastTraits<HTMLPreElement> {
 static bool AllowFrom(const Element& element) {
   return element.HasTagName(html_names::kPre);
 }
 static bool AllowFrom(const Node& node) {
   return node.IsElementNode() && IsA<HTMLPreElement>(To<Element>(node));
 }
 static bool AllowFrom(const EventTarget& event_target) {
    return event_target.IsNode() && To<Node>(event_target).IsElementNode() &&
            To<Element>(event_target).HasTagName(html_names::kPre);
 }
 static bool AllowFrom(const BindingObject& binding_object) {
    return binding_object.IsEventTarget() && To<EventTarget>(binding_object).IsNode() && To<Node>(binding_object).IsElementNode() &&
   To<HTMLElement>(binding_object).HasTagName(html_names::kPre);
 }
};
class HTMLSpanElement;
template <>
inline bool IsElementOfType<const HTMLSpanElement>(const Node& node) {
 return IsA<HTMLSpanElement>(node);
}
template <>
inline bool IsElementOfType<const HTMLSpanElement>(const HTMLElement& element) {
 return IsA<HTMLSpanElement>(element);
}
template <>
struct DowncastTraits<HTMLSpanElement> {
 static bool AllowFrom(const Element& element) {
   return element.HasTagName(html_names::kSpan);
 }
 static bool AllowFrom(const Node& node) {
   return node.IsElementNode() && IsA<HTMLSpanElement>(To<Element>(node));
 }
 static bool AllowFrom(const EventTarget& event_target) {
    return event_target.IsNode() && To<Node>(event_target).IsElementNode() &&
            To<Element>(event_target).HasTagName(html_names::kSpan);
 }
 static bool AllowFrom(const BindingObject& binding_object) {
    return binding_object.IsEventTarget() && To<EventTarget>(binding_object).IsNode() && To<Node>(binding_object).IsElementNode() &&
   To<HTMLElement>(binding_object).HasTagName(html_names::kSpan);
 }
};
class HTMLUListElement;
template <>
inline bool IsElementOfType<const HTMLUListElement>(const Node& node) {
 return IsA<HTMLUListElement>(node);
}
template <>
inline bool IsElementOfType<const HTMLUListElement>(const HTMLElement& element) {
 return IsA<HTMLUListElement>(element);
}
template <>
struct DowncastTraits<HTMLUListElement> {
 static bool AllowFrom(const Element& element) {
   return element.HasTagName(html_names::kUl);
 }
 static bool AllowFrom(const Node& node) {
   return node.IsElementNode() && IsA<HTMLUListElement>(To<Element>(node));
 }
 static bool AllowFrom(const EventTarget& event_target) {
    return event_target.IsNode() && To<Node>(event_target).IsElementNode() &&
            To<Element>(event_target).HasTagName(html_names::kUl);
 }
 static bool AllowFrom(const BindingObject& binding_object) {
    return binding_object.IsEventTarget() && To<EventTarget>(binding_object).IsNode() && To<Node>(binding_object).IsElementNode() &&
   To<HTMLElement>(binding_object).HasTagName(html_names::kUl);
 }
};
class HTMLOListElement;
template <>
inline bool IsElementOfType<const HTMLOListElement>(const Node& node) {
 return IsA<HTMLOListElement>(node);
}
template <>
inline bool IsElementOfType<const HTMLOListElement>(const HTMLElement& element) {
 return IsA<HTMLOListElement>(element);
}
template <>
struct DowncastTraits<HTMLOListElement> {
 static bool AllowFrom(const Element& element) {
   return element.HasTagName(html_names::kOl);
 }
 static bool AllowFrom(const Node& node) {
   return node.IsElementNode() && IsA<HTMLOListElement>(To<Element>(node));
 }
 static bool AllowFrom(const EventTarget& event_target) {
    return event_target.IsNode() && To<Node>(event_target).IsElementNode() &&
            To<Element>(event_target).HasTagName(html_names::kOl);
 }
 static bool AllowFrom(const BindingObject& binding_object) {
    return binding_object.IsEventTarget() && To<EventTarget>(binding_object).IsNode() && To<Node>(binding_object).IsElementNode() &&
   To<HTMLElement>(binding_object).HasTagName(html_names::kOl);
 }
};
class HTMLLIElement;
template <>
inline bool IsElementOfType<const HTMLLIElement>(const Node& node) {
 return IsA<HTMLLIElement>(node);
}
template <>
inline bool IsElementOfType<const HTMLLIElement>(const HTMLElement& element) {
 return IsA<HTMLLIElement>(element);
}
template <>
struct DowncastTraits<HTMLLIElement> {
 static bool AllowFrom(const Element& element) {
   return element.HasTagName(html_names::kLi);
 }
 static bool AllowFrom(const Node& node) {
   return node.IsElementNode() && IsA<HTMLLIElement>(To<Element>(node));
 }
 static bool AllowFrom(const EventTarget& event_target) {
    return event_target.IsNode() && To<Node>(event_target).IsElementNode() &&
            To<Element>(event_target).HasTagName(html_names::kLi);
 }
 static bool AllowFrom(const BindingObject& binding_object) {
    return binding_object.IsEventTarget() && To<EventTarget>(binding_object).IsNode() && To<Node>(binding_object).IsElementNode() &&
   To<HTMLElement>(binding_object).HasTagName(html_names::kLi);
 }
};
class HTMLHeaderElement;
template <>
inline bool IsElementOfType<const HTMLHeaderElement>(const Node& node) {
 return IsA<HTMLHeaderElement>(node);
}
template <>
inline bool IsElementOfType<const HTMLHeaderElement>(const HTMLElement& element) {
 return IsA<HTMLHeaderElement>(element);
}
template <>
struct DowncastTraits<HTMLHeaderElement> {
 static bool AllowFrom(const Element& element) {
   return element.HasTagName(html_names::kHeader);
 }
 static bool AllowFrom(const Node& node) {
   return node.IsElementNode() && IsA<HTMLHeaderElement>(To<Element>(node));
 }
 static bool AllowFrom(const EventTarget& event_target) {
    return event_target.IsNode() && To<Node>(event_target).IsElementNode() &&
            To<Element>(event_target).HasTagName(html_names::kHeader);
 }
 static bool AllowFrom(const BindingObject& binding_object) {
    return binding_object.IsEventTarget() && To<EventTarget>(binding_object).IsNode() && To<Node>(binding_object).IsElementNode() &&
   To<HTMLElement>(binding_object).HasTagName(html_names::kHeader);
 }
};
class HTMLFooterElement;
template <>
inline bool IsElementOfType<const HTMLFooterElement>(const Node& node) {
 return IsA<HTMLFooterElement>(node);
}
template <>
inline bool IsElementOfType<const HTMLFooterElement>(const HTMLElement& element) {
 return IsA<HTMLFooterElement>(element);
}
template <>
struct DowncastTraits<HTMLFooterElement> {
 static bool AllowFrom(const Element& element) {
   return element.HasTagName(html_names::kFooter);
 }
 static bool AllowFrom(const Node& node) {
   return node.IsElementNode() && IsA<HTMLFooterElement>(To<Element>(node));
 }
 static bool AllowFrom(const EventTarget& event_target) {
    return event_target.IsNode() && To<Node>(event_target).IsElementNode() &&
            To<Element>(event_target).HasTagName(html_names::kFooter);
 }
 static bool AllowFrom(const BindingObject& binding_object) {
    return binding_object.IsEventTarget() && To<EventTarget>(binding_object).IsNode() && To<Node>(binding_object).IsElementNode() &&
   To<HTMLElement>(binding_object).HasTagName(html_names::kFooter);
 }
};
class HTMLNavElement;
template <>
inline bool IsElementOfType<const HTMLNavElement>(const Node& node) {
 return IsA<HTMLNavElement>(node);
}
template <>
inline bool IsElementOfType<const HTMLNavElement>(const HTMLElement& element) {
 return IsA<HTMLNavElement>(element);
}
template <>
struct DowncastTraits<HTMLNavElement> {
 static bool AllowFrom(const Element& element) {
   return element.HasTagName(html_names::kNav);
 }
 static bool AllowFrom(const Node& node) {
   return node.IsElementNode() && IsA<HTMLNavElement>(To<Element>(node));
 }
 static bool AllowFrom(const EventTarget& event_target) {
    return event_target.IsNode() && To<Node>(event_target).IsElementNode() &&
            To<Element>(event_target).HasTagName(html_names::kNav);
 }
 static bool AllowFrom(const BindingObject& binding_object) {
    return binding_object.IsEventTarget() && To<EventTarget>(binding_object).IsNode() && To<Node>(binding_object).IsElementNode() &&
   To<HTMLElement>(binding_object).HasTagName(html_names::kNav);
 }
};
class HTMLSectionElement;
template <>
inline bool IsElementOfType<const HTMLSectionElement>(const Node& node) {
 return IsA<HTMLSectionElement>(node);
}
template <>
inline bool IsElementOfType<const HTMLSectionElement>(const HTMLElement& element) {
 return IsA<HTMLSectionElement>(element);
}
template <>
struct DowncastTraits<HTMLSectionElement> {
 static bool AllowFrom(const Element& element) {
   return element.HasTagName(html_names::kSection);
 }
 static bool AllowFrom(const Node& node) {
   return node.IsElementNode() && IsA<HTMLSectionElement>(To<Element>(node));
 }
 static bool AllowFrom(const EventTarget& event_target) {
    return event_target.IsNode() && To<Node>(event_target).IsElementNode() &&
            To<Element>(event_target).HasTagName(html_names::kSection);
 }
 static bool AllowFrom(const BindingObject& binding_object) {
    return binding_object.IsEventTarget() && To<EventTarget>(binding_object).IsNode() && To<Node>(binding_object).IsElementNode() &&
   To<HTMLElement>(binding_object).HasTagName(html_names::kSection);
 }
};
class HTMLArticleElement;
template <>
inline bool IsElementOfType<const HTMLArticleElement>(const Node& node) {
 return IsA<HTMLArticleElement>(node);
}
template <>
inline bool IsElementOfType<const HTMLArticleElement>(const HTMLElement& element) {
 return IsA<HTMLArticleElement>(element);
}
template <>
struct DowncastTraits<HTMLArticleElement> {
 static bool AllowFrom(const Element& element) {
   return element.HasTagName(html_names::kArticle);
 }
 static bool AllowFrom(const Node& node) {
   return node.IsElementNode() && IsA<HTMLArticleElement>(To<Element>(node));
 }
 static bool AllowFrom(const EventTarget& event_target) {
    return event_target.IsNode() && To<Node>(event_target).IsElementNode() &&
            To<Element>(event_target).HasTagName(html_names::kArticle);
 }
 static bool AllowFrom(const BindingObject& binding_object) {
    return binding_object.IsEventTarget() && To<EventTarget>(binding_object).IsNode() && To<Node>(binding_object).IsElementNode() &&
   To<HTMLElement>(binding_object).HasTagName(html_names::kArticle);
 }
};
class HTMLStrongElement;
template <>
inline bool IsElementOfType<const HTMLStrongElement>(const Node& node) {
 return IsA<HTMLStrongElement>(node);
}
template <>
inline bool IsElementOfType<const HTMLStrongElement>(const HTMLElement& element) {
 return IsA<HTMLStrongElement>(element);
}
template <>
struct DowncastTraits<HTMLStrongElement> {
 static bool AllowFrom(const Element& element) {
   return element.HasTagName(html_names::kStrong);
 }
 static bool AllowFrom(const Node& node) {
   return node.IsElementNode() && IsA<HTMLStrongElement>(To<Element>(node));
 }
 static bool AllowFrom(const EventTarget& event_target) {
    return event_target.IsNode() && To<Node>(event_target).IsElementNode() &&
            To<Element>(event_target).HasTagName(html_names::kStrong);
 }
 static bool AllowFrom(const BindingObject& binding_object) {
    return binding_object.IsEventTarget() && To<EventTarget>(binding_object).IsNode() && To<Node>(binding_object).IsElementNode() &&
   To<HTMLElement>(binding_object).HasTagName(html_names::kStrong);
 }
};
class HTMLEmElement;
template <>
inline bool IsElementOfType<const HTMLEmElement>(const Node& node) {
 return IsA<HTMLEmElement>(node);
}
template <>
inline bool IsElementOfType<const HTMLEmElement>(const HTMLElement& element) {
 return IsA<HTMLEmElement>(element);
}
template <>
struct DowncastTraits<HTMLEmElement> {
 static bool AllowFrom(const Element& element) {
   return element.HasTagName(html_names::kEm);
 }
 static bool AllowFrom(const Node& node) {
   return node.IsElementNode() && IsA<HTMLEmElement>(To<Element>(node));
 }
 static bool AllowFrom(const EventTarget& event_target) {
    return event_target.IsNode() && To<Node>(event_target).IsElementNode() &&
            To<Element>(event_target).HasTagName(html_names::kEm);
 }
 static bool AllowFrom(const BindingObject& binding_object) {
    return binding_object.IsEventTarget() && To<EventTarget>(binding_object).IsNode() && To<Node>(binding_object).IsElementNode() &&
   To<HTMLElement>(binding_object).HasTagName(html_names::kEm);
 }
};
class HTMLCodeElement;
template <>
inline bool IsElementOfType<const HTMLCodeElement>(const Node& node) {
 return IsA<HTMLCodeElement>(node);
}
template <>
inline bool IsElementOfType<const HTMLCodeElement>(const HTMLElement& element) {
 return IsA<HTMLCodeElement>(element);
}
template <>
struct DowncastTraits<HTMLCodeElement> {
 static bool AllowFrom(const Element& element) {
   return element.HasTagName(html_names::kCode);
 }
 static bool AllowFrom(const Node& node) {
   return node.IsElementNode() && IsA<HTMLCodeElement>(To<Element>(node));
 }
 static bool AllowFrom(const EventTarget& event_target) {
    return event_target.IsNode() && To<Node>(event_target).IsElementNode() &&
            To<Element>(event_target).HasTagName(html_names::kCode);
 }
 static bool AllowFrom(const BindingObject& binding_object) {
    return binding_object.IsEventTarget() && To<EventTarget>(binding_object).IsNode() && To<Node>(binding_object).IsElementNode() &&
   To<HTMLElement>(binding_object).HasTagName(html_names::kCode);
 }
};
class HTMLBoldElement;
template <>
inline bool IsElementOfType<const HTMLBoldElement>(const Node& node) {
 return IsA<HTMLBoldElement>(node);
}
template <>
inline bool IsElementOfType<const HTMLBoldElement>(const HTMLElement& element) {
 return IsA<HTMLBoldElement>(element);
}
template <>
struct DowncastTraits<HTMLBoldElement> {
 static bool AllowFrom(const Element& element) {
   return element.HasTagName(html_names::kB);
 }
 static bool AllowFrom(const Node& node) {
   return node.IsElementNode() && IsA<HTMLBoldElement>(To<Element>(node));
 }
 static bool AllowFrom(const EventTarget& event_target) {
    return event_target.IsNode() && To<Node>(event_target).IsElementNode() &&
            To<Element>(event_target).HasTagName(html_names::kB);
 }
 static bool AllowFrom(const BindingObject& binding_object) {
    return binding_object.IsEventTarget() && To<EventTarget>(binding_object).IsNode() && To<Node>(binding_object).IsElementNode() &&
   To<HTMLElement>(binding_object).HasTagName(html_names::kB);
 }
};
class HTMLItalicElement;
template <>
inline bool IsElementOfType<const HTMLItalicElement>(const Node& node) {
 return IsA<HTMLItalicElement>(node);
}
template <>
inline bool IsElementOfType<const HTMLItalicElement>(const HTMLElement& element) {
 return IsA<HTMLItalicElement>(element);
}
template <>
struct DowncastTraits<HTMLItalicElement> {
 static bool AllowFrom(const Element& element) {
   return element.HasTagName(html_names::kI);
 }
 static bool AllowFrom(const Node& node) {
   return node.IsElementNode() && IsA<HTMLItalicElement>(To<Element>(node));
 }
 static bool AllowFrom(const EventTarget& event_target) {
    return event_target.IsNode() && To<Node>(event_target).IsElementNode() &&
            To<Element>(event_target).HasTagName(html_names::kI);
 }
 static bool AllowFrom(const BindingObject& binding_object) {
    return binding_object.IsEventTarget() && To<EventTarget>(binding_object).IsNode() && To<Node>(binding_object).IsElementNode() &&
   To<HTMLElement>(binding_object).HasTagName(html_names::kI);
 }
};
class HTMLUnderlineElement;
template <>
inline bool IsElementOfType<const HTMLUnderlineElement>(const Node& node) {
 return IsA<HTMLUnderlineElement>(node);
}
template <>
inline bool IsElementOfType<const HTMLUnderlineElement>(const HTMLElement& element) {
 return IsA<HTMLUnderlineElement>(element);
}
template <>
struct DowncastTraits<HTMLUnderlineElement> {
 static bool AllowFrom(const Element& element) {
   return element.HasTagName(html_names::kU);
 }
 static bool AllowFrom(const Node& node) {
   return node.IsElementNode() && IsA<HTMLUnderlineElement>(To<Element>(node));
 }
 static bool AllowFrom(const EventTarget& event_target) {
    return event_target.IsNode() && To<Node>(event_target).IsElementNode() &&
            To<Element>(event_target).HasTagName(html_names::kU);
 }
 static bool AllowFrom(const BindingObject& binding_object) {
    return binding_object.IsEventTarget() && To<EventTarget>(binding_object).IsNode() && To<Node>(binding_object).IsElementNode() &&
   To<HTMLElement>(binding_object).HasTagName(html_names::kU);
 }
};
class HTMLStrikethroughElement;
template <>
inline bool IsElementOfType<const HTMLStrikethroughElement>(const Node& node) {
 return IsA<HTMLStrikethroughElement>(node);
}
template <>
inline bool IsElementOfType<const HTMLStrikethroughElement>(const HTMLElement& element) {
 return IsA<HTMLStrikethroughElement>(element);
}
template <>
struct DowncastTraits<HTMLStrikethroughElement> {
 static bool AllowFrom(const Element& element) {
   return element.HasTagName(html_names::kS);
 }
 static bool AllowFrom(const Node& node) {
   return node.IsElementNode() && IsA<HTMLStrikethroughElement>(To<Element>(node));
 }
 static bool AllowFrom(const EventTarget& event_target) {
    return event_target.IsNode() && To<Node>(event_target).IsElementNode() &&
            To<Element>(event_target).HasTagName(html_names::kS);
 }
 static bool AllowFrom(const BindingObject& binding_object) {
    return binding_object.IsEventTarget() && To<EventTarget>(binding_object).IsNode() && To<Node>(binding_object).IsElementNode() &&
   To<HTMLElement>(binding_object).HasTagName(html_names::kS);
 }
};
class HTMLMarkElement;
template <>
inline bool IsElementOfType<const HTMLMarkElement>(const Node& node) {
 return IsA<HTMLMarkElement>(node);
}
template <>
inline bool IsElementOfType<const HTMLMarkElement>(const HTMLElement& element) {
 return IsA<HTMLMarkElement>(element);
}
template <>
struct DowncastTraits<HTMLMarkElement> {
 static bool AllowFrom(const Element& element) {
   return element.HasTagName(html_names::kMark);
 }
 static bool AllowFrom(const Node& node) {
   return node.IsElementNode() && IsA<HTMLMarkElement>(To<Element>(node));
 }
 static bool AllowFrom(const EventTarget& event_target) {
    return event_target.IsNode() && To<Node>(event_target).IsElementNode() &&
            To<Element>(event_target).HasTagName(html_names::kMark);
 }
 static bool AllowFrom(const BindingObject& binding_object) {
    return binding_object.IsEventTarget() && To<EventTarget>(binding_object).IsNode() && To<Node>(binding_object).IsElementNode() &&
   To<HTMLElement>(binding_object).HasTagName(html_names::kMark);
 }
};
class HTMLSmallElement;
template <>
inline bool IsElementOfType<const HTMLSmallElement>(const Node& node) {
 return IsA<HTMLSmallElement>(node);
}
template <>
inline bool IsElementOfType<const HTMLSmallElement>(const HTMLElement& element) {
 return IsA<HTMLSmallElement>(element);
}
template <>
struct DowncastTraits<HTMLSmallElement> {
 static bool AllowFrom(const Element& element) {
   return element.HasTagName(html_names::kSmall);
 }
 static bool AllowFrom(const Node& node) {
   return node.IsElementNode() && IsA<HTMLSmallElement>(To<Element>(node));
 }
 static bool AllowFrom(const EventTarget& event_target) {
    return event_target.IsNode() && To<Node>(event_target).IsElementNode() &&
            To<Element>(event_target).HasTagName(html_names::kSmall);
 }
 static bool AllowFrom(const BindingObject& binding_object) {
    return binding_object.IsEventTarget() && To<EventTarget>(binding_object).IsNode() && To<Node>(binding_object).IsElementNode() &&
   To<HTMLElement>(binding_object).HasTagName(html_names::kSmall);
 }
};
class HTMLHRElement;
template <>
inline bool IsElementOfType<const HTMLHRElement>(const Node& node) {
 return IsA<HTMLHRElement>(node);
}
template <>
inline bool IsElementOfType<const HTMLHRElement>(const HTMLElement& element) {
 return IsA<HTMLHRElement>(element);
}
template <>
struct DowncastTraits<HTMLHRElement> {
 static bool AllowFrom(const Element& element) {
   return element.HasTagName(html_names::kHr);
 }
 static bool AllowFrom(const Node& node) {
   return node.IsElementNode() && IsA<HTMLHRElement>(To<Element>(node));
 }
 static bool AllowFrom(const EventTarget& event_target) {
    return event_target.IsNode() && To<Node>(event_target).IsElementNode() &&
            To<Element>(event_target).HasTagName(html_names::kHr);
 }
 static bool AllowFrom(const BindingObject& binding_object) {
    return binding_object.IsEventTarget() && To<EventTarget>(binding_object).IsNode() && To<Node>(binding_object).IsElementNode() &&
   To<HTMLElement>(binding_object).HasTagName(html_names::kHr);
 }
};
class HTMLDLElement;
template <>
inline bool IsElementOfType<const HTMLDLElement>(const Node& node) {
 return IsA<HTMLDLElement>(node);
}
template <>
inline bool IsElementOfType<const HTMLDLElement>(const HTMLElement& element) {
 return IsA<HTMLDLElement>(element);
}
template <>
struct DowncastTraits<HTMLDLElement> {
 static bool AllowFrom(const Element& element) {
   return element.HasTagName(html_names::kDl);
 }
 static bool AllowFrom(const Node& node) {
   return node.IsElementNode() && IsA<HTMLDLElement>(To<Element>(node));
 }
 static bool AllowFrom(const EventTarget& event_target) {
    return event_target.IsNode() && To<Node>(event_target).IsElementNode() &&
            To<Element>(event_target).HasTagName(html_names::kDl);
 }
 static bool AllowFrom(const BindingObject& binding_object) {
    return binding_object.IsEventTarget() && To<EventTarget>(binding_object).IsNode() && To<Node>(binding_object).IsElementNode() &&
   To<HTMLElement>(binding_object).HasTagName(html_names::kDl);
 }
};
class HTMLDTElement;
template <>
inline bool IsElementOfType<const HTMLDTElement>(const Node& node) {
 return IsA<HTMLDTElement>(node);
}
template <>
inline bool IsElementOfType<const HTMLDTElement>(const HTMLElement& element) {
 return IsA<HTMLDTElement>(element);
}
template <>
struct DowncastTraits<HTMLDTElement> {
 static bool AllowFrom(const Element& element) {
   return element.HasTagName(html_names::kDt);
 }
 static bool AllowFrom(const Node& node) {
   return node.IsElementNode() && IsA<HTMLDTElement>(To<Element>(node));
 }
 static bool AllowFrom(const EventTarget& event_target) {
    return event_target.IsNode() && To<Node>(event_target).IsElementNode() &&
            To<Element>(event_target).HasTagName(html_names::kDt);
 }
 static bool AllowFrom(const BindingObject& binding_object) {
    return binding_object.IsEventTarget() && To<EventTarget>(binding_object).IsNode() && To<Node>(binding_object).IsElementNode() &&
   To<HTMLElement>(binding_object).HasTagName(html_names::kDt);
 }
};
class HTMLDDElement;
template <>
inline bool IsElementOfType<const HTMLDDElement>(const Node& node) {
 return IsA<HTMLDDElement>(node);
}
template <>
inline bool IsElementOfType<const HTMLDDElement>(const HTMLElement& element) {
 return IsA<HTMLDDElement>(element);
}
template <>
struct DowncastTraits<HTMLDDElement> {
 static bool AllowFrom(const Element& element) {
   return element.HasTagName(html_names::kDd);
 }
 static bool AllowFrom(const Node& node) {
   return node.IsElementNode() && IsA<HTMLDDElement>(To<Element>(node));
 }
 static bool AllowFrom(const EventTarget& event_target) {
    return event_target.IsNode() && To<Node>(event_target).IsElementNode() &&
            To<Element>(event_target).HasTagName(html_names::kDd);
 }
 static bool AllowFrom(const BindingObject& binding_object) {
    return binding_object.IsEventTarget() && To<EventTarget>(binding_object).IsNode() && To<Node>(binding_object).IsElementNode() &&
   To<HTMLElement>(binding_object).HasTagName(html_names::kDd);
 }
};
class HTMLFigureElement;
template <>
inline bool IsElementOfType<const HTMLFigureElement>(const Node& node) {
 return IsA<HTMLFigureElement>(node);
}
template <>
inline bool IsElementOfType<const HTMLFigureElement>(const HTMLElement& element) {
 return IsA<HTMLFigureElement>(element);
}
template <>
struct DowncastTraits<HTMLFigureElement> {
 static bool AllowFrom(const Element& element) {
   return element.HasTagName(html_names::kFigure);
 }
 static bool AllowFrom(const Node& node) {
   return node.IsElementNode() && IsA<HTMLFigureElement>(To<Element>(node));
 }
 static bool AllowFrom(const EventTarget& event_target) {
    return event_target.IsNode() && To<Node>(event_target).IsElementNode() &&
            To<Element>(event_target).HasTagName(html_names::kFigure);
 }
 static bool AllowFrom(const BindingObject& binding_object) {
    return binding_object.IsEventTarget() && To<EventTarget>(binding_object).IsNode() && To<Node>(binding_object).IsElementNode() &&
   To<HTMLElement>(binding_object).HasTagName(html_names::kFigure);
 }
};
class HTMLFigCaptionElement;
template <>
inline bool IsElementOfType<const HTMLFigCaptionElement>(const Node& node) {
 return IsA<HTMLFigCaptionElement>(node);
}
template <>
inline bool IsElementOfType<const HTMLFigCaptionElement>(const HTMLElement& element) {
 return IsA<HTMLFigCaptionElement>(element);
}
template <>
struct DowncastTraits<HTMLFigCaptionElement> {
 static bool AllowFrom(const Element& element) {
   return element.HasTagName(html_names::kFigcaption);
 }
 static bool AllowFrom(const Node& node) {
   return node.IsElementNode() && IsA<HTMLFigCaptionElement>(To<Element>(node));
 }
 static bool AllowFrom(const EventTarget& event_target) {
    return event_target.IsNode() && To<Node>(event_target).IsElementNode() &&
            To<Element>(event_target).HasTagName(html_names::kFigcaption);
 }
 static bool AllowFrom(const BindingObject& binding_object) {
    return binding_object.IsEventTarget() && To<EventTarget>(binding_object).IsNode() && To<Node>(binding_object).IsElementNode() &&
   To<HTMLElement>(binding_object).HasTagName(html_names::kFigcaption);
 }
};
class HTMLAddressElement;
template <>
inline bool IsElementOfType<const HTMLAddressElement>(const Node& node) {
 return IsA<HTMLAddressElement>(node);
}
template <>
inline bool IsElementOfType<const HTMLAddressElement>(const HTMLElement& element) {
 return IsA<HTMLAddressElement>(element);
}
template <>
struct DowncastTraits<HTMLAddressElement> {
 static bool AllowFrom(const Element& element) {
   return element.HasTagName(html_names::kAddress);
 }
 static bool AllowFrom(const Node& node) {
   return node.IsElementNode() && IsA<HTMLAddressElement>(To<Element>(node));
 }
 static bool AllowFrom(const EventTarget& event_target) {
    return event_target.IsNode() && To<Node>(event_target).IsElementNode() &&
            To<Element>(event_target).HasTagName(html_names::kAddress);
 }
 static bool AllowFrom(const BindingObject& binding_object) {
    return binding_object.IsEventTarget() && To<EventTarget>(binding_object).IsNode() && To<Node>(binding_object).IsElementNode() &&
   To<HTMLElement>(binding_object).HasTagName(html_names::kAddress);
 }
};
class HTMLAsideElement;
template <>
inline bool IsElementOfType<const HTMLAsideElement>(const Node& node) {
 return IsA<HTMLAsideElement>(node);
}
template <>
inline bool IsElementOfType<const HTMLAsideElement>(const HTMLElement& element) {
 return IsA<HTMLAsideElement>(element);
}
template <>
struct DowncastTraits<HTMLAsideElement> {
 static bool AllowFrom(const Element& element) {
   return element.HasTagName(html_names::kAside);
 }
 static bool AllowFrom(const Node& node) {
   return node.IsElementNode() && IsA<HTMLAsideElement>(To<Element>(node));
 }
 static bool AllowFrom(const EventTarget& event_target) {
    return event_target.IsNode() && To<Node>(event_target).IsElementNode() &&
            To<Element>(event_target).HasTagName(html_names::kAside);
 }
 static bool AllowFrom(const BindingObject& binding_object) {
    return binding_object.IsEventTarget() && To<EventTarget>(binding_object).IsNode() && To<Node>(binding_object).IsElementNode() &&
   To<HTMLElement>(binding_object).HasTagName(html_names::kAside);
 }
};
class HTMLMainElement;
template <>
inline bool IsElementOfType<const HTMLMainElement>(const Node& node) {
 return IsA<HTMLMainElement>(node);
}
template <>
inline bool IsElementOfType<const HTMLMainElement>(const HTMLElement& element) {
 return IsA<HTMLMainElement>(element);
}
template <>
struct DowncastTraits<HTMLMainElement> {
 static bool AllowFrom(const Element& element) {
   return element.HasTagName(html_names::kMain);
 }
 static bool AllowFrom(const Node& node) {
   return node.IsElementNode() && IsA<HTMLMainElement>(To<Element>(node));
 }
 static bool AllowFrom(const EventTarget& event_target) {
    return event_target.IsNode() && To<Node>(event_target).IsElementNode() &&
            To<Element>(event_target).HasTagName(html_names::kMain);
 }
 static bool AllowFrom(const BindingObject& binding_object) {
    return binding_object.IsEventTarget() && To<EventTarget>(binding_object).IsNode() && To<Node>(binding_object).IsElementNode() &&
   To<HTMLElement>(binding_object).HasTagName(html_names::kMain);
 }
};
class HTMLLabelElement;
template <>
inline bool IsElementOfType<const HTMLLabelElement>(const Node& node) {
 return IsA<HTMLLabelElement>(node);
}
template <>
inline bool IsElementOfType<const HTMLLabelElement>(const HTMLElement& element) {
 return IsA<HTMLLabelElement>(element);
}
template <>
struct DowncastTraits<HTMLLabelElement> {
 static bool AllowFrom(const Element& element) {
   return element.HasTagName(html_names::kLabel);
 }
 static bool AllowFrom(const Node& node) {
   return node.IsElementNode() && IsA<HTMLLabelElement>(To<Element>(node));
 }
 static bool AllowFrom(const EventTarget& event_target) {
    return event_target.IsNode() && To<Node>(event_target).IsElementNode() &&
            To<Element>(event_target).HasTagName(html_names::kLabel);
 }
 static bool AllowFrom(const BindingObject& binding_object) {
    return binding_object.IsEventTarget() && To<EventTarget>(binding_object).IsNode() && To<Node>(binding_object).IsElementNode() &&
   To<HTMLElement>(binding_object).HasTagName(html_names::kLabel);
 }
};
class HTMLDelElement;
template <>
inline bool IsElementOfType<const HTMLDelElement>(const Node& node) {
 return IsA<HTMLDelElement>(node);
}
template <>
inline bool IsElementOfType<const HTMLDelElement>(const HTMLElement& element) {
 return IsA<HTMLDelElement>(element);
}
template <>
struct DowncastTraits<HTMLDelElement> {
 static bool AllowFrom(const Element& element) {
   return element.HasTagName(html_names::kDel);
 }
 static bool AllowFrom(const Node& node) {
   return node.IsElementNode() && IsA<HTMLDelElement>(To<Element>(node));
 }
 static bool AllowFrom(const EventTarget& event_target) {
    return event_target.IsNode() && To<Node>(event_target).IsElementNode() &&
            To<Element>(event_target).HasTagName(html_names::kDel);
 }
 static bool AllowFrom(const BindingObject& binding_object) {
    return binding_object.IsEventTarget() && To<EventTarget>(binding_object).IsNode() && To<Node>(binding_object).IsElementNode() &&
   To<HTMLElement>(binding_object).HasTagName(html_names::kDel);
 }
};
class HTMLInsElement;
template <>
inline bool IsElementOfType<const HTMLInsElement>(const Node& node) {
 return IsA<HTMLInsElement>(node);
}
template <>
inline bool IsElementOfType<const HTMLInsElement>(const HTMLElement& element) {
 return IsA<HTMLInsElement>(element);
}
template <>
struct DowncastTraits<HTMLInsElement> {
 static bool AllowFrom(const Element& element) {
   return element.HasTagName(html_names::kIns);
 }
 static bool AllowFrom(const Node& node) {
   return node.IsElementNode() && IsA<HTMLInsElement>(To<Element>(node));
 }
 static bool AllowFrom(const EventTarget& event_target) {
    return event_target.IsNode() && To<Node>(event_target).IsElementNode() &&
            To<Element>(event_target).HasTagName(html_names::kIns);
 }
 static bool AllowFrom(const BindingObject& binding_object) {
    return binding_object.IsEventTarget() && To<EventTarget>(binding_object).IsNode() && To<Node>(binding_object).IsElementNode() &&
   To<HTMLElement>(binding_object).HasTagName(html_names::kIns);
 }
};
class HTMLTitleElement;
template <>
inline bool IsElementOfType<const HTMLTitleElement>(const Node& node) {
 return IsA<HTMLTitleElement>(node);
}
template <>
inline bool IsElementOfType<const HTMLTitleElement>(const HTMLElement& element) {
 return IsA<HTMLTitleElement>(element);
}
template <>
struct DowncastTraits<HTMLTitleElement> {
 static bool AllowFrom(const Element& element) {
   return element.HasTagName(html_names::kTitle);
 }
 static bool AllowFrom(const Node& node) {
   return node.IsElementNode() && IsA<HTMLTitleElement>(To<Element>(node));
 }
 static bool AllowFrom(const EventTarget& event_target) {
    return event_target.IsNode() && To<Node>(event_target).IsElementNode() &&
            To<Element>(event_target).HasTagName(html_names::kTitle);
 }
 static bool AllowFrom(const BindingObject& binding_object) {
    return binding_object.IsEventTarget() && To<EventTarget>(binding_object).IsNode() && To<Node>(binding_object).IsElementNode() &&
   To<HTMLElement>(binding_object).HasTagName(html_names::kTitle);
 }
};
class HTMLMetaElement;
template <>
inline bool IsElementOfType<const HTMLMetaElement>(const Node& node) {
 return IsA<HTMLMetaElement>(node);
}
template <>
inline bool IsElementOfType<const HTMLMetaElement>(const HTMLElement& element) {
 return IsA<HTMLMetaElement>(element);
}
template <>
struct DowncastTraits<HTMLMetaElement> {
 static bool AllowFrom(const Element& element) {
   return element.HasTagName(html_names::kMeta);
 }
 static bool AllowFrom(const Node& node) {
   return node.IsElementNode() && IsA<HTMLMetaElement>(To<Element>(node));
 }
 static bool AllowFrom(const EventTarget& event_target) {
    return event_target.IsNode() && To<Node>(event_target).IsElementNode() &&
            To<Element>(event_target).HasTagName(html_names::kMeta);
 }
 static bool AllowFrom(const BindingObject& binding_object) {
    return binding_object.IsEventTarget() && To<EventTarget>(binding_object).IsNode() && To<Node>(binding_object).IsElementNode() &&
   To<HTMLElement>(binding_object).HasTagName(html_names::kMeta);
 }
};
class HTMLNoScriptElement;
template <>
inline bool IsElementOfType<const HTMLNoScriptElement>(const Node& node) {
 return IsA<HTMLNoScriptElement>(node);
}
template <>
inline bool IsElementOfType<const HTMLNoScriptElement>(const HTMLElement& element) {
 return IsA<HTMLNoScriptElement>(element);
}
template <>
struct DowncastTraits<HTMLNoScriptElement> {
 static bool AllowFrom(const Element& element) {
   return element.HasTagName(html_names::kNoscript);
 }
 static bool AllowFrom(const Node& node) {
   return node.IsElementNode() && IsA<HTMLNoScriptElement>(To<Element>(node));
 }
 static bool AllowFrom(const EventTarget& event_target) {
    return event_target.IsNode() && To<Node>(event_target).IsElementNode() &&
            To<Element>(event_target).HasTagName(html_names::kNoscript);
 }
 static bool AllowFrom(const BindingObject& binding_object) {
    return binding_object.IsEventTarget() && To<EventTarget>(binding_object).IsNode() && To<Node>(binding_object).IsElementNode() &&
   To<HTMLElement>(binding_object).HasTagName(html_names::kNoscript);
 }
};
}
#endif