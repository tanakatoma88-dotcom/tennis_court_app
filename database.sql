-- database.sql

CREATE DATABASE IF NOT EXISTS tennis_court_app;
USE tennis_court_app;

CREATE TABLE players (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    seed INT NOT NULL UNIQUE
);

CREATE TABLE courts (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    venue VARCHAR(255) NOT NULL
);

CREATE TABLE matches (
    id INT AUTO_INCREMENT PRIMARY KEY,
    player1_name VARCHAR(255) NOT NULL,
    player2_name VARCHAR(255) NOT NULL,
    round_name VARCHAR(100) NOT NULL,
    court_name VARCHAR(255) NOT NULL,
    match_time DATETIME NOT NULL
);

-- Optional: Clean up tables for a fresh start
-- TRUNCATE TABLE players;
-- TRUNCATE TABLE courts;
-- TRUNCATE TABLE matches;
