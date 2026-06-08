<?php
$uri        = service('uri');
$path       = trim($uri->getPath(), '/');
$isLoggedIn = (bool) session('isLoggedIn');
$role       = (string) session('role');

$isActive = static function (array $paths, array $prefixes = []) use ($path): string {
    if (in_array($path, $paths, true)) {
        return 'active';
    }
    foreach ($prefixes as $prefix) {
        if (str_starts_with($path, $prefix)) {
            return 'active';
        }
    }
    return '';
};
?>

<link rel="preconnect" href="https://fonts.googleapis.com">
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
<link href="https://fonts.googleapis.com/css2?family=Montserrat:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">

<style>
    :root {
        --crimson-red: #B91C1C;
    }

    body, .app-navbar * {
        font-family: 'Montserrat', sans-serif;
    }

    .navbar-wrapper {
        position: sticky;
        top: 0;
        z-index: 1020;
        filter: drop-shadow(0 4px 6px rgba(0,0,0,0.08));
        background-color: var(--crimson-red);
    }

    .app-navbar {
        background-color: white;
        clip-path: polygon(0 0, 100% 0, calc(100% - 80px) 100%, 0 100%);
        padding-right: 80px !important;
        padding-top: 1.4rem !important;
        padding-bottom: 1.4rem !important;
    }

    .nav-container {
        max-width: 1380px;
        width: 100%;
        margin: 0 auto;
        padding-left: 2.5rem;
        padding-right: 2.5rem;
    }

    .navbar-brand {
        display: flex;
        align-items: center;
        text-decoration: none;
        padding: 0;
        flex-shrink: 0;
    }

    .brand-logo {
        height: 46px;
        width: auto;
        object-fit: contain;
    }

    /* Gap antar menu lebih kecil supaya muat */
    .navbar-nav {
        gap: 1.8rem;
        flex-wrap: nowrap;
    }

    /* ── BASE NAV LINK ── */
    .nav-link {
        font-weight: 500;
        color: var(--crimson-red) !important;
        padding: 0.4rem 0 !important;
        font-size: 0.95rem;        /* sedikit lebih kecil supaya muat */
        letter-spacing: 0.01em;
        white-space: nowrap;       /* cegah wrap ke baris baru */
        position: relative;
        text-decoration: none !important;
        transition: color 0.2s ease-in-out, transform 0.15s ease-in-out;
    }

    /* Garis bawah — tersembunyi secara default */
    .nav-link::after {
        content: '';
        position: absolute;
        bottom: 0;
        left: 0;
        width: 0;
        height: 2px;
        background-color: var(--crimson-red);
        border-radius: 2px;
        transition: width 0.25s cubic-bezier(0.4, 0, 0.2, 1);
    }

    /* Hover: garis muncul penuh (hanya jika BUKAN aktif) */
    .nav-link:hover:not(.active)::after {
        width: 100%;
    }

    .nav-link:hover {
        color: #7f1d1d !important;
    }

    /* Efek klik */
    .nav-link:active {
        transform: scale(0.95);
    }

    /* ── AKTIF: garis permanen + tebal ── */
    .nav-link.active {
        font-weight: 700;
    }

    .nav-link.active::after {
        width: 100%;
    }

    /* ── USER PILL ── */
    .user-pill {
        background: #F3F4F6;
        padding: 7px 14px;
        border-radius: 20px;
        font-weight: 600;
        font-size: 0.82rem;
        color: #374151;
        white-space: nowrap;
        max-width: 200px;
        overflow: hidden;
        text-overflow: ellipsis;
        text-decoration: none; /* Menghilangkan garis bawah link */
        transition: background-color 0.2s, transform 0.15s; /* Animasi hover */
    }

    .user-pill:hover {
        background: #E5E7EB; /* Warna sedikit lebih gelap saat dihover */
        color: var(--crimson-red);
    }

    .user-pill:active {
        transform: scale(0.96); /* Efek tertekan */
    }

    .user-pill .bi {
        font-size: 1rem !important;
        flex-shrink: 0;
        transition: color 0.2s;
    }
    
    .user-pill:hover .bi {
        color: var(--crimson-red) !important;
    }

    /* Badge admin lebih compact */
    .badge.admin-badge {
        font-size: 0.7rem;
        padding: 2px 7px;
    }

    .btn-danger {
        background-color: var(--crimson-red);
        border-color: var(--crimson-red);
        transition: background-color 0.2s, border-color 0.2s, transform 0.15s;
    }

    .btn-danger:hover {
        background-color: #991B1B;
        border-color: #991B1B;
    }

    .btn-danger:active {
        transform: scale(0.96);
    }

    .btn-outline-danger {
        color: var(--crimson-red);
        border-color: var(--crimson-red);
        transition: background-color 0.2s, color 0.2s, transform 0.15s;
    }

    .btn-outline-danger:hover {
        background-color: var(--crimson-red);
        color: white;
    }

    .btn-outline-danger:active {
        transform: scale(0.96);
    }

    /* Tombol auth lebih compact */
    .btn-auth {
        padding: 6px 16px !important;
        font-size: 0.85rem !important;
        white-space: nowrap;
    }

    .nav-auth-group {
        gap: 8px;
        flex-shrink: 0;
    }

    /* ── RESPONSIVE MOBILE ── */
    @media (max-width: 992px) {
        .app-navbar {
            clip-path: none;
            padding-right: 0 !important;
            padding-top: 1rem !important;
            padding-bottom: 1rem !important;
        }

        .brand-logo {
            height: 38px;
        }

        .nav-container {
            padding-left: 1.25rem;
            padding-right: 1.25rem;
        }

        .navbar-nav {
            gap: 0;
        }

        .nav-link {
            padding: 0.55rem 1rem !important;
            font-size: 1rem;
            white-space: normal;
        }

        /* Di mobile garis bawah diganti garis kiri */
        .nav-link::after {
            top: 0;
            left: 0;
            width: 3px;
            height: 0;
            border-radius: 0 2px 2px 0;
            transition: height 0.25s cubic-bezier(0.4, 0, 0.2, 1);
        }

        .nav-link:hover:not(.active)::after {
            width: 3px;
            height: 100%;
        }

        .nav-link.active::after {
            width: 3px;
            height: 100%;
        }

        .user-pill {
            max-width: 100%;
        }
    }
</style>

<div class="navbar-wrapper">
    <nav class="navbar navbar-expand-lg app-navbar">
        <div class="container-fluid nav-container">
            <a class="navbar-brand" href="/">
                <img src="<?= base_url('images/urbeng_logo.png') ?>" alt="UrBeng Medan Logo" class="brand-logo">
            </a>

            <button class="navbar-toggler border-0 shadow-none" type="button" data-bs-toggle="collapse" data-bs-target="#navbarMain" aria-controls="navbarMain" aria-expanded="false" aria-label="Toggle navigation">
                <span class="navbar-toggler-icon"></span>
            </button>

            <div class="collapse navbar-collapse" id="navbarMain">
                <ul class="navbar-nav mx-auto mb-2 mb-lg-0">
                    <li class="nav-item">
                        <a class="nav-link <?= $isActive(['about']) ?>" href="/about">About</a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link <?= $isActive(['find-workshop']) ?>" href="/find-workshop">Find Workshop</a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link <?= $isActive(['recommendation']) ?>" href="/recommendation">Recommendation</a>
                    </li>

                    <?php if ($isLoggedIn): ?>
                        <li class="nav-item">
                            <a class="nav-link <?= $isActive(['your-workshop']) ?>" href="/your-workshop">Your Workshop</a>
                        </li>
                    <?php endif; ?>

                    <?php if ($role === 'admin'): ?>
                        <li class="nav-item">
                            <a class="nav-link <?= $isActive(['admin', 'admin/bengkel', 'admin/workshops'], ['admin/bengkel/', 'admin/workshops/']) ?>" href="/admin">
                                Panel Admin
                            </a>
                        </li>
                    <?php endif; ?>
                </ul>

                <div class="d-flex align-items-center mt-3 mt-lg-0 nav-auth-group">
                    <?php if ($isLoggedIn): ?>
                        <!-- Mengubah span menjadi tag <a> yang mengarah ke /profile -->
                        <a href="/profile" class="user-pill d-flex align-items-center gap-2 me-2">
                            <i class="bi bi-person-circle text-secondary"></i>
                            <span class="text-truncate"><?= esc((string) session('name')) ?></span>
                            <?php if ($role === 'admin'): ?>
                                <span class="badge bg-danger-subtle text-danger border border-danger-subtle admin-badge">Admin</span>
                            <?php endif; ?>
                        </a>
                        <a class="btn btn-outline-danger fw-bold rounded-pill btn-auth" href="/logout">Logout</a>
                    <?php else: ?>
                        <a class="btn btn-outline-secondary fw-bold rounded-pill btn-auth me-2" href="/login">Login</a>
                        <a class="btn btn-danger fw-bold rounded-pill btn-auth" href="/register">Register</a>
                    <?php endif; ?>
                </div>
            </div>
        </div>
    </nav>
</div>