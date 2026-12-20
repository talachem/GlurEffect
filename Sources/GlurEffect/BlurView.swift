//
//  BlurView.swift
//  GlurEffect
//

import SwiftUI

public enum BlurThickness {
    case thin, regular, thick
}

#if canImport(UIKit)
import UIKit

struct BlurView: UIViewRepresentable {
    var thickness: BlurThickness = .thin

    private var style: UIBlurEffect.Style {
        switch thickness {
        case .thin:    .systemUltraThinMaterial
        case .regular: .systemThinMaterial
        case .thick:   .systemMaterial
        }
    }

    func makeUIView(context: Context) -> UIVisualEffectView {
        let view = UIVisualEffectView(effect: UIBlurEffect(style: style))
        view.isUserInteractionEnabled = false
        return view
    }

    func updateUIView(_ view: UIVisualEffectView, context: Context) {
        view.effect = UIBlurEffect(style: style)
    }
}

#elseif canImport(AppKit)
import AppKit

struct BlurView: NSViewRepresentable {
    var thickness: BlurThickness = .thin

    // Tune these by eye; they differ a lot between macOS versions
    private var material: NSVisualEffectView.Material {
        switch thickness {
        case .thin:    .toolTip
        case .regular: .popover
        case .thick:   .sheet
        }
    }

    func makeNSView(context: Context) -> NSVisualEffectView {
        let view = NSVisualEffectView()
        view.blendingMode = .withinWindow
        view.state = .active          // don't go grey when the window is inactive
        view.material = material
        return view
    }

    func updateNSView(_ view: NSVisualEffectView, context: Context) {
        view.material = material
    }
}
#endif
