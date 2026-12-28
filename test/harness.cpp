// Carga el x86_64.so real del módulo y lo llama como lo haría Zygisk.
#include <dlfcn.h>
#include <fcntl.h>
#include <cstdio>
#include <cstdarg>
#include <cstdint>
#include <sys/types.h>
#include "../native/zygisk.hpp"
static int dirfd_, unloaded; static zygisk::internal::module_abi *mod;
// Área de propiedades falsa con el formato de bionic, en memoria compartida como en Android.
#include <sys/mman.h>
#include <unistd.h>
#include <cstring>
static char *area, *truth; static const int kN = 5;
static const char *names[kN] = {"ro.product.brand","ro.product.manufacturer","ro.product.model","ro.product.device","ro.product.name"};
static const char *vals[kN] = {"POCO","Xiaomi","2412DPC0AG","rodin","rodin_global"};
static int off(int i) { return i == 2 ? 4096 - 40 : 200 + i * 160; }  // el modelo cae entre dos páginas
static void setup() {
  int fd = memfd_create("props", 0); ftruncate(fd, 8192);
  truth = (char*)mmap(0, 8192, PROT_READ|PROT_WRITE, MAP_SHARED, fd, 0);
  for (int i=0;i<kN;i++){ char *p=truth+off(i); *(uint32_t*)p = strlen(vals[i])<<24; strcpy(p+4,vals[i]); strcpy(p+96,names[i]); }
  if (area) munmap(area, 8192);
  area = (char*)mmap(0, 8192, PROT_READ, MAP_SHARED, fd, 0);
}
extern "C" const void *__system_property_find(const char *n) { for (int i=0;i<kN;i++) if(!strcmp(n,names[i])) return area+off(i); return 0; }
extern "C" JNIEXPORT jstring JNICALL Java_Main_props(JNIEnv *env, jclass, jboolean real) {
  char out[512] = ""; for (int i=0;i<kN;i++){ char *p=(real?truth:area)+off(i); if (*(uint32_t*)p>>24 != strlen(p+4)) strcat(out,"LEN!"); strcat(out,p+4); if(i<kN-1) strcat(out,"|"); }
  return env->NewStringUTF(out);
}
extern "C" int __android_log_print(int, const char *t, const char *f, ...) { va_list a; va_start(a,f); printf("[%s] ",t); vprintf(f,a); puts(""); va_end(a); fflush(stdout); return 0; }
extern "C" JNIEXPORT jint JNICALL Java_Main_run(JNIEnv *env, jclass, jstring so, jstring dir, jstring proc, jint uid, jboolean child) {
  const char *s = env->GetStringUTFChars(so,0), *d = env->GetStringUTFChars(dir,0);
  void *h = dlopen(s, RTLD_NOW); if(!h){ puts(dlerror()); return -1; }
  auto entry = (void(*)(zygisk::internal::api_table*, JNIEnv*)) dlsym(h,"zygisk_module_entry");
  dirfd_ = open(d, O_RDONLY|O_DIRECTORY); unloaded = 0;
  setup();
  static zygisk::internal::api_table t{};
  t.registerModule = [](zygisk::internal::api_table*, zygisk::internal::module_abi *m){ mod = m; return true; };
  t.getModuleDir = [](void*){ return dirfd_; };
  t.setOption = [](void*, zygisk::Option o){ unloaded = o == zygisk::DLCLOSE_MODULE_LIBRARY; };
  entry(&t, env);
  jint i=0; jboolean cz=child; jintArray g=0; jobjectArray r=0; jstring n=0;
  struct Raw { void *p[18]; } raw{{&uid,&i,&g,&i,&r,&i,&n,&proc,&n,&n,nullptr,&cz}};
  mod->preAppSpecialize(mod->impl, (zygisk::AppSpecializeArgs*)&raw);
  bool skip = child || uid % 100000 >= 90000;
  if (!skip && proc && fcntl(dirfd_, F_GETFD) != -1) return -3;  // descriptor sin cerrar
  if (env->ExceptionCheck()) return -2;
  return unloaded;
}
