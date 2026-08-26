/* CREATE INDEXES (quick searching for popular-to-search columns) */

CREATE INDEX uv_relation ON uv_index_status(located_county, located_state, dated);
CREATE INDEX press_relation ON pressure_status(located_county, located_state, dated);
CREATE INDEX sky_relation ON sky_cover_status(located_county, located_state, dated);
CREATE INDEX wind_relation ON wind_status(located_county, located_state, dated);
CREATE INDEX temper_relation ON temperature_status(located_county, located_state, dated);
CREATE INDEX precip_relation ON precipitation_status(located_county, located_state, dated);
CREATE INDEX warn_relation ON warning_status(located_county, located_state, dated);

/* CREATE VIEWS (how people will see the data) */

CREATE VIEW weather_in_county_simple as
  SELECT l.county_name, 
          l.state, 
          d.record_date, 
          u.uv_index, 
          s.sky_cover,
          w.wind_speed,
          w.wind_direction, 
          t.temperature, 
          t.heat_index, 
          t.humidity,
          p.rain_chance,
          p.rain_inches,
          p.snow_chance,
          p.snow_inches,
          p.has_thunder
  FROM location l, at d, uv_index_status u, sky_cover_status s, wind_status w, temperature_status t, precipitation_status p
  WHERE l.county_name = u.located_county AND l.state = u.located_state AND d.record_date = u.dated AND
         l.county_name = s.located_county AND l.state = s.located_state AND d.record_date = s.dated AND
         l.county_name = w.located_county AND l.state = w.located_state AND d.record_date = w.dated AND
         l.county_name = t.located_county AND l.state = t.located_state AND d.record_date = t.dated AND
         l.county_name = p.located_county AND l.state = p.located_state AND d.record_date = p.dated;

SELECT * FROM weather_in_county_simple WHERE county_name='Will';

CREATE VIEW weather_in_county_full as
  SELECT l.county_name, 
          l.state,
          l.area_name, 
          d.record_date, 
          u.uv_index,
          b.pressure, 
          s.sky_cover,
          w.wind_speed,
          w.wind_direction, 
          t.temperature, 
          t.heat_index, 
          t.humidity,
          t.dew_point,
          p.rain_chance,
          p.rain_inches,
          p.snow_chance,
          p.snow_inches,
          p.has_thunder
  FROM location l, at d, uv_index_status u, pressure_status b, sky_cover_status s, wind_status w, temperature_status t, precipitation_status p
  WHERE l.county_name = u.located_county AND l.state = u.located_state AND d.record_date = u.dated AND
         l.county_name = b.located_county AND l.state = b.located_state AND d.record_date = b.dated AND
         l.county_name = s.located_county AND l.state = s.located_state AND d.record_date = s.dated AND
         l.county_name = w.located_county AND l.state = w.located_state AND d.record_date = w.dated AND
         l.county_name = t.located_county AND l.state = t.located_state AND d.record_date = t.dated AND
         l.county_name = p.located_county AND l.state = p.located_state AND d.record_date = p.dated;
       
SELECT * FROM weather_in_county_full WHERE county_name='DuPage';

CREATE VIEW county_warnings as
  SELECT l.county_name, l.state, w.warning_name, w.warning_end_time
  FROM location l, warning_status w
  WHERE l.county_name = w.located_county;

SELECT * FROM county_warnings WHERE county_name='Cook';

/* CREATE TEMP TABLES (queries that may change a lot) */

CREATE TEMPORARY TABLE county_forecast(
  SELECT l.county_name, 
          l.state,
          l.area_name, 
          d.record_date, 
          u.uv_index,
          b.pressure, 
          s.sky_cover,
          w.wind_speed,
          w.wind_direction, 
          t.temperature, 
          t.heat_index, 
          t.humidity,
          t.dew_point,
          p.rain_chance,
          p.rain_inches,
          p.snow_chance,
          p.snow_inches,
          p.has_thunder
  FROM location l, at d, uv_index_status u, pressure_status b, sky_cover_status s, wind_status w, temperature_status t, precipitation_status p
  WHERE l.county_name = u.located_county AND l.state = u.located_state AND d.record_date = u.dated AND
         l.county_name = b.located_county AND l.state = b.located_state AND d.record_date = b.dated AND
         l.county_name = s.located_county AND l.state = s.located_state AND d.record_date = s.dated AND
         l.county_name = w.located_county AND l.state = w.located_state AND d.record_date = w.dated AND
         l.county_name = t.located_county AND l.state = t.located_state AND d.record_date = t.dated AND
         l.county_name = p.located_county AND l.state = p.located_state AND d.record_date = p.dated AND
         d.record_date > CURRENT_TIMESTAMP()
);

SELECT * FROM county_forecast;

DROP TEMPORARY TABLE county_forecast;

/* CREATE STORED PROCEDURES (common functions for the data) */
DELIMITER //
CREATE PROCEDURE avg_temp_day_county(IN county_name_input varchar(50), IN state_input varchar(50))
BEGIN
  DECLARE day_temp_avg FLOAT;
  SELECT AVG(t.temperature) INTO day_temp_avg 
  FROM location l, at d, temperature_status t
  WHERE l.county_name = t.located_county AND l.state = t.located_state AND d.record_date = t.dated AND 
        l.county_name = county_name_input AND l.state = state_input AND 
        (d.record_date BETWEEN CURRENT_TIMESTAMP() AND CURRENT_TIMESTAMP()+1000000);
    
  SELECT IFNULL(CONCAT('24-hour temperature average in ', county_name_input, ', ', state_input, ': ', day_temp_avg), 
                CONCAT('No temperatures forecasted in the next 24 hours in ', county_name_input, ', ', state_input)) AS result;
END;
// 
DELIMITER ;
/*DROP PROCEDURE avg_temp_day_county;*/
CALL avg_temp_day_county('Will', 'Illinois');

DELIMITER //
CREATE PROCEDURE max_temp_day_county(IN county_name_input varchar(50), IN state_input varchar(50))
BEGIN
  DECLARE day_temp_max FLOAT;
  SELECT MAX(t.temperature) INTO day_temp_max
  FROM location l, at d, temperature_status t
  WHERE l.county_name = t.located_county AND l.state = t.located_state AND d.record_date = t.dated AND 
        l.county_name = county_name_input AND l.state = state_input
        AND (d.record_date BETWEEN CURRENT_TIMESTAMP() AND CURRENT_TIMESTAMP()+1000000);
    
  SELECT IFNULL(CONCAT('24-hour temperature max in ', county_name_input, ', ', state_input, ': ', day_temp_max),
                CONCAT('No temperatures forecasted in the next 24 hours in ', county_name_input, ', ', state_input)) AS result;
END;
// 
DELIMITER ;
/*DROP PROCEDURE max_temp_day_county;*/
CALL max_temp_day_county('Will', 'Illinois');


/*DROP PROCEDURE avg_temp_day_county;*/

/* CREATE FUNCTIONS (functions for the person to analyze the data) */

DELIMITER //
DROP FUNCTION IF EXISTS is_freezing_day; 
CREATE FUNCTION is_freezing_day(day TIMESTAMP, county_name_input varchar(50), state_input varchar(50)) returns BOOLEAN
  DETERMINISTIC
 
BEGIN
  DECLARE temp FLOAT;
  SELECT t.temperature INTO temp
  FROM location l, at d, temperature_status t
  WHERE l.county_name = t.located_county AND l.state = t.located_state AND d.record_date = t.dated
        AND l.county_name = county_name_input AND l.state = state_input 
        AND day BETWEEN CURRENT_TIMESTAMP() AND DATE_ADD(CURRENT_TIMESTAMP(), INTERVAL 1 DAY);
  
  RETURN temp/*(temp < 32)*/;
END;

// 
DELIMITER ;

SELECT is_freezing_day('2032-11-06 23:43:40', 'DuPage', 'Illinois') FROM temperature_status;
SELECT is_freezing_day('2032-11-06 23:43:40', 'Cook', 'Illinois') FROM temperature_status;
/*DROP FUNCTION is_freezing;*/

/* CREATE TRIGGERS (changes in one table update another) */

DELIMITER //
CREATE TRIGGER remove_warning
AFTER INSERT ON temperature_status
FOR EACH ROW

BEGIN
  DELETE FROM warning_status
  WHERE warning_end_time < CURRENT_TIMESTAMP();
END;
// 
DELIMITER ;

DELIMITER //
CREATE TRIGGER send_warning_heat
AFTER INSERT ON temperature_status
FOR EACH ROW
BEGIN
  IF NEW.temperature > 85 THEN
    INSERT INTO warning_status (located_county, located_state, dated, warning_name, warning_end_time)
    VALUES 
      (NEW.located_county, NEW.located_state, NEW.dated, 'Heat Advisory', DATE_ADD(NEW.dated, INTERVAL 1 HOUR)
    );
  END IF;
END;
//
DELIMITER ;

DELIMITER //
CREATE TRIGGER send_warning_cold
AFTER INSERT ON temperature_status
FOR EACH ROW
BEGIN
  IF NEW.temperature < 15 THEN
    INSERT INTO warning_status (located_county, located_state, dated, warning_name, warning_end_time)
    VALUES 
      (NEW.located_county, NEW.located_state, NEW.dated, 'Cold Advisory', DATE_ADD(NEW.dated, INTERVAL 1 HOUR)
    );
  END IF;
END;
//
DELIMITER ;

SELECT * FROM warning_status;
INSERT INTO temperature_status VALUES 
  ('Will', 'Illinois', '2032-11-06 22:33:45', 0.72, 92, 98, 75),
  ('DuPage', 'Illinois', '2025-06-23 23:43:45', 0.01, 11, 11, 2);
SELECT * FROM warning_status;

