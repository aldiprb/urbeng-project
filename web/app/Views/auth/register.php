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
    }

    body { background: #f5f4f2 !important; }

    .auth-page {
        min-height: 100vh;
        display: grid;
        grid-template-columns: 1fr 1fr;
        overflow: hidden;
    }

    /* ── LEFT: FORM PANEL ── */
    .auth-left {
        display: flex;
        align-items: center;
        justify-content: center;
        padding: 48px 56px;
        background: #ffffff;
        order: 1;
    }

    .auth-form-wrap {
        width: 100%;
        max-width: 400px;
    }

    /* Brand top (mobile only) */
    .auth-mobile-brand {
        display: none;
        align-items: center;
        gap: 10px;
        margin-bottom: 28px;
        text-decoration: none !important;
    }

    .auth-brand__dot {
        width: 32px;
        height: 32px;
        background: var(--crimson-red);
        border-radius: 8px;
        display: flex;
        align-items: center;
        justify-content: center;
        font-size: 14px;
        font-weight: 900;
        color: #fff;
        letter-spacing: -0.03em;
        flex-shrink: 0;
    }

    .auth-brand__name {
        font-size: 18px;
        font-weight: 800;
        color: var(--ink);
        letter-spacing: -0.02em;
    }

    .auth-form-title {
        font-size: 24px;
        font-weight: 800;
        color: var(--ink);
        letter-spacing: -0.02em;
        margin: 0 0 6px;
    }

    .auth-form-sub {
        font-size: 14px;
        color: var(--muted);
        margin: 0 0 28px;
    }

    /* Alerts */
    .auth-alert {
        border-radius: 10px;
        padding: 12px 14px;
        font-size: 13px;
        margin-bottom: 18px;
        border: none;
    }

    .auth-alert-danger {
        background: var(--crimson-light);
        color: var(--crimson-red);
        border-left: 3px solid var(--crimson-red);
    }

    .auth-alert ul { margin: 0; padding-left: 16px; }

    /* Fields */
    .auth-field { margin-bottom: 14px; }

    .auth-field-row {
        display: grid;
        grid-template-columns: 1fr 1fr;
        gap: 12px;
        margin-bottom: 14px;
    }

    .auth-label {
        display: block;
        font-size: 11px;
        font-weight: 700;
        letter-spacing: 0.07em;
        text-transform: uppercase;
        color: var(--muted);
        margin-bottom: 6px;
    }

    .auth-input {
        width: 100%;
        height: 46px;
        border-radius: 10px;
        border: 1px solid var(--border);
        background: #fafafa;
        padding: 0 14px;
        font-size: 15px;
        color: var(--ink);
        outline: none;
        transition: border-color 0.2s, box-shadow 0.2s, background 0.2s;
        display: block;
        box-sizing: border-box;
    }

    .auth-input:focus {
        border-color: var(--crimson-red);
        background: #fff;
        box-shadow: 0 0 0 3px rgba(185,28,28,0.10);
    }

    /* Password strength hint */
    .auth-hint {
        font-size: 11px;
        color: #9ca3af;
        margin-top: 5px;
        display: block;
    }

    /* Submit */
    .auth-submit {
        width: 100%;
        height: 50px;
        border-radius: 10px;
        border: none;
        background: var(--ink);
        color: #fff;
        font-size: 15px;
        font-weight: 700;
        cursor: pointer;
        margin-top: 10px;
        transition: background 0.2s, transform 0.15s;
        display: flex;
        align-items: center;
        justify-content: center;
        gap: 8px;
        letter-spacing: 0.01em;
    }

    .auth-submit:hover { background: #1f2937; transform: translateY(-1px); }
    .auth-submit:active { transform: translateY(0); }

    .auth-divider {
        display: flex;
        align-items: center;
        gap: 12px;
        margin: 20px 0;
        color: #d1d5db;
        font-size: 12px;
        font-weight: 600;
        letter-spacing: 0.08em;
        text-transform: uppercase;
    }

    .auth-divider::before,
    .auth-divider::after {
        content: '';
        flex: 1;
        height: 1px;
        background: var(--border);
    }

    .auth-footer-text {
        text-align: center;
        font-size: 13px;
        color: var(--muted);
    }

    .auth-footer-text a {
        color: var(--crimson-red) !important;
        font-weight: 700;
        text-decoration: none;
    }

    .auth-footer-text a:hover { text-decoration: underline; }

    /* ── RIGHT: BRANDING PANEL ── */
    .auth-right {
        position: relative;
        background: var(--crimson-red);
        display: flex;
        flex-direction: column;
        justify-content: space-between;
        padding: 48px 56px;
        overflow: hidden;
        order: 2;
    }

    /* Dot grid */
    .auth-right::before {
        content: '';
        position: absolute;
        inset: 0;
        background-image: radial-gradient(rgba(255,255,255,0.12) 1px, transparent 1px);
        background-size: 28px 28px;
        pointer-events: none;
    }

    /* Dark glow */
    .auth-right__glow {
        position: absolute;
        top: -60px;
        left: -60px;
        width: 320px;
        height: 320px;
        background: #7f1d1d;
        border-radius: 50%;
        opacity: 0.45;
        filter: blur(64px);
        pointer-events: none;
    }

    .auth-right__top {
        position: relative;
        z-index: 2;
        display: flex;
        align-items: center;
        gap: 10px;
        text-decoration: none !important;
    }

    .auth-right__brand-dot {
        width: 32px;
        height: 32px;
        background: rgba(255,255,255,0.20);
        border: 1px solid rgba(255,255,255,0.25);
        border-radius: 8px;
        display: flex;
        align-items: center;
        justify-content: center;
        font-size: 14px;
        font-weight: 900;
        color: #fff;
    }

    .auth-right__brand-name {
        font-size: 18px;
        font-weight: 800;
        color: #fff;
        letter-spacing: -0.02em;
    }

    .auth-right__mid {
        position: relative;
        z-index: 2;
        flex: 1;
        display: flex;
        flex-direction: column;
        justify-content: center;
        padding: 48px 0;
    }

    .auth-right__tag {
        display: inline-flex;
        align-items: center;
        gap: 8px;
        font-size: 11px;
        font-weight: 700;
        letter-spacing: 0.14em;
        text-transform: uppercase;
        color: rgba(255,255,255,0.60);
        margin-bottom: 18px;
    }

    .auth-right__tag::before {
        content: '';
        width: 20px;
        height: 2px;
        background: rgba(255,255,255,0.50);
        border-radius: 2px;
        display: block;
    }

    .auth-right__title {
        font-size: clamp(26px, 2.8vw, 40px);
        font-weight: 800;
        color: #fff;
        letter-spacing: -0.025em;
        line-height: 1.15;
        margin: 0 0 16px;
    }

    .auth-right__desc {
        font-size: 15px;
        font-weight: 300;
        color: rgba(255,255,255,0.60);
        line-height: 1.7;
        max-width: 340px;
        margin: 0 0 36px;
    }

    /* Step indicators */
    .auth-steps {
        display: flex;
        flex-direction: column;
        gap: 14px;
    }

    .auth-step {
        display: flex;
        align-items: center;
        gap: 14px;
        font-size: 13px;
        color: rgba(255,255,255,0.65);
    }

    .auth-step__num {
        width: 28px;
        height: 28px;
        border-radius: 50%;
        background: rgba(255,255,255,0.15);
        border: 1px solid rgba(255,255,255,0.20);
        color: #fff;
        font-size: 12px;
        font-weight: 800;
        display: flex;
        align-items: center;
        justify-content: center;
        flex-shrink: 0;
    }

    .auth-right__bottom {
        position: relative;
        z-index: 2;
        padding-top: 24px;
        border-top: 1px solid rgba(255,255,255,0.15);
    }

    .auth-right__note {
        font-size: 12px;
        color: rgba(255,255,255,0.35);
        line-height: 1.6;
        margin: 0;
    }

    /* ── RESPONSIVE ── */
    @media (max-width: 767px) {
        .auth-page { grid-template-columns: 1fr; }
        .auth-right { order: 1; padding: 32px 28px; min-height: auto; }
        .auth-right__mid { padding: 24px 0; }
        .auth-left { order: 2; padding: 32px 28px; align-items: flex-start; }
        .auth-mobile-brand { display: flex; }
    }
</style>
<?= $this->endSection() ?>

<?= $this->section('content') ?>
<div class="auth-page">

    <!-- ── LEFT: FORM ── -->
    <div class="auth-left">
        <div class="auth-form-wrap">

            <a href="/" class="auth-mobile-brand">
                <img src="<?= base_url('images/urbeng_logo.png') ?>" alt="UrBeng" style="height:32px; width:auto;">
            </a>

            <h2 class="auth-form-title">Buat akun baru</h2>
            <p class="auth-form-sub">Isi data di bawah untuk mulai menggunakan UrBeng.</p>

            <?php if (session()->getFlashdata('error')) : ?>
                <div class="auth-alert auth-alert-danger">
                    <?= session()->getFlashdata('error') ?>
                </div>
            <?php endif; ?>

            <?php if (session()->getFlashdata('errors')) : ?>
                <div class="auth-alert auth-alert-danger">
                    <ul>
                    <?php foreach (session()->getFlashdata('errors') as $err) : ?>
                        <li><?= esc($err) ?></li>
                    <?php endforeach ?>
                    </ul>
                </div>
            <?php endif; ?>

            <?php if (isset($validation)) : ?>
                <div class="auth-alert auth-alert-danger">
                    <?= $validation->listErrors() ?>
                </div>
            <?php endif; ?>

            <form action="/register" method="post">
                <?= csrf_field() ?>

                <div class="auth-field">
                    <label class="auth-label" for="reg-username">Username</label>
                    <input
                        id="reg-username"
                        type="text"
                        name="username"
                        class="auth-input"
                        value="<?= esc(old('username')) ?>"
                        placeholder="Ketik username Anda"
                        required
                    >
                </div>

                <div class="auth-field">
                    <label class="auth-label" for="reg-email">Alamat Email</label>
                    <input
                        id="reg-email"
                        type="email"
                        name="email"
                        class="auth-input"
                        value="<?= esc(old('email')) ?>"
                        placeholder="nama@email.com"
                        required
                    >
                </div>

                <div class="auth-field-row">
                    <div>
                        <label class="auth-label" for="reg-password">Password</label>
                        <input
                            id="reg-password"
                            type="password"
                            name="password"
                            class="auth-input"
                            placeholder="Min. 8 karakter"
                            required
                        >
                    </div>
                    <div>
                        <label class="auth-label" for="reg-password-confirm">Konfirmasi</label>
                        <input
                            id="reg-password-confirm"
                            type="password"
                            name="password_confirmation"
                            class="auth-input"
                            placeholder="Ulangi password"
                            required
                        >
                    </div>
                </div>
                <span class="auth-hint">Password minimal 8 karakter.</span>

                <button type="submit" class="auth-submit">
                    <i class="bi bi-person-plus-fill"></i>
                    Buat Akun
                </button>
            </form>

            <div class="auth-divider">atau</div>

            <div class="auth-footer-text">
                Sudah punya akun? <a href="/login">Login sekarang</a>
            </div>
        </div>
    </div>

    <!-- ── RIGHT: BRANDING ── -->
    <div class="auth-right">
        <div class="auth-right__glow"></div>

        <a href="/" class="auth-right__top">
            <img src="<?= base_url('images/urbeng_logo.png') ?>" alt="UrBeng" style="height:36px; width:auto; filter:brightness(0) invert(1);">
        </a>

        <div class="auth-right__mid">
            <div class="auth-right__tag">Bergabung dengan UrBeng</div>
            <h1 class="auth-right__title">Satu akun<br>untuk semua<br>akses darurat</h1>
            <p class="auth-right__desc">Daftarkan bengkel Anda ke dalam peta, atau simpan riwayat ulasan perbaikan kendaraan.</p>

            <div class="auth-steps">
                <div class="auth-step">
                    <div class="auth-step__num">1</div>
                    <span>Isi data dan buat akun baru</span>
                </div>
                <div class="auth-step">
                    <div class="auth-step__num">2</div>
                    <span>Login dan akses seluruh fitur UrBeng</span>
                </div>
                <div class="auth-step">
                    <div class="auth-step__num">3</div>
                    <span>Daftarkan bengkel atau cari rute terdekat</span>
                </div>
            </div>
        </div>

        <div class="auth-right__bottom">
            <p class="auth-right__note">Role akun baru secara default adalah `user`. Admin mengatur role langsung via database.</p>
        </div>
    </div>

</div>
<?= $this->endSection() ?>