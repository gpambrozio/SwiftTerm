//
//  File.swift
//  
//
//  Created by Miguel de Icaza on 6/29/21.
//
#if os(iOS) || os(visionOS)
import Foundation
import UIKit

extension UIColor {
    func getTerminalColor () -> Color {
        var red: CGFloat = 0.0, green: CGFloat = 0.0, blue: CGFloat = 0.0, alpha: CGFloat = 1.0
        self.getRed(&red, green: &green, blue: &blue, alpha: &alpha)
        
        func clamp (_ v: CGFloat) -> CGFloat {
            return min (max (v, 0.0), 1.0)
        }
        return Color(red: UInt16 (clamp (red)*65535), green: UInt16(clamp (green)*65535), blue: UInt16(clamp (blue)*65535))
    }

    func inverseColor() -> UIColor {
        var red: CGFloat = 0.0, green: CGFloat = 0.0, blue: CGFloat = 0.0, alpha: CGFloat = 1.0
        self.getRed(&red, green: &green, blue: &blue, alpha: &alpha)
        return UIColor (red: 1.0 - red, green: 1.0 - green, blue: 1.0 - blue, alpha: alpha)
    }

    /// Returns a dimmed version of the color (SGR 2 faint/dim attribute) by
    /// blending 50 % toward `background`. The result is fully opaque so that
    /// adjacent box-drawing characters tile without visible seams.
    func dimmedColor (towards background: UIColor) -> UIColor {
        var fRed: CGFloat = 0.0, fGreen: CGFloat = 0.0, fBlue: CGFloat = 0.0, fAlpha: CGFloat = 1.0
        self.getRed(&fRed, green: &fGreen, blue: &fBlue, alpha: &fAlpha)
        var bRed: CGFloat = 0.0, bGreen: CGFloat = 0.0, bBlue: CGFloat = 0.0, bAlpha: CGFloat = 1.0
        background.getRed(&bRed, green: &bGreen, blue: &bBlue, alpha: &bAlpha)
        return UIColor (red: (fRed + bRed) * 0.5,
                        green: (fGreen + bGreen) * 0.5,
                        blue: (fBlue + bBlue) * 0.5,
                        alpha: fAlpha)
    }

    /// Returns a version of this color guaranteed to be at least `minimum` units of
    /// Rec.601 perceived brightness away from `background`. If the existing
    /// separation is already `>= minimum`, the color is returned unchanged.
    ///
    /// Mirrors iTerm2's "minimum contrast" feature so apps that emit colors close
    /// to the terminal background (e.g. Codex CLI's "Working" status text in pure
    /// black) remain legible on dark themes. Pass `0` to disable.
    func adjustingMinimumContrast (against background: UIColor, minimum: CGFloat) -> UIColor {
        guard minimum > 0 else { return self }

        var fRed: CGFloat = 0, fGreen: CGFloat = 0, fBlue: CGFloat = 0, fAlpha: CGFloat = 1
        var bRed: CGFloat = 0, bGreen: CGFloat = 0, bBlue: CGFloat = 0, bAlpha: CGFloat = 1
        self.getRed(&fRed, green: &fGreen, blue: &fBlue, alpha: &fAlpha)
        background.getRed(&bRed, green: &bGreen, blue: &bBlue, alpha: &bAlpha)

        // Rec.601 perceived brightness (same weights iTerm uses).
        let fY = 0.299 * fRed + 0.587 * fGreen + 0.114 * fBlue
        let bY = 0.299 * bRed + 0.587 * bGreen + 0.114 * bBlue

        guard abs(fY - bY) < minimum else { return self }

        let pushUp = bY < 0.5
        let targetY = pushUp ? min(1, bY + minimum) : max(0, bY - minimum)
        let extreme: CGFloat = pushUp ? 1 : 0
        let denom = extreme - fY
        guard abs(denom) > 1e-6 else { return self }
        let t = max(0, min(1, (targetY - fY) / denom))

        return UIColor (red: fRed + t * (extreme - fRed),
                        green: fGreen + t * (extreme - fGreen),
                        blue: fBlue + t * (extreme - fBlue),
                        alpha: fAlpha)
    }

    static func make (red: CGFloat, green: CGFloat, blue: CGFloat, alpha: CGFloat) -> TTColor
    {
        
        return UIColor(red: red,
                       green: green,
                       blue: blue,
                       alpha: 1.0)
    }
  
    static func make (hue: CGFloat, saturation: CGFloat, brightness: CGFloat, alpha: CGFloat) -> TTColor
    {
        return UIColor(hue: hue,
                       saturation: saturation,
                       brightness: brightness,
                       alpha: alpha)
    }
    
    static func make (color: Color) -> UIColor
    {
        UIColor (red: CGFloat (color.red) / 65535.0,
                 green: CGFloat (color.green) / 65535.0,
                 blue: CGFloat (color.blue) / 65535.0,
                 alpha: 1.0)
    }
    
    static func transparent () -> UIColor {
        return UIColor.clear
    }
}

extension UIImage {
    public convenience init (cgImage: CGImage, size: CGSize) {
        self.init (cgImage: cgImage, scale: -1, orientation: .up)
        //self.init (cgImage: cgImage)
    }
}

extension NSAttributedString {
    func fuzzyHasSelectionBackground (_ ret: Bool) -> Bool
    {
        return ret
    }
}
#endif

