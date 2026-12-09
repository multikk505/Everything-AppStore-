# Everything 🌟

Aplikacja wielofunkcyjna na iOS napisana w SwiftUI — **wszystko w jednej aplikacji**, a cały kod w **jednym pliku**: `Everything.swift`.

## Zawarte mini-aplikacje (15)

### Narzędzia
| Aplikacja | Opis |
|---|---|
| 📝 Notatki | tworzenie, edycja, usuwanie notatek (zapisywane na urządzeniu) |
| ✅ Lista zadań | zadania z odhaczaniem, przesuwane usuwanie, zapis |
| 🧮 Kalkulator | pełny kalkulator: +, −, ×, ÷, %, ± |
| ⏰ Zegar | zegar analogowy + cyfrowy, zegar światowy, stoper z rundami, minutnik z alarmem |
| ⛅ Pogoda | pogoda i prognoza 7-dniowa dla polskich miast (dane demonstracyjne — bez internetu i kluczy API) |
| 📏 Przelicznik | długość, masa, temperatura, objętość, czas, prędkość |
| 🧾 Split rachunku | rachunek + napiwek + liczba osób = kwota na osobę |
| 🔑 Hasła | generator bezpiecznych haseł z kopiowaniem do schowka |
| 💬 Cytaty | losowe cytaty motywacyjne |
| 🎨 Rysowanie | płótno z paletą kolorów, grubością pędzla, cofaniem |

### Gry
| Gra | Opis |
|---|---|
| ⭕ Kółko i krzyżyk | grasz przeciwko AI (blokuje i wygrywa), licznik wyników |
| 🔢 2048 | pełna wersja 2048 ze swipe, wynik i rekord zapisany |
| 🧠 Memory | gra memory z emoji, licznik ruchów |
| 🎲 Kostka | rzut 1–5 kostkami z animacją, suma oczek |
| 🪙 Moneta | rzut monetą orzeł/reszka z animacją i statystykami |

## Jak uruchomić w Swift Playgrounds (iPad) — 2 minuty

1. W Swift Playgrounds kliknij **+ → App** i nazwij projekt np. „Everything”.
2. Na iPadzie: otwórz `Everything.swift` z tego repo (GitHub → Code → Download ZIP → aplikacja Pliki), **skopiuj całą jego zawartość**.
3. Otwórz plik `ContentView.swift`, usuń całą jego treść i **wklej** skopiowany kod.
4. Otwórz plik z napisem `@main` (np. `MyApp.swift`) — **usuń całą jego treść** i wklej w całości poniższy fragment:

   ```swift
   import SwiftUI

   @main
   struct everthing: App {
       var body: some Scene {
           WindowGroup {
               HomeView()
           }
       }
   }
   ```

5. Kliknij ▶︎ — gotowe.

> `Everything.swift` celowo **nie zawiera `@main`** — dzięki temu nie ma konfliktu z plikiem startowym projektu (błąd „'main' attribute can only apply to one type in a module” oznaczał dwa `@main`; teraz to niemożliwe).

## Jak uruchomić w Xcode (w przyszłości)

1. Xcode: **File → New → Project → iOS → App** (interfejs: SwiftUI).
2. Wklej całą zawartość `Everything.swift` do `ContentView.swift` (zastępując jej treść).
3. W pliku z `@main` (np. `TwojaAplikacjaApp.swift`) zamień `ContentView()` na `HomeView()`.
4. Build i run. Podpisz własnym Teamem, gdy będziesz wrzucać do App Store.

## Jak dodać własną mini-aplikację

1. Na końcu `Everything.swift` dodaj widok SwiftUI, np.:
   ```swift
   struct MojaApkaView: View {
       var body: some View {
           Text("Cześć!")
       }
   }
   ```
2. W sekcji `HomeView` (lista `apps`) dopisz:
   ```swift
   AppEntry(id: "moja", name: "Moja Apka", icon: "star.fill",
            color: .mint, category: .tools, destination: AnyView(MojaApkaView()))
   ```

Kod w pliku jest podzielony sekcjami `// MARK: -`, więc łatwo znaleźć każdą mini-aplikację.
