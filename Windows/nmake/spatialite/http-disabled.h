/* libxml2 without HTTP has no HTTP state to clean up.
 * Keep local XML support. Do not alter or rebuild the shared libxml2 dependency.
 */
#include <libxml/xmlversion.h>
#ifndef LIBXML_HTTP_ENABLED
#define xmlNanoHTTPCleanup() ((void)0)
#endif
