<?php

function getEquipmentAvailability(
    PDO $pdo,
    string $startDate,
    string $endDate,
    ?int $excludeLoanId = null,
    bool $includeUnavailable = false
): array
{
    $excludeClause = $excludeLoanId === null ? '' : ' AND p.id <> :exclude_loan_id';
    $equipmentFilter = $includeUnavailable ? '' : "WHERE a.status = 'aktif' AND a.kondisi = 'baik'";
    $statement = $pdo->prepare(
        "SELECT a.id, a.stok_total,
                COALESCE(SUM(CASE WHEN p.id IS NOT NULL THEN dp.jumlah ELSE 0 END), 0) AS reserved
         FROM alat AS a
         LEFT JOIN detail_peminjaman AS dp ON dp.alat_id = a.id
         LEFT JOIN peminjaman AS p
            ON p.id = dp.peminjaman_id
           AND p.status IN (
                'menunggu_persetujuan',
                'disetujui',
                'dipinjam',
                'menunggu_verifikasi_pengembalian'
           )
           AND p.tanggal_rencana_pinjam <= :end_date
           AND p.tanggal_rencana_kembali >= :start_date{$excludeClause}
         {$equipmentFilter}
         GROUP BY a.id, a.stok_total
         ORDER BY a.id"
    );
    $parameters = ['end_date' => $endDate, 'start_date' => $startDate];
    if ($excludeLoanId !== null) {
        $parameters['exclude_loan_id'] = $excludeLoanId;
    }
    $statement->execute($parameters);

    $availability = [];
    foreach ($statement->fetchAll() as $item) {
        $id = (int) $item['id'];
        $availability[$id] = [
            'stok_total' => (int) $item['stok_total'],
            'reserved' => (int) $item['reserved'],
            'available' => max(0, (int) $item['stok_total'] - (int) $item['reserved']),
        ];
    }

    return $availability;
}

function isValidAvailabilityDate(string $value): bool
{
    $date = DateTimeImmutable::createFromFormat('!Y-m-d', $value);
    return $date !== false && $date->format('Y-m-d') === $value;
}
