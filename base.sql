DROP DATABASE IF EXISTS csWeatherBaseproj;
CREATE DATABASE csWeatherBaseproj;
USE csWeatherBaseproj;

CREATE TABLE location (
  county_name varchar(50) NOT NULL,
  state varchar(50) NOT NULL,
  area_name varchar(50) NOT NULL,
  PRIMARY KEY (county_name, state)
); 

CREATE TABLE at (
  record_date TIMESTAMP NOT NULL,
  PRIMARY KEY (record_date)
);

CREATE TABLE uv_index_status (
  located_county varchar(50) NOT NULL,
  located_state varchar(50) NOT NULL,
  dated TIMESTAMP NOT NULL,
  uv_index TINYINT,
  CHECK (uv_index >= 0)
);
ALTER TABLE uv_index_status ADD CONSTRAINT uv_relat_loc FOREIGN KEY (located_county, located_state) REFERENCES location(county_name, state);
ALTER TABLE uv_index_status ADD CONSTRAINT uv_relat_dat FOREIGN KEY (dated) REFERENCES at(record_date);

CREATE TABLE pressure_status (
  located_county varchar(50) NOT NULL,
  located_state varchar(50) NOT NULL,
  dated TIMESTAMP NOT NULL,
  pressure FLOAT,
  CHECK (pressure >= 0)
);
ALTER TABLE pressure_status ADD CONSTRAINT press_relat_loc FOREIGN KEY (located_county, located_state) REFERENCES location(county_name, state);
ALTER TABLE pressure_status ADD CONSTRAINT press_relat_dat FOREIGN KEY (dated) REFERENCES at(record_date);

CREATE TABLE sky_cover_status (
  located_county varchar(50) NOT NULl,
  located_state varchar(50) NOT NULl,
  dated TIMESTAMP NOT NULL,
  sky_cover FLOAT,
  CHECK (sky_cover BETWEEN 0 AND 1)
);
ALTER TABLE sky_cover_status ADD CONSTRAINT sky_relat_loc FOREIGN KEY (located_county, located_state) REFERENCES location(county_name, state);
ALTER TABLE sky_cover_status ADD CONSTRAINT sky_relat_dat FOREIGN KEY (dated) REFERENCES at(record_date);

CREATE TABLE wind_status (
  located_county varchar(50) NOT NULl,
  located_state varchar(50) NOT NULl,
  dated TIMESTAMP NOT NULL,
  wind_direction FLOAT, 
  wind_speed FLOAT,
  CHECK (wind_direction BETWEEN 0 and 360),
  CHECK (wind_speed >= 0)
);
ALTER TABLE wind_status ADD CONSTRAINT wind_relat_loc FOREIGN KEY (located_county, located_state) REFERENCES location(county_name, state);
ALTER TABLE wind_status ADD CONSTRAINT wind_relat_dat FOREIGN KEY (dated) REFERENCES at(record_date);

CREATE TABLE temperature_status (
  located_county varchar(50) NOT NULl,
  located_state varchar(50) NOT NULl,
  dated TIMESTAMP NOT NULL,
  humidity FLOAT, 
  temperature FLOAT, 
  heat_index FLOAT, 
  dew_point FLOAT,
  CHECK (humidity BETWEEN 0 AND 1)
);
ALTER TABLE temperature_status ADD CONSTRAINT temper_relat_loc FOREIGN KEY (located_county, located_state) REFERENCES location(county_name, state);
ALTER TABLE temperature_status ADD CONSTRAINT temper_relat_dat FOREIGN KEY (dated) REFERENCES at(record_date);

CREATE TABLE precipitation_status (
  located_county varchar(50) NOT NULl,
  located_state varchar(50) NOT NULl,
  dated TIMESTAMP NOT NULL,
  rain_chance FLOAT, 
  rain_inches FLOAT,  
  snow_chance FLOAT, 
  snow_inches FLOAT, 
  has_thunder BOOLEAN,
  CHECK (rain_chance BETWEEN 0 AND 1),
  CHECK (rain_inches >= 0),
  CHECK (snow_chance BETWEEN 0 AND 1),
  CHECK (snow_inches >= 0)
);

ALTER TABLE precipitation_status ADD CONSTRAINT precip_relat_loc FOREIGN KEY (located_county, located_state) REFERENCES location(county_name, state);
ALTER TABLE precipitation_status ADD CONSTRAINT precip_relat_dat FOREIGN KEY (dated) REFERENCES at(record_date);

CREATE TABLE warning_status (
  located_county varchar(50) NOT NULL,
  located_state varchar(50) NOT NULl,
  dated TIMESTAMP NOT NULL,
  warning_name TEXT, 
  warning_end_time TIMESTAMP,
  CHECK (warning_name != NULL)
);
ALTER TABLE warning_status ADD CONSTRAINT warn_relat_loc FOREIGN KEY (located_county, located_state) REFERENCES location(county_name, state);
ALTER TABLE warning_status ADD CONSTRAINT warn_relat_dat FOREIGN KEY (dated) REFERENCES at(record_date);

INSERT INTO location
VALUES
  ("Cook", "Illinois", "Midwest"),
  ("Will", "Illinois", "Midwest"),
  ("DuPage", "Illinois", "Midwest");

INSERT INTO at
VALUES
  ('2012-11-06 22:33:45'),
  ('2012-11-06 23:43:45'),
  ('2012-11-06 23:58:22'),
  ('2012-11-07 00:12:21'),
  ('2012-11-07 00:30:56'),
  ('2025-06-23 23:33:45'),
  ('2025-06-23 23:43:45'),
  ('2032-11-06 22:33:45'),
  ('2032-11-06 23:43:45'),
  ('2032-11-06 23:58:22'),
  ('2032-11-07 00:12:21');
    
INSERT INTO uv_index_status
VALUES 
  ("Cook", "Illinois", '2012-11-06 22:33:45', 6),
  ("Cook", "Illinois", '2012-11-06 23:43:45', 4),
  ("Cook", "Illinois", '2012-11-06 23:58:22', 3),
  ("Cook", "Illinois", '2012-11-07 00:12:21', 5),
  ("Cook", "Illinois", '2012-11-07 00:30:56', 4),
  ("Will", "Illinois", '2012-11-06 22:33:45', 5),
  ("Will", "Illinois", '2012-11-06 23:43:45', 6),
  ("Will", "Illinois", '2012-11-06 23:58:22', 4),
  ("Will", "Illinois", '2012-11-07 00:12:21', 7),
  ("Will", "Illinois", '2012-11-07 00:30:56', 5),
  ("DuPage", "Illinois", '2012-11-06 22:33:45', 4),
  ("DuPage", "Illinois", '2012-11-06 23:43:45', 7),
  ("DuPage", "Illinois", '2012-11-06 23:58:22', 3),
  ("DuPage", "Illinois", '2012-11-07 00:12:21', 5),
  ("DuPage", "Illinois", '2012-11-07 00:30:56', 7),
  ("Cook", "Illinois", '2032-11-06 22:33:45', 6),
  ("Cook", "Illinois", '2032-11-06 23:43:45', 4),
  ("Cook", "Illinois", '2032-11-06 23:58:22', 3),
  ("Cook", "Illinois", '2032-11-07 00:12:21', 5);
  
INSERT INTO pressure_status
VALUES
  ("Cook", "Illinois", '2012-11-06 22:33:45', 1023),
  ("Cook", "Illinois", '2012-11-06 23:43:45', 1028),
  ("Cook", "Illinois", '2012-11-06 23:58:22', 1025),
  ("Cook", "Illinois", '2012-11-07 00:12:21', 1019),
  ("Cook", "Illinois", '2012-11-07 00:30:56', 1020),
  ("Will", "Illinois", '2012-11-06 22:33:45', 1022),
  ("Will", "Illinois", '2012-11-06 23:43:45', 1025),
  ("Will", "Illinois", '2012-11-06 23:58:22', 1030),
  ("Will", "Illinois", '2012-11-07 00:12:21', 1029),
  ("Will", "Illinois", '2012-11-07 00:30:56', 1024),
  ("DuPage", "Illinois", '2012-11-06 22:33:45', 1026),
  ("DuPage", "Illinois", '2012-11-06 23:43:45', 1024),
  ("DuPage", "Illinois", '2012-11-06 23:58:22', 1022),
  ("DuPage", "Illinois", '2012-11-07 00:12:21', 1021),
  ("DuPage", "Illinois", '2012-11-07 00:30:56', 1020),
  ("Cook", "Illinois", '2032-11-06 22:33:45', 1034);  

INSERT INTO sky_cover_status 
VALUES 
  ("Cook", "Illinois", '2012-11-06 22:33:45', 0.55),
  ("Cook", "Illinois", '2012-11-06 23:43:45', 0.58),
  ("Cook", "Illinois", '2012-11-06 23:58:22', 0.61),
  ("Cook", "Illinois", '2012-11-07 00:12:21', 0.65),
  ("Cook", "Illinois", '2012-11-07 00:30:56', 0.63),
  ("Will", "Illinois", '2012-11-06 22:33:45', 0.60),
  ("Will", "Illinois", '2012-11-06 23:43:45', 0.76),
  ("Will", "Illinois", '2012-11-06 23:58:22', 0.79),
  ("Will", "Illinois", '2012-11-07 00:12:21', 0.80),
  ("Will", "Illinois", '2012-11-07 00:30:56', 0.61),
  ("DuPage", "Illinois", '2012-11-06 22:33:45', 0.60),
  ("DuPage", "Illinois", '2012-11-06 23:43:45', 0.64),
  ("DuPage", "Illinois", '2012-11-06 23:58:22', 0.67),
  ("DuPage", "Illinois", '2012-11-07 00:12:21', 0.49),
  ("DuPage", "Illinois", '2012-11-07 00:30:56', 0.51),
  ("Cook", "Illinois", '2032-11-06 22:33:45', 0.12);

INSERT INTO wind_status
VALUES
  ("Cook", "Illinois", '2012-11-06 22:33:45', 271, 0.9),
  ("Cook", "Illinois", '2012-11-06 23:43:45', 279, 0.7),
  ("Cook", "Illinois", '2012-11-06 23:58:22', 290, 0.8),
  ("Cook", "Illinois", '2012-11-07 00:12:21', 250, 0.6),
  ("Cook", "Illinois", '2012-11-07 00:30:56', 241, 0.5),
  ("Will", "Illinois", '2012-11-06 22:33:45', 260, 1.5),
  ("Will", "Illinois", '2012-11-06 23:43:45', 265, 1.8),
  ("Will", "Illinois", '2012-11-06 23:58:22', 271, 1.6),
  ("Will", "Illinois", '2012-11-07 00:12:21', 259, 1.9),
  ("Will", "Illinois", '2012-11-07 00:30:56', 240, 1.9),
  ("DuPage", "Illinois", '2012-11-06 22:33:45', 258, 1.8),
  ("DuPage", "Illinois", '2012-11-06 23:43:45', 260, 0.9),
  ("DuPage", "Illinois", '2012-11-06 23:58:22', 231, 0.6),
  ("DuPage", "Illinois", '2012-11-07 00:12:21', 245, 0.8),
  ("DuPage", "Illinois", '2012-11-07 00:30:56', 240, 0.4),
  ("Cook", "Illinois", '2032-11-06 22:33:45', 122, 8.9);
  
INSERT INTO temperature_status
VALUES
  ("Cook", "Illinois", '2012-11-06 22:33:45', 0.45, 48, 43, 37),
  ("Cook", "Illinois", '2012-11-06 23:43:45', 0.47, 46, 40, 38),
  ("Cook", "Illinois", '2012-11-06 23:58:22', 0.44, 51, 42, 39),
  ("Cook", "Illinois", '2012-11-07 00:12:21', 0.4, 49, 40, 32),
  ("Cook", "Illinois", '2012-11-07 00:30:56', 0.43, 48, 43, 39),
  ("Will", "Illinois", '2012-11-06 22:33:45', 0.44, 44, 43, 37),
  ("Will", "Illinois", '2012-11-06 23:43:45', 0.46, 46, 46, 36),
  ("Will", "Illinois", '2012-11-06 23:58:22', 0.41, 41, 42, 34),
  ("Will", "Illinois", '2012-11-07 00:12:21', 0.45, 45, 42, 38),
  ("Will", "Illinois", '2012-11-07 00:30:56', 0.39, 39, 46, 40),
  ("DuPage", "Illinois", '2012-11-06 22:33:45', 0.48, 50, 41, 30),
  ("DuPage", "Illinois", '2012-11-06 23:43:45', 0.47, 49, 38, 35),
  ("DuPage", "Illinois", '2012-11-06 23:58:22', 0.45, 45, 37, 36),
  ("DuPage", "Illinois", '2012-11-07 00:12:21', 0.40, 44, 43, 33),
  ("DuPage", "Illinois", '2012-11-07 00:30:56', 0.38, 42, 42, 37),
  ("Will", "Illinois", '2025-06-23 23:33:45', 0.76, 90, 96, 75),
  ("Will", "Illinois", '2025-06-23 23:43:45', 0.72, 88, 95, 74),
  ("Cook", "Illinois", '2032-11-06 22:33:45', 0.11, 114, 108, 58),
  ("Cook", "Illinois", '2032-11-06 23:43:45', 0.11, 11, 6, 4);

INSERT INTO precipitation_status 
VALUES
  ("Cook", "Illinois", '2012-11-06 22:33:45', 0.05, 48, 0.43, 37, 0),
  ("Cook", "Illinois", '2012-11-06 23:43:45', 0.07, 46, 0.4, 38, 0),
  ("Cook", "Illinois", '2012-11-06 23:58:22', 0.04, 51, 0.42, 39, 0),
  ("Cook", "Illinois", '2012-11-07 00:12:21', 0.0, 49, 0.4, 32, 0),
  ("Cook", "Illinois", '2012-11-07 00:30:56', 0.03, 48, 0.43, 39, 1),
  ("Will", "Illinois", '2012-11-06 22:33:45', 0.04, 44,0.43, 37, 0),
  ("Will", "Illinois", '2012-11-06 23:43:45', 0.06, 46, 0.46, 36, 0),
  ("Will", "Illinois", '2012-11-06 23:58:22', 0.01, 41, 0.42, 34, 0),
  ("Will", "Illinois", '2012-11-07 00:12:21', 0.05, 45, 0.42, 38, 0),
  ("Will", "Illinois", '2012-11-07 00:30:56', 0.09, 39, 0.46, 40, 1),
  ("DuPage", "Illinois", '2012-11-06 22:33:45', 0.08, 50, 0.41, 30, 0),
  ("DuPage", "Illinois", '2012-11-06 23:43:45', 0.07, 49, 0.38, 35, 0),
  ("DuPage", "Illinois", '2012-11-06 23:58:22', 0.05, 45, 0.37, 36, 0),
  ("DuPage", "Illinois", '2012-11-07 00:12:21', 0.0, 44, 0.43, 33, 0),
  ("DuPage", "Illinois", '2012-11-07 00:30:56', 0.08, 42, 0.42, 37, 1),
  ("Cook", "Illinois", '2032-11-06 22:33:45', 0.02, 21, 0.00, 0, 0);

INSERT INTO warning_status
VALUES
  ("Cook", "Illinois", '2012-11-06 22:33:45', 'Torando Warning', '2012-11-07 00:50:00'),
  ("Cook", "Illinois", '2012-11-06 23:43:45', 'Dust Warning', '2012-11-07 01:50:00'),
  ("Cook", "Illinois", '2012-11-06 23:58:22', 'Severe Flood Warning', '2012-11-09 23:00:00'),
  ("Cook", "Illinois", '2012-11-07 00:12:21', 'Test Warning', '2012-12-31 23:59:59'),
  ("Cook", "Illinois", '2012-11-07 00:30:56', 'Heat Advisory', '2012-12-31 00:30:57'),
  ("Will", "Illinois", '2012-11-06 22:33:45', 'Torando Warning', '2012-11-07 00:50:00'),
  ("Will", "Illinois", '2012-11-06 23:43:45', 'Dust Warning', '2012-11-07 01:50:00'),
  ("Will", "Illinois", '2012-11-06 23:58:22', 'Flood Warning', '2012-11-09 23:00:00'),
  ("Will", "Illinois", '2012-11-07 00:12:21', 'Test Warning', '2012-12-31 23:59:59'),
  ("Will", "Illinois", '2012-11-07 00:30:56', 'Heat Advisory', '2012-12-31 00:30:57'),
  ("DuPage", "Illinois", '2012-11-06 22:33:45', 'Torando Warning', '2012-11-07 00:50:00'),
  ("DuPage", "Illinois", '2012-11-06 23:43:45', 'Dust Warning', '2012-11-07 01:50:00'),
  ("DuPage", "Illinois", '2012-11-06 23:58:22', 'Flood Warning', '2012-11-09 23:00:00'),
  ("DuPage", "Illinois", '2012-11-07 00:12:21', 'Test Warning', '2012-12-31 23:59:59'),
  ("DuPage", "Illinois", '2012-11-07 00:30:56', 'Heat Advisory', '2012-12-31 00:30:57');
