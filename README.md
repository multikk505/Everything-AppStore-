# Everything 🌟

Aplikacja wielofunkcyjna na iOS napisana w SwiftUI — **wszystko w jednej aplikacji**, a cały kod w **jednym pliku**: `Everything.swift`.

## Zawarte mini-aplikacje (19)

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
| 💬 Czat P2P | komunikator peer-to-peer (MultipeerConnectivity) — działa między dwoma urządzeniami obok siebie przez Wi‑Fi/Bluetooth, bez internetu |

### Nauka
| Aplikacja | Opis |
|---|---|
| 🎓 Akademia | kursy w stylu Duolingo: **10 kursów × 50 lekcji = 500 lekcji** (angielski, niemiecki, hiszpański, matematyka, stolice, flagi, chemia, historia, biologia, astronomia). 3 rodzaje zadań: wybór wielokrotny, prawda/fałsz, łączenie par. XP i postęp zapisywane |

### Gry
| Gra | Opis |
|---|---|
| ⭕ Kółko i krzyżyk | grasz przeciwko AI (blokuje i wygrywa), licznik wyników |
| 🔢 2048 | pełna wersja 2048 ze swipe, wynik i rekord zapisany |
| 🧠 Memory | gra memory z emoji, licznik ruchów |
| 🎲 Kostka | rzut 1–5 kostkami z animacją, suma oczek |
| 🪙 Moneta | rzut monetą orzeł/reszka z animacją i statystykami |
| 🧪 Block Out | sortowanie kolorów w probówkach (jak „Block Out! Color Sort Puzzle”) — kolejne poziomy, cofanie, zapisywany poziom |
| 🚗 CrashDrive 3D | gra 3D (SceneKit) — jedź joystickiem, rozbijaj skrzynie, zbieraj świecące obręcze; fizyka z realnymi kolizjami, rekord zapisany |

## Jak uruchomić w Swift Playgrounds (iPad) — 2 minuty

1. W Swift Playgrounds kliknij **+ → App** i nazwij projekt np. „Everything”.
2. Na iPadzie: otwórz `Everything.swift` z tego repo (GitHub → Code → Download ZIP → aplikacja Pliki), **skopiuj całą jego zawartość**.
3. Otwórz plik z napisem `@main` (np. `MyApp.swift`) — **usuń całą jego treść** i **wklej** tam skopiowany kod.
4. Plik `ContentView.swift` **wyczyść** (usuń całą jego treść — może zostać pusty).
5. Kliknij ▶︎ — gotowe.

> Cała aplikacja — łącznie z `@main` — jest w `Everything.swift`. Plik `@main` projektu służy tylko jako miejsce wklejenia; `ContentView.swift` musi być pusty, żeby nie dublować kodu.

## Jak uruchomić w Xcode (w przyszłości)

1. Xcode: **File → New → Project → iOS → App** (interfejs: SwiftUI).
2. Wklej całą zawartość `Everything.swift` do pliku z `@main` (np. `TwojaAplikacjaApp.swift`), zastępując jej treść.
3. Wyczyść `ContentView.swift`. Build i run. Podpisz własnym Teamem, gdy będziesz wrzucać do App Store.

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

## Uwagi do nowych funkcji

### 🚗 CrashDrive 3D
- Gra 3D działa w Swift Playgrounds (cała scena budowana w kodzie, bez plików `.scn`).
- Najlepiej testować na prawdziwym iPadzie. Joystick po lewej stronie: pchnięcie w górę = gaz, w dół = hamowanie, na boki = skręt. Przycisk ↺ przywraca samochód na start.

### 💬 Czat P2P
- Żeby przetestować, potrzebujesz **dwóch urządzeń obok siebie** (np. iPad + iPhone) z tą samą aplikacją.
- Po pierwszym otwarciu iOS może zapytać o zgodę na **sieć lokalną** — kliknij „Zezwól”. Jeśli okno się nie pojawi, sprawdź: *Ustawienia → Prywatność i bezpieczeństwo → Sieć lokalna*.
- Są też gotowe szybkie odpowiedzi (gratki) — działają bez klawiatury.
- Pełną niezawodność komunikator uzyska po przenosinach do Xcode (tam dodamy do Info.plist klucze `NSLocalNetworkUsageDescription` i `NSBonjourServices`).
