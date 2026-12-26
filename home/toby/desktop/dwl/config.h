/* dwl config, compiled in by the package override in modules/nixos/dwl.nix.
 * Based on v0.9's config.def.h plus the options of the patches in ./patches. */
#define COLOR(hex)    { ((hex >> 24) & 0xFF) / 255.0f, \
                        ((hex >> 16) & 0xFF) / 255.0f, \
                        ((hex >> 8) & 0xFF) / 255.0f, \
                        (hex & 0xFF) / 255.0f }
/* appearance */
static const int sloppyfocus               = 0;  /* focus follows mouse */
static const int bypass_surface_visibility = 0;  /* 1 means idle inhibitors will disable idle tracking even if it's surface isn't visible  */
static const unsigned int borderpx         = 2;  /* border pixel of windows */
static const unsigned int snap             = 32; /* snap pixel */
static const int hide_cursor_when_typing   = 1;
/* turned off while the lid is closed, unless it is the only output */
static const char *lid_output              = "eDP-1";
/* Bamboo [0] dark, [1] light (colors/sway-*): picked by ~/.local/state/theme/mode, re-read on SIGUSR1 */
static const float rootcolor[][4]          = {COLOR(0x1c1e1bff), COLOR(0xc7c7afff)};
static const float bordercolor[][4]        = {COLOR(0x2f312cff), COLOR(0xeaead0ff)};
static const float focuscolor[][4]         = {COLOR(0xdbb651ff), COLOR(0xa77b00ff)};
static const float urgentcolor[][4]        = {COLOR(0xe75a7cff), COLOR(0xc72a3cff)};
/* This conforms to the xdg-protocol. Set the alpha to zero to restore the old behavior */
static const float fullscreen_bg[]         = {0.0f, 0.0f, 0.0f, 1.0f}; /* You can also use glsl colors */

/* tagging - TAGCOUNT must be no greater than 31 */
#define TAGCOUNT (10)

/* logging */
static int log_level = WLR_ERROR;

/* customfloat: x/y -1 centre on the monitor; width/height <= 1 are a fraction of it, -1 the client's own */
static const int respect_monitor_reserved_area = 0;

static const Rule rules[] = {
	/* app_id     title  tags  isfloating  monitor  x   y   width  height */
	{ "python3",  NULL,  0,    1,          -1,      -1, -1, -1,    -1 },
	{ "imv",      NULL,  0,    1,          -1,      -1, -1, -1,    -1 },
	{ "mpv",      NULL,  0,    1,          -1,      -1, -1, -1,    -1 },
	{ "settings", NULL,  0,    1,          -1,      -1, -1, 0.5f,  0.5f },
};

/* layout(s) */
static const Layout layouts[] = {
	/* symbol     arrange function */
	{ "[]=",      tile },
	{ "[M]",      monocle },
};

/* monitors: modes and positions come from kanshi */
/* (x=-1, y=-1) is reserved as an "autoconfigure" monitor position indicator
 * WARNING: negative values other than (-1, -1) cause problems with Xwayland clients due to
 * https://gitlab.freedesktop.org/xorg/xserver/-/issues/899 */
static const MonitorRule monrules[] = {
   /* name        mfact  nmaster scale layout       rotate/reflect                x    y */
	{ NULL,       0.55f, 1,      1,    &layouts[0], WL_OUTPUT_TRANSFORM_NORMAL,   -1,  -1 },
	/* default monitor rule: can be changed but cannot be eliminated; at least one monitor rule must exist */
};

/* keyboard */
static const struct xkb_rule_names xkb_rules = {
	.layout = "us",
	.options = "altwin:prtsc_rwin,altwin:menu_win,compose:ins",
};

static const int repeat_rate = 60;
static const int repeat_delay = 250;

/* Trackpad */
static const int tap_to_click = 1;
static const int tap_and_drag = 1;
static const int drag_lock = 1;
static const int natural_scrolling = 0;
static const int disable_while_typing = 1;
static const int left_handed = 0;
static const int middle_button_emulation = 0;
/* You can choose between:
LIBINPUT_CONFIG_SCROLL_NO_SCROLL
LIBINPUT_CONFIG_SCROLL_2FG
LIBINPUT_CONFIG_SCROLL_EDGE
LIBINPUT_CONFIG_SCROLL_ON_BUTTON_DOWN
*/
static const enum libinput_config_scroll_method scroll_method = LIBINPUT_CONFIG_SCROLL_2FG;

/* You can choose between:
LIBINPUT_CONFIG_CLICK_METHOD_NONE
LIBINPUT_CONFIG_CLICK_METHOD_BUTTON_AREAS
LIBINPUT_CONFIG_CLICK_METHOD_CLICKFINGER
*/
static const enum libinput_config_click_method click_method = LIBINPUT_CONFIG_CLICK_METHOD_BUTTON_AREAS;

/* You can choose between:
LIBINPUT_CONFIG_SEND_EVENTS_ENABLED
LIBINPUT_CONFIG_SEND_EVENTS_DISABLED
LIBINPUT_CONFIG_SEND_EVENTS_DISABLED_ON_EXTERNAL_MOUSE
*/
static const uint32_t send_events_mode = LIBINPUT_CONFIG_SEND_EVENTS_ENABLED;

/* You can choose between:
LIBINPUT_CONFIG_ACCEL_PROFILE_FLAT
LIBINPUT_CONFIG_ACCEL_PROFILE_ADAPTIVE
*/
static const enum libinput_config_accel_profile accel_profile = LIBINPUT_CONFIG_ACCEL_PROFILE_ADAPTIVE;
static const double accel_speed = 0.0;

/* You can choose between:
LIBINPUT_CONFIG_TAP_MAP_LRM -- 1/2/3 finger tap maps to left/right/middle
LIBINPUT_CONFIG_TAP_MAP_LMR -- 1/2/3 finger tap maps to left/middle/right
*/
static const enum libinput_config_tap_button_map button_map = LIBINPUT_CONFIG_TAP_MAP_LRM;

#define MODKEY WLR_MODIFIER_LOGO
#define CTRLALT (WLR_MODIFIER_CTRL|WLR_MODIFIER_ALT)

/* Keys are base (unshifted) keysyms: dwl matches them with Shift held too */
#define TAGKEYS(KEY,TAG) \
	{ MODKEY,                    KEY,            view,            {.ui = 1 << TAG} }, \
	{ MODKEY|WLR_MODIFIER_CTRL,  KEY,            toggleview,      {.ui = 1 << TAG} }, \
	{ MODKEY|WLR_MODIFIER_SHIFT, KEY,            tag,             {.ui = 1 << TAG} }, \
	{ MODKEY|WLR_MODIFIER_CTRL|WLR_MODIFIER_SHIFT,KEY,toggletag,  {.ui = 1 << TAG} }

/* helper for spawning shell commands in the pre dwm-5.0 fashion */
#define SHCMD(cmd) { .v = (const char*[]){ "/bin/sh", "-c", cmd, NULL } }
#define CMD(...)   { .v = (const char*[]){ __VA_ARGS__, NULL } }

/* commands */
static const char *termcmd[] = { "footclient", NULL };
/* spawnorfocus: the entry after NULL is the app_id/title to look for */
static const char *settingscmd[] = { "settings", NULL, "settings" };

static const Key keys[] = {
	/* modifier                  key                  function          argument */
	/* apps and menus */
	{ MODKEY,                    XKB_KEY_Return,      spawn,            {.v = termcmd} },
	{ MODKEY|WLR_MODIFIER_SHIFT, XKB_KEY_Return,      spawn,            CMD("footclient", "tmux", "new-session", "-As", "main") },
	{ MODKEY,                    XKB_KEY_w,           spawn,            CMD("qutebrowser") },
	{ MODKEY,                    XKB_KEY_e,           spawn,            CMD("footclient", "yazi") },
	{ MODKEY,                    XKB_KEY_a,           spawn,            CMD("fuzzel") },
	{ MODKEY|WLR_MODIFIER_SHIFT, XKB_KEY_a,           spawn,            CMD("fuzzel", "--list-executables-in-path") },
	{ MODKEY,                    XKB_KEY_Escape,      spawn,            CMD("menusys") },
	{ MODKEY,                    XKB_KEY_m,           spawnorfocus,     {.v = settingscmd} },
	{ MODKEY,                    XKB_KEY_v,           spawn,            CMD("menuclip") },
	{ MODKEY,                    XKB_KEY_s,           spawn,            CMD("menushot") },
	{ MODKEY,                    XKB_KEY_grave,       spawn,            CMD("notif", "show") },
	{ MODKEY|WLR_MODIFIER_SHIFT, XKB_KEY_grave,       spawn,            CMD("notif", "clear") },
	{ MODKEY,                    XKB_KEY_space,       spawn,            CMD("notif", "info") },
	{ MODKEY,                    XKB_KEY_t,           spawn,            CMD("theme", "toggle") },

	/* media */
	{ MODKEY|CTRLALT,            XKB_KEY_Left,        spawn,            CMD("playerctl", "previous") },
	{ MODKEY|CTRLALT,            XKB_KEY_Right,       spawn,            CMD("playerctl", "next") },
	{ MODKEY|CTRLALT,            XKB_KEY_Up,          spawn,            CMD("playerctl", "play-pause") },
	{ MODKEY|CTRLALT,            XKB_KEY_Down,        spawn,            CMD("playerctl", "stop") },
	{ MODKEY|CTRLALT,            XKB_KEY_h,           spawn,            CMD("playerctl", "previous") },
	{ MODKEY|CTRLALT,            XKB_KEY_l,           spawn,            CMD("playerctl", "next") },
	{ MODKEY|CTRLALT,            XKB_KEY_k,           spawn,            CMD("playerctl", "play-pause") },
	{ MODKEY|CTRLALT,            XKB_KEY_j,           spawn,            CMD("playerctl", "stop") },

	/* audio and brightness; Shift: keyboard backlight */
	{ 0,                         XKB_KEY_XF86AudioRaiseVolume,  spawn,  CMD("tctl", "audio", "up") },
	{ 0,                         XKB_KEY_XF86AudioLowerVolume,  spawn,  CMD("tctl", "audio", "down") },
	{ 0,                         XKB_KEY_XF86AudioMute,         spawn,  CMD("tctl", "audio", "mute") },
	{ 0,                         XKB_KEY_XF86AudioMicMute,      spawn,  CMD("tctl", "audio", "micmute") },
	{ 0,                         XKB_KEY_XF86MonBrightnessUp,   spawn,  CMD("tctl", "brightness", "up") },
	{ 0,                         XKB_KEY_XF86MonBrightnessDown, spawn,  CMD("tctl", "brightness", "down") },
	{ WLR_MODIFIER_SHIFT,        XKB_KEY_XF86MonBrightnessUp,   spawn,  CMD("tctl", "brightness", "keyup") },
	{ WLR_MODIFIER_SHIFT,        XKB_KEY_XF86MonBrightnessDown, spawn,  CMD("tctl", "brightness", "keydown") },

	/* windows */
	{ MODKEY,                    XKB_KEY_q,           killclient,       {0} },
	{ MODKEY,                    XKB_KEY_j,           focusstack,       {.i = +1} },
	{ MODKEY,                    XKB_KEY_k,           focusstack,       {.i = -1} },
	{ MODKEY|WLR_MODIFIER_SHIFT, XKB_KEY_j,           movestack,        {.i = +1} },
	{ MODKEY|WLR_MODIFIER_SHIFT, XKB_KEY_k,           movestack,        {.i = -1} },
	{ MODKEY,                    XKB_KEY_i,           zoom,             {0} },
	{ MODKEY,                    XKB_KEY_h,           setmfact,         {.f = -0.05f} },
	{ MODKEY,                    XKB_KEY_l,           setmfact,         {.f = +0.05f} },
	{ MODKEY|WLR_MODIFIER_SHIFT, XKB_KEY_h,           incnmaster,       {.i = -1} },
	{ MODKEY|WLR_MODIFIER_SHIFT, XKB_KEY_l,           incnmaster,       {.i = +1} },
	{ MODKEY,                    XKB_KEY_f,           togglefloating,   {0} },
	{ MODKEY,                    XKB_KEY_z,           togglefullscreen, {0} },

	/* layouts */
	{ MODKEY,                    XKB_KEY_c,           setlayout,        {.v = &layouts[0]} },
	{ MODKEY,                    XKB_KEY_x,           setlayout,        {.v = &layouts[1]} },

	/* outputs */
	{ MODKEY,                    XKB_KEY_bracketleft,  focusmon,        {.i = WLR_DIRECTION_LEFT} },
	{ MODKEY,                    XKB_KEY_bracketright, focusmon,        {.i = WLR_DIRECTION_RIGHT} },
	{ MODKEY|WLR_MODIFIER_SHIFT, XKB_KEY_bracketleft,  tagmon,          {.i = WLR_DIRECTION_LEFT} },
	{ MODKEY|WLR_MODIFIER_SHIFT, XKB_KEY_bracketright, tagmon,          {.i = WLR_DIRECTION_RIGHT} },

	/* tags; Tab: all of them */
	{ MODKEY,                    XKB_KEY_Tab,         view,             {.ui = ~0} },
	{ MODKEY|WLR_MODIFIER_SHIFT, XKB_KEY_Tab,         tag,              {.ui = ~0} },
	TAGKEYS(                     XKB_KEY_1,           0),
	TAGKEYS(                     XKB_KEY_2,           1),
	TAGKEYS(                     XKB_KEY_3,           2),
	TAGKEYS(                     XKB_KEY_4,           3),
	TAGKEYS(                     XKB_KEY_5,           4),
	TAGKEYS(                     XKB_KEY_6,           5),
	TAGKEYS(                     XKB_KEY_7,           6),
	TAGKEYS(                     XKB_KEY_8,           7),
	TAGKEYS(                     XKB_KEY_9,           8),
	TAGKEYS(                     XKB_KEY_0,           9),

	/* Ctrl-Alt-Backspace and Ctrl-Alt-Fx used to be handled by X server */
	{ CTRLALT,                   XKB_KEY_BackSpace,   quit,             {0} },
	/* Ctrl-Alt-Fx is used to switch to another VT, if you don't know what a VT is
	 * do not remove them.
	 */
#define CHVT(n) { CTRLALT,XKB_KEY_F##n, chvt, {.ui = (n)} }
	CHVT(1), CHVT(2), CHVT(3), CHVT(4), CHVT(5), CHVT(6),
	CHVT(7), CHVT(8), CHVT(9), CHVT(10), CHVT(11), CHVT(12),
};

static const Button buttons[] = {
	{ MODKEY, BTN_LEFT,   moveresize,     {.ui = CurMove} },
	{ MODKEY, BTN_MIDDLE, togglefloating, {0} },
	{ MODKEY, BTN_RIGHT,  moveresize,     {.ui = CurResize} },
};

/* no scroll-wheel bindings */
static const Axis axes[] = {
	{ 0, AxisUp, NULL, {0} },
};
