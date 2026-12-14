# Orbit

**The proactive, local-first AI orchestrator for your life, career, and relationships.**

![macOS](https://img.shields.io/badge/macOS-13%2B-blue)
![Swift](https://img.shields.io/badge/Swift-5.9-orange)
![Python](https://img.shields.io/badge/Python-3.14-green)
![License](https://img.shields.io/badge/license-MIT-lightgrey)

Orbit is a native macOS menu bar utility powered by a local LLM that acts as a proactive "Life Orchestrator" and "Accountability Buddy." Instead of being a passive tool you have to manage, Orbit actively manages *you*, adjusting to your daily energy levels and seamlessly integrating your career goals with your relationship goals.

## 🎯 The Problem

Modern knowledge workers—specifically Software Engineers working demanding 9-5 jobs—suffer from:

1. **The Memory Leak**: Critical details slip through the cracks because traditional tools require too much manual friction
2. **The Career Stagnation**: Engineers want to stay sharp for interviews (LeetCode) but lack the energy and accountability to study consistently
3. **The Relationship Drift**: Partners feel emotional distance caused by a lack of intentionality and planned attention
4. **The Burnout Loop**: Rigid productivity systems fail when energy levels drop, leading to guilt and abandoned habits

## ✨ The Solution

Orbit solves these problems through four core pillars:

### 1. Frictionless Capture
A global hotkey (`Cmd+Shift+O`) opens a minimalist input. You brain-dump unstructured thoughts, and the local AI instantly parses, categorizes, and routes them to the correct state (Groceries, Study, Date Ideas) without manual organization.

### 2. The Accountability Engine
A daily, low-friction standup for your technical focus. Orbit tracks your streak and acts as a Socratic mentor—offering hints (not solutions) when you get stuck, keeping your problem-solving skills sharp.

### 3. The Connection Protocol
Automated relationship maintenance that takes the mental load off you.
- **Friday Date Generator**: Generates 3 tailored date ideas based on your wife's preferences and past notes
- **Proactive Text Drafter**: Drafts thoughtful, natural-sounding messages in various vibes
- **Preference Tracking**: Automatically captures and stores things your partner mentions liking

### 4. Energy-Aware Routing
A daily 1-click energy check-in (High, Medium, Low). Orbit dynamically adjusts your expectations to prevent burnout by making the system adapt to *you*, not the other way around.

## 🏗️ Architecture

Orbit follows a **decoupled, local-first architecture** with clear separation of concerns:

- **Client Layer**: SwiftUI Menu Bar App + Global Hotkey
- **Backend Layer**: Python FastAPI Server (localhost:8000) handling business logic, prompt engineering, and state management
- **Data Layer**: SQLite Database (`~/.orbit/orbit.db`) for local-first, private storage
- **AI Layer**: Ollama Local LLM (localhost:11434) for brain dump parsing, date generation, and Socratic hints

## 🛠️ Tech Stack

- **Backend**: Python 3.14, FastAPI, SQLAlchemy 2.0, Pydantic, httpx, uv
- **Frontend**: SwiftUI, Swift Concurrency, UserNotifications, ServiceManagement
- **AI**: Ollama (Qwen3 / Llama 3)
- **Infrastructure**: launchd (macOS native service management)

## 📦 Installation & Setup

### Prerequisites
- macOS 13.0+
- Python 3.14+ & [uv](https://github.com/astral-sh/uv)
- Xcode 15+
- [Ollama](https://ollama.com) installed and running (`ollama pull qwen3:latest`)

### Backend Setup
[Backend repository](https://github.com/ReccaFlames/orbit-backend)

```bash
cd orbit-backend
uv init
uv add fastapi "uvicorn[standard]" sqlalchemy pydantic httpx
uv run uvicorn app.main:app --reload
```

### Frontend Setup
Open Orbit.xcodeproj in Xcode
Enable "Outgoing Connections (Client)" in Signing & Capabilities > App Sandbox
Build and run (Cmd + R)

## 🚀 Daily Workflow
1. **Morning**: Open Orbit, complete the energy check-in (🔥 High | 😐 Medium | 🔋 Low)
2. **Throughout the day**: Use Cmd+Shift+O to brain-dump thoughts
3. **5:00-6:00 PM**: Use the "Life Ops" window to draft proactive texts or plan the weekend
4. **Friday afternoon**: Generate 3 date ideas for the weekend
5. **Evening**: If stuck on LeetCode,⁡ use the "I'm Stuck" button for a Socratic hint

## Global Hotkey
- `Cmd+Shift+O` - Open quick capture from anywhere

## Menu Bar Indicator
- 🟢 Green icon - Backend is connected and healthy
- 🔴 Red icon - Backend is down (check ~/.orbit/backend.log)

## 📊 Database Schema
Orbit uses a normalized SQLite schema with the following tables:
- **inbox_items** - Raw brain dumps before AI processing
- **tasks** - Actionable items (groceries, chores, errands)
- **study_sessions** - LeetCode/interview prep tracking
- **relationship_notes** - Partner preferences and date ideas
- **energy_logs** - Daily energy level tracking
- **ai_conversations** - Debug log for AI prompts/responses

## 🔮 Future Roadmap
- **Cloud Sync** - Optional sync to access Orbit from iPhone
- **Weekly Review Agent** - AI-generated summary of accomplishments
- **Analytics Dashboard** - Visualize productivity trends over time
- **More AI Agents** - Habit tracking, goal setting, journaling
- **Cross-Platform Clients** - iOS, Windows, Web
- **Plugin System** - Allow custom AI agents and integrations

## 📝 License
MIT License - feel free to use this project as inspiration for your own productivity tools!︄

## 🙏 Acknowledgments
Built with:
- [FastAPI](https://fastapi.tiangolo.com/?spm=a2ty_o01.29997173.0.0.6ae0c921qGDpst)
- [SQLAlchemy](https://www.sqlalchemy.org/?spm=a2ty_o01.29997173.0.0.6ae0c921qGDpst)
- [Ollama](https://ollama.com/?spm=a2ty_o01.29997173.0.0.6ae0c921qGDpst)
- [SwiftUI](https://developer.apple.com/xcode/swiftui/?spm=a2ty_o01.29997173.0.0.6ae0c921qGDpst)
