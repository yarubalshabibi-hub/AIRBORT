use Airbort

IF OBJECT_ID('FlightCrew', 'U') IS NOT NULL DROP TABLE FlightCrew;
IF OBJECT_ID('Booking',    'U') IS NOT NULL DROP TABLE Booking;
IF OBJECT_ID('Flight',     'U') IS NOT NULL DROP TABLE Flight;
IF OBJECT_ID('Passenger',  'U') IS NOT NULL DROP TABLE Passenger;
IF OBJECT_ID('CrewMember', 'U') IS NOT NULL DROP TABLE CrewMember;
IF OBJECT_ID('Aircraft',   'U') IS NOT NULL DROP TABLE Aircraft;
IF OBJECT_ID('Airport',    'U') IS NOT NULL DROP TABLE Airport;

CREATE TABLE Airport (
    AirportID  INT          IDENTITY(1,1) PRIMARY KEY,
    IATACode   VARCHAR(3)   NOT NULL UNIQUE,
    Name       VARCHAR(100) NOT NULL,
    City       VARCHAR(100) NOT NULL,
    Country    VARCHAR(100) NOT NULL
);

CREATE TABLE Aircraft (
    AircraftID         INT         IDENTITY(1,1) PRIMARY KEY,
    RegistrationNumber VARCHAR(20) NOT NULL UNIQUE,
    Model              VARCHAR(50) NOT NULL,
    Manufacturer       VARCHAR(50) NOT NULL,
    Capacity           INT         NOT NULL CHECK (Capacity > 0),
    YearOfManufacture  INT
);
CREATE TABLE Flight (
    FlightID             INT         IDENTITY(1,1) PRIMARY KEY,
    FlightNumber         VARCHAR(10) NOT NULL UNIQUE,
    DepartureDateTime    DATETIME    NOT NULL,
    ArrivalDateTime      DATETIME    NOT NULL,
    Status               VARCHAR(20) NOT NULL DEFAULT 'Scheduled',
    AircraftID           INT         NOT NULL,
    OriginAirportID      INT         NOT NULL,
    DestinationAirportID INT         NOT NULL,

    CONSTRAINT CHK_Flight_Status
        CHECK (Status IN ('Scheduled','Delayed','Cancelled','Completed')),
    CONSTRAINT CHK_Flight_Arrival
        CHECK (ArrivalDateTime > DepartureDateTime),
    CONSTRAINT FK_Flight_Aircraft
        FOREIGN KEY (AircraftID) REFERENCES Aircraft(AircraftID)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT FK_Flight_Origin
        FOREIGN KEY (OriginAirportID) REFERENCES Airport(AirportID)
        ON DELETE NO ACTION ON UPDATE NO ACTION,
    CONSTRAINT FK_Flight_Destination
        FOREIGN KEY (DestinationAirportID) REFERENCES Airport(AirportID)
        ON DELETE NO ACTION ON UPDATE NO ACTION
);
CREATE TABLE Passenger (
    PassengerID INT          IDENTITY(1,1) PRIMARY KEY,
    NationalID  VARCHAR(20)  NOT NULL UNIQUE,
    FullName    VARCHAR(100) NOT NULL,
    Email       VARCHAR(100) NOT NULL UNIQUE,
    Phone       VARCHAR(20),
    Nationality VARCHAR(50)  NOT NULL,
    DateOfBirth DATE         NOT NULL
);
CREATE TABLE Booking (
    BookingID   INT           IDENTITY(1,1) PRIMARY KEY,
    SeatNumber  VARCHAR(5)    NOT NULL,
    Class       VARCHAR(10)   NOT NULL,
    Price       DECIMAL(10,2) NOT NULL CHECK (Price > 0),
    BookingDate DATE          NOT NULL DEFAULT GETDATE(),
    PassengerID INT           NOT NULL,
    FlightID    INT           NOT NULL,

    CONSTRAINT CHK_Booking_Class
        CHECK (Class IN ('Economy','Business','First')),
    CONSTRAINT FK_Booking_Passenger
        FOREIGN KEY (PassengerID) REFERENCES Passenger(PassengerID)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT FK_Booking_Flight
        FOREIGN KEY (FlightID) REFERENCES Flight(FlightID)
        ON DELETE CASCADE ON UPDATE CASCADE
);
CREATE TABLE CrewMember (
    CrewMemberID  INT          IDENTITY(1,1) PRIMARY KEY,
    FullName      VARCHAR(100) NOT NULL,
    Role          VARCHAR(20)  NOT NULL,
    LicenseNumber VARCHAR(20)  NOT NULL UNIQUE,

    CONSTRAINT CHK_CrewMember_Role
        CHECK (Role IN ('Pilot','Co-Pilot','Flight Attendant','Engineer'))
);
CREATE TABLE FlightCrew (
    FlightID     INT NOT NULL,
    CrewMemberID INT NOT NULL,

    PRIMARY KEY (FlightID, CrewMemberID),

    CONSTRAINT FK_FlightCrew_Flight
        FOREIGN KEY (FlightID) REFERENCES Flight(FlightID)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT FK_FlightCrew_Crew
        FOREIGN KEY (CrewMemberID) REFERENCES CrewMember(CrewMemberID)
        ON DELETE CASCADE ON UPDATE CASCADE
);