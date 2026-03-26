# 🚀 Explainable Resume Ranking System - Quick Start Guide

## 📦 What's Inside This ZIP

This ZIP contains a complete, production-ready Explainable Resume Ranking System with:
- ✅ Flask Backend (Python)
- ✅ MongoDB Database Integration
- ✅ Modern Web Interface (HTML/CSS/JavaScript)
- ✅ Professional Design System
- ✅ Complete Documentation

---

## ⚡ QUICK START (3 Steps to Run)

### **Step 1: Extract the ZIP**
Extract all files to a folder, e.g., `C:\Projects\explainable-resume-ranking`

Your folder structure will look like:
```
explainable-resume-ranking\
├── app.py                    # Flask backend
├── requirements.txt          # Python dependencies
├── START_HERE.md            # This file
├── README.md                # Full documentation
├── setup_folders.bat        # Auto-setup script
│
├── templates\               # HTML files
│   └── index.html
│
└── static\                  # CSS & JavaScript
    ├── css\
    │   └── style.css
    └── js\
        └── app.js
```

### **Step 2: Install Dependencies**

Open Command Prompt or PowerShell in the project folder and run:

```bash
pip install -r requirements.txt
```

This installs:
- Flask (Web framework)
- Flask-CORS (Cross-origin support)
- PyMongo (MongoDB driver)

### **Step 3: Run the Application**

**First, make sure MongoDB is running** (see MongoDB Setup below)

Then run:
```bash
python app.py
```

You should see:
```
 * Running on http://127.0.0.1:5000
```

**Open your browser:** http://127.0.0.1:5000

---

## 🗄️ MongoDB Setup

You need MongoDB running. Choose one option:

### **Option A: MongoDB Atlas (Cloud - Recommended for Beginners)** ⭐

1. Go to https://www.mongodb.com/cloud/atlas
2. Create a FREE account
3. Create a FREE cluster (M0 tier)
4. Create database user (username/password)
5. Whitelist IP: 0.0.0.0/0 (allow from anywhere)
6. Get connection string
7. Update `app.py` line 18:
   ```python
   MONGO_URI = "mongodb+srv://username:password@cluster.mongodb.net/resume_ranking_db"
   ```

### **Option B: Local MongoDB**

**Windows:**
```bash
# Download from: https://www.mongodb.com/try/download/community
# Install and start service
net start MongoDB
```

**Mac:**
```bash
brew install mongodb-community
brew services start mongodb-community
```

**Linux:**
```bash
sudo systemctl start mongod
```

---

## 🎯 How to Use the Application

### **1. Create a Job**
- Click "Create New Job"
- Enter job title (e.g., "Senior Python Developer")
- Add required skills (comma-separated): python, django, sql
- Set minimum years of experience: 5
- Choose required education level
- Save

### **2. Upload Resumes**
- Go to "Resumes" tab
- Select a job from dropdown
- Paste resume text (or type/copy from document)
- Click "Upload Resume"
- System automatically extracts:
  - Name, email, skills
  - Years of experience
  - Education level
  - Achievements

### **3. Rank Candidates**
- Go to "Rankings" tab
- Select the job to rank
- (Optional) Adjust scoring weights
- Click "Rank Resumes"
- View ranked results with:
  - Overall scores
  - Detailed breakdowns
  - Matched/missing skills
  - Explanations

### **4. View Candidates**
- Go to "Candidates" tab
- Browse all candidates in database

---

## 📁 Project Files Explained

| File | Description |
|------|-------------|
| `app.py` | Flask backend with all API endpoints |
| `templates/index.html` | Main application interface |
| `static/css/style.css` | Professional styling |
| `static/js/app.js` | Frontend JavaScript logic |
| `requirements.txt` | Python packages needed |
| `README.md` | Complete documentation |
| `SETUP_GUIDE.md` | Detailed installation guide |
| `ERROR_FIXES.md` | Common error solutions |
| `TEMPLATE_FIX.md` | Template error solutions |

---

## 🔧 Common Issues & Fixes

### ❌ "Module not found: flask_cors"
```bash
pip install Flask-CORS
```

### ❌ "Template not found: index.html"
Make sure `index.html` is in the `templates` folder!

### ❌ "MongoDB connection failed"
- **Local:** Check if MongoDB service is running
- **Atlas:** Verify connection string and IP whitelist

### ❌ "Port 5000 already in use"
Change port in `app.py` (last line):
```python
app.run(debug=True, host='0.0.0.0', port=5001)
```

### ❌ "Cannot connect to MongoDB"
For MongoDB Atlas, your connection string should look like:
```
mongodb+srv://username:password@cluster.xxxxx.mongodb.net/resume_ranking_db
```

---

## 🎨 Features

### **Multi-Criteria Scoring**
- Skills Match (35%)
- Experience (25%)
- Education (15%)
- Keywords (15%)
- Achievements (10%)

### **Explainable AI**
- Detailed score breakdowns
- Matched/missing skills
- Specific recommendations
- Clear explanations for each score

### **Professional UI**
- Modern Navy & Emerald design
- Responsive (works on mobile)
- Interactive charts
- Real-time statistics
- Toast notifications

### **Database Features**
- Job posting management
- Resume storage
- Ranking history
- Candidate database
- Indexed queries for speed

---

## 🚀 Next Steps

After running successfully:

1. **Read the Documentation**
   - `README.md` - Complete guide
   - `SETUP_GUIDE.md` - Detailed setup

2. **Customize the System**
   - Modify scoring weights
   - Adjust color scheme in CSS
   - Add new features

3. **Deploy to Production**
   - Use Gunicorn (WSGI server)
   - Deploy to Heroku/AWS
   - Use MongoDB Atlas
   - Enable HTTPS

---

## 📊 Tech Stack

- **Backend:** Python 3.7+, Flask
- **Database:** MongoDB
- **Frontend:** HTML5, CSS3, Vanilla JavaScript
- **Design:** Custom CSS with Inter font
- **Architecture:** RESTful API

---

## 🆘 Need Help?

1. Check `ERROR_FIXES.md` for common issues
2. Check `TEMPLATE_FIX.md` for template errors
3. Read `SETUP_GUIDE.md` for detailed setup
4. Verify folder structure matches above

---

## ✅ Verification Checklist

Before asking for help, verify:

- [ ] Python 3.7+ installed (`python --version`)
- [ ] All packages installed (`pip list | findstr Flask`)
- [ ] MongoDB running (local or Atlas configured)
- [ ] Correct folder structure (use `tree /F`)
- [ ] `index.html` in `templates\` folder
- [ ] `style.css` in `static\css\` folder
- [ ] `app.js` in `static\js\` folder

---

## 🎓 Learning Resources

- **Flask:** https://flask.palletsprojects.com/
- **MongoDB:** https://docs.mongodb.com/
- **Python:** https://docs.python.org/3/

---

## 📝 License

This project is for educational purposes.

---

## 🎉 You're Ready!

1. Install dependencies: `pip install -r requirements.txt`
2. Set up MongoDB (Atlas or local)
3. Run: `python app.py`
4. Open: http://127.0.0.1:5000

**Enjoy your Explainable Resume Ranking System!** 🚀

---

**Version:** 1.0  
**Last Updated:** February 2026  
**Built with:** Flask + MongoDB + Modern Web Technologies
