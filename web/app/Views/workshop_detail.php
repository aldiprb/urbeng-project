<?= $this->extend('layout/template') ?>

<?= $this->section('head') ?>
<link rel="stylesheet" href="https://unpkg.com/leaflet@1.9.4/dist/leaflet.css">
<style>
    :root { --crimson-red: #B91C1C; }
    .text-danger { color: var(--crimson-red) !important; }
    .bg-danger { background-color: var(--crimson-red) !important; }
    .btn-danger { background-color: var(--crimson-red); border-color: var(--crimson-red); }
    .btn-danger:hover { background-color: #991B1B; border-color: #991B1B; }

    .hero-gallery {
        display: grid;
        grid-template-columns: 2fr 1fr 1fr;
        grid-template-rows: 200px 200px;
        gap: 10px;
        border-radius: 16px;
        overflow: hidden;
        margin-bottom: 30px;
    }
    .hero-gallery img { width: 100%; height: 100%; object-fit: cover; transition: transform 0.3s; }
    .hero-gallery img:hover { transform: scale(1.03); }
    .gallery-main { grid-row: 1 / 3; grid-column: 1 / 2; }
    
    .surface-panel {
        background: white; border-radius: 16px; padding: 24px;
        border: 1px solid #E5E7EB; box-shadow: 0 4px 6px -1px rgba(0,0,0,0.05);
        margin-bottom: 24px;
    }

    .rating-big { font-size: 3rem; font-weight: 800; color: var(--crimson-red); line-height: 1; }
    .star-display { color: #F59E0B; font-size: 1.2rem; }
    
    /* Star Rating Input Form */
    .rating-input { display: flex; flex-direction: row-reverse; justify-content: flex-end; gap: 5px; }
    .rating-input input { display: none; }
    .rating-input label { font-size: 30px; color: #D1D5DB; cursor: pointer; transition: color 0.2s; }
    .rating-input label:hover, .rating-input label:hover ~ label, .rating-input input:checked ~ label { color: #F59E0B; }

    .review-card { border-bottom: 1px solid #E5E7EB; padding: 20px 0; }
    .review-card:last-child { border-bottom: none; padding-bottom: 0; }
    .avatar-circle {
        width: 45px; height: 45px; border-radius: 50%; background: var(--crimson-red);
        color: white; display: flex; align-items: center; justify-content: center; font-weight: bold; font-size: 18px;
    }

    #detail-map { height: 250px; border-radius: 12px; z-index: 1; }

    @media (max-width: 768px) {
        .hero-gallery { grid-template-columns: 1fr; grid-template-rows: 250px 120px; }
        .gallery-main { grid-column: 1 / -1; grid-row: 1 / 2; }
        .gallery-item { display: none; } /* Sembunyikan galeri kecil di HP agar rapi */
    }
</style>
<?= $this->endSection() ?>

<?= $this->section('content') ?>
<?php
    // Prioritaskan thumbnail baru, jika kosong pakai foto_utama lama, jika kosong lagi pakai placeholder
    $gambarUtama = $bengkel['thumbnail'] ?: ($bengkel['foto_utama'] ?: 'https://placehold.co/800x600/B91C1C/white?text=UrBeng');
    $galeri = !empty($bengkel['foto_lainnya']) ? json_decode($bengkel['foto_lainnya'], true) : [];
?>

<div class="container py-4 py-lg-5">
    
    <!-- Flash Messages -->
    <?php if(session()->getFlashdata('success')): ?>
        <div class="alert alert-success rounded-3"><i class="bi bi-check-circle-fill me-2"></i> <?= session()->getFlashdata('success') ?></div>
    <?php endif; ?>
    <?php if(session()->getFlashdata('error')): ?>
        <div class="alert alert-danger rounded-3"><i class="bi bi-exclamation-triangle-fill me-2"></i> <?= session()->getFlashdata('error') ?></div>
    <?php endif; ?>

    <!-- Header Judul -->
    <div class="d-flex justify-content-between align-items-end mb-4 flex-wrap gap-3">
        <div>
            <span class="badge bg-danger mb-2 px-3 py-2 text-uppercase letter-spacing-1 rounded-pill"><i class="bi bi-patch-check-fill"></i> UrBeng Mitra</span>
            <h1 class="display-5 fw-bold mb-1"><?= esc($bengkel['nama_bengkel']) ?></h1>
            <p class="text-muted mb-0 fs-5"><i class="bi bi-geo-alt-fill text-danger"></i> <?= esc($bengkel['kecamatan']) ?></p>
        </div>
        <div class="text-end">
            <div class="star-display fs-4">
                <?php $r = (float) $bengkel['rating']; for($i=1; $i<=5; $i++) { echo $i <= round($r) ? '★' : '☆'; } ?>
            </div>
            <p class="mb-0 fw-bold fs-5 text-dark"><?= number_format($r, 1) ?> <span class="text-muted fs-6 fw-normal">/ 5.0 (<?= count($reviews) ?> Ulasan)</span></p>
        </div>
    </div>

    <!-- Foto Galeri -->
    <div class="hero-gallery">
        <div class="gallery-main"><img src="<?= esc($gambarUtama) ?>" alt="Main Photo"></div>
        <?php 
            // Tampilkan max 4 gambar dari galeri JSON
            for($i = 0; $i < 4; $i++): 
                $img = isset($galeri[$i]) ? $galeri[$i] : 'https://placehold.co/400x400/E5E7EB/A3A8B8?text=UrBeng';
        ?>
            <div class="gallery-item"><img src="<?= esc($img) ?>" alt="Gallery"></div>
        <?php endfor; ?>
    </div>

    <div class="row g-4">
        <!-- Kolom Kiri: Info & Deskripsi -->
        <div class="col-lg-8">
            <div class="surface-panel">
                <h3 class="h4 fw-bold mb-3">Tentang Bengkel</h3>
                <p class="text-muted fs-6" style="line-height: 1.8;">
                    <?= esc($bengkel['deskripsi'] ?: 'Belum ada deskripsi lengkap untuk bengkel ini.') ?>
                </p>
                <hr class="my-4">
                <h4 class="h5 fw-bold mb-3">Layanan Tersedia</h4>
                <div class="d-flex flex-wrap gap-2">
                    <?php 
                        // Pisahkan layanan berdasarkan koma agar jadi tag yang rapi
                        $layanan = explode(',', $bengkel['jenis_layanan']); 
                        foreach($layanan as $l):
                    ?>
                        <span class="badge bg-light text-dark border px-3 py-2 fs-6"><i class="bi bi-tools text-danger me-1"></i> <?= esc(trim($l)) ?></span>
                    <?php endforeach; ?>
                </div>
            </div>

            <!-- Kolom Reviews -->
            <div class="surface-panel" id="reviews">
                <h3 class="h4 fw-bold mb-4">Ulasan Pengendara (<?= count($reviews) ?>)</h3>
                
                <!-- Form Tulis Review -->
                <div class="bg-light p-4 rounded-4 border mb-5">
                    <?php if(session()->get('userId')): ?>
                        <h5 class="fw-bold mb-3">Bagaimana pengalamanmu?</h5>
                        <form action="/workshop/<?= $bengkel['id'] ?>/review" method="post">
                            <?= csrf_field() ?>
                            <div class="mb-3">
                                <label class="form-label text-muted small fw-bold text-uppercase">Beri Nilai Bintang</label>
                                <div class="rating-input">
                                    <input type="radio" id="star5" name="rating" value="5" required/><label for="star5" title="5 stars">★</label>
                                    <input type="radio" id="star4" name="rating" value="4" /><label for="star4" title="4 stars">★</label>
                                    <input type="radio" id="star3" name="rating" value="3" /><label for="star3" title="3 stars">★</label>
                                    <input type="radio" id="star2" name="rating" value="2" /><label for="star2" title="2 stars">★</label>
                                    <input type="radio" id="star1" name="rating" value="1" /><label for="star1" title="1 star">★</label>
                                </div>
                            </div>
                            <div class="mb-3">
                                <textarea name="ulasan" class="form-control" rows="3" placeholder="Ceritakan pelayanan, harga, atau hasil servisnya..." required></textarea>
                            </div>
                            <button type="submit" class="btn btn-danger fw-bold px-4">Kirim Ulasan</button>
                        </form>
                    <?php else: ?>
                        <div class="text-center py-4">
                            <i class="bi bi-shield-lock text-muted fs-1 mb-2 d-block"></i>
                            <p class="mb-3">Kamu harus login untuk bisa memberikan ulasan.</p>
                            <a href="/login" class="btn btn-outline-danger fw-bold px-4">Login Sekarang</a>
                        </div>
                    <?php endif; ?>
                </div>

                <!-- Daftar Review -->
                <?php if(empty($reviews)): ?>
                    <div class="text-center text-muted py-4">Belum ada ulasan untuk bengkel ini. Jadilah yang pertama!</div>
                <?php else: ?>
                    <div class="vstack">
                        <?php foreach($reviews as $rev): ?>
                            <div class="review-card">
                                <div class="d-flex gap-3">
                                    <div class="avatar-circle flex-shrink-0"><?= strtoupper(substr($rev['username'], 0, 1)) ?></div>
                                    <div class="w-100">
                                        <div class="d-flex justify-content-between align-items-center mb-1">
                                            <h6 class="fw-bold mb-0 text-dark"><?= esc($rev['username']) ?></h6>
                                            <span class="text-muted small"><?= date('d M Y', strtotime($rev['created_at'])) ?></span>
                                        </div>
                                        <div class="star-display small mb-2">
                                            <?php for($i=1; $i<=5; $i++) { echo $i <= $rev['rating'] ? '★' : '☆'; } ?>
                                        </div>
                                        <p class="text-secondary mb-0" style="font-size: 15px;"><?= esc($rev['ulasan']) ?></p>
                                    </div>
                                </div>
                            </div>
                        <?php endforeach; ?>
                    </div>
                <?php endif; ?>
            </div>
        </div>

        <!-- Kolom Kanan: Info Praktis & Peta -->
        <div class="col-lg-4">
            <div class="surface-panel position-sticky" style="top: 20px;">
                <h4 class="h5 fw-bold border-bottom pb-3 mb-4">Informasi Kontak</h4>
                
                <ul class="list-unstyled vstack gap-3 mb-4 text-secondary">
                    <li class="d-flex align-items-start gap-3">
                        <i class="bi bi-clock-history fs-5 text-danger"></i>
                        <div>
                            <strong class="text-dark d-block">Jam Operasional</strong>
                            <?= esc($bengkel['jam_operasional']) ?>
                        </div>
                    </li>
                    <li class="d-flex align-items-start gap-3">
                        <i class="bi bi-person-vcard fs-5 text-danger"></i>
                        <div>
                            <strong class="text-dark d-block">Pemilik</strong>
                            <?= esc($bengkel['pemilik']) ?>
                        </div>
                    </li>
                    <li class="d-flex align-items-start gap-3">
                        <i class="bi bi-geo-alt fs-5 text-danger"></i>
                        <div>
                            <strong class="text-dark d-block">Alamat Lengkap</strong>
                            <?= esc($bengkel['alamat']) ?>
                        </div>
                    </li>
                </ul>

                <a href="https://wa.me/<?= preg_replace('/[^0-9]/', '', $bengkel['no_whatsapp']) ?>" target="_blank" class="btn btn-success w-100 fw-bold mb-3 py-2">
                    <i class="bi bi-whatsapp me-2"></i> Hubungi via WhatsApp
                </a>

                <div id="detail-map" class="mt-4"></div>
                
                <a href="https://www.google.com/maps/dir/?api=1&destination=<?= $bengkel['lat'] ?>,<?= $bengkel['lon'] ?>" target="_blank" class="btn btn-outline-danger w-100 fw-bold mt-3">
                    <i class="bi bi-sign-turn-right me-1"></i> Buka Navigasi Google Maps
                </a>
            </div>
        </div>
    </div>
</div>
<?= $this->endSection() ?>

<?= $this->section('scripts') ?>
<script src="https://unpkg.com/leaflet@1.9.4/dist/leaflet.js"></script>
<script>
    // Menampilkan Peta Leaflet untuk Lokasi Bengkel
    const lat = <?= $bengkel['lat'] ?>;
    const lon = <?= $bengkel['lon'] ?>;
    const map = L.map('detail-map').setView([lat, lon], 16);
    
    L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', {
        maxZoom: 19,
        attribution: '&copy; OpenStreetMap'
    }).addTo(map);

    L.marker([lat, lon]).addTo(map)
        .bindPopup("<b><?= esc($bengkel['nama_bengkel']) ?></b>")
        .openPopup();
</script>
<?= $this->endSection() ?>