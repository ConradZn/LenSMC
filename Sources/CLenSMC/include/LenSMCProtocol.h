#ifndef LENSMC_PROTOCOL_H
#define LENSMC_PROTOCOL_H

#include <mach/message.h>
#include <stdint.h>
#include <stddef.h>

#ifdef __cplusplus
extern "C" {
#endif

// ReYogaSMC / YogaSMC UserClient public ABI selectors
enum {
    kLenSMCUCOpen = 0,
    kLenSMCUCClose = 1,
    kLenSMCUCReadEC = 2,
    kLenSMCUCNotificationType = 0
};

typedef struct LenSMCNotificationMessage {
    mach_msg_header_t header;
    uint32_t event;
    uint32_t data;
    uint64_t ref;
} LenSMCNotificationMessage;

#ifdef __cplusplus
}
#endif

#if defined(__LP64__)
_Static_assert(offsetof(LenSMCNotificationMessage, event) == sizeof(mach_msg_header_t), "event offset mismatch");
_Static_assert(offsetof(LenSMCNotificationMessage, data) == sizeof(mach_msg_header_t) + 4, "data offset mismatch");
_Static_assert(offsetof(LenSMCNotificationMessage, ref) == sizeof(mach_msg_header_t) + 8, "ref offset mismatch");
_Static_assert(sizeof(LenSMCNotificationMessage) == sizeof(mach_msg_header_t) + 16, "struct size mismatch");
#endif

#endif // LENSMC_PROTOCOL_H
