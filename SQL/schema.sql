-- 1. Customer
CREATE TABLE customer (
    CustomerID   INT PRIMARY KEY NOT NULL,
    Name         VARCHAR2(30) NOT NULL,
    Email        VARCHAR2(50) NOT NULL UNIQUE,
    PhoneNumber  VARCHAR2(15) NOT NULL,
    Address      VARCHAR2(80) NOT NULL,
    DateOfBirth  DATE
);

-- 2. Pharmacy
CREATE TABLE pharmacy (
    PharmacyID    INT PRIMARY KEY NOT NULL,
    Name          VARCHAR2(30) NOT NULL,
    Location      VARCHAR2(150) NOT NULL,
    Contact       VARCHAR2(15) NOT NULL,
    OpeningHours  VARCHAR2(20) NOT NULL
);

-- 3. Pharmacist
CREATE TABLE pharmacist (
    PharmacistID   INT PRIMARY KEY NOT NULL,
    PharmacyID     INT NOT NULL,
    FirstName      VARCHAR2(30) NOT NULL,
    LastName       VARCHAR2(30) NOT NULL,
    Email          VARCHAR2(50) NOT NULL,
    PhoneNumber    VARCHAR2(15) NOT NULL,
    Qualification  VARCHAR2(50),
    CONSTRAINT fk_pharmacist_pharmacy FOREIGN KEY (PharmacyID) REFERENCES pharmacy(PharmacyID)
);

-- 4. Prescription
CREATE TABLE Prescription (
    PrescriptionID  INT PRIMARY KEY NOT NULL,
    PresName        VARCHAR2(30) NOT NULL,
    PrescType       VARCHAR2(20) NOT NULL,
    Description     VARCHAR2(150)
);

-- 5. Medicine
CREATE TABLE medicine (
    MedicineID           INT PRIMARY KEY NOT NULL,
    PharmacyID           INT NOT NULL,
    PrescriptionID       INT NOT NULL,
    MedicineName         VARCHAR2(50) NOT NULL,
    MedicineDescription  VARCHAR2(200),
    Price                DECIMAL(8,2) NOT NULL,
    Stock                DECIMAL(5,0) NOT NULL,
    ExpiryDate           DATE NOT NULL,
    CONSTRAINT fk_med_pharmacy FOREIGN KEY (PharmacyID) REFERENCES pharmacy(PharmacyID),
    CONSTRAINT fk_med_pres     FOREIGN KEY (PrescriptionID) REFERENCES Prescription(PrescriptionID),
    CONSTRAINT ck_med_price    CHECK (Price > 0),
    CONSTRAINT ck_med_stock    CHECK (Stock >= 0)
);

-- 6. Order
CREATE TABLE order_t (
    OrderID       INT PRIMARY KEY NOT NULL,
    CustomerID    INT NOT NULL,
    PharmacyID    INT NOT NULL,
    PharmacistID  INT,
    TotalCost     DECIMAL(10,2) NOT NULL,
    OrderDate     DATE DEFAULT SYSDATE,
    OrderStatus   VARCHAR2(20),
    CONSTRAINT fk_order_customer   FOREIGN KEY (CustomerID) REFERENCES customer(CustomerID),
    CONSTRAINT fk_order_pharmacy   FOREIGN KEY (PharmacyID) REFERENCES pharmacy(PharmacyID),
    CONSTRAINT fk_order_pharmacist FOREIGN KEY (PharmacistID) REFERENCES pharmacist(PharmacistID),
    CONSTRAINT ck_order_cost       CHECK (TotalCost > 0)
);

-- 7. OrderMedicine (Associative Table)
CREATE TABLE ordermedicine (
    OrderID     INT NOT NULL,
    MedicineID  INT NOT NULL,
    Quantity    INT NOT NULL,
    CONSTRAINT pk_ordermedicine PRIMARY KEY (OrderID, MedicineID),
    CONSTRAINT fk_om_order      FOREIGN KEY (OrderID) REFERENCES order_t(OrderID),
    CONSTRAINT fk_om_med        FOREIGN KEY (MedicineID) REFERENCES medicine(MedicineID),
    CONSTRAINT ck_quantity      CHECK (Quantity >= 1)
);

-- 8. Invoice
CREATE TABLE Invoice (
    PaymentID      INT PRIMARY KEY NOT NULL,
    OrderID        INT NOT NULL UNIQUE,
    Amount         DECIMAL(8,2) NOT NULL,
    PaymentMethod  VARCHAR2(20) NOT NULL,
    PaymentDate    DATE DEFAULT SYSDATE,
    PaymentStatus  VARCHAR2(20),
    CONSTRAINT fk_payment_order  FOREIGN KEY (OrderID) REFERENCES order_t(OrderID),
    CONSTRAINT ck_payment_amount CHECK (Amount > 0)
);

-- 9. DeliveryDriver
CREATE TABLE deliverydriver (
    DriverID            INT PRIMARY KEY NOT NULL,
    DriverName          VARCHAR2(50) NOT NULL,
    PhoneNumber         VARCHAR2(15) NOT NULL,
    Location            VARCHAR2(200) NOT NULL,
    AvailabilityStatus  VARCHAR2(10) NOT NULL,
    CONSTRAINT ck_driver_status CHECK (AvailabilityStatus IN ('Available', 'Offline', 'Busy'))
);

-- 10. Delivery
CREATE TABLE delivery (
    DeliveryID       INT PRIMARY KEY NOT NULL,
    OrderID          INT NOT NULL,
    DriverID         INT NOT NULL,
    DeliveryStatus   VARCHAR2(20) NOT NULL,
    DeliveryTime     DATE,
    DeliveryAddress  VARCHAR2(215) NOT NULL,
    CONSTRAINT fk_delivery_order  FOREIGN KEY (OrderID) REFERENCES order_t(OrderID),
    CONSTRAINT fk_delivery_driver FOREIGN KEY (DriverID) REFERENCES deliverydriver(DriverID),
    CONSTRAINT ck_delivery_status CHECK (DeliveryStatus IN ('Pending', 'On the way', 'Delivered', 'Failed Delivery'))
);

-- 11. Evaluation
CREATE TABLE Evaluation (
    EvaluationID  INT PRIMARY KEY NOT NULL,
    CustomerID    INT NOT NULL,
    PharmacyID    INT NOT NULL,
    Rating        INT NOT NULL,
    fcomment      VARCHAR2(200),
    FeedbackDate  DATE DEFAULT SYSDATE,
    CONSTRAINT fk_Evaluation_customer FOREIGN KEY (CustomerID) REFERENCES customer(CustomerID),
    CONSTRAINT fk_Evaluation_pharmacy FOREIGN KEY (PharmacyID) REFERENCES pharmacy(PharmacyID),
    CONSTRAINT ck_rating              CHECK (Rating BETWEEN 1 AND 5)
);
