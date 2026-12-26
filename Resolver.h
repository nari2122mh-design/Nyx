#pragma once
#include <cstdint>
#ifdef __cplusplus
extern "C" {
#endif
// Returns 0 if UnityFramework with MetaFree::kTargetUUID isn't loaded, or if
// rva doesn't land inside its __TEXT. Never returns a guessed address.
uint64_t getRealOffset(uint64_t rva);
#ifdef __cplusplus
}
#endif
