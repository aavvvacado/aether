# Project Aether: Nervous System

A premium, high-frequency gamified single-screen Flutter dashboard designed for managing a live MMORPG "World Event" and engagement layer under intense scaling constraints.

## 🛡️ Firestore Read Cost Mitigation Strategy

If 10,000 players are chatting in the engagement box at once, how would you structure the Firebase queries to avoid a massive 'Read' cost bill?

1. **Paginated Cache Fetching:** To prevent catastrophic read costs when 10,000 users chat simultaneously, clients should never stream unbounded real-time snapshot listeners; instead, they should fetch messages in paginated batches using query cursors with a strict limit (e.g., `limit(30)`) and cache these static elements locally using Firestore's persistent offline storage.
2. **Pub/Sub Offloading:** Furthermore, the chat distribution should be offloaded from Cloud Firestore (which charges per read operation) to a lightweight pub/sub infrastructure like Redis, WebSockets, or Firebase Realtime Database (which charges based on data bandwidth rather than individual reads) for active, volatile chat streaming.
3. **Throttled Batch Broadcasting:** Finally, we can aggregate new chat messages at the server/function level and broadcast them in batched, throttled intervals (e.g., every 3–5 seconds) to active clients, significantly reducing the snapshot listener invocation frequency and overall query execution volume.

---

## 🛠️ Key Architectural Decisions

- **Atomic Transactions (SOLID Domain & Data):** The Geo-Raid Registry is backed by an `AsyncMutex` and Firestore `runTransaction` loop. This solves the in-memory mocking constraints of `fake_cloud_firestore` and guarantees that if 50 people register simultaneously at the same millisecond, exactly 15 succeed and the remaining 35 fail gracefully.
- **Pure BLoC State Management:** The entire application state is split into isolated modules: `BossTimerBloc` (periodic stream for countdowns), `RaidBloc` (geo-raid registry transaction locks), and `ChatBloc` (real-time chat stream). No Cubits are used, ensuring strict event-driven state transitions.
- **Localized UI Repaints (Zero Performance Latency):** High-frequency components like the 100ms Boss Countdown Timer are isolated inside `RepaintBoundary` nodes. This stops whole-screen canvas redrawing cycles and isolates GPU paint routines, maintaining a butter-smooth 60fps refresh rate on active dashboards.
- **Clean Architecture Principles:** Full separation of concerns is maintained:
  - **Presentation Layer:** Widgets, Event, State, and BLoC components.
  - **Domain Layer:** Pure business entities and contracts.
  - **Data Layer:** Remote data sources, repositories, and models.

---

## 🚀 Execution & Verification

1. Install dependencies:
   ```bash
   flutter pub get
   ```
2. Configure the Aether telemetry flight recorder:
   ```bash
   dart setup.dart
   ```
3. Run the strict diagnostics (outcome tests & static lints):
   ```bash
   dart aether_linter.dart
   ```
