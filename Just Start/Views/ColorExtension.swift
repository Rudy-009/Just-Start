import SwiftUI

extension Color {
    static let primary = Color(hex: "0df20d")
    static let primaryDim = Color(hex: "0ab80a")
    static let surfaceDark = Color(hex: "1A331A")
    static let backgroundLight = Color(hex: "f5f8f5")
    static let backgroundDark = Color(hex: "102210")

    init(hex: String) {
        let scanner = Scanner(string: hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted))
        var hexNumber: UInt64 = 0

        if scanner.scanHexInt64(&hexNumber) {
            let r = Double((hexNumber & 0xff0000) >> 16) / 255
            let g = Double((hexNumber & 0x00ff00) >> 8) / 255
            let b = Double(hexNumber & 0x0000ff) / 255
            self.init(red: r, green: g, blue: b)
            return
        }
        
        // Return a default color if hex is invalid
        self.init(red: 0, green: 0, blue: 0)
    }
}
