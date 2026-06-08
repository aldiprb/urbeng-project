<?= $this->extend('layout/template') ?>

<?= $this->section('head') ?>
<style>
    :root {
        --crimson-red: #B91C1C;
        --crimson-dark: #7f1d1d;
        --crimson-light: #FEF2F2;
        --crimson-border: #fecaca;
        --ink: #0f0f0f;
        --muted: #64748b;
        --border: #e5e7eb;
        --bg: #f5f4f2;
        --white: #ffffff;
    }

    /* ── PAGE ── */
    .profile-page { background: var(--bg); min-height: 100vh; }

    /* ── HERO STRIP ── */
    .profile-hero {
        background: var(--ink);
        position: relative;
        overflow: hidden;
        padding: 44px 0 80px;
    }

    .profile-hero::before {
        content: '';
        position: absolute;
        inset: 0;
        background-image:
            linear-gradient(rgba(255,255,255,0.025) 1px, transparent 1px),
            linear-gradient(90deg, rgba(255,255,255,0.025) 1px, transparent 1px);
        background-size: 40px 40px;
        pointer-events: none;
    }

    .profile-hero__glow {
        position: absolute;
        bottom: -60px;
        right: -40px;
        width: 300px;
        height: 300px;
        background: var(--crimson-red);
        border-radius: 50%;
        opacity: 0.11;
        filter: blur(64px);
        pointer-events: none;
    }

    .profile-hero__inner {
        position: relative;
        z-index: 2;
        display: flex;
        align-items: center;
        gap: 28px;
    }

    /* Avatar in hero */
    .profile-avatar-wrap {
        position: relative;
        flex-shrink: 0;
    }

    .profile-avatar {
        width: 96px;
        height: 96px;
        border-radius: 50%;
        object-fit: cover;
        border: 3px solid rgba(255,255,255,0.15);
        display: block;
    }

    .profile-avatar-btn {
        position: absolute;
        bottom: 0;
        right: 0;
        width: 30px;
        height: 30px;
        background: var(--crimson-red);
        border-radius: 50%;
        border: 2px solid var(--ink);
        display: flex;
        align-items: center;
        justify-content: center;
        cursor: pointer;
        font-size: 12px;
        color: #fff;
        transition: background 0.2s, transform 0.2s;
    }

    .profile-avatar-btn:hover { background: #991b1b; transform: scale(1.1); }

    .profile-hero__meta { flex: 1; }

    .profile-hero__tag {
        display: inline-flex;
        align-items: center;
        gap: 7px;
        font-size: 10px;
        font-weight: 700;
        letter-spacing: 0.13em;
        text-transform: uppercase;
        color: var(--crimson-red);
        margin-bottom: 8px;
    }

    .profile-hero__tag::before {
        content: '';
        width: 18px;
        height: 2px;
        background: var(--crimson-red);
        border-radius: 2px;
        display: block;
    }

    .profile-hero__name {
        font-size: clamp(22px, 3vw, 32px);
        font-weight: 800;
        color: #fff;
        letter-spacing: -0.02em;
        margin: 0 0 4px;
    }

    .profile-hero__email {
        font-size: 13px;
        color: rgba(255,255,255,0.40);
        margin: 0;
    }

    .profile-hero__stats {
        display: flex;
        gap: 24px;
        margin-top: 20px;
    }

    .profile-stat {
        display: flex;
        flex-direction: column;
        gap: 2px;
    }

    .profile-stat__num {
        font-size: 20px;
        font-weight: 800;
        color: #fff;
        letter-spacing: -0.02em;
        line-height: 1;
    }

    .profile-stat__label {
        font-size: 11px;
        color: rgba(255,255,255,0.35);
        font-weight: 500;
        letter-spacing: 0.04em;
        text-transform: uppercase;
    }

    /* ── CARDS PULLED UP ── */
    .profile-body {
        margin-top: -40px;
        padding-bottom: 60px;
        position: relative;
        z-index: 3;
    }

    /* ── FORM CARD ── */
    .profile-card {
        background: var(--white);
        border-radius: 16px;
        border: 1px solid var(--border);
        overflow: hidden;
    }

    .profile-card__head {
        padding: 20px 24px 16px;
        border-bottom: 1px solid var(--border);
        display: flex;
        align-items: center;
        gap: 10px;
    }

    .profile-card__head-dot {
        width: 8px;
        height: 8px;
        border-radius: 50%;
        background: var(--crimson-red);
        flex-shrink: 0;
    }

    .profile-card__head-title {
        font-size: 14px;
        font-weight: 700;
        color: var(--ink);
        margin: 0;
        letter-spacing: -0.01em;
    }

    .profile-card__body { padding: 24px; }

    /* Form fields */
    .pf-field { margin-bottom: 16px; }

    .pf-label {
        display: block;
        font-size: 11px;
        font-weight: 700;
        letter-spacing: 0.07em;
        text-transform: uppercase;
        color: var(--muted);
        margin-bottom: 6px;
    }

    .pf-input {
        width: 100%;
        height: 46px;
        border-radius: 10px;
        border: 1px solid var(--border);
        background: #fafafa;
        padding: 0 14px;
        font-size: 14px;
        color: var(--ink);
        outline: none;
        transition: border-color 0.2s, box-shadow 0.2s, background 0.2s;
        box-sizing: border-box;
    }

    .pf-input:focus {
        border-color: var(--crimson-red);
        background: var(--white);
        box-shadow: 0 0 0 3px rgba(185,28,28,0.09);
    }

    .pf-input[readonly] {
        background: #f3f4f6;
        color: var(--muted);
        cursor: not-allowed;
    }

    .pf-hint {
        font-size: 11px;
        color: #9ca3af;
        margin-top: 5px;
        display: block;
    }

    .pf-submit {
        width: 100%;
        height: 48px;
        border-radius: 10px;
        border: none;
        background: var(--crimson-red);
        color: #fff;
        font-size: 14px;
        font-weight: 700;
        cursor: pointer;
        margin-top: 8px;
        transition: background 0.2s, transform 0.15s;
        display: flex;
        align-items: center;
        justify-content: center;
        gap: 8px;
    }

    .pf-submit:hover { background: #991b1b; transform: translateY(-1px); }

    /* Divider row */
    .pf-divider {
        display: flex;
        align-items: center;
        gap: 10px;
        margin: 20px 0;
        font-size: 11px;
        font-weight: 600;
        letter-spacing: 0.07em;
        text-transform: uppercase;
        color: #d1d5db;
    }

    .pf-divider::before,
    .pf-divider::after {
        content: '';
        flex: 1;
        height: 1px;
        background: var(--border);
    }

    /* ── REVIEWS ── */
    .review-card {
        background: var(--white);
        border: 1px solid var(--border);
        border-radius: 12px;
        padding: 16px 18px;
        transition: all 0.2s ease;
        position: relative;
        overflow: hidden;
    }

    .review-card::before {
        content: '';
        position: absolute;
        left: 0;
        top: 0;
        bottom: 0;
        width: 3px;
        background: var(--border);
        transition: background 0.2s;
    }

    .review-card:hover {
        border-color: var(--crimson-border);
        box-shadow: 0 4px 16px rgba(185,28,28,0.07);
        transform: translateY(-2px);
    }

    .review-card:hover::before { background: var(--crimson-red); }

    .review-card__bengkel {
        font-size: 15px;
        font-weight: 700;
        color: var(--ink);
        text-decoration: none;
        display: block;
        margin-bottom: 2px;
        letter-spacing: -0.01em;
    }

    .review-card__bengkel:hover { color: var(--crimson-red); }

    .review-card__loc {
        font-size: 12px;
        color: var(--muted);
        margin: 0 0 8px;
        display: flex;
        align-items: center;
        gap: 4px;
    }

    .review-card__stars {
        font-size: 13px;
        letter-spacing: 1px;
        margin-bottom: 6px;
    }

    .review-card__text {
        font-size: 13px;
        color: #4b5563;
        line-height: 1.6;
        margin: 0;
        font-style: italic;
    }

    .review-card__date {
        font-size: 11px;
        color: #9ca3af;
        margin-top: 8px;
        display: block;
    }

    /* Empty state */
    .profile-empty {
        text-align: center;
        padding: 48px 20px;
        color: var(--muted);
    }

    .profile-empty__icon {
        font-size: 36px;
        opacity: 0.25;
        margin-bottom: 12px;
        display: block;
    }

    .profile-empty p {
        font-size: 14px;
        line-height: 1.65;
        margin: 0;
    }

    /* Flash alerts */
    .pf-alert {
        border-radius: 10px;
        padding: 12px 16px;
        font-size: 13px;
        margin-bottom: 20px;
        border: none;
        display: flex;
        align-items: center;
        gap: 10px;
    }

    .pf-alert-success {
        background: #f0fdf4;
        color: #166534;
        border-left: 3px solid #16a34a;
    }

    .pf-alert-danger {
        background: var(--crimson-light);
        color: var(--crimson-red);
        border-left: 3px solid var(--crimson-red);
    }

    /* Reviews scroll */
    .review-scroll {
        display: flex;
        flex-direction: column;
        gap: 10px;
        max-height: 520px;
        overflow-y: auto;
        padding-right: 4px;
        scrollbar-width: thin;
        scrollbar-color: var(--crimson-border) transparent;
    }

    .review-scroll::-webkit-scrollbar { width: 4px; }
    .review-scroll::-webkit-scrollbar-track { background: transparent; }
    .review-scroll::-webkit-scrollbar-thumb { background: var(--crimson-border); border-radius: 4px; }

    /* ── RESPONSIVE ── */
    @media (max-width: 767px) {
        .profile-hero { padding: 32px 0 64px; }
        .profile-hero__inner { flex-direction: column; text-align: center; gap: 16px; }
        .profile-hero__tag { justify-content: center; }
        .profile-hero__stats { justify-content: center; }
        .profile-body { margin-top: -28px; }
    }
</style>
<?= $this->endSection() ?>

<?= $this->section('content') ?>
<?php
    $avatar = $user['avatar'] ?: 'https://ui-avatars.com/api/?name=' . urlencode($user['username']) . '&background=B91C1C&color=fff&size=200';
    $reviewCount = count($myReviews);
    $avgRating = $reviewCount
        ? round(array_sum(array_column($myReviews, 'rating')) / $reviewCount, 1)
        : 0;
?>

<div class="profile-page">

    <!-- ── HERO ── -->
    <div class="profile-hero">
        <div class="profile-hero__glow"></div>
        <div class="container">
            <div class="profile-hero__inner">

                <div class="profile-avatar-wrap">
                    <img src="<?= esc($avatar) ?>" alt="Avatar" class="profile-avatar" id="avatar-preview">
                    <label for="avatar-input" class="profile-avatar-btn" title="Ganti Foto">
                        <i class="bi bi-camera-fill"></i>
                    </label>
                </div>

                <div class="profile-hero__meta">
                    <div class="profile-hero__tag">Profil Pengguna</div>
                    <h1 class="profile-hero__name"><?= esc($user['username']) ?></h1>
                    <p class="profile-hero__email"><?= esc($user['email']) ?></p>
                    <div class="profile-hero__stats">
                        <div class="profile-stat">
                            <span class="profile-stat__num"><?= $reviewCount ?></span>
                            <span class="profile-stat__label">Ulasan</span>
                        </div>
                        <?php if ($reviewCount > 0): ?>
                        <div class="profile-stat">
                            <span class="profile-stat__num"><?= $avgRating ?></span>
                            <span class="profile-stat__label">Rata-rata ⭐</span>
                        </div>
                        <?php endif; ?>
                    </div>
                </div>

            </div>
        </div>
    </div>

    <!-- ── BODY ── -->
    <div class="profile-body">
        <div class="container">

            <?php if (session()->getFlashdata('success')): ?>
                <div class="pf-alert pf-alert-success mb-4">
                    <i class="bi bi-check-circle-fill"></i>
                    <?= session()->getFlashdata('success') ?>
                </div>
            <?php endif; ?>

            <?php if (session()->getFlashdata('error')): ?>
                <div class="pf-alert pf-alert-danger mb-4">
                    <i class="bi bi-exclamation-triangle-fill"></i>
                    <?= session()->getFlashdata('error') ?>
                </div>
            <?php endif; ?>

            <div class="row g-4">

                <!-- ── FORM COLUMN ── -->
                <div class="col-lg-5">
                    <div class="profile-card">
                        <div class="profile-card__head">
                            <div class="profile-card__head-dot"></div>
                            <h2 class="profile-card__head-title">Pengaturan Akun</h2>
                        </div>
                        <div class="profile-card__body">

                            <form action="/profile/update" method="post" enctype="multipart/form-data">
                                <?= csrf_field() ?>
                                <input type="file" id="avatar-input" name="avatar" class="d-none" accept="image/*" onchange="previewImage(event)">

                                <div class="pf-field">
                                    <label class="pf-label">Email</label>
                                    <input type="email" class="pf-input" value="<?= esc($user['email']) ?>" readonly>
                                    <span class="pf-hint">Email tidak dapat diubah.</span>
                                </div>

                                <div class="pf-field">
                                    <label class="pf-label" for="pf-username">Username</label>
                                    <input id="pf-username" type="text" name="username" class="pf-input" value="<?= esc($user['username']) ?>" required>
                                </div>

                                <div class="pf-divider">Password</div>

                                <div class="pf-field">
                                    <label class="pf-label" for="pf-password">Password Baru <span style="color:#9ca3af; font-weight:400; text-transform:none; letter-spacing:0;">(Opsional)</span></label>
                                    <input id="pf-password" type="password" name="password" class="pf-input" placeholder="Kosongkan jika tidak ingin mengubah">
                                    <span class="pf-hint">Minimal 8 karakter.</span>
                                </div>

                                <button type="submit" class="pf-submit">
                                    <i class="bi bi-check-lg"></i> Simpan Perubahan
                                </button>
                            </form>

                        </div>
                    </div>
                </div>

                <!-- ── REVIEWS COLUMN ── -->
                <div class="col-lg-7">
                    <div class="profile-card h-100">
                        <div class="profile-card__head">
                            <div class="profile-card__head-dot"></div>
                            <h2 class="profile-card__head-title">Riwayat Ulasan</h2>
                            <span style="margin-left:auto; font-size:12px; background:var(--crimson-light); color:var(--crimson-red); padding:3px 10px; border-radius:100px; font-weight:700;">
                                <?= $reviewCount ?> ulasan
                            </span>
                        </div>
                        <div class="profile-card__body">

                            <?php if (empty($myReviews)): ?>
                                <div class="profile-empty">
                                    <span class="profile-empty__icon">💬</span>
                                    <p>Kamu belum pernah memberikan ulasan.<br>Yuk, bantu pengendara lain dengan mereview bengkel!</p>
                                </div>
                            <?php else: ?>
                                <div class="review-scroll">
                                    <?php foreach ($myReviews as $rev): ?>
                                        <div class="review-card">
                                            <a href="/workshop/<?= $rev['bengkel_id'] ?>" class="review-card__bengkel">
                                                <?= esc($rev['nama_bengkel']) ?>
                                            </a>
                                            <p class="review-card__loc">
                                                <i class="bi bi-geo-alt"></i> <?= esc($rev['kecamatan']) ?>
                                            </p>
                                            <div class="review-card__stars text-warning">
                                                <?php for ($i = 1; $i <= 5; $i++) { echo $i <= $rev['rating'] ? '★' : '☆'; } ?>
                                            </div>
                                            <p class="review-card__text">"<?= esc($rev['ulasan']) ?>"</p>
                                            <span class="review-card__date">
                                                <i class="bi bi-clock"></i> <?= date('d M Y', strtotime($rev['created_at'])) ?>
                                            </span>
                                        </div>
                                    <?php endforeach; ?>
                                </div>
                            <?php endif; ?>

                        </div>
                    </div>
                </div>

            </div>
        </div>
    </div>

</div>
<?= $this->endSection() ?>

<?= $this->section('scripts') ?>
<script>
    function previewImage(event) {
        var reader = new FileReader();
        reader.onload = function () {
            document.getElementById('avatar-preview').src = reader.result;
        };
        reader.readAsDataURL(event.target.files[0]);
    }
</script>
<?= $this->endSection() ?>