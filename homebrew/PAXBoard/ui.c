#include "ui.h"
#include "app.h"
#include "applist.h"
#include <stdio.h>
#include <osal.h>
#include <stdlib.h>
#include <string.h>
#include <errno.h>
#include <unistd.h>
#include <fcntl.h>
#include <linux/fb.h>
#include <sys/ioctl.h>
#include <sys/mman.h>
#include <math.h>
#include "apploader.h"
#include <prop.h>

int grid_w = 0;
int grid_h = 0;
const int GRID_MARGIN = 3;
int grid_buttons = 0;
const uint16_t GRID_KEYCODE = 0xE000;

static const XuiColor statusbar_bg_color = { .b = 0, .g = 0, .r = 128, .a = 0 };
static const XuiColor white = { .b = 255, .g = 255, .r = 255, .a = 255 };
static const XuiColor black = { .b = 0, .g = 0, .r = 0, .a = 255 };
static const XuiColor icon_press_background = { .b = 0, .g = 0, .r = 255, .a = 30 };

#define BATT_STATUS_TEXT_LEN 16
//canvas has a 2px offset from drawing directly into the statusbar window?
#define STATUSBAR_ZERO_X 9
#define BATT_CANVAS_ZERO_X 11 
static char battery_status_text_old[BATT_STATUS_TEXT_LEN];

typedef struct {
    ui_funcs *funcs;
    AppList *applist;
    XuiWindow *root;
    XuiFont *font;
    XuiWindow *statusbar;
    XuiWindow *statusbar_battery;
    size_t page;
    int autolaunch_ticks; //0 is no autolaunch
    size_t autolaunch_app;
} ui_state;

void clear_framebuffer() {
    int fd;
    void* framebuffer_mmap;
    struct fb_var_screeninfo vinfo;

    //Open framebuffer device
    fd = open("/dev/fb", O_RDWR);
    if (fd == -1) {
        perror("[!] Failed to open framebuffer device");
        return;
    }

    //Get framebuffer dimensions
    if (ioctl(fd, FBIOGET_VSCREENINFO, &vinfo) == -1) {
        printf("[!] Framebuffer ioctl FBIOGET_VSCREENINFO error\n");
        goto err_mmap;
    }

    //Compute the length of framebuffer
    size_t len = vinfo.xres * vinfo.yres * (vinfo.bits_per_pixel / 8);

    //Map it so we can write
    framebuffer_mmap = mmap(0, len, PROT_READ | PROT_WRITE, MAP_SHARED, fd, 0);
    if ((int) framebuffer_mmap == -1) {
        printf("[!] Framebuffer mmap error: %d\n", (int) framebuffer_mmap);
        goto err_mmap;
    }

    memset(framebuffer_mmap, 0, len);

    munmap(framebuffer_mmap, len);

err_mmap:
    close(fd);
}

void destroyui(ui_state *state) {
	for (int bi = 0; bi < state->applist->count; bi++) {
        AppMetadata *app = &state->applist->apps[bi];
        if (app && app->btn) {
            app->btn = NULL;
        }
    }
	if (state->root) {
		XuiDestroyWindow(state->root);
		state->root = 0;
	}
    if (state->statusbar_battery) {
        XuiDestroyWindow(state->statusbar_battery);
        state->statusbar_battery = 0;
    }
    state->statusbar = 0;
    state->root = 0;
    XuiClose();
}

int launch_app_applist(ui_state *state, size_t app_index) {
    if (app_index < state->applist->count) {
        printf("[UI] Launching app: %d %s\n", app_index, state->applist->apps[app_index].name);
        destroyui(state);
        clear_framebuffer();
        LoadApp(state->applist->apps[app_index].path, state->applist->apps[app_index].app);
        return UI_RESULT_RELAUNCH;
    } else {
        return UI_RESULT_NONE;
    }
}

int launch_app(ui_state *state, size_t button_index) {
    int app_index = state->page * grid_buttons + button_index;
    return launch_app_applist(state, app_index);
}

void draw_statusbar(ui_state *state, bool first) {
    char battery_status_text[BATT_STATUS_TEXT_LEN];
    char battery_level[BATT_STATUS_TEXT_LEN];
    char battery_state;
    FILE* file_battery_status;
    char *statusbar_text = "PAXBoard";

    // Battery and ethernet status in future?
    // XuiSetStatusbarIcon(5, "/usr/share/tm/tm_icon_pageup.bmp");
	// XuiSetStatusbarIcon(7, "/usr/share/tm/tm_icon_pagedown.bmp");

    //Compute the battery text
    battery_state = (state->funcs->OsCheckPowerSupply() == POWER_BATTERY) ? ' ' : '+';
    file_battery_status = fopen("/sys/class/power_supply/battery/capacity","r");
    memset(battery_level, 0, BATT_STATUS_TEXT_LEN);
    if (file_battery_status == NULL || fgets(battery_level, 4, file_battery_status) == NULL) {
        strcpy(battery_level, "???");
    } else {
        char* c = battery_level;
        //Remove newline lol
        while (*c != 0) {
            if (*c == '\n') {
                *c = 0;
                break;
            }
            c++;
        }
    }
    if (file_battery_status != NULL) {
        fclose(file_battery_status);
    }
    snprintf(battery_status_text, sizeof(battery_status_text), "%c%s%%", battery_state, battery_level);

    //Avoid updating too many times
    if (!first && strncmp(battery_status_text_old, battery_status_text, BATT_STATUS_TEXT_LEN) == 0) {
        return;
    }
    strncpy(battery_status_text_old, battery_status_text, BATT_STATUS_TEXT_LEN);
    const int BATT_TEXT_FONT_SIZE = 8;
    int batt_text_len = XuiTextWidth(state->font, BATT_TEXT_FONT_SIZE, battery_status_text);
    int batt_text_x = state->statusbar->width - batt_text_len - 5;

    //printf("Battery: '%s'\n", battery_status_text);

    if (first) {
        XuiCanvasSetBackground(state->statusbar, XUI_BG_NORMAL, 0, statusbar_bg_color);
        //the tm_font starts to draw at x=3, so subtract 2px if you want to start at x=5
        XuiCanvasDrawText(state->statusbar, 3, STATUSBAR_ZERO_X + 6, 10, state->font, 0, white, statusbar_text);
    }
    if (state->statusbar_battery) {
        XuiDestroyWindow(state->statusbar_battery);
        state->statusbar_battery = 0;
    }

    state->statusbar_battery = XuiCreateCanvas(state->statusbar, batt_text_x, 0, batt_text_len, 32);
    XuiCanvasSetBackground(state->statusbar_battery, XUI_BG_NORMAL, 0, statusbar_bg_color);
    XuiCanvasDrawText(state->statusbar_battery, 0, BATT_CANVAS_ZERO_X + 6, BATT_TEXT_FONT_SIZE, state->font, 0, white, battery_status_text);
    XuiShowWindow(state->statusbar_battery, 1, 0);
}

bool is_backlight_off() {
	char tmp[5];
    FILE* file_actual_brightness = fopen("/sys/devices/platform/pwm-backlight/backlight/pwm-backlight/actual_brightness","r");
    memset(tmp, 0, 5);
    if (file_actual_brightness != NULL) {
	    if (fgets(tmp, 4, file_actual_brightness) != NULL) {
	        char* c = tmp;
	        //Remove newline lol
	        while (*c != 0) {
	            if (*c == '\n') {
	                *c = 0;
	                break;
	            }
	            c++;
	        }
	    }
        fclose(file_actual_brightness);
    }
    return strncmp(tmp, "0", 2) == 0;
}

void draw_grid(ui_state *state) {
    AppList *applist = state->applist;
    char icon_path[512];
    int cell_w = state->root->width / grid_w;
    int cell_h = (state->root->height - 32) / grid_h;
    int btn_w = cell_w - GRID_MARGIN * 2;
    int btn_h = cell_h - GRID_MARGIN * 2;

	//hide buttons
	for (int bi = 0; bi < applist->count; bi++) {
		AppMetadata *app = &applist->apps[bi];
        if (app && app->btn)
        	XuiShowWindow(app->btn, 0, 0);
	}

    if (applist && applist->count > 0) {
        for (int bi = 0; bi < grid_buttons; bi++) {
            int i = state->page * grid_buttons + bi;
            
            if (i >= applist->count) {
                continue;
            }
            AppMetadata *app = &applist->apps[i];
            if (app && app->name) {
				if (!app->btn) {
					printf("[UI] Adding app %d: %s\n", i, applist->apps[i].name);
					
					snprintf(icon_path, sizeof(icon_path), "%s/icon.png", app->path);
					if (!app->icon) {
					    //printf("Loading icon for app: %s\n", app->name);
					    app->icon = XuiImgLoadFromFile(icon_path);
					
					    if (!app->icon) {
					        printf("[!] Failed to load icon for app: %s\n", app->name);
					        continue;
					    }
					}
					
					int col = bi % grid_w;
					int row = bi / grid_w;
					unsigned int x = col * cell_w + GRID_MARGIN;
					unsigned int y = row * cell_h + GRID_MARGIN;
					
					app->btn = XuiCreateButton(state->root, x, y, btn_w, btn_h);
					if (!app->btn) {
                    	printf("[!] Failed to create button");
                    	continue;
                	}
                	
					XuiButtonStat* btn_stat = malloc(sizeof(XuiButtonStat));
					XuiButtonStat* btn_stat_pressed = malloc(sizeof(XuiButtonStat));
					if (!btn_stat || !btn_stat_pressed) {
					    printf("[!] malloc fail");
					    continue;
					}
					
					
					*btn_stat = (XuiButtonStat){
					    .img = app->icon,
					    .img_style = XUI_BG_CENTER,
					    .btn_round = 1
					};
					
					*btn_stat_pressed = *btn_stat;
					btn_stat_pressed->btn_bg = icon_press_background;
					
					if (XuiButtonSetStat(app->btn, XUI_BTN_NORMAL, btn_stat) != 0 || XuiButtonSetStat(app->btn, XUI_BTN_PRESSED, btn_stat_pressed) != 0) {
					    printf("[!] Failed to set button stat");
					    free(btn_stat);
					    continue;
					}
					
					XuiButtonSetKey(app->btn, bi | GRID_KEYCODE);
                }
                
                XuiShowWindow(app->btn, 1, 0);
            }
        }
    } else {
        XuiCanvasDrawText(state->root, (240 - XuiTextWidth(state->font, 5, "No Apps")) / 2, 140, 5, state->font, 0, black, "No Apps");
    }
}

UIResult initui(ui_funcs* funcs, AppList *applist)
{
	char rotation[3];
	const prolin_prop_entry_t *prop = prolin_getprop_find("ro.fac.lcd.rotate");
	if (!prop || prolin_getprop_read(prop, rotation) <= 0)
		strcpy(rotation, "0");
	char rotate_arg[32];
	snprintf(rotate_arg, sizeof(rotate_arg), "ROTATE=%s", rotation);
	printf("[UI] Setting XUI rotation to %s\n", rotation);

	//Each tick @ 33ms sleep (~30fps)
    ui_state state;
    int autolaunch_ticks;
    int statusbar_ticks = 0;
    char *xui_argv[] = {rotate_arg, "STATUSBAR=32"};

    state.funcs = funcs;
    state.page = 0;
    state.applist = applist;

    XuiOpen(sizeof(xui_argv) / sizeof(xui_argv[0]), xui_argv);

    state.root = XuiRootCanvas();
    XuiCanvasSetBackground(state.root, XUI_BG_NORMAL, 0, white);
    state.font = XuiCreateFont("/usr/font/tm_font", 0, XUI_FONT_GREY);
    state.statusbar = XuiStatusbarCanvas();
    state.statusbar_battery = 0;
    draw_statusbar(&state, true);
    
    grid_w = state.root->width / (64+GRID_MARGIN);
	grid_h = (state.root->height-32) / (64+GRID_MARGIN);
	grid_buttons = grid_w * grid_h;
	
    size_t max_page = ceil((float) applist->count / (float) grid_buttons);
    state.autolaunch_ticks = 0;
    state.autolaunch_app = 0;
    if (applist && applist->count > 0) {
        for (size_t i = 0; i < applist->count; i++) {
            AppMetadata *app = &applist->apps[i];
            if (app && app->name && app->autolaunch) {
            	state.autolaunch_ticks = app->autolaunch * 10;
                state.autolaunch_app = i;
                break;
            }
         }
    }
    autolaunch_ticks = state.autolaunch_ticks;
    printf("[UI] autolaunch ticks %d app %d\n", state.autolaunch_ticks, state.autolaunch_app);

    draw_grid(&state);

    UIResult result = UI_RESULT_NONE;
    while (result == UI_RESULT_NONE) {
        if (XuiHasKey()) {
            //Reset autolaunch timeout
            autolaunch_ticks = state.autolaunch_ticks;
            int key = XuiGetKey();
            if (key < 0) {
                printf("[!] Got error getting key: %d\n", key);
                result = UI_RESULT_RELAUNCH;
            } else if (key == (XUI_KEYENTER)) {
                if (1 < max_page) {
                    if (state.page + 1 >= max_page) {
                        state.page = 0;
                    } else {
                        state.page += 1;
                    }
                    draw_grid(&state);
                }
                printf("[UI] page: %d/%d\n", state.page, max_page);
            } else if (key == (XUI_KEYCLEAR)) {
                funcs->OsSysSleepEx(1);
            } else if (key == (XUI_KEYENTER + XUI_KEYCLEAR)) {
                int supply = funcs->OsCheckPowerSupply();
                printf("Result: suspend - power supply: %d\n", supply);
                if (supply == POWER_BATTERY) {
                    //Deep sleep
                    funcs->OsSysSleepEx(2);
                } else {
                    //Plugged in so just shut the screen, or will wake up again
                    //We do in loop since keycombo enter can wakeup
                    for (int s = 0; s < 6; s++) {
                        funcs->OsSysSleepEx(1);
                        funcs->OsSleep(250);
                    }
                }
            } else if (key == (XUI_KEYENTER + XUI_KEYCANCEL)) {
            	printf("[UI] Launching tm\n");
                destroyui(&state);
                LoadApp("/usr/bin", "tm");
                result = UI_RESULT_RELAUNCH;
            } else if (key == XUI_KEYCANCEL) {
                destroyui(&state);
                result = UI_RESULT_EXIT;
            } else if ((key & GRID_KEYCODE) == GRID_KEYCODE) {
                //Virtual keycodes from UI
                result = launch_app(&state, key & 0xFF);
            } else if (key >= XUI_KEY1 && key <= XUI_KEY9) {
                //1 to 9 physical keys
                result = launch_app(&state, key - XUI_KEY1);
            } else if (key == XUI_KEYFUNC) {
                result = launch_app(&state, 9);
            } else if (key == XUI_KEY0) {
                result = launch_app(&state, 10);
            } else if (key == XUI_KEYALPHA) {
                result = launch_app(&state, 11);
            } else {
                printf("[UI] Unknown key: %d\n", key);
            }
            continue;
        } else {
            if (statusbar_ticks <= 0) {
                statusbar_ticks = 5;
                draw_statusbar(&state, false);
            }
            statusbar_ticks--;
            if (0 < state.autolaunch_ticks) {
                if (is_backlight_off()) {
                    autolaunch_ticks = state.autolaunch_ticks;
                }
                autolaunch_ticks--;
                if (autolaunch_ticks <= 0) {
                    autolaunch_ticks = state.autolaunch_ticks;
                    launch_app_applist(&state, state.autolaunch_app);
                }
            }
            funcs->OsSleep(33);
        }
    }

    return result;
}
