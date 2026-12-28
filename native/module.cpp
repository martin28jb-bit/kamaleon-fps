// Kamaleón FPS, Martin28_tech. En los juegos de active.conf cambia android.os.Build y la copia
// privada de ro.product.* que ve ese proceso; luego se descarga. El resto del teléfono no cambia.
#include "zygisk.hpp"

extern "C" {
int openat(int, const char *, int, ...);
long read(int, void *, unsigned long);
int close(int);
int __android_log_print(int, const char *, const char *, ...);
const void *__system_property_find(const char *);
unsigned long getauxval(unsigned long);
void *mmap(void *, unsigned long, int, int, int, long);
int munmap(void *, unsigned long);
int mprotect(void *, unsigned long, int);
void *mremap(void *, unsigned long, unsigned long, int, ...);
}

static char buf[131072];
// Mismo orden que las columnas de active.conf, después del paquete.
static const char *const kFields[] = {"MANUFACTURER", "MODEL"};
static const char *const kProps[] = {"ro.product.manufacturer", "ro.product.model"};
constexpr int kCount = 2;

// Las propiedades viven en memoria compartida de solo lectura. Se reemplaza la página por una
// copia privada ya modificada, así lo ve el código nativo del juego y nadie más.
static bool set_prop(const char *name, const char *value) {
    constexpr unsigned long kValueMax = 92;  // PROP_VALUE_MAX
    auto info = reinterpret_cast<const char *>(__system_property_find(name));
    if (!info) return false;
    // prop_info de bionic: serial (4 bytes), valor (92), nombre. Si no coincide, no se toca.
    const char *stored = info + 4 + kValueMax;
    for (int i = 0;; i++) {
        if (stored[i] != name[i]) return false;
        if (!name[i]) break;
    }
    unsigned long len = 0;
    while (value[len]) len++;
    uint32_t serial = *reinterpret_cast<const uint32_t *>(info);
    if (len >= kValueMax || (serial & (1u << 16)) /* valor largo */) return false;

    unsigned long page = getauxval(6 /* AT_PAGESZ */);
    if (!page) return false;
    auto addr = reinterpret_cast<unsigned long>(info);
    unsigned long start = addr & ~(page - 1), size = ((addr + 4 + kValueMax + page - 1) & ~(page - 1)) - start;
    auto copy = static_cast<char *>(mmap(nullptr, size, 3 /* RW */, 0x22 /* PRIVATE|ANONYMOUS */, -1, 0));
    if (copy == reinterpret_cast<char *>(-1)) return false;
    auto from = reinterpret_cast<const char *>(start);
    for (unsigned long i = 0; i < size; i++) copy[i] = from[i];
    char *target = copy + (addr - start);
    for (unsigned long i = 0; i < kValueMax; i++) target[4 + i] = i < len ? value[i] : 0;
    *reinterpret_cast<uint32_t *>(target) = static_cast<uint32_t>(len << 24) | (serial & 0xffffff);  // el byte alto es la longitud
    mprotect(copy, size, 1 /* R */);
    if (mremap(copy, size, size, 3 /* MAYMOVE|FIXED */, reinterpret_cast<void *>(start)) == reinterpret_cast<void *>(-1)) {
        munmap(copy, size);
        return false;
    }
    return true;
}

class Unlocker : public zygisk::ModuleBase {
public:
    void onLoad(zygisk::Api *a, JNIEnv *e) override { api = a; env = e; }

    void preAppSpecialize(zygisk::AppSpecializeArgs *args) override {
        // Solo apps normales: los procesos aislados y el zygote propio de navegadores y WebView no se tocan.
        int app = args->uid % 100000;
        bool child_zygote = args->is_child_zygote && *args->is_child_zygote;
        if (args->nice_name && app >= 10000 && app < 20000 && !child_zygote) {
            const char *process = env->GetStringUTFChars(args->nice_name, nullptr);
            if (process) {
                char *values[kCount];
                if (load() && find(process, values)) apply(process, values);
                env->ReleaseStringUTFChars(args->nice_name, process);
            }
        }
        api->setOption(zygisk::DLCLOSE_MODULE_LIBRARY);
    }

    void preServerSpecialize(zygisk::ServerSpecializeArgs *) override {
        api->setOption(zygisk::DLCLOSE_MODULE_LIBRARY);
    }

private:
    zygisk::Api *api;
    JNIEnv *env;

    bool load() {
        int dir = api->getModuleDir();
        if (dir < 0) return false;
        int fd = openat(dir, "active.conf", 02000000 /* O_RDONLY|O_CLOEXEC */);
        close(dir);  // un descriptor abierto de más puede tumbar procesos que luego hacen fork
        if (fd < 0) return false;
        unsigned long used = 0;
        long n;
        while (used < sizeof(buf) - 1 && (n = read(fd, buf + used, sizeof(buf) - 1 - used)) > 0) used += n;
        close(fd);
        buf[used] = 0;
        return used > 0;
    }

    // Una línea por juego: paquete|MANUFACTURER|MODEL
    static bool find(const char *process, char **values) {
        char *p = buf;
        while (*p) {
            const char *q = process;
            while (*p && *p == *q && *p != '|') p++, q++;
            // Los subprocesos llegan como "paquete:nombre".
            if (*p == '|' && (*q == 0 || *q == ':')) {
                for (int i = 0; i < kCount; i++) {
                    if (*p != '|') return false;
                    *p++ = 0;
                    values[i] = p;
                    while (*p && *p != '|' && *p != '\n') p++;
                    if (p == values[i]) return false;
                }
                *p = 0;
                return true;
            }
            while (*p && *p != '\n') p++;
            if (*p) p++;
        }
        return false;
    }

    void apply(const char *process, char **values) {
        jclass build = env->FindClass("android/os/Build");
        if (!build) { env->ExceptionClear(); return; }
        int native = 0;
        for (int i = 0; i < kCount; i++) {
            native += set_prop(kProps[i], values[i]);
            jfieldID id = env->GetStaticFieldID(build, kFields[i], "Ljava/lang/String;");
            jstring value = id ? env->NewStringUTF(values[i]) : nullptr;
            if (value) {
                env->SetStaticObjectField(build, id, value);
                env->DeleteLocalRef(value);
            }
            if (env->ExceptionCheck()) env->ExceptionClear();
        }
        env->DeleteLocalRef(build);
        __android_log_print(4, "KAMALEON", "%s -> %s (%d)", process, values[1], native);
    }
};

REGISTER_ZYGISK_MODULE(Unlocker)
