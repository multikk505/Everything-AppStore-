import SwiftUI

struct DrawingStroke {
    var points: [CGPoint] = []
    var color: Color = .blue
    var width: CGFloat = 4
}

struct DrawingView: View {
    @State private var strokes: [DrawingStroke] = []
    @State private var currentStroke: DrawingStroke?
    @State private var color: Color = .blue
    @State private var width: CGFloat = 4

    private let palette: [Color] = [.blue, .red, .green, .orange, .purple, .pink, .brown, .black]

    var body: some View {
        VStack(spacing: 12) {
            Canvas { context, size in
                for stroke in strokes + (currentStroke.map { [$0] } ?? []) {
                    guard let first = stroke.points.first else { continue }
                    var path = Path()
                    path.move(to: first)
                    for point in stroke.points.dropFirst() {
                        path.addLine(to: point)
                    }
                    context.stroke(
                        path,
                        with: .color(stroke.color),
                        style: StrokeStyle(lineWidth: stroke.width, lineCap: .round, lineJoin: .round)
                    )
                }
            }
            .background(Color.primary.opacity(0.04))
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        if currentStroke == nil {
                            currentStroke = DrawingStroke(color: color, width: width)
                        }
                        currentStroke?.points.append(value.location)
                    }
                    .onEnded { _ in
                        if let stroke = currentStroke, !stroke.points.isEmpty {
                            strokes.append(stroke)
                        }
                        currentStroke = nil
                    }
            )
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .frame(maxHeight: .infinity)

            HStack(spacing: 10) {
                ForEach(palette, id: \.self) { item in
                    Circle()
                        .fill(item)
                        .frame(width: color == item ? 30 : 24, height: color == item ? 30 : 24)
                        .overlay(
                            Circle()
                                .strokeBorder(Color.primary.opacity(0.2), lineWidth: 1)
                        )
                        .onTapGesture { color = item }
                }
                Spacer()
                Button {
                    strokes.removeLast()
                } label: {
                    Image(systemName: "arrow.uturn.backward")
                }
                .disabled(strokes.isEmpty)

                Button(role: .destructive) {
                    strokes.removeAll()
                } label: {
                    Image(systemName: "trash")
                }
                .disabled(strokes.isEmpty)
            }
            .padding(.horizontal)

            HStack {
                Image(systemName: "pencil.tip")
                Slider(value: $width, in: 1...20)
                Text("\(Int(width)) px")
                    .monospacedDigit()
                    .font(.caption)
                    .frame(width: 44)
            }
            .padding(.horizontal)
        }
        .padding(.vertical)
        .navigationTitle("Rysowanie")
        .navigationBarTitleDisplayMode(.inline)
    }
}
