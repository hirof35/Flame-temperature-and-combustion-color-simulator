package main

import (
	"fmt"
	"math"
)

type RGB struct {
	R, G, B uint8
}

type CombustionMode string

const (
	ModeBlackbody   CombustionMode = "blackbody"
	ModeCompleteGas CombustionMode = "complete_gas"
	ModeFlameTest   CombustionMode = "flame_test"
)

func clampUint8(val float64) uint8 {
	if val < 0 {
		return 0
	}
	if val > 255 {
		return 255
	}
	return uint8(math.Round(val))
}

func blackbodyRGB(celsius float64) RGB {
	kelvin := math.Max(1000, math.Min(40000, celsius+273.15))
	temp := kelvin / 100.0

	var r, g, b float64
	if temp <= 66 {
		r = 255
	} else {
		r = 329.698727446 * math.Pow(temp-60, -0.1332047592)
	}

	if temp <= 66 {
		g = 99.4708025861*math.Log(temp) - 161.1195681661
	} else {
		g = 288.1221695283 * math.Pow(temp-60, -0.0755148492)
	}

	if temp >= 66 {
		b = 255
	} else if temp <= 19 {
		b = 0
	} else {
		b = 138.5177312231*math.Log(temp-10) - 305.0447927307
	}

	return RGB{R: clampUint8(r), G: clampUint8(g), B: clampUint8(b)}
}

// ガスの完全燃焼（青色炎）モデル：温度が上がるほどシアン〜青白寄りになる
func completeGasRGB(celsius float64) RGB {
	// 1200℃〜2200℃付近を0.0〜1.0に正規化
	t := math.Max(0, math.Min(1, (celsius-1200.0)/1000.0))
	r := 20.0 + 70.0*t
	g := 95.0 + 115.0*t
	b := 220.0 + 35.0*t
	return RGB{R: clampUint8(r), G: clampUint8(g), B: clampUint8(b)}
}

// 炎色反応の基準色（Na, Cu, Li, K, Sr, Ba）
func flameTestBaseRGB(element string) RGB {
	switch element {
	case "Na":
		return RGB{255, 212, 0}
	case "Cu":
		return RGB{0, 229, 168}
	case "Li":
		return RGB{255, 30, 56}
	case "K":
		return RGB{200, 75, 255}
	case "Sr":
		return RGB{255, 42, 85}
	case "Ba":
		return RGB{156, 255, 30}
	default:
		return RGB{255, 140, 0}
	}
}

func simulateFlameColor(celsius float64, mode CombustionMode, element string) RGB {
	switch mode {
	case ModeCompleteGas:
		return completeGasRGB(celsius)
	case ModeFlameTest:
		base := flameTestBaseRGB(element)
		// 温度による明るさ補正（600℃〜1800℃で0.4〜1.15倍）
		intensity := math.Max(0.35, math.Min(1.2, (celsius-400.0)/1200.0))
		return RGB{
			R: clampUint8(float64(base.R) * intensity),
			G: clampUint8(float64(base.G) * intensity),
			B: clampUint8(float64(base.B) * intensity),
		}
	default:
		return blackbodyRGB(celsius)
	}
}

func main() {
	cases := []struct {
		temp    float64
		mode    CombustionMode
		element string
		label   string
	}{
		{900, ModeBlackbody, "", "黒体放射(赤橙)"},
		{1600, ModeCompleteGas, "", "ガス完全燃焼(青)"},
		{1100, ModeFlameTest, "Na", "炎色反応: Na(黄)"},
		{1200, ModeFlameTest, "Cu", "炎色反応: Cu(青緑)"},
		{1050, ModeFlameTest, "Li", "炎色反応: Li(赤)"},
		{1150, ModeFlameTest, "K", "炎色反応: K(紫)"},
		{1100, ModeFlameTest, "Sr", "炎色反応: Sr(紅)"},
		{1250, ModeFlameTest, "Ba", "炎色反応: Ba(黄緑)"},
	}

	fmt.Println("条件                  | 温度(℃) | HEX     | プレビュー")
	fmt.Println("---------------------------------------------------------")
	for _, c := range cases {
		rgb := simulateFlameColor(c.temp, c.mode, c.element)
		block := fmt.Sprintf("\x1b[48;2;%d;%d;%dm      \x1b[0m", rgb.R, rgb.G, rgb.B)
		fmt.Printf("%-21s | %6.0f℃ | #%02X%02X%02X | %s\n",
			c.label, c.temp, rgb.R, rgb.G, rgb.B, block)
	}
}
