<?php

namespace App\Models;

use CodeIgniter\Model;

class ReviewModel extends Model
{
    protected $table            = 'reviews';
    protected $primaryKey       = 'id';
    protected $useAutoIncrement = true;
    protected $returnType       = 'array';
    protected $useTimestamps    = true; // CodeIgniter akan otomatis mengisi created_at dan updated_at
    protected $allowedFields    = ['bengkel_id', 'user_id', 'rating', 'ulasan'];
    
    protected $createdField  = 'created_at';
    protected $updatedField  = ''; // Kosongkan jika di database tidak ada kolom updated_at

    /**
     * Mengambil semua ulasan untuk satu bengkel tertentu,
     * digabung (JOIN) dengan tabel users untuk mendapatkan username.
     */
    public function getReviewsWithUser(int $bengkelId)
    {
        return $this->select('reviews.*, users.username')
                    ->join('users', 'users.id = reviews.user_id')
                    ->where('bengkel_id', $bengkelId)
                    ->orderBy('reviews.created_at', 'DESC')
                    ->findAll();
    }

    /**
     * Mengambil semua review milik satu user beserta nama bengkelnya.
     * Digunakan untuk daftar riwayat ulasan di Halaman Profil.
     */
    public function getMyReviews(int $userId)
    {
        return $this->select('reviews.*, bengkel.nama_bengkel, bengkel.kecamatan')
                    ->join('bengkel', 'bengkel.id = reviews.bengkel_id')
                    ->where('user_id', $userId)
                    ->orderBy('reviews.created_at', 'DESC')
                    ->findAll();
    }
}