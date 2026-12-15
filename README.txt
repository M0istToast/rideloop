# RideLoop

RideLoop is an electric bicycle rental management system built with **PHP, MySQL, HTML and CSS**. This version is configured to run locally with **Laragon** and uses **HeidiSQL** to manage/import the database.

## Requirements

- Windows
- [Laragon](https://laragon.org/) with Apache, MySQL and PHP
- [HeidiSQL](https://www.heidisql.com/) (included with many Laragon installations)

## 1. Install the project

1. Download or clone this repository.
2. Copy the `rideloop` project folder into Laragon's web root:
   `C:\laragon\www\rideloop`
3. Check that the main PHP file is here:
   `C:\laragon\www\rideloop\index.php`

Your folder should look like this:

```text
C:\laragon\www\rideloop\
├── index.php
├── config.php
├── rideloop_mysql.sql
└── assets\
    └── style.css
```

If you cloned the repository and the files are directly inside the repository folder, make sure that folder itself is named `rideloop` and is inside `C:\laragon\www`.

## 2. Start Laragon

1. Open Laragon.
2. Click **Start All**.
3. Make sure both **Apache** and **MySQL** are running.

## 3. Create and import the database with HeidiSQL

1. Open HeidiSQL.
2. Connect to the local MySQL server. Laragon's common defaults are:
   - Host: `127.0.0.1`
   - Port: `3306`
   - User: `root`
   - Password: blank (leave empty), unless you configured one.
3. Create a database named `rideloop` if it does not already exist.
4. In HeidiSQL, choose **File → Load SQL file** and select `rideloop_mysql.sql` from the project folder.
5. Execute the SQL file (usually press **F9**).

The SQL script creates the `rideloop` database and its tables, then inserts the supplied sample data.

> **Warning:** The SQL script drops and recreates the RideLoop project tables. Import it only into the RideLoop project database. Do not run it in a database containing unrelated or important data.

## 4. Check the database connection

Open `config.php`. The default connection settings are:

- Host: `127.0.0.1`
- Port: `3306`
- Database: `rideloop`
- Username: `root`
- Password: blank

If your MySQL account has a password, update the `$password` value in `config.php`.

If PHP reports `could not find driver`, enable the `pdo_mysql` extension in Laragon:

**Laragon → Menu → PHP → Extensions → pdo_mysql**

Then restart Apache.

## 5. Launch RideLoop

With the project in `C:\laragon\www\rideloop` and Laragon's document root set to `C:\laragon\www`, open:

**http://localhost/rideloop/**

You can also try:

**http://rideloop.test/**

if Laragon's automatic virtual hosts are enabled.

### If you get a 404 Not Found

- Confirm the file exists at `C:\laragon\www\rideloop\index.php`.
- Confirm Laragon's **Document Root** is `C:\laragon\www` (not the `rideloop` subfolder).
- Restart Apache and try `http://localhost/rideloop/index.php`.

### If you get a 403 Forbidden

- Confirm the Document Root is `C:\laragon\www`.
- Confirm the `rideloop` folder and its files are readable by your Windows user.
- Restart Apache after changing Laragon settings.
- Open `http://localhost/rideloop/` again.

### If the page says it cannot connect to MySQL

- Make sure MySQL is running in Laragon.
- Confirm the database is named `rideloop`.
- Check the username, password and port in `config.php`.
- Confirm the SQL import completed successfully in HeidiSQL.

## Main features

- Dashboard with fleet and rental statistics
- Bike fleet overview
- Rental records
- Customer records
- Rental locations

## Database

The MySQL database script is included as `rideloop_mysql.sql`. It contains the RideLoop schema and sample project data.

**Note for university submission:** This repository's web application uses MySQL for convenient local setup with Laragon. If your course requires PostgreSQL, submit the original PostgreSQL database/script separately as required by your assignment.

## License

Add a license here if you intend to distribute or reuse this project publicly.
