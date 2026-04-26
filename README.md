# DebtFlow — AI-Powered Debt Payoff Calculator

A Swift command-line and HTTP server application for calculating debt payoff schedules using avalanche and snowball strategies, now with AI-powered subscription analysis.

## Features

### Core Debt Analysis
- **Avalanche Strategy**: Pay highest interest rate debts first to minimize total interest paid.
- **Snowball Strategy**: Pay smallest balance debts first for psychological motivation.
- **Momentum Strategy**: Combines quick wins with long-term savings.
- **CLI Mode**: Interactive input for debts, extra payments, and strategy selection.
- **Life Cost Messages**: Contextual messages framing interest paid in real-world terms.

### AI-Powered Subscription Analysis
- **OCR Integration**: Extract subscription information from screenshots using EasyOCR
- **Multi-Model AI Analysis**: Concurrent analysis using 3 different financial personas:
  - Conservative Financial Planner (cost-cutting focus)
  - Growth & Utility Strategist (value optimization)
  - Balanced Financial Advisor (pragmatic approach)
- **Smart Synthesis**: AI synthesizes recommendations from all perspectives
- **Impact Calculator**: Quantifies how subscriptions delay debt payoff

## Requirements

### Swift Backend
- Swift 5.9+
- Windows (with WinSDK for networking)

### Python AI Microservice
- Python 3.8+
- Ollama with `llama3.1` model installed
- See `PythonAI/requirements.txt` for Python dependencies

## Building

```bash
swift build
```

## Running

### CLI Mode

```bash
swift run DebtFlow cli
```

Follow the prompts to enter your debts, extra monthly payment, and strategy.

### HTTP Server Mode

```bash
swift run DebtFlow
```

Starts server on `http://localhost:8080`.

## API Usage

### Calculate Single Strategy

```powershell
$body = @{
  debts = @(
    @{ name="Credit Card"; balance=5000; annualInterestRate=22.9; minimumPayment=150 },
    @{ name="Car Loan"; balance=8000; annualInterestRate=7.5; minimumPayment=200 }
  )
  extraMonthlyPayment = 200
  strategy = "avalanche"
} | ConvertTo-Json -Depth 5

Invoke-RestMethod -Uri http://localhost:8080/calculate -Method POST -Body $body -ContentType "application/json"
```

### Compare Strategies

```powershell
$body = @{
  debts = @(
    @{ name="Credit Card"; balance=5000; annualInterestRate=22.9; minimumPayment=150 },
    @{ name="Car Loan"; balance=8000; annualInterestRate=7.5; minimumPayment=200 }
  )
  extraMonthlyPayment = 200
  strategy = "avalanche"  # ignored in compare
} | ConvertTo-Json -Depth 5

Invoke-RestMethod -Uri http://localhost:8080/compare -Method POST -Body $body -ContentType "application/json"
```

### AI Subscription Analysis

```powershell
# Upload subscription screenshot for AI analysis
Invoke-RestMethod -Uri http://localhost:8080/api/subscriptions/analyze -Method POST -InFile "screenshot.jpg" -ContentType "multipart/form-data"
```

### Status Check

```powershell
Invoke-RestMethod -Uri http://localhost:8080/ -Method GET
```

## Setup & Installation

### 1. Install Ollama and Download Model

```bash
# Install Ollama (https://ollama.ai)
ollama pull llama3.1
```

### 2. Setup Python AI Microservice

```bash
cd PythonAI
pip install -r requirements.txt
python main.py
# Runs on http://127.0.0.1:8000
```

### 3. Start Swift Backend

```bash
# In separate terminal
swift run DebtFlow
# Runs on http://localhost:8080
```

## Testing

```bash
# Swift tests
swift test

# Python AI service health check
curl http://localhost:8000/health
```

## Project Structure

### Swift Backend
- `Sources/DebtFlow/main.swift`: Entry point and CLI logic
- `Sources/DebtFlow/Models/`: Data models including AI response types
- `Sources/DebtFlow/Controllers/`: HTTP handlers including SubscriptionController
- `Sources/DebtFlow/Engine/`: Calculation engines (Payoff, Insight, etc.)
- `Sources/DebtFlow/Interfaces/`: HTTP server and CLI interfaces
- `Tests/DebtFlowTests/`: Unit tests

### Python AI Microservice
- `PythonAI/main.py`: FastAPI server with OCR + LangChain integration
- `PythonAI/requirements.txt`: Python dependencies

## Architecture

The system uses a **hybrid Swift-to-Python microservice architecture**:

1. **Swift Backend** (Windows): Handles HTTP requests, multipart file uploads
2. **Python Microservice** (Port 8000): OCR extraction + 3-model LangChain analysis  
3. **Integration Flow**: Swift → Python OCR → AI Analysis → Swift Processing → Unified Response

## Notes

- **Zero External Dependencies** for Swift backend (uses only standard library and WinSDK)
- **AI Integration** requires Python microservice running on port 8000
- **Concurrent Processing**: 3 AI models run in parallel for comprehensive analysis
- **Smart Fallbacks**: Graceful degradation when AI service unavailable
- **Cross-Platform Ready**: REST APIs enable future SwiftUI Mac app integration