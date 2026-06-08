<?= $this->extend('layout/template') ?>

<?= $this->section('head') ?>
<link rel="stylesheet" href="https://unpkg.com/leaflet@1.9.4/dist/leaflet.css">
<style>
    /* Sinkronisasi Tema Crimson Red */
    :root {
        --crimson-red: #B91C1C;
    }

    .btn-danger { background-color: var(--crimson-red); border-color: var(--crimson-red); }
    .btn-outline-danger { color: var(--crimson-red); border-color: var(--crimson-red); }
    .text-danger { color: var(--crimson-red) !important; }

    .surface-panel {
        background: #f9fafb;
        border-radius: 12px;
        padding: 24px;
        border: 1px solid #e5e7eb;
        box-shadow: 0 1px 3px rgba(0,0,0,0.05);
    }

    .form-control:focus {
        border-color: var(--crimson-red);
        box-shadow: 0 0 0 0.25rem rgba(185, 28, 28, 0.25);
    }

    .map-surface.small-map {
        height: 300px;
        border-radius: 8px;
        border: 2px solid #e5e7eb;
        margin-bottom: 15px;
    }

    .workshop-item {
        background: white;
        border-radius: 10px;
        padding: 15px;
        border: 1px solid #e5e7eb;
        transition: transform 0.2s ease;
    }

    .workshop-item:hover {
        border-color: var(--crimson-red);
        box-shadow: 0 4px 12px rgba(185, 28, 28, 0.08);
    }

    /* Kustomisasi Leaflet Marker Pendaftaran */
    .leaflet-interactive { cursor: crosshair !important; }
</style>
<?= $this->endSection() ?>

<?= $this->section('content') ?>
<?php
$statusClasses = [
    'verified' => 'success',
    'pending'  => 'warning',
    'rejected' => 'danger',
];
?>
<section class="page-band bg-white">
    <div class="container py-4 py-lg-5">
        <div class="section-heading mb-4 border-bottom pb-3">
            <span class="eyebrow text-danger fw-bold text-uppercase">Mitra UrBeng</span>
            <h1 class="h2 mt-2 mb-2">Daftarkan Bengkel Anda</h1>
            <p class="text-muted mb-0">
                Mari bantu pengendara di Medan menemukan layanan Anda. Lengkapi data di bawah ini dan tentukan titik lokasi akurat di peta.
            </p>
        </div>

        <div class="row g-4">
            <div class="col-lg-7">
                <div class="surface-panel h-100">
                    <h2 class="h5 mb-4 border-bottom pb-2">Formulir Pendaftaran</h2>

                    <!-- Blok Pesan Error Validasi Form/Gambar -->
                    <?php if (session()->getFlashdata('error')) : ?>
                        <div class="alert alert-danger rounded-3 p-3 small mb-3">
                            <?= session()->getFlashdata('error') ?>
                        </div>
                    <?php endif; ?>

                    <?php if (session()->getFlashdata('errors')) : ?>
                        <div class="alert alert-danger rounded-3 p-3 small mb-3">
                            <ul class="mb-0 ps-3">
                            <?php foreach (session()->getFlashdata('errors') as $err) : ?>
                                <li><?= esc($err) ?></li>
                            <?php endforeach ?>
                            </ul>
                        </div>
                    <?php endif; ?>

                    <!-- Form dengan enctype untuk upload file -->
                    <form action="/your-workshop" method="post" class="vstack gap-3" enctype="multipart/form-data">
                        <?= csrf_field() ?>
                        <div class="row g-3">
                            <div class="col-md-6">
                                <label class="form-label fw-semibold">Nama Bengkel <span class="text-danger">*</span></label>
                                <input type="text" name="nama_bengkel" class="form-control" value="<?= esc(old('nama_bengkel')) ?>" placeholder="Misal: Jaya Motor" required>
                            </div>
                            <div class="col-md-6">
                                <label class="form-label fw-semibold">Nama Pemilik <span class="text-danger">*</span></label>
                                <input type="text" name="pemilik" class="form-control" value="<?= esc(old('pemilik', (string) session('name'))) ?>" required>
                            </div>
                        </div>

                        <div>
                            <label class="form-label fw-semibold">Alamat Lengkap <span class="text-danger">*</span></label>
                            <textarea name="alamat" class="form-control" rows="2" placeholder="Nama jalan, nomor bangunan, dan patokan..." required><?= esc(old('alamat')) ?></textarea>
                        </div>

                        <div class="row g-3">
                            <div class="col-md-6">
                                <label class="form-label fw-semibold">Kecamatan <span class="text-danger">*</span></label>
                                <input type="text" name="kecamatan" class="form-control" value="<?= esc(old('kecamatan')) ?>" placeholder="Misal: Medan Johor" required>
                            </div>
                            <div class="col-md-6">
                                <label class="form-label fw-semibold">No. WhatsApp <span class="text-danger">*</span></label>
                                <input type="text" name="no_whatsapp" class="form-control" value="<?= esc(old('no_whatsapp')) ?>" placeholder="081234..." required>
                            </div>
                        </div>

                        <div class="row g-3">
                            <div class="col-md-6">
                                <label class="form-label fw-semibold">Jenis Layanan <span class="text-danger">*</span></label>
                                <input type="text" name="jenis_layanan" class="form-control" value="<?= esc(old('jenis_layanan')) ?>" placeholder="Tambal ban, Servis mesin" required>
                            </div>
                            <div class="col-md-6">
                                <label class="form-label fw-semibold">Jam Operasional <span class="text-danger">*</span></label>
                                <input type="text" name="jam_operasional" class="form-control" value="<?= esc(old('jam_operasional')) ?>" placeholder="08:00 - 20:00 atau 24 Jam" required>
                            </div>
                        </div>

                        <!-- Kolom Upload Gambar -->
                        <div class="row g-3">
                            <div class="col-md-6">
                                <label class="form-label fw-semibold">Foto Thumbnail <span class="text-danger">*</span></label>
                                <input type="file" name="thumbnail" class="form-control" accept="image/*" required>
                                <small class="text-muted d-block mt-1">Pilih 1 foto utama bengkel.</small>
                            </div>
                            <div class="col-md-6">
                                <label class="form-label fw-semibold">Foto Galeri (Opsional)</label>
                                <!-- Atribut multiple & [] wajib untuk upload banyak file -->
                                <input type="file" name="foto_lainnya[]" class="form-control" accept="image/*" multiple>
                                <small class="text-muted d-block mt-1">Bisa pilih banyak foto sekaligus.</small>
                            </div>
                        </div>

                        <div class="mt-2 p-3 bg-white border rounded">
                            <label class="form-label fw-bold text-danger">Tentukan Titik Koordinat Peta <span class="text-danger">*</span></label>
                            <p class="small text-muted mb-2">Klik area pada peta di bawah ini untuk menancapkan pin lokasi bengkel Anda secara akurat.</p>
                            
                            <div id="submission-map" class="map-surface small-map"></div>

                            <div class="d-flex flex-wrap gap-2 mb-3">
                                <button type="button" id="pick-current-location" class="btn btn-outline-secondary btn-sm">
                                    <i class="bi bi-geo-alt"></i> Gunakan Lokasi GPS Saya Saat Ini
                                </button>
                            </div>

                            <div class="row g-2">
                                <div class="col-6">
                                    <input id="workshop-latitude" type="text" name="latitude" class="form-control form-control-sm bg-light" value="<?= esc(old('latitude')) ?>" placeholder="Latitude (Terisi Otomatis)" readonly required>
                                </div>
                                <div class="col-6">
                                    <input id="workshop-longitude" type="text" name="longitude" class="form-control form-control-sm bg-light" value="<?= esc(old('longitude')) ?>" placeholder="Longitude (Terisi Otomatis)" readonly required>
                                </div>
                            </div>
                        </div>

                        <button type="submit" class="btn btn-danger btn-lg w-100 mt-2 fw-bold">Kirim Pendaftaran Bengkel</button>
                    </form>
                </div>
            </div>

            <div class="col-lg-5">
                <div class="surface-panel h-100">
                    <h2 class="h5 mb-4 border-bottom pb-2">Status Pengajuan Anda</h2>

                    <?php if (empty($mySubmissions)): ?>
                        <div class="empty-state text-center py-5">
                            <h1 class="display-4 text-muted"><i class="bi bi-shop"></i></h1>
                            <p class="mb-1 fw-bold text-dark">Belum ada pengajuan</p>
                            <p class="mb-0 text-muted small">Bengkel yang Anda daftarkan akan muncul di sini untuk dipantau status verifikasinya oleh Admin.</p>
                        </div>
                    <?php else: ?>
                        <div class="vstack gap-3">
                            <?php foreach ($mySubmissions as $bengkel): ?>
                                <?php $badgeClass = $statusClasses[$bengkel['status_verifikasi']] ?? 'secondary'; ?>
                                <article class="workshop-item">
                                    <div class="d-flex justify-content-between align-items-start gap-2 mb-2">
                                        <div>
                                            <h3 class="h6 mb-1 fw-bold text-dark"><?= esc($bengkel['nama_bengkel']) ?></h3>
                                            <p class="text-muted small mb-0"><i class="bi bi-geo-alt"></i> <?= esc($bengkel['kecamatan']) ?></p>
                                        </div>
                                        <span class="badge bg-<?= esc($badgeClass) ?> text-uppercase px-2 py-1"><?= esc($bengkel['status_verifikasi']) ?></span>
                                    </div>
                                    
                                    <div class="bg-light p-2 rounded small text-muted mb-2">
                                        <?= esc($bengkel['alamat']) ?>
                                    </div>

                                    <div class="meta-row small d-flex justify-content-between text-muted">
                                        <span><i class="bi bi-tools"></i> <?= esc($bengkel['jenis_layanan']) ?></span>
                                        <span><i class="bi bi-clock"></i> <?= esc($bengkel['jam_operasional']) ?></span>
                                    </div>
                                </article>
                            <?php endforeach; ?>
                        </div>
                    <?php endif; ?>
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
    // Pusat peta default di Medan
    const map = L.map('submission-map').setView([3.5952, 98.6722], 12);
    const latInput = document.getElementById('workshop-latitude');
    const lngInput = document.getElementById('workshop-longitude');
    const locateButton = document.getElementById('pick-current-location');

    let selectedMarker = null;

    L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', {
        maxZoom: 19,
        attribution: '&copy; OpenStreetMap'
    }).addTo(map);

    function setMarker(lat, lng) {
        if (!selectedMarker) {
            // Gunakan icon default leaflet, tapi kita pastikan jelas
            selectedMarker = L.marker([lat, lng]).addTo(map);
        } else {
            selectedMarker.setLatLng([lat, lng]);
        }

        latInput.value = Number(lat).toFixed(7);
        lngInput.value = Number(lng).toFixed(7);
        map.setView([lat, lng], 15);
    }

    // Event saat peta di-klik user
    map.on('click', (event) => {
        setMarker(event.latlng.lat, event.latlng.lng);
    });

    // Event klik tombol "Gunakan Lokasi GPS Saya"
    locateButton.addEventListener('click', () => {
        if (!navigator.geolocation) {
            alert("Browser Anda tidak mendukung fitur lokasi (GPS).");
            return;
        }

        locateButton.innerHTML = "Mencari lokasi...";
        
        navigator.geolocation.getCurrentPosition((position) => {
            setMarker(position.coords.latitude, position.coords.longitude);
            locateButton.innerHTML = '<i class="bi bi-geo-alt"></i> Gunakan Lokasi GPS Saya Saat Ini';
        }, (error) => {
            alert("Gagal mendapatkan lokasi. Pastikan izin lokasi (GPS) diaktifkan.");
            locateButton.innerHTML = '<i class="bi bi-geo-alt"></i> Gunakan Lokasi GPS Saya Saat Ini';
        });
    });

    // Jika form divalidasi error, kembalikan posisi marker sebelumnya
    if (latInput.value && lngInput.value) {
        setMarker(Number(latInput.value), Number(lngInput.value));
    }
})();
</script>
<?= $this->endSection() ?>