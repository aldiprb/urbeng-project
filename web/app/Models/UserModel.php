<?php

namespace App\Models;

use CodeIgniter\Model;

class UserModel extends Model
{
    protected $table            = 'users';
    protected $primaryKey       = 'id';
    protected $useAutoIncrement = true;
    protected $returnType       = 'array';
    protected $useTimestamps    = true;

    // PERBAIKAN: Menyesuaikan allowedFields agar sinkron dengan Controller dan Supabase
    protected $allowedFields    = [
        'username',      // Sebelumnya 'name'
        'email',
        'password',      // Sebelumnya 'password_hash'
        'role',
        'avatar',
    ];

    protected $createdField  = 'created_at';
    protected $updatedField  = '';

    /**
     * Mencari user berdasarkan email
     * Digunakan saat proses Login (authenticate)
     */
    public function findByEmail(string $email): ?array
    {
        $user = $this->where('email', strtolower(trim($email)))->first();

        return is_array($user) ? $user : null;
    }
}