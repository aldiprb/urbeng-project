<?= $this->extend('layout/template') ?>

<?= $this->section('head') ?>
<link rel="stylesheet" href="https://unpkg.com/leaflet@1.9.4/dist/leaflet.css">

<style>
    :root {
        --crimson-red: #B91C1C;
        --crimson-dark: #991B1B;
        --crimson-light: #FEF2F2;
        --crimson-border: #fecaca;
        --ink: #111111;
        --muted: #64748b;
        --border: #e5e7eb;
        --white: #ffffff;
        --surface: #f9fafb;
    }

    /* ── FULL-BLEED MAP LAYOUT ── */
    .fw-map-shell {
        position: relative;
        width: 100%;
        height: calc(100vh - 64px);
        min-height: 600px;
        overflow: hidden;
        background: #e8e0d8;
    }

    #find-workshop-map {
        position: absolute;
        inset: 0;
        width: 100%;
        height: 100%;
        z-index: 1;
    }

    /* ── FLOATING TOP BAR ── */
    .fw-topbar {
        position: absolute;
        top: 20px;
        left: 50%;
        transform: translateX(-50%);
        z-index: 10;
        width: calc(100% - 40px);
        max-width: 680px;
        display: flex;
        gap: 10px;
        align-items: center;
    }

    .fw-search-wrap {
        flex: 1;
        position: relative;
    }

    .fw-search-wrap .fw-search-icon {
        position: absolute;
        left: 16px;
        top: 50%;
        transform: translateY(-50%);
        color: var(--muted);
        font-size: 16px;
        pointer-events: none;
        z-index: 1;
    }

    .fw-search-input {
        width: 100%;
        height: 52px;
        border-radius: 14px;
        border: none;
        background: var(--white);
        box-shadow: 0 4px 20px rgba(0,0,0,0.18);
        padding: 0 16px 0 46px;
        font-size: 15px;
        color: var(--ink);
        outline: none;
        transition: box-shadow 0.2s;
    }

    .fw-search-input:focus {
        box-shadow: 0 4px 24px rgba(185,28,28,0.22), 0 0 0 2px var(--crimson-red);
    }

    .fw-search-input::placeholder {
        color: #9ca3af;
    }

    .fw-topbar-btn {
        height: 52px;
        padding: 0 18px;
        border-radius: 14px;
        border: none;
        font-size: 14px;
        font-weight: 600;
        cursor: pointer;
        white-space: nowrap;
        box-shadow: 0 4px 20px rgba(0,0,0,0.15);
        transition: all 0.2s;
        display: flex;
        align-items: center;
        gap: 7px;
    }

    .fw-btn-primary {
        background: var(--crimson-red);
        color: #fff;
    }

    .fw-btn-primary:hover {
        background: var(--crimson-dark);
        transform: translateY(-1px);
    }

    .fw-btn-locate {
        background: var(--white);
        color: var(--ink);
    }

    .fw-btn-locate:hover {
        background: var(--crimson-light);
        color: var(--crimson-red);
        transform: translateY(-1px);
    }

    .fw-btn-locate.is-active {
        background: var(--crimson-red);
        color: #fff;
    }

    /* ── FLOATING STATUS CHIP ── */
    .fw-status-chip {
        position: absolute;
        top: 84px;
        left: 50%;
        transform: translateX(-50%);
        z-index: 10;
        background: rgba(255,255,255,0.96);
        backdrop-filter: blur(8px);
        -webkit-backdrop-filter: blur(8px);
        border-radius: 100px;
        padding: 8px 18px;
        box-shadow: 0 2px 12px rgba(0,0,0,0.12);
        font-size: 13px;
        color: var(--muted);
        display: flex;
        align-items: center;
        gap: 20px;
        white-space: nowrap;
        max-width: calc(100% - 40px);
        overflow: hidden;
    }

    .fw-status-chip #location-status {
        color: var(--muted);
    }

    .fw-status-chip #route-summary {
        color: var(--crimson-red);
        font-weight: 600;
    }

    /* ── RADIUS FILTER CONTROL ── */
    .fw-radius-control {
        position: absolute;
        top: 136px;
        left: 50%;
        transform: translateX(-50%);
        z-index: 10;
        display: flex;
        align-items: center;
        gap: 8px;
        background: rgba(255,255,255,0.96);
        backdrop-filter: blur(8px);
        -webkit-backdrop-filter: blur(8px);
        border-radius: 999px;
        padding: 8px;
        box-shadow: 0 2px 14px rgba(0,0,0,0.14);
    }

    .fw-radius-label {
        font-size: 12px;
        color: var(--muted);
        font-weight: 600;
        padding: 0 8px;
    }

    .fw-radius-btn {
        border: 1px solid var(--crimson-border);
        background: var(--white);
        color: var(--crimson-red);
        border-radius: 999px;
        padding: 7px 14px;
        font-size: 12px;
        font-weight: 700;
        cursor: pointer;
        transition: all 0.2s ease;
    }

    .fw-radius-btn:hover {
        background: var(--crimson-light);
        transform: translateY(-1px);
    }

    .fw-radius-btn.is-active {
        background: var(--crimson-red);
        color: #fff;
        border-color: var(--crimson-red);
    }

    /* ── SIDE PANEL ── */
    .fw-panel {
        position: absolute;
        top: 0;
        left: 0;
        bottom: 0;
        width: 380px;
        z-index: 5;
        display: flex;
        flex-direction: column;
        background: var(--white);
        box-shadow: 4px 0 24px rgba(0,0,0,0.12);
        transform: translateX(0);
        transition: transform 0.3s cubic-bezier(0.16, 1, 0.3, 1);
    }

    .fw-panel.is-collapsed {
        transform: translateX(-100%);
    }

    .fw-panel-head {
        padding: 18px 20px 14px;
        border-bottom: 1px solid var(--border);
        background: var(--white);
        flex-shrink: 0;
    }

    .fw-panel-head-top {
        display: flex;
        align-items: center;
        justify-content: space-between;
        margin-bottom: 6px;
    }

    .fw-panel-title {
        font-size: 15px;
        font-weight: 700;
        color: var(--ink);
        margin: 0;
    }

    .fw-panel-count {
        font-size: 12px;
        background: var(--crimson-light);
        color: var(--crimson-red);
        padding: 3px 10px;
        border-radius: 100px;
        font-weight: 600;
    }

    .fw-panel-sub {
        font-size: 12px;
        color: var(--muted);
        margin: 0;
    }

    .fw-workshop-list {
        overflow-y: auto;
        flex: 1;
        padding: 12px;
        scrollbar-width: thin;
        scrollbar-color: var(--crimson-border) transparent;
    }

    .fw-workshop-list::-webkit-scrollbar {
        width: 4px;
    }

    .fw-workshop-list::-webkit-scrollbar-track {
        background: transparent;
    }

    .fw-workshop-list::-webkit-scrollbar-thumb {
        background: var(--crimson-border);
        border-radius: 4px;
    }

    /* ── WORKSHOP CARD ── */
    .workshop-item {
        background: var(--white);
        border-radius: 12px;
        margin-bottom: 10px;
        border: 1px solid var(--border);
        overflow: hidden;
        transition: all 0.2s ease;
        cursor: default;
    }

    .workshop-item:hover {
        border-color: var(--crimson-red);
        box-shadow: 0 4px 16px rgba(185,28,28,0.10);
        transform: translateY(-2px);
    }

    .workshop-item.is-active {
        border: 2px solid var(--crimson-red);
        background: var(--crimson-light);
    }

    .workshop-thumb {
        width: 100%;
        height: 120px;
        object-fit: cover;
        display: block;
        background: #f3f4f6;
    }

    .workshop-card-body {
        padding: 12px 14px;
    }

    .workshop-card-top {
        display: flex;
        justify-content: space-between;
        align-items: flex-start;
        gap: 8px;
        margin-bottom: 6px;
    }

    .workshop-card-name {
        font-size: 14px;
        font-weight: 700;
        color: var(--ink);
        margin: 0 0 2px;
        line-height: 1.3;
    }

    .workshop-card-name a:hover {
        color: var(--crimson-red) !important;
    }

    .workshop-card-addr {
        font-size: 12px;
        color: var(--muted);
        margin: 0;
        line-height: 1.4;
    }

    .workshop-card-right {
        flex-shrink: 0;
        text-align: right;
    }

    .rating-pill {
        display: inline-block;
        background: var(--crimson-light);
        color: var(--crimson-red);
        padding: 3px 9px;
        border-radius: 100px;
        font-size: 12px;
        font-weight: 700;
    }

    .workshop-card-dist {
        font-size: 11px;
        color: var(--muted);
        margin-top: 3px;
    }

    .workshop-card-meta {
        display: flex;
        flex-direction: column;
        gap: 2px;
        margin-bottom: 10px;
        font-size: 12px;
        color: #4b5563;
    }

    .workshop-card-actions {
        display: flex;
        gap: 6px;
    }

    .workshop-card-actions .btn {
        font-size: 12px;
        padding: 5px 12px;
        border-radius: 8px;
    }

    /* ── TOGGLE PANEL BUTTON ── */
    .fw-toggle-panel {
        position: absolute;
        top: 50%;
        left: 380px;
        transform: translateY(-50%);
        z-index: 6;
        width: 28px;
        height: 56px;
        background: var(--white);
        border: none;
        border-radius: 0 10px 10px 0;
        box-shadow: 3px 0 10px rgba(0,0,0,0.12);
        cursor: pointer;
        display: flex;
        align-items: center;
        justify-content: center;
        color: var(--muted);
        font-size: 12px;
        transition: all 0.3s cubic-bezier(0.16, 1, 0.3, 1);
    }

    .fw-toggle-panel:hover {
        background: var(--crimson-light);
        color: var(--crimson-red);
    }

    .fw-panel.is-collapsed ~ .fw-toggle-panel {
        left: 0;
    }

    .fw-toggle-panel .toggle-icon {
        transition: transform 0.3s;
    }

    .fw-panel.is-collapsed ~ .fw-toggle-panel .toggle-icon {
        transform: rotate(180deg);
    }

    /* ── USER LOCATION DOT ── */
    .user-location-marker span {
        display: block;
        width: 18px;
        height: 18px;
        background: #3B82F6;
        border: 3px solid white;
        border-radius: 50%;
        box-shadow: 0 0 0 4px rgba(59,130,246,0.25), 0 0 12px rgba(59,130,246,0.6);
        animation: pulse-dot 2s infinite;
    }

    @keyframes pulse-dot {
        0%, 100% {
            box-shadow: 0 0 0 4px rgba(59,130,246,0.25), 0 0 12px rgba(59,130,246,0.6);
        }

        50% {
            box-shadow: 0 0 0 8px rgba(59,130,246,0.12), 0 0 18px rgba(59,130,246,0.4);
        }
    }

    /* ── EMPTY STATE ── */
    .fw-empty {
        text-align: center;
        padding: 40px 20px;
    }

    .fw-empty-icon {
        font-size: 36px;
        margin-bottom: 12px;
        opacity: 0.4;
    }

    .fw-empty p {
        color: var(--muted);
        font-size: 14px;
        margin: 0;
        line-height: 1.6;
    }

    /* ── MOBILE ── */
    @media (max-width: 767px) {
        .fw-map-shell {
            height: calc(100vh - 56px);
        }

        .fw-panel {
            top: auto;
            left: 0;
            right: 0;
            bottom: 0;
            width: 100%;
            height: 55%;
            transform: translateY(0);
            border-radius: 20px 20px 0 0;
            box-shadow: 0 -4px 24px rgba(0,0,0,0.14);
        }

        .fw-panel.is-collapsed {
            transform: translateY(calc(100% - 56px));
        }

        .fw-toggle-panel {
            top: -18px;
            left: 50%;
            transform: translateX(-50%);
            width: 56px;
            height: 20px;
            border-radius: 10px 10px 0 0;
            box-shadow: 0 -3px 10px rgba(0,0,0,0.10);
        }

        .fw-toggle-panel .toggle-icon {
            transform: rotate(90deg);
        }

        .fw-panel.is-collapsed ~ .fw-toggle-panel .toggle-icon {
            transform: rotate(-90deg);
        }

        .fw-topbar {
            max-width: calc(100% - 40px);
        }

        .fw-status-chip {
            display: none;
        }

        .fw-radius-control {
            top: 84px;
            max-width: calc(100% - 40px);
            overflow-x: auto;
        }

        .fw-radius-label {
            display: none;
        }

        .fw-radius-btn {
            padding: 7px 13px;
            white-space: nowrap;
        }
    }
</style>
<?= $this->endSection() ?>

<?= $this->section('content') ?>

<div class="fw-map-shell">

    <!-- Full-bleed map -->
    <div id="find-workshop-map"></div>

    <!-- Floating search bar -->
    <form id="workshop-search-form" class="fw-topbar" autocomplete="off">
        <div class="fw-search-wrap">
            <i class="bi bi-search fw-search-icon"></i>
            <input
                id="workshop-query"
                name="q"
                type="text"
                class="fw-search-input"
                value="<?= esc($initialQuery) ?>"
                placeholder="Cari bengkel, kecamatan, jenis servis…"
            >
        </div>

        <button type="submit" class="fw-topbar-btn fw-btn-primary">
            <i class="bi bi-search"></i> Cari
        </button>

        <button type="button" id="locate-user-btn" class="fw-topbar-btn fw-btn-locate" title="Gunakan lokasi saya">
            <i class="bi bi-geo-alt-fill"></i> Lokasi
        </button>
    </form>

    <!-- Status chip -->
    <div class="fw-status-chip">
        <span id="location-status">Lokasi realtime belum aktif.</span>
        <span>|</span>
        <span id="route-summary">Pilih bengkel untuk melihat rute.</span>
    </div>

    <!-- Radius filter -->
    <div class="fw-radius-control">
        <span class="fw-radius-label">Radius pencarian:</span>
        <button type="button" class="fw-radius-btn is-active" data-radius="5">
            5 km
        </button>
        <button type="button" class="fw-radius-btn" data-radius="10">
            10 km
        </button>
    </div>

    <!-- Side panel -->
    <aside class="fw-panel" id="fw-panel">
        <div class="fw-panel-head">
            <div class="fw-panel-head-top">
                <h2 class="fw-panel-title">Bengkel Ditemukan</h2>
                <span class="fw-panel-count" id="result-count">0 bengkel</span>
            </div>
            <p class="fw-panel-sub">Hanya menampilkan data terverifikasi.</p>
        </div>

        <div id="workshop-results" class="fw-workshop-list"></div>
    </aside>

    <!-- Toggle panel button -->
    <button class="fw-toggle-panel" id="fw-toggle-panel" title="Sembunyikan/tampilkan panel">
        <span class="toggle-icon">‹</span>
    </button>

</div>

<?= $this->endSection() ?>

<?= $this->section('scripts') ?>
<script src="https://unpkg.com/leaflet@1.9.4/dist/leaflet.js"></script>

<script>
(() => {
    const initialBengkel = <?= json_encode($initialBengkel, JSON_UNESCAPED_SLASHES | JSON_UNESCAPED_UNICODE) ?>;
    const endpoint = '/api/bengkel';

    const searchForm = document.getElementById('workshop-search-form');
    const queryInput = document.getElementById('workshop-query');
    const locateButton = document.getElementById('locate-user-btn');
    const resultsNode = document.getElementById('workshop-results');
    const locationStatus = document.getElementById('location-status');
    const routeSummary = document.getElementById('route-summary');
    const resultCount = document.getElementById('result-count');
    const fwPanel = document.getElementById('fw-panel');
    const fwToggle = document.getElementById('fw-toggle-panel');
    const radiusButtons = document.querySelectorAll('.fw-radius-btn');

    let bengkelList = Array.isArray(initialBengkel) ? initialBengkel : [];
    let userLocation = null;
    let activeBengkelId = null;
    let userMarker = null;
    let routeLayer = null;
    let radiusLayer = null;
    let radiusPolygonLayer = null;
    let watchId = null;
    let activeRadiusKm = 5;

    const markers = new Map();

    const map = L.map('find-workshop-map', {
        zoomControl: false
    }).setView([3.5952, 98.6722], 12);

    L.control.zoom({
        position: 'bottomright'
    }).addTo(map);

    L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', {
        maxZoom: 19,
        attribution: '&copy; OpenStreetMap contributors'
    }).addTo(map);

    fwToggle.addEventListener('click', () => {
        fwPanel.classList.toggle('is-collapsed');
        setTimeout(() => map.invalidateSize(), 320);
    });

    function escapeHtml(value) {
        return String(value ?? '')
            .replaceAll('&', '&amp;')
            .replaceAll('<', '&lt;')
            .replaceAll('>', '&gt;')
            .replaceAll('"', '&quot;')
            .replaceAll("'", '&#039;');
    }

    function formatDistance(item) {
        if (item.jarak_km === null || item.jarak_km === undefined) {
            return 'Menunggu GPS';
        }

        return `${Number(item.jarak_km).toFixed(2)} km`;
    }

    function whatsappHref(phone) {
        const clean = String(phone ?? '').replace(/\D/g, '');

        if (!clean) return '#';

        if (clean.startsWith('0')) {
            return `https://wa.me/62${clean.substring(1)}`;
        }

        if (clean.startsWith('62')) {
            return `https://wa.me/${clean}`;
        }

        return `https://wa.me/62${clean}`;
    }

    function renderMarkers(items) {
        markers.forEach(marker => marker.remove());
        markers.clear();

        items.forEach((item) => {
            if (item.lat === null || item.lon === null) return;

            const marker = L.marker([item.lat, item.lon]).addTo(map);

            marker.bindPopup(`
                <div style="min-width:170px; font-family: sans-serif;">
                    <strong style="color:#B91C1C; font-size:14px;">
                        ${escapeHtml(item.nama_bengkel)}
                    </strong><br>
                    <span style="font-size:12px; color:#555;">
                        ${escapeHtml(item.alamat)}
                    </span><br>
                    <span style="font-size:12px; color:#888;">
                        Kec. ${escapeHtml(item.kecamatan)}
                    </span><br>
                    <strong style="font-size:13px;">
                        ⭐ ${Number(item.rating ?? 0).toFixed(1)} / 5
                    </strong>
                </div>
            `);

            markers.set(String(item.id), marker);
        });
    }

    function renderList(items) {
        resultCount.textContent = `${items.length} bengkel`;

        if (!items.length) {
            resultsNode.innerHTML = `
                <div class="fw-empty">
                    <div class="fw-empty-icon">🔧</div>
                    <p>
                        <strong>Bengkel tidak ditemukan</strong><br>
                        Coba ubah kata kunci, aktifkan lokasi, atau ubah radius pencarian.
                    </p>
                </div>
            `;
            return;
        }

        resultsNode.innerHTML = items.map((item) => {
            const imgUrl = item.thumbnail || item.foto_utama || 'https://placehold.co/400x200/B91C1C/white?text=UrBeng';

            return `
                <article class="workshop-item ${String(activeBengkelId) === String(item.id) ? 'is-active' : ''}">
                    <a href="/workshop/${item.id}">
                        <img
                            src="${imgUrl}"
                            class="workshop-thumb"
                            alt="${escapeHtml(item.nama_bengkel)}"
                            loading="lazy"
                        >
                    </a>

                    <div class="workshop-card-body">
                        <div class="workshop-card-top">
                            <div>
                                <h3 class="workshop-card-name">
                                    <a href="/workshop/${item.id}" class="text-dark text-decoration-none">
                                        ${escapeHtml(item.nama_bengkel)}
                                    </a>
                                </h3>
                                <p class="workshop-card-addr">
                                    ${escapeHtml(item.alamat)}, ${escapeHtml(item.kecamatan)}
                                </p>
                            </div>

                            <div class="workshop-card-right">
                                <span class="rating-pill">
                                    ⭐ ${Number(item.rating ?? 0).toFixed(1)}
                                </span>
                                <div class="workshop-card-dist">
                                    ${formatDistance(item)}
                                </div>
                            </div>
                        </div>

                        <div class="workshop-card-meta">
                            <span>🛠️ ${escapeHtml(item.jenis_layanan)}</span>
                            <span>🕒 ${escapeHtml(item.jam_operasional)}</span>
                        </div>

                        <div class="workshop-card-actions">
                            <button
                                type="button"
                                class="btn btn-danger btn-sm route-button flex-grow-1"
                                data-bengkel-id="${item.id}"
                                title="Tampilkan Rute"
                            >
                                <i class="bi bi-arrow-right-circle"></i> Rute
                            </button>

                            <a href="/workshop/${item.id}" class="btn btn-outline-danger btn-sm" title="Lihat Detail & Review">
                                <i class="bi bi-info-circle"></i>
                            </a>

                            <button
                                type="button"
                                class="btn btn-outline-secondary btn-sm focus-button"
                                data-bengkel-id="${item.id}"
                                title="Fokus Peta"
                            >
                                <i class="bi bi-map"></i>
                            </button>

                            <a
                                class="btn btn-success btn-sm"
                                href="${whatsappHref(item.no_whatsapp)}"
                                target="_blank"
                                rel="noreferrer"
                                title="Hubungi WhatsApp"
                            >
                                <i class="bi bi-whatsapp"></i>
                            </a>
                        </div>
                    </div>
                </article>
            `;
        }).join('');
    }

    function renderAll(items) {
        renderMarkers(items);
        renderList(items);
    }

    function setUserMarker(lat, lng) {
        if (!userMarker) {
            userMarker = L.marker([lat, lng], {
                icon: L.divIcon({
                    className: 'user-location-marker',
                    html: '<span></span>',
                    iconSize: [18, 18]
                })
            }).addTo(map);
        }

        userMarker
            .setLatLng([lat, lng])
            .bindPopup('Lokasi realtime Anda');
    }

    function createRadiusPolygon(lat, lng, radiusMeter, sides = 72) {
        const points = [];
        const earthRadius = 6378137;

        const latRad = lat * Math.PI / 180;
        const lngRad = lng * Math.PI / 180;
        const angularDistance = radiusMeter / earthRadius;

        for (let i = 0; i < sides; i++) {
            const bearing = 2 * Math.PI * i / sides;

            const pointLat = Math.asin(
                Math.sin(latRad) * Math.cos(angularDistance) +
                Math.cos(latRad) * Math.sin(angularDistance) * Math.cos(bearing)
            );

            const pointLng = lngRad + Math.atan2(
                Math.sin(bearing) * Math.sin(angularDistance) * Math.cos(latRad),
                Math.cos(angularDistance) - Math.sin(latRad) * Math.sin(pointLat)
            );

            points.push([
                pointLat * 180 / Math.PI,
                pointLng * 180 / Math.PI
            ]);
        }

        return points;
    }

    function drawRadiusCircle(lat, lng) {
        const radiusMeter = activeRadiusKm * 1000;

        if (radiusLayer) {
            radiusLayer.remove();
            radiusLayer = null;
        }

        if (radiusPolygonLayer) {
            radiusPolygonLayer.remove();
            radiusPolygonLayer = null;
        }

        radiusLayer = L.circle([lat, lng], {
            radius: radiusMeter,
            color: '#B91C1C',
            weight: 2,
            opacity: 0.9,
            fillColor: '#B91C1C',
            fillOpacity: 0.10,
            dashArray: '8 8'
        }).addTo(map);

        const polygonPoints = createRadiusPolygon(lat, lng, radiusMeter, 72);

        radiusPolygonLayer = L.polygon(polygonPoints, {
            color: '#991B1B',
            weight: 1,
            opacity: 0.55,
            fillOpacity: 0
        }).addTo(map);

        map.fitBounds(radiusLayer.getBounds(), {
            padding: [40, 40],
            maxZoom: activeRadiusKm === 5 ? 13 : 12
        });
    }

    async function fetchBengkel(mode = 'nearest') {
        const params = new URLSearchParams();
        const query = queryInput.value.trim();

        if (query) {
            params.set('q', query);
        }

        params.set('mode', mode);
        params.set('limit', '50');
        params.set('radius', activeRadiusKm);

        if (userLocation) {
            params.set('lat', userLocation.lat);
            params.set('lng', userLocation.lng);
        }

        const response = await fetch(`${endpoint}?${params.toString()}`);

        if (!response.ok) {
            throw new Error('Failed to fetch bengkel');
        }

        const payload = await response.json();

        bengkelList = Array.isArray(payload.bengkel) ? payload.bengkel : [];

        renderAll(bengkelList);

        if (userLocation) {
            drawRadiusCircle(userLocation.lat, userLocation.lng);
            routeSummary.textContent = `${bengkelList.length} bengkel dalam radius ${activeRadiusKm} km.`;
        }
    }

    async function showRoute(bengkelId) {
        const item = bengkelList.find((bengkel) => String(bengkel.id) === String(bengkelId));

        if (!item) return;

        activeBengkelId = item.id;
        renderList(bengkelList);

        if (!userLocation) {
            routeSummary.textContent = 'Aktifkan lokasi realtime dulu agar jalur bisa dihitung.';
            return;
        }

        const origin = `${userLocation.lng},${userLocation.lat}`;
        const destination = `${item.lon},${item.lat}`;

        const url = `https://router.project-osrm.org/route/v1/driving/${origin};${destination}?overview=full&geometries=geojson`;

        if (routeLayer) {
            routeLayer.remove();
            routeLayer = null;
        }

        try {
            const response = await fetch(url);
            const payload = await response.json();
            const route = payload.routes && payload.routes[0];

            if (!route) {
                throw new Error('No route data');
            }

            const points = route.geometry.coordinates.map((c) => [c[1], c[0]]);

            routeLayer = L.polyline(points, {
                color: '#B91C1C',
                weight: 5,
                opacity: 0.85
            }).addTo(map);

            map.fitBounds(routeLayer.getBounds(), {
                padding: [60, 60]
            });

            const durationMinutes = Math.round(route.duration / 60);
            const distanceKm = (route.distance / 1000).toFixed(2);

            routeSummary.textContent = `${item.nama_bengkel} · ${distanceKm} km · ~${durationMinutes} mnt`;
        } catch (_) {
            routeLayer = L.polyline(
                [
                    [userLocation.lat, userLocation.lng],
                    [item.lat, item.lon]
                ],
                {
                    color: '#B91C1C',
                    weight: 4,
                    dashArray: '10 10',
                    opacity: 0.7
                }
            ).addTo(map);

            map.fitBounds(routeLayer.getBounds(), {
                padding: [60, 60]
            });

            routeSummary.textContent = `Garis langsung ke ${item.nama_bengkel}.`;
        }
    }

    function startRealtimeLocation() {
        if (!navigator.geolocation) {
            locationStatus.textContent = 'Browser tidak mendukung geolocation.';
            return;
        }

        if (watchId !== null) {
            if (userLocation) {
                drawRadiusCircle(userLocation.lat, userLocation.lng);
            }

            return;
        }

        locateButton.classList.add('is-active');
        locationStatus.textContent = 'Meminta izin lokasi…';

        watchId = navigator.geolocation.watchPosition(async (position) => {
            userLocation = {
                lat: position.coords.latitude,
                lng: position.coords.longitude
            };

            setUserMarker(userLocation.lat, userLocation.lng);
            drawRadiusCircle(userLocation.lat, userLocation.lng);

            locationStatus.innerHTML =
                `<span style="color:#16a34a;">● GPS Aktif</span> · Radius ${activeRadiusKm} km · ${userLocation.lat.toFixed(4)}, ${userLocation.lng.toFixed(4)}`;

            await fetchBengkel('nearest');

            if (markers.size) {
                const group = L.featureGroup([...markers.values(), userMarker, radiusLayer]);

                map.fitBounds(group.getBounds(), {
                    padding: [40, 40],
                    maxZoom: activeRadiusKm === 5 ? 13 : 12
                });
            }
        }, (error) => {
            locationStatus.textContent = `GPS belum tersedia: ${error.message}`;
            locateButton.classList.remove('is-active');
        }, {
            enableHighAccuracy: true,
            timeout: 15000,
            maximumAge: 5000
        });
    }

    searchForm.addEventListener('submit', async (e) => {
        e.preventDefault();

        routeSummary.textContent = 'Memuat…';

        try {
            await fetchBengkel(userLocation ? 'nearest' : 'default');

            routeSummary.textContent = bengkelList.length
                ? userLocation
                    ? `${bengkelList.length} bengkel dalam radius ${activeRadiusKm} km.`
                    : 'Pilih bengkel untuk melihat rutenya.'
                : 'Tidak ada hasil yang cocok.';
        } catch (_) {
            routeSummary.textContent = 'Gagal memuat data.';
        }
    });

    locateButton.addEventListener('click', startRealtimeLocation);

    radiusButtons.forEach((button) => {
        button.addEventListener('click', async () => {
            radiusButtons.forEach((btn) => btn.classList.remove('is-active'));
            button.classList.add('is-active');

            activeRadiusKm = Number(button.dataset.radius || 5);

            if (!userLocation) {
                routeSummary.textContent = `Radius ${activeRadiusKm} km dipilih. Aktifkan lokasi untuk menampilkan area pencarian.`;
                return;
            }

            drawRadiusCircle(userLocation.lat, userLocation.lng);

            try {
                routeSummary.textContent = `Memuat bengkel dalam radius ${activeRadiusKm} km...`;
                await fetchBengkel('nearest');
            } catch (_) {
                routeSummary.textContent = 'Gagal memuat data radius.';
            }
        });
    });

    resultsNode.addEventListener('click', (e) => {
        const routeBtn = e.target.closest('.route-button');

        if (routeBtn) {
            showRoute(routeBtn.dataset.bengkelId);
            return;
        }

        const focusBtn = e.target.closest('.focus-button');

        if (focusBtn) {
            const marker = markers.get(String(focusBtn.dataset.bengkelId));

            if (marker) {
                map.setView(marker.getLatLng(), 16);
                marker.openPopup();
            }
        }
    });

    renderAll(bengkelList);
})();
</script>
<?= $this->endSection() ?>