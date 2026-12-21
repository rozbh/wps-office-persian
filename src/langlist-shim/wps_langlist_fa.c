/*
 * Adds fa_IR to the "Switch Language" dialog of WPS Office 12 for Linux.
 *
 * libklangmanager.so drops every lang_list.json entry whose locale is not in
 * the product setting LangList/value (a ';'-separated allowlist). This library
 * is loaded with LD_PRELOAD, forwards krt::kcmc::value() to WPS, and appends
 * ";fa_IR" to that single setting. Every other setting is returned untouched.
 *
 * Build: gcc -shared -fPIC -O2 -Wall -o wps_langlist_fa.so wps_langlist_fa.c -ldl
 */
#define _GNU_SOURCE
#include <dlfcn.h>
#include <stdbool.h>
#include <stddef.h>
#include <string.h>

/* QString is a single pointer to its data; being non-trivial, it is returned
 * through a hidden first argument (Itanium C++ ABI). */
typedef struct { void *d; } qstring;
struct qarray { int ref; int size; unsigned alloc; ptrdiff_t offset; };

typedef void *(*value_fn)(qstring *, const char *, const char *, bool *);
typedef qstring *(*append_fn)(qstring *, const qstring *);
typedef void *(*from_ascii_fn)(const char *, int);

static bool contains_fa(const qstring *s)
{
    static const char want[] = "fa_IR";
    const struct qarray *a = s->d;
    const unsigned short *u = (const void *)((const char *)a + a->offset);
    for (int i = 0; i + 5 <= a->size; i++) {
        int j = 0;
        while (j < 5 && u[i + j] == (unsigned char)want[j]) j++;
        if (j == 5) return true;
    }
    return false;
}

/* krt::kcmc::value(char const*, char const*, bool*) */
__attribute__((visibility("default")))
void *_ZN3krt4kcmc5valueEPKcS2_Pb(qstring *ret, const char *group,
                                  const char *key, bool *ok)
{
    static value_fn real;
    if (!real)
        real = (value_fn)dlsym(RTLD_NEXT, "_ZN3krt4kcmc5valueEPKcS2_Pb");
    real(ret, group, key, ok);

    if (!group || !key || strcmp(group, "LangList") || strcmp(key, "value"))
        return ret;
    /* An empty list means "no filter", so it must stay empty. */
    if (!ret->d || ((struct qarray *)ret->d)->size == 0 || contains_fa(ret))
        return ret;

    append_fn append = (append_fn)dlsym(RTLD_DEFAULT, "_ZN6kso_qt7QString6appendERKS0_");
    from_ascii_fn from_ascii =
        (from_ascii_fn)dlsym(RTLD_DEFAULT, "_ZN6kso_qt7QString16fromAscii_helperEPKci");
    if (append && from_ascii) {
        /* Kept for the life of the process, so it never needs freeing. */
        static qstring extra;
        if (!extra.d) extra.d = from_ascii(";fa_IR", 6);
        append(ret, &extra);
    }
    return ret;
}
