SELECT 
    w.warehouseCode,
    w.warehouseName,
    w.warehousePctCap,
    SUM(p.quantityInStock) AS totalInventory,
    COUNT(p.productCode) AS totalProducts
FROM warehouses w
JOIN products p ON w.warehouseCode = p.warehouseCode
GROUP BY w.warehouseCode, w.warehouseName, w.warehousePctCap
ORDER BY totalInventory ASC;


SELECT 
    p.productCode,
    p.productName,
    p.warehouseCode,
    p.quantityInStock,
    SUM(od.quantityOrdered) AS totalSold,
    ROUND(p.quantityInStock / (SUM(od.quantityOrdered) / 12), 1) 
        AS monthsOfStockRemaining
FROM products p
JOIN orderdetails od ON p.productCode = od.productCode
JOIN orders o ON od.orderNumber = o.orderNumber
WHERE o.status NOT IN ('Cancelled')
GROUP BY p.productCode, p.productName, p.warehouseCode, p.quantityInStock
ORDER BY monthsOfStockRemaining DESC
LIMIT 10;



SELECT 
    p.productCode,
    p.productName,
    p.productLine,
    p.warehouseCode,
    p.quantityInStock,
    COALESCE(SUM(od.quantityOrdered), 0) AS totalSold,
    ROUND(COALESCE(SUM(od.quantityOrdered), 0) / p.quantityInStock * 100, 1) 
        AS salesTurnoverPct
FROM products p
LEFT JOIN orderdetails od ON p.productCode = od.productCode
LEFT JOIN orders o ON od.orderNumber = o.orderNumber 
    AND o.status != 'Cancelled'
GROUP BY p.productCode, p.productName, p.productLine, p.warehouseCode, p.quantityInStock
ORDER BY salesTurnoverPct ASC
LIMIT 10;




SELECT 
    w.warehouseCode,
    w.warehouseName,
    w.warehousePctCap,
    COUNT(p.productCode) AS totalProducts,
    SUM(p.quantityInStock) AS totalStock,
    SUM(od.quantityOrdered) AS totalSold,
    ROUND(SUM(od.quantityOrdered) / SUM(p.quantityInStock) * 100, 1) 
        AS overallTurnoverPct
FROM warehouses w
JOIN products p ON w.warehouseCode = p.warehouseCode
JOIN orderdetails od ON p.productCode = od.productCode
JOIN orders o ON od.orderNumber = o.orderNumber
WHERE o.status != 'Cancelled'
GROUP BY w.warehouseCode, w.warehouseName, w.warehousePctCap
ORDER BY overallTurnoverPct ASC;