/*
 * WebF JS thread profiler hooks.
 *
 * Compatibility shim: the original header ships with the profiler-enabled
 * quickjs fork but is not part of this source snapshot. All call sites in
 * quickjs.c are guarded by webf_js_profiler_enabled(), so no-op inline
 * implementations simply keep the profiler off and behave exactly like a
 * build where the feature was never enabled.
 */
#ifndef JS_PROFILER_HOOKS_H
#define JS_PROFILER_HOOKS_H

#include <stdbool.h>
#include <stdint.h>

typedef uint32_t JSAtom;

#ifdef __cplusplus
extern "C" {
#endif

static inline bool webf_js_profiler_enabled(void) { return false; }

/* Returns a profiler slot index (>= 0) or -1 when profiling is off. */
static inline int webf_js_profiler_on_function_entry(int type, JSAtom atom) {
  (void)type;
  (void)atom;
  return -1;
}

static inline void webf_js_profiler_on_function_exit(int index) { (void)index; }

static inline bool webf_js_profiler_is_atom_known(JSAtom atom) {
  (void)atom;
  return true;
}

static inline void webf_js_profiler_register_atom_name(JSAtom atom, const char *name) {
  (void)atom;
  (void)name;
}

#ifdef __cplusplus
}
#endif

#endif /* JS_PROFILER_HOOKS_H */
