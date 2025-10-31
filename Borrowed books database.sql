DROP TABLE IF EXISTS Transactions;
DROP TABLE IF EXISTS Books;
DROP TABLE IF EXISTS Librarians;
DROP TABLE IF EXISTS Students;


-- Step 2: Define Tables

-- Students Table
CREATE TABLE Students (
    StudentID INT PRIMARY KEY,
    Name NVARCHAR(100) NOT NULL,
    Email NVARCHAR(100) NOT NULL UNIQUE,
    Phone NVARCHAR(15)
);
GO

-- Librarians Table
CREATE TABLE Librarians (
    LibrarianID INT PRIMARY KEY,
    Name NVARCHAR(100) NOT NULL,
    Email NVARCHAR(100) NOT NULL UNIQUE,
    Phone NVARCHAR(15)
);
GO

-- Books Table
CREATE TABLE Books (
    BookID INT PRIMARY KEY,
    Title NVARCHAR(200) NOT NULL,
    Author NVARCHAR(100) NOT NULL,
    ISBN NVARCHAR(20) NOT NULL UNIQUE,
    Genre NVARCHAR(50),
    Availability BIT NOT NULL
);
GO

-- Transactions Table
CREATE TABLE Transactions (
    TransactionID INT PRIMARY KEY,
    StudentID INT,
    BookID INT,
    TransactionDate DATETIME NOT NULL,
    ReturnDate DATETIME,
    FOREIGN KEY (StudentID) REFERENCES Students(StudentID),
    FOREIGN KEY (BookID) REFERENCES Books(BookID)
);
GO

-- Step 3: Data Population

-- Insert data into Students
INSERT INTO Students (StudentID, Name, Email, Phone) VALUES
(1, 'Alice Johnson', 'alice.johnson@gmail.com', '061-456-7890'),
(2, 'Bob Smith', 'bob.smith@gmail.com', '081-765-4321'),
(3, 'Charlie Brown', 'charlie.brown@gmail.com', '072-123-4567'),
(4, 'Diana Prince', 'diana.prince@gmail.com', '082-234-5678'),
(5, 'Ethan Hunt', 'ethan.hunt@gmail.com', '063-345-6789');

-- Insert data into Librarians
INSERT INTO Librarians (LibrarianID, Name, Email, Phone) VALUES
(1, 'Sarah Connor', 'sarah.connor@gmail.com', '062-123-4567'),
(2, 'John Doe', 'john.doe@gmail.com', '071-765-4321'),
(3, 'Bruce Wayne', 'bruce.wayne@gmail.com', '065-876-5432'),
(4, 'Clark Kent', 'clark.kent@gmail.com', '072-987-6543'),
(5, 'Peter Parker', 'peter.parker@gmail.com', '082-654-3210');

-- Insert data into Books
INSERT INTO Books (BookID, Title, Author, ISBN, Genre, Availability) VALUES
(1, '1984', 'George Orwell', '9780451524935', 'Dystopian', 1),
(2, 'The Great Gatsby', 'F. Scott Fitzgerald', '9780743273565', 'Classic', 1),
(3, 'To Kill a Mockingbird', 'Harper Lee', '9780061120084', 'Fiction', 1),
(4, 'The Catcher in the Rye', 'J.D. Salinger', '9780316769488', 'Fiction', 1),
(5, 'Moby Dick', 'Herman Melville', '9781503280786', 'Adventure', 1);

-- Insert data into Transactions
INSERT INTO Transactions (TransactionID, StudentID, BookID, TransactionDate, ReturnDate) VALUES
(1, 1, 1, '2023-10-01', NULL),  -- Alice borrows 1984
(2, 2, 2, '2023-10-02', NULL),  -- Bob borrows The Great Gatsby
(3, 1, 3, '2023-10-03', '2023-10-10'),  -- Alice borrows To Kill a Mockingbird and returns it
(4, 3, 4, '2023-10-05', NULL),  -- Charlie borrows The Catcher in the Rye
(5, 4, 5, '2023-10-06', NULL);  -- Diana borrows Moby Dick



-- 1. Retrieve student details who borrowed books in the last month
SELECT 
    S.StudentID, 
    S.Name, 
    S.Email, 
    T.TransactionDate 
FROM 
    Transactions T
JOIN 
    Students S ON T.StudentID = S.StudentID
WHERE 
    T.TransactionDate >= DATEADD(MONTH, -1, GETDATE());
GO

--S Find the most borrowed books
SELECT 
    B.Title, 
    COUNT(T.TransactionID) AS BorrowCount 
FROM 
    Books B
LEFT JOIN 
    Transactions T ON B.BookID = T.BookID
GROUP BY 
    B.Title
ORDER BY 
    BorrowCount DESC;s
GO

--  List overdue books
SELECT 
    B.Title, 
    S.Name AS Borrower, 
    T.ReturnDate 
FROM 
    Transactions T
JOIN 
    Books B ON T.BookID = B.BookID
JOIN 
    Students S ON T.StudentID = S.StudentID
WHERE 
    T.ReturnDate IS NULL AND 
    T.TransactionDate < DATEADD(DAY, -14, GETDATE());
GO

-- Update book availability after borrowing/returning

UPDATE Books 
SET Availability = 0 
WHERE BookID = 1;  -- Assuming BookID 1 is borrowed


UPDATE Books 
SET Availability = 1 
WHERE BookID = 1;  
GO

-- 5. Delete inactive student records
DELETE FROM Students 
WHERE StudentID NOT IN (SELECT DISTINCT StudentID FROM Transactions);
GO
