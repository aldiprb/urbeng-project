<?= $this->extend('layout/template') ?>

<?= $this->section('head') ?>
<style>
    :root { --crimson-red: #B91C1C; }

    .btn-danger  { background-color: var(--crimson-red); border-color: var(--crimson-red); }
    .btn-danger:hover { background-color: #991B1B; border-color: #991B1B; }
    .text-danger { color: var(--crimson-red) !important; }
    .bg-light    { background-color: #F3F4F6 !important; }

    /* ── FILTER CHIPS ── */
    .filter-chips { display: flex; gap: 8px; flex-wrap: wrap; margin-bottom: 1.25rem; }

    .filter-chip {
        padding: 6px 16px;
        border-radius: 20px;
        font-size: 12px;
        font-weight: 600;
        border: 1px solid;
        cursor: pointer;
        text-decoration: none;
        transition: all .15s;
        display: inline-flex;
        align-items: center;
        gap: 6px;
    }

    .chip-all      { background: #F3F4F6; color: #374151; border-color: #D1D5DB; }
    .chip-all:hover, .chip-all.active { background: #111827; color: white; border-color: #111827; }

    .chip-pending  { background: #FAEEDA; color: #633806; border-color: #F59E0B; }
    .chip-pending.active { background: #F59E0B; color: #1C0A00; border-color: #B45309; }

    .chip-verified { background: #EAF3DE; color: #27500A; border-color: #84CC16; }
    .chip-verified.active { background: #4ADE80; color: #052E16; border-color: #16A34A; }

    .chip-rejected { background: #FCEBEB; color: #791F1F; border-color: #FCA5A5; }
    .chip-rejected.active { background: #EF4444; color: white; border-color: #B91C1C; }

    /* ── SEARCH BAR ── */
    .search-group {
        display: flex;
        gap: 8px;
        margin-bottom: 1.25rem;
    }

    .search-wrap {
        position: relative;
        flex: 1;
    }

    .search-wrap .bi-search {
        position: absolute;
        left: 12px;
        top: 50%;
        transform: translateY(-50%);
        color: #9CA3AF;
        font-size: 14px;
    }

    .search-wrap input {
        padding-left: 36px;
    }

    .form-control:focus, .form-select:focus {
        border-color: var(--crimson-red);
        box-shadow: 0 0 0 3px rgba(185,28,28,.12);
    }

    /* ── PANEL ── */
    .surface-panel {
        background: white;
        border-radius: 12px;
        border: 1px solid #E5E7EB;
        overflow: hidden;
    }

    .panel-toolbar {
        display: flex;
        justify-content: space-between;
        align-items: center;
        padding: 12px 16px;
        border-bottom: 1px solid #F3F4F6;
        font-size: 13px;
        color: #6B7280;
    }

    .panel-toolbar strong { color: #111827; }

    /* ── TABLE ── */
    .admin-table { margin: 0; }

    .admin-table th {
        background-color: #F9FAFB;
        color: #6B7280;
        font-weight: 700;
        font-size: 11px;
        text-transform: uppercase;
        letter-spacing: .05em;
        border-bottom: 1px solid #E5E7EB;
        padding: 10px 12px;
        white-space: nowrap;
    }

    .admin-table td {
        padding: 13px 12px;
        vertical-align: middle;
        border-bottom: 1px solid #F9FAFB;
    }

    .admin-table tr:last-child td { border-bottom: none; }
    .admin-table tr:hover td { background: #FAFAFA; }

    .cell-name { font-weight: 600; color: #111827; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; max-width: 200px; }
    .cell-sub  { font-size: 12px; color: #9CA3AF; margin-top: 2px; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; max-width: 200px; }

    .kec-chip {
        display: inline-block;
        background: #F3F4F6;
        border: 1px solid #E5E7EB;
        padding: 1px 8px;
        border-radius: 4px;
        font-size: 11px;
        color: #6B7280;
        margin-top: 4px;
    }

    /* ── STATUS BADGE ── */
    .status-badge {
        display: inline-flex;
        align-items: center;
        gap: 4px;
        padding: 3px 10px;
        border-radius: 20px;
        font-size: 11px;
        font-weight: 600;
        border: 1px solid;
        white-space: nowrap;
    }

    .status-badge.verified { background: #EAF3DE; color: #27500A; border-color: #84CC16; }
    .status-badge.pending  { background: #FAEEDA; color: #633806; border-color: #F59E0B; }
    .status-badge.rejected { background: #FCEBEB; color: #791F1F; border-color: #FCA5A5; }

    /* ── RATING ── */
    .rating-pill {
        background: #FAEEDA;
        color: #633806;
        padding: 3px 10px;
        border-radius: 20px;
        font-size: 12px;
        font-weight: 600;
        white-space: nowrap;
    }

    /* ── ACTION GROUP ── */
    .action-group {
        display: flex;
        flex-direction: column;
        gap: 5px;
        align-items: flex-end;
    }

    .action-group .form-select {
        width: 130px;
        font-size: 12px;
        padding: 4px 8px;
    }

    .btn-save-status {
        width: 130px;
        font-size: 12px;
        padding: 5px 0;
        background: #111827;
        color: white;
        border: none;
        border-radius: 6px;
        font-weight: 600;
        cursor: pointer;
        transition: background .15s;
    }

    .btn-save-status:hover { background: #374151; }

    .btn-edit-detail {
        width: 130px;
        font-size: 12px;
        padding: 5px 0;
        color: var(--crimson-red);
        border: 1px solid var(--crimson-red);
        background: transparent;
        border-radius: 6px;
        font-weight: 600;
        text-align: center;
        text-decoration: none;
        display: inline-block;
        transition: all .15s;
    }

    .btn-edit-detail:hover { background: var(--crimson-red); color: white; }

    /* ── EMPTY ── */
    .empty-state { text-align: center; padding: 3rem; color: #6B7280; }
    .empty-state .icon { font-size: 2.5rem; margin-bottom: .75rem; }

    @media (max-width: 768px) {
        .filter-chips { gap: 6px; }
        .search-group { flex-direction: column; }
    }
</style>
<?= $this->endSection() ?>

<?= $this->section('content') ?>
<?php
$statusConfig = [
    'pending'  => ['label' => 'Pending',  'badge' => 'pending',  'icon' => '⏳'],
    'verified' => ['label' => 'Verified', 'badge' => 'verified', 'icon' => '✅'],
    'rejected' => ['label' => 'Rejected', 'badge' => 'rejected', 'icon' => '🚫'],
];

$counts = [
    'total'    => count($bengkel),
    'pending'  => count(array_filter($bengkel, fn($b) => $b['status_verifikasi'] === 'pending')),
    'verified' => count(array_filter($bengkel, fn($b) => $b['status_verifikasi'] === 'verified')),
    'rejected' => count(array_filter($bengkel, fn($b) => $b['status_verifikasi'] === 'rejected')),
];
?>
<section class="page-band bg-light">
    <div class="container py-4 py-lg-5">

        <!-- Header -->
        <div class="mb-4">
            <span class="d-block fw-bold text-uppercase mb-1" style="font-size:11px;letter-spacing:.08em;color:var(--crimson-red)">Admin Panel</span>
            <h1 class="h2 mb-1">Manajemen Data Bengkel</h1>
            <p class="text-muted mb-0">Kelola status verifikasi, ubah detail, dan filter data bengkel yang terdaftar di UrBeng.</p>
        </div>

        <!-- Filter Chips -->
        <div class="filter-chips">
            <a href="/admin/bengkel"
               class="filter-chip chip-all <?= $statusFilter === '' ? 'active' : '' ?>">
                Semua <strong><?= $counts['total'] ?></strong>
            </a>
            <a href="/admin/bengkel?status=pending&q=<?= esc($search) ?>"
               class="filter-chip chip-pending <?= $statusFilter === 'pending' ? 'active' : '' ?>">
                ⏳ Pending <strong><?= $counts['pending'] ?></strong>
            </a>
            <a href="/admin/bengkel?status=verified&q=<?= esc($search) ?>"
               class="filter-chip chip-verified <?= $statusFilter === 'verified' ? 'active' : '' ?>">
                ✅ Verified <strong><?= $counts['verified'] ?></strong>
            </a>
            <a href="/admin/bengkel?status=rejected&q=<?= esc($search) ?>"
               class="filter-chip chip-rejected <?= $statusFilter === 'rejected' ? 'active' : '' ?>">
                🚫 Rejected <strong><?= $counts['rejected'] ?></strong>
            </a>
        </div>

        <!-- Search -->
        <form method="get" class="search-group mb-4">
            <input type="hidden" name="status" value="<?= esc($statusFilter) ?>">
            <div class="search-wrap">
                <i class="bi bi-search"></i>
                <input type="text" name="q" class="form-control"
                       value="<?= esc($search) ?>"
                       placeholder="Cari nama bengkel, pemilik, kecamatan...">
            </div>
            <button type="submit" class="btn btn-danger px-3">
                <i class="bi bi-search"></i>
            </button>
            <a href="/admin/bengkel" class="btn btn-outline-secondary" title="Reset">
                <i class="bi bi-arrow-counterclockwise"></i>
            </a>
        </form>

        <!-- Table Panel -->
        <div class="surface-panel">
            <div class="panel-toolbar">
                <span>Menampilkan <strong><?= count($bengkel) ?></strong> bengkel
                    <?php if ($statusFilter): ?>
                        &mdash; filter: <strong><?= esc($statusFilter) ?></strong>
                    <?php endif; ?>
                    <?php if ($search): ?>
                        &mdash; kata kunci: <strong>"<?= esc($search) ?>"</strong>
                    <?php endif; ?>
                </span>
                <span style="font-size:12px;color:#9CA3AF"><?= date('d M Y, H:i') ?></span>
            </div>

            <?php if ($bengkel === []): ?>
                <div class="empty-state">
                    <div class="icon">🔍</div>
                    <div class="fw-bold text-dark mb-1">Tidak ada hasil</div>
                    <div class="small">Coba ubah kata kunci atau filter status.</div>
                </div>
            <?php else: ?>
                <div class="table-responsive">
                    <table class="table admin-table align-middle">
                        <thead>
                            <tr>
                                <th style="width:28%">Profil bengkel</th>
                                <th style="width:17%">Pemilik</th>
                                <th style="width:20%">Layanan & jam</th>
                                <th style="width:9%">Rating</th>
                                <th style="width:11%">Status</th>
                                <th style="width:15%;text-align:right">Aksi</th>
                            </tr>
                        </thead>
                        <tbody>
                            <?php foreach ($bengkel as $item): ?>
                                <?php
                                    $cfg    = $statusConfig[$item['status_verifikasi']] ?? ['label' => $item['status_verifikasi'], 'badge' => 'secondary', 'icon' => '–'];
                                    $rating = (float) $item['rating'];
                                    $stars  = str_repeat('★', (int) round($rating)) . str_repeat('☆', 5 - (int) round($rating));
                                ?>
                                <tr>
                                    <td>
                                        <div class="cell-name"><?= esc($item['nama_bengkel']) ?></div>
                                        <div class="cell-sub"><i class="bi bi-geo-alt"></i> <?= esc($item['alamat']) ?></div>
                                        <span class="kec-chip">Kec. <?= esc($item['kecamatan']) ?></span>
                                    </td>
                                    <td>
                                        <div class="fw-semibold" style="font-size:13px"><?= esc($item['pemilik']) ?></div>
                                        <div class="cell-sub"><i class="bi bi-whatsapp text-success"></i> <?= esc($item['no_whatsapp']) ?></div>
                                    </td>
                                    <td>
                                        <div style="font-size:12px;font-weight:600;color:#111827"><i class="bi bi-tools"></i> <?= esc($item['jenis_layanan']) ?></div>
                                        <div class="cell-sub"><i class="bi bi-clock"></i> <?= esc($item['jam_operasional']) ?></div>
                                    </td>
                                    <td>
                                        <div class="rating-pill"><?= $stars ?> <?= number_format($rating, 1) ?></div>
                                    </td>
                                    <td>
                                        <span class="status-badge <?= esc($cfg['badge']) ?>">
                                            <?= $cfg['icon'] ?> <?= esc($cfg['label']) ?>
                                        </span>
                                    </td>
                                    <td>
                                        <div class="action-group">
                                            <form action="/admin/bengkel/<?= esc((string) $item['id']) ?>/status" method="post" style="display:contents">
                                                <select name="status_verifikasi" class="form-select">
                                                    <option value="pending"  <?= $item['status_verifikasi'] === 'pending'  ? 'selected' : '' ?>>⏳ Pending</option>
                                                    <option value="verified" <?= $item['status_verifikasi'] === 'verified' ? 'selected' : '' ?>>✅ Verified</option>
                                                    <option value="rejected" <?= $item['status_verifikasi'] === 'rejected' ? 'selected' : '' ?>>🚫 Rejected</option>
                                                </select>
                                                <button type="submit" class="btn-save-status">Simpan status</button>
                                            </form>
                                            <a href="/admin/bengkel/<?= esc((string) $item['id']) ?>/edit" class="btn-edit-detail">
                                                Edit detail →
                                            </a>
                                        </div>
                                    </td>
                                </tr>
                            <?php endforeach; ?>
                        </tbody>
                    </table>
                </div>
            <?php endif; ?>
        </div>

    </div>
</section>
<?= $this->endSection() ?>