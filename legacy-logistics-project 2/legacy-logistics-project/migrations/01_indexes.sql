CREATE INDEX IF NOT EXISTS idx_shipments_status_date
ON shipments(status, shipment_date);

CREATE INDEX IF NOT EXISTS idx_shipments_date
ON shipments(shipment_date);
