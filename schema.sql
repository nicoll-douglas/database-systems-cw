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