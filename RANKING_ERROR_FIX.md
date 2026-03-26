"""
Flask Backend for Explainable Resume Ranking System
Handles API endpoints, resume processing, file uploads, MongoDB storage,
login/auth, PDF export, dashboard analytics, and bulk upload
"""

from flask import Flask, request, jsonify, render_template, send_from_directory, session, redirect, url_for, make_response
from flask_cors import CORS
from pymongo import MongoClient
from bson import ObjectId
from datetime import datetime
from werkzeug.utils import secure_filename
from werkzeug.security import generate_password_hash, check_password_hash
from functools import wraps
import os
import re
from typing import Dict, List, Tuple, Set
from dataclasses import dataclass, asdict
import json
import zipfile
import tempfile

# File processing imports
import PyPDF2
import docx
import io

# PDF generation
from reportlab.lib.pagesizes import A4
from reportlab.lib import colors
from reportlab.lib.styles import getSampleStyleSheet, ParagraphStyle
from reportlab.lib.units import inch, cm
from reportlab.platypus import SimpleDocTemplate, Paragraph, Spacer, Table, TableStyle, HRFlowable
from reportlab.lib.enums import TA_CENTER, TA_LEFT, TA_RIGHT

app = Flask(__name__, static_folder='static', template_folder='templates')
app.secret_key = os.environ.get('SECRET_KEY', 'errs-secret-key-change-in-production-2026')
CORS(app, supports_credentials=True)

# File Upload Configuration
UPLOAD_FOLDER = 'uploads'
ALLOWED_EXTENSIONS = {'pdf', 'docx', 'doc', 'txt'}
MAX_FILE_SIZE = 16 * 1024 * 1024

app.config['UPLOAD_FOLDER'] = UPLOAD_FOLDER
app.config['MAX_CONTENT_LENGTH'] = MAX_FILE_SIZE

if not os.path.exists(UPLOAD_FOLDER):
    os.makedirs(UPLOAD_FOLDER)

# MongoDB Configuration
MONGO_URI = os.environ.get('MONGO_URI', 'mongodb://localhost:27017/')
client = MongoClient(MONGO_URI)
db = client['resume_ranking_db']

# Collections
jobs_collection       = db['jobs']
resumes_collection    = db['resumes']
rankings_collection   = db['rankings']
candidates_collection = db['candidates']
users_collection      = db['users']

# ── Seed default admin on first run ──────────────────────────
def seed_admin():
    if users_collection.count_documents({}) == 0:
        users_collection.insert_one({
            'username': 'admin',
            'password': generate_password_hash('admin123'),
            'role': 'admin',
            'created_at': datetime.utcnow()
        })
        print("✅ Default admin created  →  username: admin  password: admin123")

seed_admin()

# ── Auth decorator ────────────────────────────────────────────
def login_required(f):
    @wraps(f)
    def decorated(*args, **kwargs):
        if 'user' not in session:
            return jsonify({'success': False, 'error': 'Unauthorized', 'redirect': '/login'}), 401
        return f(*args, **kwargs)
    return decorated

def admin_required(f):
    @wraps(f)
    def decorated(*args, **kwargs):
        if 'user' not in session:
            return jsonify({'success': False, 'error': 'Unauthorized'}), 401
        if session['user'].get('role') != 'admin':
            return jsonify({'success': False, 'error': 'Admin access required'}), 403
        return f(*args, **kwargs)
    return decorated


@dataclass
class ScoringWeights:
    """Configurable weights for different scoring criteria"""
    skills_match: float = 0.35
    experience: float = 0.25
    education: float = 0.15
    keywords: float = 0.15
    achievements: float = 0.10


class ResumeParser:
    """Parse resume text and extract key information"""
    
    EDUCATION_LEVELS = {
        'phd': 5, 'ph.d': 5, 'doctorate': 5,
        'masters': 4, 'master': 4, 'mba': 4, 'ms': 4, 'ma': 4,
        'bachelor': 3, 'bachelors': 3, 'bs': 3, 'ba': 3, 'bsc': 3,
        'associate': 2, 'diploma': 2,
        'high school': 1, 'highschool': 1
    }
    
    def __init__(self):
        self.skill_patterns = [
            r'\b(?:skills?|technologies|tech stack|expertise):\s*(.+?)(?:\n\n|\Z)',
            r'\b(?:technical skills?):\s*(.+?)(?:\n\n|\Z)'
        ]
        
    def parse(self, resume_text: str) -> Dict:
        """Parse resume and extract structured information"""
        resume_lower = resume_text.lower()
        
        return {
            'name': self._extract_name(resume_text),
            'email': self._extract_email(resume_text),
            'skills': list(self._extract_skills(resume_text)),
            'experience_years': self._extract_experience_years(resume_lower),
            'education': self._extract_education(resume_lower),
            'keywords': list(self._extract_keywords(resume_lower)),
            'achievements': self._extract_achievements(resume_text),
            'full_text': resume_text
        }
    
    def _extract_name(self, text: str) -> str:
        """Extract candidate name from resume"""
        lines = text.strip().split('\n')
        for line in lines[:3]:
            line = line.strip()
            if line and len(line.split()) <= 4 and len(line) < 50:
                if not any(keyword in line.lower() for keyword in 
                          ['email', 'phone', 'address', 'linkedin']):
                    return line
        return "Unknown Candidate"
    
    def _extract_email(self, text: str) -> str:
        """Extract email address"""
        email_pattern = r'\b[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Z|a-z]{2,}\b'
        match = re.search(email_pattern, text)
        return match.group(0) if match else ""
    
    def _extract_skills(self, text: str) -> Set[str]:
        """Extract skills from resume"""
        skills = set()
        
        # Try pattern-based extraction
        for pattern in self.skill_patterns:
            matches = re.finditer(pattern, text, re.IGNORECASE | re.DOTALL)
            for match in matches:
                skill_text = match.group(1)
                skill_list = re.split(r'[,;•\n]', skill_text)
                for skill in skill_list:
                    skill = skill.strip().lower()
                    if skill and len(skill) > 1:
                        skills.add(skill)
        
        # Common tech skills extraction
        common_skills = [
            'python', 'java', 'javascript', 'c++', 'c#', 'ruby', 'go', 'rust',
            'sql', 'nosql', 'mongodb', 'postgresql', 'mysql',
            'react', 'angular', 'vue', 'node.js', 'django', 'flask',
            'aws', 'azure', 'gcp', 'docker', 'kubernetes',
            'machine learning', 'deep learning', 'ai', 'nlp',
            'git', 'agile', 'scrum', 'ci/cd', 'jenkins',
            'html', 'css', 'typescript', 'rest api', 'graphql'
        ]
        
        text_lower = text.lower()
        for skill in common_skills:
            if skill in text_lower:
                skills.add(skill)
        
        return skills
    
    def _extract_experience_years(self, text: str) -> float:
        """Extract total years of experience"""
        patterns = [
            r'(\d+(?:\.\d+)?)\+?\s*years?\s+(?:of\s+)?experience',
            r'experience[:\s]+(\d+(?:\.\d+)?)\+?\s*years?'
        ]
        
        max_years = 0.0
        for pattern in patterns:
            matches = re.findall(pattern, text)
            for match in matches:
                years = float(match)
                max_years = max(max_years, years)
        
        date_pattern = r'(?:19|20)\d{2}\s*[-–]\s*(?:(?:19|20)\d{2}|present|current)'
        date_ranges = re.findall(date_pattern, text, re.IGNORECASE)
        
        total_from_dates = 0.0
        for range_str in date_ranges:
            years = self._parse_date_range(range_str)
            total_from_dates += years
        
        return max(max_years, total_from_dates)
    
    def _parse_date_range(self, range_str: str) -> float:
        """Parse a date range and return duration in years"""
        parts = re.split(r'[-–]', range_str)
        if len(parts) == 2:
            start = re.search(r'(\d{4})', parts[0])
            end = re.search(r'(\d{4})', parts[1])
            
            if start:
                start_year = int(start.group(1))
                if end:
                    end_year = int(end.group(1))
                elif 'present' in parts[1].lower() or 'current' in parts[1].lower():
                    end_year = 2025
                else:
                    return 0
                
                return max(0, end_year - start_year)
        return 0
    
    def _extract_education(self, text: str) -> str:
        """Extract highest education level"""
        highest_level = 0
        highest_degree = "Not specified"
        
        for degree, level in self.EDUCATION_LEVELS.items():
            if degree in text:
                if level > highest_level:
                    highest_level = level
                    highest_degree = degree.title()
        
        return highest_degree
    
    def _extract_keywords(self, text: str) -> Set[str]:
        """Extract important keywords from resume"""
        stop_words = {'the', 'a', 'an', 'and', 'or', 'but', 'in', 'on', 'at', 
                     'to', 'for', 'of', 'with', 'by', 'from', 'as'}
        
        words = re.findall(r'\b[a-z]{3,}\b', text)
        keywords = set()
        
        for word in words:
            if word not in stop_words and len(word) > 3:
                keywords.add(word)
        
        return keywords
    
    def _extract_achievements(self, text: str) -> List[str]:
        """Extract achievements and accomplishments"""
        achievements = []
        
        bullet_patterns = [
            r'[•\-*]\s*(.+?)(?=\n[•\-*]|\n\n|\Z)',
            r'(?:^|\n)(?:achieved|accomplished|delivered|led|managed|increased|decreased|improved|reduced)\s+(.+?)(?:\n|\Z)'
        ]
        
        for pattern in bullet_patterns:
            matches = re.finditer(pattern, text, re.MULTILINE | re.IGNORECASE)
            for match in matches:
                achievement = match.group(1).strip()
                if re.search(r'\d+%?', achievement):
                    achievements.append(achievement)
        
        return achievements[:10]


class ResumeRanker:
    """Main resume ranking system with explainability"""
    
    def __init__(self, weights: Dict = None):
        self.parser = ResumeParser()
        if weights:
            self.weights = ScoringWeights(**weights)
        else:
            self.weights = ScoringWeights()
    
    def score_resume(self, resume_text: str, job_req: Dict) -> Dict:
        """Score a single resume against job requirements"""
        parsed = self.parser.parse(resume_text)
        
        # Calculate individual scores
        skills_score, matched_req, matched_pref, missing_req = self._score_skills(
            parsed['skills'], job_req
        )
        
        experience_score = self._score_experience(
            parsed['experience_years'], job_req.get('min_experience_years', 0)
        )
        
        education_score = self._score_education(
            parsed['education'], 
            job_req.get('required_education', 'bachelor'),
            job_req.get('preferred_education', '')
        )
        
        keywords_score = self._score_keywords(
            parsed['keywords'], job_req.get('keywords', [])
        )
        
        achievements_score = self._score_achievements(parsed['achievements'])
        
        # Calculate weighted total
        total_score = (
            skills_score * self.weights.skills_match +
            experience_score * self.weights.experience +
            education_score * self.weights.education +
            keywords_score * self.weights.keywords +
            achievements_score * self.weights.achievements
        )
        
        # Generate explanation
        explanation = self._generate_explanation(
            skills_score, experience_score, education_score,
            keywords_score, achievements_score,
            matched_req, matched_pref, missing_req,
            parsed['experience_years'], job_req.get('min_experience_years', 0),
            parsed['education']
        )
        
        return {
            'candidate_name': parsed['name'],
            'email': parsed['email'],
            'total_score': round(total_score, 2),
            'skills_score': round(skills_score, 2),
            'experience_score': round(experience_score, 2),
            'education_score': round(education_score, 2),
            'keywords_score': round(keywords_score, 2),
            'achievements_score': round(achievements_score, 2),
            'matched_required_skills': matched_req,
            'matched_preferred_skills': matched_pref,
            'missing_required_skills': missing_req,
            'years_of_experience': parsed['experience_years'],
            'education_level': parsed['education'],
            'explanation': explanation,
            'parsed_data': parsed
        }
    
    def _score_skills(self, resume_skills: List[str], job_req: Dict) -> Tuple:
        """Score skills match and return matched/missing skills"""
        # Ensure resume_skills is a list
        if not isinstance(resume_skills, list):
            resume_skills = list(resume_skills) if resume_skills else []
        
        # Ensure job requirements are lists
        required_skills = job_req.get('required_skills', [])
        if not isinstance(required_skills, list):
            required_skills = list(required_skills) if required_skills else []
            
        preferred_skills = job_req.get('preferred_skills', [])
        if not isinstance(preferred_skills, list):
            preferred_skills = list(preferred_skills) if preferred_skills else []
        
        # Convert to sets for comparison
        resume_skills_set = {s.lower() for s in resume_skills if s}
        required_lower = {s.lower() for s in required_skills if s}
        preferred_lower = {s.lower() for s in preferred_skills if s}
        
        matched_required = list(required_lower & resume_skills_set)
        matched_preferred = list(preferred_lower & resume_skills_set)
        missing_required = list(required_lower - resume_skills_set)
        
        if not required_lower:
            required_score = 1.0
        else:
            required_score = len(matched_required) / len(required_lower)
        
        if not preferred_lower:
            preferred_score = 0.0
        else:
            preferred_score = len(matched_preferred) / len(preferred_lower)
        
        total_skills_score = (required_score * 0.7) + (preferred_score * 0.3)
        
        return (total_skills_score, matched_required, matched_preferred, missing_required)
    
    def _score_experience(self, years: float, min_required: float) -> float:
        """Score years of experience"""
        if years >= min_required:
            extra_years = years - min_required
            bonus = min(extra_years * 0.05, 0.2)
            return min(1.0 + bonus, 1.0)
        else:
            if min_required == 0:
                return 1.0
            ratio = years / min_required
            return max(0.0, ratio * 0.8)
    
    def _score_education(self, education: str, required: str, preferred: str = "") -> float:
        """Score education level"""
        edu_levels = self.parser.EDUCATION_LEVELS
        
        candidate_level = edu_levels.get(education.lower(), 0)
        required_level = edu_levels.get(required.lower(), 0)
        preferred_level = edu_levels.get(preferred.lower(), 0) if preferred else required_level
        
        if candidate_level >= preferred_level:
            return 1.0
        elif candidate_level >= required_level:
            return 0.8
        elif candidate_level >= required_level - 1:
            return 0.6
        else:
            return 0.3
    
    def _score_keywords(self, resume_keywords, job_keywords: List[str]) -> float:
        """Score keyword match from job description"""
        if not job_keywords:
            return 0.5
        
        # Ensure both are sets for comparison
        if not isinstance(resume_keywords, set):
            resume_keywords = set(resume_keywords) if resume_keywords else set()
        
        if not isinstance(job_keywords, list):
            job_keywords = list(job_keywords) if job_keywords else []
        
        resume_keywords_lower = {k.lower() for k in resume_keywords if k}
        job_keywords_lower = {k.lower() for k in job_keywords if k}
        
        if not job_keywords_lower:
            return 0.5
        
        matches = len(resume_keywords_lower & job_keywords_lower)
        
        return min(matches / len(job_keywords_lower), 1.0)
    
    def _score_achievements(self, achievements: List[str]) -> float:
        """Score based on quantified achievements"""
        if not achievements:
            return 0.3
        
        score = min(len(achievements) * 0.15, 0.8)
        highly_quantified = sum(1 for a in achievements if len(re.findall(r'\d+', a)) >= 2)
        score += min(highly_quantified * 0.05, 0.2)
        
        return min(score, 1.0)
    
    def _generate_explanation(self, skills_score, exp_score, edu_score, 
                             kw_score, ach_score, matched_req, matched_pref,
                             missing_req, years_exp, min_years, education) -> Dict[str, str]:
        """Generate human-readable explanations for the score"""
        explanations = {}
        
        if skills_score >= 0.8:
            explanations['skills'] = f"Excellent skills match! Matched {len(matched_req)} required skills and {len(matched_pref)} preferred skills."
        elif skills_score >= 0.6:
            explanations['skills'] = f"Good skills match. Matched {len(matched_req)} required skills but missing: {', '.join(missing_req[:3])}."
        else:
            explanations['skills'] = f"Limited skills match. Missing key skills: {', '.join(missing_req[:5])}."
        
        if exp_score >= 1.0:
            explanations['experience'] = f"Outstanding experience of {years_exp} years (exceeds {min_years} year requirement)."
        elif exp_score >= 0.8:
            explanations['experience'] = f"Meets experience requirement with {years_exp} years."
        else:
            explanations['experience'] = f"Below requirement: {years_exp} years vs {min_years} years needed."
        
        if edu_score >= 0.8:
            explanations['education'] = f"Education level ({education}) meets or exceeds requirements."
        else:
            explanations['education'] = f"Education level ({education}) is below preferred requirements."
        
        if kw_score >= 0.7:
            explanations['keywords'] = "Strong alignment with job description keywords."
        elif kw_score >= 0.4:
            explanations['keywords'] = "Moderate alignment with job description."
        else:
            explanations['keywords'] = "Limited keyword matches from job description."
        
        if ach_score >= 0.7:
            explanations['achievements'] = "Resume demonstrates strong quantifiable achievements."
        elif ach_score >= 0.4:
            explanations['achievements'] = "Some achievements mentioned."
        else:
            explanations['achievements'] = "Limited quantifiable achievements shown."
        
        return explanations


# Helper Functions
def serialize_doc(doc):
    """Convert MongoDB document to JSON serializable format"""
    if isinstance(doc, dict):
        doc = doc.copy()
        if '_id' in doc:
            doc['_id'] = str(doc['_id'])
        if 'created_at' in doc:
            doc['created_at'] = doc['created_at'].isoformat()
        if 'uploaded_at' in doc:
            doc['uploaded_at'] = doc['uploaded_at'].isoformat()
    return doc


def allowed_file(filename):
    """Check if file extension is allowed"""
    return '.' in filename and filename.rsplit('.', 1)[1].lower() in ALLOWED_EXTENSIONS


def extract_text_from_pdf(file_stream):
    """Extract text from PDF file"""
    try:
        pdf_reader = PyPDF2.PdfReader(file_stream)
        text = ""
        for page in pdf_reader.pages:
            text += page.extract_text() + "\n"
        return text.strip()
    except Exception as e:
        raise Exception(f"Error reading PDF: {str(e)}")


def extract_text_from_docx(file_stream):
    """Extract text from DOCX file"""
    try:
        doc = docx.Document(file_stream)
        text = ""
        for paragraph in doc.paragraphs:
            text += paragraph.text + "\n"
        return text.strip()
    except Exception as e:
        raise Exception(f"Error reading DOCX: {str(e)}")


def extract_text_from_txt(file_stream):
    """Extract text from TXT file"""
    try:
        text = file_stream.read().decode('utf-8', errors='ignore')
        return text.strip()
    except Exception as e:
        raise Exception(f"Error reading TXT: {str(e)}")


def extract_text_from_file(file):
    """Extract text from uploaded file based on file type"""
    filename = file.filename.lower()
    
    # Read file into memory
    file_stream = io.BytesIO(file.read())
    
    try:
        if filename.endswith('.pdf'):
            return extract_text_from_pdf(file_stream)
        elif filename.endswith('.docx') or filename.endswith('.doc'):
            return extract_text_from_docx(file_stream)
        elif filename.endswith('.txt'):
            return extract_text_from_txt(file_stream)
        else:
            raise Exception(f"Unsupported file format: {filename}")
    except Exception as e:
        raise Exception(f"Failed to extract text from file: {str(e)}")


# API Routes

def get_stats_data():
    """Helper to fetch stats for all pages"""
    try:
        return {
            'total_jobs': jobs_collection.count_documents({'status': 'active'}),
            'total_resumes': resumes_collection.count_documents({}),
            'total_candidates': candidates_collection.count_documents({}),
            'total_rankings': rankings_collection.count_documents({})
        }
    except:
        return {'total_jobs': 0, 'total_resumes': 0, 'total_candidates': 0, 'total_rankings': 0}


def page_context(**kwargs):
    """Common template context for all pages"""
    ctx = {
        'current_user': session.get('user'),
        'stats': get_stats_data(),
    }
    ctx.update(kwargs)
    return ctx


@app.route('/login')
def login_page():
    if 'user' in session:
        return redirect('/')
    return render_template('login.html')


@app.route('/logout', methods=['POST'])
def logout_page():
    session.pop('user', None)
    return redirect('/login')


@app.route('/')
def index():
    if 'user' not in session:
        return redirect('/login')
    jobs = list(jobs_collection.find({'status': 'active'}).sort('created_at', -1))
    jobs_data = [serialize_doc(j) for j in jobs]
    resumes = list(resumes_collection.find().sort('uploaded_at', -1).limit(20))
    resumes_data = [serialize_doc(r) for r in resumes]
    candidates = list(candidates_collection.find().sort('created_at', -1).limit(20))
    candidates_data = [serialize_doc(c) for c in candidates]
    recent = list(rankings_collection.find().sort('created_at', -1).limit(5))
    recent_data = []
    for r in recent:
        recent_data.append({
            '_id': str(r['_id']),
            'job_title': r.get('job_title', 'Unknown'),
            'total_candidates': r.get('total_candidates', 0),
            'created_at': r.get('created_at', '').isoformat() if hasattr(r.get('created_at'), 'isoformat') else str(r.get('created_at', ''))
        })
    return render_template('home.html', **page_context(
        active_page='home',
        recent_rankings=recent_data,
        jobs=jobs_data,
        resumes=resumes_data,
        candidates=candidates_data
    ))


@app.route('/jobs')
def jobs_page():
    if 'user' not in session:
        return redirect('/login')
    jobs = list(jobs_collection.find({'status': 'active'}).sort('created_at', -1))
    return render_template('jobs.html', **page_context(active_page='jobs', jobs=[serialize_doc(j) for j in jobs]))


@app.route('/resumes')
def resumes_page():
    if 'user' not in session:
        return redirect('/login')
    jobs = list(jobs_collection.find({'status': 'active'}).sort('created_at', -1))
    selected_job = request.args.get('job', '')
    resumes = []
    if selected_job:
        resumes = list(resumes_collection.find({'job_id': selected_job}).sort('uploaded_at', -1))
    else:
        resumes = list(resumes_collection.find().sort('uploaded_at', -1).limit(20))
    return render_template('resumes.html', **page_context(
        active_page='resumes',
        jobs=[serialize_doc(j) for j in jobs],
        resumes=[serialize_doc(r) for r in resumes],
        selected_job=selected_job
    ))


@app.route('/ranking')
def ranking_page():
    if 'user' not in session:
        return redirect('/login')
    jobs = list(jobs_collection.find({'status': 'active'}).sort('created_at', -1))
    selected_job = request.args.get('job', '')
    return render_template('ranking.html', **page_context(
        active_page='ranking',
        jobs=[serialize_doc(j) for j in jobs],
        selected_job=selected_job
    ))


@app.route('/candidates')
def candidates_page():
    if 'user' not in session:
        return redirect('/login')
    candidates = list(candidates_collection.find().sort('created_at', -1))
    return render_template('candidates.html', **page_context(
        active_page='candidates',
        candidates=[serialize_doc(c) for c in candidates]
    ))


@app.route('/analytics')
def analytics_page():
    if 'user' not in session:
        return redirect('/login')
    # Funnel
    pipeline = [{'$group': {'_id': '$status', 'count': {'$sum': 1}}}]
    status_data = list(candidates_collection.aggregate(pipeline))
    funnel = {s: 0 for s in ['applied', 'shortlisted', 'interview', 'hired', 'rejected']}
    for item in status_data:
        key = item['_id'] or 'applied'
        if key in funnel:
            funnel[key] = item['count']
    # Top skills
    all_jobs = list(jobs_collection.find({'status': 'active'}))
    skill_counts = {}
    for job in all_jobs:
        for skill in (job.get('required_skills') or []):
            skill = skill.lower().strip()
            if skill:
                skill_counts[skill] = skill_counts.get(skill, 0) + 1
    top_skills = [{'skill': k, 'count': v} for k, v in sorted(skill_counts.items(), key=lambda x: x[1], reverse=True)[:10]]
    # Recent rankings
    recent = list(rankings_collection.find().sort('created_at', -1).limit(8))
    recent_data = []
    for r in recent:
        recent_data.append({
            '_id': str(r['_id']),
            'job_title': r.get('job_title', 'Unknown'),
            'total_candidates': r.get('total_candidates', 0),
            'created_at': r.get('created_at', '').isoformat() if hasattr(r.get('created_at'), 'isoformat') else str(r.get('created_at', ''))
        })
    stats = get_stats_data()
    summary = {
        'total_jobs': stats['total_jobs'],
        'total_candidates': stats['total_candidates'],
        'shortlisted': funnel.get('shortlisted', 0),
        'hired': funnel.get('hired', 0)
    }
    return render_template('analytics.html', **page_context(
        active_page='analytics',
        funnel=funnel,
        top_skills=top_skills,
        recent_rankings=recent_data,
        summary=summary
    ))


@app.route('/admin')
def admin_page():
    if 'user' not in session:
        return redirect('/login')
    if session['user'].get('role') != 'admin':
        return redirect('/')
    users = list(users_collection.find({}, {'password': 0}).sort('created_at', -1))
    return render_template('admin.html', **page_context(
        active_page='admin',
        users=[serialize_doc(u) for u in users]
    ))


@app.route('/api/jobs', methods=['POST'])
def create_job():
    """Create a new job posting"""
    try:
        data = request.json
        job_data = {
            'title': data.get('title'),
            'required_skills': data.get('required_skills', []),
            'preferred_skills': data.get('preferred_skills', []),
            'min_experience_years': float(data.get('min_experience_years', 0)),
            'required_education': data.get('required_education', 'bachelor'),
            'preferred_education': data.get('preferred_education', ''),
            'keywords': data.get('keywords', []),
            'description': data.get('description', ''),
            'created_at': datetime.utcnow(),
            'status': 'active'
        }
        
        result = jobs_collection.insert_one(job_data)
        job_data['_id'] = str(result.inserted_id)
        
        return jsonify({'success': True, 'job': serialize_doc(job_data)}), 201
    except Exception as e:
        return jsonify({'success': False, 'error': str(e)}), 400


@app.route('/api/jobs', methods=['GET'])
def get_jobs():
    """Get all jobs"""
    try:
        jobs = list(jobs_collection.find({'status': 'active'}))
        return jsonify({'success': True, 'jobs': [serialize_doc(job) for job in jobs]})
    except Exception as e:
        return jsonify({'success': False, 'error': str(e)}), 400


@app.route('/api/jobs/<job_id>', methods=['GET'])
def get_job(job_id):
    """Get a specific job"""
    try:
        job = jobs_collection.find_one({'_id': ObjectId(job_id)})
        if job:
            return jsonify({'success': True, 'job': serialize_doc(job)})
        return jsonify({'success': False, 'error': 'Job not found'}), 404
    except Exception as e:
        return jsonify({'success': False, 'error': str(e)}), 400


@app.route('/api/resumes', methods=['POST'])
def upload_resume():
    """Upload and parse a resume - supports both file upload and text input"""
    try:
        job_id = request.form.get('job_id') if request.form else request.json.get('job_id')
        resume_text = None
        filename = None
        
        # Check if file was uploaded
        if 'resume_file' in request.files:
            file = request.files['resume_file']
            
            if file.filename == '':
                return jsonify({'success': False, 'error': 'No file selected'}), 400
            
            if file and allowed_file(file.filename):
                filename = secure_filename(file.filename)
                
                # Extract text from file
                try:
                    resume_text = extract_text_from_file(file)
                except Exception as e:
                    return jsonify({'success': False, 'error': str(e)}), 400
            else:
                return jsonify({'success': False, 'error': 'Invalid file type. Allowed: PDF, DOCX, TXT'}), 400
        
        # If no file, check for text input (backwards compatibility)
        elif request.json and 'resume_text' in request.json:
            resume_text = request.json.get('resume_text')
        else:
            return jsonify({'success': False, 'error': 'No resume file or text provided'}), 400
        
        if not resume_text or not resume_text.strip():
            return jsonify({'success': False, 'error': 'Resume is empty or could not be read'}), 400
        
        if not job_id:
            return jsonify({'success': False, 'error': 'Job ID is required'}), 400
        
        # Parse the resume
        parser = ResumeParser()
        parsed_data = parser.parse(resume_text)
        
        # Store in database
        resume_data = {
            'full_text': resume_text,
            'parsed_data': parsed_data,
            'job_id': job_id,
            'filename': filename,
            'uploaded_at': datetime.utcnow(),
            'status': 'pending'
        }
        
        result = resumes_collection.insert_one(resume_data)
        resume_data['_id'] = str(result.inserted_id)
        
        # Also store in candidates collection
        candidate_data = {
            'name': parsed_data['name'],
            'email': parsed_data['email'],
            'skills': parsed_data['skills'],
            'experience_years': parsed_data['experience_years'],
            'education': parsed_data['education'],
            'created_at': datetime.utcnow(),
            'status': 'applied',
            'notes': []
        }
        
        # Use update with upsert to avoid duplicates based on email
        if parsed_data['email']:
            candidates_collection.update_one(
                {'email': parsed_data['email']},
                {'$set': candidate_data},
                upsert=True
            )
        else:
            candidates_collection.insert_one(candidate_data)
        
        return jsonify({'success': True, 'resume': serialize_doc(resume_data)}), 201
    except Exception as e:
        return jsonify({'success': False, 'error': str(e)}), 400


@app.route('/api/resumes/job/<job_id>', methods=['GET'])
def get_resumes_by_job(job_id):
    """Get all resumes for a specific job"""
    try:
        resumes = list(resumes_collection.find({'job_id': job_id}))
        return jsonify({'success': True, 'resumes': [serialize_doc(resume) for resume in resumes]})
    except Exception as e:
        return jsonify({'success': False, 'error': str(e)}), 400


@app.route('/api/rank', methods=['POST'])
def rank_resumes():
    """Rank resumes for a job"""
    try:
        data = request.json
        job_id = data.get('job_id')
        weights = data.get('weights', {})
        
        # Get job details
        job = jobs_collection.find_one({'_id': ObjectId(job_id)})
        if not job:
            return jsonify({'success': False, 'error': 'Job not found'}), 404
        
        # Get all resumes for this job
        resumes = list(resumes_collection.find({'job_id': job_id}))
        
        if not resumes:
            return jsonify({'success': False, 'error': 'No resumes found for this job'}), 404
        
        # Rank resumes
        ranker = ResumeRanker(weights=weights)
        scored_resumes = []
        
        for resume in resumes:
            score_result = ranker.score_resume(resume['full_text'], job)
            score_result['resume_id'] = str(resume['_id'])
            scored_resumes.append(score_result)
        
        # Sort by total score
        scored_resumes.sort(key=lambda x: x['total_score'], reverse=True)
        
        # Assign ranks
        for i, score in enumerate(scored_resumes, 1):
            score['rank'] = i
        
        # Save ranking results
        ranking_data = {
            'job_id': job_id,
            'job_title': job['title'],
            'results': scored_resumes,
            'weights': asdict(ranker.weights),
            'created_at': datetime.utcnow(),
            'total_candidates': len(scored_resumes)
        }
        
        result = rankings_collection.insert_one(ranking_data)
        ranking_data['_id'] = str(result.inserted_id)
        
        return jsonify({
            'success': True, 
            'ranking': serialize_doc(ranking_data),
            'results': scored_resumes
        }), 200
    except Exception as e:
        return jsonify({'success': False, 'error': str(e)}), 400


@app.route('/api/rankings/job/<job_id>', methods=['GET'])
def get_rankings_by_job(job_id):
    """Get all ranking results for a job"""
    try:
        rankings = list(rankings_collection.find({'job_id': job_id}).sort('created_at', -1))
        return jsonify({'success': True, 'rankings': [serialize_doc(ranking) for ranking in rankings]})
    except Exception as e:
        return jsonify({'success': False, 'error': str(e)}), 400


@app.route('/api/candidates', methods=['GET'])
def get_candidates():
    """Get all candidates"""
    try:
        candidates = list(candidates_collection.find().sort('created_at', -1))
        return jsonify({'success': True, 'candidates': [serialize_doc(candidate) for candidate in candidates]})
    except Exception as e:
        return jsonify({'success': False, 'error': str(e)}), 400


@app.route('/api/candidates/<candidate_id>/status', methods=['PUT'])
def update_candidate_status(candidate_id):
    """Update candidate status: applied, shortlisted, interview, hired, rejected"""
    try:
        data = request.json
        new_status = data.get('status')
        valid_statuses = ['applied', 'shortlisted', 'interview', 'hired', 'rejected']
        if new_status not in valid_statuses:
            return jsonify({'success': False, 'error': 'Invalid status'}), 400

        candidates_collection.update_one(
            {'_id': ObjectId(candidate_id)},
            {'$set': {'status': new_status, 'status_updated_at': datetime.utcnow()}}
        )
        return jsonify({'success': True, 'status': new_status})
    except Exception as e:
        return jsonify({'success': False, 'error': str(e)}), 400


@app.route('/api/candidates/<candidate_id>/notes', methods=['POST'])
def add_candidate_note(candidate_id):
    """Add a note to a candidate"""
    try:
        data = request.json
        note_text = data.get('note', '').strip()
        if not note_text:
            return jsonify({'success': False, 'error': 'Note cannot be empty'}), 400

        note = {
            'text': note_text,
            'created_at': datetime.utcnow().isoformat()
        }
        candidates_collection.update_one(
            {'_id': ObjectId(candidate_id)},
            {'$push': {'notes': note}}
        )
        return jsonify({'success': True, 'note': note})
    except Exception as e:
        return jsonify({'success': False, 'error': str(e)}), 400


@app.route('/api/candidates/<candidate_id>', methods=['GET'])
def get_candidate_profile(candidate_id):
    """Get full candidate profile"""
    try:
        candidate = candidates_collection.find_one({'_id': ObjectId(candidate_id)})
        if not candidate:
            return jsonify({'success': False, 'error': 'Candidate not found'}), 404
        # Get their resumes too
        resumes = list(resumes_collection.find({'parsed_data.email': candidate.get('email', '')}))
        result = serialize_doc(candidate)
        result['resumes_count'] = len(resumes)
        return jsonify({'success': True, 'candidate': result})
    except Exception as e:
        return jsonify({'success': False, 'error': str(e)}), 400


@app.route('/api/stats', methods=['GET'])
def get_stats():
    """Get system statistics"""
    try:
        stats = {
            'total_jobs': jobs_collection.count_documents({'status': 'active'}),
            'total_resumes': resumes_collection.count_documents({}),
            'total_candidates': candidates_collection.count_documents({}),
            'total_rankings': rankings_collection.count_documents({})
        }
        return jsonify({'success': True, 'stats': stats})
    except Exception as e:
        return jsonify({'success': False, 'error': str(e)}), 400


# ── AUTH ROUTES ──────────────────────────────────────────────

@app.route('/api/auth/login', methods=['POST'])
def api_login():
    data = request.json
    username = data.get('username', '').strip()
    password = data.get('password', '')
    user = users_collection.find_one({'username': username})
    if not user or not check_password_hash(user['password'], password):
        return jsonify({'success': False, 'error': 'Invalid username or password'}), 401
    session['user'] = {'username': user['username'], 'role': user['role'], 'id': str(user['_id'])}
    return jsonify({'success': True, 'user': {'username': user['username'], 'role': user['role']}})

@app.route('/api/auth/logout', methods=['POST'])
def api_logout():
    session.pop('user', None)
    return jsonify({'success': True})

@app.route('/api/auth/me', methods=['GET'])
def api_me():
    if 'user' not in session:
        return jsonify({'success': False, 'error': 'Not logged in'}), 401
    return jsonify({'success': True, 'user': session['user']})

@app.route('/api/users', methods=['GET'])
@admin_required
def get_users():
    users = list(users_collection.find({}, {'password': 0}))
    return jsonify({'success': True, 'users': [serialize_doc(u) for u in users]})

@app.route('/api/users', methods=['POST'])
@admin_required
def create_user():
    data = request.json
    username = data.get('username', '').strip()
    password = data.get('password', '')
    role = data.get('role', 'viewer')
    if not username or not password:
        return jsonify({'success': False, 'error': 'Username and password required'}), 400
    if users_collection.find_one({'username': username}):
        return jsonify({'success': False, 'error': 'Username already exists'}), 400
    users_collection.insert_one({
        'username': username,
        'password': generate_password_hash(password),
        'role': role,
        'created_at': datetime.utcnow()
    })
    return jsonify({'success': True})

@app.route('/api/users/<user_id>', methods=['DELETE'])
@admin_required
def delete_user(user_id):
    if str(session['user']['id']) == user_id:
        return jsonify({'success': False, 'error': 'Cannot delete yourself'}), 400
    users_collection.delete_one({'_id': ObjectId(user_id)})
    return jsonify({'success': True})


# ── DASHBOARD ANALYTICS ──────────────────────────────────────

@app.route('/api/dashboard', methods=['GET'])
def get_dashboard():
    try:
        # Status funnel
        pipeline = [{'$group': {'_id': '$status', 'count': {'$sum': 1}}}]
        status_data = list(candidates_collection.aggregate(pipeline))
        funnel = {s: 0 for s in ['applied','shortlisted','interview','hired','rejected']}
        for item in status_data:
            key = item['_id'] or 'applied'
            if key in funnel:
                funnel[key] = item['count']

        # Top skills in demand (from all jobs)
        all_jobs = list(jobs_collection.find({'status': 'active'}))
        skill_counts = {}
        for job in all_jobs:
            for skill in (job.get('required_skills') or []):
                skill = skill.lower().strip()
                if skill:
                    skill_counts[skill] = skill_counts.get(skill, 0) + 1
        top_skills = sorted(skill_counts.items(), key=lambda x: x[1], reverse=True)[:10]

        # Monthly resumes uploaded
        pipeline2 = [
            {'$group': {
                '_id': {'$substr': ['$uploaded_at', 0, 7]},
                'count': {'$sum': 1}
            }},
            {'$sort': {'_id': 1}},
            {'$limit': 6}
        ]
        monthly = list(resumes_collection.aggregate(pipeline2))

        # Recent rankings
        recent = list(rankings_collection.find().sort('created_at', -1).limit(5))

        return jsonify({
            'success': True,
            'funnel': funnel,
            'top_skills': [{'skill': k, 'count': v} for k, v in top_skills],
            'monthly_uploads': [{'month': m['_id'], 'count': m['count']} for m in monthly],
            'recent_rankings': [serialize_doc(r) for r in recent],
            'summary': {
                'total_jobs': jobs_collection.count_documents({'status': 'active'}),
                'total_candidates': candidates_collection.count_documents({}),
                'hired': funnel.get('hired', 0),
                'shortlisted': funnel.get('shortlisted', 0)
            }
        })
    except Exception as e:
        return jsonify({'success': False, 'error': str(e)}), 400


# ── PDF EXPORT ───────────────────────────────────────────────

@app.route('/api/export/ranking/<ranking_id>', methods=['GET'])
def export_ranking_pdf(ranking_id):
    try:
        ranking = rankings_collection.find_one({'_id': ObjectId(ranking_id)})
        if not ranking:
            return jsonify({'success': False, 'error': 'Ranking not found'}), 404

        buffer = io.BytesIO()
        doc = SimpleDocTemplate(buffer, pagesize=A4,
                                rightMargin=1.5*cm, leftMargin=1.5*cm,
                                topMargin=2*cm, bottomMargin=2*cm)
        styles = getSampleStyleSheet()
        navy   = colors.HexColor('#1E3A5F')
        emerald = colors.HexColor('#059669')
        gold   = colors.HexColor('#F59E0B')
        light  = colors.HexColor('#F8FAFC')

        title_style = ParagraphStyle('Title', parent=styles['Normal'],
            fontSize=22, fontName='Helvetica-Bold', textColor=navy,
            alignment=TA_CENTER, spaceAfter=6)
        sub_style = ParagraphStyle('Sub', parent=styles['Normal'],
            fontSize=11, textColor=colors.HexColor('#475569'),
            alignment=TA_CENTER, spaceAfter=4)
        h2_style = ParagraphStyle('H2', parent=styles['Normal'],
            fontSize=13, fontName='Helvetica-Bold', textColor=navy, spaceAfter=8, spaceBefore=14)
        body_style = ParagraphStyle('Body', parent=styles['Normal'],
            fontSize=9, leading=14, textColor=colors.HexColor('#334155'))
        small_style = ParagraphStyle('Small', parent=styles['Normal'],
            fontSize=8, textColor=colors.HexColor('#64748B'))

        story = []

        # Header
        story.append(Paragraph("Explainable Resume Ranking System", title_style))
        story.append(Paragraph(f"Ranking Report — {ranking.get('job_title','')}", sub_style))
        story.append(Paragraph(f"Generated: {datetime.utcnow().strftime('%B %d, %Y at %H:%M UTC')}", small_style))
        story.append(Spacer(1, 0.4*cm))
        story.append(HRFlowable(width='100%', thickness=2, color=emerald))
        story.append(Spacer(1, 0.4*cm))

        # Summary table
        results = ranking.get('results', [])
        hired   = sum(1 for r in results if r.get('status') == 'hired')
        summary_data = [
            ['Job Position', ranking.get('job_title','N/A')],
            ['Total Candidates', str(len(results))],
            ['Ranking Date', ranking.get('created_at','').strftime('%Y-%m-%d') if hasattr(ranking.get('created_at'), 'strftime') else str(ranking.get('created_at',''))[:10]],
        ]
        summary_table = Table(summary_data, colWidths=[4*cm, 13*cm])
        summary_table.setStyle(TableStyle([
            ('BACKGROUND', (0,0), (0,-1), light),
            ('FONTNAME', (0,0), (0,-1), 'Helvetica-Bold'),
            ('FONTSIZE', (0,0), (-1,-1), 9),
            ('TEXTCOLOR', (0,0), (0,-1), navy),
            ('GRID', (0,0), (-1,-1), 0.5, colors.HexColor('#E2E8F0')),
            ('ROWBACKGROUNDS', (0,0), (-1,-1), [colors.white, light]),
            ('PADDING', (0,0), (-1,-1), 6),
        ]))
        story.append(summary_table)
        story.append(Spacer(1, 0.5*cm))

        # Rankings table
        story.append(Paragraph("Candidate Rankings", h2_style))
        headers = ['Rank', 'Candidate', 'Overall', 'Skills', 'Exp.', 'Edu.', 'Keywords', 'Achieve.']
        table_data = [headers]
        for r in results:
            def pct(v): return f"{int(float(v)*100)}%"
            rank_num = r.get('rank', '-')
            medal = '🥇' if rank_num == 1 else '🥈' if rank_num == 2 else '🥉' if rank_num == 3 else f'#{rank_num}'
            table_data.append([
                medal,
                r.get('candidate_name', 'N/A'),
                pct(r.get('total_score', 0)),
                pct(r.get('skills_score', 0)),
                pct(r.get('experience_score', 0)),
                pct(r.get('education_score', 0)),
                pct(r.get('keywords_score', 0)),
                pct(r.get('achievements_score', 0)),
            ])
        col_widths = [1.2*cm, 5*cm, 2*cm, 2*cm, 1.8*cm, 1.8*cm, 2.2*cm, 2.2*cm]
        ranking_table = Table(table_data, colWidths=col_widths)
        ranking_table.setStyle(TableStyle([
            ('BACKGROUND', (0,0), (-1,0), navy),
            ('TEXTCOLOR', (0,0), (-1,0), colors.white),
            ('FONTNAME', (0,0), (-1,0), 'Helvetica-Bold'),
            ('FONTSIZE', (0,0), (-1,-1), 8.5),
            ('ALIGN', (0,0), (-1,-1), 'CENTER'),
            ('ALIGN', (1,0), (1,-1), 'LEFT'),
            ('ROWBACKGROUNDS', (0,1), (-1,-1), [colors.white, light]),
            ('GRID', (0,0), (-1,-1), 0.4, colors.HexColor('#E2E8F0')),
            ('PADDING', (0,0), (-1,-1), 5),
            ('FONTNAME', (0,1), (-1,-1), 'Helvetica'),
        ]))
        story.append(ranking_table)
        story.append(Spacer(1, 0.6*cm))

        # Detailed breakdown per candidate
        story.append(Paragraph("Detailed Candidate Analysis", h2_style))
        for r in results[:10]:  # limit to top 10
            rank_num = r.get('rank', '-')
            story.append(HRFlowable(width='100%', thickness=0.5, color=colors.HexColor('#E2E8F0')))
            story.append(Spacer(1, 0.2*cm))
            story.append(Paragraph(
                f"<b>#{rank_num} — {r.get('candidate_name','N/A')}</b>  &nbsp;&nbsp; "
                f"Overall Score: <b>{int(float(r.get('total_score',0))*100)}%</b>  &nbsp;|&nbsp; "
                f"{r.get('years_of_experience',0)} yrs exp  &nbsp;|&nbsp; {r.get('education_level','N/A')}",
                body_style))

            expl = r.get('explanation', {})
            for key, text in expl.items():
                story.append(Paragraph(f"• <b>{key.title()}:</b> {text}", small_style))

            matched = r.get('matched_required_skills', [])
            missing = r.get('missing_required_skills', [])
            if matched:
                story.append(Paragraph(f"✓ Matched: {', '.join(matched)}", small_style))
            if missing:
                story.append(Paragraph(f"✗ Missing: {', '.join(missing)}", small_style))
            story.append(Spacer(1, 0.3*cm))

        # Footer
        story.append(HRFlowable(width='100%', thickness=1, color=emerald))
        story.append(Spacer(1, 0.2*cm))
        story.append(Paragraph("Generated by Explainable Resume Ranking System", small_style))

        doc.build(story)
        buffer.seek(0)
        response = make_response(buffer.read())
        response.headers['Content-Type'] = 'application/pdf'
        safe_title = re.sub(r'[^\w\s-]', '', ranking.get('job_title', 'ranking')).replace(' ', '_')
        response.headers['Content-Disposition'] = f'attachment; filename=ranking_{safe_title}.pdf'
        return response
    except Exception as e:
        return jsonify({'success': False, 'error': str(e)}), 400


# ── BULK RESUME UPLOAD ───────────────────────────────────────

@app.route('/api/resumes/bulk', methods=['POST'])
def bulk_upload_resumes():
    try:
        job_id = request.form.get('job_id')
        if not job_id:
            return jsonify({'success': False, 'error': 'Job ID required'}), 400

        files = request.files.getlist('files')
        if not files:
            return jsonify({'success': False, 'error': 'No files uploaded'}), 400

        results = {'success': [], 'failed': []}
        parser = ResumeParser()

        for file in files:
            if not file or not allowed_file(file.filename):
                results['failed'].append({'name': file.filename, 'reason': 'Invalid file type'})
                continue
            try:
                filename = secure_filename(file.filename)
                ext = filename.rsplit('.', 1)[1].lower()
                file_stream = io.BytesIO(file.read())
                if ext == 'pdf':
                    resume_text = extract_text_from_pdf(file_stream)
                elif ext in ['docx', 'doc']:
                    resume_text = extract_text_from_docx(file_stream)
                else:
                    resume_text = file_stream.read().decode('utf-8', errors='ignore')

                if not resume_text.strip():
                    results['failed'].append({'name': filename, 'reason': 'Could not extract text'})
                    continue

                parsed_data = parser.parse(resume_text)
                resume_doc = {
                    'full_text': resume_text,
                    'parsed_data': parsed_data,
                    'job_id': job_id,
                    'filename': filename,
                    'uploaded_at': datetime.utcnow(),
                    'status': 'pending'
                }
                resumes_collection.insert_one(resume_doc)

                candidate_data = {
                    'name': parsed_data['name'],
                    'email': parsed_data['email'],
                    'skills': parsed_data['skills'],
                    'experience_years': parsed_data['experience_years'],
                    'education': parsed_data['education'],
                    'created_at': datetime.utcnow(),
                    'status': 'applied',
                    'notes': []
                }
                if parsed_data['email']:
                    candidates_collection.update_one({'email': parsed_data['email']}, {'$set': candidate_data}, upsert=True)
                else:
                    candidates_collection.insert_one(candidate_data)

                results['success'].append({'name': filename, 'candidate': parsed_data['name']})
            except Exception as e:
                results['failed'].append({'name': getattr(file, 'filename', '?'), 'reason': str(e)})

        return jsonify({
            'success': True,
            'uploaded': len(results['success']),
            'failed': len(results['failed']),
            'results': results
        })
    except Exception as e:
        return jsonify({'success': False, 'error': str(e)}), 400


if __name__ == '__main__':
    try:
        jobs_collection.create_index([('created_at', -1)])
        resumes_collection.create_index([('job_id', 1)])
        rankings_collection.create_index([('job_id', 1), ('created_at', -1)])
        candidates_collection.create_index([('email', 1)], unique=True, sparse=True)
    except Exception as e:
        print(f"Index creation warning: {e}")
    app.run(debug=True, host='0.0.0.0', port=5000)
