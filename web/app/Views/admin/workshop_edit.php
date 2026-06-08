<?= $this->extend('layout/template') ?>

<?= $this->section('head') ?>
<link rel="stylesheet" href="https://unpkg.com/leaflet@1.9.4/dist/leaflet.css">
<style>
    :root { --crimson-red: #B91C1C; }

    .btn-danger  { background-color: var(--crimson-red); border-color: var(--crimson-red); }
    .btn-danger:hover  { background-color: #991B1B; border-color: #991B1B; }
    .btn-outline-danger { color: var(--crimson-red); border-color: var(--crimson-red); }
    .btn-outline-danger:hover { background-color: var(--crimson-red); color: white; }
    .text-danger { color: var(--crimson-red) !important; }
    .bg-light    { background-color: #F3F4F6 !important; }

    /* ── PANEL ── */
    .surface-panel {
        background: white;
        border-radius: 12px;
        padding: 1.25rem 1.5rem;
        border: 1px solid #E5E7EB;
    }

    .panel-title {
        font-size: 0.95rem;
        font-weight: 700;
        color: #111827;
        padding-bottom: 10px;
        border-bottom: 1px solid #F3F4F6;
        margin-bottom: 1.1rem;
        display: flex;
        align-items: center;
        gap: 8px;
    }

    .panel-title i { color: var(--crimson-red); }

    /* ── META STRIP ── */
    .meta-strip { display: flex; gap: 6px; flex-wrap: wrap; margin-bottom: 1.25rem; }
    .meta-chip  {
        background: white;
        border: 1px solid #E5E7EB;
        padding: 3px 12px;
        border-radius: 20px;
        font-size: 12px;
        color: #6B7280;
    }
    .meta-chip strong { color: #111827; }

    /* ── FORM ── */
    .form-label { font-weight: 600; color: #374151; font-size: 0.875rem; margin-bottom: 0.35rem; }
    .form-control:focus, .form-select:focus {
        border-color: var(--crimson-red);
        box-shadow: 0 0 0 3px rgba(185,28,28,.12);
    }

    /* ── STATUS TABS ── */
    .status-tabs { display: flex; gap: 6px; margin-bottom: 10px; flex-wrap: wrap; }
    .status-tab {
        padding: 6px 16px;
        border-radius: 20px;
        font-size: 12px;
        font-weight: 600;
        cursor: pointer;
        border: 1px solid #E5E7EB;
        background: transparent;
        color: #6B7280;
        transition: all .15s;
    }
    .status-tab:hover { background: #F9FAFB; }
    .status-tab.pending  { background: #FAEEDA; color: #633806; border-color: #EF9F27; }
    .status-tab.verified { background: #EAF3DE; color: #27500A; border-color: #97C459; }
    .status-tab.rejected { background: #FCEBEB; color: #791F1F; border-color: #F09595; }

    .status-info {
        background: #F9FAFB;
        border-radius: 8px;
        border: 1px solid #E5E7EB;
        padding: 10px 14px;
        font-size: 13px;
        color: #6B7280;
        margin-bottom: 1rem;
    }

    /* ── RATING ── */
    .rating-stars span { font-size: 18px; color: #D1D5DB; }
    .rating-stars span.filled { color: #F59E0B; }

    /* ── MAP ── */
    #admin-edit-map {
        height: 280px;
        border-radius: 8px;
        border: 1px solid #E5E7EB;
        margin-bottom: .75rem;
    }

    .coord-row {
        display: grid;
        grid-template-columns: 1fr 1fr;
        gap: 8px;
        margin-bottom: .75rem;
    }

    .coord-box {
        background: #F9FAFB;
        border: 1px solid #E5E7EB;
        border-radius: 8px;
        padding: 8px 12px;
    }

    .coord-box .coord-lbl { font-size: 11px; font-weight: 600; color: #9CA3AF; text-transform: uppercase; letter-spacing: .05em; margin-bottom: 2px; }
    .coord-box .coord-val { font-size: 13px; font-family: monospace; color: #111827; }

    /* ── PREVIEW CARD ── */
    .preview-card {
        border: 1px solid #E5E7EB;
        border-radius: 10px;
        overflow: hidden;
        font-size: 13px;
    }

    .preview-card-header {
        background: #F9FAFB;
        padding: 14px;
        display: flex;
        align-items: center;
        gap: 12px;
        border-bottom: 1px solid #E5E7EB;
    }

    .preview-avatar {
        width: 40px; height: 40px;
        border-radius: 50%;
        background: var(--crimson-red);
        display: flex; align-items: center; justify-content: center;
        color: white; font-size: 18px; flex-shrink: 0;
    }

    .preview-card-body { padding: 12px 14px; }

    .badge-verified-sm { background: #EAF3DE; color: #27500A; padding: 2px 8px; border-radius: 20px; font-size: 11px; font-weight: 600; }
    .badge-pending-sm  { background: #FAEEDA; color: #633806; padding: 2px 8px; border-radius: 20px; font-size: 11px; font-weight: 600; }
    .badge-rejected-sm { background: #FCEBEB; color: #791F1F; padding: 2px 8px; border-radius: 20px; font-size: 11px; font-weight: 600; }

    @media (max-width: 768px) {
        .meta-strip { flex-direction: column; gap: 4px; }
    }
</style>
<?= $this->endSection() ?>

<?= $this->section('content') ?>
<section class="page-band bg-light">
    <div class="container py-4 py-lg-5">

        <!-- Header -->
        <div class="mb-4">
            <span class="d-block text-danger fw-bold text-uppercase mb-1" style="font-size:11px;letter-spacing:.08em">Admin Panel · Edit Workshop</span>
            <h1 class="h2 mb-1">Edit Detail Bengkel</h1>
            <p class="text-muted mb-0">Perbarui informasi, status verifikasi, dan koordinat lokasi bengkel.</p>
        </div>

        <!-- Meta strip -->
        <div class="meta-strip">
            <div class="meta-chip">ID: <strong>#<?= esc((string) $bengkel['id']) ?></strong></div>
            <div class="meta-chip">Status saat ini: <strong><?= ucfirst(esc($bengkel['status_verifikasi'])) ?></strong></div>
            <div class="meta-chip">Kecamatan: <strong><?= esc($bengkel['kecamatan']) ?></strong></div>
        </div>

        <div class="row g-4">

            <!-- Kolom Kiri: Form -->
            <div class="col-lg-7 d-flex flex-column gap-3">

                <!-- Informasi Dasar -->
                <div class="surface-panel">
                    <div class="panel-title"><i class="bi bi-file-text"></i> Informasi Dasar</div>
                    
                    <!-- PERUBAHAN: Tambah enctype="multipart/form-data" -->
                    <form id="edit-form" action="/admin/bengkel/<?= esc((string) $bengkel['id']) ?>" method="post" enctype="multipart/form-data">
                        <?= csrf_field() ?>
                        <div class="row g-3 mb-3">
                            <div class="col-md-6">
                                <label class="form-label">Nama bengkel <span class="text-danger">*</span></label>
                                <input type="text" name="nama_bengkel" class="form-control" value="<?= esc(old('nama_bengkel', $bengkel['nama_bengkel'])) ?>" required>
                            </div>
                            <div class="col-md-6">
                                <label class="form-label">Nama pemilik <span class="text-danger">*</span></label>
                                <input type="text" name="pemilik" class="form-control" value="<?= esc(old('pemilik', $bengkel['pemilik'])) ?>" required>
                            </div>
                        </div>

                        <div class="mb-3">
                            <label class="form-label">Alamat lengkap <span class="text-danger">*</span></label>
                            <textarea name="alamat" class="form-control" rows="2" required><?= esc(old('alamat', $bengkel['alamat'])) ?></textarea>
                        </div>

                        <div class="row g-3">
                            <div class="col-md-6">
                                <label class="form-label">Kecamatan <span class="text-danger">*</span></label>
                                <input type="text" name="kecamatan" class="form-control" value="<?= esc(old('kecamatan', $bengkel['kecamatan'])) ?>" required>
                            </div>
                            <div class="col-md-6">
                                <label class="form-label">No. WhatsApp <span class="text-danger">*</span></label>
                                <input type="text" name="no_whatsapp" class="form-control" value="<?= esc(old('no_whatsapp', $bengkel['no_whatsapp'])) ?>" required>
                            </div>
                        </div>
                    </form>
                </div>

                <!-- Layanan & Operasional -->
                <div class="surface-panel">
                    <div class="panel-title"><i class="bi bi-tools"></i> Layanan & Operasional</div>
                    <div class="row g-3 mb-3">
                        <div class="col-md-6">
                            <label class="form-label">Jenis layanan <span class="text-danger">*</span></label>
                            <input type="text" name="jenis_layanan" form="edit-form" class="form-control" value="<?= esc(old('jenis_layanan', $bengkel['jenis_layanan'])) ?>" required>
                        </div>
                        <div class="col-md-6">
                            <label class="form-label">Jam operasional <span class="text-danger">*</span></label>
                            <input type="text" name="jam_operasional" form="edit-form" class="form-control" value="<?= esc(old('jam_operasional', $bengkel['jam_operasional'])) ?>" required>
                        </div>
                    </div>
                    
                    <!-- PERUBAHAN: Input Thumbnail dengan Preview -->
                    <div class="mt-3">
                        <label class="form-label">Ganti Foto Thumbnail (Opsional)</label>
                        <input type="file" name="thumbnail" form="edit-form" class="form-control" accept="image/*">
                        <small class="text-muted d-block mt-1">Biarkan kosong jika tidak ingin mengubah foto utama saat ini.</small>
                        
                        <!-- Tampilkan foto lama jika ada -->
                        <?php $thumb = $bengkel['thumbnail'] ?? $bengkel['foto_utama'] ?? ''; ?>
                        <?php if (!empty($thumb)): ?>
                            <div class="mt-2">
                                <img src="<?= esc($thumb) ?>" alt="Thumbnail Lama" class="border rounded shadow-sm" style="height: 80px; width: 80px; object-fit: cover;">
                            </div>
                        <?php endif; ?>
                    </div>

                    <!-- PERUBAHAN: Input Foto Galeri dengan Preview -->
                    <div class="mt-3 border-top pt-3">
                        <label class="form-label">Tambahkan Foto Galeri (Opsional)</label>
                        <input type="file" name="foto_lainnya[]" form="edit-form" class="form-control" accept="image/*" multiple>
                        <small class="text-muted d-block mt-1">Pilih gambar baru jika ingin menambahkan koleksi galeri.</small>
                        
                        <!-- Tampilkan galeri lama jika ada -->
                        <?php 
                            $galeri = !empty($bengkel['foto_lainnya']) ? json_decode($bengkel['foto_lainnya'], true) : [];
                            if (!empty($galeri)): 
                        ?>
                            <div class="d-flex gap-2 mt-3 flex-wrap">
                                <?php foreach($galeri as $foto): ?>
                                    <img src="<?= esc($foto) ?>" alt="Galeri" class="border rounded shadow-sm" style="height: 60px; width: 60px; object-fit: cover;">
                                <?php endforeach; ?>
                            </div>
                        <?php endif; ?>
                    </div>
                </div>

                <!-- Status & Rating -->
                <div class="surface-panel">
                    <div class="panel-title"><i class="bi bi-shield-check"></i> Status Verifikasi & Rating</div>

                    <label class="form-label mb-2">Status</label>
                    <div class="status-tabs">
                        <button type="button" class="status-tab <?= old('status_verifikasi', $bengkel['status_verifikasi']) === 'pending'  ? 'pending'  : '' ?>" onclick="setStatus('pending', this)">⏳ Pending</button>
                        <button type="button" class="status-tab <?= old('status_verifikasi', $bengkel['status_verifikasi']) === 'verified' ? 'verified' : '' ?>" onclick="setStatus('verified', this)">✅ Verified</button>
                        <button type="button" class="status-tab <?= old('status_verifikasi', $bengkel['status_verifikasi']) === 'rejected' ? 'rejected' : '' ?>" onclick="setStatus('rejected', this)">🚫 Rejected</button>
                    </div>
                    <input type="hidden" name="status_verifikasi" id="status-input" form="edit-form" value="<?= esc(old('status_verifikasi', $bengkel['status_verifikasi'])) ?>">

                    <div class="status-info" id="status-info-box">
                        <!-- Diisi JS -->
                    </div>

                    <div class="row g-3">
                        <div class="col-md-6">
                            <label class="form-label">Rating (0 – 5)</label>
                            <input type="number" name="rating" form="edit-form" id="rating-input"
                                   step="0.1" min="0" max="5"
                                   class="form-control"
                                   value="<?= esc(old('rating', (string) $bengkel['rating'])) ?>"
                                   oninput="updateStars(this.value)" required>
                            <div class="rating-stars mt-2" id="stars-display"></div>
                        </div>
                        <div class="col-md-6 d-flex align-items-end">
                            <div class="w-100 text-center bg-light rounded p-2 border" style="font-size:13px;color:#6B7280">
                                Nilai saat ini<br>
                                <strong style="font-size:2rem;color:#111827;line-height:1.2" id="rating-big">
                                    <?= number_format((float) $bengkel['rating'], 1) ?>
                                </strong><br>
                                <span style="font-size:11px">dari 5.0</span>
                            </div>
                        </div>
                    </div>
                </div>

                <!-- Koordinat (hidden) -->
                <input type="hidden" name="latitude"  id="admin-latitude"  form="edit-form" value="<?= esc(old('latitude',  (string) $bengkel['lat'])) ?>">
                <input type="hidden" name="longitude" id="admin-longitude" form="edit-form" value="<?= esc(old('longitude', (string) $bengkel['lon'])) ?>">

                <!-- Action Bar -->
                <div class="d-flex gap-2">
                    <button type="submit" form="edit-form" class="btn btn-danger px-4 fw-bold">
                        <i class="bi bi-check-lg me-1"></i> Simpan Perubahan
                    </button>
                    <a href="/admin/bengkel" class="btn btn-outline-secondary px-4">Batal & Kembali</a>
                </div>

            </div>

            <!-- Kolom Kanan: Peta + Preview -->
            <div class="col-lg-5 d-flex flex-column gap-3">

                <!-- Peta -->
                <div class="surface-panel">
                    <div class="panel-title"><i class="bi bi-geo-alt"></i> Titik Lokasi GPS</div>
                    <p class="text-muted small mb-3">Klik pada peta atau geser pin untuk memperbarui koordinat bengkel.</p>

                    <div id="admin-edit-map"></div>

                    <button type="button" id="admin-current-location" class="btn btn-outline-danger btn-sm w-100 mb-3">
                        <i class="bi bi-crosshair"></i> Gunakan lokasi saya saat ini
                    </button>

                    <div class="coord-row">
                        <div class="coord-box">
                            <div class="coord-lbl">Latitude</div>
                            <div class="coord-val" id="lat-display"><?= esc((string) $bengkel['lat']) ?></div>
                        </div>
                        <div class="coord-box">
                            <div class="coord-lbl">Longitude</div>
                            <div class="coord-val" id="lng-display"><?= esc((string) $bengkel['lon']) ?></div>
                        </div>
                    </div>
                </div>

                <!-- Preview Kartu Publik -->
                <div class="surface-panel">
                    <div class="panel-title"><i class="bi bi-eye"></i> Preview Kartu Publik</div>
                    <div class="preview-card">
                        <div class="preview-card-header">
                            <div class="preview-avatar">
                                <!-- Jika ada thumbnail, tampilkan di avatar mini -->
                                <?php if (!empty($thumb)): ?>
                                    <img src="<?= esc($thumb) ?>" alt="Thumb" style="width:100%; height:100%; object-fit:cover; border-radius:50%;">
                                <?php else: ?>
                                    <i class="bi bi-tools"></i>
                                <?php endif; ?>
                            </div>
                            <div>
                                <div class="fw-bold" style="font-size:14px"><?= esc($bengkel['nama_bengkel']) ?></div>
                                <div style="font-size:12px;color:#6B7280"><?= esc($bengkel['kecamatan']) ?></div>
                            </div>
                            <div class="ms-auto">
                                <?php if ($bengkel['status_verifikasi'] === 'verified'): ?>
                                    <span class="badge-verified-sm">Verified</span>
                                <?php elseif ($bengkel['status_verifikasi'] === 'pending'): ?>
                                    <span class="badge-pending-sm">Pending</span>
                                <?php else: ?>
                                    <span class="badge-rejected-sm">Rejected</span>
                                <?php endif; ?>
                            </div>
                        </div>
                        <div class="preview-card-body">
                            <div style="font-size:12px;color:#6B7280;margin-bottom:4px">
                                <i class="bi bi-tools"></i> <?= esc($bengkel['jenis_layanan']) ?>
                                &nbsp;·&nbsp;
                                <i class="bi bi-clock"></i> <?= esc($bengkel['jam_operasional']) ?>
                            </div>
                            <div style="font-size:13px;color:#F59E0B">
                                <?php
                                    $r = (float) $bengkel['rating'];
                                    for ($i = 1; $i <= 5; $i++) {
                                        echo $i <= round($r) ? '★' : '☆';
                                    }
                                ?>
                                <span style="color:#6B7280;font-size:12px"> <?= number_format($r, 1) ?></span>
                            </div>
                        </div>
                    </div>
                </div>

            </div>
        </div>
    </div>
</section>
<?= $this->endSection() ?>

<?= $this->section('scripts') ?>
<script src="https://unpkg.com/leaflet@1.9.4/dist/leaflet.js"></script>
<script>
(() => {
    const latInput  = document.getElementById('admin-latitude');
    const lngInput  = document.getElementById('admin-longitude');
    const latDisp   = document.getElementById('lat-display');
    const lngDisp   = document.getElementById('lng-display');
    const locBtn    = document.getElementById('admin-current-location');

    const initialLat = Number(latInput.value || 3.5952);
    const initialLng = Number(lngInput.value || 98.6722);

    const map = L.map('admin-edit-map').setView([initialLat, initialLng], 15);
    let marker = null;

    L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', {
        maxZoom: 19,
        attribution: '© OpenStreetMap'
    }).addTo(map);

    function updateMarker(lat, lng) {
        const ll = [lat, lng];
        if (!marker) {
            marker = L.marker(ll, { draggable: true }).addTo(map);
            marker.on('dragend', e => {
                const p = e.target.getLatLng();
                setCoord(p.lat, p.lng);
            });
        } else {
            marker.setLatLng(ll);
        }
        setCoord(lat, lng);
        map.setView(ll, 16);
    }

    function setCoord(lat, lng) {
        const la = Number(lat).toFixed(7);
        const ln = Number(lng).toFixed(7);
        latInput.value = la; lngInput.value = ln;
        latDisp.textContent = la; lngDisp.textContent = ln;
    }

    map.on('click', e => updateMarker(e.latlng.lat, e.latlng.lng));

    locBtn.addEventListener('click', () => {
        if (!navigator.geolocation) { alert('Browser tidak mendukung geolocation.'); return; }
        locBtn.innerHTML = '<i class="bi bi-arrow-repeat"></i> Mencari lokasi...';
        locBtn.disabled = true;
        navigator.geolocation.getCurrentPosition(
            p => {
                updateMarker(p.coords.latitude, p.coords.longitude);
                locBtn.innerHTML = '<i class="bi bi-crosshair"></i> Gunakan lokasi saya saat ini';
                locBtn.disabled = false;
            },
            () => {
                alert('Gagal mengakses lokasi GPS.');
                locBtn.innerHTML = '<i class="bi bi-crosshair"></i> Gunakan lokasi saya saat ini';
                locBtn.disabled = false;
            }
        );
    });

    updateMarker(initialLat, initialLng);
})();

// Status tabs
const statusMessages = {
    pending:  'Bengkel ini <strong>menunggu review</strong>. Belum tampil di direktori publik.',
    verified: 'Bengkel ini <strong>telah terverifikasi</strong> dan tampil di direktori publik UrBeng.',
    rejected: 'Bengkel ini <strong>ditolak</strong> dan tidak tampil di direktori publik.',
};

function setStatus(val, el) {
    document.querySelectorAll('.status-tab').forEach(b => b.className = 'status-tab');
    el.className = 'status-tab ' + val;
    document.getElementById('status-input').value = val;
    document.getElementById('status-info-box').innerHTML = statusMessages[val] || '';
}

// Inisialisasi status info
const currentStatus = document.getElementById('status-input').value;
const activeTab = document.querySelector('.status-tab.' + currentStatus);
if (activeTab) document.getElementById('status-info-box').innerHTML = statusMessages[currentStatus];

// Rating stars
function updateStars(val) {
    const v = Math.min(5, Math.max(0, parseFloat(val) || 0));
    const full = Math.floor(v);
    const half = v - full >= 0.5;
    let html = '';
    for (let i = 0; i < 5; i++) {
        const color = i < full ? '#F59E0B' : (i === full && half ? '#F59E0B' : '#D1D5DB');
        const opacity = (i === full && half) ? '0.6' : '1';
        html += `<span style="font-size:20px;color:${color};opacity:${opacity}">★</span>`;
    }
    document.getElementById('stars-display').innerHTML = html;
    document.getElementById('rating-big').textContent = v.toFixed(1);
}

updateStars(document.getElementById('rating-input').value);
</script>
<?= $this->endSection() ?>