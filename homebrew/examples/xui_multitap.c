#include "xui.h"
#include <stdio.h>
#include <unistd.h>

int xui_result = 0;

static const XuiColor cyan = { .b = 255, .g = 255, .r = 0, .a = 255 };
static const XuiColor white = { .b = 255, .g = 255, .r = 255, .a = 255 };
static const XuiColor black = { .b = 0, .g = 0, .r = 0, .a = 255 };

int _init(void) {
	char rotation[4] = "";
	char rotate_arg[32] = "ROTATE=0";
	if (OsRegGetValue("ro.fac.lcd.rotate", rotation) > 0)
		snprintf(rotate_arg, sizeof(rotate_arg), "ROTATE=%.24s", rotation);

	char *xui_argv[] = { rotate_arg, "STATUSBAR=24" };
	XuiOpen(sizeof(xui_argv) / sizeof(xui_argv[0]), xui_argv);

	XuiImg *bg = XuiImgLoadFromFile("/usr/share/tm/logo32.png");
	XuiWindow *root = XuiRootCanvas();
	XuiFont *font = XuiCreateFont("/usr/font/tm_font", 0, XUI_FONT_GREY);

	if (font == NULL) {
		printf("XuiCreateFont error!\n");
		XuiClose();
		return -1;
	}

	XuiWindow *statusbar = XuiStatusbarCanvas();
	XuiCanvasSetBackground(statusbar, XUI_BG_NORMAL, NULL, cyan);

	XuiCanvasSetBackground(root, XUI_BG_CENTER, bg, white);
	XuiClearArea(root, 0, 0, 239, 288);

	char *statusbar_text = "370network";
	XuiCanvasDrawText(statusbar, (240 - XuiTextWidth(font, 1, statusbar_text)) / 2, 25, 1, font, 0, black, statusbar_text);

	XuiShowWindow(root, 1, 0);

	XuiImeAttr ime = {0};
	ime.ime_bg = white;
	ime.text_fg = black;
	ime.focus_fg = cyan;
	ime.text_font = font;
	ime.text_size = 16;
	ime.img = NULL;
	ime.parent = root;
	ime.x = 4;
	ime.y = 4;
	ime.width = 232;
	ime.height = 120;
	ime.alpha_key = XUI_KEYALPHA;
	ime.sharp_key = XUI_KEYFUNC;

	char input[128] = {0};

	xui_result = XuiGetHzString(ime, input, sizeof(input), 0);

	printf("XuiGetHzString returned: 0x%02X\n", xui_result);
	printf("Input: %s\n", input);

	//clear and draw input
	XuiClearArea(root, 0, 100, 239, 288);
	if (xui_result == 0)
		XuiCanvasDrawText(root, 4, 140, 5, font, 0, black, input);
	else {
		char result_text[48];
		snprintf(result_text, sizeof(result_text), "XuiGetHzString error: 0x%02X", xui_result);
		XuiCanvasDrawText(root, 4, 140, 5, font, 0, black, result_text);
	}

	sleep(5);

	XuiDestroyFont(font);
	XuiClose();

	return 0;
}
