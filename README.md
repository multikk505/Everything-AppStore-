# Everything 🌟

Aplikacja wielofunkcyjna na iOS napisana w SwiftUI — **wszystko w jednej aplikacji**. Projekt jest w formacie `.swiftpm`, więc działa w **Swift Playgrounds na iPadzie** (bez Maca), a w przyszłości otworzysz go bezpośrednio w **Xcode**.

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

## Jak otworzyć w Swift Playgrounds (iPad)

1. Na GitHubie kliknij **Code → Download ZIP**.
2. Rozpakuj plik w aplikacji **Pliki** na iPadzie.
3. W aplikacji **Pliki** kliknij folder **Everything.swiftpm** — otworzy się w Swift Playgrounds.
   (Alternatywnie przenieś folder do iCloud → *Swift Playgrounds*, i otwórz z listy projektów.)
4. Kliknij ▶︎, aby uruchomić aplikację.

## Jak przejść na Xcode w przyszłości

1. Pobierz repo (ZIP lub `git clone`) na Maca.
2. W Xcode wybierz **File → Open…** i wskaż plik `Everything.swiftpm/Package.swift` (lub sam folder).
3. W ustawieniach podpisu (Signing & Capabilities) wybierz swój **Team** i zmień `bundleIdentifier` w `Package.swift`, jeśli chcesz.
4. To wszystko — kod jest zwykłym projektem SwiftUI i buduje się jak każda inna aplikacja na App Store.

## Struktura projektu

Cały kod aplikacji jest w **jednym pliku** — łatwo go przeglądać i edytować na iPadzie:

```
Everything.swiftpm/
├── Package.swift              # manifest aplikacji (Swift Playgrounds / Xcode)
└── Sources/
    └── EverythingApp/
        └── EverythingApp.swift  # CAŁA aplikacja: @main + ekran główny + 15 mini-aplikacji
```

Kod w pliku jest podzielony sekcjami `// MARK: -`, więc łatwo znaleźć każdą mini-aplikację.

## Jak dodać własną mini-aplikację

1. Na końcu pliku `EverythingApp.swift` dodaj nowy widok SwiftUI, np.:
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
Gotowe — pojawi się na ekranie głównym i w wyszukiwarce.
