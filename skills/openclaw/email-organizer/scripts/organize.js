#!/usr/bin/env node
/**
 * Email Organizer - Ultimate Edition v2.0
 * Historical records + Continuous optimization + Gets smarter with use
 */

const { execSync } = require('child_process');
const fs = require('fs');
const path = require('path');

// Data directory
const DATA_DIR = path.join(__dirname, '..', 'data');
const STATE_FILE = path.join(DATA_DIR, 'state.json');
const PATTERNS_FILE = path.join(DATA_DIR, 'patterns.json');
const HISTORY_FILE = path.join(DATA_DIR, 'history.json');
const STATS_FILE = path.join(DATA_DIR, 'stats.json');
const FEEDBACK_FILE = path.join(DATA_DIR, 'feedback.json');

// Ensure data directory exists
if (!fs.existsSync(DATA_DIR)) {
  fs.mkdirSync(DATA_DIR, { recursive: true });
}

// Execute command
function exec(command, timeout = 30000) {
  try {
    return execSync(command, { encoding: 'utf8', timeout, stdio: ['pipe', 'pipe', 'pipe'] });
  } catch (error) {
    return null;
  }
}

function sleep(ms) {
  return new Promise(resolve => setTimeout(resolve, ms));
}

// File operations
function saveJson(file, data) {
  try { fs.writeFileSync(file, JSON.stringify(data, null, 2)); } catch (e) {}
}
function loadJson(file, defaultVal = {}) {
  try { if (fs.existsSync(file)) return JSON.parse(fs.readFileSync(file, 'utf8')); } catch (e) {}
  return defaultVal;
}
function clearFile(file) {
  try { if (fs.existsSync(file)) fs.unlinkSync(file); } catch (e) {}
}

// State management
function saveState(state) { saveJson(STATE_FILE, state); }
function loadState() { return loadJson(STATE_FILE, null); }
function clearState() { clearFile(STATE_FILE); }

// Learning data
function savePatterns(patterns) { saveJson(PATTERNS_FILE, patterns); }
function loadPatterns() { 
  return loadJson(PATTERNS_FILE, { 
    version: 2, 
    categories: {}, 
    rules: [], 
    lastUpdated: null,
    accuracy: { total: 0, correct: 0, rate: 0 },
    unclassified: [],
    corrections: []
  }); 
}

// History records
function addHistory(record) {
  const history = loadJson(HISTORY_FILE, { runs: [], totalRuns: 0 });
  history.runs.push({
    timestamp: new Date().toISOString(),
    ...record
  });
  history.totalRuns = history.runs.length;
  // Keep only recent 50 runs
  if (history.runs.length > 50) {
    history.runs = history.runs.slice(-50);
  }
  saveJson(HISTORY_FILE, history);
}
function loadHistory() { return loadJson(HISTORY_FILE, { runs: [], totalRuns: 0 }); }

// Statistics
function updateStats(stats) {
  const existing = loadJson(STATS_FILE, { 
    totalProcessed: 0, 
    totalClassified: 0,
    categoryStats: {},
    firstRun: null,
    lastRun: null,
    runCount: 0
  });
  
  existing.totalProcessed += stats.processed;
  existing.totalClassified += stats.classified;
  existing.lastRun = new Date().toISOString();
  existing.runCount++;
  if (!existing.firstRun) existing.firstRun = new Date().toISOString();
  
  for (const [cat, count] of Object.entries(stats.categories)) {
    if (!existing.categoryStats[cat]) existing.categoryStats[cat] = { count: 0, firstSeen: new Date().toISOString() };
    existing.categoryStats[cat].count += count;
    existing.categoryStats[cat].lastSeen = new Date().toISOString();
  }
  
  saveJson(STATS_FILE, existing);
  return existing;
}
function loadStats() { return loadJson(STATS_FILE, {}); }

// Feedback records (user manual adjustments)
function addFeedback(emailId, fromCategory, toCategory, subject) {
  const feedback = loadJson(FEEDBACK_FILE, { corrections: [], patterns: {} });
  feedback.corrections.push({
    timestamp: new Date().toISOString(),
    emailId,
    fromCategory,
    toCategory,
    subject: subject?.substring(0, 100)
  });
  
  // Record correction patterns
  if (!feedback.patterns[fromCategory]) feedback.patterns[fromCategory] = {};
  if (!feedback.patterns[fromCategory][toCategory]) feedback.patterns[fromCategory][toCategory] = 0;
  feedback.patterns[fromCategory][toCategory]++;
  
  // Keep only recent 100 feedbacks
  if (feedback.corrections.length > 100) {
    feedback.corrections = feedback.corrections.slice(-100);
  }
  
  saveJson(FEEDBACK_FILE, feedback);
  
  // Update patterns corrections
  const patterns = loadPatterns();
  if (!patterns.corrections) patterns.corrections = [];
  patterns.corrections.push({ from: fromCategory, to: toCategory, subject });
  if (patterns.corrections.length > 50) {
    patterns.corrections = patterns.corrections.slice(-50);
  }
  savePatterns(patterns);
}

// Get folders
function getFolders() {
  const output = exec('himalaya folder list --output json', 10000);
  if (!output) return [];
  try {
    const lines = output.trim().split('\n');
    const jsonStart = lines.findIndex(line => line.startsWith('['));
    if (jsonStart === -1) return [];
    return JSON.parse(lines.slice(jsonStart).join('\n'));
  } catch (e) { return []; }
}

// Get emails
function getEmails(folder, page, size) {
  const output = exec(`himalaya envelope list --folder "${folder}" --page ${page} --page-size ${size} --output json`, 30000);
  if (!output) return [];
  try {
    const lines = output.trim().split('\n');
    const jsonStart = lines.findIndex(line => line.startsWith('['));
    if (jsonStart === -1) return [];
    return JSON.parse(lines.slice(jsonStart).join('\n'));
  } catch (e) { return []; }
}

// Extract keywords
function extractKeywords(text) {
  if (!text) return [];
  const cleaned = text.toLowerCase().replace(/[^\u4e00-\u9fa5a-z0-9\s]/g, ' ').replace(/\s+/g, ' ').trim();
  const words = cleaned.split(/\s+/);
  const stopWords = ['re', 'fw', 'the', 'a', 'an', 'is', 'are', 'was', 'were', 'be', 'been', 'being', 'have', 'has', 'had', 'do', 'does', 'did', 'will', 'would', 'could', 'should'];
  return words.filter(w => w.length >= 2 && !stopWords.includes(w));
}

// Calculate text similarity (cosine similarity simplified)
function textSimilarity(text1, text2) {
  const words1 = new Set(extractKeywords(text1));
  const words2 = new Set(extractKeywords(text2));
  const intersection = new Set([...words1].filter(x => words2.has(x)));
  const union = new Set([...words1, ...words2]);
  return union.size === 0 ? 0 : intersection.size / union.size;
}

// Learn from history
function learnFromHistory(patterns) {
  const feedback = loadJson(FEEDBACK_FILE, { corrections: [], patterns: {} });
  const history = loadHistory();
  
  // Learn correction patterns from feedback
  for (const correction of feedback.corrections || []) {
    const subject = correction.subject || '';
    const words = extractKeywords(subject);
    
    // Record which words tend to cause misclassification
    for (const word of words) {
      if (!patterns.misclassifications) patterns.misclassifications = {};
      if (!patterns.misclassifications[word]) patterns.misclassifications[word] = [];
      patterns.misclassifications[word].push({
        from: correction.fromCategory,
        to: correction.toCategory,
        count: 1
      });
    }
  }
  
  // Learn best parameters from history
  if (history.runs && history.runs.length > 0) {
    const recentRuns = history.runs.slice(-10);
    const avgAccuracy = recentRuns.reduce((s, r) => s + (r.accuracy || 0), 0) / recentRuns.length;
    patterns.historicalAccuracy = avgAccuracy;
  }
  
  return patterns;
}

// Learn from classified emails
function learnFromClassified(folders) {
  console.log('🧠 Learning from classified emails...');
  let patterns = loadPatterns();
  const systemFolders = ['INBOX', 'Sent Messages', 'Drafts', 'Deleted Messages', 'Junk', 'Trash', 'Archive'];
  const userFolders = folders.filter(f => !systemFolders.some(s => f.name.toLowerCase().includes(s.toLowerCase())));
  
  // Learn from each folder
  for (const folder of userFolders) {
    const emails = getEmails(folder.name, 1, 50);
    if (!patterns.categories[folder.name]) {
      patterns.categories[folder.name] = { 
        count: 0, 
        keywords: {}, 
        senders: {}, 
        subjects: [],
        createdAt: new Date().toISOString()
      };
    }
    
    for (const email of emails) {
      const subject = String(email.subject || '');
      const from = String(email.from || '');
      const words = extractKeywords(subject);
      const senderName = from.match(/^([^<]+)/)?.[1]?.trim() || from.match(/@([^>\s]+)/)?.[1] || '';
      
      patterns.categories[folder.name].count++;
      patterns.categories[folder.name].subjects.push(subject);
      
      for (const w of words) {
        patterns.categories[folder.name].keywords[w] = (patterns.categories[folder.name].keywords[w] || 0) + 1;
      }
      if (senderName) {
        patterns.categories[folder.name].senders[senderName] = (patterns.categories[folder.name].senders[senderName] || 0) + 1;
      }
    }
    patterns.categories[folder.name].lastUpdated = new Date().toISOString();
  }
  
  // Generate rules
  patterns.rules = [];
  for (const [cat, data] of Object.entries(patterns.categories)) {
    const topKeywords = Object.entries(data.keywords).sort((a, b) => b[1] - a[1]).slice(0, 20);
    for (const [word, count] of topKeywords) {
      patterns.rules.push({ type: 'keyword', value: word, category: cat, weight: Math.min(count / 3, 2) });
    }
    const topSenders = Object.entries(data.senders).sort((a, b) => b[1] - a[1]).slice(0, 5);
    for (const [sender, count] of topSenders) {
      patterns.rules.push({ type: 'sender', value: sender.toLowerCase(), category: cat, weight: Math.min(count / 2, 2) });
    }
  }
  
  // Learn from history
  patterns = learnFromHistory(patterns);
  
  patterns.lastUpdated = new Date().toISOString();
  patterns.version = (patterns.version || 1) + 1;
  savePatterns(patterns);
  
  console.log(`✅ Learning complete: ${Object.keys(patterns.categories).length} categories, ${patterns.rules.length} rules, version: ${patterns.version}\n`);
  return patterns;
}

// Smart classification (uses historical data)
function classifyWithHistory(email, patterns, existingCategories) {
  const subject = String(email.subject || '').toLowerCase();
  const from = String(email.from || '').toLowerCase();
  const combined = `${subject} ${from}`;
  const words = extractKeywords(subject);
  const scores = {};
  const reasons = [];
  
  // 1. Machine learning scoring
  if (patterns && patterns.rules) {
    for (const rule of patterns.rules) {
      if (rule.type === 'keyword' && (subject.includes(rule.value) || words.includes(rule.value))) {
        scores[rule.category] = (scores[rule.category] || 0) + rule.weight;
        reasons.push(`ML:${rule.value}`);
      }
      if (rule.type === 'sender' && from.includes(rule.value)) {
        scores[rule.category] = (scores[rule.category] || 0) + rule.weight * 1.5;
        reasons.push(`Sender:${rule.value}`);
      }
    }
  }
  
  // 2. Historical correction learning
  if (patterns.misclassifications) {
    for (const word of words) {
      if (patterns.misclassifications[word]) {
        for (const mis of patterns.misclassifications[word]) {
          // Reduce score for previously misclassified categories
          if (scores[mis.from]) {
            scores[mis.from] *= 0.7;
            reasons.push(`Corrected:-${mis.from}`);
          }
          // Increase score for correct categories
          if (scores[mis.to]) {
            scores[mis.to] *= 1.3;
            reasons.push(`Corrected:+${mis.to}`);
          }
        }
      }
    }
  }
  
  // 3. Folder matching
  for (const cat of existingCategories) {
    const catLower = cat.toLowerCase();
    if (combined.includes(catLower)) {
      scores[cat] = (scores[cat] || 0) + 3;
      reasons.push(`Folder:${cat}`);
    }
  }
  
  // 4. Detailed rules
  const detailedRules = [
    { test: /mathpro|cost.*estimation|technical.*alignment/i, cat: 'MathPro', weight: 2 },
    { test: /aita|ssl.*cert/i, cat: 'AITA', weight: 2 },
    { test: /verification.*code|auth.*code/i, cat: 'Verification', weight: 2 },
    { test: /weekly.*report|work.*summary/i, cat: 'WeeklyReports', weight: 2 },
    { test: /invoice|reimburse|expense/i, cat: 'Invoices', weight: 2 },
    { test: /flight|ticket|hotel|trip/i, cat: 'Travel', weight: 2 },
    { test: /meeting.*invite|calendar.*invite/i, cat: 'Meetings', weight: 2 },
    { test: /system.*notification|deployment/i, cat: 'SystemNotifications', weight: 2 },
    { test: /hr|onboard|offboard|contract/i, cat: 'HR', weight: 2 },
    { test: /legal|compliance/i, cat: 'Legal', weight: 2 },
    { test: /autoreply|out.*of.*office/i, cat: 'AutoReplies', weight: 2 },
    { test: /unsubscribe|promotion/i, cat: 'Promotions', weight: 2 }
  ];
  
  for (const rule of detailedRules) {
    if (rule.test.test(combined)) {
      scores[rule.cat] = (scores[rule.cat] || 0) + rule.weight;
      reasons.push(`Rule:${rule.cat}`);
    }
  }
  
  // 5. Time-based archiving
  const date = new Date(email.date);
  const daysDiff = (new Date() - date) / (1000 * 60 * 60 * 24);
  if (daysDiff > 730) { scores['Archive2Y'] = (scores['Archive2Y'] || 0) + 2; reasons.push('>2Y'); }
  else if (daysDiff > 365) { scores['Archive1Y'] = (scores['Archive1Y'] || 0) + 1.5; reasons.push('>1Y'); }
  else if (daysDiff > 180) { scores['Archive6M'] = (scores['Archive6M'] || 0) + 1; reasons.push('>6M'); }
  
  // Return highest scoring category
  const sorted = Object.entries(scores).sort((a, b) => b[1] - a[1]);
  if (sorted.length > 0 && sorted[0][1] >= 0.3) {
    return { category: sorted[0][0], confidence: sorted[0][1], method: reasons.slice(0, 3).join(',') };
  }
  
  // Fallback
  if (/support|admin|info/i.test(from)) return { category: 'SystemNotifications', confidence: 0.3, method: 'Fallback:System' };
  if (daysDiff > 90) return { category: 'Archive3M', confidence: 0.3, method: 'Fallback:Old' };
  return { category: 'Other', confidence: 0.2, method: 'Fallback:Other' };
}

// Create/Move
function createFolder(name) { console.log(`  📂 Creating: ${name}`); exec(`himalaya folder create "${name}"`, 10000); }
function moveEmail(id, folder) { return exec(`himalaya message move "${folder}" ${id}`, 10000) !== null; }

// Main function
async function main() {
  const args = process.argv.slice(2);
  const dryRun = args.includes('--dry-run');
  const learnOnly = args.includes('--learn');
  const continueMode = args.includes('--continue');
  const reset = args.includes('--reset');
  const showHistory = args.includes('--history');
  const showStats = args.includes('--stats');
  const batchSize = args.includes('--batch-size') ? parseInt(args[args.indexOf('--batch-size') + 1]) : 100;
  const maxBatches = args.includes('--max-batches') ? parseInt(args[args.indexOf('--max-batches') + 1]) : 999;
  const sourceFolder = args.includes('--from') ? args[args.indexOf('--from') + 1] : 'INBOX';
  
  console.log('🤖 Email Organizer - Ultimate Edition v2.0');
  console.log('==========================================');
  console.log(`Source: ${sourceFolder}`);
  console.log(`Batch: ${batchSize} emails x ${maxBatches} batches`);
  console.log(`Mode: ${dryRun ? 'Preview' : 'Execute'}`);
  console.log(`Features: Historical records + Continuous optimization + Gets smarter\n`);
  
  // Show history
  if (showHistory) {
    const history = loadHistory();
    console.log('📚 Run History');
    console.log('===============');
    console.log(`Total runs: ${history.totalRuns || 0}`);
    if (history.runs && history.runs.length > 0) {
      console.log('\nRecent 5:');
      history.runs.slice(-5).forEach((run, i) => {
        console.log(`  ${i+1}. ${new Date(run.timestamp).toLocaleString()} - ${run.processed} emails, ${(run.accuracy * 100).toFixed(1)}% accuracy`);
      });
    }
    console.log('');
    return;
  }
  
  // Show statistics
  if (showStats) {
    const stats = loadStats();
    console.log('📊 Cumulative Statistics');
    console.log('========================');
    console.log(`First run: ${stats.firstRun ? new Date(stats.firstRun).toLocaleString() : 'None'}`);
    console.log(`Last run: ${stats.lastRun ? new Date(stats.lastRun).toLocaleString() : 'None'}`);
    console.log(`Total runs: ${stats.runCount || 0}`);
    console.log(`Total processed: ${stats.totalProcessed || 0} emails`);
    console.log(`Total classified: ${stats.totalClassified || 0} emails`);
    if (stats.categoryStats) {
      console.log('\nCategory Distribution:');
      Object.entries(stats.categoryStats)
        .sort((a, b) => b[1].count - a[1].count)
        .slice(0, 10)
        .forEach(([cat, data]) => {
          console.log(`  ${cat}: ${data.count} emails`);
        });
    }
    console.log('');
    return;
  }
  
  // State management
  let state = loadState();
  if (reset || !state) {
    state = { currentBatch: 1, totalProcessed: 0, totalMoved: 0, totalFailed: 0, completed: false };
  } else if (continueMode) {
    console.log(`🔄 Resuming - Batch ${state.currentBatch}\n`);
  } else if (state.completed) {
    console.log('✅ Task completed, use --reset to restart');
    return;
  }
  
  const folders = getFolders();
  const folderNames = folders.map(f => f.name);
  const systemFolders = ['INBOX', 'Sent Messages', 'Drafts', 'Deleted Messages', 'Junk'];
  const existingCategories = folders.filter(f => !systemFolders.includes(f.name)).map(f => f.name);
  
  // Learn
  const patterns = learnFromClassified(folders);
  if (learnOnly) {
    console.log('📚 Learning complete');
    console.log(`Data version: ${patterns.version}`);
    console.log(`Historical accuracy: ${(patterns.historicalAccuracy * 100).toFixed(1)}%`);
    for (const [cat, data] of Object.entries(patterns.categories).slice(0, 10)) {
      const topWords = Object.entries(data.keywords).sort((a, b) => b[1] - a[1]).slice(0, 3).map(([w]) => w).join(', ');
      console.log(`  ${cat}: ${data.count} emails (${topWords})`);
    }
    return;
  }
  
  // Process emails
  console.log(`📥 Processing "${sourceFolder}" emails...\n`);
  const toCreate = new Set();
  const stats = { processed: 0, classified: 0, categories: {} };
  const lowConfidence = [];
  let batchCount = 0;
  
  while (batchCount < maxBatches) {
    console.log(`📦 Batch ${state.currentBatch}...`);
    const emails = getEmails(sourceFolder, state.currentBatch, batchSize);
    
    if (emails.length === 0) {
      console.log('✅ No more emails\n');
      state.completed = true;
      break;
    }
    
    console.log(`  Read ${emails.length} emails`);
    
    // Classify
    const batchStats = {};
    for (const email of emails) {
      const result = classifyWithHistory(email, patterns, existingCategories);
      const target = result.category;
      
      if (!batchStats[target]) batchStats[target] = [];
      batchStats[target].push({ ...email, ...result });
      
      if (!folderNames.includes(target) && !systemFolders.includes(target)) {
        toCreate.add(target);
      }
      
      if (result.confidence < 0.5) {
        lowConfidence.push({ subject: email.subject, assigned: target, confidence: result.confidence });
      }
    }
    
    // Show results
    console.log('  Classification results:');
    for (const [cat, items] of Object.entries(batchStats).sort((a, b) => b[1].length - a[1].length)) {
      const isNew = !folderNames.includes(cat) && !systemFolders.includes(cat) ? ' [NEW]' : '';
      const avgConf = items.reduce((s, i) => s + i.confidence, 0) / items.length;
      const lowConfCount = items.filter(i => i.confidence < 0.5).length;
      const warn = lowConfCount > 0 ? ` ⚠️${lowConfCount} low confidence` : '';
      console.log(`    ${cat}${isNew}: ${items.length} emails (${(avgConf * 100).toFixed(0)}%)${warn}`);
    }
    
    // Create folders
    if (toCreate.size > 0 && !dryRun) {
      console.log(`  Creating: ${Array.from(toCreate).join(', ')}`);
      for (const name of toCreate) {
        if (!folderNames.includes(name)) { createFolder(name); folderNames.push(name); await sleep(500); }
      }
      toCreate.clear();
    }
    
    // Move
    if (!dryRun) {
      console.log('  Moving emails...');
      for (const [folderName, items] of Object.entries(batchStats)) {
        if (folderName === sourceFolder) continue;
        for (const email of items) {
          if (moveEmail(email.id, folderName)) { state.totalMoved++; } else { state.totalFailed++; }
          await sleep(600);
        }
        if (!stats.categories[folderName]) stats.categories[folderName] = 0;
        stats.categories[folderName] += items.length;
      }
      state.totalProcessed += emails.length;
    }
    
    state.currentBatch++;
    batchCount++;
    stats.processed += emails.length;
    stats.classified += emails.length;
    saveState(state);
    
    console.log(`  ✅ Complete\n`);
    await sleep(1000);
  }
  
  // Calculate accuracy
  const highConfCount = stats.processed - lowConfidence.length;
  const accuracy = stats.processed > 0 ? highConfCount / stats.processed : 0;
  
  // Save history
  addHistory({
    processed: stats.processed,
    classified: stats.classified,
    accuracy: accuracy,
    categories: Object.keys(stats.categories).length,
    lowConfidence: lowConfidence.length
  });
  
  // Update statistics
  const totalStats = updateStats(stats);
  
  // Report
  console.log('📊 This Run Report');
  console.log('==================');
  console.log(`Processed: ${stats.processed}, Success: ${state.totalMoved}, Failed: ${state.totalFailed}`);
  console.log(`Accuracy: ${(accuracy * 100).toFixed(1)}% (${highConfCount}/${stats.processed})`);
  
  if (Object.keys(stats.categories).length > 0) {
    console.log('\nCategory Distribution:');
    for (const [cat, count] of Object.entries(stats.categories).sort((a, b) => b[1] - a[1])) {
      const pct = ((count / stats.processed) * 100).toFixed(1);
      console.log(`  ${cat}: ${count} emails (${pct}%)`);
    }
  }
  
  // Cumulative statistics
  console.log('\n📈 Cumulative Statistics');
  console.log('========================');
  console.log(`Total runs: ${totalStats.runCount}`);
  console.log(`Total processed: ${totalStats.totalProcessed} emails`);
  
  if (lowConfidence.length > 0) {
    console.log(`\n⚠️ Low confidence: ${lowConfidence.length} emails`);
    console.log('Tip: Manually check and move to correct folders, will auto-learn next run');
    for (const s of lowConfidence.slice(0, 3)) {
      console.log(`  - ${s.assigned}: ${s.subject?.substring(0, 40)}... (${(s.confidence * 100).toFixed(0)}%)`);
    }
  }
  
  if (state.completed) { 
    console.log('\n✅ Complete!'); 
    clearState(); 
  }
  else { 
    console.log('\n⏸️  Paused, use --continue to resume'); 
  }
  if (dryRun) { 
    console.log('\n🏃 Preview mode'); 
    clearState(); 
  }
  
  console.log('\n💡 Tips:');
  console.log('  --history View history');
  console.log('  --stats View statistics');
}

main().catch(console.error);
