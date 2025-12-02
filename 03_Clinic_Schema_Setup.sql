-- Clinic Part B: Schema only (from PDF)
CREATE TABLE clinics(
  cid TEXT, clinic_name TEXT, city TEXT, state TEXT, country TEXT
);
CREATE TABLE customer(
  uid TEXT, name TEXT, mobile TEXT
);
CREATE TABLE clinic_sales(
  oid TEXT, uid TEXT, cid TEXT, amount NUMERIC, datetime TIMESTAMP, sales_channel TEXT
);
CREATE TABLE expenses(
  eid TEXT, cid TEXT, description TEXT, amount NUMERIC, datetime TIMESTAMP
);
