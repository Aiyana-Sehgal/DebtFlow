# DebtFlow — Implementation Task List

## Phase 1: Python LangChain & OCR Microservice
- [x] `PythonAI/main.py` — FastAPI with EasyOCR + LangChain (already exists, needs enhancement)
- [x] `PythonAI/requirements.txt` — Python dependencies (already exists)
- [ ] Update `PythonAI/requirements.txt` — add `langchain-core`
- [ ] Update `PythonAI/main.py` — add `/health` endpoint + better error handling

## Phase 2: Swift Models — AI Types
- [ ] `Sources/DebtFlow/Models/AIAnalysis.swift` — Codable structs for the Python API response

## Phase 3: Swift Controller — SubscriptionController
- [ ] `Sources/DebtFlow/Controllers/SubscriptionController.swift` — HTTP handler that:
  - Parses multipart `POST /api/subscriptions/analyze`
  - Forwards image to Python microservice
  - Decodes JSON response
  - Runs `SubscriptionImpactEngine` on extracted data
  - Returns unified JSON to frontend

## Phase 4: Swift HTTPServer Update
- [ ] `Sources/DebtFlow/Interfaces/HTTPServer.swift` — Register new `/api/subscriptions/analyze` route
- [ ] Update endpoint listing in server startup

## Phase 5: Build & Verify
- [ ] `swift build` compiles cleanly
- [ ] Python microservice starts (`python main.py`)
- [ ] Manual curl test against both endpoints
