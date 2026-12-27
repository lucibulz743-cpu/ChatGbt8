# CHAT BOT 8

Asistent AI multiplatformă: Android, iPhone și Windows. Proiectul este pregătit ca bază de dezvoltare, cu interfață Flutter și server Python/FastAPI care comunică cu un model local prin Ollama.

## Important despre costuri și funcționare

- Codul proiectului și aplicația pot fi descărcate gratuit.
- Pentru a evita costurile API, modelul AI rulează local pe un calculator prin Ollama.
- Telefonul și calculatorul trebuie să fie în aceeași rețea Wi-Fi, iar serverul să ruleze pe calculator.
- Nu este inclus un serviciu cloud gratuit permanent și nelimitat. Un astfel de serviciu nu poate fi garantat.
- Publicarea în magazinele oficiale are taxe de cont: Google Play Console și Apple Developer Program. Nu sunt incluse și nu pot fi ocolite prin cod.
- Aplicația este un MVP funcțional, nu un sistem care poate garanta că este mai bun decât alte modele AI. Verificarea web cu surse reale este o etapă ulterioară.

## 1. Cerințe

- Python 3.10 sau mai nou
- Flutter SDK
- Git (opțional)
- Ollama instalat pe calculator
- Pentru iOS: Mac cu Xcode

## 2. Pornește motorul AI local

Instalează Ollama de pe https://ollama.com, apoi descarcă un model:

```bash
ollama pull qwen2.5:3b
```

Pornește Ollama. În mod normal API-ul său local este disponibil la `http://127.0.0.1:11434`.

## 3. Pornește serverul CHAT BOT 8

Deschide terminalul în folderul `backend`:

### Windows PowerShell

```powershell
py -m venv .venv
.\.venv\Scripts\Activate.ps1
pip install -r requirements.txt
uvicorn app.main:app --host 0.0.0.0 --port 8000
```

Dacă PowerShell blochează activarea mediului, poți rula direct:
```powershell
.\.venv\Scripts\python.exe -m pip install -r requirements.txt
.\.venv\Scripts\python.exe -m uvicorn app.main:app --host 0.0.0.0 --port 8000
```

### macOS / Linux

```bash
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
uvicorn app.main:app --host 0.0.0.0 --port 8000
```

Verifică în browser `http://127.0.0.1:8000/health`.

## 4. Creează proiectul Flutter

În terminal, intră în folderul `mobile` și rulează:

```bash
flutter create . --platforms=android,ios,windows
flutter pub add http
```

Fișierul `lib/main.dart` din arhivă este aplicația CHAT BOT 8. Dacă `flutter create` suprascrie fișierul, copiază din nou `lib/main.dart` peste cel generat.

Pornește:
```bash
flutter run
```

## 5. Adresa serverului

În aplicație deschide Setări și introdu adresa serverului:

- Android Emulator: `http://10.0.2.2:8000`
- Windows pe același calculator: `http://127.0.0.1:8000`
- Telefon fizic: `http://IP-UL-CALCULATORULUI:8000` (de exemplu `http://192.168.1.20:8000`)

Pentru telefon, calculatorul și telefonul trebuie să fie pe aceeași rețea Wi-Fi. Permite Python în Windows Firewall pentru rețeaua privată.

## 6. Construire

```bash
flutter build apk --release
flutter build appbundle --release
```

Pentru iOS, pe Mac:
```bash
flutter build ipa
```

Pentru Windows:
```bash
flutter build windows
```

Comenzile de build necesită SDK-urile platformelor instalate și configurate.

## 7. Structură

```text
chat_bot_8/
  backend/
    app/
      __init__.py
      main.py
    requirements.txt
    .env.example
  mobile/
    lib/main.dart
    README.md
  docs/
    PRIVACY_POLICY_TEMPLATE.md
    RELEASE_CHECKLIST.md
  .gitignore
  README.md
```

## 8. Confidențialitate și securitate

În această versiune, mesajele sunt trimise de aplicație către serverul tău local, apoi către Ollama. Nu există conturi și nu există bază de date pentru istoricul conversațiilor. Istoricul este păstrat doar în memoria aplicației cât timp aceasta rămâne deschisă.

Serverul este pentru dezvoltare locală. Nu îl expune direct pe internet. Înainte de lansare publică trebuie adăugate HTTPS, autentificare, limitare de trafic, politici de confidențialitate, raportare/ștergere date și testare de securitate.

## 9. Limitări cunoscute

- Nu există căutare web în această versiune.
- Modelul poate greși; verifică informațiile importante.
- Performanța depinde de model și de calculator.
- Telefonul nu rulează singur modelul în această configurație.
- Nu este încă pregătită pentru publicare directă fără configurarea proiectelor native, testare și completarea cerințelor magazinelor.
