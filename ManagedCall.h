// Reused verbatim from MoniteOB56-main (RequireESP/ManagedCall.h). Kept in
// namespace OB56 (not renamed) because RequireESP/Esp.h, copied unmodified
// from that project, calls OB56::call<...> directly.
#pragma once
#include <cstdint>
#include <type_traits>
#include "Resolver.h"
namespace OB56 {
template<class Return, class... Args>
Return call(uintptr_t rva, Args... args) {
    using Native=Return(*)(Args...,const void*);
    auto fn=reinterpret_cast<Native>(getRealOffset(rva));
    if constexpr (std::is_void_v<Return>) {
        if (fn) fn(args...,nullptr);
    } else {
        return fn ? fn(args...,nullptr) : Return{};
    }
}
}
