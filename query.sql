----------------------------------------------------------------------------------------------------------
---------------------------------------------------------------------------------------------------------
------------------------------------------Create database------------------------------------------------
create database footballTickets
------------------------------Creating tables and inserting data-----------------------------------------
--Create tables
create table users (
  user_id serial primary key,
  full_name varchar(255) not null,
  email varchar(255) unique,
  role varchar(50) check (role IN ('Football Fan', 'Ticket Manager')),
  phone_number text
);

insert into users (full_name, email, role, phone_number)
values 
('Tanvir Rahman', 'tanvir@mail.com', 'Football Fan', '+8801711111111'),
('Asif Haque', 'asif@mail.com', 'Football Fan', '+8801722222222'),
('Sajjad Rahman', 'sajjad@mail.com', 'Ticket Manager', '+8801733333333'),
('Jannat Ara', 'jannat@mail.com', 'Football Fan', NULL);

--create Match table
create table matches (
  match_id int primary key,
  fixture varchar(255),
  tournament_category varchar(255),
  base_ticket_price int check (base_ticket_price >= 0),
  match_status varchar(50) check (match_status IN ('Available', 'Selling Fast', 'Sold Out','Postponed'))
);
insert into matches (match_id,fixture, tournament_category, base_ticket_price, match_status)
values
(101,'Real Madrid vs Barcelona', 'Champions League', 150, 'Available'),
(102,'Man City vs Liverpool', 'Premier League', 120, 'Selling Fast'),
(103,'Bayern Munich vs PSG', 'Champions League', 130, 'Available'),
(104,'AC Milan vs Inter Milan', 'Serie A', 90, 'Sold Out'),
(105,'Juventus vs Roma', 'Serie A', 80, 'Available');

--create bookings table
create table bookings (
  booking_id int primary key,
  user_id int references users(user_id),
  match_id int references matches(match_id),
  seat_number varchar(50),
  payment_status varchar(50) check (payment_status IN ('Confirmed', 'Pending','Cancelled','Refunded')),
  total_cost int CHECK (total_cost >= 0) 
)


insert into bookings (booking_id,user_id, match_id, seat_number, payment_status, total_cost)
values
(501,1, 101, 'A-12', 'Confirmed', 150),
(502,1, 102, 'B-04', 'Confirmed', 120),
(503,2, 101, 'A-13', 'Confirmed', 150),
(504,2, 101, 'A-14', 'Pending', 150),
(505,3, 102, 'C-20', 'Pending', 120);

------------------------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------------------
------------------------------Start answering the questions-------------------------------------------
--Query 1: Retrieve all upcoming football matches belonging to the 'Champions League' 
--Query 1: Retrieve all upcoming football matches belonging to the 'Champions League' 
--where the match status is 'Available'.
select match_id,fixture,base_ticket_price from matches 
where tournament_category = 'Champions League'
and match_status = 'Available'

--Query 2: Search for all users whose full names start with 'Tanvir' or contain the
--phrase 'Haque' (case-insensitive).
select full_name,email from users
where full_name like 'Tanvir%' or full_name like '%Haque'

--Query 3: Retrieve all booking records where the payment status is missing (NULL),
--replacing the empty result with 'Action Required'.
select booking_id,
    user_id,
    match_id, coalesce(payment_status,'Action Required') as Payment_status from bookings
  where payment_status is null

--Query 4: Retrieve match booking details along with the User's full name 
--and the scheduled Match fixture teams.
select booking_id,full_name,fixture,total_cost 
  from bookings 
inner join users
using(user_id)
inner join matches
using(match_id);

--Query 5: Display a comprehensive list of all users and their booking IDs, 
--ensuring that fans who have never bought a ticket are still listed.
select user_id,full_name,booking_id
from users
left join bookings
using(user_id)

--Query 6: Find all ticket bookings where the total cost is strictly higher than 
--the average cost of all ticket bookings.
  --select avg(total_cost) from bookings
select booking_id,match_id,total_cost
from bookings
where total_cost > (select avg(total_cost) from bookings)

--Query 7: Retrieve the top 2 most expensive matches sorted by base ticket price, 
  --skipping the absolute highest premium match.
select match_id,fixture,base_ticket_price
from matches
order by base_ticket_price desc
limit 2 offset 1;