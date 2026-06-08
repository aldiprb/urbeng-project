<?= $this->extend('layout/template') ?>

<?= $this->section('head') ?>
<style>
    :root { --crimson-red: #B91C1C; }

    .dash-header {
        display: flex;
        justify-content: space-between;
        align-items: flex-start;
        flex-wrap: wrap;
        gap: 1rem;
        margin-bottom: 1.75rem;
    }

    .dash-eyebrow {
        font-size: 11px;
        font-weight: 700;
        letter-spacing: .08em;
        color: var(--crimson-red);
        text-transform: uppercase;
        margin-bottom: 4px;
    }

    .dash-header h1 {
        font-size: 1.5rem;
        font-weight: 700;
        color: #111827;
        margin-bottom: 4px;
    }

    .dash-header p {
        color: #6B7280;
        font-size: 0.9rem;
        margin: 0;
    }

    /* ── STAT CARDS ── */
    .stats-grid {
        display: grid;
        grid-template-columns: repeat(auto-fit, minmax(150px, 1fr));
        gap: 12px;
        margin-bottom: 1.75rem;
    }

    .stat-card {
        background: white;
        border-radius: 12px;
        border: 1px solid #E5E7EB;
        padding: 1.1rem 1.25rem;
        position: relative;
        overflow: hidden;
    }

    .stat-card::before {
        content: '';
        position: absolute;
        top: 0; left: 0;
        width: 3px; height: 100%;
    }

    .stat-card.red::before   { background: var(--crimson-red); }
    .stat-card.green::before { background: #3B6D11; }
    .stat-card.amber::before { background: #854F0B; }
    .stat-card.purple::before{ background: #534AB7; }

    .stat-label {
        font-size: 11px;
        font-weight: 700;
        text-transform: uppercase;
        letter-spacing: .06em;
        color: #6B7280;
        margin-bottom: 8px;
    }

    .stat-value {
        font-size: 2rem;
        font-weight: 700;
        line-height: 1;
        color: #111827;
    }

    .stat-value.green  { color: #27500A; }
    .stat-value.amber  { color: #633806; }

    .stat-sub {
        margin-top: 8px;
        font-size: 11px;
    }

    .pill-green  { background: #EAF3DE; color: #27500A; padding: 2px 8px; border-radius: 20px; font-weight: 600; display: inline-block; }
    .pill-amber  { background: #FAEEDA; color: #633806; padding: 2px 8px; border-radius: 20px; font-weight: 600; display: inline-block; }

    .progress-track { background: #F3F4F6; border-radius: 4px; height: 4px; margin-top: 8px; overflow: hidden; }
    .progress-fill  { height: 100%; border-radius: 4px; }

    /* ── PANELS ── */
    .main-grid {
        display: grid;
        grid-template-columns: 1.5fr 1fr;
        gap: 16px;
    }

    .panel {
        background: white;
        border-radius: 12px;
        border: 1px solid #E5E7EB;
        padding: 1.25rem;
    }

    .panel-head {
        display: flex;
        justify-content: space-between;
        align-items: center;
        margin-bottom: 1rem;
    }

    .panel-head h2 {
        font-size: 1rem;
        font-weight: 700;
        color: #111827;
        margin: 0;
        display: flex;
        align-items: center;
        gap: 8px;
    }

    .badge-pending  { background: #FAEEDA; color: #633806; font-size: 11px; padding: 2px 8px; border-radius: 20px; font-weight: 600; }
    .badge-verified { background: #EAF3DE; color: #27500A; font-size: 11px; padding: 2px 8px; border-radius: 20px; font-weight: 600; }

    .btn-sm-outline {
        font-size: 12px;
        color: var(--crimson-red);
        border: 1px solid var(--crimson-red);
        background: transparent;
        padding: 5px 12px;
        border-radius: 6px;
        text-decoration: none;
        font-weight: 600;
        transition: background .15s;
    }
    .btn-sm-outline:hover { background: #FEF2F2; color: var(--crimson-red); }

    /* ── QUEUE TABLE ── */
    .q-table { width: 100%; border-collapse: collapse; font-size: 13px; table-layout: fixed; }
    .q-table th {
        color: #6B7280; font-weight: 700; font-size: 11px;
        text-transform: uppercase; letter-spacing: .05em;
        padding: 0 8px 8px 0; border-bottom: 1px solid #E5E7EB;
        text-align: left;
    }
    .q-table td { padding: 10px 8px 10px 0; border-bottom: 1px solid #F3F4F6; vertical-align: middle; }
    .q-table tr:last-child td { border-bottom: none; }
    .q-table .cell-name  { font-weight: 600; font-size: 13px; color: #111827; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
    .q-table .cell-sub   { font-size: 11px; color: #9CA3AF; margin-top: 2px; }

    /* ── TOP RATED ── */
    .star-row {
        display: flex; justify-content: space-between; align-items: flex-start;
        padding: 10px 0; border-bottom: 1px solid #F3F4F6;
    }
    .star-row:last-child { border-bottom: none; }
    .star-row .sname { font-size: 13px; font-weight: 700; color: #111827; }
    .star-row .sloc  { font-size: 11px; color: #9CA3AF; margin-top: 2px; }
    .star-row .ssvc  { font-size: 11px; color: #9CA3AF; margin-top: 4px; }
    .rating-badge    {
        background: #FEF2F2; color: #791F1F;
        font-size: 13px; font-weight: 700;
        padding: 4px 10px; border-radius: 20px;
        border: 1px solid #F09595; white-space: nowrap; flex-shrink: 0;
    }

    /* ── ACTIVITY FEED ── */
    .activity-item   { display: flex; align-items: flex-start; gap: 10px; padding: 8px 0; border-bottom: 1px solid #F3F4F6; }
    .activity-item:last-child { border-bottom: none; }
    .activity-dot    { width: 8px; height: 8px; border-radius: 50%; flex-shrink: 0; margin-top: 4px; }
    .activity-text   { font-size: 12px; color: #6B7280; line-height: 1.5; }
    .activity-text strong { color: #111827; font-weight: 600; }
    .activity-time   { font-size: 11px; color: #9CA3AF; margin-top: 1px; }

    .empty-state { text-align: center; padding: 2rem; color: #6B7280; font-size: 13px; }

    @media (max-width: 768px) {
        .main-grid { grid-template-columns: 1fr; }
        .stats-grid { grid-template-columns: repeat(2, 1fr); }
    }
</style>
<?= $this->endSection() ?>

<?= $this->section('content') ?>
<section class="page-band bg-light">
    <div class="container py-4 py-lg-5">

        <!-- Header -->
        <div class="dash-header">
            <div>
                <div class="dash-eyebrow">Admin Panel</div>
                <h1>Dashboard Verifikasi Bengkel</h1>
                <p>Pantau pertumbuhan ekosistem mitra UrBeng secara realtime.</p>
            </div>
            <a href="/admin/bengkel?status=pending" class="btn btn-danger px-4 fw-bold rounded-pill">
                <i class="bi bi-list-check me-1"></i> Kelola Antrian
            </a>
        </div>

        <!-- Stat Cards -->
        <div class="stats-grid mb-4">
            <div class="stat-card red">
                <div class="stat-label">Total Bengkel</div>
                <div class="stat-value"><?= esc((string) $stats['total_bengkel']) ?></div>
                <div class="stat-sub"><span class="pill-green">+3 bulan ini</span></div>
            </div>
            <div class="stat-card green">
                <div class="stat-label">Terverifikasi</div>
                <div class="stat-value green"><?= esc((string) $stats['verified_bengkel']) ?></div>
                <div class="stat-sub">
                    <?php
                        $pct = $stats['total_bengkel'] > 0
                            ? round($stats['verified_bengkel'] / $stats['total_bengkel'] * 100)
                            : 0;
                    ?>
                    <div class="progress-track">
                        <div class="progress-fill" style="width:<?= $pct ?>%;background:#3B6D11"></div>
                    </div>
                </div>
            </div>
            <div class="stat-card amber">
                <div class="stat-label">Pending</div>
                <div class="stat-value amber"><?= esc((string) $stats['pending_bengkel']) ?></div>
                <div class="stat-sub"><span class="pill-amber">Perlu review</span></div>
            </div>
            <div class="stat-card red">
                <div class="stat-label">Rata-rata Rating</div>
                <div class="stat-value">⭐ <?= number_format((float) $stats['rata_rating'], 1) ?></div>
                <div class="stat-sub" style="color:#9CA3AF">dari 5.0</div>
            </div>
            <div class="stat-card purple">
                <div class="stat-label">Total User</div>
                <div class="stat-value"><?= esc((string) $stats['user_count']) ?></div>
                <div class="stat-sub"><span class="pill-green">+12 minggu ini</span></div>
            </div>
        </div>

        <!-- Main Grid -->
        <div class="main-grid">

            <!-- Antrean Verifikasi -->
            <div class="panel">
                <div class="panel-head">
                    <h2>
                        Antrean Verifikasi
                        <span class="badge-pending"><?= esc((string) $stats['pending_bengkel']) ?> pending</span>
                    </h2>
                    <a href="/admin/bengkel?status=pending" class="btn-sm-outline">Kelola semua →</a>
                </div>

                <?php if ($pendingBengkel === []): ?>
                    <div class="empty-state">
                        <div style="font-size:2rem;margin-bottom:.5rem">✅</div>
                        <div style="font-weight:700;color:#111827;margin-bottom:4px">Tidak ada antrean saat ini</div>
                        <div>Semua pengajuan bengkel sudah selesai ditinjau.</div>
                    </div>
                <?php else: ?>
                    <div class="table-responsive">
                        <table class="q-table">
                            <thead>
                                <tr>
                                    <th style="width:35%">Bengkel</th>
                                    <th style="width:25%">Pemilik</th>
                                    <th style="width:20%">Lokasi</th>
                                    <th style="width:20%;text-align:right">Aksi</th>
                                </tr>
                            </thead>
                            <tbody>
                                <?php foreach ($pendingBengkel as $b): ?>
                                    <tr>
                                        <td>
                                            <div class="cell-name"><?= esc($b['nama_bengkel']) ?></div>
                                            <div class="cell-sub"><i class="bi bi-tools"></i> <?= esc($b['jenis_layanan']) ?></div>
                                        </td>
                                        <td>
                                            <div class="cell-name"><?= esc($b['pemilik']) ?></div>
                                            <div class="cell-sub"><i class="bi bi-whatsapp"></i> <?= esc($b['no_whatsapp']) ?></div>
                                        </td>
                                        <td class="cell-sub"><i class="bi bi-geo-alt"></i> <?= esc($b['kecamatan']) ?></td>
                                        <td style="text-align:right">
                                            <a href="/admin/bengkel/<?= esc((string) $b['id']) ?>/edit" class="btn btn-danger btn-sm px-3 fw-bold">
                                                Review
                                            </a>
                                        </td>
                                    </tr>
                                <?php endforeach; ?>
                            </tbody>
                        </table>
                    </div>
                <?php endif; ?>
            </div>

            <!-- Kolom Kanan -->
            <div class="d-flex flex-column gap-3">

                <!-- Mitra Unggulan -->
                <div class="panel">
                    <div class="panel-head">
                        <h2>Mitra Unggulan</h2>
                        <a href="/admin/bengkel?status=verified" class="btn-sm-outline">Lihat semua →</a>
                    </div>

                    <?php if ($topRatedBengkel === []): ?>
                        <div class="empty-state">Belum ada bengkel unggulan.</div>
                    <?php else: ?>
                        <?php foreach ($topRatedBengkel as $b): ?>
                            <div class="star-row">
                                <div>
                                    <div class="sname"><?= esc($b['nama_bengkel']) ?></div>
                                    <div class="sloc text-truncate" style="max-width:180px">
                                        <i class="bi bi-geo-alt"></i> <?= esc($b['alamat']) ?>
                                    </div>
                                    <div class="ssvc"><?= esc($b['jenis_layanan']) ?> · <?= esc($b['jam_operasional']) ?></div>
                                </div>
                                <div class="rating-badge">★ <?= number_format((float) $b['rating'], 1) ?></div>
                            </div>
                        <?php endforeach; ?>
                    <?php endif; ?>
                </div>

                <!-- Aktivitas Terbaru -->
                <div class="panel">
                    <div class="panel-head">
                        <h2>Aktivitas Terbaru</h2>
                    </div>
                    <div>
                        <?php if (!empty($recentActivities)): ?>
                            <?php foreach ($recentActivities as $act): ?>
                                <div class="activity-item">
                                    <div class="activity-dot" style="background:<?= $act['color'] ?? '#B91C1C' ?>"></div>
                                    <div>
                                        <div class="activity-text"><?= esc($act['text']) ?></div>
                                        <div class="activity-time"><?= esc($act['time']) ?></div>
                                    </div>
                                </div>
                            <?php endforeach; ?>
                        <?php else: ?>
                            <div class="activity-item">
                                <div class="activity-dot" style="background:#3B6D11"></div>
                                <div>
                                    <div class="activity-text">Dashboard aktif dan berjalan normal.</div>
                                    <div class="activity-time">Baru saja</div>
                                </div>
                            </div>
                        <?php endif; ?>
                    </div>
                </div>

            </div>
        </div>

    </div>
</section>
<?= $this->endSection() ?>