{% extends "base.html" %}
{% block title %}Rankings{% endblock %}
{% block breadcrumb %}Rankings{% endblock %}

{% block extra_css %}
<style>
    .ranking-card { background:var(--white); box-shadow:0 2px 8px rgba(0,0,0,0.3);border:1px solid var(--border);border-radius:var(--radius-lg);padding:26px;box-shadow:var(--shadow);margin-bottom:20px; }

    .weights-grid { display:grid;grid-template-columns:repeat(5,1fr);gap:12px;margin-bottom:12px; }
    .weight-group label { font-size:0.72rem;font-weight:600;color:var(--muted);display:block;margin-bottom:5px; }
    .weight-sum-bar { font-size:0.82rem;color:var(--muted);margin-bottom:18px;display:flex;align-items:center;gap:8px; }
    .sum-indicator { display:inline-block;padding:3px 10px;border-radius:20px;font-weight:700;font-size:0.8rem; }
    .sum-ok { background:var(--green-light);color:var(--green); }
    .sum-bad { background:var(--red-light);color:var(--red); }

    .result-card { background:var(--white); box-shadow:0 2px 8px rgba(0,0,0,0.3);border:1.5px solid var(--border);border-radius:var(--radius-lg);padding:20px 22px;box-shadow:var(--shadow);transition:border-color 0.15s; }
    .result-card:hover { border-color:var(--accent); }

    .result-top { display:flex;align-items:flex-start;gap:14px;margin-bottom:14px; }
    .rank-badge { width:40px;height:40px;border-radius:10px;display:flex;align-items:center;justify-content:center;font-size:1.1rem;font-weight:800;flex-shrink:0;color:#fff; }
    .rank-1 { background:linear-gradient(135deg,#F59E0B,#FBBF24); }
    .rank-2 { background:linear-gradient(135deg,#94A3B8,#CBD5E1); }
    .rank-3 { background:linear-gradient(135deg,#92400E,#B45309); }
    .rank-n { background:var(--accent-light);color:var(--accent);font-size:0.85rem; }

    .result-name { font-size:1rem;font-weight:700;color:#fff; }
    .result-meta { font-size:0.78rem;color:var(--muted);margin-top:3px; }
    .result-score { margin-left:auto;text-align:right; }
    .score-big { font-size:1.8rem;font-weight:800;color:var(--accent);line-height:1; }
    .score-label { font-size:0.68rem;color:var(--muted);text-transform:uppercase;letter-spacing:0.05em; }

    .score-bars { display:grid;grid-template-columns:repeat(5,1fr);gap:8px;margin-bottom:14px; }
    .score-bar-item { }
    .sbi-label { font-size:0.68rem;color:var(--muted);margin-bottom:4px;font-weight:600;text-transform:uppercase;letter-spacing:0.04em; }
    .sbi-track { height:5px;background:var(--surface2);border-radius:3px;overflow:hidden; }
    .sbi-fill { height:100%;border-radius:3px;transition:width 0.6s ease; }
    .sbi-val { font-size:0.72rem;font-weight:700;color:var(--text2);margin-top:4px; }

    .explanation-grid { display:grid;grid-template-columns:1fr 1fr;gap:8px;margin-bottom:14px; }
    .expl-item { background:rgba(255,255,255,0.05);border-radius:9px;padding:10px 12px;font-size:0.78rem;color:var(--text2);line-height:1.5; }
    .expl-item strong { color:var(--text);font-weight:600; }

    .skills-matched { display:flex;flex-wrap:wrap;gap:5px; }
    .skill-ok { background:var(--green-light);color:var(--green);padding:2px 8px;border-radius:20px;font-size:0.7rem;font-weight:600; }
    .skill-miss { background:var(--red-light);color:var(--red);padding:2px 8px;border-radius:20px;font-size:0.7rem;font-weight:600; }
</style>
{% endblock %}

{% block content %}
<div class="page-header">
    <div>
        <div class="page-title">📊 Resume Ranking</div>
        <div class="page-subtitle">AI-powered candidate scoring with explainable results</div>
    </div>
    <button class="btn btn-secondary" id="exportBtn" style="display:none" onclick="exportPDF()">📄 Export PDF</button>
</div>

<div class="ranking-card">
    <div class="form-group">
        <label>Select Job to Rank</label>
        <select id="rankJobSelect" class="form-control" onchange="onJobChange()">
            <option value="">Choose a job...</option>
            {% for job in jobs %}
            <option value="{{ job._id }}" {% if selected_job == job._id|string %}selected{% endif %}>{{ job.title }}</option>
            {% endfor %}
        </select>
    </div>

    <div id="weightsPanel" style="display:none">
        <div style="font-size:0.875rem;font-weight:700;color:#fff;margin-bottom:14px">Scoring Weights</div>
        <div class="weights-grid">
            <div class="weight-group"><label>Skills Match</label><input type="number" id="weightSkills" value="0.35" step="0.05" min="0" max="1" class="form-control" oninput="checkWeightSum()"></div>
            <div class="weight-group"><label>Experience</label><input type="number" id="weightExperience" value="0.25" step="0.05" min="0" max="1" class="form-control" oninput="checkWeightSum()"></div>
            <div class="weight-group"><label>Education</label><input type="number" id="weightEducation" value="0.15" step="0.05" min="0" max="1" class="form-control" oninput="checkWeightSum()"></div>
            <div class="weight-group"><label>Keywords</label><input type="number" id="weightKeywords" value="0.15" step="0.05" min="0" max="1" class="form-control" oninput="checkWeightSum()"></div>
            <div class="weight-group"><label>Achievements</label><input type="number" id="weightAchievements" value="0.10" step="0.05" min="0" max="1" class="form-control" oninput="checkWeightSum()"></div>
        </div>
        <div class="weight-sum-bar">Sum: <span class="sum-indicator sum-ok" id="weightSumBadge">1.00</span></div>
        <button class="btn btn-primary btn-large" onclick="doRank()">🚀 Rank Candidates</button>
    </div>
</div>

<div id="resultsArea" style="display:flex;flex-direction:column;gap:12px"></div>
{% endblock %}

{% block extra_js %}
<script>
let currentRankingId = null;

function onJobChange() {
    const v = document.getElementById('rankJobSelect').value;
    document.getElementById('weightsPanel').style.display = v ? '' : 'none';
    document.getElementById('resultsArea').innerHTML = '';
}

function checkWeightSum() {
    const ids = ['weightSkills','weightExperience','weightEducation','weightKeywords','weightAchievements'];
    const sum = ids.reduce((a,id) => a + parseFloat(document.getElementById(id).value||0), 0);
    const badge = document.getElementById('weightSumBadge');
    badge.textContent = sum.toFixed(2);
    badge.className = 'sum-indicator ' + (Math.abs(sum-1.0) < 0.01 ? 'sum-ok' : 'sum-bad');
}

async function doRank() {
    const jobId = document.getElementById('rankJobSelect').value;
    if (!jobId) return;
    const weights = {
        skills_match: parseFloat(document.getElementById('weightSkills').value),
        experience: parseFloat(document.getElementById('weightExperience').value),
        education: parseFloat(document.getElementById('weightEducation').value),
        keywords: parseFloat(document.getElementById('weightKeywords').value),
        achievements: parseFloat(document.getElementById('weightAchievements').value),
    };
    showLoading();
    try {
        const res = await fetch('/api/rank', { method:'POST', headers:{'Content-Type':'application/json'}, body: JSON.stringify({job_id: jobId, weights}) });
        const d = await res.json();
        if (d.success) {
            currentRankingId = d.ranking._id;
            document.getElementById('exportBtn').style.display = '';
            renderResults(d.results);
            showToast('✅ Ranking complete!');
        } else showToast('❌ ' + d.error);
    } catch(e) { showToast('❌ Error running rank'); } finally { hideLoading(); }
}

function renderResults(results) {
    const area = document.getElementById('resultsArea');
    area.innerHTML = '';
    if (!results.length) { area.innerHTML = '<div style="text-align:center;padding:40px;color:var(--muted)">No resumes found for this job.</div>'; return; }

    results.forEach(r => {
        const rankClass = r.rank===1?'rank-1':r.rank===2?'rank-2':r.rank===3?'rank-3':'rank-n';
        const rankLabel = r.rank===1?'🥇':r.rank===2?'🥈':r.rank===3?'🥉':'#'+r.rank;
        const pct = v => Math.round(v*100) + '%';
        const barColor = v => v>=0.8?'var(--green)':v>=0.5?'var(--amber)':'var(--red)';

        const expl = r.explanation || {};
        const explHtml = Object.entries(expl).map(([k,v]) => `<div class="expl-item"><strong>${k.charAt(0).toUpperCase()+k.slice(1)}:</strong> ${v}</div>`).join('');

        const matchedSkills = (r.matched_required_skills||[]).map(s=>`<span class="skill-ok">✓ ${s}</span>`).join('');
        const missingSkills = (r.missing_required_skills||[]).map(s=>`<span class="skill-miss">✗ ${s}</span>`).join('');

        const card = document.createElement('div');
        card.className = 'result-card';
        card.innerHTML = `
            <div class="result-top">
                <div class="rank-badge ${rankClass}">${rankLabel}</div>
                <div>
                    <div class="result-name">${r.candidate_name}</div>
                    <div class="result-meta">${r.email||'No email'} • ${r.years_of_experience||0} yrs exp • ${r.education_level||'N/A'}</div>
                </div>
                <div class="result-score">
                    <div class="score-big">${pct(r.total_score)}</div>
                    <div class="score-label">Overall Score</div>
                </div>
            </div>
            <div class="score-bars">
                ${[['Skills',r.skills_score],['Experience',r.experience_score],['Education',r.education_score],['Keywords',r.keywords_score],['Achievements',r.achievements_score]].map(([label,val])=>`
                <div class="score-bar-item">
                    <div class="sbi-label">${label}</div>
                    <div class="sbi-track"><div class="sbi-fill" style="width:${pct(val)};background:${barColor(val)}"></div></div>
                    <div class="sbi-val">${pct(val)}</div>
                </div>`).join('')}
            </div>
            ${explHtml ? `<div class="explanation-grid">${explHtml}</div>` : ''}
            <div class="skills-matched">${matchedSkills}${missingSkills}</div>`;
        area.appendChild(card);
    });
}

async function exportPDF() {
    if (!currentRankingId) return;
    window.open(`/api/export/ranking/${currentRankingId}`, '_blank');
}

// Auto-trigger if job pre-selected
window.addEventListener('DOMContentLoaded', () => {
    if (document.getElementById('rankJobSelect').value) {
        document.getElementById('weightsPanel').style.display = '';
    }
});
</script>
{% endblock %}
