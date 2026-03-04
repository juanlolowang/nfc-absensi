<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class NfcTag extends Model
{
    protected $fillable = ['uid', 'jadwal_id', 'label', 'aktif'];

    protected $casts = [
        'aktif' => 'boolean',
    ];

    public function jadwal(): BelongsTo
    {
        return $this->belongsTo(Jadwal::class);
    }
}
