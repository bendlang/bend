#ifndef BEND_TEST_EFFECT_INCLUDE_VALUE
#define BEND_TEST_EFFECT_INCLUDE_VALUE

#include "effect_include_offset.c"

static Term answer_value(void) {
  return (Term)(40 + BEND_TEST_EFFECT_INCLUDE_OFFSET);
}

#endif
