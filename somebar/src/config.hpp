// somebar - dwl bar
// See LICENSE file for copyright and license details.

#pragma once
#include "common.hpp"

#define WTYPE "/usr/bin/wtype"
#define MODKEY "alt"

constexpr bool topbar = true;

constexpr int paddingX = 10;
constexpr int paddingY = 2; //4
constexpr int marginX = 10;  // 10 gap between bar and left/right screen edges
constexpr int marginY = 0;  // gap between bar and the top (or bottom) screen edge
constexpr int underlineH = 2;  // underline thickness in px

// See https://docs.gtk.org/Pango/type_func.FontDescription.from_string.html
constexpr const char* font = "JetBrains Mono Nerd Font 12";

//constexpr ColorScheme colorActive   = {Color(0x7a, 0xa2, 0xf7), Color(0x29, 0x2e, 0x42)};
constexpr ColorScheme colorActive   = {Color(0xab, 0x8e, 0xe2), Color(0x29, 0x2e, 0x42)};
constexpr ColorScheme colorInactive = {Color(0xc0, 0xca, 0xf5), Color(0x1a, 0x1b, 0x26)};

constexpr const char* termcmd[] = {"fuzzel", nullptr};

static std::vector<std::string> tagNames = {
	"1", "2", "3",
	"4", "5", "6",
	"7", "8", "9",
};

constexpr Button buttons[] = {
	{ ClkTagBar,       BTN_LEFT,   view,       {0} },
	{ ClkTagBar,       BTN_RIGHT,  tag,        {0} },
	{ ClkStatusText,   BTN_RIGHT,  spawn,      {.v = termcmd} },
};
