# Mint Classics Company — Inventory Reduction Analysis Report

**Prepared by:** Data Analyst  
**Date:** March 2026  
**Project:** Inventory Optimization & Warehouse Consolidation  

---

## Executive Summary

Mint Classics Company is currently facing a critical inventory management challenge. This report presents findings from a comprehensive SQL-based analysis of the Mint Classics relational database, examining warehouse utilization, inventory-to-sales ratios, and product performance. The analysis reveals severe overstocking across all warehouses, with inventory turnover rates as low as 0.6%, and identifies one warehouse as a strong candidate for closure. Five concrete recommendations are provided to help the company reduce costs and streamline operations.

---

## 1. Business Objectives

The goal of this analysis is to support a decision to close one of Mint Classics' four storage facilities by:

- Identifying where inventory is stored and whether consolidation is feasible
- Evaluating whether inventory levels are appropriate relative to sales figures
- Identifying products that are not selling and are candidates for discontinuation

---

## 2. Database Overview

The Mint Classics database contains nine related tables. The core tables used in this analysis are:

- **warehouses** — Four storage facilities (North, South, East, West)
- **products** — 110 products across multiple product lines
- **orderdetails** — Line-item sales records
- **orders** — Customer order headers with status

---

## 3. Warehouse Inventory Analysis

### 3.1 SQL Query Used

```sql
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
```

### 3.2 Results

| Warehouse | Name   | Capacity Used | Total Inventory | Total Products |
|-----------|--------|---------------|-----------------|----------------|
| D         | South  | 75%           | 79,380          | 23             |
| C         | West   | 50%           | 124,880         | 24             |
| A         | North  | 72%           | 131,688         | 25             |
| B         | East   | 67%           | 219,183         | 38             |

### 3.3 Findings

Warehouse D (South) holds the least inventory (79,380 units) and has the fewest products (23), making it the strongest candidate for closure. Warehouse C (West) is currently only at 50% capacity, meaning it has significant room to absorb the stock from Warehouse D without exceeding capacity limits.

---

## 4. Inventory vs. Sales Analysis

### 4.1 SQL Query Used

```sql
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
```

### 4.2 Results — Top 10 Most Overstocked Products

| Product                        | Warehouse | Stock  | Total Sold | Months of Stock |
|-------------------------------|-----------|--------|------------|-----------------|
| 1995 Honda Civic               | B (East)  | 9,772  | 884        | 132.7           |
| 2002 Chevy Corvette            | B (East)  | 9,446  | 894        | 126.8           |
| 1982 Ducati 996 R              | A (North) | 9,241  | 906        | 122.4           |
| 1965 Aston Martin DB5          | B (East)  | 9,042  | 890        | 121.9           |
| America West Airlines B757-200 | A (North) | 9,653  | 951        | 121.8           |
| 1968 Dodge Charger             | B (East)  | 9,123  | 903        | 121.2           |
| 1999 Indy 500 Monte Carlo SS   | B (East)  | 8,164  | 818        | 119.8           |
| 1976 Ford Gran Torino          | B (East)  | 9,127  | 915        | 119.7           |
| 1948 Porsche Type 356 Roadster | B (East)  | 8,990  | 917        | 117.6           |
| 1932 Model A Ford J-Coupe      | C (West)  | 9,354  | 957        | 117.3           |

### 4.3 Findings

Every product in the top 10 has over **117 months (nearly 10 years)** of stock remaining at current sales rates. A healthy benchmark is 3–6 months of stock. Seven of the ten most overstocked products are located in Warehouse B (East), pointing to a systemic over-purchasing problem in that facility.

---

## 5. Slow-Moving and Zero-Sales Products

### 5.1 SQL Query Used

```sql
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
```

### 5.2 Results — Bottom 10 Products by Sales Turnover

| Product                        | Line          | Warehouse | Stock  | Sold  | Turnover % |
|-------------------------------|---------------|-----------|--------|-------|------------|
| **1985 Toyota Supra**          | Classic Cars  | B (East)  | 7,733  | **0** | **0.0%**   |
| 1995 Honda Civic               | Classic Cars  | B (East)  | 9,772  | 917   | 9.4%       |
| 2002 Chevy Corvette            | Classic Cars  | B (East)  | 9,446  | 894   | 9.5%       |
| 1982 Ducati 996 R              | Motorcycles   | A (North) | 9,241  | 906   | 9.8%       |
| 1976 Ford Gran Torino          | Classic Cars  | B (East)  | 9,127  | 915   | 10.0%      |
| 1968 Dodge Charger             | Classic Cars  | B (East)  | 9,123  | 925   | 10.1%      |
| 1965 Aston Martin DB5          | Classic Cars  | B (East)  | 9,042  | 914   | 10.1%      |
| America West Airlines B757-200 | Planes        | A (North) | 9,653  | 984   | 10.2%      |
| 1932 Model A Ford J-Coupe      | Vintage Cars  | C (West)  | 9,354  | 957   | 10.2%      |
| 2002 Suzuki XREO               | Motorcycles   | A (North) | 9,997  | 1,028 | 10.3%      |

### 5.3 Findings

The **1985 Toyota Supra** has never sold a single unit despite having 7,733 units in stock in Warehouse B. This product generates zero revenue while consuming storage space and tying up capital. All other products in the bottom 10 have a turnover rate of only 9–10%, meaning 90% of their stock has never moved.

---

## 6. Overall Warehouse Turnover Summary

### 6.1 SQL Query Used

```sql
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
```

### 6.2 Results

| Warehouse | Name   | Capacity Used | Total Stock   | Total Sold | Turnover % |
|-----------|--------|---------------|---------------|------------|------------|
| B         | East   | 67%           | 5,712,217     | 34,923     | 0.6%       |
| A         | North  | 72%           | 3,570,940     | 24,005     | 0.7%       |
| C         | West   | 50%           | 3,360,289     | 22,383     | 0.7%       |
| D         | South  | 75%           | 2,105,800     | 21,571     | 1.0%       |

### 6.3 Findings

Warehouse D (South), despite having the highest capacity usage percentage, actually has the **best turnover rate** at 1.0% and the **lowest total stock**. Warehouse B (East) is the most problematic — holding 5.7 million units with only 0.6% turnover, meaning over 99% of its stock is not moving.

---

## 7. Recommendations

### Recommendation 1: Close Warehouse D (South) ✅

Warehouse D holds the least inventory (2,105,800 units), has the fewest products (23), and has the best turnover rate. It is the easiest warehouse to vacate and consolidate. Warehouse C (West), currently at only 50% capacity, can absorb Warehouse D's stock without issue.

### Recommendation 2: Discontinue the 1985 Toyota Supra ✅

This product has recorded zero sales across the entire dataset. With 7,733 units sitting idle in Warehouse B, it represents pure holding cost with no revenue return. It should be removed from the product line immediately and remaining stock liquidated or written off.

### Recommendation 3: Reduce Purchasing Across All Product Lines ✅

Every warehouse carries 117–133 months of stock on top-selling items. At current sales rates, the company has over 10 years of inventory on hand. New purchasing orders should be halted or severely reduced until stock levels normalize to a 6–12 month supply.

### Recommendation 4: Run Promotions to Clear Slow-Moving Inventory ✅

Products with sales turnover below 15% should be targeted for deep discounts, bundle deals, or clearance campaigns. Clearing Warehouse B's Classic Cars inventory should be the top priority, as it represents the largest volume of slow-moving stock.

### Recommendation 5: Audit and Rebalance Warehouse B (East) ✅

Even after closing Warehouse D, Warehouse B requires attention. It holds nearly 38% of all company inventory with the worst turnover rate. A long-term plan to redistribute its products to Warehouses A and C — as B's stock sells down — should be established.

---

## 8. Summary of Findings

| Finding                                      | Detail                              | Recommendation                    |
|---------------------------------------------|-------------------------------------|-----------------------------------|
| Warehouse D has least stock & products       | 79,380 units, 23 products           | Close Warehouse D                 |
| Warehouse C has most available capacity      | Only 50% capacity used              | Move Warehouse D stock here       |
| All products severely overstocked            | 117–133 months of stock remaining   | Halt new purchasing orders        |
| 1985 Toyota Supra has zero sales             | 7,733 units, $0 revenue             | Discontinue immediately           |
| Overall inventory turnover critically low    | 0.6%–1.0% across all warehouses     | Deep discount slow-moving items   |
| Warehouse B holds 38% of all stock           | 5.7M units, worst turnover          | Audit and rebalance long-term     |

---

## 9. Conclusion

The Mint Classics inventory data reveals a company carrying far more stock than its sales activity justifies. By closing Warehouse D, discontinuing zero-selling products, reducing purchasing, and running targeted promotions, Mint Classics can significantly reduce operating costs while maintaining its ability to fulfill customer demand. The data strongly supports Warehouse D as the closure candidate, with Warehouse C well-positioned to absorb the redistributed inventory.

---

*Report generated from Mint Classics MySQL database analysis using SQL queries in MySQL Workbench.*
