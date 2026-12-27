// Reused verbatim from MoniteOB56-main (RequireESP/AddressResolver.mm).
// Read-only address resolution gated on the Mach-O UUID in MetaFreeOffsets.h;
// does not patch or hook anything itself.
#include "Resolver.h"
#include "MetaFreeOffsets.h"
#include <mach-o/loader.h>
#include <mach-o/dyld.h>
#include <mach/mach.h>
#include <cstring>
#include <mutex>
#include <chrono>
namespace {
struct Image { const mach_header_64* header=nullptr; intptr_t slide=0; };
std::mutex imageMutex;
Image target;
// Before the target UnityFramework is loaded (e.g. tweak init runs ahead of
// the game) every call used to redo a full dyld image walk - called dozens
// of times per frame from Esp.h/AimbotRun, that's dozens of full walks per
// frame for nothing. Cache the failure for a short window instead; a real
// module load is still picked up within one window, just not re-scanned on
// every single call.
bool lastSearchFailed = false;
std::chrono::steady_clock::time_point lastSearchAt{};
constexpr std::chrono::milliseconds kRetryBackoff{250};
bool findTarget(Image& result) {
    // Pass 1: exact UUID match (safe).
    for (uint32_t i=0;i<_dyld_image_count();++i) {
        const auto* h=reinterpret_cast<const mach_header_64*>(_dyld_get_image_header(i));
        if (!h || h->magic!=MH_MAGIC_64 || h->cputype!=CPU_TYPE_ARM64 || h->sizeofcmds>1048576) continue;
        const uint8_t* cmd=reinterpret_cast<const uint8_t*>(h+1);
        const uint8_t* end=cmd+h->sizeofcmds;
        for (uint32_t j=0;j<h->ncmds;++j) {
            if (size_t(end-cmd)<sizeof(load_command)) break;
            const auto* lc=reinterpret_cast<const load_command*>(cmd);
            if (lc->cmdsize<sizeof(load_command) || lc->cmdsize>size_t(end-cmd)) break;
            if (lc->cmd==LC_UUID && lc->cmdsize>=sizeof(uuid_command) &&
                !std::memcmp(reinterpret_cast<const uuid_command*>(cmd)->uuid, MetaFree::kTargetUUID, 16)) {
                result={h,_dyld_get_image_vmaddr_slide(i)}; return true;
            }
            cmd+=lc->cmdsize;
        }
    }
    // Pass 2: fallback by image name (UnityFramework). Helps when build UUID differs
    // but offsets may still be compatible; less safe than UUID match.
    for (uint32_t i=0;i<_dyld_image_count();++i) {
        const char* name = _dyld_get_image_name(i);
        if (!name) continue;
        const char* base = strrchr(name, '/');
        base = base ? base + 1 : name;
        if (strstr(base, "UnityFramework") == nullptr) continue;
        const auto* h=reinterpret_cast<const mach_header_64*>(_dyld_get_image_header(i));
        if (!h || h->magic!=MH_MAGIC_64 || h->cputype!=CPU_TYPE_ARM64 || h->sizeofcmds>1048576) continue;
        result={h,_dyld_get_image_vmaddr_slide(i)}; return true;
    }
    return false;
}
}
uint64_t getRealOffset(uint64_t rva) {
    if (!rva) return 0;
    Image image;
    { std::lock_guard<std::mutex> lock(imageMutex);
      if (!target.header) {
          const auto now = std::chrono::steady_clock::now();
          if (lastSearchFailed && now - lastSearchAt < kRetryBackoff) return 0;
          lastSearchAt = now;
          if (!findTarget(target)) { lastSearchFailed = true; return 0; }
          lastSearchFailed = false;
      }
      image=target; }
    const uint64_t va=MetaFree::kPreferredImageBase+rva;
    if (va<rva) return 0;
    const uint8_t* cmd=reinterpret_cast<const uint8_t*>(image.header+1);
    const uint8_t* end=cmd+image.header->sizeofcmds;
    for (uint32_t j=0;j<image.header->ncmds;++j) {
        if (size_t(end-cmd)<sizeof(load_command)) break;
        const auto* lc=reinterpret_cast<const load_command*>(cmd);
        if (lc->cmdsize<sizeof(load_command) || lc->cmdsize>size_t(end-cmd)) break;
        if (lc->cmd==LC_SEGMENT_64 && lc->cmdsize>=sizeof(segment_command_64)) {
            const auto* seg=reinterpret_cast<const segment_command_64*>(cmd);
            if ((seg->initprot&VM_PROT_EXECUTE) && va>=seg->vmaddr && va-seg->vmaddr<seg->vmsize)
                return uint64_t(image.slide)+va;
        }
        cmd+=lc->cmdsize;
    }
    return 0;
}
