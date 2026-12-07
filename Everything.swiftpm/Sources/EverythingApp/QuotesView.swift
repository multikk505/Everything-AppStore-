import SwiftUI

struct Quote: Identifiable {
    let id = UUID()
    let text: String
    let author: String
}

struct QuotesView: View {
    private static let quotes: [Quote] = [
        Quote(text: "Życie jest tym, co nam się przydarza, kiedy busy inne plany.", author: "John Lennon"),
        Quote(text: "Jedyną drogą do wielkiej pracy jest kochać to, co robisz.", author: "Steve Jobs"),
        Quote(text: "Nie czekaj. Nigdy nie będzie właściwego momentu.", author: "Napoleon Hill"),
        Quote(text: "Prostota jest najwyższą formą wyrafinowania.", author: "Leonardo da Vinci"),
        Quote(text: "Nie chodzi o to, ile masz, ale ile dajesz.", author: "Aristoteles"),
        Quote(text: "Kto nie ryzykuje, ten nie pije szampana.", author: "Przysłowie polskie"),
        Quote(text: "Bez entuzjazmu nigdy nie dokonało się nic wielkiego.", author: "Ralph Waldo Emerson"),
        Quote(text: "Wyobraźnia jest ważniejsza niż wiedza.", author: "Albert Einstein"),
        Quote(text: "Podróż tysiąca mil zaczyna się od jednego kroku.", author: "Lao-tsy"),
        Quote(text: "Powodzenie to suma małych wysiłków powtarzanych co dzień.", author: "Robert Collier"),
        Quote(text: "Nie licz dni — spraw, aby dni się liczyły.", author: "Mohammed Ali"),
        Quote(text: "Jedyną osobą, którą musisz przewyższać, jesteś ty sam z wczoraj.", author: "Anonim")
    ]

    @State private var index = 0

    var body: some View {
        VStack(spacing: 24) {
            Spacer()
            VStack(spacing: 16) {
                Image(systemName: "text.quote")
                    .font(.title)
                    .foregroundStyle(.secondary)
                Text(QuotesView.quotes[index].text)
                    .font(.title3)
                    .italic()
                    .multilineTextAlignment(.center)
                Text("— \(QuotesView.quotes[index].author)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .padding(28)
            .frame(maxWidth: .infinity)
            .background(Color.brown.opacity(0.12), in: RoundedRectangle(cornerRadius: 20))
            .padding(.horizontal)

            Button {
                var next = index
                if QuotesView.quotes.count > 1 {
                    while next == index {
                        next = Int.random(in: 0..<QuotesView.quotes.count)
                    }
                }
                withAnimation(.spring()) {
                    index = next
                }
            } label: {
                Label("Nowy cytat", systemImage: "shuffle")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .tint(.brown)
            .padding(.horizontal)

            Spacer()
        }
        .navigationTitle("Cytaty")
        .navigationBarTitleDisplayMode(.inline)
    }
}
