RIDELOOP - LARAGON + PHP + MYSQL
================================

This version uses Laragon's MySQL service and phpMyAdmin. PostgreSQL is no longer required for this website version.

1. COPY THE WEBSITE
-------------------
- Extract this folder into C:\laragon\www\
- Rename the extracted folder to: rideloop
- Confirm the main file is C:\laragon\www\rideloop\index.php

2. START LARAGON
----------------
- Open Laragon.
- Start All (or start Apache and MySQL separately).

3. IMPORT THE DATABASE
----------------------
- Open http://localhost/phpmyadmin/
- Create a database named: rideloop (choose utf8mb4_unicode_ci if asked).
- Select the rideloop database.
- Open the Import tab.
- Choose rideloop_mysql.sql from this folder and click Import.
- The script creates the tables and imports the supplied RideLoop data.

IMPORTANT: The SQL script drops and recreates the RideLoop project tables. Import it into the rideloop project database, not a database containing other work.

4. CHECK DATABASE LOGIN
-----------------------
- Open config.php.
- Defaults are host 127.0.0.1, port 3306, database rideloop, user root, blank password.
- These are Laragon's common defaults. If your MySQL root account has a password, set it in $password.
- Laragon PHP normally includes pdo_mysql. If the site reports "could not find driver", enable pdo_mysql in Menu > PHP > Extensions and restart Apache.

5. LAUNCH
---------
- Visit http://localhost/rideloop/
- You should see the RideLoop dashboard, bike fleet, rentals, customers and locations.

If you use Laragon auto virtual hosts, you may also be able to open http://rideloop.test/.

NOTE
----
This MySQL edition is intended to run easily with Laragon/phpMyAdmin. Your original university database assignment was PostgreSQL, so keep the original PostgreSQL SQL file separately if you still need to submit PostgreSQL work.
