
-- iniciamos migracion--
--1 restauramos la bd origen AdventureWorks2022
--2 creamos la base de datos destino y nos posicionamos dentro
 create database ventasIndicadores;
 go
 use ventasIndicadores;
 go

 --3 creamos las  5 tablas destino y ejecutamos la migración de la data

CREATE TABLE dbo.SalesOrderDetail (
    SalesOrderID INT NOT NULL,
    SalesOrderDetailID INT NOT NULL,
    ProductID INT NOT NULL,
    OrderQty SMALLINT NOT NULL,
    UnitPrice MONEY NOT NULL,
    UnitPriceDiscount MONEY NOT NULL,
    LineTotal NUMERIC(38,6) NOT NULL
);

INSERT INTO dbo.SalesOrderDetail (
    SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice, UnitPriceDiscount, LineTotal
)
SELECT
    SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice, UnitPriceDiscount, LineTotal
FROM AdventureWorks2022.Sales.SalesOrderDetail;

CREATE TABLE dbo.SalesOrderHeader (
    SalesOrderID INT NOT NULL,
    OrderDate DATETIME NOT NULL,
    Status TINYINT NOT NULL,
    OnlineOrderFlag BIT NOT NULL,
    CustomerID INT NOT NULL,
    SalesPersonID INT NULL,
    TerritoryID INT NULL,
    SubTotal MONEY NOT NULL,
    TaxAmt MONEY NOT NULL,
    Freight MONEY NOT NULL,
    TotalDue MONEY NOT NULL
);

INSERT INTO dbo.SalesOrderHeader (
    SalesOrderID, OrderDate, Status, OnlineOrderFlag, CustomerID, SalesPersonID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue
)
SELECT
    SalesOrderID, OrderDate, Status, OnlineOrderFlag, CustomerID, SalesPersonID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue
FROM AdventureWorks2022.Sales.SalesOrderHeader;

CREATE TABLE dbo.Product (
    ProductID INT NOT NULL,
    Name NVARCHAR(50) NOT NULL,
    ProductNumber NVARCHAR(25) NOT NULL,
    Color NVARCHAR(15) NULL,
    StandardCost MONEY NOT NULL,
    ListPrice MONEY NOT NULL,
    ProductSubcategoryID INT NULL
);

INSERT INTO dbo.Product (
    ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, ProductSubcategoryID
)
SELECT
    ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, ProductSubcategoryID
FROM AdventureWorks2022.Production.Product;

CREATE TABLE dbo.SalesPerson (
    BusinessEntityID INT NOT NULL,
    TerritoryID INT NULL,
    SalesQuota MONEY NULL,
    Bonus MONEY NOT NULL,
    CommissionPct SMALLMONEY NOT NULL,
    SalesYTD MONEY NOT NULL,
    SalesLastYear MONEY NOT NULL
);

INSERT INTO dbo.SalesPerson (
    BusinessEntityID, TerritoryID, SalesQuota, Bonus, CommissionPct, SalesYTD, SalesLastYear
)
SELECT
    BusinessEntityID, TerritoryID, SalesQuota, Bonus, CommissionPct, SalesYTD, SalesLastYear
FROM AdventureWorks2022.Sales.SalesPerson;

CREATE TABLE dbo.Person (
    BusinessEntityID INT NOT NULL,
    PersonType NCHAR(2) NOT NULL,
    FirstName NVARCHAR(50) NOT NULL,
    MiddleName NVARCHAR(50) NULL,
    LastName NVARCHAR(50) NOT NULL
);

INSERT INTO dbo.Person (
    BusinessEntityID, PersonType, FirstName, MiddleName, LastName
)
SELECT
    BusinessEntityID, PersonType, FirstName, MiddleName, LastName
FROM AdventureWorks2022.Person.Person
WHERE PersonType = 'SP';
GO


-- 4 validamos si la bd destino contiene la misma cantidad de registros que el origen:

use AdventureWorks2022;

SELECT 'SalesOrderDetail' AS Tabla,
    (SELECT COUNT(*) FROM AdventureWorks2022.Sales.SalesOrderDetail) AS Filas_Origen,
    (SELECT COUNT(*) FROM ventasIndicadores.dbo.SalesOrderDetail) AS Filas_Destino,
    CASE
        WHEN (SELECT COUNT(*) FROM AdventureWorks2022.Sales.SalesOrderDetail)
           = (SELECT COUNT(*) FROM ventasIndicadores.dbo.SalesOrderDetail)
        THEN 'OK' ELSE 'DIFERENCIA'
    END AS Estado
UNION ALL
SELECT 'SalesOrderHeader',
    (SELECT COUNT(*) FROM AdventureWorks2022.Sales.SalesOrderHeader),
    (SELECT COUNT(*) FROM ventasIndicadores.dbo.SalesOrderHeader),
    CASE
        WHEN (SELECT COUNT(*) FROM AdventureWorks2022.Sales.SalesOrderHeader)
           = (SELECT COUNT(*) FROM ventasIndicadores.dbo.SalesOrderHeader)
        THEN 'OK' ELSE 'DIFERENCIA'
    END
UNION ALL
SELECT 'Product',
    (SELECT COUNT(*) FROM AdventureWorks2022.Production.Product),
    (SELECT COUNT(*) FROM ventasIndicadores.dbo.Product),
    CASE
        WHEN (SELECT COUNT(*) FROM AdventureWorks2022.Production.Product)
           = (SELECT COUNT(*) FROM ventasIndicadores.dbo.Product)
        THEN 'OK' ELSE 'DIFERENCIA'
    END
UNION ALL
SELECT 'SalesPerson',
    (SELECT COUNT(*) FROM AdventureWorks2022.Sales.SalesPerson),
    (SELECT COUNT(*) FROM ventasIndicadores.dbo.SalesPerson),
    CASE
        WHEN (SELECT COUNT(*) FROM AdventureWorks2022.Sales.SalesPerson)
           = (SELECT COUNT(*) FROM ventasIndicadores.dbo.SalesPerson)
        THEN 'OK' ELSE 'DIFERENCIA'
    END
UNION ALL
SELECT 'Person (PersonType = SP)',
    (SELECT COUNT(*) FROM AdventureWorks2022.Person.Person WHERE PersonType = 'SP'),
    (SELECT COUNT(*) FROM ventasIndicadores.dbo.Person),
    CASE
        WHEN (SELECT COUNT(*) FROM AdventureWorks2022.Person.Person WHERE PersonType = 'SP')
           = (SELECT COUNT(*) FROM ventasIndicadores.dbo.Person)
        THEN 'OK' ELSE 'DIFERENCIA'
    END;

    --5  creamos las constraints /  Llaves primarias 

    USE ventasIndicadores;
GO


ALTER TABLE dbo.Person
ADD CONSTRAINT PK_Person PRIMARY KEY (BusinessEntityID);

ALTER TABLE dbo.Product
ADD CONSTRAINT PK_Product PRIMARY KEY (ProductID);

ALTER TABLE dbo.SalesPerson
ADD CONSTRAINT PK_SalesPerson PRIMARY KEY (BusinessEntityID);

ALTER TABLE dbo.SalesOrderHeader
ADD CONSTRAINT PK_SalesOrderHeader PRIMARY KEY (SalesOrderID);

ALTER TABLE dbo.SalesOrderDetail
ADD CONSTRAINT PK_SalesOrderDetail PRIMARY KEY (SalesOrderDetailID);

-- 6 creamos las constraints /  Llaves foraneas
ALTER TABLE dbo.SalesPerson
ADD CONSTRAINT FK_SalesPerson_Person
FOREIGN KEY (BusinessEntityID) REFERENCES dbo.Person (BusinessEntityID);

ALTER TABLE dbo.SalesOrderHeader
ADD CONSTRAINT FK_SalesOrderHeader_SalesPerson
FOREIGN KEY (SalesPersonID) REFERENCES dbo.SalesPerson (BusinessEntityID);

ALTER TABLE dbo.SalesOrderDetail
ADD CONSTRAINT FK_SalesOrderDetail_SalesOrderHeader
FOREIGN KEY (SalesOrderID) REFERENCES dbo.SalesOrderHeader (SalesOrderID);

ALTER TABLE dbo.SalesOrderDetail
ADD CONSTRAINT FK_SalesOrderDetail_Product
FOREIGN KEY (ProductID) REFERENCES dbo.Product (ProductID);
GO


--7 validaciones de nulos:


--7.1 SalesOrderDetail
SELECT 'SalesOrderDetail' AS Tabla,
    SUM(CASE WHEN SalesOrderID IS NULL THEN 1 ELSE 0 END) AS Nulos_SalesOrderID,
    SUM(CASE WHEN SalesOrderDetailID IS NULL THEN 1 ELSE 0 END) AS Nulos_SalesOrderDetailID,
    SUM(CASE WHEN ProductID IS NULL THEN 1 ELSE 0 END) AS Nulos_ProductID,
    SUM(CASE WHEN OrderQty IS NULL THEN 1 ELSE 0 END) AS Nulos_OrderQty,
    SUM(CASE WHEN LineTotal IS NULL THEN 1 ELSE 0 END) AS Nulos_LineTotal
FROM dbo.SalesOrderDetail;

--7.2 SalesOrderHeader
SELECT 'SalesOrderHeader' AS Tabla,
    SUM(CASE WHEN SalesOrderID IS NULL THEN 1 ELSE 0 END) AS Nulos_SalesOrderID,
    SUM(CASE WHEN OrderDate IS NULL THEN 1 ELSE 0 END) AS Nulos_OrderDate,
    SUM(CASE WHEN Status IS NULL THEN 1 ELSE 0 END) AS Nulos_Status,
    SUM(CASE WHEN SalesPersonID IS NULL THEN 1 ELSE 0 END) AS Nulos_SalesPersonID,
    SUM(CASE WHEN SubTotal IS NULL THEN 1 ELSE 0 END) AS Nulos_SubTotal
FROM dbo.SalesOrderHeader;

--7.3 Product
SELECT 'Product' AS Tabla,
    SUM(CASE WHEN ProductID IS NULL THEN 1 ELSE 0 END) AS Nulos_ProductID,
    SUM(CASE WHEN Name IS NULL THEN 1 ELSE 0 END) AS Nulos_Name,
    SUM(CASE WHEN ProductNumber IS NULL THEN 1 ELSE 0 END) AS Nulos_ProductNumber,
    SUM(CASE WHEN ListPrice IS NULL THEN 1 ELSE 0 END) AS Nulos_ListPrice
FROM dbo.Product;

--7.4 SalesPerson
SELECT 'SalesPerson' AS Tabla,
    SUM(CASE WHEN BusinessEntityID IS NULL THEN 1 ELSE 0 END) AS Nulos_BusinessEntityID,
    SUM(CASE WHEN SalesQuota IS NULL THEN 1 ELSE 0 END) AS Nulos_SalesQuota,
    SUM(CASE WHEN SalesYTD IS NULL THEN 1 ELSE 0 END) AS Nulos_SalesYTD
FROM dbo.SalesPerson;

--7.5 Person
SELECT 'Person' AS Tabla,
    SUM(CASE WHEN BusinessEntityID IS NULL THEN 1 ELSE 0 END) AS Nulos_BusinessEntityID,
    SUM(CASE WHEN FirstName IS NULL THEN 1 ELSE 0 END) AS Nulos_FirstName,
    SUM(CASE WHEN LastName IS NULL THEN 1 ELSE 0 END) AS Nulos_LastName
FROM dbo.Person;

-- 8  valimdao que hay vendedores  null, al consultar nos indican que son ventas onlyne y usaremos la técnica de
-- asignar un miembre desconocido y para ello validamos que el  id 0 no esta en uso ya que es el que nos ordenaron asingar
-- para ventas online


SELECT 'Person' AS Tabla, COUNT(*) AS Coincidencias_ID_0
FROM dbo.Person
WHERE BusinessEntityID = 0
UNION ALL
SELECT 'SalesPerson', COUNT(*)
FROM dbo.SalesPerson
WHERE BusinessEntityID = 0
UNION ALL
SELECT 'SalesOrderHeader', COUNT(*)
FROM dbo.SalesOrderHeader
WHERE SalesPersonID = 0;

   -- se valida que el id 0 no esté en uso--

   -- 8.1. Insertar el registro ficticio en Person (padre de SalesPerson)
INSERT INTO dbo.Person (BusinessEntityID, PersonType, FirstName, MiddleName, LastName)
VALUES (0, 'SP', 'Ventas', NULL, 'Online');

-- 8.2. Insertar el registro ficticio en SalesPerson (padre de SalesOrderHeader)
INSERT INTO dbo.SalesPerson (BusinessEntityID, TerritoryID, SalesQuota, Bonus, CommissionPct, SalesYTD, SalesLastYear)
VALUES (0, NULL, NULL, 0, 0, 0, 0);

-- 8.3. Reemplazar los NULL en SalesOrderHeader por el nuevo código 0
UPDATE dbo.SalesOrderHeader
SET SalesPersonID = 0
WHERE SalesPersonID IS NULL;
GO


--**************************

--**************************

 

-- 9 validacion de valores únicos

USE ventasIndicadores;
GO

-- Duplicados en SalesOrderDetailID
SELECT SalesOrderDetailID, COUNT(*) AS Repeticiones
FROM dbo.SalesOrderDetail
GROUP BY SalesOrderDetailID
HAVING COUNT(*) > 1;

-- Duplicados en SalesOrderID (cabecera)
SELECT SalesOrderID, COUNT(*) AS Repeticiones
FROM dbo.SalesOrderHeader
GROUP BY SalesOrderID
HAVING COUNT(*) > 1;

-- Duplicados en ProductID
SELECT ProductID, COUNT(*) AS Repeticiones
FROM dbo.Product
GROUP BY ProductID
HAVING COUNT(*) > 1;

-- Duplicados en BusinessEntityID (SalesPerson)
SELECT BusinessEntityID, COUNT(*) AS Repeticiones
FROM dbo.SalesPerson
GROUP BY BusinessEntityID
HAVING COUNT(*) > 1;

-- Duplicados en BusinessEntityID (Person)
SELECT BusinessEntityID, COUNT(*) AS Repeticiones
FROM dbo.Person
GROUP BY BusinessEntityID
HAVING COUNT(*) > 1;

-- se valida que no hay duplicidad--

-- busqueda de indicadores

--10 Vista: Ingreso y volumen de ventas por producto

USE ventasIndicadores;
GO

CREATE OR ALTER VIEW dbo.vw_Indicador_ProductosPorIngresoVolumen
AS
SELECT
    p.ProductID,
    p.ProductNumber AS CodigoProducto,
    p.Name AS Producto,
    SUM(d.OrderQty) AS UnidadesVendidas,
    COUNT(DISTINCT d.SalesOrderID) AS CantidadOrdenes,
    CAST(SUM(d.LineTotal) AS DECIMAL(18,2)) AS IngresoTotal,
    CAST(
        CASE
            WHEN SUM(d.OrderQty) = 0 THEN 0
            ELSE SUM(d.LineTotal) * 1.0 / SUM(d.OrderQty)
        END AS DECIMAL(18,2)
    ) AS PrecioPromedioEfectivo
FROM dbo.SalesOrderDetail d
INNER JOIN dbo.Product p
    ON d.ProductID = p.ProductID
GROUP BY
    p.ProductID,
    p.ProductNumber,
    p.Name;
GO

--11 . Vista: Rendimiento comercial por vendedor y canal (Ventas Online vs. vendedores)


USE ventasIndicadores;
GO

CREATE OR ALTER VIEW dbo.vw_Indicador_RendimientoVendedorCanal
AS
SELECT
    h.SalesPersonID AS CodigoVendedorCanal,
    LTRIM(RTRIM(
        pe.FirstName + ' ' +
        ISNULL(pe.MiddleName + ' ', '') +
        pe.LastName
    )) AS VendedorO_Canal,
    CASE
        WHEN h.SalesPersonID = 0 THEN 'Online'
        ELSE 'Vendedor'
    END AS TipoCanal,
    COUNT(h.SalesOrderID) AS TotalOrdenes,
    CAST(SUM(h.SubTotal) AS DECIMAL(18,2)) AS VentaNetaTotal,
    CAST(AVG(h.SubTotal) AS DECIMAL(18,2)) AS TicketPromedioOrden,
    CAST(ISNULL(sp.SalesQuota, 0) AS DECIMAL(18,2)) AS CuotaAsignada
FROM dbo.SalesOrderHeader h
INNER JOIN dbo.SalesPerson sp
    ON h.SalesPersonID = sp.BusinessEntityID
INNER JOIN dbo.Person pe
    ON sp.BusinessEntityID = pe.BusinessEntityID
WHERE h.Status <> 6
GROUP BY
    h.SalesPersonID,
    pe.FirstName,
    pe.MiddleName,
    pe.LastName,
    sp.SalesQuota;
GO

--**************
USE ventasIndicadores;
GO

-- Top 10 productos por ingreso total
SELECT  top 10 * 
FROM dbo.vw_Indicador_ProductosPorIngresoVolumen
ORDER BY IngresoTotal DESC;

-- Rendimiento ordenado por venta neta (incluye ID 0 = Ventas Online)
SELECT *
FROM dbo.vw_Indicador_RendimientoVendedorCanal
ORDER BY VentaNetaTotal DESC;
GO

--*****************