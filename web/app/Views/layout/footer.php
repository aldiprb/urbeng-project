<style>
    /* Styling Footer Minimalist */
    .app-footer { background-color: #F9FAFB; }
    .footer-brand { font-size: 1.25rem; letter-spacing: -0.5px; color: #1F2937; }
    .footer-brand span { color: #B91C1C; }
</style>

<footer class="app-footer border-top mt-auto">
    <div class="container py-4">
        <div class="row align-items-center">
            <div class="col-lg-6 text-center text-lg-start mb-3 mb-lg-0">
                <p class="mb-1 fw-bold footer-brand">UR<span>BENG</span></p>
                <small class="text-muted">Peta interaktif, rute realtime, rekomendasi, dan verifikasi bengkel dalam satu ekosistem.</small>
            </div>
            
            <div class="col-lg-6 text-center text-lg-end">
                <small class="text-muted d-block fw-medium">&copy; <?= date('Y') ?> UrBeng. Hak Cipta Dilindungi.</small>
                <small class="text-secondary" style="font-size: 0.75rem;">Dibangun dengan CodeIgniter 4 & PostgreSQL Supabase</small>
            </div>
        </div>
    </div>
</footer>