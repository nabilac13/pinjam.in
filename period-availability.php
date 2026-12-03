<?php
require_once __DIR__ . '/equipment_availability.php';

header('Content-Type: application/json; charset=utf-8');

function respondAvailability(int $status, array $payload): void
{
    http_response_code($status);
    echo json_encode($payload, JSON_UNESCAPED_UNICODE | JSON_HEX_TAG | JSON_HEX_APOS | JSON_HEX_AMP | JSON_HEX_QUOT);
    exit;
}

if ($_SERVER['REQUEST_METHOD'] !== 'GET') {
    respondAvailability(405, ['error' => 'Metode permintaan tidak didukung.']);
}

$startDate = is_string($_GET['start'] ?? null) ? $_GET['start'] : '';
$endDate = is_string($_GET['end'] ?? null) ? $_GET['end'] : '';
$today = new DateTimeImmutable('today');
if (!isValidAvailabilityDate($startDate) || !isValidAvailabilityDate($endDate)
    || $startDate < $today->format('Y-m-d') || $endDate < $startDate) {
    respondAvailability(422, ['error' => 'Rentang tanggal peminjaman tidak valid.']);
}

try {
    $host = getenv('DB_HOST') ?: '127.0.0.1';
    $name = getenv('DB_NAME') ?: 'peminjaman_alat';
    $user = getenv('DB_USER') ?: 'root';
    $password = getenv('DB_PASSWORD') ?: '';
    $pdo = new PDO("mysql:host={$host};dbname={$name};charset=utf8mb4", $user, $password, [
        PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
        PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
        PDO::ATTR_EMULATE_PREPARES => false,
        PDO::ATTR_TIMEOUT => 3,
    ]);

    respondAvailability(200, [
        'availability' => getEquipmentAvailability($pdo, $startDate, $endDate),
    ]);
} catch (Throwable $exception) {
    error_log('Period availability error: ' . $exception->getMessage());
    respondAvailability(500, ['error' => 'Ketersediaan perangkat gagal dimuat. Coba lagi.']);
}
