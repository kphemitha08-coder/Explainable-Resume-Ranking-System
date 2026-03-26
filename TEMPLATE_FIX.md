# QUICK FIX - Template Not Found Error

## ❌ Error You're Getting:
```
jinja2.exceptions.TemplateNotFound: index.html
```

## ✅ SOLUTION: Fix Your Folder Structure

Flask needs files in specific folders. Your files are probably all in the same folder, but they need to be organized like this:

### **Correct Folder Structure:**
```
F:\resumepro4\
├── app.py                  ← Python backend
├── requirements.txt        ← Dependencies
├── setup_folders.bat       ← Run this to create folders!
├── templates\              ← HTML files go here
│   └── index.html         ← Move your HTML here
└── static\                 ← CSS and JS go here
    ├── css\
    │   └── style.css      ← Move your CSS here
    └── js\
        └── app.js         ← Move your JS here
```

---

## 🚀 FASTEST FIX (3 Simple Steps):

### **Step 1: Run the Setup Script**

**Option A - Double-click this file:**
```
setup_folders.bat
```

**Option B - Run in PowerShell:**
```powershell
cd F:\resumepro4
.\setup_folders.bat
```

**Option C - Create folders manually in PowerShell:**
```powershell
cd F:\resumepro4
mkdir templates
mkdir static
mkdir static\css
mkdir static\js
```

### **Step 2: Move Your Files**

Move these files to the correct folders:

**Move index.html:**
```powershell
# If index.html is in F:\resumepro4\
move index.html templates\
```

**Move style.css:**
```powershell
# If style.css is in F:\resumepro4\
move style.css static\css\
```

**Move app.js:**
```powershell
# If app.js is in F:\resumepro4\
move app.js static\js\
```

### **Step 3: Run the Application**
```powershell
python app.py
```

Then open: **http://127.0.0.1:5000**

---

## 🔍 Verify Your Setup

Run this command to check your folder structure:
```powershell
tree /F
```

You should see:
```
F:\RESUMEPRO4
│   app.py
│   requirements.txt
│   setup_folders.bat
│
├───static
│   ├───css
│   │       style.css
│   │
│   └───js
│           app.js
│
└───templates
        index.html
```

---

## 📝 Manual File Organization

If the files don't exist yet, here's where to get them:

### **Download/Copy These Files:**

1. **index.html** → Download and save to `F:\resumepro4\templates\index.html`
2. **style.css** → Download and save to `F:\resumepro4\static\css\style.css`
3. **app.js** → Download and save to `F:\resumepro4\static\js\app.js`

### **Quick Check Commands:**

```powershell
# Check if index.html exists in templates
dir templates\index.html

# Check if style.css exists in static\css
dir static\css\style.css

# Check if app.js exists in static\js
dir static\js\app.js
```

Each command should show the file. If you get "File Not Found", that file is missing.

---

## 🐛 Still Getting Errors?

### Error: "No such file or directory: templates"

**Fix:**
```powershell
mkdir templates
mkdir static\css
mkdir static\js
```

### Error: "Cannot find index.html"

**Check if file exists:**
```powershell
dir templates\
```

**If empty, you need to create/copy index.html to that folder**

### Error: "static/css/style.css not found"

**Fix:**
```powershell
# Check if static folders exist
dir static\css\
dir static\js\

# If they don't exist
mkdir static\css
mkdir static\js
```

---

## ✅ Final Checklist

Before running `python app.py`, verify:

- [ ] `templates` folder exists
- [ ] `templates\index.html` exists
- [ ] `static\css` folder exists
- [ ] `static\css\style.css` exists
- [ ] `static\js` folder exists
- [ ] `static\js\app.js` exists
- [ ] `app.py` is in the root folder (F:\resumepro4\)

---

## 🎯 Expected Result

After fixing, you should see:
```
 * Running on http://127.0.0.1:5000
Press CTRL+C to quit
```

**No errors!** Open your browser to `http://127.0.0.1:5000` and you'll see the application.

---

## 💡 Why This Happens

Flask has a specific folder structure:
- **templates/** - Flask looks here for HTML files
- **static/** - Flask looks here for CSS, JS, images, etc.

If files are in the wrong place, Flask can't find them!

---

## 🆘 Need the Files?

If you don't have the files yet, I've provided them in the download. Extract all files and organize them as shown above.

**Correct organization = Working application!** ✅
