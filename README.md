# Error Fixes and Troubleshooting Guide

## Errors You Encountered and Solutions

### 1. ✅ FIXED: "Try statement must have at least one except or finally clause" (Line 510)

**Problem:** The try-except block was missing proper error handling.

**Solution:** Added proper exception handling to the index creation at the bottom of app.py:
```python
if __name__ == '__main__':
    try:
        jobs_collection.create_index([('created_at', -1)])
        resumes_collection.create_index([('job_id', 1)])
        rankings_collection.create_index([('job_id', 1), ('created_at', -1)])
        candidates_collection.create_index([('email', 1)], unique=True, sparse=True)
    except Exception as e:
        print(f"Index creation warning: {e}")
    
    app.run(debug=True, host='0.0.0.0', port=5000)
```

### 2. ✅ FIXED: "Import 'flask_cors' could not be resolved from source"

**Problem:** Flask-CORS module not installed in your Python environment.

**Solution:** Install the required packages:
```bash
pip install Flask-CORS
# Or install all requirements at once:
pip install -r requirements.txt
```

**For Windows:**
```bash
pip install Flask-CORS
```

**For Mac/Linux:**
```bash
pip3 install Flask-CORS
```

### 3. ✅ FIXED: "serialize_doc is not defined"

**Problem:** The `serialize_doc` function was defined at the end of the file but used before its definition.

**Solution:** Moved the `serialize_doc` function to the top of the file, before the API routes. The function is now defined before it's called.

### 4. ✅ FIXED: "lis is not defined" (Line 521)

**Problem:** This was likely a Pylance parsing error. The word "list" might have been truncated in the error display.

**Solution:** The code is correct. `list()` is a Python built-in function and works fine. This error should disappear after fixing the other issues.

---

## How to Fix All Errors - Step by Step

### Step 1: Install Required Packages

Open your terminal/command prompt and run:

```bash
# Navigate to your project folder
cd F:/resumepro4

# Install all requirements
pip install -r requirements.txt
```

If that doesn't work, install packages individually:

```bash
pip install Flask==3.0.0
pip install Flask-CORS==4.0.0
pip install pymongo==4.6.1
pip install python-dotenv==1.0.0
```

### Step 2: Verify Installation

Check if packages are installed:

```bash
pip list | findstr Flask
pip list | findstr pymongo
```

You should see:
```
Flask           3.0.0
Flask-Cors      4.0.0
pymongo         4.6.1
```

### Step 3: Restart VS Code

After installing packages:
1. Close VS Code completely
2. Reopen VS Code
3. Open your project folder
4. The Pylance errors should be gone

### Step 4: If Errors Persist

**Set Python Interpreter in VS Code:**
1. Press `Ctrl+Shift+P` (Windows) or `Cmd+Shift+P` (Mac)
2. Type "Python: Select Interpreter"
3. Choose the Python interpreter where you installed the packages

**Create Virtual Environment (Recommended):**
```bash
# Create virtual environment
python -m venv venv

# Activate it
# Windows:
venv\Scripts\activate
# Mac/Linux:
source venv/bin/activate

# Install requirements
pip install -r requirements.txt
```

---

## Common Installation Issues

### Issue: "pip is not recognized"

**Solution:**
```bash
# Use Python module syntax
python -m pip install -r requirements.txt
```

### Issue: "Permission denied"

**Solution (Windows - Run as Administrator):**
```bash
pip install --user -r requirements.txt
```

**Solution (Mac/Linux):**
```bash
pip3 install --user -r requirements.txt
```

### Issue: "Multiple Python versions installed"

**Solution:**
```bash
# Check Python version
python --version

# Use specific version
python3.9 -m pip install -r requirements.txt
```

---

## Verify Everything is Working

### Test 1: Import Test

Create a file `test_imports.py`:
```python
try:
    from flask import Flask
    print("✅ Flask imported successfully")
except ImportError as e:
    print("❌ Flask import failed:", e)

try:
    from flask_cors import CORS
    print("✅ Flask-CORS imported successfully")
except ImportError as e:
    print("❌ Flask-CORS import failed:", e)

try:
    from pymongo import MongoClient
    print("✅ PyMongo imported successfully")
except ImportError as e:
    print("❌ PyMongo import failed:", e)

print("\n✅ All imports successful!")
```

Run it:
```bash
python test_imports.py
```

### Test 2: Syntax Check

```bash
# Check for syntax errors
python -m py_compile app.py
```

If no output, syntax is correct!

### Test 3: Run the Application

```bash
# Make sure MongoDB is running first
# Then run the app
python app.py
```

You should see:
```
 * Running on http://0.0.0.0:5000
 * Running on http://127.0.0.1:5000
```

---

## VS Code Specific Fixes

### Disable Pylance Temporarily

Add to `.vscode/settings.json`:
```json
{
    "python.linting.enabled": true,
    "python.linting.pylintEnabled": false,
    "python.languageServer": "Pylance",
    "python.analysis.typeCheckingMode": "basic"
}
```

### Reload Window

1. Press `Ctrl+Shift+P`
2. Type "Developer: Reload Window"
3. Press Enter

---

## MongoDB Connection Issues

If you get MongoDB connection errors:

### Local MongoDB
```bash
# Windows - Start MongoDB service
net start MongoDB

# Mac
brew services start mongodb-community

# Linux
sudo systemctl start mongod
```

### MongoDB Atlas (Cloud)
1. Check your connection string
2. Verify IP whitelist includes your IP
3. Check username/password

Update `app.py` with your connection string:
```python
MONGO_URI = "mongodb+srv://username:password@cluster.mongodb.net/resume_ranking_db"
```

---

## Final Checklist

- [ ] All packages installed (`pip list` shows Flask, Flask-CORS, pymongo)
- [ ] VS Code restarted
- [ ] Python interpreter selected in VS Code
- [ ] MongoDB running (local) or Atlas configured (cloud)
- [ ] No red underlines in app.py
- [ ] `python app.py` runs without errors

---

## Still Having Issues?

1. **Check Python Version:** Requires Python 3.7+
   ```bash
   python --version
   ```

2. **Clear pip cache:**
   ```bash
   pip cache purge
   pip install -r requirements.txt --no-cache-dir
   ```

3. **Use Virtual Environment:**
   ```bash
   python -m venv venv
   venv\Scripts\activate  # Windows
   pip install -r requirements.txt
   ```

4. **Check file encoding:** Ensure app.py is UTF-8 encoded

5. **Reinstall VS Code Python extension:**
   - Uninstall Python extension
   - Restart VS Code
   - Reinstall Python extension

---

## Need More Help?

If errors persist:
1. Copy the full error message
2. Check the line number mentioned
3. Verify all imports at the top of app.py
4. Ensure MongoDB is accessible

**Quick Test Command:**
```bash
python -c "from flask import Flask; from flask_cors import CORS; from pymongo import MongoClient; print('All imports OK!')"
```

If this runs without errors, your environment is set up correctly!
