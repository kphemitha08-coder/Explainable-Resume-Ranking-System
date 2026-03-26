# Setup Guide - Resume Ranking System

## Complete Installation Guide

### Prerequisites Check

Before starting, verify you have:
- [ ] Python 3.7+ installed
- [ ] pip package manager
- [ ] MongoDB installed or MongoDB Atlas account
- [ ] Git (optional, for cloning)
- [ ] Text editor or IDE

## Step-by-Step Installation

### Step 1: Install Python

#### Windows
1. Download Python from https://www.python.org/downloads/
2. Run installer
3. **Important:** Check "Add Python to PATH"
4. Verify installation:
```bash
python --version
```

#### macOS
```bash
# Using Homebrew
brew install python3

# Verify
python3 --version
```

#### Linux (Ubuntu/Debian)
```bash
sudo apt update
sudo apt install python3 python3-pip
python3 --version
```

### Step 2: Install MongoDB

#### Option A: Local MongoDB

**Windows:**
1. Download MongoDB Community Server from https://www.mongodb.com/try/download/community
2. Run installer (choose "Complete" setup)
3. Install as Windows Service
4. MongoDB Compass will be installed (GUI tool)
5. Start MongoDB:
```bash
net start MongoDB
```

**macOS:**
```bash
# Install using Homebrew
brew tap mongodb/brew
brew install mongodb-community@7.0

# Start MongoDB
brew services start mongodb-community@7.0

# Verify it's running
brew services list
```

**Linux (Ubuntu):**
```bash
# Import MongoDB public GPG key
wget -qO - https://www.mongodb.org/static/pgp/server-7.0.asc | sudo apt-key add -

# Create list file
echo "deb [ arch=amd64,arm64 ] https://repo.mongodb.org/apt/ubuntu jammy/mongodb-org/7.0 multiverse" | sudo tee /etc/apt/sources.list.d/mongodb-org-7.0.list

# Update package database
sudo apt-get update

# Install MongoDB
sudo apt-get install -y mongodb-org

# Start MongoDB
sudo systemctl start mongod

# Enable on boot
sudo systemctl enable mongod

# Check status
sudo systemctl status mongod
```

#### Option B: MongoDB Atlas (Cloud - Recommended for Beginners)

1. Go to https://www.mongodb.com/cloud/atlas
2. Click "Try Free"
3. Create account (can use Google/GitHub)
4. Create a FREE cluster:
   - Choose "Shared" (Free tier)
   - Select cloud provider and region
   - Cluster Name: ResumeRanking
   - Click "Create Cluster"
5. Create Database User:
   - Go to "Database Access"
   - Click "Add New Database User"
   - Choose "Password" authentication
   - Username: admin
   - Password: (generate or create strong password)
   - User Privileges: "Atlas admin"
   - Click "Add User"
6. Whitelist Your IP:
   - Go to "Network Access"
   - Click "Add IP Address"
   - Click "Allow Access from Anywhere" (0.0.0.0/0)
   - Confirm
7. Get Connection String:
   - Go to "Database" → "Connect"
   - Choose "Connect your application"
   - Copy connection string
   - Replace <password> with your actual password

### Step 3: Download/Setup Project

#### Option A: Download ZIP
1. Download project ZIP file
2. Extract to desired location
3. Open terminal/command prompt in project folder

#### Option B: Git Clone (if using Git)
```bash
git clone <repository-url>
cd resume-ranking-system
```

### Step 4: Install Python Dependencies

```bash
# Navigate to project directory
cd resume-ranking-system

# Install dependencies
pip install -r requirements.txt

# Or on some systems:
pip3 install -r requirements.txt
```

If you get permission errors on Linux/Mac:
```bash
pip install --user -r requirements.txt
```

### Step 5: Configure Environment (Optional but Recommended)

Create a `.env` file in the project root:

**For Local MongoDB:**
```env
MONGO_URI=mongodb://localhost:27017/
FLASK_ENV=development
FLASK_DEBUG=True
PORT=5000
```

**For MongoDB Atlas:**
```env
MONGO_URI=mongodb+srv://admin:YOUR_PASSWORD@resumeranking.xxxxx.mongodb.net/resume_ranking_db?retryWrites=true&w=majority
FLASK_ENV=development
FLASK_DEBUG=True
PORT=5000
```

### Step 6: Test MongoDB Connection

Create a test file `test_mongo.py`:
```python
from pymongo import MongoClient
import os

# For local MongoDB
uri = "mongodb://localhost:27017/"

# For MongoDB Atlas (uncomment and use your connection string)
# uri = "mongodb+srv://admin:password@cluster.mongodb.net/"

try:
    client = MongoClient(uri)
    # Ping the server
    client.admin.command('ping')
    print("✅ MongoDB connection successful!")
    print("Databases:", client.list_database_names())
except Exception as e:
    print("❌ MongoDB connection failed!")
    print("Error:", str(e))
```

Run the test:
```bash
python test_mongo.py
```

### Step 7: Run the Application

```bash
python app.py
```

You should see:
```
 * Running on http://0.0.0.0:5000
 * Running on http://127.0.0.1:5000
```

### Step 8: Access the Application

1. Open your web browser
2. Go to: `http://localhost:5000`
3. You should see the Resume Ranking System interface

## Verification Checklist

- [ ] Python is installed (`python --version`)
- [ ] MongoDB is running (check with `mongod --version` or Atlas dashboard)
- [ ] Dependencies are installed (`pip list | grep Flask`)
- [ ] Application starts without errors
- [ ] Browser shows the application interface
- [ ] Can create a test job
- [ ] Can upload a test resume

## Common Issues and Solutions

### Issue 1: "Module not found: flask"
```bash
# Solution: Install dependencies
pip install -r requirements.txt
```

### Issue 2: "Connection refused: MongoDB"
```bash
# Check if MongoDB is running

# Local MongoDB:
# Windows:
net start MongoDB

# Mac:
brew services start mongodb-community

# Linux:
sudo systemctl start mongod

# MongoDB Atlas: Check your connection string and network access settings
```

### Issue 3: "Port 5000 is already in use"
```bash
# Option 1: Find and kill the process
# Mac/Linux:
lsof -i :5000
kill -9 <PID>

# Windows:
netstat -ano | findstr :5000
taskkill /PID <PID> /F

# Option 2: Change port in app.py
# Edit the last line to: app.run(debug=True, host='0.0.0.0', port=5001)
```

### Issue 4: "Access denied" with MongoDB
- Check MongoDB username and password
- Verify IP whitelist in Atlas
- Ensure connection string is correct

### Issue 5: Browser shows blank page
- Check browser console (F12) for errors
- Verify all static files are in correct directories
- Clear browser cache
- Try different browser

### Issue 6: CORS errors
- Flask-CORS should be installed
- Check if CORS is enabled in app.py
- Verify API requests are going to correct URL

## Testing the Application

### Test 1: Create a Job
1. Click "Create New Job"
2. Fill in:
   - Title: "Python Developer"
   - Required Skills: python, django, sql
   - Min Experience: 3
   - Required Education: bachelor
3. Click "Create Job"
4. Should see success message

### Test 2: Upload Resume
```
John Doe
john@example.com

Experience: 5 years in software development

Skills: Python, Django, PostgreSQL, Git, Docker

Education: Bachelor of Computer Science

Work History:
Senior Developer at TechCorp (2019-Present)
- Led development of web applications
- Improved performance by 40%
```

1. Go to "Resumes" tab
2. Select the job you created
3. Paste above resume
4. Click "Upload Resume"
5. Should see parsed information

### Test 3: Rank Resumes
1. Go to "Rankings" tab
2. Select your job
3. Click "Rank Resumes"
4. Should see ranking results with scores

## Next Steps

After successful setup:
1. Explore the interface
2. Create multiple jobs
3. Upload several resumes
4. Experiment with different scoring weights
5. Review the API documentation
6. Customize the application for your needs

## Getting Help

If you encounter issues:
1. Check this guide's troubleshooting section
2. Verify all prerequisites are met
3. Check MongoDB connection separately
4. Review Flask application logs
5. Check browser console for frontend errors

## Development Tips

### Hot Reload
Flask has auto-reload enabled in debug mode. Changes to Python files will restart the server automatically.

### MongoDB GUI Tools
- MongoDB Compass (free, official)
- Studio 3T (free tier available)
- Robo 3T (free and open source)

### Browser DevTools
Press F12 to open developer tools:
- Console: See JavaScript errors
- Network: Monitor API requests
- Application: Check local storage

### Testing API Endpoints
Use tools like:
- Postman
- Insomnia
- curl (command line)
- Browser DevTools Network tab

## Production Deployment

For production deployment, consider:
1. Use production MongoDB instance (Atlas recommended)
2. Set FLASK_ENV=production
3. Use proper WSGI server (gunicorn)
4. Set up nginx as reverse proxy
5. Enable HTTPS
6. Use environment variables for secrets
7. Implement proper logging
8. Add rate limiting
9. Set up monitoring
10. Implement backups

---

**Setup Complete!** 🎉

You should now have a fully functional Resume Ranking System running locally.
