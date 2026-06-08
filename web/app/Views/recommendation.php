<?= $this->extend('layout/template') ?>

<?= $this->section('head') ?>
<link rel="stylesheet" href="https://unpkg.com/leaflet@1.9.4/dist/leaflet.css">
<style>
    :root {
        --crimson-red: #B91C1C;
        --crimson-dark: #7f1d1d;
        --crimson-light: #FEF2F2;
        --crimson-border: #fecaca;
        --ink: #0f0f0f;
        --muted: #64748b;
        --border: #e5e7eb;
        --white: #ffffff;
        --bg: #fafaf9;
    }

    /* ── PAGE SHELL ── */
    .rec-page { background: var(--bg); }

    /* ── HEADER BAND ── */
    .rec-header {
        background: var(--ink);
        position: relative;
        overflow: hidden;
        padding: 52px 0 44px;
    }

    .rec-header__grid {
        position: absolute;
        inset: 0;
        background-image:
            linear-gradient(rgba(255,255,255,0.03) 1px, transparent 1px),
            linear-gradient(90deg, rgba(255,255,255,0.03) 1px, transparent 1px);
        background-size: 40px 40px;
    }

    .rec-header__glow {
        position: absolute;
        bottom: -60px;
        right: -40px;
        width: 280px;
        height: 280px;
        background: var(--crimson-red);
        border-radius: 50%;
        opacity: 0.10;
        filter: blur(60px);
        pointer-events: none;
    }

    .rec-header__inner {
        position: relative;
        z-index: 2;
        display: flex;
        align-items: flex-end;
        justify-content: space-between;
        gap: 24px;
        flex-wrap: wrap;
    }

    .rec-header__eyebrow {
        display: inline-flex;
        align-items: center;
        gap: 8px;
        font-size: 11px;
        font-weight: 700;
        letter-spacing: 0.14em;
        text-transform: uppercase;
        color: var(--crimson-red);
        margin-bottom: 14px;
    }

    .rec-header__eyebrow::before {
        content: '';
        width: 22px;
        height: 2px;
        background: var(--crimson-red);
        border-radius: 2px;
        display: block;
    }

    .rec-header__title {
        font-size: clamp(28px, 4vw, 48px);
        font-weight: 800;
        color: #fff;
        letter-spacing: -0.025em;
        line-height: 1.1;
        margin: 0 0 10px;
    }

    .rec-header__sub {
        font-size: 14px;
        font-weight: 300;
        color: rgba(255,255,255,0.45);
        max-width: 480px;
        line-height: 1.65;
        margin: 0;
    }

    /* Filter controls */
    .rec-controls {
        display: flex;
        flex-direction: column;
        gap: 10px;
        min-width: 280px;
        flex-shrink: 0;
    }

    .rec-input {
        height: 46px;
        border-radius: 10px;
        border: 1px solid rgba(255,255,255,0.12);
        background: rgba(255,255,255,0.07);
        color: #fff;
        padding: 0 14px;
        font-size: 14px;
        outline: none;
        transition: border-color 0.2s, background 0.2s;
        width: 100%;
    }

    .rec-input::placeholder { color: rgba(255,255,255,0.35); }
    .rec-input:focus { border-color: var(--crimson-red); background: rgba(255,255,255,0.10); }

    .rec-controls-row {
        display: flex;
        gap: 8px;
    }

    .rec-btn {
        height: 42px;
        border-radius: 10px;
        border: none;
        font-size: 13px;
        font-weight: 600;
        cursor: pointer;
        padding: 0 16px;
        white-space: nowrap;
        transition: all 0.2s;
    }

    .rec-btn-primary {
        background: var(--crimson-red);
        color: #fff;
        flex: 1;
    }

    .rec-btn-primary:hover { background: #991b1b; }

    .rec-btn-secondary {
        background: rgba(255,255,255,0.09);
        color: rgba(255,255,255,0.75);
        border: 1px solid rgba(255,255,255,0.12);
    }

    .rec-btn-secondary:hover { background: rgba(255,255,255,0.15); }
    .rec-btn-secondary.is-active { background: var(--crimson-red); color: #fff; border-color: var(--crimson-red); }

    /* ── STATUS BAR ── */
    .rec-statusbar {
        background: var(--white);
        border-bottom: 1px solid var(--border);
        padding: 10px 0;
    }

    .rec-statusbar__inner {
        display: flex;
        align-items: center;
        justify-content: space-between;
        gap: 16px;
        flex-wrap: wrap;
    }

    .rec-statusbar__loc {
        font-size: 13px;
        color: var(--muted);
        display: flex;
        align-items: center;
        gap: 6px;
    }

    .rec-statusbar__loc .dot {
        width: 8px;
        height: 8px;
        border-radius: 50%;
        background: #d1d5db;
        display: inline-block;
    }

    .rec-statusbar__loc .dot.active { background: #16a34a; animation: pulse-green 2s infinite; }

    @keyframes pulse-green {
        0%,100% { box-shadow: 0 0 0 0 rgba(22,163,74,0.3); }
        50%      { box-shadow: 0 0 0 5px rgba(22,163,74,0); }
    }

    .rec-statusbar__summary {
        font-size: 13px;
        color: var(--crimson-red);
        font-weight: 600;
    }

    /* ── MAIN CONTENT GRID ── */
    .rec-body {
        padding: 32px 0 60px;
    }

    .rec-layout {
        display: grid;
        grid-template-columns: 1fr 340px;
        gap: 24px;
        align-items: start;
    }

    /* ── RANKING LIST ── */
    .rec-rank-list { display: flex; flex-direction: column; gap: 16px; }

    /* ── RANK CARD ── */
    .rank-card {
        background: var(--white);
        border: 1px solid var(--border);
        border-radius: 16px;
        overflow: hidden;
        display: grid;
        grid-template-columns: 180px 1fr;
        transition: all 0.25s ease;
        position: relative;
    }

    .rank-card:hover {
        border-color: var(--crimson-border);
        box-shadow: 0 8px 28px rgba(185,28,28,0.10);
        transform: translateY(-3px);
    }

    /* Top-3 gold/silver/bronze accent */
    .rank-card[data-rank="1"] { border-color: #f59e0b; }
    .rank-card[data-rank="1"] .rank-num { color: #f59e0b; }
    .rank-card[data-rank="2"] { border-color: #94a3b8; }
    .rank-card[data-rank="2"] .rank-num { color: #94a3b8; }
    .rank-card[data-rank="3"] { border-color: #d97706; }
    .rank-card[data-rank="3"] .rank-num { color: #d97706; }

    /* Photo */
    .rank-card__photo {
        position: relative;
        overflow: hidden;
    }

    .rank-card__photo img {
        width: 100%;
        height: 100%;
        object-fit: cover;
        display: block;
        min-height: 160px;
    }

    /* Big rank number watermark on photo */
    .rank-num {
        position: absolute;
        bottom: -8px;
        left: 10px;
        font-size: 88px;
        font-weight: 900;
        line-height: 1;
        color: rgba(255,255,255,0.18);
        letter-spacing: -0.04em;
        pointer-events: none;
        user-select: none;
    }

    /* Badge on photo */
    .rank-badge {
        position: absolute;
        top: 10px;
        left: 10px;
        background: rgba(0,0,0,0.55);
        backdrop-filter: blur(4px);
        color: #fff;
        font-size: 11px;
        font-weight: 700;
        letter-spacing: 0.08em;
        text-transform: uppercase;
        padding: 4px 10px;
        border-radius: 100px;
    }

    .rank-card[data-rank="1"] .rank-badge { background: #f59e0b; color: #fff; }
    .rank-card[data-rank="2"] .rank-badge { background: #64748b; }
    .rank-card[data-rank="3"] .rank-badge { background: #d97706; }

    /* Card body */
    .rank-card__body {
        padding: 20px 22px;
        display: flex;
        flex-direction: column;
        justify-content: space-between;
        gap: 12px;
    }

    .rank-card__top { flex: 1; }

    .rank-card__name {
        font-size: 17px;
        font-weight: 800;
        color: var(--ink);
        margin: 0 0 4px;
        line-height: 1.3;
        letter-spacing: -0.01em;
    }

    .rank-card__addr {
        font-size: 13px;
        color: var(--muted);
        margin: 0 0 12px;
        line-height: 1.5;
    }

    .rank-card__pills {
        display: flex;
        flex-wrap: wrap;
        gap: 6px;
        margin-bottom: 10px;
    }

    .rank-pill {
        background: var(--crimson-light);
        color: var(--crimson-red);
        font-size: 11px;
        font-weight: 600;
        padding: 3px 10px;
        border-radius: 100px;
        border: 1px solid var(--crimson-border);
    }

    .rank-pill-neutral {
        background: #f1f5f9;
        color: #475569;
        font-size: 11px;
        font-weight: 600;
        padding: 3px 10px;
        border-radius: 100px;
    }

    /* Score row */
    .rank-score-row {
        display: flex;
        align-items: center;
        gap: 14px;
    }

    .rank-score {
        display: flex;
        align-items: baseline;
        gap: 3px;
    }

    .rank-score__num {
        font-size: 28px;
        font-weight: 800;
        color: var(--crimson-red);
        line-height: 1;
        letter-spacing: -0.03em;
    }

    .rank-score__max {
        font-size: 13px;
        color: var(--muted);
        font-weight: 500;
    }

    .rank-score__stars {
        font-size: 14px;
        letter-spacing: 1px;
    }

    .rank-dist {
        margin-left: auto;
        font-size: 13px;
        color: var(--muted);
        display: flex;
        align-items: center;
        gap: 4px;
    }

    /* Card actions */
    .rank-card__actions {
        display: flex;
        gap: 8px;
    }

    .rank-card__actions .btn {
        font-size: 12px;
        padding: 6px 14px;
        border-radius: 8px;
        font-weight: 600;
    }

    /* ── SIDEBAR ── */
    .rec-sidebar { position: sticky; top: 20px; display: flex; flex-direction: column; gap: 20px; }

    .rec-map-box {
        background: var(--white);
        border: 1px solid var(--border);
        border-radius: 16px;
        overflow: hidden;
    }

    .rec-map-box__label {
        padding: 14px 16px 10px;
        font-size: 13px;
        font-weight: 700;
        color: var(--ink);
        border-bottom: 1px solid var(--border);
        display: flex;
        align-items: center;
        gap: 8px;
    }

    .rec-map-box__label::before {
        content: '';
        width: 8px;
        height: 8px;
        border-radius: 50%;
        background: var(--crimson-red);
        display: block;
        flex-shrink: 0;
    }

    #recommendation-map {
        height: 280px;
        width: 100%;
        display: block;
    }

    /* Insight box */
    .rec-insight {
        background: var(--ink);
        border-radius: 16px;
        padding: 22px 20px;
        color: #fff;
        position: relative;
        overflow: hidden;
    }

    .rec-insight::before {
        content: '✦';
        position: absolute;
        right: 16px;
        bottom: -10px;
        font-size: 80px;
        color: rgba(255,255,255,0.04);
        pointer-events: none;
    }

    .rec-insight__label {
        font-size: 10px;
        font-weight: 700;
        letter-spacing: 0.13em;
        text-transform: uppercase;
        color: var(--crimson-red);
        margin-bottom: 10px;
    }

    .rec-insight__text {
        font-size: 14px;
        color: rgba(255,255,255,0.60);
        line-height: 1.65;
        margin: 0;
    }

    .rec-insight__text strong {
        color: #fff;
        font-weight: 600;
    }

    /* ── USER LOCATION DOT ── */
    .user-location-marker span {
        display: block;
        width: 16px;
        height: 16px;
        background: #3B82F6;
        border: 3px solid white;
        border-radius: 50%;
        box-shadow: 0 0 0 4px rgba(59,130,246,0.22), 0 0 10px rgba(59,130,246,0.5);
    }

    /* ── EMPTY ── */
    .rec-empty {
        text-align: center;
        padding: 60px 24px;
        background: var(--white);
        border-radius: 16px;
        border: 1px solid var(--border);
    }

    .rec-empty__icon { font-size: 40px; margin-bottom: 14px; opacity: 0.3; }
    .rec-empty p { color: var(--muted); font-size: 15px; margin: 0; line-height: 1.6; }

    /* ── RESPONSIVE ── */
    @media (max-width: 991px) {
        .rec-layout { grid-template-columns: 1fr; }
        .rec-sidebar { position: static; }
        #recommendation-map { height: 240px; }
        .rank-card { grid-template-columns: 140px 1fr; }
    }

    @media (max-width: 600px) {
        .rec-header__inner { flex-direction: column; align-items: flex-start; }
        .rec-controls { min-width: 100%; width: 100%; }
        .rank-card { grid-template-columns: 1fr; }
        .rank-card__photo img { min-height: 180px; max-height: 200px; }
        .rank-num { font-size: 64px; bottom: 0; }
    }
</style>
<?= $this->endSection() ?>

<?= $this->section('content') ?>
<div class="rec-page">

    <!-- ── HEADER ── -->
    <div class="rec-header">
        <div class="rec-header__grid"></div>
        <div class="rec-header__glow"></div>
        <div class="container">
            <div class="rec-header__inner">
                <div>
                    <div class="rec-header__eyebrow">Recommendation Engine</div>
                    <h1 class="rec-header__title">Bengkel terbaik<br>untuk kamu</h1>
                    <p class="rec-header__sub">Urutan dihitung dari kombinasi jarak, rating, dan jumlah ulasan. Aktifkan lokasi agar hasilnya lebih personal.</p>
                </div>
                <div class="rec-controls">
                    <input id="recommendation-query" type="text" class="rec-input" placeholder="Filter nama, kecamatan, layanan…">
                    <div class="rec-controls-row">
                        <button type="button" id="recommendation-search-btn" class="rec-btn rec-btn-primary">
                            <i class="bi bi-arrow-clockwise"></i> Perbarui
                        </button>
                        <button type="button" id="recommendation-locate-btn" class="rec-btn rec-btn-secondary">
                            <i class="bi bi-geo-alt-fill"></i> Lokasi
                        </button>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <!-- ── STATUS BAR ── -->
    <div class="rec-statusbar">
        <div class="container">
            <div class="rec-statusbar__inner">
                <div class="rec-statusbar__loc">
                    <span class="dot" id="loc-dot"></span>
                    <span id="recommendation-location-status">Lokasi realtime membuat rekomendasi lebih akurat.</span>
                </div>
                <div class="rec-statusbar__summary" id="recommendation-summary">
                    Memuat rekomendasi terbaik…
                </div>
            </div>
        </div>
    </div>

    <!-- ── BODY ── -->
    <section class="rec-body">
        <div class="container">
            <div class="rec-layout">

                <!-- Ranking list -->
                <div id="recommendation-results" class="rec-rank-list"></div>

                <!-- Sidebar -->
                <aside class="rec-sidebar">
                    <div class="rec-map-box">
                        <div class="rec-map-box__label">Sebaran bengkel di peta</div>
                        <div id="recommendation-map"></div>
                    </div>

                    <div class="rec-insight">
                        <div class="rec-insight__label">Cara kerja ranking</div>
                        <p class="rec-insight__text">
                            Urutan dihitung dari <strong>skor gabungan</strong> antara <strong>jarak terdekat</strong>, <strong>rating bintang</strong>, dan <strong>jumlah ulasan</strong>. Aktifkan GPS agar jarak dihitung dari posisi realtime kamu.
                        </p>
                    </div>
                </aside>

            </div>
        </div>
    </section>

</div>
<?= $this->endSection() ?>

<?= $this->section('scripts') ?>
<script src="https://unpkg.com/leaflet@1.9.4/dist/leaflet.js"></script>
<script>
(() => {
    const initialBengkel = <?= json_encode($initialBengkel, JSON_UNESCAPED_SLASHES | JSON_UNESCAPED_UNICODE) ?>;
    const endpoint = '/api/bengkel';
    const queryInput    = document.getElementById('recommendation-query');
    const searchButton  = document.getElementById('recommendation-search-btn');
    const locateButton  = document.getElementById('recommendation-locate-btn');
    const resultsNode   = document.getElementById('recommendation-results');
    const locationStatus = document.getElementById('recommendation-location-status');
    const summaryNode   = document.getElementById('recommendation-summary');
    const locDot        = document.getElementById('loc-dot');

    let bengkelList  = Array.isArray(initialBengkel) ? initialBengkel : [];
    let userLocation = null;
    let userMarker   = null;
    const markers    = new Map();

    const map = L.map('recommendation-map', { zoomControl: true }).setView([3.5952, 98.6722], 12);
    L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', {
        maxZoom: 19,
        attribution: '&copy; OpenStreetMap contributors'
    }).addTo(map);

    function escapeHtml(v) {
        return String(v ?? '')
            .replaceAll('&','&amp;').replaceAll('<','&lt;').replaceAll('>','&gt;')
            .replaceAll('"','&quot;').replaceAll("'","&#039;");
    }

    function formatDist(item) {
        if (item.jarak_km == null) return null;
        return `${Number(item.jarak_km).toFixed(1)} km`;
    }

    function stars(rating) {
        const r = Math.round(Number(rating));
        return '★'.repeat(r) + '☆'.repeat(5 - r);
    }

    function rankLabel(i) {
        if (i === 0) return '🥇 Terbaik';
        if (i === 1) return '🥈 #2';
        if (i === 2) return '🥉 #3';
        return `#${i + 1}`;
    }

    function renderMarkers(items) {
        markers.forEach(m => m.remove());
        markers.clear();
        items.forEach(item => {
            if (item.lat == null || item.lon == null) return;
            const marker = L.marker([item.lat, item.lon]).addTo(map);
            marker.bindPopup(`<strong>${escapeHtml(item.nama_bengkel)}</strong><br>⭐ ${Number(item.rating).toFixed(1)}`);
            markers.set(item.id, marker);
        });
    }

    function renderList(items) {
        if (!items.length) {
            resultsNode.innerHTML = `
                <div class="rec-empty">
                    <div class="rec-empty__icon">🔍</div>
                    <p><strong>Belum ada rekomendasi</strong><br>Coba ubah filter atau aktifkan lokasi realtime.</p>
                </div>`;
            return;
        }

        resultsNode.innerHTML = items.map((item, i) => {
            const img   = item.thumbnail || item.foto_utama || 'https://placehold.co/360x220/B91C1C/white?text=UrBeng';
            const dist  = formatDist(item);
            const rank1 = i + 1;
            return `
            <article class="rank-card" data-rank="${rank1}">
                <div class="rank-card__photo">
                    <img src="${escapeHtml(img)}" alt="${escapeHtml(item.nama_bengkel)}" loading="lazy">
                    <span class="rank-badge">${rankLabel(i)}</span>
                    <span class="rank-num">${rank1}</span>
                </div>
                <div class="rank-card__body">
                    <div class="rank-card__top">
                        <!-- Judul dibuat bisa di-klik -->
                        <h3 class="rank-card__name">
                            <a href="/workshop/${item.id}" class="text-dark text-decoration-none stretched-link-hover">
                                ${escapeHtml(item.nama_bengkel)}
                            </a>
                        </h3>
                        <p class="rank-card__addr">${escapeHtml(item.alamat)}, ${escapeHtml(item.kecamatan)}</p>
                        <div class="rank-card__pills">
                            <span class="rank-pill">🛠️ ${escapeHtml(item.jenis_layanan)}</span>
                            <span class="rank-pill-neutral">🕒 ${escapeHtml(item.jam_operasional)}</span>
                        </div>
                    </div>
                    <div>
                        <div class="rank-score-row">
                            <div class="rank-score">
                                <span class="rank-score__num">${Number(item.rating).toFixed(1)}</span>
                                <span class="rank-score__max">/ 5</span>
                            </div>
                            <span class="rank-score__stars">${stars(item.rating)}</span>
                            ${dist ? `<span class="rank-dist"><i class="bi bi-geo"></i> ${dist}</span>` : ''}
                        </div>
                        <div class="rank-card__actions mt-3">
                            <!-- Tombol diarahkan ke halaman detail -->
                            <a href="/workshop/${item.id}" class="btn btn-danger btn-sm">
                                <i class="bi bi-info-circle"></i> Detail & Review
                            </a>
                            <button type="button" class="btn btn-outline-secondary btn-sm focus-recommendation" data-bengkel-id="${item.id}">
                                <i class="bi bi-pin-map"></i> Fokus Peta
                            </button>
                        </div>
                    </div>
                </div>
            </article>`;
        }).join('');
    }

    function renderAll(items) {
        renderMarkers(items);
        renderList(items);
    }

    async function fetchRecommendations() {
        const params = new URLSearchParams();
        const q = queryInput.value.trim();
        if (q) params.set('q', q);
        params.set('mode', 'recommendation');
        params.set('limit', '12');
        if (userLocation) {
            params.set('lat', userLocation.lat);
            params.set('lng', userLocation.lng);
        }
        const res = await fetch(`${endpoint}?${params}`);
        if (!res.ok) throw new Error('fetch failed');
        const payload = await res.json();
        bengkelList = Array.isArray(payload.bengkel) ? payload.bengkel : [];
        renderAll(bengkelList);

        summaryNode.textContent = bengkelList.length
            ? (userLocation
                ? `Rekomendasi diperbarui dengan GPS · Teratas: ${bengkelList[0].nama_bengkel}`
                : `Berbasis rating · Teratas: ${bengkelList[0].nama_bengkel}`)
            : 'Belum ada rekomendasi untuk filter ini.';
    }

    function setUserMarker(lat, lng) {
        if (!userMarker) {
            userMarker = L.marker([lat, lng], {
                icon: L.divIcon({ className: 'user-location-marker', html: '<span></span>', iconSize: [16, 16] })
            }).addTo(map);
        }
        userMarker.setLatLng([lat, lng]).bindPopup('Lokasi Anda');
    }

    function activateLocation() {
        if (!navigator.geolocation) { locationStatus.textContent = 'Browser tidak mendukung geolocation.'; return; }
        locationStatus.textContent = 'Mengambil lokasi…';
        navigator.geolocation.getCurrentPosition(async (pos) => {
            userLocation = { lat: pos.coords.latitude, lng: pos.coords.longitude };
            setUserMarker(userLocation.lat, userLocation.lng);
            locDot.classList.add('active');
            locateButton.classList.add('is-active');
            locationStatus.innerHTML = `<strong>GPS Aktif</strong> · ${userLocation.lat.toFixed(4)}, ${userLocation.lng.toFixed(4)}`;
            await fetchRecommendations();
            const group = L.featureGroup([...markers.values(), userMarker].filter(Boolean));
            if (group.getLayers().length) map.fitBounds(group.getBounds(), { padding: [24, 24], maxZoom: 14 });
        }, (err) => {
            locationStatus.textContent = `Lokasi tidak tersedia: ${err.message}`;
        }, { enableHighAccuracy: true, timeout: 15000, maximumAge: 5000 });
    }

    searchButton.addEventListener('click', async () => {
        try { await fetchRecommendations(); }
        catch (_) { summaryNode.textContent = 'Gagal memuat rekomendasi.'; }
    });

    locateButton.addEventListener('click', activateLocation);

    resultsNode.addEventListener('click', (e) => {
        const btn = e.target.closest('.focus-recommendation');
        if (!btn) return;
        const marker = markers.get(Number(btn.dataset.bengkelId));
        if (marker) { map.setView(marker.getLatLng(), 15); marker.openPopup(); }
    });

    renderAll(bengkelList);
    summaryNode.textContent = bengkelList.length
        ? `Berbasis rating · Teratas: ${bengkelList[0].nama_bengkel}`
        : 'Memuat rekomendasi…';
})();
</script>
<?= $this->endSection() ?>