// somebar - dwl bar
// See LICENSE file for copyright and license details.

#pragma once
#include "common.hpp"

constexpr bool topbar = true;

constexpr int paddingX = 10;
constexpr int paddingY = 2; //4
constexpr int marginX = 10;  // 10 gap between bar and left/right screen edges
constexpr int marginY = 0;  // gap between bar and the top (or bottom) screen edge
constexpr int underlineH = 2;  // underline thickness in px


// See https://docs.gtk.org/Pango/type_func.FontDescription.from_string.html
constexpr const char* font = "JetBrains Mono Nerd Font 12";

//constexpr ColorScheme colorInactive = {Color(0xa8, 0x99, 0x84), Color(0x32, 0x30, 0x2f)};
constexpr ColorScheme colorActive   = {Color(0xfa, 0xbd, 0x2f), Color(0x50, 0x49, 0x45)};

//constexpr ColorScheme colorInactive = {Color(0x92, 0x83, 0x74), Color(0x32, 0x30, 0x2f)};
//constexpr ColorScheme colorActive   = {Color(0x1d, 0x20, 0x21), Color(0xb5, 0x76, 0x14)};

//constexpr ColorScheme colorInactive = {Color(0x92, 0x83, 0x74), Color(0x32, 0x30, 0x2f)};
//constexpr ColorScheme colorActive   = {Color(0x1d, 0x20, 0x21), Color(0xb5, 0x76, 0x14)};

constexpr ColorScheme colorInactive = {Color(0xfb, 0xf1, 0xc7), Color(0x28, 0x28, 0x28)};
//constexpr ColorScheme colorActive   = {Color(0x32, 0x30, 0x2f), Color(0xfa, 0xbd, 0x2f)};


constexpr const char* termcmd[] = {"foot", nullptr};

static std::vector<std::string> tagNames = {
	"1", "2", "3",
	"4", "5", "6",
	"7", "8", "9",
};

constexpr Button buttons[] = {
	{ ClkStatusText,   BTN_RIGHT,  spawn,      {.v = termcmd} },
};
