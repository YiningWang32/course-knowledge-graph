/** 共享 API 与工具函数 */

const API_BASE = '/api';

async function api(path, options = {}) {
    const url = API_BASE + path;
    const config = {
        credentials: 'include',
        headers: { 'Content-Type': 'application/json' },
        ...options,
    };
    if (config.body && typeof config.body === 'object') {
        config.body = JSON.stringify(config.body);
    }
    const res = await fetch(url, config);
    const data = await res.json();
    if (!res.ok) throw new Error(data.error || '请求失败');
    return data;
}

function getQueryParam(name) {
    const params = new URLSearchParams(window.location.search);
    return params.get(name);
}

function renderStars(score) {
    let html = '<span class="stars">';
    for (let i = 1; i <= 5; i++) {
        html += i <= score ? '★' : '<span class="empty">★</span>';
    }
    html += '</span>';
    return html;
}

function formatDate(dateStr) {
    const d = new Date(dateStr);
    return d.toLocaleDateString('zh-CN', { year: 'numeric', month: 'short', day: 'numeric' });
}
