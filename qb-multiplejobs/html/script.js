const app = document.getElementById('app');
const title = document.getElementById('title');
const category = document.getElementById('category');
const jobsContainer = document.getElementById('jobs');
const successOverlay = document.getElementById('successOverlay');
const successMessage = document.getElementById('successMessage');
let successTimer = null;

const post = (name, data = {}) => {
    fetch(`https://${GetParentResourceName()}/${name}`, {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json; charset=UTF-8'
        },
        body: JSON.stringify(data)
    });
};

const escapeHtml = value => String(value ?? '').replace(/[&<>'"]/g, character => ({
    '&': '&amp;',
    '<': '&lt;',
    '>': '&gt;',
    "'": '&#039;',
    '"': '&quot;'
}[character]));

const renderJobs = jobs => {
    jobsContainer.innerHTML = '';

    if (!jobs || jobs.length < 1) {
        jobsContainer.innerHTML = '<p class="empty">No jobs available</p>';
        return;
    }

    jobs.forEach(job => {
        const card = document.createElement('article');
        card.className = 'card';

        const buttonText = job.active ? '✓ SELECTED' : '✓ SELECT';
        const activeClass = job.active ? ' active' : '';

        card.innerHTML = `
            <div class="card-head">
                <div class="job-icon">∞</div>
                <h2 class="job-title">${escapeHtml(job.label)}</h2>
            </div>
            <p class="description">${escapeHtml(job.description)}</p>
            <div class="stats">
                <div class="stat">
                    <div class="stat-icon">$</div>
                    <div class="stat-text">Salary: <span>${escapeHtml(job.salary)}</span></div>
                </div>
                <div class="stat">
                    <div class="stat-icon">☆</div>
                    <div class="stat-text">Rank: <span>${escapeHtml(job.rank)}</span></div>
                </div>
                <div class="stat">
                    <div class="stat-icon">●</div>
                    <div class="stat-text">Active: <span>${job.active ? '1' : '0'}</span></div>
                </div>
            </div>
            <div class="actions">
                <button class="select-btn${activeClass}" data-index="${escapeHtml(job.index)}">${buttonText}</button>
            </div>
        `;

        const button = card.querySelector('.select-btn');
        button.addEventListener('click', () => {
            post('selectJob', {
                index: job.index
            });
        });

        jobsContainer.appendChild(card);
    });
};

const openMenu = data => {
    title.textContent = data.title || 'Multiple Jobs';
    category.textContent = data.category || 'Whitelist Jobs';
    renderJobs(data.jobs || []);
    app.classList.remove('hidden');
};

const closeMenu = () => {
    app.classList.add('hidden');
};

const showSuccess = message => {
    successMessage.textContent = message || 'Job changed successfully';
    successOverlay.classList.remove('hidden');

    if (successTimer) {
        clearTimeout(successTimer);
    }

    successTimer = setTimeout(() => {
        successOverlay.classList.add('hidden');
        successTimer = null;
    }, 3000);
};

window.addEventListener('message', event => {
    const payload = event.data || {};

    if (payload.action === 'open') {
        openMenu(payload.data || {});
        return;
    }

    if (payload.action === 'close') {
        closeMenu();
        return;
    }

    if (payload.action === 'success') {
        showSuccess(payload.message);
    }
});

window.addEventListener('keydown', event => {
    if (event.key === 'Escape') {
        post('close');
    }
});
