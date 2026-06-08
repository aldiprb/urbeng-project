<?= $this->extend('layout/template') ?>

<?= $this->section('content') ?>

<style>
    :root {
        --crimson-red: #B91C1C;
    }

    /* Styling Khusus Landing Page Baru */
    .urbeng-landing {
        position: relative;
        height: 100vh;
        min-height: 600px;
        background-image: url('<?= base_url('images/landing_bg.png') ?>');
        background-size: cover;
        background-position: center;
        background-attachment: fixed;
        display: flex;
        align-items: center;
        justify-content: center;
        overflow: hidden;
    }

    .landing-overlay {
        position: absolute;
        top: 0; left: 0; right: 0; bottom: 0;
        background-color: rgba(185, 28, 28, 0);
        z-index: 1;
    }

    .landing-content {
        position: relative;
        z-index: 2;
        text-align: center;
        max-width: 950px;
        padding: 0 20px;
    }

    .landing-hover-trigger {
        cursor: pointer;
        padding: 20px;
    }

    .landing-logo {
        height: 240px;
        width: auto;
        transition: transform 0.6s cubic-bezier(0.16, 1, 0.3, 1);
        filter: brightness(0) invert(1); 
        position: relative;
        right: 80px;
    }

    .landing-description {
        margin-top: 2rem;
        max-height: 0;
        opacity: 0;
        overflow: hidden;
        transition: all 1.6s cubic-bezier(0.16, 1, 0.3, 1);
        color: white;
        font-size: 0.95rem;
        line-height: 1.8;
        text-align: justify;
        font-weight: 500;
        text-shadow: 10px 10px 20px rgba(0,0,0,0.3);
    }

    .landing-hover-trigger:hover .landing-logo {
        transform: translateY(-15px);
    }

    .landing-hover-trigger:hover .landing-description {
        max-height: 600px;
        opacity: 1;
        transform: translateY(-5px);
    }

    @media (max-width: 768px) {
        .landing-logo { height: 80px; right: 0; }
        .landing-description {
            font-size: 0.85rem;
            line-height: 1.6;
            text-align: left;
        }
    }

    /* ========================================= */
    /* STYLING NUANSA MERAH UNTUK HERO BAND      */
    /* ========================================= */
    .hero-band {
        background-color: #ffffff; 
        border-top: 1px solid #fee2e2;
        border-bottom: 1px solid #fee2e2;
    }

    .hero-panel {
        background-color: #fff1f2; 
        border: 1px solid #fecaca;
        border-radius: 16px;
        padding: 24px;
        box-shadow: 0 10px 30px rgba(185, 28, 28, 0.08); 
    }

    .stats-grid {
        display: grid;
        grid-template-columns: 1fr 1fr;
        gap: 12px;
        margin-bottom: 24px;
    }

    .stat-box {
        background-color: #ffffff;
        border: 1px solid #fecaca;
        border-radius: 12px;
        padding: 16px;
        text-align: left;
    }

    .stat-box strong {
        color: var(--crimson-red);
        font-size: 1.6rem;
        display: block;
        margin-top: 4px;
    }

    .stat-label {
        color: #64748b;
        font-size: 0.85rem;
        font-weight: 500;
    }

    .featured-item {
        background-color: #ffffff;
        border: 1px solid #fecaca;
        border-radius: 12px;
        padding: 16px;
        margin-bottom: 12px;
        display: flex;
        justify-content: space-between;
        align-items: center;
        transition: all 0.2s ease-in-out;
    }

    .featured-item:hover {
        border-color: var(--crimson-red);
        transform: translateY(-3px);
        box-shadow: 0 6px 15px rgba(185, 28, 28, 0.1);
    }

    .rating-pill {
        background-color: var(--crimson-red);
        color: white;
        padding: 4px 10px;
        border-radius: 20px;
        font-size: 0.85rem;
        font-weight: bold;
        display: inline-block;
        margin-bottom: 4px;
    }

    /* ========================================= */
    /* STYLING HOW IT WORKS (BACKGROUND GRADASI) */
    /* ========================================= */
    .bg-crimson {
        /* Warna solid untuk cadangan jika browser lawas */
        background-color: var(--crimson-red); 
        /* Efek gradasi linear elegan dari merah sedikit terang ke merah pekat */
        background: linear-gradient(135deg, #c92222 0%, #8b1515 100%);
    }

    .flow-card {
        background-color: #ffffff;
        border: none !important; 
        transition: transform 0.3s ease, box-shadow 0.3s ease;
    }

    .flow-card:hover {
        transform: translateY(-8px); 
        box-shadow: 0 15px 30px rgba(0,0,0,0.2) !important; 
    }

    .flow-icon-wrapper {
        width: 70px;
        height: 70px;
        background-color: #fff1f2; 
        border-radius: 50%;
        display: inline-flex;
        align-items: center;
        justify-content: center;
        margin-bottom: 1rem;
    }
</style>

<section class="urbeng-landing">
    <div class="landing-overlay"></div>
    <div class="landing-content">
        <div class="landing-hover-trigger">
            <img src="<?= base_url('images/urbeng_logo.png') ?>" alt="UrBeng Logo" class="landing-logo">
            
            <div class="landing-description text-center">
                <p>UrBeng (Urgensi Bengkel) hadir sebagai solusi inovatif berbasis Sistem Informasi Geografis (SIG) yang dirancang khusus untuk membantu pengendara di Kota Medan menemukan bengkel kendaraan terdekat secara cepat, akurat, dan real-time. Dengan mengintegrasikan teknologi pemetaan interaktif Leaflet.js dan basis data spasial PostGIS, platform ini memungkinkan pengguna untuk mendeteksi lokasi GPS mereka secara otomatis guna mencari layanan bengkel dalam radius hingga 5 km, mulai dari bengkel motor, mobil, hingga truk. Tidak hanya sekadar navigasi, UrBeng menyajikan informasi detail yang komprehensif mencakup jam operasional, jenis layanan seperti tambal ban atau servis mesin, hingga rating dan ulasan autentik dari pengguna lain untuk menjamin transparansi kualitas. Dibangun dengan estetika minimalis yang berani dalam balutan tema Crimson Red, website ini juga memperkuat aspek fungsionalitasnya melalui fitur hubungi via WhatsApp secara langsung dan sistem pelaporan pendaftaran bengkel baru oleh masyarakat yang diverifikasi secara ketat oleh admin melalui survei lapangan. Sebagai platform modern yang menggabungkan kemudahan akses web dengan kekuatan analisis data geospasial, UrBeng memastikan bahwa setiap kendala teknis kendaraan di perjalanan dapat teratasi dengan efisiensi maksimal demi kenyamanan berkendara di seluruh penjuru wilayah Medan.</p>
            </div>
        </div>
    </div>
</section>

<section class="hero-band">
    <div class="container py-5 py-lg-6">
        <div class="row align-items-center g-4">
            <div class="col-lg-7">
                <span class="eyebrow text-danger fw-bold text-uppercase">Realtime workshop finder</span>
                <h1 class="display-5 fw-bold text-danger mt-2 mb-3">Temukan bengkel terdekat dan lihat jalur tercepat dari lokasimu saat ini.</h1>
                <p class="hero-copy mb-4 text-secondary fs-5">
                    BengkelUrgent membantu pengguna menemukan bengkel terverifikasi, melihat rute di peta,
                    dan menghubungi bengkel terdekat dengan data yang sudah tersusun rapi di Supabase.
                </p>
                <div class="d-flex flex-wrap gap-2">
                    <a href="/find-workshop" class="btn btn-danger btn-lg">Cari Bengkel</a>
                    <a href="/your-workshop" class="btn btn-outline-danger btn-lg">Tambahkan Bengkel</a>
                </div>
            </div>
            <div class="col-lg-5">
                <div class="hero-panel">
                    <div class="stats-grid">
                        <div class="stat-box">
                            <span class="stat-label">Total bengkel</span>
                            <strong><?= esc((string) $stats['total_bengkel']) ?></strong>
                        </div>
                        <div class="stat-box">
                            <span class="stat-label">Terverifikasi</span>
                            <strong><?= esc((string) $stats['verified_bengkel']) ?></strong>
                        </div>
                        <div class="stat-box">
                            <span class="stat-label">Menunggu verifikasi</span>
                            <strong><?= esc((string) $stats['pending_bengkel']) ?></strong>
                        </div>
                        <div class="stat-box">
                            <span class="stat-label">Rata-rata rating</span>
                            <strong><?= number_format((float) $stats['rata_rating'], 1) ?></strong>
                        </div>
                    </div>

                    <div class="featured-stack">
                        <div class="d-flex justify-content-between align-items-center mb-3">
                            <h2 class="h6 mb-0 text-danger fw-bold">Bengkel unggulan</h2>
                            <a href="/recommendation" class="text-danger text-decoration-none small fw-semibold">Lihat rekomendasi <i class="bi bi-arrow-right"></i></a>
                        </div>

                        <?php if ($featured === []): ?>
                            <p class="text-muted small mb-0">Belum ada data bengkel. Jalankan migrasi atau sambungkan database Supabase untuk menampilkan data.</p>
                        <?php else: ?>
                            <?php foreach ($featured as $bengkel): ?>
                                <article class="featured-item">
                                    <div>
                                        <h3 class="h6 mb-1 fw-bold text-dark"><?= esc($bengkel['nama_bengkel']) ?></h3>
                                        <p class="mb-0 text-muted small"><?= esc($bengkel['alamat']) ?>, <?= esc($bengkel['kecamatan']) ?></p>
                                    </div>
                                    <div class="text-end">
                                        <div class="rating-pill">⭐ <?= number_format((float) $bengkel['rating'], 1) ?></div>
                                        <br>
                                        <small class="text-danger fw-medium" style="font-size: 0.75rem;"><?= esc($bengkel['jenis_layanan']) ?></small>
                                    </div>
                                </article>
                            <?php endforeach; ?>
                        <?php endif; ?>
                    </div>
                </div>
            </div>
        </div>
    </div>
</section>

<section class="page-band bg-crimson py-5">
    <div class="container my-4">
        <div class="section-heading mb-5">
            <span class="text-white fw-bold text-uppercase tracking-wide">How it works</span>
            <h2 class="h2 mt-2 mb-3 text-white fw-bold">Alur utama aplikasi</h2>
            <p class="text-white     mb-0" style="font-size: 1.1rem; max-width: 600px;">Fokusnya tetap sederhana: ambil lokasi realtime, cari bengkel terverifikasi, lalu ikuti jalur tercepat di peta.</p>
        </div>

        <div class="row g-4 mt-3">
            <div class="col-md-4">
                <div class="flow-card p-4 rounded-4 text-center h-100 shadow-lg">
                    <div class="flow-icon-wrapper">
                        <i class="bi bi-geo-alt-fill text-danger fs-2"></i>
                    </div>
                    <h3 class="h5 fw-bold text-dark">1. Ambil lokasi saat ini</h3>
                    <p class="text-secondary mb-0 mt-2">Browser membaca posisi realtime pengguna dan meletakkannya di peta.</p>
                </div>
            </div>
            <div class="col-md-4">
                <div class="flow-card p-4 rounded-4 text-center h-100 shadow-lg">
                    <div class="flow-icon-wrapper">
                        <i class="bi bi-search text-danger fs-2"></i>
                    </div>
                    <h3 class="h5 fw-bold text-dark">2. Cari bengkel terdekat</h3>
                    <p class="text-secondary mb-0 mt-2">Data bengkel diurutkan berdasarkan radius, jarak, dan rating agar cepat dipilih.</p>
                </div>
            </div>
            <div class="col-md-4">
                <div class="flow-card p-4 rounded-4 text-center h-100 shadow-lg">
                    <div class="flow-icon-wrapper">
                        <i class="bi bi-shield-fill-check text-danger fs-2"></i>
                    </div>
                    <h3 class="h5 fw-bold text-dark">3. Admin verifikasi data</h3>
                    <p class="text-secondary mb-0 mt-2">Pengajuan bengkel baru tidak langsung tampil ke publik sebelum diverifikasi.</p>
                </div>
            </div>
        </div>
    </div>
</section>
<?= $this->endSection() ?>