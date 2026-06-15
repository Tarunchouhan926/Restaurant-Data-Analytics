CREATE DATABASE restaurant_db;

USE restaurant_db;

-- 1. consumers table
CREATE TABLE consumers (
    Consumer_ID VARCHAR(10),
    City VARCHAR(100),
    State VARCHAR(100),
    Country VARCHAR(100),
    Latitude DECIMAL(10,6),
    Longitude DECIMAL(10,6),
    Smoker VARCHAR(10),
    Drink_Level VARCHAR(20),
    Transportation_Method VARCHAR(30),
    Marital_Status VARCHAR(20),
    Children VARCHAR(20),
    Age INT,
    Occupation VARCHAR(50),
    Budget VARCHAR(20)
);

-- 2. restaurants table
CREATE TABLE restaurants (
    Restaurant_ID INT,
    Name VARCHAR(150),
    City VARCHAR(100),
    State VARCHAR(100),
    Country VARCHAR(100),
    Zip_Code VARCHAR(20),
    Latitude DECIMAL(10,6),
    Longitude DECIMAL(10,6),
    Alcohol_Service VARCHAR(50),
    Smoking_Allowed VARCHAR(10),
    Price VARCHAR(20),
    Franchise VARCHAR(10),
    Area VARCHAR(30),
    Parking VARCHAR(50)
);

-- 3. ratings table
CREATE TABLE ratings (
    Consumer_ID VARCHAR(10),
    Restaurant_ID INT,
    Overall_Rating INT,
    Food_Rating INT,
    Service_Rating INT
);

-- 4. restaurant_cuisines table
CREATE TABLE restaurant_cuisines (
    Restaurant_ID INT,
    Cuisine VARCHAR(50)
);

-- 5. consumer_preferences table
CREATE TABLE consumer_preferences (
    Consumer_ID VARCHAR(10),
    Preferred_Cuisine VARCHAR(50)
);


-- Q1. Find Consumer_ID, Age, and Occupation of consumers who are 'Students' AND 'Smokers'

SELECT Consumer_ID, Age, Occupation
FROM consumers
WHERE Occupation = 'Student'
  AND Smoker = 'Yes';


-- Q2. List restaurants (Name, City) that received Food_Rating lower 
-- than the average Food_Rating across all ratings

SELECT DISTINCT r.Name, r.City
FROM restaurants r
JOIN ratings rt ON r.Restaurant_ID = rt.Restaurant_ID
WHERE rt.Food_Rating < (
    SELECT AVG(Food_Rating) FROM ratings
);


-- Q3.  Which areas need improvement?
SELECT r.City, ROUND(AVG(rt.Overall_Rating), 2) AS Avg_Rating
FROM restaurants r
JOIN ratings rt ON r.Restaurant_ID = rt.Restaurant_ID
GROUP BY r.City
ORDER BY Avg_Rating ASC
LIMIT 10;


-- Q4. Using a CTE, find all consumers who live in 'San Luis Potosi'. Then list their Consumer_ID, Age, 
-- and the Name of any Mexican restaurant they have rated with an Overall_Rating of 2

WITH SanLuisPotosiConsumers AS (
    SELECT Consumer_ID, Age
    FROM consumers
    WHERE City = 'San Luis Potosi'
)
SELECT slpc.Consumer_ID, slpc.Age, r.Name
FROM SanLuisPotosiConsumers slpc

JOIN ratings ra ON slpc.Consumer_ID = ra.Consumer_ID
JOIN restaurants r ON ra.Restaurant_ID = r.Restaurant_ID
JOIN restaurant_cuisines rc ON r.Restaurant_ID = rc.Restaurant_ID
WHERE TRIM(REPLACE(rc.Cuisine, CHAR(13), '')) = 'Mexican'
  AND ra.Overall_Rating = 2;


-- Q5. Which restaurants are performing well?
SELECT r.Name, r.City, ROUND(AVG(rt.Overall_Rating), 2) AS Avg_Rating
FROM restaurants r
JOIN ratings rt ON r.Restaurant_ID = rt.Restaurant_ID
GROUP BY r.Restaurant_ID, r.Name, r.City
ORDER BY Avg_Rating DESC
LIMIT 50;

-- Q6. For each rating, show Consumer_ID, Restaurant_ID, Overall_Rating, and also the average
-- Overall_Rating given by that specific consumer across all their ratings

SELECT
    Consumer_ID, Restaurant_ID, Overall_Rating,
    ROUND(
        AVG(Overall_Rating) OVER (PARTITION BY Consumer_ID), 2
    ) AS Consumer_Avg_Rating
FROM ratings;


-- Q7. For Consumer_ID = 'U1008', show each Restaurant_ID, its Overall_Rating, and the Overall_Rating of 
-- the NEXT restaurant they rated (ordered by Restaurant_ID). Use a derived table to filter for this 
-- consumer first

SELECT
    Restaurant_ID, Overall_Rating,
    LEAD(Overall_Rating) OVER (
        ORDER BY Restaurant_ID
    ) AS Next_Overall_Rating
FROM (
    SELECT Restaurant_ID, Overall_Rating
    FROM ratings
    WHERE Consumer_ID = 'U1008'
) AS U1008_Ratings;


-- Q8. Create a VIEW HighlyRatedMexicanRestaurants showing Restaurant_ID, Name, 
-- City of all Mexican restaurants with average Overall_Rating > 1.5

CREATE OR REPLACE VIEW HighlyRatedMexicanRestaurants AS

SELECT r.Restaurant_ID, r.Name, r.City
FROM restaurants r
JOIN restaurant_cuisines rc ON r.Restaurant_ID = rc.Restaurant_ID
JOIN ratings rt ON r.Restaurant_ID = rt.Restaurant_ID

WHERE TRIM(REPLACE(rc.Cuisine, CHAR(13), '')) = 'Mexican'
GROUP BY r.Restaurant_ID, r.Name, r.City
HAVING AVG(rt.Overall_Rating) > 1.5;

SELECT * FROM HighlyRatedMexicanRestaurants;

--  Q9. What cuisines do customers prefer?
SELECT rc.Cuisine, COUNT(*) AS Total_Ratings
FROM restaurant_cuisines rc
JOIN ratings rt ON rc.Restaurant_ID = rt.Restaurant_ID
GROUP BY rc.Cuisine
ORDER BY Total_Ratings DESC
LIMIT 5;

--  Q10. Which consumers are most active?
SELECT Consumer_ID, COUNT(*) AS Total_Ratings_Given
FROM ratings
GROUP BY Consumer_ID
ORDER BY Total_Ratings_Given DESC
LIMIT 5;

