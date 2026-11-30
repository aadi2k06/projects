create database Ev_charging_analaysis;
use Ev_charging_analaysis;
create table stations(
Station_ID	varchar(10) primary key,
Station_Name varchar(50),
City varchar(50),
State varchar(50),
Zone varchar(30),
Station_Type varchar(50),
Installation_Date	date,
Latitude decimal(10,5),	
Longitude	decimal(10,5),
Capacity_kW	 int,
Operating_Status varchar(30)
);
create table cahrgers(
Charger_ID	varchar(10) primary key,
Station_ID	varchar(10),
Charger_Model	varchar(100),
Connector_Type	varchar(50),
Charger_Power_kW	int,
Commission_Date	 date,
Warranty_Years	int,
Charger_Status varchar(30),
Foreign key(Station_ID) references stations (Station_ID)
);

create table Customers(
Customer_ID	varchar(10) primary key,
Customer_Segment varchar(50),	
Vehicle_Type varchar(50),
Membership_Tier	 varchar(30),
Registration_Date	date,
Home_City varchar(50)

);
create	table transactions (

Transaction_ID varchar(15) primary key,
Station_ID varchar(50),	
Charger_ID	varchar(50),
Customer_ID	varchar(50),
Session_Start	datetime,
Session_End datetime,
Charging_Duration_Min int,
Energy_Consumed_kWh decimal(10,2),
Charging_Rate_per_kWh	decimal(10,2),
Gross_Revenue decimal (12,2),
Discount_Amount	decimal(12,2),
Net_Revenue	decimal(12,2),
Electricity_Rate_per_kWh	decimal(10,2),
Electricity_Cost	decimal(12,2),
Payment_Mode	varchar(30),
Transaction_Status	varchar(30),
Failure_Reason	varchar(100),
energy_missing	boolean,
missing_Rate	boolean,
Charging_hrs	int,
Charging_month	varchar(10),
profit	decimal(12,2),
profit_margin	decimal(10,2),
Revenue_Eligible boolean,
foreign key(Station_ID)references stations (Station_ID),
foreign key(Customer_ID)references  Customers(Customer_ID),
foreign key(Charger_ID)references  cahrgers(Charger_ID)
);
create table Maintenance(
Maintenance_ID varchar(20) primary key	,
Charger_ID	varchar(10),
Station_ID	varchar(10),
Issue_Category	varchar(100),
Reported_Date	date,
Resolved_Date	date,
Downtime_Hours	decimal(10,2),
Maintenance_Cost decimal(10,2),	
Priority	varchar(30),
Resolution_Status varchar(30),
foreign key(Station_ID)references stations (Station_ID),
foreign key(Charger_ID)references  cahrgers(Charger_ID)
);


create table electricity_cost(
Tariff_ID	varchar(10) primary key,
City	varchar(50),
State	varchar(50),
Tariff_Month	varchar(50),
Electricity_Rate_per_kWh decimal(10,2),	
Demand_Charge_per_kW decimal(10,2)

);

select count(*) from transactions;
-- total completed transactions --
select count(*)  as total_transactions_completed from transactions
where Transaction_Status = 'Completed';
-- total revenue 
select 
	sum(Net_Revenue) as Total_Revenue
from Transactions
where Transaction_Status = 'Completed';
-- total energy consumption
select sum(Energy_Consumed_KWh) as Total_Enery_Consumed
from transactions 
where Transaction_Status ='completed' and Energy_Consumed_KWh is not null;

-- total Electricity_Cost
select sum(Electricity_Cost) as total_Electricity_cost
from transactions
where Transaction_Status = 'Completed';

-- Overall Profit
select 
	sum(Net_Revenue) as Revenue,
    sum(Electricity_Cost) as Electricity_Cost,
    sum(Net_Revenue-Electricity_Cost) as profit
from transactions
where transaction_status = 'completed';

-- city wise revenue analysis
select 
	s.city,
    sum(t.net_revenue) as total_revenue
from transactions t
inner join stations s
	on t.station_id = s.station_id
where t.transaction_status = 'completed'
group by s.city
order by total_revenue DESC;

-- top 10 revenue generating stations
select 
	s.station_id,
    s.station_name,
    s.city,
    sum(t.net_revenue) as total_revenue
from transactions t
inner join stations s
	on t.station_id = s.station_id
where t.transaction_status = 'completed'
group by 
	s.station_id,
    s.station_name,
    s.city
order by Total_revenue
limit 10;

-- charger_wise energy consumed
select 
	c.charger_id,
    c.charger_model,
    sum(t.energy_consumed_KWh) as total_energy
from cahrgers c
inner join transactions t
	on c.charger_id = t.charger_id
where t.transaction_status ='completed'
group by 
	c.charger_id,
    c.charger_model
order by total_energy DESC;

-- payment mode analysis
select 
	payment_mode,
    count(*) AS toatl_transactions,
    sum(net_revenue) as total_revenue
from transactions
where transaction_status ='completed'
group by payment_mode
order by total_revenue DESC;

-- high revenue stations
SELECT
    Station_ID,
    SUM(Net_Revenue) AS total_revenue
FROM transactions
WHERE Transaction_Status = 'Completed'
GROUP BY Station_ID
HAVING SUM(Net_Revenue) > 50000 
ORDER BY total_revenue DESC;

-- maintanince cost by charger
select 
	charger_id,
    count(*) as total_issues,
    sum(Maintenance_Cost) as total_maintenance_cost,
    sum(downtime_hours) as total_downtime
from maintenance
group by Charger_ID
order by total_maintenance_cost desc;

-- most common issues
select 
	Issue_Category,
    count(*) as Issue_Count
from maintenance
group by Issue_category
order by Issue_Count DESC;

-- city wise maintenace cost
select 
	s.city,
    sum(m.maintenance_cost) as total_maintenance_cost
from maintenance m
join stations s
	on m.station_id = s.station_id
group by s.city
order by total_maintenance_cost desc;


    




