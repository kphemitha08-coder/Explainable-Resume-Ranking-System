# 🎯 Explainable Resume Ranking System

## Project Overview

A comprehensive **Explainable Resume Ranking System** that uses AI-powered analysis to rank candidates with complete transparency and detailed explanations for every score.

---

## 🌟 Key Feature: Explainability

Unlike traditional "black box" AI systems, this system provides:

✅ **Transparent Scoring** - See exactly how each score is calculated  
✅ **Detailed Breakdowns** - 5 separate scoring criteria explained  
✅ **Skill Gap Analysis** - Know precisely what's matched and missing  
✅ **Actionable Recommendations** - Clear guidance for improvement  
✅ **Visual Explanations** - Charts, progress bars, and color-coded results  

---

## 📊 Explainable Scoring System

### **Multi-Criteria Evaluation (100%)**

1. **Skills Match (35%)**
   - Required skills: 70% of skills score
   - Preferred skills: 30% of skills score
   - **Explanation:** Shows matched vs missing skills with color coding

2. **Experience (25%)**
   - Full credit for meeting minimum
   - Bonus up to 20% for exceeding requirements
   - **Explanation:** Compares years against requirement

3. **Education (15%)**
   - 100% for preferred level
   - 80% for required level
   - Partial credit for close matches
   - **Explanation:** States level and requirement clearly

4. **Keywords (15%)**
   - Job description alignment
   - Industry terminology matching
   - **Explanation:** Shows keyword match percentage

5. **Achievements (10%)**
   - Quantifiable accomplishments
   - Metrics and results-driven content
   - **Explanation:** Highlights impactful achievements

### **Why Each Score Matters**

Every candidate receives:
- ✅ Overall score (0-100)
- ✅ Component breakdown with percentages
- ✅ Written explanations for each criterion
- ✅ List of matched skills (green tags)
- ✅ List of missing skills (gray tags)
- ✅ Specific recommendations for improvement
- ✅ Visual progress bars for each category

---

## 🎨 Transparent UI Design

### **Ranking Results Display**

```
┌─────────────────────────────────────────────┐
│  🥇 #1  Sarah Johnson     Score: 87/100    │
├─────────────────────────────────────────────┤
│  Score Breakdown:                           │
│  ████████████████░░ 95% Skills Match        │
│  ████████████████░░ 90% Experience          │
│  ████████████░░░░░░ 80% Education           │
│  ██████████████░░░░ 75% Keywords            │
│  █████████████████░ 85% Achievements        │
├─────────────────────────────────────────────┤
│  Detailed Analysis:                         │
│  Skills: Excellent match! 4 required + 2    │
│          preferred skills matched.          │
│  Experience: 8 years (exceeds 5 year req)   │
│  Education: Master's meets requirement      │
├─────────────────────────────────────────────┤
│  ✅ Matched: python, django, sql, git       │
│  ⭐ Preferred: aws, docker                  │
│  ❌ Missing: None                           │
└─────────────────────────────────────────────┘
```

---

## 🔍 How Explainability Works

### **Example: Skills Scoring**

**Input:**
- Job requires: python, django, sql, git
- Job prefers: aws, docker, kubernetes
- Candidate has: python, django, sql, git, aws, docker

**Calculation:**
1. Required match: 4/4 = 100%
2. Preferred match: 2/3 = 67%
3. Total: (100% × 0.7) + (67% × 0.3) = 90%

**Explanation Shown to User:**
> "Excellent skills match! Matched 4 required skills and 2 preferred skills."

**Visual Display:**
- ✅ Green tags for: python, django, sql, git (required)
- ⭐ Green tags for: aws, docker (preferred)
- ❌ Gray tag for: kubernetes (missing preferred)

---

## 💡 Use Cases for Explainability

### **For HR Recruiters:**
- Justify hiring decisions to management
- Explain why candidate A ranked higher than B
- Identify specific skill gaps to address
- Make data-driven, defensible decisions

### **For Hiring Managers:**
- Understand candidate strengths/weaknesses
- Prioritize which skills to assess in interview
- Make informed decisions with clear reasoning
- Compare candidates objectively

### **For Candidates (Transparency):**
- Understand why they were/weren't selected
- Know exactly which skills to develop
- Get specific, actionable feedback
- See objective evaluation criteria

### **For Compliance/Auditing:**
- Document decision-making process
- Show objective, bias-free evaluation
- Provide audit trail for hiring decisions
- Demonstrate fair assessment practices

---

## 🎯 What Makes It "Explainable"

### **Traditional AI Systems:**
❌ "This candidate scored 87/100"  
❌ No explanation of why  
❌ Black box decision-making  
❌ No actionable insights  

### **Our Explainable System:**
✅ "87/100 because:"  
✅ - 95% skills match (4/4 required, 2/3 preferred)  
✅ - 90% experience (8 years vs 5 required)  
✅ - 80% education (meets requirement)  
✅ - 75% keywords (strong alignment)  
✅ - 85% achievements (quantifiable results)  
✅ **Missing:** kubernetes (can train)  
✅ **Recommendation:** Strong hire, train on K8s  

---

## 📚 Documentation Included

1. **START_HERE.md** - Quick start guide
2. **README.md** - Complete documentation
3. **SETUP_GUIDE.md** - Detailed installation
4. **ERROR_FIXES.md** - Troubleshooting
5. **TEMPLATE_FIX.md** - Common fixes

---

## 🚀 Technology Stack

- **Backend:** Python Flask with RESTful API
- **Database:** MongoDB (cloud or local)
- **Frontend:** Modern HTML5/CSS3/JavaScript
- **Design:** Professional Navy & Emerald theme
- **Architecture:** Explainable AI principles

---

## ✨ Why Choose This System?

1. **Transparency** - Every decision is explained
2. **Fairness** - Objective, criteria-based evaluation
3. **Actionable** - Clear recommendations provided
4. **Professional** - Production-ready code
5. **Customizable** - Adjust weights to your needs
6. **Educational** - Learn how AI ranking works
7. **Compliant** - Audit-friendly decision trail

---

## 📦 What's in the ZIP

- Complete source code (app.py)
- Professional UI (HTML/CSS/JS)
- MongoDB integration
- Setup scripts
- Full documentation
- Error solutions
- Ready to deploy

---

## 🎓 Perfect For

- HR departments
- Recruitment agencies
- Hiring managers
- Talent acquisition teams
- Educational institutions
- Research projects
- Learning AI systems

---

## 🌐 Getting Started

1. Extract ZIP
2. Read START_HERE.md
3. Install dependencies
4. Run python app.py
5. Open http://localhost:5000
6. Create jobs, upload resumes, see explanations!

---

**Version:** 1.0  
**Type:** Explainable AI System  
**License:** Educational/Demo  
**Updated:** February 2026

---

**Remember:** The "Explainable" part is what makes this special - every score comes with a clear, understandable reason! 🎯
