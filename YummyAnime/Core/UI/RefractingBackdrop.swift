import SwiftUI

struct RefractingBackdrop: UIViewRepresentable {
    func makeUIView(context: Context) -> YACapsuleBackdrop {
        let view = YACapsuleBackdrop(frame: .zero)
        view.isUserInteractionEnabled = false
        view.isOpaque = false
        return view
    }

    func updateUIView(_ uiView: YACapsuleBackdrop, context: Context) {}
}
