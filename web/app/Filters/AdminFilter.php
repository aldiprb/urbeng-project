<?php

namespace App\Filters;

use CodeIgniter\Filters\FilterInterface;
use CodeIgniter\HTTP\RequestInterface;
use CodeIgniter\HTTP\ResponseInterface;

class AdminFilter implements FilterInterface
{
    public function before(RequestInterface $request, $arguments = null)
    {
        if (! session('isLoggedIn')) {
            session()->set('intended_url', current_url());

            return redirect()->to('/login')->with('error', 'Silakan login sebagai admin untuk melanjutkan.');
        }

        if (session('role') !== 'admin') {
            return redirect()->to('/find-workshop')->with('error', 'Akun ini tidak punya akses admin.');
        }

        return null;
    }

    public function after(RequestInterface $request, ResponseInterface $response, $arguments = null)
    {
        return null;
    }
}
