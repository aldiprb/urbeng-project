<div class="container mt-0 position-relative" style="z-index: 1050;">
    
    <?php if (! empty($setupWarning)): ?>
        <div class="alert alert-warning alert-dismissible fade show shadow-sm border-0 d-flex align-items-center rounded-3" role="alert">
            <i class="bi bi-exclamation-triangle-fill fs-5 text-warning me-3"></i>
            <div><?= esc($setupWarning) ?></div>
            <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
        </div>
    <?php endif; ?>

    <?php if (session()->getFlashdata('success')): ?>
        <div class="alert alert-success alert-dismissible fade show shadow-sm border-0 d-flex align-items-center rounded-3" role="alert" style="background-color: #ECFCCB; color: #3F6212;">
            <i class="bi bi-check-circle-fill fs-5 me-3"></i>
            <div><?= esc(session()->getFlashdata('success')) ?></div>
            <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
        </div>
    <?php endif; ?>

    <?php if (session()->getFlashdata('error')): ?>
        <div class="alert alert-danger alert-dismissible fade show shadow-sm border-0 d-flex align-items-center rounded-3" role="alert" style="background-color: #FEF2F2; color: #B91C1C;">
            <i class="bi bi-x-circle-fill fs-5 me-3"></i>
            <div><?= esc(session()->getFlashdata('error')) ?></div>
            <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
        </div>
    <?php endif; ?>

    <?php $errors = session('errors'); ?>
    <?php if (is_array($errors) && $errors !== []): ?>
        <div class="alert alert-danger alert-dismissible fade show shadow-sm border-0 rounded-3" role="alert" style="background-color: #FEF2F2; color: #B91C1C;">
            <div class="d-flex align-items-center mb-2">
                <i class="bi bi-x-circle-fill fs-5 me-2"></i>
                <strong class="fw-semibold">Terdapat beberapa kesalahan:</strong>
            </div>
            <ul class="mb-0 ps-4 small">
                <?php foreach ($errors as $error): ?>
                    <li><?= esc($error) ?></li>
                <?php endforeach; ?>
            </ul>
            <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close" style="top: 8px; right: 8px;"></button>
        </div>
    <?php endif; ?>
    
</div>