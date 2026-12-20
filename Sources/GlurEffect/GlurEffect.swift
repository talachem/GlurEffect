// The Swift Programming Language
// https://docs.swift.org/swift-book

import SwiftUI

public enum GlurStyle {
    case regular, clear, tint(Color), interactive
}

public extension GlurStyle {
    var material: Material {
        switch self {
        case .tint: .ultraThinMaterial
        default:    .ultraThinMaterial
        }
    }
    
    var thickness: BlurThickness {
        switch self {
        case .tint: .regular
        default:    .thin
        }
    }

    var isInteractive: Bool {
        if case .interactive = self { true } else { false }
    }

    @available(iOS 26.0, macOS 26.0, *)
    var nativeEffect: Glass {
        switch self {
        case .regular: .regular
        case .clear: .clear
        case .tint(let color): .regular.tint(color.opacity(0.25))
        case .interactive: .regular.interactive()
        }
    }
    
    static func == (lhs: GlurStyle, rhs: GlurStyle) -> Bool {
        switch (lhs, rhs) {
        case (.regular, .regular), (.clear, .clear): true
        case (.tint(let a), .tint(let b)):            a == b
        default:                                      false
        }
    }
}

struct GlurEffectModifier<S: Shape>: ViewModifier {
    var style: GlurStyle
    var shape: S
    var forceBlur: Bool = false

    @Environment(\.colorScheme) private var colorScheme
    @GestureState private var isPressed = false
    
    private var blendColor: Color {
        colorScheme == .dark ? .black : .white
    }

    func body(content: Content) -> some View {
        if #available(iOS 26.0, macOS 26.0, *), !forceBlur {
            content
                .contentShape(shape)
                .glassEffect(style.nativeEffect, in: shape)
        } else if style.isInteractive {
            tinting(content, shape)
                .scaleEffect(isPressed ? 1.04 : 1)
                .animation(.spring(response: 0.3, dampingFraction: 0.55), value: isPressed)
                .simultaneousGesture(
                    DragGesture(minimumDistance: 0)
                        .updating($isPressed) { _, pressed, _ in pressed = true }
                )
        } else {
            tinting(content, shape)
        }
    }
    
    private func tinting(_ content: Content, _ shape: S) -> some View {
        content
            .background {
                ZStack {
                    BlurView(thickness: style.thickness)
                        .clipShape(shape)
                    
                    if case let .tint(color) = style {
                        shape.fill(color.opacity(0.35))
                    }
                    
                    fallBack(shape)
                }
        }
    }
    
    private func fallBack(_ shape: S) -> some View {
        shape
            .fill(.clear)
            .overlay {
                shape
                    .stroke(
                        LinearGradient(
                            stops: [
                                .init(color: .white.opacity(0.8), location: 0),
                                .init(color: .white.opacity(0.1), location: 0.4),
                                .init(color: .white.opacity(0.1), location: 0.6),
                                .init(color: .white.opacity(0.5), location: 1)
                            ],
                            startPoint: .topLeading, endPoint: .bottomTrailing),
                        lineWidth: 2)
            }
            .overlay {
                shape
                    .stroke(blendColor.opacity(0.35), lineWidth: 24)
                    .blur(radius: 8)
            }
            .overlay {
                shape
                    .stroke(.primary.opacity(0.25), lineWidth: 0.5)
            }
            .clipShape(shape)
            .shadow(color: .gray.opacity(0.45), radius: 8, y: 6)
    }
}

public extension View {
    func glurEffect<S: Shape>(style: GlurStyle = .regular, in shape: S, forcceBlur: Bool = false) -> some View {
        modifier(GlurEffectModifier(style: style, shape: shape, forceBlur: forcceBlur))
    }

    func glurEffect(style: GlurStyle = .regular, forceBlur: Bool = false) -> some View {
        glurEffect(style: style, in: Capsule(), forcceBlur: forceBlur)
    }
}

#Preview {
    ZStack {
        ScrollView {
            Text("Lorem ipsum dolor sit amet, eius noster te mei. Pertinax perpetua posidonium no mea. Tota salutandi qui et. Senserit mediocritatem ne mea. Definiebas liberavisse ei pro, no epicuri torquatos pertinacia per. Lorem fastidii placerat vim in. Natum labitur in eum, cu persius intellegam vis.\n\nDico blandit duo an. Pro an eros melius, per ea option consulatu, nam ut error detracto. Laudem mandamus ex vim, dico reque ex vis. Mel ex graeco nominavi evertitur, regione eligendi est ei, per enim stet elit ad. Nec in probo recusabo expetenda, dicat platonem interesset te ius, est oportere reformidans suscipiantur ea.\n\nHas cu modo persecuti philosophia, ad sit atomorum comprehensam, legere diceret atomorum ex usu. Iriure iudicabit cu pri. Solet deleniti similique per at, pro no graeci noster. Ne vim suas lucilius senserit.\n\nQuo id meis impedit, in vis alia legimus. Quis sale audire et usu, meis perpetua nec et, vide verear duo et. Usu mandamus contentiones ex, sed eu meis copiosae persequeris. Has ei odio mundi admodum, per ei modus consul. Sonet alienum quaestio ex nam.")
        }
        HStack {
            Circle()
                .glurEffect(style: .clear)
                .frame(width: 150, height: 150)
            Circle()
                .glurEffect(style: .clear, forceBlur: true)
                .frame(width: 150, height: 150)
        }
        .padding()
    }
    .padding()
}

public struct GlurButton<Label: View>: View {
    var action: () -> Void
    @ViewBuilder var label: () -> Label
    
    private var disabled: Bool = false
    private var style: GlurStyle = .regular
    
    @State private var pops: Int = 0
    
    init(action: @escaping () -> Void, label: @escaping () -> Label) {
        self.action = action
        self.label = label
    }
    
    public var body: some View {
        label()
            .padding(12)
            .glurEffect(style: .regular)
            .opacity(disabled ? 0.45 : 1)
            .contentShape(.rect)
            .simultaneousGesture(
                TapGesture()
                    .onEnded { _ in
                        withAnimation { pops += 1 }
                        guard !disabled else { return }
                        action()
                    }
            )
//            .squarePop(with: $pops, at: disabled ? 0.06 : 0.18)
        
    }
    
    func disabled(_ disabled: Bool) -> GlurButton {
        var copy = self
        copy.disabled = disabled
        return copy
    }
    
    func buttonStyle(style: GlurStyle) -> GlurButton {
        var copy = self
        copy.style = style
        return copy
    }
}

public extension GlurButton where Label == Text {
    init(
        _ title: String,
        action: @escaping () -> Void
    ) {
        self.init(action: action) {
            Text(title)
        }
    }
}

public extension GlurButton where Label == SwiftUI.Label<Text, Image> {
    init(
        _ title: String,
        systemImage: String,
        action: @escaping () -> Void
    ) {
        self.init(action: action) {
            SwiftUI.Label(title, systemImage: systemImage)
        }
    }
}
