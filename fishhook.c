/* Minimal fishhook-compatible placeholder.
 * Replace with the upstream Facebook fishhook implementation before production use.
 * This stub intentionally fails rather than pretending hooks were installed.
 */
#include "fishhook.h"
int rebind_symbols(struct rebinding rebindings[], size_t rebindings_nel) {
    (void)rebindings; (void)rebindings_nel;
    return -1;
}
