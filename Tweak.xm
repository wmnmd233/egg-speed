#import <substrate.h>
#import <Foundation/Foundation.h>

static float g_speed = 10.0f;

// UnityEngine::Time::get_deltaTime()  -> _ZN7UnityEng4Time13get_deltaTimeEv
static float (*orig_deltaTime)(void);
static float hook_deltaTime(void) {
    float r = orig_deltaTime ? orig_deltaTime() : 0.016f;
    return r * g_speed;
}

// UnityEngine::Time::get_timeScale()  -> _ZN7UnityEng4Time13get_timeScaleEv
static float (*orig_timeScale)(void);
static float hook_timeScale(void) {
    float r = orig_timeScale ? orig_timeScale() : 1.0f;
    return r > 0.0f ? r * g_speed : g_speed;
}

static void *find_sym(const char *name) {
    void *p = dlsym(RTLD_DEFAULT, name);
    if (!p) p = dlsym(RTLD_NEXT, name);
    return p;
}

%ctor {
    void *d = find_sym("_ZN7UnityEng4Time13get_deltaTimeEv");
    void *s = find_sym("_ZN7UnityEng4Time13get_timeScaleEv");
    if (d) MSHookFunction(d, (void *)hook_deltaTime, (void **)&orig_deltaTime);
    if (s) MSHookFunction(s, (void *)hook_timeScale, (void **)&orig_timeScale);
}
