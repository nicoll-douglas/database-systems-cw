-- ----------------------------------------------------
-- Part 1: Schema
-- Target DBMS: MySQL
-- ----------------------------------------------------

/*
Represents a COP country, tracking:
    - Disadvantaged index, representing their level of disadvantage.
    - Vulnerability index, representing their level of vulnerability to climate impacts.
    - Whether they are a UNFCCC party or not.
*/
CREATE TABLE COUNTRY (
    country_code        VARCHAR(2)   NOT NULL,
    country_name        VARCHAR(255) NOT NULL,
    region              VARCHAR(255) NOT NULL,
    vulnerability_index DECIMAL(5,2) NOT NULL,
    disadvantaged_index DECIMAL(5,2) NOT NULL,
    is_unfccc_party     CHAR(1)      NOT NULL,
    CONSTRAINT pk_country       PRIMARY KEY (country_code),
    CONSTRAINT chk_vuln_index   CHECK (vulnerability_index BETWEEN 0.00 AND 100.00),
    CONSTRAINT chk_disadv_index CHECK (disadvantaged_index BETWEEN 0.00 AND 100.00),
    CONSTRAINT chk_unfccc_party CHECK (is_unfccc_party IN ('Y', 'N'))
);


/*
Represents a COP event, tracking:
    - COP number.
    - Host city and country.
    - Focus theme.
    - Event dates.
*/
CREATE TABLE COP_EVENT (
    event_id     INT          NOT NULL,
    cop_number   INT          NOT NULL,
    host_city    VARCHAR(255) NOT NULL,
    country_code VARCHAR(2)   NOT NULL,
    focus_theme  VARCHAR(255) NOT NULL,
    start_date   DATE         NOT NULL,
    end_date     DATE         NOT NULL,
    CONSTRAINT pk_cop_event     PRIMARY KEY (event_id),
    CONSTRAINT uq_cop_number    UNIQUE (cop_number),
    CONSTRAINT fk_event_country FOREIGN KEY (country_code) REFERENCES COUNTRY (country_code),
    CONSTRAINT chk_event_dates  CHECK (end_date >= start_date)
);


/*
Represents a climate issue, tracking:
    - Name and category.
    - Priority level (urgency) on a scale of 1 to 5.
    - COP event the issue was introduced at.
*/
CREATE TABLE CLIMATE_ISSUE (
    issue_id            INT          NOT NULL,
    issue_name          VARCHAR(255) NOT NULL,
    category            VARCHAR(255) NOT NULL,
    priority_level      INT          NOT NULL,
    introduced_event_id INT,
    CONSTRAINT pk_climate_issue   PRIMARY KEY (issue_id),
    CONSTRAINT uq_issue_name      UNIQUE (issue_name),
    CONSTRAINT fk_issue_event     FOREIGN KEY (introduced_event_id) REFERENCES COP_EVENT (event_id),
    CONSTRAINT chk_priority_level CHECK (priority_level BETWEEN 1 AND 5)
);

/*
A generalised relation, representing climate action against a particular climate issue, tracking:
    - The country taking the action.
    - Climate issue the action pertains to.
    - Action name.
    - Action type (the defining attribute for specialisation).
    - Budget in millions of USD for the climate action.
    - Start date of the climate action.
    - Resilience gain (%), representing how much the climate action improves local resilience.
*/
CREATE TABLE CLIMATE_ACTION (
    action_id       INT           NOT NULL,
    country_code    VARCHAR(2)    NOT NULL,
    issue_id        INT           NOT NULL,
    action_title    VARCHAR(120)  NOT NULL,
    action_type     VARCHAR(20)   NOT NULL,
    budget_usd_m    DECIMAL(10,2) NOT NULL,
    start_date      DATE          NOT NULL,
    resilience_gain DECIMAL(5,2)  NOT NULL,
    CONSTRAINT pk_climate_action   PRIMARY KEY (action_id),
    CONSTRAINT fk_action_country   FOREIGN KEY (country_code) REFERENCES COUNTRY (country_code),
    CONSTRAINT fk_action_issue     FOREIGN KEY (issue_id) REFERENCES CLIMATE_ISSUE (issue_id),
    CONSTRAINT chk_action_type     CHECK (action_type IN ('VEHICLE', 'TREE')),
    CONSTRAINT chk_action_budget   CHECK (budget_usd_m >= 0.00),
    CONSTRAINT chk_resilience_gain CHECK (resilience_gain BETWEEN 0.00 AND 100.00)
);

/*
Represents an environmental metric, tracking:
    - Name and measurement unit.
*/
CREATE TABLE METRIC (
    metric_id   INT          NOT NULL,
    metric_name VARCHAR(255) NOT NULL,
    unit        VARCHAR(255) NOT NULL,
    CONSTRAINT pk_metric       PRIMARY KEY (metric_id),
    CONSTRAINT uq_metric_name  UNIQUE (metric_name)
);

/*
Represents a record of an environmental metric measured at a certain date for a country. It tracks:
    - The country the record is for.
    - The metric measured and its value.
    - The date of the record.
    - The climate issue the record pertains to.
*/
CREATE TABLE ENVIRONMENTAL_RECORD (
    record_id    INT           NOT NULL,
    country_code VARCHAR(2)    NOT NULL,
    metric_id    INT           NOT NULL,
    record_date  DATE          NOT NULL,
    metric_value DECIMAL(10,2) NOT NULL,
    issue_id     INT           NOT NULL,
    CONSTRAINT pk_env_record    PRIMARY KEY (record_id),
    CONSTRAINT fk_env_country   FOREIGN KEY (country_code) REFERENCES COUNTRY (country_code),
    CONSTRAINT fk_env_metric    FOREIGN KEY (metric_id) REFERENCES METRIC (metric_id),
    CONSTRAINT fk_record_issue  FOREIGN KEY (issue_id) REFERENCES CLIMATE_ISSUE (issue_id)
);

/*
Specialisation of CLIMATE_ACTION for actions of type 'VEHICLE'.

Represents a climate action of deploying electric vehicles, tracking:
    - The number of EVs deployed.
    - The number of EV charging stations deployed.
*/
CREATE TABLE VEHICLE_ACTION (
    action_id         INT NOT NULL,
    charging_stations INT NOT NULL,
    ev_units_deployed INT NOT NULL,
    CONSTRAINT pk_vehicle_action PRIMARY KEY (action_id),
    CONSTRAINT fk_vehicle_action FOREIGN KEY (action_id) REFERENCES CLIMATE_ACTION (action_id),
    CONSTRAINT chk_ev_units      CHECK (ev_units_deployed >= 0),
    CONSTRAINT chk_chargers      CHECK (charging_stations >= 0)
);

/*
Specialisation of CLIMATE_ACTION for actions of type 'TREE'.

Represents a climate action of planting trees, tracking:
    - The number of trees planted in a given area of square km.
*/
CREATE TABLE TREE_ACTION (
    action_id     INT           NOT NULL,
    area_sq_km    DECIMAL(10,2) NOT NULL,
    trees_planted INT           NOT NULL,
    CONSTRAINT pk_tree_action    PRIMARY KEY (action_id),
    CONSTRAINT fk_tree_action    FOREIGN KEY (action_id) REFERENCES CLIMATE_ACTION (action_id),
    CONSTRAINT chk_trees_planted CHECK (trees_planted >= 0),
    CONSTRAINT chk_area          CHECK (area_sq_km >= 0.00)
);


-- ----------------------------------------------------
-- Part 2: Sample Data
-- ----------------------------------------------------

-- INSERT INTO COUNTRY VALUES (country_code, country_name, region, vulnerability_index, disadvantaged_index, is_unfccc_party)
INSERT INTO COUNTRY VALUES ('TR', 'Turkiye', 'Europe & Central Asia', 44.50, 36.20, 'Y');
INSERT INTO COUNTRY VALUES ('GB', 'United Kingdom', 'Europe & Central Asia', 28.10, 18.50, 'Y');
INSERT INTO COUNTRY VALUES ('BD', 'Bangladesh', 'South Asia', 78.40, 74.10, 'Y');
INSERT INTO COUNTRY VALUES ('KE', 'Kenya', 'Sub-Saharan Africa', 69.20, 65.80, 'Y');
INSERT INTO COUNTRY VALUES ('BR', 'Brazil', 'Latin America & Caribbean', 52.30, 49.00, 'Y');
INSERT INTO COUNTRY VALUES ('PH', 'Philippines', 'East Asia & Pacific', 71.80, 61.40, 'Y');
INSERT INTO COUNTRY VALUES ('DE', 'Germany', 'Europe & Central Asia', 26.40, 15.20, 'Y');
INSERT INTO COUNTRY VALUES ('EG', 'Egypt', 'Middle East & North Africa', 63.70, 54.60, 'Y');
INSERT INTO COUNTRY VALUES ('FJ', 'Fiji', 'East Asia & Pacific', 66.50, 52.00, 'Y');
INSERT INTO COUNTRY VALUES ('CO', 'Colombia', 'Latin America & Caribbean', 48.90, 46.70, 'Y');
INSERT INTO COUNTRY VALUES ('PE', 'Peru', 'Latin America & Caribbean', 74.50, 63.20, 'Y');
INSERT INTO COUNTRY VALUES ('FR', 'France', 'Europe & Central Asia', 32.50, 41.40, 'Y');
INSERT INTO COUNTRY VALUES ('MA', 'Morocco', 'Middle East & North Africa', 52.70, 59.50, 'Y');
INSERT INTO COUNTRY VALUES ('PL', 'Poland', 'Europe & Central Asia', 71.40, 64.30, 'Y');
INSERT INTO COUNTRY VALUES ('ES', 'Spain', 'Europe & Central Asia', 44.50, 20.20, 'Y');
INSERT INTO COUNTRY VALUES ('AE', 'United Arab Emirates', 'Middle East & North Africa', 33.20, 24.40, 'Y');
INSERT INTO COUNTRY VALUES ('AZ', 'Azerbaijan', 'Europe & Central Asia', 45.60, 56.30, 'Y');

-- INSERT INTO COP_EVENT VALUES (event_id, cop_number, host_city, country_code, focus_theme, start_date, end_date)
INSERT INTO COP_EVENT VALUES (1, 26, 'Glasgow', 'GB', 'Keeping 1.5C alive and climate finance', '2021-10-31', '2021-11-13');
INSERT INTO COP_EVENT VALUES (2, 27, 'Sharm El-Sheikh', 'EG', 'Loss and damage and adaptation', '2022-11-06', '2022-11-20');
INSERT INTO COP_EVENT VALUES (3, 28, 'Dubai', 'AE', 'Global stocktake and clean energy transition', '2023-11-30', '2023-12-12');
INSERT INTO COP_EVENT VALUES (4, 29, 'Baku', 'AZ', 'New collective quantified goal on finance', '2024-11-11', '2024-11-22');
INSERT INTO COP_EVENT VALUES (5, 30, 'Belem', 'BR', 'Forests, biodiversity and NDC delivery', '2025-11-10', '2025-11-21');
INSERT INTO COP_EVENT VALUES (6, 31, 'Antalya', 'TR', 'Adaptation, clean energy and resilience', '2026-11-09', '2026-11-20');
INSERT INTO COP_EVENT VALUES (7, 25, 'Madrid', 'ES', 'Ambition and carbon markets', '2019-12-02', '2019-12-15');
INSERT INTO COP_EVENT VALUES (8, 24, 'Katowice', 'PL', 'Paris Agreement rulebook', '2018-12-02', '2018-12-14');
INSERT INTO COP_EVENT VALUES (9, 23, 'Bonn', 'DE', 'Small island resilience', '2017-11-06', '2017-11-17');
INSERT INTO COP_EVENT VALUES (10, 21, 'Paris', 'FR', 'Global climate agreement', '2015-11-30', '2015-12-12');

-- INSERT INTO CLIMATE_ISSUE VALUES (issue_id, issue_name, category, priority_level, introduced_event_id)
INSERT INTO CLIMATE_ISSUE VALUES (1, '1.5C Warming Limit', 'Mitigation', 5, 10);
INSERT INTO CLIMATE_ISSUE VALUES (2, 'Turning Promises into Action', 'Governance', 4, 3);
INSERT INTO CLIMATE_ISSUE VALUES (3, 'Delivering Climate Finance', 'Finance', 5, 4);
INSERT INTO CLIMATE_ISSUE VALUES (4, 'Community Adaptation', 'Adaptation', 5, 2);
INSERT INTO CLIMATE_ISSUE VALUES (5, 'Clean Energy Transition', 'Energy', 4, 3);
INSERT INTO CLIMATE_ISSUE VALUES (6, 'Emissions and Waste Reduction', 'Pollution', 4, 6);
INSERT INTO CLIMATE_ISSUE VALUES (7, 'International Cooperation', 'Governance', 3, 1);
INSERT INTO CLIMATE_ISSUE VALUES (8, 'Urban Heat and Air Quality', 'Adaptation', 4, 6);
INSERT INTO CLIMATE_ISSUE VALUES (9, 'River Basin Pollution', 'Pollution', 3, 5);
INSERT INTO CLIMATE_ISSUE VALUES (10, 'Coastal Flood Resilience', 'Adaptation', 5, 9);

-- INSERT INTO METRIC VALUES (metric_id, metric_name, unit)
INSERT INTO METRIC VALUES (1, 'River Salinity / Flood Index', 'index');
INSERT INTO METRIC VALUES (2, 'Mean Montly Temperature Anomaly', 'degC');
INSERT INTO METRIC VALUES (3, 'Urban PM2.5 Concentration', 'ug/m3');
INSERT INTO METRIC VALUES (4, 'River Turbidity / Pollutant Load', 'mg/L');
INSERT INTO METRIC VALUES (5, 'Extreme Storm Surge Frequency', 'events/yr');
INSERT INTO METRIC VALUES (6, 'Coastal Erosion Rate', 'm/yr');
INSERT INTO METRIC VALUES (7, 'Soil Moisture Deficit', 'mm');
INSERT INTO METRIC VALUES (8, 'Glacier Mass Balance', 'm w.e./yr');
INSERT INTO METRIC VALUES (9, 'Surface Ozone Concentration', 'ppb');
INSERT INTO METRIC VALUES (10, 'Dissolved Oxygen Saturation', '%');

-- INSERT INTO ENVIRONMENTAL_RECORD VALUES (record_id, country_code, metric_id, record_date, metric_value, issue_id)
INSERT INTO ENVIRONMENTAL_RECORD VALUES (1, 'BD', 1, '2025-07-15', 82.50, 10);
INSERT INTO ENVIRONMENTAL_RECORD VALUES (2, 'KE', 2, '2025-08-10', 2.15, 4);
INSERT INTO ENVIRONMENTAL_RECORD VALUES (3, 'TR', 3, '2026-06-20', 24.80, 8);
INSERT INTO ENVIRONMENTAL_RECORD VALUES (4, 'GB', 3, '2025-09-01', 9.40, 6);
INSERT INTO ENVIRONMENTAL_RECORD VALUES (5, 'BR', 4, '2025-10-12', 61.20, 9);
INSERT INTO ENVIRONMENTAL_RECORD VALUES (6, 'PH', 5, '2025-11-05', 7.00, 10);
INSERT INTO ENVIRONMENTAL_RECORD VALUES (7, 'DE', 2, '2025-05-18', 10.10, 5);
INSERT INTO ENVIRONMENTAL_RECORD VALUES (8, 'EG', 2, '2025-07-28', 2.40, 4);
INSERT INTO ENVIRONMENTAL_RECORD VALUES (9, 'FJ', 6, '2025-08-22', 1.85, 10);
INSERT INTO ENVIRONMENTAL_RECORD VALUES (10, 'CO', 4, '2025-09-19', 53.60, 9);

-- INSERT INTO CLIMATE_ACTION VALUES (action_id, country_code, issue_id, action_title, action_type, budget_usd_m, start_date, resilience_gain)
INSERT INTO CLIMATE_ACTION VALUES (1, 'BR', 1, 'Amazon Riparian Reforestation', 'TREE', 145.50, '2024-03-01', 18.40);
INSERT INTO CLIMATE_ACTION VALUES (2, 'KE', 4, 'Rift Valley Acacia Restoration', 'TREE', 42.00, '2024-04-15', 14.20);
INSERT INTO CLIMATE_ACTION VALUES (3, 'BD', 10, 'Sundarbans Mangrove Belt', 'TREE', 98.75, '2024-05-10', 22.10);
INSERT INTO CLIMATE_ACTION VALUES (4, 'CO', 6, 'Andean Cloud Forest Recovery', 'TREE', 76.20, '2024-06-01', 12.80);
INSERT INTO CLIMATE_ACTION VALUES (5, 'PH', 10, 'Luzon Typhoon Buffer Forest', 'TREE', 34.60, '2024-07-12', 19.50);
INSERT INTO CLIMATE_ACTION VALUES (6, 'MA', 4, 'Atlas Watershed Reforestation', 'TREE', 28.90, '2024-08-05', 11.30);
INSERT INTO CLIMATE_ACTION VALUES (7, 'PE', 1, 'Amazonian Headwaters Planting', 'TREE', 120.00, '2024-09-01', 16.70);
INSERT INTO CLIMATE_ACTION VALUES (8, 'DE', 2, 'Harz Spruce-to-Beech Conversion','TREE', 63.40, '2024-10-01',  9.60);
INSERT INTO CLIMATE_ACTION VALUES (9, 'FJ', 10, 'Coral Coast Shelterbelt Planting', 'TREE', 24.10, '2024-11-01', 15.00);
INSERT INTO CLIMATE_ACTION VALUES (10, 'TR', 9, 'Anatolian Basin Greenbelt', 'TREE', 55.80, '2025-01-15', 10.40);
INSERT INTO CLIMATE_ACTION VALUES (11, 'GB', 5, 'London Zero-Emission Bus Rollout', 'VEHICLE', 112.00, '2024-02-20', 13.50);
INSERT INTO CLIMATE_ACTION VALUES (12, 'DE', 8, 'Rhine-Ruhr Municipal EV Fleet', 'VEHICLE', 240.00, '2024-03-18', 15.20);
INSERT INTO CLIMATE_ACTION VALUES (13, 'FR', 5, 'Ile-de-France Electric Transit', 'VEHICLE', 195.30, '2024-04-22', 14.80);
INSERT INTO CLIMATE_ACTION VALUES (14, 'ES', 8, 'Madrid Low-Emission Fleet Upgrade', 'VEHICLE', 130.00, '2024-05-30', 12.90);
INSERT INTO CLIMATE_ACTION VALUES (15, 'AE', 5, 'Abu Dhabi Public EV Charging Grid', 'VEHICLE', 185.40, '2024-06-18', 11.10);
INSERT INTO CLIMATE_ACTION VALUES (16, 'BR', 6, 'Sao Paulo Electric BRT Expansion', 'VEHICLE', 138.60, '2024-07-25', 16.00);
INSERT INTO CLIMATE_ACTION VALUES (17, 'KE', 8, 'Nairobi Electric Matatu Pilot', 'VEHICLE', 27.50, '2024-08-19', 10.70);
INSERT INTO CLIMATE_ACTION VALUES (18, 'EG', 8, 'Greater Cairo E-Bus Corridor', 'VEHICLE', 74.25, '2024-09-14', 11.90);
INSERT INTO CLIMATE_ACTION VALUES (19, 'PL', 5, 'Warsaw Municipal EV Deployment', 'VEHICLE', 88.00, '2024-10-20', 13.20);
INSERT INTO CLIMATE_ACTION VALUES (20, 'AZ', 7, 'Baku Clean Transit Fleet Program', 'VEHICLE', 56.80, '2024-11-28', 10.40);

-- INSERT INTO TREE_ACTION VALUES (action_id, area_sq_km, trees_planted)
INSERT INTO TREE_ACTION VALUES (1, 420.50, 520000);
INSERT INTO TREE_ACTION VALUES (2, 185.00, 210000);
INSERT INTO TREE_ACTION VALUES (3, 310.25, 465000);
INSERT INTO TREE_ACTION VALUES (4, 260.00, 340000);
INSERT INTO TREE_ACTION VALUES (5, 95.40, 145000);
INSERT INTO TREE_ACTION VALUES (6, 112.80, 130000);
INSERT INTO TREE_ACTION VALUES (7, 490.00, 610000);
INSERT INTO TREE_ACTION VALUES (8, 150.60, 225000);
INSERT INTO TREE_ACTION VALUES (9, 48.20,  72000);
INSERT INTO TREE_ACTION VALUES (10, 210.00, 255000);

-- INSERT INTO VEHICLE_ACTION VALUES (action_id, charging_stations, ev_units_deployed)
INSERT INTO VEHICLE_ACTION VALUES (11, 480, 1320);
INSERT INTO VEHICLE_ACTION VALUES (12, 950, 2100);
INSERT INTO VEHICLE_ACTION VALUES (13, 790, 1850);
INSERT INTO VEHICLE_ACTION VALUES (14, 520, 1140);
INSERT INTO VEHICLE_ACTION VALUES (15, 640, 1280);
INSERT INTO VEHICLE_ACTION VALUES (16, 410, 1150);
INSERT INTO VEHICLE_ACTION VALUES (17, 65, 240);
INSERT INTO VEHICLE_ACTION VALUES (18, 175, 490);
INSERT INTO VEHICLE_ACTION VALUES (19, 260, 610);
INSERT INTO VEHICLE_ACTION VALUES (20, 140, 330);

-- ----------------------------------------------------
-- Part 3: Basic Queries
-- ----------------------------------------------------

-- Q1. Which COPs have been held since 2021, where, and how long did each last?
-- Uses: join, date filter, YEAR, DATEDIFF, CONCAT.
SELECT e.cop_number,
       CONCAT(e.host_city, ', ', c.country_name) AS location,
       YEAR(e.start_date) AS cop_year,
       DATEDIFF(e.end_date, e.start_date) + 1 AS duration_days
FROM COP_EVENT e
JOIN COUNTRY c ON c.country_code = e.country_code
WHERE e.start_date >= '2021-01-01'
ORDER BY e.start_date;

-- Q2. What action are highly vulnerable countries (index of 60 or more) taking,
--     and for how many months has each action been running?
-- Uses: join, TIMESTAMPDIFF, CURDATE.
SELECT c.country_name,
       c.vulnerability_index,
       a.action_title,
       a.start_date,
       TIMESTAMPDIFF(MONTH, a.start_date, CURDATE()) AS months_running
FROM COUNTRY c
JOIN CLIMATE_ACTION a ON a.country_code = c.country_code
WHERE c.vulnerability_index >= 60
ORDER BY c.vulnerability_index DESC, a.start_date;

-- Q3. What was measured during 2025 for the most urgent (priority 5) issues?
-- Uses: four-table join, date range, CONCAT, DATE_FORMAT.
SELECT c.country_name,
       i.issue_name,
       m.metric_name,
       CONCAT(r.metric_value, ' ', m.unit) AS reading,
       DATE_FORMAT(r.record_date, '%d %b %Y') AS recorded_on
FROM ENVIRONMENTAL_RECORD r
JOIN COUNTRY c ON c.country_code = r.country_code
JOIN METRIC m ON m.metric_id = r.metric_id
JOIN CLIMATE_ISSUE i ON i.issue_id = r.issue_id
WHERE i.priority_level = 5
  AND r.record_date BETWEEN '2025-01-01' AND '2025-12-31'
ORDER BY r.record_date;


-- ----------------------------------------------------
-- Part 4: Medium Queries
-- ----------------------------------------------------

-- Q4. Which types of action are used in each region, what do they cost, and what do
--     they deliver? Only region and type pairs with at least two actions are shown.
-- Uses: GROUP BY, HAVING, outer joins to both subclasses of CLIMATE_ACTION.
SELECT c.region,
       a.action_type,
       COUNT(*) AS actions,
       SUM(a.budget_usd_m) AS total_budget_usd_m,
       ROUND(AVG(a.resilience_gain), 2) AS avg_resilience_gain,
       SUM(COALESCE(t.trees_planted, 0)) AS trees_planted,
       SUM(COALESCE(v.ev_units_deployed, 0)) AS evs_deployed
FROM COUNTRY c
JOIN CLIMATE_ACTION a ON a.country_code = c.country_code
LEFT JOIN TREE_ACTION t ON t.action_id = a.action_id
LEFT JOIN VEHICLE_ACTION v ON v.action_id = a.action_id
GROUP BY c.region, a.action_type
HAVING COUNT(*) >= 2
ORDER BY avg_resilience_gain DESC;

-- Q5. Which countries are both planting trees and deploying electric vehicles?
-- Uses: self-join on CLIMATE_ACTION.
SELECT c.country_name,
       t.action_title AS tree_action,
       v.action_title AS vehicle_action,
       t.budget_usd_m + v.budget_usd_m AS combined_budget_usd_m
FROM CLIMATE_ACTION t
JOIN CLIMATE_ACTION v ON v.country_code = t.country_code
JOIN COUNTRY c ON c.country_code = t.country_code
WHERE t.action_type = 'TREE'
  AND v.action_type = 'VEHICLE'
ORDER BY combined_budget_usd_m DESC;

-- Q6. How much action and funding does each climate issue receive,
--     including issues that no action addresses?
-- Uses: left outer join, GROUP BY, COUNT, SUM, COALESCE.
SELECT i.issue_name,
       i.priority_level,
       COUNT(a.action_id) AS actions,
       COALESCE(SUM(a.budget_usd_m), 0) AS total_budget_usd_m
FROM CLIMATE_ISSUE i
LEFT JOIN CLIMATE_ACTION a ON a.issue_id = i.issue_id
GROUP BY i.issue_id, i.issue_name, i.priority_level
ORDER BY i.priority_level DESC, total_budget_usd_m;
