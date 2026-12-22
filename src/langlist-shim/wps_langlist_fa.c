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
#include <link.h>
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

static int find_krt(struct dl_phdr_info *info, size_t size, void *out)
{
    (void)size;
    const char *base = info->dlpi_name ? strrchr(info->dlpi_name, '/') : NULL;
    if (!base || strcmp(base, "/libkrt.so"))
        return 0;
    *(const char **)out = info->dlpi_name;
    return 1;
}

/* WPS helper processes (kcef, wpscloudsvr) dlopen() libkrt.so into a private
 * scope, where RTLD_NEXT and RTLD_DEFAULT cannot see it. Look symbols up through
 * a handle to the copy already loaded; that also searches its Qt dependency. */
static void *krt_sym(const char *name)
{
    const char *path = NULL;
    dl_iterate_phdr(find_krt, &path);
    void *h = path ? dlopen(path, RTLD_LAZY | RTLD_NOLOAD) : NULL;
    return h ? dlsym(h, name) : NULL;
}

/* krt::kcmc::value(char const*, char const*, bool*) */
__attribute__((visibility("default")))
void *_ZN3krt4kcmc5valueEPKcS2_Pb(qstring *ret, const char *group,
                                  const char *key, bool *ok)
{
    static value_fn real;
    if (!real)
        real = (value_fn)krt_sym("_ZN3krt4kcmc5valueEPKcS2_Pb");
    if (!real) {
        /* Never crash WPS: answer "not set" with a static empty QString. */
        static struct { struct qarray a; unsigned short nul; } empty =
            { { -1, 0, 0, sizeof(struct qarray) }, 0 };
        ret->d = &empty;
        if (ok) *ok = false;
        return ret;
    }
    real(ret, group, key, ok);

    if (!group || !key || strcmp(group, "LangList") || strcmp(key, "value"))
        return ret;
    /* An empty list means "no filter", so it must stay empty. */
    if (!ret->d || ((struct qarray *)ret->d)->size == 0 || contains_fa(ret))
        return ret;

    append_fn append = (append_fn)krt_sym("_ZN6kso_qt7QString6appendERKS0_");
    from_ascii_fn from_ascii =
        (from_ascii_fn)krt_sym("_ZN6kso_qt7QString16fromAscii_helperEPKci");
    if (append && from_ascii) {
        /* Kept for the life of the process, so it never needs freeing. */
        static qstring extra;
        if (!extra.d) extra.d = from_ascii(";fa_IR", 6);
        append(ret, &extra);
    }
    return ret;
}
