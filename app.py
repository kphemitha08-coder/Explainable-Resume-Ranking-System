{% extends "base.html" %}
{% block title %}Job Postings{% endblock %}
{% block breadcrumb %}Job Postings{% endblock %}

{% block extra_css %}
<style>
    .jobs-grid { display:grid; grid-template-columns:repeat(auto-fill,minmax(320px,1fr)); gap:16px; }

    .job-card { background:var(--white); box-shadow:0 2px 8px rgba(0,0,0,0.3); border:1.5px solid var(--border); border-radius:var(--radius-lg); padding:22px; box-shadow:var(--shadow); transition:all 0.2s; position:relative; }
    .job-card:hover { border-color:var(--accent); box-shadow:var(--shadow-md); transform:translateY(-2px); }

    .job-card-top { display:flex;align-items:flex-start;justify-content:space-between;margin-bottom:14px; }
    .job-title-text { font-size:1rem;font-weight:700;color:#fff;line-height:1.3; }
    .job-status { font-size:0.67rem;font-weight:700;padding:3px 9px;border-radius:20px;background:var(--green-light);color:var(--green);text-transform:uppercase;letter-spacing:0.04em; }

    .job-meta { display:flex;gap:12px;margin-bottom:14px;flex-wrap:wrap; }
    .job-meta-item { display:flex;align-items:center;gap:4px;font-size:0.78rem;color:var(--muted); }

    .skills-row { display:flex;flex-wrap:wrap;gap:5px;margin-bottom:16px; }
    .skill-chip { background:var(--accent-light);color:var(--accent);padding:3px 9px;border-radius:20px;font-size:0.72rem;font-weight:600; }
    .skill-chip.pref { background:var(--green-light);color:var(--green); }
    .skill-more { background:var(--surface2);color:var(--muted);padding:3px 9px;border-radius:20px;font-size:0.72rem;font-weight:600; }

    .job-card-actions { display:flex;gap:8px; }

    .empty-state { text-align:center;padding:80px 20px;color:var(--muted); }
    .empty-icon { font-size:3rem;margin-bottom:14px; }
    .empty-title { font-size:1.1rem;font-weight:700;color:#fff;margin-bottom:6px; }
    .empty-sub { font-size:0.875rem;margin-bottom:20px; }
</style>
{% endblock %}

{% block content %}
<div class="page-header">
    <div>
        <div class="page-title">📋 Job Postings</div>
        <div class="page-subtitle">{{ jobs|length }} active position{{ 's' if jobs|length != 1 else '' }}</div>
    </div>
    <button class="btn btn-primary" onclick="openModal('createJobModal')">+ Create New Job</button>
</div>

{% if jobs %}
<div class="jobs-grid">
    {% for job in jobs %}
    <div class="job-card">
        <div class="job-card-top">
            <div class="job-title-text">{{ job.title }}</div>
            <span class="job-status">Active</span>
        </div>
        <div class="job-meta">
            <div class="job-meta-item">🎓 {{ job.required_education.title() }}</div>
            <div class="job-meta-item">⏱ {{ job.min_experience_years }}+ yrs</div>
            <div class="job-meta-item">📅 {{ job.created_at[:10] if job.created_at else '' }}</div>
        </div>
        <div class="skills-row">
            {% for skill in job.required_skills[:4] %}
                <span class="skill-chip">{{ skill }}</span>
            {% endfor %}
            {% if job.required_skills|length > 4 %}
                <span class="skill-more">+{{ job.required_skills|length - 4 }}</span>
            {% endif %}
            {% for skill in job.preferred_skills[:2] %}
                <span class="skill-chip pref">{{ skill }}</span>
            {% endfor %}
        </div>
        <div class="job-card-actions">
            <a href="/resumes?job={{ job._id }}" class="btn btn-secondary" style="font-size:0.8rem;padding:7px 13px">📤 Upload Resumes</a>
            <a href="/ranking?job={{ job._id }}" class="btn btn-primary" style="font-size:0.8rem;padding:7px 13px">📊 Rank</a>
        </div>
    </div>
    {% endfor %}
</div>
{% else %}
<div class="empty-state">
    <div class="empty-icon">📋</div>
    <div class="empty-title">No job postings yet</div>
    <div class="empty-sub">Create your first job to start ranking candidates.</div>
    <button class="btn btn-primary" onclick="openModal('createJobModal')">+ Create First Job</button>
</div>
{% endif %}
{% endblock %}
