------------------------------------------------------
-- Part 1: Schema
-- Target DBMS: MySQL
------------------------------------------------------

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
    CONSTRAINT fk_env_metric    FOREIGN KEY (metric_id) REFERENCES METRIC (metric_id)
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
