CREATE DATABASE MovieTicketBooking;

USE MovieTicketBooking;

CREATE TABLE Movies (
    MovieID INT PRIMARY KEY AUTO_INCREMENT,
    MovieName VARCHAR(100) NOT NULL,
    Genre VARCHAR(50),
    Language VARCHAR(30),
    Duration INT
);

CREATE TABLE Screens (
    ScreenID INT PRIMARY KEY AUTO_INCREMENT,
    ScreenName VARCHAR(50),
    Capacity INT
);

CREATE TABLE Shows (
    ShowID INT PRIMARY KEY AUTO_INCREMENT,
    MovieID INT,
    ScreenID INT,
    ShowDate DATE,
    ShowTime TIME,
    TicketPrice DECIMAL(8,2),

    FOREIGN KEY(MovieID)
    REFERENCES Movies(MovieID),

    FOREIGN KEY(ScreenID)
    REFERENCES Screens(ScreenID)
);

CREATE TABLE Customers (
    CustomerID INT PRIMARY KEY AUTO_INCREMENT,
    CustomerName VARCHAR(100),
    Phone VARCHAR(15),
    Email VARCHAR(100)
);

CREATE TABLE Seats (
    SeatID INT PRIMARY KEY AUTO_INCREMENT,
    ScreenID INT,
    SeatNumber VARCHAR(10),
    Status VARCHAR(20) DEFAULT 'Available',

    FOREIGN KEY(ScreenID)
    REFERENCES Screens(ScreenID)
);

CREATE TABLE Bookings (
    BookingID INT PRIMARY KEY AUTO_INCREMENT,
    CustomerID INT,
    ShowID INT,
    SeatID INT,
    BookingDate DATE,

    FOREIGN KEY(CustomerID)
    REFERENCES Customers(CustomerID),

    FOREIGN KEY(ShowID)
    REFERENCES Shows(ShowID),

    FOREIGN KEY(SeatID)
    REFERENCES Seats(SeatID)
);

CREATE TABLE Payments (
    PaymentID INT PRIMARY KEY AUTO_INCREMENT,
    BookingID INT,
    Amount DECIMAL(8,2),
    PaymentMethod VARCHAR(30),
    PaymentStatus VARCHAR(20),

    FOREIGN KEY(BookingID)
    REFERENCES Bookings(BookingID)
);

INSERT INTO Movies(MovieName,Genre,Language,Duration)
VALUES
('Leo','Action','Tamil',165),
('Jawan','Action','Hindi',170),
('Avatar 2','Sci-Fi','English',190);

INSERT INTO Screens(ScreenName,Capacity)
VALUES
('Screen-1',120),
('Screen-2',150);

INSERT INTO Customers(CustomerName,Phone,Email)
VALUES
('Rahul','9876543210','rahul@gmail.com'),
('Priya','9876543211','priya@gmail.com');

INSERT INTO Shows(MovieID,ScreenID,ShowDate,ShowTime,TicketPrice)
VALUES
(1,1,'2026-07-01','10:00:00',200),
(2,2,'2026-07-01','18:00:00',250);

INSERT INTO Seats(ScreenID,SeatNumber)
VALUES
(1,'A1'),
(1,'A2'),
(2,'B1'),
(2,'B2');

INSERT INTO Bookings(CustomerID,ShowID,SeatID,BookingDate)
VALUES
(1,1,1,CURDATE()),
(2,2,3,CURDATE());

INSERT INTO Payments(BookingID,Amount,PaymentMethod,PaymentStatus)
VALUES
(1,200,'UPI','Paid'),
(2,250,'Card','Paid');

INSERT INTO Movies(MovieName,Genre,Language,Duration)
VALUES('Coolie','Action','Tamil',170);

SELECT * FROM Movies;

UPDATE Movies
SET Duration=175
WHERE MovieID=1;

DELETE FROM Movies
WHERE MovieID=4;

SELECT
c.CustomerName,
m.MovieName,
s.ShowDate,
s.ShowTime,
st.SeatNumber
FROM Bookings b
JOIN Customers c
ON b.CustomerID=c.CustomerID

JOIN Shows s
ON b.ShowID=s.ShowID

JOIN Movies m
ON s.MovieID=m.MovieID

JOIN Seats st
ON b.SeatID=st.SeatID;

SELECT COUNT(*) AS TotalBookings
FROM Bookings;

SELECT SUM(Amount) AS TotalRevenue
FROM Payments;

SELECT AVG(TicketPrice)
FROM Shows;

SELECT MAX(TicketPrice)
FROM Shows;

SELECT MIN(TicketPrice)
FROM Shows;

SELECT
MovieID,
COUNT(*) AS TotalShows
FROM Shows
GROUP BY MovieID;

SELECT
MovieID,
COUNT(*) AS TotalShows
FROM Shows
GROUP BY MovieID
HAVING COUNT(*)>0;

SELECT MovieName
FROM Movies
WHERE MovieID IN
(
SELECT MovieID
FROM Shows
WHERE TicketPrice >
(
SELECT AVG(TicketPrice)
FROM Shows
)
);

CREATE VIEW BookingDetails AS

SELECT
c.CustomerName,
m.MovieName,
st.SeatNumber,
p.Amount

FROM Bookings b

JOIN Customers c
ON b.CustomerID=c.CustomerID

JOIN Shows s
ON b.ShowID=s.ShowID

JOIN Movies m
ON s.MovieID=m.MovieID

JOIN Seats st
ON b.SeatID=st.SeatID

JOIN Payments p
ON b.BookingID=p.BookingID;

SELECT * FROM BookingDetails;

DELIMITER //

CREATE PROCEDURE GetMovieDetails()

BEGIN

SELECT *
FROM Movies;

END //

DELIMITER ;

CALL GetMovieDetails();

DELIMITER //

CREATE FUNCTION GST(price DECIMAL(8,2))

RETURNS DECIMAL(8,2)

DETERMINISTIC

BEGIN

RETURN price*1.18;

END //

DELIMITER ;

SELECT
MovieName,
GST(TicketPrice)

FROM Movies
JOIN Shows
ON Movies.MovieID=Shows.MovieID;

DELIMITER //

CREATE TRIGGER SeatBooked

AFTER INSERT

ON Bookings

FOR EACH ROW

BEGIN

UPDATE Seats

SET Status='Booked'

WHERE SeatID=NEW.SeatID;

END //

DELIMITER ;

START TRANSACTION;

INSERT INTO Customers(CustomerName,Phone,Email)
VALUES
('Kumar','9876543222','kumar@gmail.com');

COMMIT;

START TRANSACTION;

DELETE FROM Movies
WHERE MovieID=2;

ROLLBACK;

SELECT
MovieID,
TicketPrice,

RANK() OVER
(ORDER BY TicketPrice DESC) AS MovieRank

FROM Shows;

SELECT
PaymentID,
Amount,

SUM(Amount)
OVER
(ORDER BY PaymentID) AS RunningRevenue

FROM Payments;

CREATE INDEX idx_movie
ON Movies(MovieName);

CREATE INDEX idx_customer
ON Customers(CustomerName);

