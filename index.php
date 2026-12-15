<?php
require __DIR__ . '/config.php';
$page = $_GET['page'] ?? 'dashboard';
$allowed = ['dashboard','bikes','rentals','customers','locations'];
if (!in_array($page, $allowed, true)) $page = 'dashboard';
function e($v): string { return htmlspecialchars((string)($v ?? ''), ENT_QUOTES, 'UTF-8'); }
function money($v): string { return $v === null ? '—' : '€' . number_format((float)$v, 2); }
function statusLabel($s): string { return match($s) { 'available'=>'Available', 'in_use'=>'In use', 'charging'=>'Charging', 'maintenance'=>'Maintenance', default=>ucfirst((string)$s) }; }
function scalar(PDO $pdo, string $sql) { return $pdo->query($sql)->fetchColumn(); }
$search = trim($_GET['q'] ?? '');
$filter = trim($_GET['status'] ?? '');
$rows = [];
if ($page === 'dashboard') {
    $stats = [
      ['Bikes in fleet', scalar($pdo, 'SELECT COUNT(*) FROM bikes'), 'bike'],
      ['Available bikes', scalar($pdo, "SELECT COUNT(*) FROM bikes WHERE status = 'available'"), 'available'],
      ['Active rentals', scalar($pdo, 'SELECT COUNT(*) FROM rentals WHERE end_time IS NULL'), 'active'],
      ['Registered customers', scalar($pdo, 'SELECT COUNT(*) FROM users'), 'users'],
    ];
    $revenue = scalar($pdo, 'SELECT COALESCE(SUM(cost_eur),0) FROM rentals WHERE end_time IS NOT NULL');
    $recent = $pdo->query("SELECT r.rental_id, u.full_name, b.qr_code, r.start_time, r.end_time, r.cost_eur FROM rentals r JOIN users u ON u.user_id=r.user_id JOIN bikes b ON b.bike_id=r.bike_id ORDER BY r.start_time DESC LIMIT 7")->fetchAll();
    $cityCounts = $pdo->query("SELECT c.city_name, COUNT(b.bike_id) AS bike_count, SUM(CASE WHEN b.status='available' THEN 1 ELSE 0 END) AS available_count FROM cities c LEFT JOIN bikes b ON b.city_id=c.city_id GROUP BY c.city_id,c.city_name ORDER BY c.city_id")->fetchAll();
} elseif ($page === 'bikes') {
    $sql = "SELECT b.bike_id,b.qr_code,b.status,b.battery_percent,b.is_available,c.city_name,rp.point_name FROM bikes b JOIN cities c ON c.city_id=b.city_id LEFT JOIN rental_points rp ON rp.point_id=b.current_point_id WHERE (:q='' OR b.qr_code LIKE :likeq OR c.city_name LIKE :likeq) AND (:status='' OR b.status=:status) ORDER BY b.bike_id";
    $st=$pdo->prepare($sql); $st->execute(['q'=>$search,'likeq'=>"%{$search}%",'status'=>$filter]); $rows=$st->fetchAll();
} elseif ($page === 'rentals') {
    $st=$pdo->prepare("SELECT r.rental_id,u.full_name,b.qr_code,r.start_time,r.end_time,r.cost_eur,sp.point_name AS start_point,ep.point_name AS end_point FROM rentals r JOIN users u ON u.user_id=r.user_id JOIN bikes b ON b.bike_id=r.bike_id LEFT JOIN rental_points sp ON sp.point_id=r.start_point_id LEFT JOIN rental_points ep ON ep.point_id=r.end_point_id WHERE (:q='' OR u.full_name LIKE :likeq OR b.qr_code LIKE :likeq) ORDER BY r.start_time DESC");
    $st->execute(['q'=>$search,'likeq'=>"%{$search}%"]); $rows=$st->fetchAll();
} elseif ($page === 'customers') {
    $st=$pdo->prepare("SELECT u.user_id,u.full_name,u.phone,u.balance,COUNT(r.rental_id) AS rental_count,COALESCE(SUM(r.cost_eur),0) AS total_spent FROM users u LEFT JOIN rentals r ON r.user_id=u.user_id AND r.end_time IS NOT NULL WHERE (:q='' OR u.full_name LIKE :likeq OR u.phone LIKE :likeq) GROUP BY u.user_id ORDER BY u.user_id");
    $st->execute(['q'=>$search,'likeq'=>"%{$search}%"]); $rows=$st->fetchAll();
} elseif ($page === 'locations') {
    $rows=$pdo->query("SELECT rp.point_id,rp.point_name,rp.address,rp.capacity,c.city_name,COUNT(b.bike_id) AS bikes_here,SUM(CASE WHEN b.status='available' THEN 1 ELSE 0 END) AS available_here FROM rental_points rp JOIN cities c ON c.city_id=rp.city_id LEFT JOIN bikes b ON b.current_point_id=rp.point_id GROUP BY rp.point_id,c.city_name ORDER BY rp.point_id")->fetchAll();
}
$nav=[ 'dashboard'=>'Overview','bikes'=>'Bike fleet','rentals'=>'Rentals','customers'=>'Customers','locations'=>'Locations' ];
?>
<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>RideLoop · <?=e($nav[$page])?></title><link rel="stylesheet" href="assets/style.css"></head><body>
<div class="shell"><aside class="sidebar"><a class="brand" href="?page=dashboard"><span class="brand-mark">R</span><span>Ride<span>Loop</span><small>MOVE SMARTER</small></span></a><div class="side-label">WORKSPACE</div><nav><?php foreach($nav as $key=>$label): ?><a class="nav-link <?=$page===$key?'active':''?>" href="?page=<?=$key?>"><span class="nav-icon"><?=['dashboard'=>'◫','bikes'=>'▱','rentals'=>'↗','customers'=>'♙','locations'=>'⌖'][$key]?></span><?=$label?></a><?php endforeach; ?></nav><div class="sidebar-bottom"><div class="online-dot"></div><span>MySQL connected</span><small>RideLoop admin</small></div></aside>
<main class="main"><header class="topbar"><div><div class="eyebrow">RIDELOOP / MANAGEMENT</div><h1><?=$nav[$page]?></h1></div><div class="top-right"><span class="live"><i></i> LIVE DATABASE</span><div class="avatar">RL</div></div></header>
<?php if($page==='dashboard'): ?>
<section class="welcome"><div><div class="eyebrow light">ELECTRIC BIKE RENTAL PLATFORM</div><h2>Good day. Here's your fleet at a glance.</h2><p>Live operational data, directly from your RideLoop MySQL database.</p></div><div class="welcome-art"><div class="ring ring1"></div><div class="ring ring2"></div><div class="art-bike">⚡</div></div></section>
<section class="stat-grid"><?php foreach($stats as $s): ?><article class="stat-card"><div class="stat-top"><span><?=e($s[0])?></span><span class="stat-icon"><?=['bike'=>'↗','available'=>'✓','active'=>'◷','users'=>'♙'][$s[2]]?></span></div><div class="stat-value"><?=e($s[1])?></div><div class="stat-note">Current database total</div></article><?php endforeach; ?></section>
<div class="content-grid"><section class="panel"><div class="panel-head"><div><div class="eyebrow">ACTIVITY</div><h3>Recent rentals</h3></div><a class="text-link" href="?page=rentals">View all →</a></div><div class="table-wrap"><table><thead><tr><th>Customer</th><th>Bike</th><th>Started</th><th>Status</th><th>Cost</th></tr></thead><tbody><?php foreach($recent as $r): ?><tr><td class="strong"><?=e($r['full_name'])?></td><td><?=e($r['qr_code'])?></td><td><?=e(date('d M, H:i',strtotime($r['start_time'])))?></td><td><span class="pill <?=$r['end_time']===null?'amber':'green'?>"><?=$r['end_time']===null?'In progress':'Completed'?></span></td><td><?=money($r['cost_eur'])?></td></tr><?php endforeach; ?><?php if(!$recent): ?><tr><td colspan="5" class="empty">No rentals found.</td></tr><?php endif; ?></tbody></table></div></section>
<section class="panel revenue-panel"><div class="eyebrow">TOTAL EARNINGS</div><h3>Completed rental revenue</h3><div class="revenue-value"><?=money($revenue)?></div><p>Sum of completed rentals recorded in the database.</p><div class="revenue-line"><span></span></div><div class="revenue-foot"><span>Based on <b>rentals</b> table</span><span>EUR</span></div></section></div>
<section class="panel city-panel"><div class="panel-head"><div><div class="eyebrow">FLEET DISTRIBUTION</div><h3>Bikes by city</h3></div><a class="text-link" href="?page=bikes">Explore fleet →</a></div><div class="city-grid"><?php foreach($cityCounts as $c): $pct=(int)$c['bike_count']?round(100*(int)$c['available_count']/(int)$c['bike_count']):0; ?><div class="city-item"><div class="city-title"><b><?=e($c['city_name'])?></b><span><?=e($c['bike_count'])?> bikes</span></div><div class="bar"><i style="width:<?=$pct?>%"></i></div><small><?=e($c['available_count'])?> available · <?=$pct?>% ready</small></div><?php endforeach; ?></div></section>
<?php else: ?>
<section class="page-intro"><div><h2><?=['bikes'=>'Monitor every bike in your fleet.','rentals'=>'Track completed and active trips.','customers'=>'Your registered RideLoop customers.','locations'=>'Rental points across your cities.'][$page]?></h2><p>Records below are loaded directly from MySQL.</p></div><?php if(in_array($page,['bikes','rentals','customers'])): ?><form class="search-form" method="get"><input type="hidden" name="page" value="<?=e($page)?>"><input name="q" value="<?=e($search)?>" placeholder="Search records..."><?php if($page==='bikes'): ?><select name="status"><option value="">All statuses</option><?php foreach(['available','in_use','charging','maintenance'] as $s): ?><option value="<?=$s?>" <?=$filter===$s?'selected':''?>><?=statusLabel($s)?></option><?php endforeach; ?></select><?php endif; ?><button>Search</button></form><?php endif; ?></section>
<section class="panel table-panel"><div class="panel-head"><div><div class="eyebrow">DATABASE RECORDS</div><h3><?=$nav[$page]?> <span class="count-tag"><?=count($rows)?></span></h3></div></div><div class="table-wrap"><table><thead><tr>
<?php if($page==='bikes'): ?><th>Bike / QR code</th><th>City</th><th>Current location</th><th>Battery</th><th>Status</th>
<?php elseif($page==='rentals'): ?><th>Rental</th><th>Customer</th><th>Bike</th><th>Start</th><th>End</th><th>Route</th><th>Cost</th>
<?php elseif($page==='customers'): ?><th>Customer</th><th>Phone</th><th>Balance</th><th>Completed rentals</th><th>Total spent</th>
<?php else: ?><th>Rental point</th><th>City</th><th>Address</th><th>Capacity</th><th>Bikes here</th><th>Available</th><?php endif; ?></tr></thead><tbody>
<?php foreach($rows as $r): ?><tr>
<?php if($page==='bikes'): ?><td><b><?=e($r['qr_code'])?></b><small class="subline">ID #<?=e($r['bike_id'])?></small></td><td><?=e($r['city_name'])?></td><td><?=e($r['point_name']??'Not at a rental point')?></td><td><div class="battery"><span><?=e($r['battery_percent'])?>%</span><i><b style="width:<?=max(0,min(100,(int)$r['battery_percent']))?>%"></b></i></div></td><td><span class="pill <?=e($r['status']==='available'?'green':($r['status']==='in_use'?'blue':'amber'))?>"><?=statusLabel($r['status'])?></span></td>
<?php elseif($page==='rentals'): ?><td>#<?=e($r['rental_id'])?></td><td class="strong"><?=e($r['full_name'])?></td><td><?=e($r['qr_code'])?></td><td><?=e(date('d M Y H:i',strtotime($r['start_time'])))?></td><td><?=$r['end_time']?e(date('d M Y H:i',strtotime($r['end_time']))):'—'?></td><td><?=e($r['start_point']??'—')?> → <?=e($r['end_point']??'—')?></td><td><?=money($r['cost_eur'])?></td>
<?php elseif($page==='customers'): ?><td><b><?=e($r['full_name'])?></b><small class="subline">Customer #<?=e($r['user_id'])?></small></td><td><?=e($r['phone'])?></td><td><?=money($r['balance'])?></td><td><?=e($r['rental_count'])?></td><td><?=money($r['total_spent'])?></td>
<?php else: ?><td><b><?=e($r['point_name'])?></b></td><td><?=e($r['city_name'])?></td><td><?=e($r['address'])?></td><td><?=e($r['capacity'])?></td><td><?=e($r['bikes_here'])?></td><td><?=e($r['available_here'])?></td><?php endif; ?></tr><?php endforeach; ?><?php if(!$rows): ?><tr><td colspan="8" class="empty">No matching records found.</td></tr><?php endif; ?></tbody></table></div></section>
<?php endif; ?>
<footer>© <?=date('Y')?> RideLoop · Ride smarter. Move greener. <span>Powered by MySQL</span></footer></main></div></body></html>
