import SwiftUI

enum CombustionMode: String, CaseIterable, Identifiable {
    case blackbody = "黒体放射"
    case completeGas = "ガス完全燃焼"
    case flameTest = "炎色反応"
    
    var id: String { rawValue }
}

enum FlameElement: String, CaseIterable, Identifiable {
    case na = "Na"
    case cu = "Cu"
    case li = "Li"
    case k = "K"
    case sr = "Sr"
    case ba = "Ba"
    
    var id: String { rawValue }
    
    var displayName: String {
        switch self {
        case .na: return "Na (黄)"
        case .cu: return "Cu (青緑)"
        case .li: return "Li (赤)"
        case .k:  return "K (紫)"
        case .sr: return "Sr (紅)"
        case .ba: return "Ba (黄緑)"
        }
    }
    
    var baseRGB: (r: Double, g: Double, b: Double) {
        switch self {
        case .na: return (255, 212, 0)
        case .cu: return (0, 229, 168)
        case .li: return (255, 30, 56)
        case .k:  return (200, 75, 255)
        case .sr: return (255, 42, 85)
        case .ba: return (156, 255, 30)
        }
    }
}

struct CombustionSimulatorView: View {
    @State private var celsius: Double = 1500.0
    @State private var mode: CombustionMode = .completeGas
    @State private var element: FlameElement = .cu
    
    var body: some View {
        let color = currentFlameColor()
        
        VStack(spacing: 24) {
            Text("炎の燃焼・温度シミュレーター")
                .font(.title2.bold())
            
            Picker("燃焼モード", selection: $mode) {
                ForEach(CombustionMode.allCases) { m in
                    Text(m.rawValue).tag(m)
                }
            }
            .pickerStyle(.segmented)
            
            if mode == .flameTest {
                Picker("元素", selection: $element) {
                    ForEach(FlameElement.allCases) { el in
                        Text(el.displayName).tag(el)
                    }
                }
                .pickerStyle(.menu)
            }
            
            ZStack {
                Circle()
                    .fill(color)
                    .frame(width: 170, height: 170)
                    .blur(radius: 22)
                
                Image(systemName: "flame.fill")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 115, height: 115)
                    .foregroundColor(color)
                    .shadow(color: color, radius: 14)
            }
            
            VStack(spacing: 6) {
                Text("\(Int(celsius)) ℃ (\(Int(celsius + 273.15)) K)")
                    .font(.system(.title3, design: .monospaced).bold())
                Text(statusDescription())
                    .font(.footnote)
                    .foregroundColor(.secondary)
            }
            
            VStack {
                Slider(value: $celsius, in: 500...10000, step: 50)
                    .tint(color)
                HStack {
                    Text("500℃")
                    Spacer()
                    Text("10,000℃")
                }
                .font(.caption)
                .foregroundColor(.secondary)
            }
        }
        .padding()
    }
    
    private func clamp01(_ v: Double) -> Double {
        min(1.0, max(0.0, v))
    }
    
    private func currentFlameColor() -> Color {
        switch mode {
        case .blackbody:
            let kelvin = max(1000, min(40000, celsius + 273.15))
            let temp = kelvin / 100.0
            let r: Double = temp <= 66 ? 255 : 329.698727446 * pow(temp - 60, -0.1332047592)
            let g: Double = temp <= 66
                ? 99.4708025861 * log(temp) - 161.1195681661
                : 288.1221695283 * pow(temp - 60, -0.0755148492)
            let b: Double = temp >= 66 ? 255 : (temp <= 19 ? 0 : 138.5177312231 * log(temp - 10) - 305.0447927307)
            return Color(red: clamp01(r / 255), green: clamp01(g / 255), blue: clamp01(b / 255))
            
        case .completeGas:
            let t = clamp01((celsius - 1200.0) / 1000.0)
            let r = (20.0 + 70.0 * t) / 255.0
            let g = (95.0 + 115.0 * t) / 255.0
            let b = (220.0 + 35.0 * t) / 255.0
            return Color(red: clamp01(r), green: clamp01(g), blue: clamp01(b))
            
        case .flameTest:
            let base = element.baseRGB
            let intensity = min(1.2, max(0.35, (celsius - 400.0) / 1200.0))
            return Color(
                red: clamp01((base.r * intensity) / 255.0),
                green: clamp01((base.g * intensity) / 255.0),
                blue: clamp01((base.b * intensity) / 255.0)
            )
        }
    }
    
    private func statusDescription() -> String {
        switch mode {
        case .blackbody:
            return "黒体放射モデル：温度による熱放射スペクトル"
        case .completeGas:
            return "ガス完全燃焼モデル：空気混合比が高く青色炎が支配的"
        case .flameTest:
            return "炎色反応モデル：\(element.displayName) の発光スペクトルを強調"
        }
    }
}
