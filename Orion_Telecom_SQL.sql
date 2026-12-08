create table plans(
plan_id integer primary key,
plan_name varchar(50),
monthly_fee numeric(10,2),
data_gb integer,
contract_months integer);

create table subscribers(
subscriber_id integer primary key,
signup_date date,
plan_id integer,
region varchar(50),
age integer ,
gender varchar(50),
contract_type varchar(30),
payment_method varchar(30),
acquisition_channel varchar(30),
churned integer,
churn_month date,
Foreign key(plan_id) references plans(plan_id));

create table monthly_usage(
subscriber_id integer,
month date,
data_gb_used numeric(10,2),
voice_minutes integer,
sms_count integer,
bill_amount numeric(10,2),
paid_on_time integer,
primary key (subscriber_id, month),
foreign key (subscriber_id) references subscribers(subscriber_id));

create table support_tickets(
ticket_id integer primary key,
subscriber_id integer,
opened_at Timestamp,
category varchar(50),
resolved_at timestamp,
resolution_hours numeric(10,2),
csat integer,
foreign key(subscriber_id) references subscribers(subscriber_id));


create table campaigns(
campaign_id integer primary key,
campaign_name varchar(100),
channel varchar(50),
start_date date,
end_date date,
budget numeric(10,2));

create table leads(
lead_id integer primary key,
created_at timestamp,
source varchar(50),
campaign_id integer,
region varchar(50),
lead_score numeric(10,2),
status varchar(30),
converted_at timestamp,
converted_subscriber_id integer,
foreign key (campaign_id) references campaigns(campaign_id),
foreign key (converted_subscriber_id) references subscribers(subscriber_id));


SELECT 'plans' AS table_name, COUNT(*) AS total_records
FROM plans

UNION ALL

SELECT 'subscribers', COUNT(*)
FROM subscribers

UNION ALL

SELECT 'monthly_usage', COUNT(*)
FROM monthly_usage

UNION ALL

SELECT 'support_tickets', COUNT(*)
FROM support_tickets

UNION ALL

SELECT 'campaigns', COUNT(*)
FROM campaigns

UNION ALL

SELECT 'leads', COUNT(*)
FROM leads;


--Find the total number of subscribers in each region and display the regions in descending order 
--of subscriber count.

select region, count(subscriber_id) as number_of_subscriber from subscribers
group by region
order by number_of_subscriber desc;

--Find the number of subscribers registered under each plan. Display the plan name and subscriber count, 
--sorted from highest to lowest.

select p.plan_name, count(s.subscriber_id) as total_subscribers from subscribers as s
inner join plans as p
on s.plan_id = p.plan_id
group by p.plan_name
order by total_subscribers desc;

--Calculate the total monthly revenue using the monthly_usage table.

select month, sum(bill_amount) as total_monthly_revenue from monthly_usage
group by month
order by month asc;

--Calculate the average monthly data consumption for each subscription plan

select p.plan_name, avg(data_gb_used) as average_monthly_data from plans as p
inner join subscribers as s
on p.plan_id = s.plan_id
inner join monthly_usage as m
on s.subscriber_id = m.subscriber_id
group by p.plan_name
order by average_monthly_data;


--Calculate the overall churn rate using the subscribers table.

with cte as
(select count(subscriber_id) as total_subscribers,
sum(case
when churned=1 then + churned
else 0
end) as total_churned from subscribers)
select total_subscribers, total_churned, round((total_churned*100.0/total_subscribers),2)
as churn_rate from cte;


--Calculate the churn rate separately for each contract type.

select contract_type, round(sum(case
when churned=1 then +churned
else 0
end)*100.0/count(subscriber_id),2) as churn_rate,count(subscriber_id) as total_subscribers,
sum(case
when churned = 1 then +churned
else 0
end) as total_churned from subscribers 
group by contract_type
order by churn_rate desc;

--Write an SQL query to calculate the total number of support tickets, average resolution time (hours), and 
--average customer satisfaction score (CSAT) for each ticket category.

select category ,count(ticket_id) as total_tickets, round(avg(resolution_hours),3) as avg_resolution_time,
round(avg(csat),3) from support_tickets
group by category
order by avg_resolution_time desc;


--Write an SQL query to identify the top 3 support ticket categories with the highest number of tickets.

select category, count(ticket_id) as total_tickets from support_tickets
group by category
order by total_tickets desc limit 3;

--Write an SQL query to calculate the total leads, converted leads, and lead conversion rate (%) for each 
--acquisition source.

select source, count(lead_id) as total_leads, count(converted_at)  as total_converted_lead,
round(count(converted_at)*100.0/count(lead_id),2) as lead_conversion_rate from leads
group by source
order by lead_conversion_rate desc;


--Write an SQL query to identify the top 3 marketing campaigns based on the number of converted leads.

select c.campaign_name,count(l.lead_id) as total_lead, count(l.converted_at) as total_converted_lead,
round(count(l.converted_at)*100.0/count(l.lead_id),2) as lead_conversion_rate from campaigns as c
inner join leads as l
on c.campaign_id = l.campaign_id
group by c.campaign_name
order by lead_conversion_rate desc
limit 3;











