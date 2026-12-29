CREATE DATABASE IF NOT EXISTS db_lifeinsurance;
USE db_lifeinsurance;

-- Step 1: Create tables
CREATE TABLE PolicyHolders (
    HolderID INT AUTO_INCREMENT PRIMARY KEY,
    Name VARCHAR(255),
    Age INT,
    ContactInfo VARCHAR(255)
);

CREATE TABLE Policies (
    PolicyID INT AUTO_INCREMENT PRIMARY KEY,
    HolderID INT,
    PolicyType VARCHAR(50),
    SumAssured DECIMAL(15,2),
    Premium DECIMAL(10,2),
    ExpiryDate DATE,
    FOREIGN KEY (HolderID) REFERENCES PolicyHolders(HolderID)
);

CREATE TABLE Claims (
    ClaimID INT AUTO_INCREMENT PRIMARY KEY,
    PolicyID INT,
    ClaimAmount DECIMAL(15,2),
    Processing_Time VARCHAR(100),
    FOREIGN KEY (PolicyID) REFERENCES Policies(PolicyID)
);

-- Step 2: Insert 10 records per table
INSERT INTO PolicyHolders (Name, Age, ContactInfo) VALUES
('Alice Johnson', 35, 'alice@email.com'),
('Bob Smith', 42, 'bob@email.com'),
('Charlie Davis', 28, 'charlie@email.com'),
('David Wilson', 50, 'david@email.com'),
('Emma White', 33, 'emma@email.com'),
('Frank Harris', 60, 'frank@email.com'),
('Grace Lee', 45, 'grace@email.com'),
('Henry Scott', 55, 'henry@email.com'),
('Ivy Adams', 39, 'ivy@email.com'),
('Jack Thomas', 47, 'jack@email.com');

INSERT INTO Policies (HolderID, PolicyType, SumAssured, Premium, ExpiryDate) VALUES
(1, 'Term Life', 500000, 5000, '2024-12-31'),
(2, 'Whole Life', 1000000, 12000, '2030-05-20'),
(3, 'Endowment', 750000, 8000, '2028-07-15'),
(4, 'Term Life', 400000, 4500, '2027-11-10'),
(5, 'Whole Life', 1200000, 15000, '2035-09-22'),
(6, 'Endowment', 650000, 7000, '2029-06-30'),
(7, 'Term Life', 300000, 4000, '2024-04-18'),
(8, 'Whole Life', 1500000, 18000, '2040-12-01'),
(9, 'Endowment', 550000, 7500, '2028-08-05'),
(10, 'Term Life', 700000, 6500, '2027-03-15');

INSERT INTO Claims (PolicyID, ClaimAmount, Processing_Time) VALUES
(1, 10000, '25 days'),
(2, 75000, '31 days'),
(3, 500000, '30 days'),
(4, 15000, '26 days'),
(5, 200000, '32 days'),
(6, 50000, '35 days'),
(7, 12000, '25 days'),
(8, 800000, '36 days'),
(9, 60000, '33 days'),
(10, 25000, '29 days');

-- Step 3: Stored procedures (IF logic)
DELIMITER //
CREATE PROCEDURE CheckPolicyExpiry (IN policy_id INT)
BEGIN
    SELECT
        PolicyID AS policy_id,
        ExpiryDate,
        IF(ExpiryDate < CURDATE(), 'Policy has expired', 'Policy is still in-force') AS policy_status
    FROM Policies
    WHERE PolicyID = policy_id;
END //
DELIMITER ;

DELIMITER //
CREATE PROCEDURE ApproveLowClaims (IN claim_id INT)
BEGIN
    SELECT
        ClaimID AS claim_id,
        ClaimAmount,
        IF(ClaimAmount < 20000, 'Claim approved automatically.', 'Claim is pending for review.') AS claim_status
    FROM Claims
    WHERE ClaimID = claim_id;
END //
DELIMITER ;

DELIMITER //
CREATE PROCEDURE CheckPremiumDiscount (IN policy_id INT)
BEGIN
    SELECT
        pol.PolicyID AS policy_id,
        poh.Age AS age,
        pol.Premium AS 'Premium Amount',
        IF(pol.Premium > 10000 AND poh.Age > 50, 'Eligible for 5% premium discount', 'No premium discount') AS prem_discount_status
    FROM Policies AS pol
    INNER JOIN PolicyHolders AS poh
        ON pol.HolderID = poh.HolderID
    WHERE pol.PolicyID = policy_id;
END //
DELIMITER ;

-- Step 4: Stored procedures (CASE logic)
DELIMITER //
CREATE PROCEDURE GetPolicyHolderAgeGroup (IN holder_id INT)
BEGIN
    SELECT
        HolderID AS holder_id,
        Age,
        CASE
            WHEN Age < 30 THEN 'Young'
            WHEN Age BETWEEN 30 AND 50 THEN 'Middle-aged'
            ELSE 'Senior Citizen'
        END AS agegroup
    FROM PolicyHolders
    WHERE HolderID = holder_id;
END //
DELIMITER ;

DELIMITER //
CREATE PROCEDURE GetPolicyTypeCategory (IN policy_id INT)
BEGIN
    SELECT
        pol.PolicyID AS policy_id,
        poh.Name AS policyholder_name,
        pol.PolicyType,
        CASE
            WHEN pol.PolicyType = 'Term Life' THEN 'Short-term coverage'
            WHEN pol.PolicyType = 'Whole Life' THEN 'Lifetime coverage'
            WHEN pol.PolicyType = 'Endowment' THEN 'Temporary coverage for a predetermined term'
            ELSE 'Other'
        END AS policytypecategory
    FROM Policies AS pol
    INNER JOIN PolicyHolders AS poh
        ON pol.HolderID = poh.HolderID
    WHERE pol.PolicyID = policy_id;
END //
DELIMITER ;

DELIMITER //
CREATE PROCEDURE GetPolicyDetails (IN policy_id INT)
BEGIN
    SELECT
        pol.PolicyID AS policy_id,
        poh.Name AS policyholder_name,
        pol.SumAssured AS sum_Assured,
        pol.Premium,
        CASE
            WHEN pol.SumAssured >= 1000000 AND pol.Premium >= 12000 THEN 'High Risk'
            WHEN pol.SumAssured BETWEEN 500000 AND 999999 AND pol.Premium BETWEEN 7000 AND 11999 THEN 'Medium Risk'
            WHEN pol.SumAssured < 500000 AND pol.Premium < 7000 THEN 'Low Risk'
            ELSE 'Unclassified'
        END AS riskLevel
    FROM Policies AS pol
    INNER JOIN PolicyHolders AS poh
        ON pol.HolderID = poh.HolderID
    WHERE pol.PolicyID = policy_id;
END //
DELIMITER ;

-- Step 5: User-defined functions
DELIMITER //
CREATE FUNCTION CalculateClaimApprovalRate(policy_id INT)
RETURNS VARCHAR(50)
DETERMINISTIC
BEGIN
    DECLARE v_SumAssured DECIMAL(15,2);
    DECLARE v_ClaimAmount DECIMAL(15,2);
    DECLARE approvalStatus VARCHAR(50);

    SELECT pol.SumAssured, clm.ClaimAmount
    INTO v_SumAssured, v_ClaimAmount
    FROM Policies pol
    INNER JOIN Claims clm
        ON pol.PolicyID = clm.PolicyID
    WHERE pol.PolicyID = policy_id;

    CASE
        WHEN v_ClaimAmount <= (0.5 * v_SumAssured) THEN SET approvalStatus = 'Approved';
        WHEN v_ClaimAmount > (0.5 * v_SumAssured) AND v_ClaimAmount <= (0.75 * v_SumAssured) THEN SET approvalStatus = 'Partially Approved';
        ELSE SET approvalStatus = 'Rejected';
    END CASE;

    RETURN approvalStatus;
END //
DELIMITER ;

DELIMITER //
CREATE FUNCTION CalculateClaimProcessingSpeed(policy_id INT)
RETURNS VARCHAR(50)
DETERMINISTIC
BEGIN
    DECLARE processingDays INT;
    DECLARE processingSpeed VARCHAR(50);

    SELECT CAST(SUBSTRING_INDEX(Processing_Time, ' ', 1) AS UNSIGNED)
    INTO processingDays
    FROM Claims
    WHERE PolicyID = policy_id;

    CASE
        WHEN processingDays <= 25 THEN SET processingSpeed = 'Fast Processing';
        WHEN processingDays BETWEEN 26 AND 30 THEN SET processingSpeed = 'Moderate Processing';
        WHEN processingDays >= 31 THEN SET processingSpeed = 'Slow Processing';
    END CASE;

    RETURN processingSpeed;
END //
DELIMITER ;

DELIMITER //
CREATE FUNCTION CalculatePolicyMaturityYears(policy_id INT)
RETURNS INT
DETERMINISTIC
BEGIN
    DECLARE expiryYear INT;
    DECLARE currYear INT;
    DECLARE remainingYears INT;

    SELECT YEAR(ExpiryDate)
    INTO expiryYear
    FROM Policies
    WHERE PolicyID = policy_id;

    SET currYear = YEAR(CURDATE());

    IF expiryYear >= currYear THEN
        SET remainingYears = expiryYear - currYear;
    ELSE
        SET remainingYears = 0;
    END IF;

    RETURN remainingYears;
END //
DELIMITER ;

-- Step 6: Subqueries and equivalent CTEs
-- 1. Active policies for policyholders above 40 years old
SELECT
    pol.HolderID,
    poh.Age,
    pol.PolicyType,
    pol.SumAssured,
    pol.Premium,
    pol.ExpiryDate
FROM Policies pol
JOIN PolicyHolders poh ON pol.HolderID = poh.HolderID
WHERE pol.ExpiryDate >= CURDATE()
  AND pol.HolderID IN (SELECT HolderID FROM PolicyHolders WHERE Age > 40);

WITH PolicyholdersOverForty AS (
    SELECT HolderID
    FROM PolicyHolders
    WHERE Age > 40
)
SELECT
    pol.HolderID,
    poh.Age,
    pol.PolicyType,
    pol.SumAssured,
    pol.Premium,
    pol.ExpiryDate
FROM Policies pol
JOIN PolicyHolders poh ON pol.HolderID = poh.HolderID
JOIN PolicyholdersOverForty p40 ON pol.HolderID = p40.HolderID
WHERE pol.ExpiryDate >= CURDATE();

-- 2. Policyholders > 50 with at least one claim > 30 days
SELECT
    pol.HolderID,
    poh.Age,
    pol.PolicyType,
    pol.SumAssured,
    pol.Premium,
    pol.ExpiryDate,
    c.Processing_Time
FROM Policies pol
JOIN PolicyHolders poh ON pol.HolderID = poh.HolderID
JOIN Claims c ON pol.PolicyID = c.PolicyID
WHERE poh.Age > 50
  AND pol.PolicyID IN (
      SELECT PolicyID
      FROM Claims
      WHERE CAST(SUBSTRING_INDEX(Processing_Time, ' ', 1) AS UNSIGNED) > 30
  );

WITH LongProcessingClaims AS (
    SELECT PolicyID
    FROM Claims
    WHERE CAST(SUBSTRING_INDEX(Processing_Time, ' ', 1) AS UNSIGNED) > 30
)
SELECT
    pol.HolderID,
    poh.Age,
    pol.PolicyType,
    pol.SumAssured,
    pol.Premium,
    pol.ExpiryDate,
    c.Processing_Time
FROM Policies pol
JOIN PolicyHolders poh ON pol.HolderID = poh.HolderID
JOIN Claims c ON pol.PolicyID = c.PolicyID
JOIN LongProcessingClaims lpc ON pol.PolicyID = lpc.PolicyID
WHERE poh.Age > 50;

-- 3. Active policies with claim > 50,000 and policyholder age > 35
SELECT *
FROM Policies
WHERE PolicyID IN (
    SELECT c.PolicyID
    FROM Claims c
    JOIN Policies pol ON c.PolicyID = pol.PolicyID
    JOIN PolicyHolders poh ON pol.HolderID = poh.HolderID
    WHERE c.ClaimAmount > 50000
      AND poh.Age > 35
      AND pol.ExpiryDate > CURDATE()
);

WITH HighClaims AS (
    SELECT PolicyID
    FROM Claims
    WHERE ClaimAmount > 50000
),
OlderPolicyHolders AS (
    SELECT HolderID
    FROM PolicyHolders
    WHERE Age > 35
),
ValidPolicies AS (
    SELECT pol.PolicyID
    FROM Policies pol
    JOIN OlderPolicyHolders oph ON pol.HolderID = oph.HolderID
    WHERE pol.ExpiryDate > CURDATE()
)
SELECT pol.*
FROM Policies pol
JOIN HighClaims hc ON pol.PolicyID = hc.PolicyID
JOIN ValidPolicies vp ON pol.PolicyID = vp.PolicyID;