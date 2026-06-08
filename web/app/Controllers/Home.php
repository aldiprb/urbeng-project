<?php

namespace App\Controllers;

use App\Models\BengkelModel;
use Throwable;

class Home extends BaseController
{
    public function index(): string
    {
        $bengkelModel = new BengkelModel();

        $data = [
            'title'        => 'BengkelUrgent',
            'stats'        => [
                'total_bengkel'    => 0,
                'verified_bengkel' => 0,
                'pending_bengkel'  => 0,
                'rata_rating'      => 0,
            ],
            'featured'     => [],
            'setupWarning' => null,
        ];

        try {
            $data['stats']    = $bengkelModel->getStatistik();
            $data['featured'] = $bengkelModel->getFeaturedBengkel(3);
        } catch (Throwable $exception) {
            log_message('error', 'Home page database load failed: {message}', ['message' => $exception->getMessage()]);
            
            // PERUBAHAN: Menampilkan pesan error asli dari database/model
            $data['setupWarning'] = 'ERROR ASLI: ' . $exception->getMessage();
        }

        return view('home', $data);
    }

    public function about(): string
    {
        return view('about', [
            'title' => 'About',
        ]);
    }
}