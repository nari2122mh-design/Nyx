// Reused verbatim from MoniteOB56-main (RequireESP/MetaFreeOffsets.h):
// exact user-supplied UnityFramework + global-metadata.dat for the OB56 build
// whose Mach-O UUID is kTargetUUID below. getRealOffset() refuses to resolve
// anything unless the loaded UnityFramework has this exact UUID, so a
// mismatched build yields null pointers (checked) rather than wrong addresses.
#pragma once
#include <cstdint>
namespace MetaFree {
static constexpr uint64_t kPreferredImageBase = UINT64_C(0x0);
static constexpr uint8_t kTargetUUID[16] = {0x58,0xbe,0xd7,0x49,0xd1,0x78,0x30,0x3a,0xa6,0x6e,0x5b,0x9b,0x51,0x3b,0x92,0xbc};
static constexpr char kTargetVersion[] = "OB56 (supplied binary)";

// --- IL2CPP metadata API entry points used by RequireESP/PlayerDictionary.h ---
// Filled from MoniteOB56-main/RequireESP/MetaFreeOffsets.h (same UUID, so same framework).
// Not tested on a device. The old text below describes the unset case and is kept as the
// recipe for re-finding them on a new build.
// getRealOffset(0) already returns 0 by contract (see Resolver.mm), so every
// FK5DictionaryRuntime::API function pointer below stays null, API::valid()
// returns false, and IL2CppPlayerDict::resolve() refuses to run: ESP and
// Aimbot simply see zero enemies instead of reading through a guessed
// struct layout. Fill these in and DrawEsp()/AimbotRun() start working with
// no other code change needed.
//
// How to find each one on this exact UnityFramework (UUID above):
//   1. Check first whether they're just exported symbols: these are the
//      IL2CPP runtime's own C API, so `nm -gU UnityFramework | grep il2cpp_`
//      (or `nm` on the extracted __TEXT if the framework is still encrypted)
//      may show them already resolvable by name with dlsym() - that is
//      simpler and more build-portable than an RVA, and worth doing instead
//      of this table if it works. If dlsym works, change
//      FK5DictionaryRuntime::bind<Fn>(rva) in PlayerDictionary.h to a
//      dlsym-based bind instead of getRealOffset(rva), and this whole block
//      becomes unnecessary.
//   2. If not exported, locate each by xref in IDA/Ghidra/Binary Ninja:
//      ObjectGetClass   - the function every "il2cpp_object_get_class" call
//                          resolves to; reads a fixed offset (the
//                          Il2CppClass*) out of any IL2CPP object header.
//      ClassGetField    - resolves "il2cpp_class_get_field_from_name" calls;
//                          takes (Il2CppClass*, const char* fieldName).
//      FieldGetOffset   - resolves "il2cpp_field_get_offset" calls; takes a
//                          FieldInfo* and returns its byte offset.
//      ClassGetElement  - resolves "il2cpp_class_get_element_class" calls;
//                          takes an array's Il2CppClass* and returns its
//                          element Il2CppClass*.
//      ClassValueSize   - resolves "il2cpp_class_value_size" calls; takes
//                          (Il2CppClass*, uint32_t* alignment) and returns
//                          the boxed value-type size.
//      ArrayLength      - resolves "il2cpp_array_length" calls; takes an
//                          Il2CppArray* and returns its element count.
//      ArrayHeaderSize  - NOT an exported API: this is the fixed byte size
//                          of an Il2CppArray header before its elements
//                          start (commonly 0x20 on arm64 IL2CPP, but THIS
//                          build's value must be confirmed in ReClass
//                          against a dumped Dictionary<K,V>._entries array,
//                          never assumed).
//      ObjectHeaderSize - NOT an exported API: the fixed byte size of an
//                          Il2CppObject header before its first field
//                          (commonly 0x10 on arm64 IL2CPP; same caveat).
//   3. Confirm each by breaking on a live match and checking the field
//      actually holds what its name says before trusting it.
static constexpr uint64_t ObjectGetClass   = UINT64_C(0xA0172DC); // from MoniteOB56-main MetaFreeOffsets.h (C ABI, no MethodInfo); same UUID
static constexpr uint64_t ClassGetField    = UINT64_C(0xA016934); // from MoniteOB56-main MetaFreeOffsets.h (C ABI, no MethodInfo); same UUID
static constexpr uint64_t FieldGetOffset   = UINT64_C(0xA017030); // from MoniteOB56-main MetaFreeOffsets.h (C ABI, no MethodInfo); same UUID
static constexpr uint64_t ClassGetElement  = UINT64_C(0xA016918); // from MoniteOB56-main MetaFreeOffsets.h (C ABI, no MethodInfo); same UUID
static constexpr uint64_t ClassValueSize   = UINT64_C(0xA016978); // from MoniteOB56-main MetaFreeOffsets.h (C ABI, no MethodInfo); same UUID
static constexpr uint64_t ArrayLength      = UINT64_C(0xA0168C0); // from MoniteOB56-main MetaFreeOffsets.h (C ABI, no MethodInfo); same UUID
static constexpr uint64_t ArrayHeaderSize  = UINT64_C(0xA0171D0); // from MoniteOB56-main MetaFreeOffsets.h (C ABI, no MethodInfo); same UUID
static constexpr uint64_t ObjectHeaderSize = UINT64_C(0xA0171C8); // from MoniteOB56-main MetaFreeOffsets.h (C ABI, no MethodInfo); same UUID
} // namespace MetaFree
