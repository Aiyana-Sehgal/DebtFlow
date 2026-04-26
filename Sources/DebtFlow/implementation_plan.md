# Subscription OCR & AI Insights Integration Plan

This plan details the implementation of a hybrid architecture to analyze subscription screenshots using OCR and LangChain/Ollama, while adhering to the strict constraint of having the main Backend written in Swift on Windows.

## Problem Context
You need the Swift backend running on Windows to handle image processing (OCR) and orchestrate an advanced AI workflow using LangChain across 3 different local Ollama models. 
Because LangChain is natively a Python/JS framework, and performing OCR purely in Swift on Windows is extremely challenging without native Apple Vision APIs, the optimal solution is a **Swift-to-Python Local Microservice Architecture**.

## User Review Required

> [!IMPORTANT]
> **Model Selection for the 3 Models**
> The plan proposes using `llama3.1`, `mistral`, and `phi3` as the 3 default Ollama models. Please confirm if you have these downloaded (`ollama pull <model>`) or if you prefer different models.
> 
> **OCR Dependency**
> The plan proposes `easyocr` because it is lightweight on Windows (it doesn't require installing Tesseract C++ binaries globally). It relies purely on Python and PyTorch. Please confirm if this is acceptable.

## Proposed Changes

### 1. The Python LangChain & OCR Microservice

We will create a lightweight Python microservice using FastAPI. This service lives alongside your Swift backend but handles the AI heavy lifting.

#### [NEW] `C:\Users\Aiyana\DebtFlow\PythonAI\main.py`
A FastAPI server that:
- Receives an image file from the Swift backend.
- Uses `easyocr` to extract text from the screenshot (subscriptions and upcoming payments).
- Uses `langchain` with `langchain_community.llms.ollama` to concurrently query 3 different models with the OCR text.
- Example Prompt: *"Based on this extracted subscription text, identify the models of payment, frequency, and cost."*
- Uses a final LangChain "Synthesizer" step where one model compares the 3 outputs to evaluate the user's "feasibility" and give final suggestions.
- Returns structured JSON: `{"extracted_text": "...", "model_1": "...", "model_2": "...", "model_3": "...", "final_suggestions": "..."}`

#### [NEW] `C:\Users\Aiyana\DebtFlow\PythonAI\requirements.txt`
Contains the lightweight dependencies:
- `fastapi`, `uvicorn`, `easyocr`, `langchain`, `langchain-community`

---

### 2. The Swift Backend (Windows)

We will modify your existing `DebtFlow` Swift package to act as the True Backend that your future Mac SwiftUI app will talk to.

#### [MODIFY] `C:\Users\Aiyana\DebtFlow\Package.swift`
- Add `Vapor` as a dependency. Vapor is a robust Swift server framework that compiles successfully on Windows and provides native REST capabilities (routing, multipart file uploads).

#### [NEW] `C:\Users\Aiyana\DebtFlow\Sources\DebtFlow\Controllers\SubscriptionController.swift`
- Exposes a `POST /api/subscriptions/analyze` endpoint.
- Accepts `multipart/form-data` containing the user's screenshot.
- Acts as a proxy: It forwards the image to the local Python microservice (`http://127.0.0.1:8000/analyze`).
- Receives the JSON result, decodes it into a Swift Struct.
- Evaluates the impact using your existing `SubscriptionImpactEngine.swift`.
- Returns the final structured response to the SwiftUI frontend.

#### [MODIFY] `C:\Users\Aiyana\DebtFlow\Sources\DebtFlow\main.swift`
- Initializes the Vapor application, registers the `SubscriptionController` routes, and starts the Swift HTTP Server on Windows.

## Open Questions

> [!WARNING]
> **Vapor Framework Acceptance**
> Does your Swift restriction allow the use of `Vapor` for handling the HTTP server, or were you planning on writing bare socket connections? Vapor is the standard and recommended way to build Swift APIs for cross-platform (Mac/Windows/Linux).
>
> **Python Environment**
> Do you have Python and `pip` configured in your Windows environment to run the microservice? I noticed you have `anaconda` in your root directory, so I assume yes.

## Verification Plan

### Automated/Manual Verification
1.  **Python API Test**: Start the FastAPI Python service, send a mock screenshot via `cURL`, and verify OCR extraction + JSON response from the 3 Ollama models.
2.  **Swift API Test**: Build the Swift Vapor project on Windows (`swift build`), run the executable. Use Postman or an HTML form to upload a screenshot to the Swift endpoint and ensure the Swift backend correctly proxies, decodes, and returns the data.
3.  **Cross-Platform Readiness**: By using REST APIs and returning strictly typed JSON from the Swift backend, the SwiftUI app on the Mac will only need to make a standard `URLSession.shared.upload` call, ensuring 100% decoupling and seamless portability to the Mac demo later.
