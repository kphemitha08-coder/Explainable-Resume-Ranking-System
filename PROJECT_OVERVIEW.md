{% extends "base.html" %}
{% block title %}Resumes{% endblock %}
{% block breadcrumb %}Resumes{% endblock %}

{% block extra_css %}
<style>
    .upload-card { background:var(--white); box-shadow:0 2px 8px rgba(0,0,0,0.3);border:1px solid var(--border);border-radius:var(--radius-lg);padding:26px;box-shadow:var(--shadow);margin-bottom:24px; }
    .upload-card-title { font-size:0.95rem;font-weight:700;color:#fff;margin-bottom:18px; }

    .method-tabs { display:flex;gap:6px;margin-bottom:18px; }
    .method-tab { padding:8px 16px;border-radius:8px;border:1.5px solid var(--border);background:none;color:var(--muted);font-size:0.84rem;cursor:pointer;font-family:var(--font);font-weight:500;transition:all 0.15s; }
    .method-tab.active { background:var(--accent-light);color:var(--accent);border-color:rgba(212,38,192,0.3);font-weight:600; }

    .drop-zone { border:2px dashed var(--border2);border-radius:12px;transition:all 0.15s;margin-bottom:14px; }
    .drop-zone:hover, .drop-zone.drag-over { border-color:var(--accent);background:rgba(108,99,255,0.08); }
    .drop-placeholder { text-align:center;padding:36px 20px;cursor:pointer; }
    .drop-icon { font-size:2.2rem;margin-bottom:10px; }
    .drop-placeholder h3 { font-size:0.9rem;color:#fff;margin-bottom:4px;font-weight:600; }
    .drop-placeholder p { font-size:0.78rem;color:var(--muted); }

    .file-preview { padding:14px; }
    .file-info-row { display:flex;align-items:center;gap:10px;background:rgba(255,255,255,0.05);padding:10px 14px;border-radius:9px;border:1px solid var(--border); }
    .file-icon-big { font-size:1.4rem; }
    .file-name { font-size:0.84rem;color:#fff;font-weight:600; }
    .file-size-text { font-size:0.72rem;color:var(--muted);margin-top:2px; }

    .bulk-divider { text-align:center;position:relative;margin:18px 0; }
    .bulk-divider::before { content:'';position:absolute;top:50%;left:0;right:0;height:1px;background:var(--border); }
    .bulk-divider span { position:relative;background:var(--white);padding:0 12px;font-size:0.75rem;color:var(--muted); }

    .bulk-drop { border:2px dashed var(--border2);border-radius:12px;padding:22px;text-align:center;cursor:pointer;display:flex;flex-direction:column;align-items:center;gap:5px;transition:all 0.15s; }
    .bulk-drop:hover { border-color:var(--accent);background:rgba(108,99,255,0.08); }

    .resume-list-item { background:var(--white); box-shadow:0 1px 4px rgba(0,0,0,0.3);border:1px solid var(--border);border-radius:var(--radius);padding:16px 18px;box-shadow:var(--shadow);display:flex;align-items:center;gap:14px;transition:border-color 0.15s; }
    .resume-list-item:hover { border-color:var(--accent); }
    .resume-icon { font-size:1.5rem;flex-shrink:0; }
    .resume-info { flex:1; }
    .resume-name { font-size:0.9rem;font-weight:600;color:#fff; }
    .resume-meta { font-size:0.75rem;color:var(--muted);margin-top:2px; }
    .resume-skills { display:flex;flex-wrap:wrap;gap:4px;margin-top:6px; }
    .rs-chip { background:var(--accent-light);color:var(--accent);padding:2px 7px;border-radius:20px;font-size:0.68rem;font-weight:600; }
</style>
{% endblock %}

{% block content %}
<div class="page-header">
    <div>
        <div class="page-title">📄 Resumes</div>
        <div class="page-subtitle">Upload and manage candidate resumes</div>
    </div>
</div>

<div class="upload-card">
    <div class="upload-card-title">Upload Resume</div>

    <div class="form-group">
        <label>Select Job *</label>
        <select id="resumeJobSelect" class="form-control">
            <option value="">Choose a job...</option>
            {% for job in jobs %}
            <option value="{{ job._id }}" {% if selected_job == job._id|string %}selected{% endif %}>{{ job.title }}</option>
            {% endfor %}
        </select>
    </div>

    <div class="method-tabs">
        <button class="method-tab active" id="tabFile" onclick="switchMethod('file')">📎 Upload File</button>
        <button class="method-tab" id="tabText" onclick="switchMethod('text')">📝 Paste Text</button>
    </div>

    <!-- File upload -->
    <div id="fileSection">
        <div class="drop-zone" id="dropZone">
            <input type="file" id="resumeFileInput" accept=".pdf,.docx,.doc,.txt" style="display:none" onchange="handleFileSelect(event)">
            <div class="drop-placeholder" id="dropPlaceholder" onclick="document.getElementById('resumeFileInput').click()">
                <div class="drop-icon">📄</div>
                <h3>Click to upload or drag & drop</h3>
                <p>PDF, DOCX, DOC, TXT — max 16MB</p>
            </div>
            <div class="file-preview" id="filePreview" style="display:none">
                <div class="file-info-row">
                    <span class="file-icon-big">📄</span>
                    <div style="flex:1">
                        <div class="file-name" id="selectedFileName"></div>
                        <div class="file-size-text" id="selectedFileSize"></div>
                    </div>
                    <button style="background:none;border:none;cursor:pointer;color:var(--muted2);font-size:1rem" onclick="clearFile()">✕</button>
                </div>
            </div>
        </div>
        <button class="btn btn-primary btn-large" onclick="uploadFile()">📤 Upload Resume</button>
    </div>

    <!-- Text paste -->
    <div id="textSection" style="display:none">
        <div class="form-group">
            <label>Resume Text</label>
            <textarea id="resumeText" class="form-control" style="min-height:180px" placeholder="Paste the full resume text here...&#10;&#10;Example:&#10;Jane Smith&#10;jane@email.com&#10;&#10;Experience: 5 years in data science..."></textarea>
        </div>
        <button class="btn btn-primary btn-large" onclick="uploadText()">📤 Upload Text</button>
    </div>

    <!-- Bulk -->
    <div class="bulk-divider"><span>— or bulk upload —</span></div>
    <div class="bulk-drop" id="bulkDrop" onclick="document.getElementById('bulkInput').click()">
        <input type="file" id="bulkInput" accept=".pdf,.docx,.doc,.txt" multiple style="display:none" onchange="handleBulkSelect(event)">
        <span style="font-size:1.8rem">📂</span>
        <strong style="font-size:0.9rem;color:var(--text)">Bulk Upload</strong>
        <span style="font-size:0.76rem;color:var(--muted)">Select multiple files at once</span>
    </div>
    <div id="bulkPreview" style="margin-top:10px;display:flex;flex-direction:column;gap:6px"></div>
    <button class="btn btn-primary" id="bulkBtn" style="display:none;width:100%;margin-top:10px;justify-content:center" onclick="doBulkUpload()">📤 Upload All Files</button>
</div>

<!-- Resume list -->
{% if resumes %}
<div style="margin-bottom:12px">
    <div class="section-label" style="margin-bottom:0">Uploaded Resumes ({{ resumes|length }})</div>
</div>
<div style="display:flex;flex-direction:column;gap:10px">
    {% for r in resumes %}
    <div class="resume-list-item">
        <span class="resume-icon">📄</span>
        <div class="resume-info">
            <div class="resume-name">{{ r.parsed_data.name or r.filename or 'Unknown' }}</div>
            <div class="resume-meta">
                {{ r.parsed_data.email or 'No email' }} •
                {{ r.parsed_data.experience_years or 0 }} yrs experience •
                {{ r.parsed_data.education or 'N/A' }} •
                Uploaded {{ r.uploaded_at[:10] if r.uploaded_at else '' }}
            </div>
            {% if r.parsed_data.skills %}
            <div class="resume-skills">
                {% for skill in r.parsed_data.skills[:6] %}<span class="rs-chip">{{ skill }}</span>{% endfor %}
                {% if r.parsed_data.skills|length > 6 %}<span class="rs-chip" style="background:var(--surface2);color:var(--muted)">+{{ r.parsed_data.skills|length - 6 }}</span>{% endif %}
            </div>
            {% endif %}
        </div>
    </div>
    {% endfor %}
</div>
{% endif %}
{% endblock %}

{% block extra_js %}
<script>
let selectedFile = null;
let bulkFiles = [];

function switchMethod(m) {
    document.getElementById('fileSection').style.display = m==='file' ? '' : 'none';
    document.getElementById('textSection').style.display = m==='text' ? '' : 'none';
    document.getElementById('tabFile').classList.toggle('active', m==='file');
    document.getElementById('tabText').classList.toggle('active', m==='text');
}

function handleFileSelect(e) {
    selectedFile = e.target.files[0];
    if (!selectedFile) return;
    document.getElementById('dropPlaceholder').style.display = 'none';
    document.getElementById('filePreview').style.display = '';
    document.getElementById('selectedFileName').textContent = selectedFile.name;
    document.getElementById('selectedFileSize').textContent = (selectedFile.size/1024/1024).toFixed(2) + ' MB';
}

function clearFile() {
    selectedFile = null;
    document.getElementById('resumeFileInput').value = '';
    document.getElementById('dropPlaceholder').style.display = '';
    document.getElementById('filePreview').style.display = 'none';
}

async function uploadFile() {
    const jobId = document.getElementById('resumeJobSelect').value;
    if (!jobId) { showToast('❌ Please select a job first'); return; }
    if (!selectedFile) { showToast('❌ Please select a file'); return; }
    showLoading();
    try {
        const fd = new FormData();
        fd.append('resume_file', selectedFile);
        fd.append('job_id', jobId);
        const res = await fetch('/api/resumes', { method:'POST', body: fd });
        const d = await res.json();
        if (d.success) { showToast('✅ Resume uploaded!'); setTimeout(() => location.reload(), 800); }
        else showToast('❌ ' + d.error);
    } catch(e) { showToast('❌ Upload failed'); } finally { hideLoading(); }
}

async function uploadText() {
    const jobId = document.getElementById('resumeJobSelect').value;
    const text = document.getElementById('resumeText').value.trim();
    if (!jobId) { showToast('❌ Please select a job first'); return; }
    if (!text) { showToast('❌ Please paste resume text'); return; }
    showLoading();
    try {
        const res = await fetch('/api/resumes', { method:'POST', headers:{'Content-Type':'application/json'}, body: JSON.stringify({job_id: jobId, resume_text: text}) });
        const d = await res.json();
        if (d.success) { showToast('✅ Resume uploaded!'); setTimeout(() => location.reload(), 800); }
        else showToast('❌ ' + d.error);
    } catch(e) { showToast('❌ Upload failed'); } finally { hideLoading(); }
}

function handleBulkSelect(e) {
    bulkFiles = Array.from(e.target.files);
    const preview = document.getElementById('bulkPreview');
    preview.innerHTML = bulkFiles.map(f=>`<div style="display:flex;align-items:center;gap:8px;padding:8px 12px;background:var(--surface2);border-radius:8px;font-size:0.82rem"><span>📄</span><span style="flex:1;color:var(--text2)">${f.name}</span><span style="color:var(--muted)">${(f.size/1024).toFixed(0)} KB</span></div>`).join('');
    document.getElementById('bulkBtn').style.display = bulkFiles.length ? 'flex' : 'none';
}

async function doBulkUpload() {
    const jobId = document.getElementById('resumeJobSelect').value;
    if (!jobId) { showToast('❌ Please select a job first'); return; }
    if (!bulkFiles.length) return;
    showLoading();
    try {
        const fd = new FormData();
        fd.append('job_id', jobId);
        bulkFiles.forEach(f => fd.append('files', f));
        const res = await fetch('/api/resumes/bulk', { method:'POST', body: fd });
        const d = await res.json();
        if (d.success) { showToast(`✅ Uploaded ${d.uploaded}, failed ${d.failed}`); setTimeout(() => location.reload(), 1000); }
        else showToast('❌ ' + d.error);
    } catch(e) { showToast('❌ Upload failed'); } finally { hideLoading(); }
}

// Drag and drop
const dz = document.getElementById('dropZone');
dz.addEventListener('dragover', e => { e.preventDefault(); dz.classList.add('drag-over'); });
dz.addEventListener('dragleave', () => dz.classList.remove('drag-over'));
dz.addEventListener('drop', e => {
    e.preventDefault(); dz.classList.remove('drag-over');
    const f = e.dataTransfer.files[0];
    if (f) { selectedFile = f; document.getElementById('dropPlaceholder').style.display='none'; document.getElementById('filePreview').style.display=''; document.getElementById('selectedFileName').textContent=f.name; document.getElementById('selectedFileSize').textContent=(f.size/1024/1024).toFixed(2)+' MB'; }
});
</script>
{% endblock %}
