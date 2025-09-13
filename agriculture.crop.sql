
CREATE TABLE agriculture.crop (
    Dist_Code INT,
    Year INT,
    State_Code INT,
    State_Name VARCHAR(100),
    Dist_Name VARCHAR(100),
    RICE_AREA_1000ha FLOAT,
    RICE_PRODUCTION_1000tons FLOAT,
    RICE_YIELD_kg_per_ha FLOAT,
    WHEAT_AREA_1000ha FLOAT,
    WHEAT_PRODUCTION_1000tons FLOAT,
    WHEAT_YIELD_kg_per_ha FLOAT,
    KHARIF_SORGHUM_AREA_1000ha FLOAT,
    KHARIF_SORGHUM_PRODUCTION_1000tons FLOAT,
    KHARIF_SORGHUM_YIELD_kg_per_ha FLOAT,
    RABI_SORGHUM_AREA_1000ha FLOAT,
    RABI_SORGHUM_PRODUCTION_1000tons FLOAT,
    RABI_SORGHUM_YIELD_kg_per_ha FLOAT,
    SORGHUM_AREA_1000ha FLOAT,
    SORGHUM_PRODUCTION_1000tons FLOAT,
    SORGHUM_YIELD_kg_per_ha FLOAT,
    PEARL_MILLET_AREA_1000ha FLOAT,
    PEARL_MILLET_PRODUCTION_1000tons FLOAT,
    PEARL_MILLET_YIELD_kg_per_ha FLOAT,
    MAIZE_AREA_1000ha FLOAT,
    MAIZE_PRODUCTION_1000tons FLOAT,
    MAIZE_YIELD_kg_per_ha FLOAT,
    FINGER_MILLET_AREA_1000ha FLOAT,
    FINGER_MILLET_PRODUCTION_1000tons FLOAT,
    FINGER_MILLET_YIELD_kg_per_ha FLOAT,
    BARLEY_AREA_1000ha FLOAT,
    BARLEY_PRODUCTION_1000tons FLOAT,
    BARLEY_YIELD_kg_per_ha FLOAT,
    CHICKPEA_AREA_1000ha FLOAT,
    CHICKPEA_PRODUCTION_1000tons FLOAT,
    CHICKPEA_YIELD_kg_per_ha FLOAT,
    PIGEONPEA_AREA_1000ha FLOAT,
    PIGEONPEA_PRODUCTION_1000tons FLOAT,
    PIGEONPEA_YIELD_kg_per_ha FLOAT,
    MINOR_PULSES_AREA_1000ha FLOAT,
    MINOR_PULSES_PRODUCTION_1000tons FLOAT,
    MINOR_PULSES_YIELD_kg_per_ha FLOAT,
    GROUNDNUT_AREA_1000ha FLOAT,
    GROUNDNUT_PRODUCTION_1000tons FLOAT,
    GROUNDNUT_YIELD_kg_per_ha FLOAT,
    SESAMUM_AREA_1000ha FLOAT,
    SESAMUM_PRODUCTION_1000tons FLOAT,
    SESAMUM_YIELD_kg_per_ha FLOAT,
    RAPESEED_MUSTARD_AREA_1000ha FLOAT,
    RAPESEED_MUSTARD_PRODUCTION_1000tons FLOAT,
    RAPESEED_MUSTARD_YIELD_kg_per_ha FLOAT,
    SAFFLOWER_AREA_1000ha FLOAT,
    SAFFLOWER_PRODUCTION_1000tons FLOAT,
    SAFFLOWER_YIELD_kg_per_ha FLOAT,
    CASTOR_AREA_1000ha FLOAT,
    CASTOR_PRODUCTION_1000tons FLOAT,
    CASTOR_YIELD_kg_per_ha FLOAT,
    LINSEED_AREA_1000ha FLOAT,
    LINSEED_PRODUCTION_1000tons FLOAT,
    LINSEED_YIELD_kg_per_ha FLOAT,
    SUNFLOWER_AREA_1000ha FLOAT,
    SUNFLOWER_PRODUCTION_1000tons FLOAT,
    SUNFLOWER_YIELD_kg_per_ha FLOAT,
    SOYABEAN_AREA_1000ha FLOAT,
    SOYABEAN_PRODUCTION_1000tons FLOAT,
    SOYABEAN_YIELD_kg_per_ha FLOAT,
    OILSEEDS_AREA_1000ha FLOAT,
    OILSEEDS_PRODUCTION_1000tons FLOAT,
    OILSEEDS_YIELD_kg_per_ha FLOAT,
    SUGARCANE_AREA_1000ha FLOAT,
    SUGARCANE_PRODUCTION_1000tons FLOAT,
    SUGARCANE_YIELD_kg_per_ha FLOAT,
    COTTON_AREA_1000ha FLOAT,
    COTTON_PRODUCTION_1000tons FLOAT,
    COTTON_YIELD_kg_per_ha FLOAT,
    FRUITS_AREA_1000ha FLOAT,
    VEGETABLES_AREA_1000ha FLOAT,
    FRUITS_VEGETABLES_AREA_1000ha FLOAT,
    POTATOES_AREA_1000ha FLOAT,
    ONION_AREA_1000ha FLOAT,
    FODDER_AREA_1000ha FLOAT
);

   select * from agriculture.crop;
   
##1.Year-wise Trend of Rice Production Across States (Top 3)##
-- Step 1: Find top 3 states
SELECT c.Year,
       c.State_Name,
       SUM(c.RICE_PRODUCTION_1000tons) AS Rice_Production
FROM agriculture.crop c
JOIN (
    SELECT State_Name
    FROM agriculture.crop
    GROUP BY State_Name
    ORDER BY SUM(RICE_PRODUCTION_1000tons) DESC
    LIMIT 3
) t ON c.State_Name = t.State_Name
GROUP BY c.Year, c.State_Name
ORDER BY c.Year, c.State_Name;

##2.Top 5 Districts by Wheat Yield Increase Over the Last 5 Years##
SELECT 
    Dist_Name,
    MIN(Year) AS start_year,
    MAX(Year) AS end_year,
    MIN(WHEAT_YIELD_kg_per_ha) AS start_yield,
    MAX(WHEAT_YIELD_kg_per_ha) AS end_yield,
    (MAX(WHEAT_YIELD_kg_per_ha) - MIN(WHEAT_YIELD_kg_per_ha)) AS yield_increase
FROM agriculture.crop
WHERE Year >= (SELECT MAX(Year) - 4 FROM agriculture.crop) 
GROUP BY Dist_Name
ORDER BY yield_increase DESC
LIMIT 5;

##3.States with the Highest Growth in Oilseed Production (5-Year Growth Rate)##
SELECT 
    State_Name,
    MIN(Year) AS start_year,
    MAX(Year) AS end_year,
    MIN(OILSEEDS_PRODUCTION_1000tons) AS start_production,
    MAX(OILSEEDS_PRODUCTION_1000tons) AS end_production,
    ROUND(
        ((MAX(OILSEEDS_PRODUCTION_1000tons) - MIN(OILSEEDS_PRODUCTION_1000tons)) / 
         NULLIF(MIN(OILSEEDS_PRODUCTION_1000tons),0) * 100), 2
    ) AS growth_rate_percent
FROM agriculture.crop
WHERE Year >= (SELECT MAX(Year) - 4 FROM agriculture.crop)   -- last 5 years
GROUP BY State_Name
ORDER BY growth_rate_percent DESC
LIMIT 5;

##4.District-wise Correlation Between Area and Production for Major Crops (Rice, Wheat, and Maize)##
SELECT 
    Dist_Name,
    (
        (COUNT(*) * SUM(RICE_AREA_1000ha * RICE_PRODUCTION_1000tons) 
         - SUM(RICE_AREA_1000ha) * SUM(RICE_PRODUCTION_1000tons))
        /
        SQRT(
            (COUNT(*) * SUM(RICE_AREA_1000ha * RICE_AREA_1000ha) - POWER(SUM(RICE_AREA_1000ha), 2)) *
            (COUNT(*) * SUM(RICE_PRODUCTION_1000tons * RICE_PRODUCTION_1000tons) - POWER(SUM(RICE_PRODUCTION_1000tons), 2))
        )
    ) AS correlation
FROM agriculture.crop
GROUP BY Dist_Name;

##5.Yearly Production Growth of Cotton in Top 5 Cotton Producing States#
SELECT 
    State_Name,
    MIN(Year) AS start_year,
    MAX(Year) AS end_year,
    MIN(COTTON_PRODUCTION_1000tons) AS start_production,
    MAX(COTTON_PRODUCTION_1000tons) AS end_production,
    ROUND(
        ((MAX(COTTON_PRODUCTION_1000tons) - MIN(COTTON_PRODUCTION_1000tons)) / 
         NULLIF(MIN(COTTON_PRODUCTION_1000tons),0) * 100), 2
    ) AS growth_rate
FROM agriculture.crop
GROUP BY State_Name
ORDER BY growth_rate DESC
LIMIT 5;

##6.Districts with the Highest Groundnut Production in 2017
SELECT 
    Dist_Name,
    SUM(`GROUNDNUT_PRODUCTION_1000tons`) AS total_groundnut
FROM agriculture.crop
WHERE Year = 2017
GROUP BY Dist_Name
ORDER BY total_groundnut DESC
LIMIT 10;

##7.Annual Average Maize Yield Across All States#
SELECT 
    State_Name,
    Year,
    ROUND(AVG(MAIZE_YIELD_Kg_per_ha), 2) AS avg_maize_yield
FROM agriculture.crop
GROUP BY Year, State_Name
ORDER BY Year, avg_maize_yield DESC;

##8.Total Area Cultivated for Oilseeds in Each State##
select sum(OILSEEDS_AREA_1000ha),state_name from agriculture.crop
group by state_name

##9.Districts with the Highest Rice Yield
SELECT 
    Dist_Name,
    State_Name,
    ROUND(AVG(RICE_YIELD_kg_per_ha), 2) AS avg_rice_yield
FROM agriculture.crop
WHERE RICE_YIELD_kg_per_ha > 0   
GROUP BY Dist_Name, State_Name
ORDER BY avg_rice_yield DESC
LIMIT 10;

##10.Compare the Production of Wheat and Rice for the Top 5 States Over 10 Years##
SELECT 
    c.Year,
    c.State_Name,
    SUM(c.RICE_PRODUCTION_1000tons) AS rice_production,
    SUM(c.WHEAT_PRODUCTION_1000tons) AS wheat_production
FROM agriculture.crop c
JOIN (
    SELECT State_Name,
           SUM(RICE_PRODUCTION_1000tons + WHEAT_PRODUCTION_1000tons) AS total_prod
    FROM agriculture.crop
    GROUP BY State_Name
    ORDER BY total_prod DESC
    LIMIT 5
) AS top5
ON c.State_Name = top5.State_Name
GROUP BY c.Year, c.State_Name
ORDER BY c.Year, c.State_Name;

