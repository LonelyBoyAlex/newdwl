// somebar - dwl bar
// See LICENSE file for copyright and license details.

#pragma once
#include "common.hpp"

#define WTYPE "/usr/bin/wtype"
#define MODKEY "alt"

constexpr bool topbar = true;

constexpr int paddingX = 12;
constexpr int paddingY = 4;

// See https://docs.gtk.org/Pango/type_func.FontDescription.from_string.html
constexpr const char* font = "JetBrains Mono Nerd Font 12";

constexpr ColorScheme colorInactive = {Color(0x66, 0x5c, 0x54), Color(0x3c, 0x38, 0x36)};
constexpr ColorScheme colorActive   = {Color(0x3c, 0x38, 0x36), Color(0xeb, 0xdb, 0xb2)};
constexpr const char* termcmd[] = {"foot", nullptr};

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
