-- Farm-to-Market Loss Intelligence (Nigeria)
-- Run this while connected to the database farm_to_market
-- (create it first: CREATE DATABASE farm_to_market;)

DROP TABLE IF EXISTS fuel_prices, prices, fao_loss_records, aphlis_stage_losses,
                     aphlis_state_losses, production, markets, states CASCADE;

CREATE TABLE states (
    state  VARCHAR(30) PRIMARY KEY,
    zone   VARCHAR(20) NOT NULL
);

CREATE TABLE markets (
    market_id  INT PRIMARY KEY,
    market     VARCHAR(60) NOT NULL,
    state      VARCHAR(30) NOT NULL REFERENCES states(state),
    lga        VARCHAR(40),
    latitude   NUMERIC(6,2),
    longitude  NUMERIC(6,2),
    zone       VARCHAR(20)
);

CREATE TABLE production (
    crop          VARCHAR(20) NOT NULL,
    year          INT NOT NULL,
    production_t  NUMERIC(14,2) NOT NULL,
    flag_code     CHAR(1),
    data_flag     VARCHAR(60),
    PRIMARY KEY (crop, year)
);

CREATE TABLE aphlis_state_losses (
    state           VARCHAR(30) NOT NULL REFERENCES states(state),
    crop            VARCHAR(20) NOT NULL,
    year            INT NOT NULL,
    loss_t          NUMERIC(14,2) NOT NULL,
    zero_loss_flag  BOOLEAN,
    PRIMARY KEY (state, crop, year)
);

CREATE TABLE aphlis_stage_losses (
    crop                 VARCHAR(20) NOT NULL,
    stage                VARCHAR(40) NOT NULL,
    loss_pct             NUMERIC(8,4),          -- NULL = stage not applicable
    stage_order          INT NOT NULL,
    stage_note           VARCHAR(80),
    crop_total_loss_pct  NUMERIC(6,2),
    PRIMARY KEY (crop, stage)
);

CREATE TABLE fao_loss_records (
    record_id          INT PRIMARY KEY,
    commodity          VARCHAR(20) NOT NULL,
    year               INT,
    loss_pct           NUMERIC(8,3),
    activity           TEXT,
    food_supply_stage  VARCHAR(40),
    evidence_type      VARCHAR(40),
    method             VARCHAR(40),
    region             TEXT,
    treatment          TEXT,
    cause_of_loss      TEXT,
    has_cause          BOOLEAN,
    sample_size        TEXT,
    reference          TEXT,
    url                TEXT
);

CREATE TABLE prices (
    price_id            INT PRIMARY KEY,
    date                DATE NOT NULL,
    year                INT,
    month               INT,
    state               VARCHAR(30) NOT NULL REFERENCES states(state),
    market_id           INT NOT NULL REFERENCES markets(market_id),
    crop                VARCHAR(20) NOT NULL,
    variety             VARCHAR(20),
    price_type          VARCHAR(12),
    unit_recorded       VARCHAR(10),
    kg_per_unit         NUMERIC(6,1),
    price_ngn_recorded  NUMERIC(12,2),
    price_ngn_per_kg    NUMERIC(12,2),
    price_usd_per_kg    NUMERIC(10,4),
    price_flag          VARCHAR(20),
    unit_check          VARCHAR(80)
);

CREATE TABLE fuel_prices (
    fuel_price_id        INT PRIMARY KEY,
    date                 DATE NOT NULL,
    year                 INT,
    month                INT,
    state                VARCHAR(30) NOT NULL REFERENCES states(state),
    market_id            INT NOT NULL REFERENCES markets(market_id),
    fuel_type            VARCHAR(10),
    price_ngn_per_litre  NUMERIC(10,2),
    price_usd_per_litre  NUMERIC(10,4),
    price_flag           VARCHAR(20)
);
