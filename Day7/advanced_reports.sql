use pract;
show tables;
-- Q1: Shipments delayed by more than 2 days with carrier names (INNER JOIN)
SELECT
    s.shipment_id,
    c.carrier_name,
    DATEDIFF(s.delivery_date, s.promised_date) AS delay_days
FROM shipments s
INNER JOIN carriers c ON s.carrier_id = c.carrier_id
WHERE s.delivery_date IS NOT NULL
  AND DATEDIFF(s.delivery_date, s.promised_date) > 2;

-- Q2: All shipments with customer and origin hub names (INNER JOIN)
SELECT
    s.shipment_id,
    cu.customer_name,
    h.hub_name AS origin_hub,
    s.shipping_cost
FROM shipments s
INNER JOIN logistics_customers cu ON s.customer_id = cu.customer_id
INNER JOIN hubs h ON s.origin_hub_id = h.hub_id;

-- Q3: Total shipping cost per carrier (INNER JOIN)
SELECT
    c.carrier_name,
    COUNT(s.shipment_id) AS total_shipments,
    SUM(s.shipping_cost) AS total_cost
FROM carriers c
INNER JOIN shipments s ON c.carrier_id = s.carrier_id
GROUP BY c.carrier_id, c.carrier_name;

-- Q4: Hubs with NO outbound shipments (LEFT JOIN + IS NULL)
SELECT
    h.hub_id,
    h.hub_name
FROM hubs h
LEFT JOIN shipments s ON h.hub_id = s.origin_hub_id
WHERE s.shipment_id IS NULL;

-- Q5: Customers with NO shipments (LEFT JOIN + IS NULL)
SELECT
    cu.customer_id,
    cu.customer_name
FROM logistics_customers cu
LEFT JOIN shipments s ON cu.customer_id = s.customer_id
WHERE s.shipment_id IS NULL;

-- Q6: All shipments and their delivery events, including shipments without events (LEFT JOIN)
SELECT
    s.shipment_id,
    e.event_type,
    e.event_date
FROM shipments s
LEFT JOIN delivery_events e ON s.shipment_id = e.shipment_id;

-- Q7: All destination hubs and any incoming shipments (RIGHT JOIN)
SELECT
    h.hub_name AS destination_hub,
    s.shipment_id,
    s.shipping_cost
FROM shipments s
RIGHT JOIN hubs h ON s.dest_hub_id = h.hub_id;

-- Q8: All carriers and their shipments, keeping unused carriers (RIGHT JOIN)
SELECT
    c.carrier_name,
    s.shipment_id
FROM shipments s
RIGHT JOIN carriers c ON s.carrier_id = c.carrier_id;

-- Q9: Employees with their supervisors (SELF JOIN - LEFT JOIN keeps top manager)
SELECT
    e.emp_name AS employee,
    m.emp_name AS supervisor
FROM employees e
LEFT JOIN employees m ON e.supervisor_id = m.emp_id;

-- Q10: Origin and destination hub names for each shipment (SELF-STYLE double JOIN to hubs)
SELECT
    s.shipment_id,
    o.hub_name AS origin_hub,
    d.hub_name AS destination_hub
FROM shipments s
INNER JOIN hubs o ON s.origin_hub_id = o.hub_id
INNER JOIN hubs d ON s.dest_hub_id = d.hub_id;
