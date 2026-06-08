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

    /* ── RESET BODY FOR FULL-PAGE AUTH ── */
    body { background: #f5f4f2 !important; }

    .auth-page {
        min-height: 100vh;
        display: grid;
        grid-template-columns: 1fr 1fr;
        overflow: hidden;
    }

    /* ── LEFT PANEL ── */
    .auth-left {
        position: relative;
        background: var(--ink);
        display: flex;
        flex-direction: column;
        justify-content: space-between;
        padding: 48px 56px;
        overflow: hidden;
    }

    /* Grid texture */
    .auth-left::before {
        content: '';
        position: absolute;
        inset: 0;
        background-image:
            linear-gradient(rgba(255,255,255,0.03) 1px, transparent 1px),
            linear-gradient(90deg, rgba(255,255,255,0.03) 1px, transparent 1px);
        background-size: 40px 40px;
        pointer-events: none;
    }

    /* Red glow blob */
    .auth-left__glow {
        position: absolute;
        bottom: -80px;
        right: -80px;
        width: 360px;
        height: 360px;
        background: var(--crimson-red);
        border-radius: 50%;
        opacity: 0.14;
        filter: blur(72px);
        pointer-events: none;
    }

    .auth-left__top {
        position: relative;
        z-index: 2;
    }

    .auth-brand {
        display: inline-flex;
        align-items: center;
        gap: 10px;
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
        color: #ffffff;
        letter-spacing: -0.02em;
    }

    .auth-left__mid {
        position: relative;
        z-index: 2;
        flex: 1;
        display: flex;
        flex-direction: column;
        justify-content: center;
        padding: 48px 0;
    }

    .auth-left__tag {
        display: inline-flex;
        align-items: center;
        gap: 8px;
        font-size: 11px;
        font-weight: 700;
        letter-spacing: 0.14em;
        text-transform: uppercase;
        color: var(--crimson-red);
        margin-bottom: 20px;
    }

    .auth-left__tag::before {
        content: '';
        width: 20px;
        height: 2px;
        background: var(--crimson-red);
        border-radius: 2px;
        display: block;
    }

    .auth-left__title {
        font-size: clamp(28px, 3vw, 42px);
        font-weight: 800;
        color: #fff;
        letter-spacing: -0.025em;
        line-height: 1.15;
        margin: 0 0 16px;
    }

    .auth-left__title span { color: var(--crimson-red); }

    .auth-left__desc {
        font-size: 15px;
        font-weight: 300;
        color: rgba(255,255,255,0.45);
        line-height: 1.7;
        max-width: 340px;
        margin: 0 0 32px;
    }

    /* Feature pills */
    .auth-feat-list {
        display: flex;
        flex-direction: column;
        gap: 10px;
    }

    .auth-feat {
        display: flex;
        align-items: center;
        gap: 12px;
        font-size: 13px;
        color: rgba(255,255,255,0.55);
    }

    .auth-feat__icon {
        width: 32px;
        height: 32px;
        border-radius: 8px;
        background: rgba(255,255,255,0.07);
        border: 1px solid rgba(255,255,255,0.08);
        display: flex;
        align-items: center;
        justify-content: center;
        font-size: 14px;
        flex-shrink: 0;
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

    .auth-left__bottom {
        position: relative;
        z-index: 2;
        padding-top: 24px;
        border-top: 1px solid rgba(255,255,255,0.07);
    }

    .auth-left__note {
        font-size: 12px;
        color: rgba(255,255,255,0.25);
        line-height: 1.6;
        margin: 0;
    }

    /* ── RIGHT PANEL ── */
    .auth-right {
        display: flex;
        align-items: center;
        justify-content: center;
        padding: 48px 56px;
        background: #ffffff;
    }

    .auth-form-wrap {
        width: 100%;
        max-width: 380px;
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
        margin: 0 0 32px;
    }

    /* Flash alerts */
    .auth-alert {
        border-radius: 10px;
        padding: 12px 14px;
        font-size: 13px;
        margin-bottom: 20px;
        border: none;
    }

    .auth-alert-danger { background: var(--crimson-light); color: var(--crimson-red); border-left: 3px solid var(--crimson-red); }
    .auth-alert-success { background: #f0fdf4; color: #166534; border-left: 3px solid #16a34a; }
    .auth-alert ul { margin: 0; padding-left: 16px; }

    /* Field */
    .auth-field { margin-bottom: 18px; }

    .auth-label {
        display: block;
        font-size: 12px;
        font-weight: 700;
        letter-spacing: 0.06em;
        text-transform: uppercase;
        color: var(--muted);
        margin-bottom: 7px;
    }

    .auth-input {
        width: 100%;
        height: 48px;
        border-radius: 10px;
        border: 1px solid var(--border);
        background: #fafafa;
        padding: 0 14px;
        font-size: 15px;
        color: var(--ink);
        outline: none;
        transition: border-color 0.2s, box-shadow 0.2s, background 0.2s;
        display: block;
    }

    .auth-input:focus {
        border-color: var(--crimson-red);
        background: #fff;
        box-shadow: 0 0 0 3px rgba(185,28,28,0.10);
    }

    /* Submit */
    .auth-submit {
        width: 100%;
        height: 50px;
        border-radius: 10px;
        border: none;
        background: var(--crimson-red);
        color: #fff;
        font-size: 15px;
        font-weight: 700;
        cursor: pointer;
        margin-top: 8px;
        transition: background 0.2s, transform 0.15s;
        display: flex;
        align-items: center;
        justify-content: center;
        gap: 8px;
        letter-spacing: 0.01em;
    }

    .auth-submit:hover { background: #991b1b; transform: translateY(-1px); }
    .auth-submit:active { transform: translateY(0); }

    .auth-footer-text {
        text-align: center;
        margin-top: 24px;
        font-size: 13px;
        color: var(--muted);
    }

    .auth-footer-text a {
        color: var(--crimson-red) !important;
        font-weight: 700;
        text-decoration: none;
    }

    .auth-footer-text a:hover { text-decoration: underline; }

    /* Divider */
    .auth-divider {
        display: flex;
        align-items: center;
        gap: 12px;
        margin: 24px 0;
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

    /* ── RESPONSIVE ── */
    @media (max-width: 767px) {
        .auth-page { grid-template-columns: 1fr; min-height: 100vh; }
        .auth-left { padding: 32px 28px; min-height: auto; }
        .auth-left__mid { padding: 32px 0; }
        .auth-left__title { font-size: 26px; }
        .auth-right { padding: 36px 28px; align-items: flex-start; }
    }
</style>
<?= $this->endSection() ?>

<?= $this->section('content') ?>
<div class="auth-page">

    <!-- ── LEFT: BRANDING ── -->
    <div class="auth-left">
        <div class="auth-left__glow"></div>

        <div class="auth-left__top">
            <a href="/" class="auth-brand">
                <img src="<?= base_url('images/urbeng_logo.png') ?>" alt="UrBeng" style="height:36px; width:auto; filter:brightness(0) invert(1);">
            </a>
        </div>

        <div class="auth-left__mid">
            <div class="auth-left__tag">Akses Aman</div>
            <h1 class="auth-left__title">Selamat datang<br>kembali di<br><span>URBENG</span></h1>
            <p class="auth-left__desc">Masuk untuk mencari rute darurat, memberikan ulasan bengkel, atau memantau status pengajuan bengkel Anda.</p>

            <div class="auth-feat-list">
                <div class="auth-feat">
                    <div class="auth-step__num">1</div>
                    <span>Cari rute ke bengkel terdekat secara realtime</span>
                </div>
                <div class="auth-feat">
                    <div class="auth-step__num">2</div>
                    <span>Berikan ulasan dan rating bengkel</span>
                </div>
                <div class="auth-feat">
                    <div class="auth-step__num">3</div>
                    <span>Pantau status pengajuan bengkel Anda</span>
                </div>
            </div>
        </div>

        <div class="auth-left__bottom">
            <p class="auth-left__note">Admin otomatis diarahkan ke Dashboard Verifikasi setelah proses login berhasil.</p>
        </div>
    </div>

    <!-- ── RIGHT: FORM ── -->
    <div class="auth-right">
        <div class="auth-form-wrap">
            <h2 class="auth-form-title">Masuk ke akun</h2>
            <p class="auth-form-sub">Gunakan email dan password yang terdaftar.</p>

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

            <?php if (session()->getFlashdata('success')) : ?>
                <div class="auth-alert auth-alert-success">
                    <?= session()->getFlashdata('success') ?>
                </div>
            <?php endif; ?>

            <form action="/login" method="post">
                <?= csrf_field() ?>

                <div class="auth-field">
                    <label class="auth-label" for="login-email">Alamat Email</label>
                    <input
                        id="login-email"
                        type="email"
                        name="email"
                        class="auth-input"
                        value="<?= esc(old('email')) ?>"
                        placeholder="nama@email.com"
                        required
                    >
                </div>

                <div class="auth-field">
                    <label class="auth-label" for="login-password">Password</label>
                    <input
                        id="login-password"
                        type="password"
                        name="password"
                        class="auth-input"
                        placeholder="Masukkan password"
                        required
                    >
                </div>

                <button type="submit" class="auth-submit">
                    <i class="bi bi-box-arrow-in-right"></i>
                    Login Sekarang
                </button>
            </form>

            <div class="auth-divider">atau</div>

            <div class="auth-footer-text">
                Belum punya akun? <a href="/register">Daftar di sini</a>
            </div>
        </div>
    </div>

</div>
<?= $this->endSection() ?>