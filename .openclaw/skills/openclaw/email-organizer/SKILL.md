---
name: email-organizer
description: "Email Organizer - Ultimate Edition: Historical records, continuous optimization, gets smarter with use"
metadata:
  emoji: 📧
  requires:
    bins:
      - himalaya
---

# Email Organizer - Ultimate Edition v2.0

**Historical Records + Continuous Optimization + Gets Smarter with Use**

## Core Features

- 🧠 **Machine Learning** - Continuously learns from classified emails
- 📊 **Historical Records** - Saves every run history
- 📈 **Cumulative Statistics** - Tracks long-term classification performance
- 🔄 **Continuous Optimization** - Gets more accurate over time
- 🎯 **100% Coverage** - No emails left unclassified

## Data Persistence

All data is saved in the `data/` directory:

| File | Description |
|------|-------------|
| `state.json` | Execution state (resume support) |
| `patterns.json` | Learning data (classification patterns) |
| `history.json` | Run history records |
| `stats.json` | Cumulative statistics |
| `feedback.json` | User correction feedback |

## Usage

```bash
# Standard execution (learn + classify)
node organize.js

# Learn only from classified emails
node organize.js --learn

# Preview mode
node organize.js --dry-run

# Resume interrupted task
node organize.js --continue

# Restart fresh
node organize.js --reset

# View history
node organize.js --history

# View statistics
node organize.js --stats

# Custom parameters
node organize.js --batch-size 50 --max-batches 20
```

## Continuous Optimization

### 1. Automatic Learning
Automatically learns from classified emails on each run:
- Feature word extraction (TF-IDF)
- Sender statistics
- Classification rule generation

### 2. Historical Records
Automatically saves each run:
- Number of emails processed
- Classification accuracy
- Category distribution
- Timestamp

### 3. Feedback Learning
When users manually adjust classifications:
- Records correction patterns
- Reduces misclassification weights
- Increases correct classification weights

### 4. Gets Smarter Over Time
```
Run 1: Basic rule classification
Run 2: Learns from Run 1 results
Run 3: Learns from Run 2 results
...
Run N: Accumulates N-1 runs of experience, increasingly accurate
```

## Optimization Tips

### First Time Use
```bash
node organize.js --dry-run    # Preview
node organize.js              # Execute
```

### Regular Use (Monthly)
```bash
node organize.js              # Auto-learns history, continuous optimization
```

### Check Results
```bash
node organize.js --history    # View accuracy trends
node organize.js --stats      # View cumulative effects
```

### After Manual Corrections
After moving emails to correct folders:
```bash
node organize.js --learn      # Re-learn, apply corrections
```

## Example Output

```
🤖 Email Organizer - Ultimate Edition v2.0
==========================================
Source: INBOX
Batch: 100 emails x 999 batches
Mode: Execute
Features: Historical records + Continuous optimization + Gets smarter

🧠 Learning from classified emails...
✅ Learning complete: 12 categories, 156 rules, version: 5
Data version: 5
Historical accuracy: 87.3%

📥 Processing "INBOX" emails...

📦 Batch 1...
  Read 100 emails
  Classification results:
    Weekly Reports: 33 emails (92%)
    MathPro: 24 emails (88%)
    Invoices [NEW]: 14 emails (95%)
  Create: Invoices
  Moving emails...
  ✅ Complete

📊 This Run Report
==================
Processed: 300, Success: 300, Failed: 0
Accuracy: 91.7% (275/300)

Category Distribution:
  Weekly Reports: 150 emails (50.0%)
  MathPro: 60 emails (20.0%)
  ...

📈 Cumulative Statistics
========================
Total runs: 5
Total processed: 1500 emails

✅ Complete!

💡 Tips:
  --history View history
  --stats View statistics
```

## View History

```bash
$ node organize.js --history

📚 Run History
==============
Total runs: 10

Recent 5:
  1. 2026/3/12 10:00 - 100 emails, 75.0% accuracy
  2. 2026/3/12 11:00 - 200 emails, 82.5% accuracy
  3. 2026/3/12 12:00 - 150 emails, 86.7% accuracy
  4. 2026/3/12 13:00 - 300 emails, 89.3% accuracy
  5. 2026/3/12 14:00 - 300 emails, 91.7% accuracy
```

## View Statistics

```bash
$ node organize.js --stats

📊 Cumulative Statistics
========================
First run: 2026/3/12 10:00
Last run: 2026/3/12 14:00
Total runs: 10
Total processed: 1500 emails
Total classified: 1500 emails

Category Distribution:
  Weekly Reports: 750 emails
  MathPro: 300 emails
  Invoices: 150 emails
  ...
```

## Version Evolution

- **v1.0**: Basic classification
- **v2.0**: Added historical records and continuous optimization

**Configure once, benefit forever, gets smarter with use!**
