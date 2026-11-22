 CREATE DATABASE db_lifeinsurace;
 
 USE db_lifeinsurace;

-- Step 1: Created 3 tables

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

 -- Step 2: Inserted 10 records on each table
 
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
(4, 15000, '26 days' ),
(5, 200000, '32 days'),
(6, 50000, '35 days'),
(7, 12000, '25 days'),
(8, 800000, '36 days'),
(9, 60000, '33 days' ),
(10, 25000, '29 days');


-- Step 3: Created stored procedure if-then statement

DELIMITER //
CREATE PROCEDURE CheckPolicyExpiry (IN  policy_id INT)

BEGIN 
DECLARE policy_status VARCHAR(100);

SELECT 
	PolicyID as  policy_id,
    ExpiryDate, 
	IF( ExpiryDate  < CURDATE(), 'Policy has expired', 'Policy is still in-force') as policy_status
FROM policies
	Where PolicyID = policy_id;
    
END //
DELIMITER ;


DELIMITER //
CREATE PROCEDURE ApproveLowClaims (IN  claim_id INT)
BEGIN 
DECLARE claim_status VARCHAR(100);

SELECT 
	ClaimID as  claim_id,
    ClaimAmount, 
	IF( ClaimAmount  < 20000, 'Claim approved automatically.', 'Claim is pending for review.') as claim_status
FROM claims
	Where ClaimID = claim_id;
    
END //
DELIMITER ;


DELIMITER // 
CREATE PROCEDURE  CheckPremiumDiscount (in policy_id INT)

BEGIN
DECLARE prem_discount_status VARCHAR(100);
SELECT 
pol.PolicyID AS policy_id,
poh.Age as age,
pol.Premium as 'Premium Amount',
IF(Premium > 10000 AND age > 50 , 'Eligible for 5% premium discount', 'No  premium discount') AS prem_discount_status
FROM policies as pol
INNER JOIN policyholders as poh
	ON  pol.HolderID = poh.HolderID
WHERE PolicyID = policy_id;

END //
DELIMITER ;


-- Step 4: Created stored for case statement

DELIMITER //
CREATE PROCEDURE GetPolicyHolderAgeGroup (in holder_id INT)
BEGIN 
DECLARE agegroup VARCHAR(50);

SELECT 
HolderID as holder_id, 
Age, 
Case WHEN Age < 30 THEN 'Young'
WHEN Age between 30 AND 50 THEN 'Middle-aged'
ELSE 'Senior Citizen'
END AS agegroup
FROM policyholders
WHERE HolderID = holder_id;

END //
DELIMITER ; 


DELIMITER //
CREATE PROCEDURE GetPolicyTypeCategory (in policy_id INT)

BEGIN 
DECLARE policytypecategory VARCHAR(50);

SELECT
PolicyID AS policy_id,
poh.Name as policyholder_name,
pol.PolicyType, 
CASE WHEN pol.PolicyType LIKE 'Term Life' THEN 'Short-term coverage'
 WHEN pol.PolicyType LIKE 'Whole Life'  THEN 'Lifetime coverage'
 WHEN pol.PolicyType LIKE 'Endowment'  THEN 'Temporary coverage for a predetermined term'
END AS policytypecategory
FROM policies as pol
INNER JOIN policyholders as poh
	ON  pol.HolderID = poh.HolderID
WHERE PolicyID = policy_id;

END //
DELIMITER ; 


DELIMITER //
CREATE PROCEDURE GetPolicyDetails (IN policy_id INT)
BEGIN
DECLARE riskLevel VARCHAR(20);
SELECT
PolicyID AS policy_id,
poh.Name as policyholder_name,
pol.SumAssured as sum_Assured,
pol.Premium,
CASE WHEN pol.sumAssured >= 1000000 AND pol.premium >= 12000 THEN 'High Risk'
        WHEN pol.sumAssured BETWEEN 500000 AND 999999 AND pol.premium  BETWEEN 7000 AND 11999 THEN 'Medium Risk'
        WHEN pol.sumAssured < 500000 AND pol.premium  < 7000 THEN 'Low Risk'
        ELSE 'Unclassified'
        END AS riskLevel
FROM policies as pol
INNER JOIN policyholders as poh
	ON  pol.HolderID = poh.HolderID
WHERE PolicyID = policy_id;

END //
DELIMITER ; 


-- Step 5: Created user-defined functions

DELIMITER //
CREATE FUNCTION CalculateClaimApprovalRate(policy_id INT) 
RETURNS VARCHAR(50) 
DETERMINISTIC

BEGIN
  DECLARE SumAssured DECIMAL(15,2);
  DECLARE claimAmount DECIMAL(15,2);
  DECLARE approvalStatus VARCHAR(50);
  
  SELECT pol.SumAssured, clm.ClaimAmount
	INTO SumAssured, claimAmount
   FROM policies pol
   INNER JOIN claims clm
		ON pol.policyID = clm.policyID
   WHERE pol.PolicyID = policy_id;

CASE WHEN claimAmount <= (0.5 * sumAssured) THEN SET approvalStatus= 'Approved';
	WHEN claimAmount > (0.5 * sumAssured) AND claimAmount <= (0.75 * sumAssured) THEN SET approvalStatus='Partially Approved';
	ELSE SET approvalStatus='Rejected';
    END CASE;
  
  RETURN approvalStatus;
  
END //
DELIMITER ;


DELIMITER //
CREATE FUNCTION CalculateClaimProcessingSpeed(policy_id INT) 
RETURNS VARCHAR(50)
DETERMINISTIC

BEGIN
DECLARE ProcessingTime INT;
DECLARE processingSpeed VARCHAR(50);

SELECT CAST(SUBSTRING_INDEX(Processing_Time, ' ', 1) AS UNSIGNED)
INTO ProcessingTime
FROM claims
WHERE PolicyID = policy_id;

CASE  WHEN processingTime <= 25 THEN SET processingSpeed = 'Fast Processing';
		WHEN processingTime BETWEEN 26 AND 30 THEN SET processingSpeed =  'Moderate Processing';
        WHEN processingTime >= 31 THEN SET processingSpeed = 'Slow Processing'; 
        END CASE;
        
RETURN  processingSpeed;
END //
DELIMITER  ;


DELIMITER //
CREATE FUNCTION CalculatePolicyMaturityYears(policy_id INT)
RETURNS INT
DETERMINISTIC

BEGIN
DECLARE expiryyear INT;
DECLARE curryear INT;
DECLARE remainingyears INT;

SELECT YEAR(ExpiryDate) 
INTO expiryyear 
FROM policies
WHERE PolicyID = policy_id;

SET curryear = YEAR(CURDATE());
  
CASE WHEN   expiryyear >= curryear THEN SET remainingyears=expiryyear - curryear;
ELSE SET remainingyears=0;
END CASE;

RETURN remainingyears;
END //
DELIMITER ; 


-- Step 6: Created subqueries and their equivalent CTES

-- Subquery 1: Get all active policies for policyholders above 40 years old

SELECT
pol.HolderID,
poh.Age,
pol.PolicyType,
pol.SumAssured,
pol.Premium,
pol.ExpiryDate
FROM policies pol 
 JOIN policyholders poh ON pol.HolderID = poh.HolderID
 WHERE pol.HolderID IN (SELECT HolderID FROM policyholders WHERE Age > 40);
 
 -- CTE 1: Get all active policies for policyholders above 40 years old
 
 WITH PolicyholdersOverForty AS (
	SELECT HolderID 
	FROM policyholders WHERE Age > 40
 )
SELECT
pol.HolderID,
poh.Age,
pol.PolicyType,
pol.SumAssured,
pol.Premium,
pol.ExpiryDate
FROM policies pol 
JOIN policyholders poh ON pol.HolderID = poh.HolderID
JOIN PolicyholdersOverForty p40 ON pol.HolderID=p40.HolderID;
 
 
-- Subquery 2: Get the policy details of all policyholders above 50 years old and who have at least one claim processed in more than 30 days

SELECT
pol.HolderID,
poh.Age,
pol.PolicyType,
pol.SumAssured,
pol.Premium,
pol.ExpiryDate,
c.Processing_Time
FROM policies pol
JOIN policyholders poh ON pol.HolderID = poh.HolderID
JOIN claims c ON pol.policyID = c.policyID
WHERE poh.Age > 50
AND pol.PolicyID IN 
	(SELECT PolicyID 
	FROM claims c
    WHERE cast(substring_index(Processing_Time, ' ',1) AS UNSIGNED) > 30
    );
    

-- CTE 2: Get the policy details of all policyholders above 50 years old and who have at least one claim processed in more than 30 days

WITH LongProcessingClaims AS (
SELECT PolicyID 
	FROM claims c
    WHERE cast(substring_index(Processing_Time, ' ',1) AS UNSIGNED) > 30
)

SELECT
pol.HolderID,
poh.Age,
pol.PolicyType,
pol.SumAssured,
pol.Premium,
pol.ExpiryDate,
c.Processing_Time
FROM policies pol
JOIN policyholders poh ON pol.HolderID = poh.HolderID
JOIN claims c ON pol.policyID = c.policyID
JOIN LongProcessingClaims lpc ON pol.PolicyID = lpc.PolicyID
WHERE poh.Age > 50;


-- Subquery 3: Get the policies where the claim amount is above $50,000, the policyholder is older than 35, and the policy is not expired
 
 SELECT *
 FROM policies
 WHERE PolicyID IN 
  (SELECT c.PolicyID 
  FROM claims c
  JOIN policies pol ON c.PolicyID = pol.PolicyID
  JOIN policyholders poh ON pol.HolderID = poh.HolderID
  WHERE c.ClaimAmount > 50000 
  AND poh.Age > 35
  AND pol.ExpiryDate > CURDATE()
  );
  
  
-- CTE 3: Get the policies where the claim amount is above $50,000, the policyholder is older than 35, and the policy is not expired

WITH HighClaims AS (
	SELECT PolicyID
    FROM claims
	WHERE ClaimAmount > 50000
),
OlderPolicyHolders AS (
    SELECT HolderID 
    FROM policyholders 
    WHERE Age > 35
),
ValidPolicies AS (
	SELECT pol.PolicyID
    FROM policies pol
    JOIN OlderPolicyHolders AS oph ON pol.HolderID = oph.HolderID
    WHERE pol.ExpiryDate > CURDATE()
    )
SELECT pol.* 
FROM policies as pol
JOIN HighClaims hc ON pol.PolicyID = hc.PolicyID
JOIN ValidPolicies vp ON pol.PolicyID = vp.PolicyID;



