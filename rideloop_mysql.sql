-- RIDELOOP: Electric Bicycle Rental Management System
-- MySQL 8+ project script
-- Import using phpMyAdmin (select the rideloop database, then Import).
-- NOTE: This script recreates the project tables. It drops existing tables with these names.
CREATE DATABASE IF NOT EXISTS rideloop CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE rideloop;

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;
DROP VIEW IF EXISTS completed_rental_report;
DROP TABLE IF EXISTS backup_rentals, backup_bikes, rentals, bikes, rental_points, cities, users;
SET FOREIGN_KEY_CHECKS = 1;
START TRANSACTION;

CREATE TABLE users (
    user_id INTEGER PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    phone VARCHAR(25) NOT NULL UNIQUE,
    balance NUMERIC(8,2) NOT NULL DEFAULT 0 CHECK (balance >= 0)
);

CREATE TABLE cities (
    city_id INTEGER PRIMARY KEY,
    city_name VARCHAR(60) NOT NULL UNIQUE
);

CREATE TABLE rental_points (
    point_id INTEGER PRIMARY KEY,
    city_id INTEGER NOT NULL REFERENCES cities(city_id),
    point_name VARCHAR(100) NOT NULL,
    address VARCHAR(150) NOT NULL,
    capacity INTEGER NOT NULL CHECK (capacity > 0)
);

CREATE TABLE bikes (
    bike_id INTEGER PRIMARY KEY,
    qr_code VARCHAR(20) NOT NULL UNIQUE,
    city_id INTEGER NOT NULL REFERENCES cities(city_id),
    is_available BOOLEAN NOT NULL DEFAULT FALSE,
    status VARCHAR(20) NOT NULL CHECK (status IN ('available','in_use','charging','maintenance')),
    battery_percent SMALLINT NOT NULL CHECK (battery_percent BETWEEN 0 AND 100),
    latitude NUMERIC(9,6),
    longitude NUMERIC(9,6),
    current_point_id INTEGER REFERENCES rental_points(point_id),
    CHECK ((status = 'available') = is_available)
);

CREATE TABLE rentals (
    rental_id INTEGER PRIMARY KEY,
    user_id INTEGER NOT NULL REFERENCES users(user_id),
    bike_id INTEGER NOT NULL REFERENCES bikes(bike_id),
    start_time TIMESTAMP NOT NULL,
    end_time TIMESTAMP,
    cost_eur NUMERIC(8,2) CHECK (cost_eur IS NULL OR cost_eur >= 0),
    start_point_id INTEGER REFERENCES rental_points(point_id),
    end_point_id INTEGER REFERENCES rental_points(point_id),
    CHECK (end_time IS NULL OR end_time >= start_time),
    CHECK ((end_time IS NULL AND cost_eur IS NULL) OR (end_time IS NOT NULL AND cost_eur IS NOT NULL))
);

-- Snapshot/backup tables from the supplied data. These are kept separate from live tables.
CREATE TABLE backup_bikes (
    bike_id INTEGER PRIMARY KEY,
    qr_code VARCHAR(20) NOT NULL,
    city_id INTEGER NOT NULL,
    is_available BOOLEAN NOT NULL,
    status VARCHAR(20) NOT NULL,
    battery_percent SMALLINT NOT NULL,
    latitude NUMERIC(9,6),
    longitude NUMERIC(9,6)
);

CREATE TABLE backup_rentals (
    rental_id INTEGER PRIMARY KEY,
    user_id INTEGER NOT NULL,
    bike_id INTEGER NOT NULL,
    start_time TIMESTAMP NOT NULL,
    end_time TIMESTAMP,
    cost_eur NUMERIC(8,2)
);

-- Original INSERT statements supplied with the assignment data.
INSERT INTO users (user_id, full_name, phone, balance) VALUES ('1', 'Kārlis Krūmiņš', '+37126458912', '24.50');
INSERT INTO users (user_id, full_name, phone, balance) VALUES ('2', 'Līga Vītola', '+37129874123', '14.20');
INSERT INTO users (user_id, full_name, phone, balance) VALUES ('3', 'Rihards Liepiņš', '+37122369854', '6.80');
INSERT INTO users (user_id, full_name, phone, balance) VALUES ('4', 'Santa Zariņa', '+37127147852', '35.00');
INSERT INTO users (user_id, full_name, phone, balance) VALUES ('5', 'Edgars Pētersons', '+37126951753', '11.40');
INSERT INTO users (user_id, full_name, phone, balance) VALUES ('6', 'Madara Jansone', '+37129357159', '19.90');
INSERT INTO users (user_id, full_name, phone, balance) VALUES ('7', 'Artūrs Balodis', '+37122852456', '4.10');
INSERT INTO users (user_id, full_name, phone, balance) VALUES ('8', 'Kristīne Siliņa', '+37127456123', '28.75');
INSERT INTO cities (city_id, city_name) VALUES ('1', 'Rīga');
INSERT INTO cities (city_id, city_name) VALUES ('2', 'Cēsis');
INSERT INTO cities (city_id, city_name) VALUES ('3', 'Liepāja');
INSERT INTO cities (city_id, city_name) VALUES ('4', 'Jelgava');
INSERT INTO rental_points (point_id, city_id, point_name, address, capacity) VALUES ('1', '1', 'Rīga – Centrālā stacija', 'Stacijas laukums 2', '30');
INSERT INTO rental_points (point_id, city_id, point_name, address, capacity) VALUES ('2', '1', 'Rīga – Brīvības piemineklis', 'Brīvības bulvāris 32', '25');
INSERT INTO rental_points (point_id, city_id, point_name, address, capacity) VALUES ('3', '2', 'Cēsis – Vienības laukums', 'Vienības laukums 1', '15');
INSERT INTO rental_points (point_id, city_id, point_name, address, capacity) VALUES ('4', '2', 'Cēsis – Pils parks', 'Pils laukums 9', '15');
INSERT INTO rental_points (point_id, city_id, point_name, address, capacity) VALUES ('5', '3', 'Liepāja – Rožu laukums', 'Rožu laukums 5', '20');
INSERT INTO rental_points (point_id, city_id, point_name, address, capacity) VALUES ('6', '4', 'Jelgava – Dzelzceļa stacija', 'Stacijas iela 1', '20');
INSERT INTO bikes (bike_id, qr_code, city_id, is_available, status, battery_percent, latitude, longitude, current_point_id) VALUES ('2', 'RIG-108', '1', 0, 'in_use', '47', '56.948812', '24.106340', NULL);
INSERT INTO bikes (bike_id, qr_code, city_id, is_available, status, battery_percent, latitude, longitude, current_point_id) VALUES ('4', 'RIG-119', '1', 0, 'charging', '9', '56.943210', '24.111205', NULL);
INSERT INTO bikes (bike_id, qr_code, city_id, is_available, status, battery_percent, latitude, longitude, current_point_id) VALUES ('6', 'RIG-131', '1', 0, 'maintenance', '18', '56.947500', '24.102100', NULL);
INSERT INTO bikes (bike_id, qr_code, city_id, is_available, status, battery_percent, latitude, longitude, current_point_id) VALUES ('8', 'RIG-142', '1', 0, 'in_use', '62', '56.950980', '24.127600', NULL);
INSERT INTO bikes (bike_id, qr_code, city_id, is_available, status, battery_percent, latitude, longitude, current_point_id) VALUES ('13', 'CES-209', '2', 0, 'in_use', '51', '57.310890', '25.281400', NULL);
INSERT INTO bikes (bike_id, qr_code, city_id, is_available, status, battery_percent, latitude, longitude, current_point_id) VALUES ('14', 'CES-214', '2', 0, 'charging', '12', '57.309120', '25.274300', NULL);
INSERT INTO bikes (bike_id, qr_code, city_id, is_available, status, battery_percent, latitude, longitude, current_point_id) VALUES ('17', 'CES-227', '2', 0, 'maintenance', '4', '57.313900', '25.276000', NULL);
INSERT INTO bikes (bike_id, qr_code, city_id, is_available, status, battery_percent, latitude, longitude, current_point_id) VALUES ('19', 'CES-238', '2', 0, 'in_use', '39', '57.310150', '25.273100', NULL);
INSERT INTO bikes (bike_id, qr_code, city_id, is_available, status, battery_percent, latitude, longitude, current_point_id) VALUES ('22', 'LIE-306', '3', 0, 'in_use', '68', '56.503410', '20.998120', NULL);
INSERT INTO bikes (bike_id, qr_code, city_id, is_available, status, battery_percent, latitude, longitude, current_point_id) VALUES ('24', 'LIE-315', '3', 0, 'charging', '7', '56.505670', '21.005200', NULL);
INSERT INTO bikes (bike_id, qr_code, city_id, is_available, status, battery_percent, latitude, longitude, current_point_id) VALUES ('27', 'LIE-329', '3', 0, 'in_use', '44', '56.513100', '21.016800', NULL);
INSERT INTO bikes (bike_id, qr_code, city_id, is_available, status, battery_percent, latitude, longitude, current_point_id) VALUES ('29', 'LIE-338', '3', 0, 'maintenance', '15', '56.502900', '21.003400', NULL);
INSERT INTO bikes (bike_id, qr_code, city_id, is_available, status, battery_percent, latitude, longitude, current_point_id) VALUES ('32', 'JEL-407', '4', 0, 'in_use', '58', '56.649120', '23.714500', NULL);
INSERT INTO bikes (bike_id, qr_code, city_id, is_available, status, battery_percent, latitude, longitude, current_point_id) VALUES ('34', 'JEL-416', '4', 0, 'charging', '11', '56.647890', '23.719100', NULL);
INSERT INTO bikes (bike_id, qr_code, city_id, is_available, status, battery_percent, latitude, longitude, current_point_id) VALUES ('37', 'JEL-430', '4', 0, 'in_use', '35', '56.650340', '23.727400', NULL);
INSERT INTO bikes (bike_id, qr_code, city_id, is_available, status, battery_percent, latitude, longitude, current_point_id) VALUES ('39', 'JEL-439', '4', 0, 'maintenance', '2', '56.653120', '23.720400', NULL);
INSERT INTO bikes (bike_id, qr_code, city_id, is_available, status, battery_percent, latitude, longitude, current_point_id) VALUES ('42', 'RIG-164', '1', 0, 'in_use', '54', '56.944890', '24.119210', NULL);
INSERT INTO bikes (bike_id, qr_code, city_id, is_available, status, battery_percent, latitude, longitude, current_point_id) VALUES ('45', 'CES-255', '2', 0, 'charging', '13', '57.309800', '25.277400', NULL);
INSERT INTO bikes (bike_id, qr_code, city_id, is_available, status, battery_percent, latitude, longitude, current_point_id) VALUES ('48', 'LIE-352', '3', 0, 'in_use', '49', '56.510900', '21.011800', NULL);
INSERT INTO bikes (bike_id, qr_code, city_id, is_available, status, battery_percent, latitude, longitude, current_point_id) VALUES ('51', 'JEL-454', '4', 0, 'maintenance', '11', '56.649900', '23.717500', NULL);
INSERT INTO bikes (bike_id, qr_code, city_id, is_available, status, battery_percent, latitude, longitude, current_point_id) VALUES ('1', 'RIG-104', '1', 1, 'available', '91', '56.952104', '24.114820', '1');
INSERT INTO bikes (bike_id, qr_code, city_id, is_available, status, battery_percent, latitude, longitude, current_point_id) VALUES ('3', 'RIG-112', '1', 1, 'available', '83', '56.956430', '24.123910', '1');
INSERT INTO bikes (bike_id, qr_code, city_id, is_available, status, battery_percent, latitude, longitude, current_point_id) VALUES ('5', 'RIG-125', '1', 1, 'available', '74', '56.961050', '24.130440', '1');
INSERT INTO bikes (bike_id, qr_code, city_id, is_available, status, battery_percent, latitude, longitude, current_point_id) VALUES ('7', 'RIG-137', '1', 1, 'available', '98', '56.954320', '24.119050', '1');
INSERT INTO bikes (bike_id, qr_code, city_id, is_available, status, battery_percent, latitude, longitude, current_point_id) VALUES ('9', 'RIG-149', '1', 1, 'available', '55', '56.959110', '24.108900', '1');
INSERT INTO bikes (bike_id, qr_code, city_id, is_available, status, battery_percent, latitude, longitude, current_point_id) VALUES ('10', 'RIG-153', '1', 1, 'available', '86', '56.945670', '24.116540', '1');
INSERT INTO bikes (bike_id, qr_code, city_id, is_available, status, battery_percent, latitude, longitude, current_point_id) VALUES ('12', 'CES-205', '2', 1, 'available', '79', '57.314110', '25.270890', '3');
INSERT INTO bikes (bike_id, qr_code, city_id, is_available, status, battery_percent, latitude, longitude, current_point_id) VALUES ('15', 'CES-218', '2', 1, 'available', '88', '57.315600', '25.269500', '3');
INSERT INTO bikes (bike_id, qr_code, city_id, is_available, status, battery_percent, latitude, longitude, current_point_id) VALUES ('16', 'CES-223', '2', 1, 'available', '66', '57.311340', '25.278210', '3');
INSERT INTO bikes (bike_id, qr_code, city_id, is_available, status, battery_percent, latitude, longitude, current_point_id) VALUES ('18', 'CES-232', '2', 1, 'available', '97', '57.316800', '25.272450', '3');
INSERT INTO bikes (bike_id, qr_code, city_id, is_available, status, battery_percent, latitude, longitude, current_point_id) VALUES ('20', 'CES-244', '2', 1, 'available', '81', '57.312980', '25.279900', '3');
INSERT INTO bikes (bike_id, qr_code, city_id, is_available, status, battery_percent, latitude, longitude, current_point_id) VALUES ('21', 'LIE-302', '3', 1, 'available', '90', '56.507890', '21.010450', '5');
INSERT INTO bikes (bike_id, qr_code, city_id, is_available, status, battery_percent, latitude, longitude, current_point_id) VALUES ('23', 'LIE-311', '3', 1, 'available', '85', '56.511200', '21.014300', '5');
INSERT INTO bikes (bike_id, qr_code, city_id, is_available, status, battery_percent, latitude, longitude, current_point_id) VALUES ('25', 'LIE-320', '3', 1, 'available', '72', '56.500890', '21.001150', '5');
INSERT INTO bikes (bike_id, qr_code, city_id, is_available, status, battery_percent, latitude, longitude, current_point_id) VALUES ('26', 'LIE-324', '3', 1, 'available', '95', '56.509450', '21.012900', '5');
INSERT INTO bikes (bike_id, qr_code, city_id, is_available, status, battery_percent, latitude, longitude, current_point_id) VALUES ('28', 'LIE-333', '3', 1, 'available', '61', '56.506320', '21.008700', '5');
INSERT INTO bikes (bike_id, qr_code, city_id, is_available, status, battery_percent, latitude, longitude, current_point_id) VALUES ('30', 'LIE-341', '3', 1, 'available', '89', '56.508110', '21.009600', '5');
INSERT INTO bikes (bike_id, qr_code, city_id, is_available, status, battery_percent, latitude, longitude, current_point_id) VALUES ('31', 'JEL-403', '4', 1, 'available', '93', '56.652890', '23.728100', '6');
INSERT INTO bikes (bike_id, qr_code, city_id, is_available, status, battery_percent, latitude, longitude, current_point_id) VALUES ('33', 'JEL-410', '4', 1, 'available', '77', '56.654600', '23.723200', '6');
INSERT INTO bikes (bike_id, qr_code, city_id, is_available, status, battery_percent, latitude, longitude, current_point_id) VALUES ('35', 'JEL-421', '4', 1, 'available', '84', '56.651450', '23.725800', '6');
INSERT INTO bikes (bike_id, qr_code, city_id, is_available, status, battery_percent, latitude, longitude, current_point_id) VALUES ('36', 'JEL-426', '4', 1, 'available', '99', '56.655900', '23.721050', '6');
INSERT INTO bikes (bike_id, qr_code, city_id, is_available, status, battery_percent, latitude, longitude, current_point_id) VALUES ('38', 'JEL-435', '4', 1, 'available', '69', '56.648500', '23.716900', '6');
INSERT INTO bikes (bike_id, qr_code, city_id, is_available, status, battery_percent, latitude, longitude, current_point_id) VALUES ('40', 'JEL-445', '4', 1, 'available', '82', '56.651800', '23.724900', '6');
INSERT INTO bikes (bike_id, qr_code, city_id, is_available, status, battery_percent, latitude, longitude, current_point_id) VALUES ('41', 'RIG-160', '1', 1, 'available', '92', '56.957120', '24.115430', '1');
INSERT INTO bikes (bike_id, qr_code, city_id, is_available, status, battery_percent, latitude, longitude, current_point_id) VALUES ('43', 'RIG-169', '1', 1, 'available', '81', '56.953010', '24.128700', '1');
INSERT INTO bikes (bike_id, qr_code, city_id, is_available, status, battery_percent, latitude, longitude, current_point_id) VALUES ('44', 'CES-251', '2', 1, 'available', '96', '57.313200', '25.271800', '3');
INSERT INTO bikes (bike_id, qr_code, city_id, is_available, status, battery_percent, latitude, longitude, current_point_id) VALUES ('46', 'CES-260', '2', 1, 'available', '73', '57.315100', '25.274600', '3');
INSERT INTO bikes (bike_id, qr_code, city_id, is_available, status, battery_percent, latitude, longitude, current_point_id) VALUES ('47', 'LIE-348', '3', 1, 'available', '88', '56.504120', '21.007300', '5');
INSERT INTO bikes (bike_id, qr_code, city_id, is_available, status, battery_percent, latitude, longitude, current_point_id) VALUES ('49', 'LIE-357', '3', 1, 'available', '94', '56.506850', '20.999800', '5');
INSERT INTO bikes (bike_id, qr_code, city_id, is_available, status, battery_percent, latitude, longitude, current_point_id) VALUES ('50', 'JEL-450', '4', 1, 'available', '90', '56.654100', '23.726200', '6');
INSERT INTO bikes (bike_id, qr_code, city_id, is_available, status, battery_percent, latitude, longitude, current_point_id) VALUES ('52', 'JEL-459', '4', 1, 'available', '76', '56.652200', '23.722800', '6');
INSERT INTO bikes (bike_id, qr_code, city_id, is_available, status, battery_percent, latitude, longitude, current_point_id) VALUES ('11', 'CES-201', '1', 1, 'available', '94', '57.312450', '25.275120', '1');
INSERT INTO rentals (rental_id, user_id, bike_id, start_time, end_time, cost_eur, start_point_id, end_point_id) VALUES ('1', '1', '1', '2026-12-01 08:15:00', '2026-12-01 08:27:00', '2.40', '1', '1');
INSERT INTO rentals (rental_id, user_id, bike_id, start_time, end_time, cost_eur, start_point_id, end_point_id) VALUES ('2', '2', '11', '2026-12-01 09:05:00', '2026-12-01 09:20:00', '2.60', '3', '3');
INSERT INTO rentals (rental_id, user_id, bike_id, start_time, end_time, cost_eur, start_point_id, end_point_id) VALUES ('3', '4', '21', '2026-12-01 10:30:00', '2026-12-01 10:42:00', '2.25', '5', '5');
INSERT INTO rentals (rental_id, user_id, bike_id, start_time, end_time, cost_eur, start_point_id, end_point_id) VALUES ('4', '6', '31', '2026-12-01 11:10:00', '2026-12-01 11:28:00', '2.95', '6', '6');
INSERT INTO rentals (rental_id, user_id, bike_id, start_time, end_time, cost_eur, start_point_id, end_point_id) VALUES ('5', '8', '5', '2026-12-01 11:45:00', '2026-12-01 12:05:00', '4.10', '1', '1');
INSERT INTO rentals (rental_id, user_id, bike_id, start_time, end_time, cost_eur, start_point_id, end_point_id) VALUES ('6', '3', '2', '2026-12-01 13:50:00', NULL, NULL, '1', NULL);
INSERT INTO rentals (rental_id, user_id, bike_id, start_time, end_time, cost_eur, start_point_id, end_point_id) VALUES ('7', '5', '13', '2026-12-01 13:55:00', NULL, NULL, '3', NULL);
INSERT INTO rentals (rental_id, user_id, bike_id, start_time, end_time, cost_eur, start_point_id, end_point_id) VALUES ('8', '7', '22', '2026-12-01 14:00:00', NULL, NULL, '5', NULL);
INSERT INTO rentals (rental_id, user_id, bike_id, start_time, end_time, cost_eur, start_point_id, end_point_id) VALUES ('9', '1', '32', '2026-12-01 14:02:00', NULL, NULL, '6', NULL);
INSERT INTO rentals (rental_id, user_id, bike_id, start_time, end_time, cost_eur, start_point_id, end_point_id) VALUES ('10', '4', '8', '2026-12-01 14:05:00', NULL, NULL, '1', NULL);
INSERT INTO rentals (rental_id, user_id, bike_id, start_time, end_time, cost_eur, start_point_id, end_point_id) VALUES ('11', '1', '11', '2026-12-01 12:43:18.071025', '2026-12-01 13:28:18.071025', '6.80', '3', '1');
INSERT INTO backup_bikes (bike_id, qr_code, city_id, is_available, status, battery_percent, latitude, longitude) VALUES ('1', 'RIG-104', '1', 1, 'available', '91', '56.952104', '24.114820');
INSERT INTO backup_bikes (bike_id, qr_code, city_id, is_available, status, battery_percent, latitude, longitude) VALUES ('2', 'RIG-108', '1', 0, 'in_use', '47', '56.948812', '24.106340');
INSERT INTO backup_bikes (bike_id, qr_code, city_id, is_available, status, battery_percent, latitude, longitude) VALUES ('3', 'RIG-112', '1', 1, 'available', '83', '56.956430', '24.123910');
INSERT INTO backup_bikes (bike_id, qr_code, city_id, is_available, status, battery_percent, latitude, longitude) VALUES ('4', 'RIG-119', '1', 0, 'charging', '9', '56.943210', '24.111205');
INSERT INTO backup_bikes (bike_id, qr_code, city_id, is_available, status, battery_percent, latitude, longitude) VALUES ('5', 'RIG-125', '1', 1, 'available', '74', '56.961050', '24.130440');
INSERT INTO backup_bikes (bike_id, qr_code, city_id, is_available, status, battery_percent, latitude, longitude) VALUES ('6', 'RIG-131', '1', 0, 'maintenance', '18', '56.947500', '24.102100');
INSERT INTO backup_bikes (bike_id, qr_code, city_id, is_available, status, battery_percent, latitude, longitude) VALUES ('7', 'RIG-137', '1', 1, 'available', '98', '56.954320', '24.119050');
INSERT INTO backup_bikes (bike_id, qr_code, city_id, is_available, status, battery_percent, latitude, longitude) VALUES ('8', 'RIG-142', '1', 0, 'in_use', '62', '56.950980', '24.127600');
INSERT INTO backup_bikes (bike_id, qr_code, city_id, is_available, status, battery_percent, latitude, longitude) VALUES ('9', 'RIG-149', '1', 1, 'available', '55', '56.959110', '24.108900');
INSERT INTO backup_bikes (bike_id, qr_code, city_id, is_available, status, battery_percent, latitude, longitude) VALUES ('10', 'RIG-153', '1', 1, 'available', '86', '56.945670', '24.116540');
INSERT INTO backup_bikes (bike_id, qr_code, city_id, is_available, status, battery_percent, latitude, longitude) VALUES ('11', 'CES-201', '2', 1, 'available', '94', '57.312450', '25.275120');
INSERT INTO backup_bikes (bike_id, qr_code, city_id, is_available, status, battery_percent, latitude, longitude) VALUES ('12', 'CES-205', '2', 1, 'available', '79', '57.314110', '25.270890');
INSERT INTO backup_bikes (bike_id, qr_code, city_id, is_available, status, battery_percent, latitude, longitude) VALUES ('13', 'CES-209', '2', 0, 'in_use', '51', '57.310890', '25.281400');
INSERT INTO backup_bikes (bike_id, qr_code, city_id, is_available, status, battery_percent, latitude, longitude) VALUES ('14', 'CES-214', '2', 0, 'charging', '12', '57.309120', '25.274300');
INSERT INTO backup_bikes (bike_id, qr_code, city_id, is_available, status, battery_percent, latitude, longitude) VALUES ('15', 'CES-218', '2', 1, 'available', '88', '57.315600', '25.269500');
INSERT INTO backup_bikes (bike_id, qr_code, city_id, is_available, status, battery_percent, latitude, longitude) VALUES ('16', 'CES-223', '2', 1, 'available', '66', '57.311340', '25.278210');
INSERT INTO backup_bikes (bike_id, qr_code, city_id, is_available, status, battery_percent, latitude, longitude) VALUES ('17', 'CES-227', '2', 0, 'maintenance', '4', '57.313900', '25.276000');
INSERT INTO backup_bikes (bike_id, qr_code, city_id, is_available, status, battery_percent, latitude, longitude) VALUES ('18', 'CES-232', '2', 1, 'available', '97', '57.316800', '25.272450');
INSERT INTO backup_bikes (bike_id, qr_code, city_id, is_available, status, battery_percent, latitude, longitude) VALUES ('19', 'CES-238', '2', 0, 'in_use', '39', '57.310150', '25.273100');
INSERT INTO backup_bikes (bike_id, qr_code, city_id, is_available, status, battery_percent, latitude, longitude) VALUES ('20', 'CES-244', '2', 1, 'available', '81', '57.312980', '25.279900');
INSERT INTO backup_bikes (bike_id, qr_code, city_id, is_available, status, battery_percent, latitude, longitude) VALUES ('21', 'LIE-302', '3', 1, 'available', '90', '56.507890', '21.010450');
INSERT INTO backup_bikes (bike_id, qr_code, city_id, is_available, status, battery_percent, latitude, longitude) VALUES ('22', 'LIE-306', '3', 0, 'in_use', '68', '56.503410', '20.998120');
INSERT INTO backup_bikes (bike_id, qr_code, city_id, is_available, status, battery_percent, latitude, longitude) VALUES ('23', 'LIE-311', '3', 1, 'available', '85', '56.511200', '21.014300');
INSERT INTO backup_bikes (bike_id, qr_code, city_id, is_available, status, battery_percent, latitude, longitude) VALUES ('24', 'LIE-315', '3', 0, 'charging', '7', '56.505670', '21.005200');
INSERT INTO backup_bikes (bike_id, qr_code, city_id, is_available, status, battery_percent, latitude, longitude) VALUES ('25', 'LIE-320', '3', 1, 'available', '72', '56.500890', '21.001150');
INSERT INTO backup_bikes (bike_id, qr_code, city_id, is_available, status, battery_percent, latitude, longitude) VALUES ('26', 'LIE-324', '3', 1, 'available', '95', '56.509450', '21.012900');
INSERT INTO backup_bikes (bike_id, qr_code, city_id, is_available, status, battery_percent, latitude, longitude) VALUES ('27', 'LIE-329', '3', 0, 'in_use', '44', '56.513100', '21.016800');
INSERT INTO backup_bikes (bike_id, qr_code, city_id, is_available, status, battery_percent, latitude, longitude) VALUES ('28', 'LIE-333', '3', 1, 'available', '61', '56.506320', '21.008700');
INSERT INTO backup_bikes (bike_id, qr_code, city_id, is_available, status, battery_percent, latitude, longitude) VALUES ('29', 'LIE-338', '3', 0, 'maintenance', '15', '56.502900', '21.003400');
INSERT INTO backup_bikes (bike_id, qr_code, city_id, is_available, status, battery_percent, latitude, longitude) VALUES ('30', 'LIE-341', '3', 1, 'available', '89', '56.508110', '21.009600');
INSERT INTO backup_bikes (bike_id, qr_code, city_id, is_available, status, battery_percent, latitude, longitude) VALUES ('31', 'JEL-403', '4', 1, 'available', '93', '56.652890', '23.728100');
INSERT INTO backup_bikes (bike_id, qr_code, city_id, is_available, status, battery_percent, latitude, longitude) VALUES ('32', 'JEL-407', '4', 0, 'in_use', '58', '56.649120', '23.714500');
INSERT INTO backup_bikes (bike_id, qr_code, city_id, is_available, status, battery_percent, latitude, longitude) VALUES ('33', 'JEL-410', '4', 1, 'available', '77', '56.654600', '23.723200');
INSERT INTO backup_bikes (bike_id, qr_code, city_id, is_available, status, battery_percent, latitude, longitude) VALUES ('34', 'JEL-416', '4', 0, 'charging', '11', '56.647890', '23.719100');
INSERT INTO backup_bikes (bike_id, qr_code, city_id, is_available, status, battery_percent, latitude, longitude) VALUES ('35', 'JEL-421', '4', 1, 'available', '84', '56.651450', '23.725800');
INSERT INTO backup_bikes (bike_id, qr_code, city_id, is_available, status, battery_percent, latitude, longitude) VALUES ('36', 'JEL-426', '4', 1, 'available', '99', '56.655900', '23.721050');
INSERT INTO backup_bikes (bike_id, qr_code, city_id, is_available, status, battery_percent, latitude, longitude) VALUES ('37', 'JEL-430', '4', 0, 'in_use', '35', '56.650340', '23.727400');
INSERT INTO backup_bikes (bike_id, qr_code, city_id, is_available, status, battery_percent, latitude, longitude) VALUES ('38', 'JEL-435', '4', 1, 'available', '69', '56.648500', '23.716900');
INSERT INTO backup_bikes (bike_id, qr_code, city_id, is_available, status, battery_percent, latitude, longitude) VALUES ('39', 'JEL-439', '4', 0, 'maintenance', '2', '56.653120', '23.720400');
INSERT INTO backup_bikes (bike_id, qr_code, city_id, is_available, status, battery_percent, latitude, longitude) VALUES ('40', 'JEL-445', '4', 1, 'available', '82', '56.651800', '23.724900');
INSERT INTO backup_bikes (bike_id, qr_code, city_id, is_available, status, battery_percent, latitude, longitude) VALUES ('41', 'RIG-160', '1', 1, 'available', '92', '56.957120', '24.115430');
INSERT INTO backup_bikes (bike_id, qr_code, city_id, is_available, status, battery_percent, latitude, longitude) VALUES ('42', 'RIG-164', '1', 0, 'in_use', '54', '56.944890', '24.119210');
INSERT INTO backup_bikes (bike_id, qr_code, city_id, is_available, status, battery_percent, latitude, longitude) VALUES ('43', 'RIG-169', '1', 1, 'available', '81', '56.953010', '24.128700');
INSERT INTO backup_bikes (bike_id, qr_code, city_id, is_available, status, battery_percent, latitude, longitude) VALUES ('44', 'CES-251', '2', 1, 'available', '96', '57.313200', '25.271800');
INSERT INTO backup_bikes (bike_id, qr_code, city_id, is_available, status, battery_percent, latitude, longitude) VALUES ('45', 'CES-255', '2', 0, 'charging', '13', '57.309800', '25.277400');
INSERT INTO backup_bikes (bike_id, qr_code, city_id, is_available, status, battery_percent, latitude, longitude) VALUES ('46', 'CES-260', '2', 1, 'available', '73', '57.315100', '25.274600');
INSERT INTO backup_bikes (bike_id, qr_code, city_id, is_available, status, battery_percent, latitude, longitude) VALUES ('47', 'LIE-348', '3', 1, 'available', '88', '56.504120', '21.007300');
INSERT INTO backup_bikes (bike_id, qr_code, city_id, is_available, status, battery_percent, latitude, longitude) VALUES ('48', 'LIE-352', '3', 0, 'in_use', '49', '56.510900', '21.011800');
INSERT INTO backup_bikes (bike_id, qr_code, city_id, is_available, status, battery_percent, latitude, longitude) VALUES ('49', 'LIE-357', '3', 1, 'available', '94', '56.506850', '20.999800');
INSERT INTO backup_bikes (bike_id, qr_code, city_id, is_available, status, battery_percent, latitude, longitude) VALUES ('50', 'JEL-450', '4', 1, 'available', '90', '56.654100', '23.726200');
INSERT INTO backup_bikes (bike_id, qr_code, city_id, is_available, status, battery_percent, latitude, longitude) VALUES ('51', 'JEL-454', '4', 0, 'maintenance', '11', '56.649900', '23.717500');
INSERT INTO backup_bikes (bike_id, qr_code, city_id, is_available, status, battery_percent, latitude, longitude) VALUES ('52', 'JEL-459', '4', 1, 'available', '76', '56.652200', '23.722800');
INSERT INTO backup_rentals (rental_id, user_id, bike_id, start_time, end_time, cost_eur) VALUES ('1', '1', '1', '2026-12-01 08:15:00', '2026-12-01 08:27:00', '2.40');
INSERT INTO backup_rentals (rental_id, user_id, bike_id, start_time, end_time, cost_eur) VALUES ('2', '2', '11', '2026-12-01 09:05:00', '2026-12-01 09:20:00', '2.60');
INSERT INTO backup_rentals (rental_id, user_id, bike_id, start_time, end_time, cost_eur) VALUES ('3', '4', '21', '2026-12-01 10:30:00', '2026-12-01 10:42:00', '2.25');
INSERT INTO backup_rentals (rental_id, user_id, bike_id, start_time, end_time, cost_eur) VALUES ('4', '6', '31', '2026-12-01 11:10:00', '2026-12-01 11:28:00', '2.95');
INSERT INTO backup_rentals (rental_id, user_id, bike_id, start_time, end_time, cost_eur) VALUES ('5', '8', '5', '2026-12-01 11:45:00', '2026-12-01 12:05:00', '4.10');
INSERT INTO backup_rentals (rental_id, user_id, bike_id, start_time, end_time, cost_eur) VALUES ('6', '3', '2', '2026-12-01 13:50:00', NULL, NULL);
INSERT INTO backup_rentals (rental_id, user_id, bike_id, start_time, end_time, cost_eur) VALUES ('7', '5', '13', '2026-12-01 13:55:00', NULL, NULL);
INSERT INTO backup_rentals (rental_id, user_id, bike_id, start_time, end_time, cost_eur) VALUES ('8', '7', '22', '2026-12-01 14:00:00', NULL, NULL);
INSERT INTO backup_rentals (rental_id, user_id, bike_id, start_time, end_time, cost_eur) VALUES ('9', '1', '32', '2026-12-01 14:02:00', NULL, NULL);

-- Helpful indexes for common joins and lookups.
CREATE INDEX idx_bikes_city_id ON bikes(city_id);
CREATE INDEX idx_bikes_current_point ON bikes(current_point_id);
CREATE INDEX idx_rentals_user_id ON rentals(user_id);
CREATE INDEX idx_rentals_bike_id ON rentals(bike_id);
CREATE INDEX idx_rentals_start_time ON rentals(start_time);

COMMIT;

-- ================================================================
-- DEMONSTRATION QUERIES
-- Run these individually in phpMyAdmin or a MySQL client to show the database functions.
-- ================================================================

-- 1. Display all customers.
SELECT * FROM users ORDER BY user_id;

-- 2. Find bikes that are currently available and have at least 70% battery.
SELECT bike_id, qr_code, battery_percent, city_id
FROM bikes
WHERE is_available = TRUE AND battery_percent >= 70
ORDER BY battery_percent DESC;

-- 3. Show rental points together with their city names (INNER JOIN).
SELECT rp.point_id, rp.point_name, rp.address, c.city_name, rp.capacity
FROM rental_points AS rp
JOIN cities AS c ON c.city_id = rp.city_id
ORDER BY c.city_name, rp.point_id;

-- 4. Show completed rentals with customer and bike details (multiple JOINs).
SELECT r.rental_id, u.full_name, b.qr_code, r.start_time, r.end_time, r.cost_eur
FROM rentals AS r
JOIN users AS u ON u.user_id = r.user_id
JOIN bikes AS b ON b.bike_id = r.bike_id
WHERE r.end_time IS NOT NULL
ORDER BY r.start_time;

-- 5. Count bikes by city and status.
SELECT c.city_name, b.status, COUNT(*) AS bike_count
FROM bikes AS b
JOIN cities AS c ON c.city_id = b.city_id
GROUP BY c.city_name, b.status
ORDER BY c.city_name, b.status;

-- 6. Calculate completed rental revenue by city of the starting point.
SELECT c.city_name, COUNT(r.rental_id) AS completed_rentals,
       COALESCE(SUM(r.cost_eur), 0) AS revenue_eur
FROM rentals AS r
JOIN rental_points AS rp ON rp.point_id = r.start_point_id
JOIN cities AS c ON c.city_id = rp.city_id
WHERE r.end_time IS NOT NULL
GROUP BY c.city_name
ORDER BY revenue_eur DESC;

-- 7. Find customers whose total completed rental spending is above EUR 3.
SELECT u.user_id, u.full_name, SUM(r.cost_eur) AS total_spent_eur
FROM users AS u
JOIN rentals AS r ON r.user_id = u.user_id
WHERE r.end_time IS NOT NULL
GROUP BY u.user_id, u.full_name
HAVING SUM(r.cost_eur) > 3
ORDER BY total_spent_eur DESC;

-- 8. Show active rentals (not yet ended).
SELECT r.rental_id, u.full_name, b.qr_code, r.start_time,
       TIMESTAMPDIFF(MINUTE, r.start_time, NOW()) AS elapsed_minutes
FROM rentals AS r
JOIN users AS u ON u.user_id = r.user_id
JOIN bikes AS b ON b.bike_id = r.bike_id
WHERE r.end_time IS NULL
ORDER BY r.start_time;

-- 9. Find bikes with low battery that need charging or attention.
SELECT bike_id, qr_code, status, battery_percent
FROM bikes
WHERE battery_percent < 20
ORDER BY battery_percent;

-- 10. Subquery: customers who have made at least one rental.
SELECT user_id, full_name
FROM users
WHERE user_id IN (SELECT DISTINCT user_id FROM rentals)
ORDER BY full_name;

-- 11. LEFT JOIN: show every city, including cities with zero bikes if any.
SELECT c.city_name, COUNT(b.bike_id) AS total_bikes
FROM cities AS c
LEFT JOIN bikes AS b ON b.city_id = c.city_id
GROUP BY c.city_id, c.city_name
ORDER BY c.city_name;

-- 12. View: reusable report of completed rentals.
CREATE OR REPLACE VIEW completed_rental_report AS
SELECT r.rental_id, u.full_name, b.qr_code,
       start_city.city_name AS start_city,
       end_city.city_name AS end_city,
       r.start_time, r.end_time, r.cost_eur
FROM rentals r
JOIN users u ON u.user_id = r.user_id
JOIN bikes b ON b.bike_id = r.bike_id
LEFT JOIN rental_points sp ON sp.point_id = r.start_point_id
LEFT JOIN cities start_city ON start_city.city_id = sp.city_id
LEFT JOIN rental_points ep ON ep.point_id = r.end_point_id
LEFT JOIN cities end_city ON end_city.city_id = ep.city_id
WHERE r.end_time IS NOT NULL;

-- Display the view.
SELECT * FROM completed_rental_report ORDER BY start_time;

-- 13. Data quality check: bikes whose QR prefix does not match their assigned city.
-- This is a diagnostic only; the supplied dataset includes at least one suspicious record.
SELECT b.bike_id, b.qr_code, c.city_name
FROM bikes b
JOIN cities c ON c.city_id = b.city_id
WHERE (b.qr_code LIKE 'RIG-%' AND c.city_name <> 'Rīga')
   OR (b.qr_code LIKE 'CES-%' AND c.city_name <> 'Cēsis')
   OR (b.qr_code LIKE 'LIE-%' AND c.city_name <> 'Liepāja')
   OR (b.qr_code LIKE 'JEL-%' AND c.city_name <> 'Jelgava');

-- 14. Demonstrate INSERT / UPDATE / DELETE safely inside a transaction.
-- The ROLLBACK means the example changes will not remain in the database.
BEGIN;
INSERT INTO users (user_id, full_name, phone, balance)
VALUES (999, 'Demo Customer', '+37120000000', 10.00);
UPDATE users SET balance = balance + 5.00 WHERE user_id = 999;
SELECT * FROM users WHERE user_id = 999;
DELETE FROM users WHERE user_id = 999;
ROLLBACK;

-- 15. Final summary counts.
SELECT
  (SELECT COUNT(*) FROM users) AS customers,
  (SELECT COUNT(*) FROM cities) AS cities,
  (SELECT COUNT(*) FROM rental_points) AS rental_points,
  (SELECT COUNT(*) FROM bikes) AS bikes,
  (SELECT COUNT(*) FROM rentals) AS rentals,
  (SELECT COUNT(*) FROM backup_bikes) AS backup_bikes,
  (SELECT COUNT(*) FROM backup_rentals) AS backup_rentals;
