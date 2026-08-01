
CREATE TABLE plans (
    plan_id        INTEGER PRIMARY KEY,
    plan_name      VARCHAR(50) NOT NULL,
    monthly_price  NUMERIC(10,2) NOT NULL
);

CREATE TABLE customers (
    customer_id          INTEGER PRIMARY KEY,
    signup_date           DATE NOT NULL,
    region                 VARCHAR(50),
    acquisition_channel    VARCHAR(50)
);

CREATE TABLE subscriptions (
    subscription_id  INTEGER PRIMARY KEY,
    customer_id      INTEGER REFERENCES customers(customer_id),
    plan_id          INTEGER REFERENCES plans(plan_id),
    start_date       DATE NOT NULL,
    cancel_date      DATE,
    status           VARCHAR(20) NOT NULL
);

CREATE TABLE payments (
    payment_id        INTEGER PRIMARY KEY,
    subscription_id   INTEGER REFERENCES subscriptions(subscription_id),
    payment_date       DATE NOT NULL,
    amount              NUMERIC(10,2) NOT NULL,
    status              VARCHAR(20) NOT NULL
);
