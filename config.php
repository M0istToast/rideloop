<?php
// RideLoop MySQL connection settings for Laragon.
$host = getenv('DB_HOST') ?: '127.0.0.1';
$port = getenv('DB_PORT') ?: '3306';
$dbname = getenv('DB_NAME') ?: 'rideloop';
$user = getenv('DB_USER') ?: 'root';
$password = getenv('DB_PASSWORD') ?: '';

try {
    $pdo = new PDO(
        "mysql:host={$host};port={$port};dbname={$dbname};charset=utf8mb4",
        $user,
        $password,
        [PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
         PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
         PDO::ATTR_EMULATE_PREPARES => true]
    );
} catch (PDOException $e) {
    http_response_code(500);
    $safeMessage = htmlspecialchars($e->getMessage(), ENT_QUOTES, 'UTF-8');
    echo '<!doctype html><html lang="en"><meta charset="utf-8"><title>RideLoop connection</title><body style="font:16px Arial;max-width:760px;margin:60px auto;padding:24px;background:#f4f7f3;color:#17231c"><h1>RideLoop cannot connect to MySQL</h1><p>Start MySQL in Laragon, make sure the <b>rideloop</b> database exists, and check the settings in <b>config.php</b>.</p><pre style="white-space:pre-wrap;background:#fff;padding:16px;border-radius:10px">' . $safeMessage . '</pre></body></html>';
    exit;
}
