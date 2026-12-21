------------------------------------------------------
-- Part 1: Schema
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

