<?= $this->extend('layout/template') ?>
<?= $this->section('content') ?>

<style>
    :root {
        --crimson-red: #B91C1C;
    }

    /* ── ABOUT HERO ── */
    .about-hero {
        position: relative;
        background-color: #111111;
        background-image:
            linear-gradient(rgba(255,255,255,0.03) 1px, transparent 1px),
            linear-gradient(90deg, rgba(255,255,255,0.03) 1px, transparent 1px);
        background-size: 48px 48px;
        overflow: hidden;
        padding: 90px 0 80px;
    }

    .about-hero__glow {
        position: absolute;
        top: -80px;
        right: -80px;
        width: 400px;
        height: 400px;
        border-radius: 50%;
        background: var(--crimson-red);
        opacity: 0.10;
        filter: blur(70px);
        pointer-events: none;
    }

    .about-hero__tag {
        display: inline-flex;
        align-items: center;
        gap: 8px;
        font-size: 11px;
        font-weight: 700;
        letter-spacing: 0.14em;
        text-transform: uppercase;
        color: var(--crimson-red);
        margin-bottom: 18px;
    }

    .about-hero__tag::before {
        content: '';
        display: block;
        width: 22px;
        height: 2px;
        background: var(--crimson-red);
        border-radius: 2px;
        flex-shrink: 0;
    }

    .about-hero__title {
        font-size: clamp(42px, 6vw, 76px);
        font-weight: 800;
        line-height: 1.0;
        color: #ffffff;
        margin: 0 0 20px;
        letter-spacing: -0.025em;
    }

    .about-hero__title span { color: var(--crimson-red); }

    .about-hero__sub {
        font-size: 17px;
        font-weight: 300;
        color: rgba(255,255,255,0.50);
        max-width: 500px;
        line-height: 1.7;
        margin: 0;
    }

    .about-hero__watermark {
        position: absolute;
        right: -10px;
        bottom: -20px;
        font-size: 200px;
        font-weight: 900;
        color: rgba(255,255,255,0.03);
        line-height: 1;
        user-select: none;
        pointer-events: none;
        letter-spacing: -0.04em;
    }

    /* ── MARQUEE ── */
    .marquee-strip {
        background: var(--crimson-red);
        padding: 13px 0;
        overflow: hidden;
        white-space: nowrap;
    }

    .marquee-track {
        display: inline-flex;
        gap: 40px;
        animation: marquee 20s linear infinite;
    }

    .marquee-item {
        font-size: 11px;
        font-weight: 700;
        letter-spacing: 0.13em;
        text-transform: uppercase;
        color: rgba(255,255,255,0.80);
        display: flex;
        align-items: center;
        gap: 14px;
        flex-shrink: 0;
    }

    .marquee-item::after { content: '✦'; font-size: 7px; opacity: 0.45; }

    @keyframes marquee {
        from { transform: translateX(0); }
        to   { transform: translateX(-50%); }
    }

    /* ── ABOUT BAND (same as hero-band) ── */
    .about-band {
        background-color: #ffffff;
        border-top: 1px solid #fee2e2;
        border-bottom: 1px solid #fee2e2;
    }

    /* ── INFO PANELS ── */
    .about-panel {
        background-color: #fff1f2;
        border: 1px solid #fecaca;
        border-radius: 16px;
        padding: 32px 28px;
        height: 100%;
        transition: box-shadow 0.2s;
    }

    .about-panel:hover {
        box-shadow: 0 10px 30px rgba(185, 28, 28, 0.10);
    }

    .about-panel__num {
        font-size: 64px;
        font-weight: 900;
        color: #fecaca;
        line-height: 1;
        letter-spacing: -0.04em;
        margin-bottom: 4px;
    }

    .about-panel__title {
        font-size: 17px;
        font-weight: 700;
        color: #111111;
        margin: 0 0 12px;
    }

    .about-panel__text {
        font-size: 15px;
        color: #64748b;
        line-height: 1.75;
        margin: 0;
    }

    /* Feature list */
    .feat-list {
        list-style: none;
        padding: 0;
        margin: 0;
        display: flex;
        flex-direction: column;
        gap: 13px;
    }

    .feat-list li {
        display: flex;
        gap: 11px;
        align-items: flex-start;
        font-size: 14px;
        color: #64748b;
        line-height: 1.6;
    }

    .feat-tag {
        flex-shrink: 0;
        background: #fff;
        border: 1px solid #fecaca;
        color: var(--crimson-red);
        font-size: 10px;
        font-weight: 700;
        letter-spacing: 0.06em;
        text-transform: uppercase;
        padding: 3px 8px;
        border-radius: 4px;
        margin-top: 1px;
    }

    /* ── TEAM SECTION ── */
    .team-section {
        background: linear-gradient(135deg, #c92222 0%, #8b1515 100%);
        padding: 80px 0 90px;
    }

    .team-section__tag {
        display: inline-flex;
        align-items: center;
        gap: 8px;
        font-size: 11px;
        font-weight: 700;
        letter-spacing: 0.14em;
        text-transform: uppercase;
        color: rgba(255,255,255,0.65);
        margin-bottom: 14px;
    }

    .team-section__tag::before {
        content: '';
        display: block;
        width: 22px;
        height: 2px;
        background: rgba(255,255,255,0.5);
        border-radius: 2px;
    }

    .team-section__title {
        font-size: clamp(26px, 3.5vw, 42px);
        font-weight: 800;
        color: #ffffff;
        letter-spacing: -0.02em;
        margin: 0 0 8px;
    }

    .team-section__sub {
        font-size: 15px;
        font-weight: 300;
        color: rgba(255,255,255,0.55);
        max-width: 480px;
        margin: 0 0 52px;
        line-height: 1.65;
    }

    /* ── MEMBER CARD ── */
    .member-card {
        background: #ffffff;
        border-radius: 16px;
        overflow: hidden;
        transition: transform 0.3s ease, box-shadow 0.3s ease;
        height: 100%;
    }

    .member-card:hover {
        transform: translateY(-8px);
        box-shadow: 0 20px 40px rgba(0,0,0,0.25);
    }

    .member-card__photo {
        width: 100%;
        aspect-ratio: 3/4;
        object-fit: cover;
        display: block;
        background-color: #f1f5f9;
    }

    /* Placeholder photo fallback */
    .member-card__photo-placeholder {
        width: 100%;
        aspect-ratio: 3/4;
        display: flex;
        flex-direction: column;
        align-items: center;
        justify-content: center;
        background: linear-gradient(160deg, #fee2e2 0%, #fecaca 100%);
        gap: 12px;
    }

    .member-card__initials {
        width: 80px;
        height: 80px;
        border-radius: 50%;
        background: var(--crimson-red);
        color: #fff;
        font-size: 26px;
        font-weight: 800;
        display: flex;
        align-items: center;
        justify-content: center;
        letter-spacing: -0.02em;
    }

    .member-card__body {
        padding: 20px 20px 22px;
        border-top: 3px solid var(--crimson-red);
    }

    .member-card__name {
        font-size: 16px;
        font-weight: 700;
        color: #111111;
        margin: 0 0 4px;
        letter-spacing: -0.01em;
    }

    .member-card__role {
        font-size: 11px;
        font-weight: 700;
        letter-spacing: 0.10em;
        text-transform: uppercase;
        color: var(--crimson-red);
        margin: 0 0 10px;
    }

    .member-card__nim {
        font-size: 12px;
        color: #94a3b8;
        margin: 0;
    }

    /* ── RESPONSIVE ── */
    @media (max-width: 767px) {
        .about-hero { padding: 60px 0 56px; }
        .about-panel { padding: 24px 20px; }
        .team-section { padding: 56px 0 64px; }
    }
</style>

<div>

  <!-- ── HERO ── -->
  <section class="about-hero">
    <div class="about-hero__glow"></div>
    <div class="container position-relative" style="z-index:2;">
      <div class="about-hero__tag">About the platform</div>
      <h1 class="about-hero__title">Tentang<br><span>URBENG</span></h1>
      <p class="about-hero__sub">
        Website ini dirancang untuk membantu pengguna menemukan bengkel terdekat secara cepat, terutama saat sedang butuh bantuan di jalan.
      </p>
    </div>
    <div class="about-hero__watermark" aria-hidden="true">U</div>
  </section>

  <!-- ── MARQUEE ── -->
  <div class="marquee-strip" aria-hidden="true">
    <div class="marquee-track">
      <span class="marquee-item">Find Workshop</span>
      <span class="marquee-item">Rekomendasi Cerdas</span>
      <span class="marquee-item">Verifikasi Admin</span>
      <span class="marquee-item">Realtime Routing</span>
      <span class="marquee-item">Penilaian Pengguna</span>
      <span class="marquee-item">GIS Powered</span>
      <span class="marquee-item">Find Workshop</span>
      <span class="marquee-item">Rekomendasi Cerdas</span>
      <span class="marquee-item">Verifikasi Admin</span>
      <span class="marquee-item">Realtime Routing</span>
      <span class="marquee-item">Penilaian Pengguna</span>
      <span class="marquee-item">GIS Powered</span>
    </div>
  </div>

  <!-- ── INFO PANELS ── -->
  <section class="about-band">
    <div class="container py-5">
      <div class="row g-4">

        <div class="col-lg-6">
          <div class="about-panel">
            <div class="about-panel__num" aria-hidden="true">01</div>
            <h2 class="about-panel__title">Masalah yang diselesaikan</h2>
            <p class="about-panel__text">
              Banyak bengkel kecil belum tercatat rapi di peta umum. Akibatnya, pengguna sering tahu ada bengkel di sekitar, tapi sulit menemukan arah, jam buka, atau tingkat kepercayaannya.
            </p>
            <p class="about-panel__text mt-3">
              BengkelUrgent menggabungkan data bengkel, verifikasi admin, penilaian pengguna, dan penentuan rute langsung dari posisi realtime pengguna.
            </p>
          </div>
        </div>

        <div class="col-lg-6">
          <div class="about-panel">
            <div class="about-panel__num" aria-hidden="true">02</div>
            <h2 class="about-panel__title">Struktur fitur utama</h2>
            <ul class="feat-list">
              <li>
                <span class="feat-tag">Map</span>
                <span><strong class="text-dark fw-semibold">Find Workshop</strong> — menampilkan peta, daftar bengkel, dan jalur ke bengkel terpilih.</span>
              </li>
              <li>
                <span class="feat-tag">AI</span>
                <span><strong class="text-dark fw-semibold">Recommendation</strong> — memadukan jarak, rating, dan jumlah review menjadi urutan rekomendasi.</span>
              </li>
              <li>
                <span class="feat-tag">User</span>
                <span><strong class="text-dark fw-semibold">Your Workshop</strong> — pengajuan bengkel oleh user yang nantinya diverifikasi admin.</span>
              </li>
              <li>
                <span class="feat-tag">Admin</span>
                <span><strong class="text-dark fw-semibold">Admin Side</strong> — memverifikasi workshop, mengubah status, dan mengedit review.</span>
              </li>
            </ul>
          </div>
        </div>

      </div>
    </div>
  </section>

  <!-- ── TIM PENGEMBANG ── -->
    <section class="team-section">
      <div class="container">

        <div class="about-panel__num text-white" style="opacity:0.32; font-size:72px; margin-bottom:0px;" aria-hidden="true">03</div>
        <div class="team-section__tag">Tim Pengembang</div>
        <h2 class="team-section__title">Orang-orang di balik<br>URBENG</h2>
        <p class="team-section__sub">
          Enam mahasiswa yang membangun platform ini dari nol — dari desain database hingga antarmuka pengguna.
        </p>

        <?php
          $teamMembers = [
            [
              'role'  => 'Project Lead',
              'name'  => 'Aldi Beneditc Purba',
              'nim'   => '2305181102',
              'photo' => 'projectlead.png',
            ],
            [
              'role'  => 'Backend Developer',
              'name'  => 'Sarah Aulia Rahmah',
              'nim'   => 'NIM / Identitas',
              'photo' => 'backenddeveloper.png',
            ],
            [
              'role'  => 'Frontend Developer',
              'name'  => 'Risfy Wahyu Zumardi',
              'nim'   => 'NIM / Identitas',
              'photo' => 'frontenddeveloper.png',
            ],
            [
              'role'  => 'UI/UX Designer',
              'name'  => 'Syahrul Ramadhan',
              'nim'   => '2305181006',
              'photo' => 'uiuxdesigner.png',
            ],
            [
              'role'  => 'Database Admin',
              'name'  => 'Thoriq Haqqi Adha',
              'nim'   => '2305181014',
              'photo' => 'databaseadmin.png',
            ],
            [
              'role'  => 'Quality Assurance',
              'name'  => 'Fahreza',
              'nim'   => '2305181066',
              'photo' => 'qualityassurance.png',
            ],
          ];
        ?>

        <div class="row g-4">
          <?php foreach ($teamMembers as $member): ?>
            <div class="col-6 col-md-4 col-lg-4">
              <div class="member-card">

                <img
                  src="<?= base_url('images/' . $member['photo']) ?>"
                  alt="Foto <?= esc($member['name']) ?>"
                  class="member-card__photo"
                  loading="lazy"
                  onerror="this.style.display='none'; this.nextElementSibling.style.display='flex';"
                >

                <div class="member-card__photo-placeholder" style="display:none;">
                  <div class="member-card__initials">
                    <?= esc(strtoupper(substr($member['name'], 0, 1))) ?>
                  </div>
                  <span style="font-size:12px; color:#b91c1c; font-weight:600; letter-spacing:0.06em; text-transform:uppercase;">
                    Foto
                  </span>
                </div>

                <div class="member-card__body">
                  <p class="member-card__role"><?= esc($member['role']) ?></p>
                  <h3 class="member-card__name"><?= esc($member['name']) ?></h3>
                  <p class="member-card__nim"><?= esc($member['nim']) ?></p>
                </div>

              </div>
            </div>
          <?php endforeach; ?>
        </div><!-- /row -->

      </div>
</section>

</div>

<?= $this->endSection() ?>