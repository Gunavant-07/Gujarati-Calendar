# Gujarati Panchang Calendar (ગુજરાતી પંચાંગ કેલેન્ડર)

A full-stack Gujarati Hindu Panchang and Calendar application built with Flutter, FastAPI, and MongoDB. Features real-time Tithi, Choghadiya, Shubh Muhurat, Gujarati Calendar with Page-Flip diary animation, Rashi horoscope, Festival catalog, Reminders, and an AI-powered conversational Panchang assistant.

---

## Key Features

- **Sacred Sunrise UI Design**: Light theme with warm sunrise gradients, 3D sun visual, curved white container cards, and intuitive Gujarati typography.
- **Daily Panchang**: Accurate Tithi, Nakshatra, Yoga, Karana, Paksha, Vikram Samvat, and Sun/Moon timings.
- **Real-Time Choghadiya**: Day and Night Choghadiya timeline with color-coded auspiciousness (Amrut, Shubh, Labh, Char, Rog, Kaal, Udveg).
- **Gujarati Calendar**: Traditional month view with fasts and festival markers (Ekadashi, Poonam, Amas, Pradosh).
- **Auspicious Muhurat**: Shubh Muhurat for marriage, property, vehicle purchase, business opening, and Griha Pravesh.
- **Festivals & Vrat**: Detailed catalog of Gujarati and Hindu festivals with countdowns and religious significance.
- **Daily Rashifal**: 12 Rashi predictions with lucky numbers and auspicious colors.
- **Custom Reminders**: Create personal and religious event reminders.
- **AI Sahayak (Ask Panchang)**: Conversational assistant answering festival, ritual, and Muhurat queries.

---

## Tech Stack

- **Frontend**: Flutter (Dart) targeting Android, iOS, Web, and Desktop
- **Backend**: FastAPI (Python), Motor (Async MongoDB Driver)
- **Data Source**: DivineAPI & astronomical ephemeris calculations
- **AI Agent**: LangChain / LangGraph retrieval pipeline

---

## Project Structure

```text
├── docs/                   # Architectural specifications and design tokens
├── client/                 # Flutter application source code
│   ├── lib/
│   │   ├── design/         # Colors, typography, and theme definitions
│   │   ├── models/         # Client data models
│   │   ├── providers/      # State management and API repositories
│   │   └── screens/        # UI screens (Home, Calendar, Choghadiya, etc.)
│   └── test/               # Flutter unit and widget tests
├── server/                 # FastAPI backend source code
│   ├── app/
│   │   ├── api/v1/         # REST API endpoints
│   │   ├── models/         # Pydantic data schemas
│   │   └── services/       # Panchang, festival, and AI services
│   └── tests/              # Backend pytest test suite
├── .env.example            # Environment configuration template
├── .gitignore              # Repository exclusion rules
└── LICENSE                 # Open-source license
```

---

## Getting Started

### 1. Backend Setup (FastAPI)

1. Navigate to the server folder:
   ```bash
   cd server
   ```
2. Create and activate a Python virtual environment:
   ```bash
   python -m venv venv
   # Windows:
   venv\Scripts\activate
   # Linux/macOS:
   source venv/bin/activate
   ```
3. Install dependencies:
   ```bash
   pip install -r requirements.txt
   ```
4. Configure environment variables:
   Copy `.env.example` to `.env` and configure your MongoDB connection string and API keys.
5. Start the server:
   ```bash
   uvicorn app.main:app --reload --port 8000
   ```

### 2. Frontend Setup (Flutter)

1. Navigate to the client directory:
   ```bash
   cd client
   ```
2. Fetch Flutter packages:
   ```bash
   flutter pub get
   ```
3. Run automated tests:
   ```bash
   flutter test
   ```
4. Run the app:
   ```bash
   flutter run
   ```

---

## Security & Privacy

- All sensitive keys and configuration parameters are loaded through environment variables.
- Large binaries and platform build directories are excluded via `.gitignore`.
