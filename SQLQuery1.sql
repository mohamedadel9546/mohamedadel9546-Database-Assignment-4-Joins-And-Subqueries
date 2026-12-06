




-- TASK 1
SELECT
C.Code,
C.Title,
D.Name AS DEPARTMENTNAME,
C.CreditHours,
C.Price
FROM [academic].[Courses] AS C
INNER JOIN  [academic].[Departments] AS D
ON C.DepartmentId=D.Id
WHERE  C.IsActive=1
ORDER BY C.Price DESC,C.Code

-- TASK 2


SELECT
D.Code AS DEPTCODE,
D.Name AS DEPARTMENT,
C.Code AS COURSECODE,
CASE
WHEN C.Title IS NULL THEN 'No Courses Available'
ELSE  C.Title
END AS COURSE
FROM [academic].[Departments] AS D
LEFT JOIN [academic].[Courses] AS C
ON C.DepartmentId=D.Id
ORDER BY DEPARTMENT,COURSE

-- TASK 3

SELECT
S.StudentNumber,
CONCAT(U.FirstName,' ',U.LastName) AS FULLNAME,
U.Email AS EMAIL,
CASE
WHEN U.PhoneNumber IS NULL THEN 'Not Provided'
ELSE U.PhoneNumber 
END AS PHONE,
(S.AdmissionDate) AS Admitted,
DATEDIFF(DAY,S.AdmissionDate,SYSUTCDATETIME()) AS [Days Since Admission],
 S.CurrentGpa AS GPA
FROM [identity].[StudentProfiles] AS S
INNER JOIN [identity].[Users] AS U
ON U.ID=S.UserId
ORDER BY  Admitted DESC,S.StudentNumber ASC


-- TASK 4
SELECT
C.Code AS CODE,
C.Title AS COURSE,
C.CreditHours AS [Credit Hours],
C.Price AS PRICE
FROM [academic].[Courses] AS C
WHERE NOT EXISTS(
SELECT 1
FROM [content].[CourseModules] AS CM
WHERE CM.CourseId=C.Id
)
ORDER BY [Credit Hours] DESC,COURSE

-- TASK 5

SELECT 
S.StudentNumber AS [Student No],
I.InvoiceNumber AS [Invoice],
I.TotalAmount AS [Total],
I.PaidAmount AS [PAID],
(I.TotalAmount-I.PaidAmount) AS Remaining,
I.DueAtUtc AS [DUE(UTC)],
DATEDIFF(DAY,I.DueAtUtc,SYSUTCDATETIME()) AS [Days Until Due]
FROM [finance].[Invoices] AS I
INNER JOIN [identity].[StudentProfiles] AS S
ON S.ID=I.StudentId
ORDER BY Remaining DESC,[Invoice] ASC



-- TASK 6

SELECT 
I.InvoiceNumber AS [Invoice],
I.TotalAmount AS [Invoice Total],
CASE
WHEN  P.Amount IS NULL  THEN 0
ELSE P.Amount
END AS Payment ,
P.PaidAtUtc AS [Paid At (UTC)],
CASE
    WHEN P.Id IS NULL THEN 'No Qualifying Payment'
    ELSE 'Payment Recorded'
END AS Status
FROM [finance].[Invoices] AS I
LEFT JOIN [finance].[Payments] AS P
ON I.ID=P.InvoiceId AND P.Amount >= 500
ORDER BY [Invoice],[Paid At (UTC)] DESC


-- TASK 7
SELECT 
C.Title AS Course,
CONCAT(C.Code,'-',S.SectionCode) AS Section,
ACM.TermCode AS Term,
S.Capacity AS SEATS,
DATEDIFF(DAY,ACM.StartDate,ACM.EndDate) AS [Term Length (days)]
FROM [academic].[Courses] AS C
INNER JOIN [delivery].[Sections] AS S
ON S.CourseId=C.Id
INNER JOIN [delivery].[AcademicTerms] AS ACM
ON ACM.ID=S.TermId
WHERE C.IsActive=1
ORDER BY Section ASC ,ACM.StartDate DESC


-- TASK 8
SELECT
ST.StudentNumber AS [Student No],
CONCAT(U.FirstName,' ',U.LastName) AS FULLNAME,
S.SectionCode AS Section,
(E.EnrolledAtUtc) AS [Enrolled At (UTC)],
E.FinalScore AS [Final Score],
CASE
WHEN E.FinalGrade IS NULL THEN 'Pending'
ELSE E.FinalGrade
END  AS GRADE
FROM [delivery].[Enrollments] AS E
INNER JOIN [delivery].[Sections] AS S
ON E.SectionId=S.Id
INNER JOIN  [identity].[StudentProfiles] AS ST
ON E.StudentId=ST.Id
INNER JOIN [identity].[Users] AS U
ON U.Id=ST.UserId
ORDER BY [Final Score] DESC, [Student No] ASC


-- TASK 9

SELECT 
C.Title AS COURSE,
CM.Title AS MODULE,
L.Title AS LESSON ,
ISNULL(L.EstimatedMinutes,0) AS Minutes,
 CASE
        WHEN CM.Id IS NULL THEN 'Module Missing'
        WHEN L.Id IS NULL THEN 'Lesson Missing'
        WHEN L.IsPublished = 1 THEN 'Ready'
        ELSE 'Draft'
    END AS Status
FROM [academic].[Courses] AS C
LEFT JOIN [content].[CourseModules] AS CM
ON C.Id=CM.CourseId
LEFT JOIN [content].[Lessons] AS L
ON L.ModuleId=CM.Id
ORDER BY COURSE,CM.SortOrder,L.SortOrder



-- TASK 10

SELECT
INS.EmployeeNumber AS [Employee No],
CONCAT(U.FirstName,' ',U.LastName) AS Instructor,
INS.AcademicTitle AS Title,
C.Title AS COURSE,
S.SectionCode AS Section,
DATEDIFF(MONTH,INS.HireDate,SYSUTCDATETIME()) AS [Months of Service],
 CASE
 WHEN SECI.IsPrimary=1 THEN 'Lead Instructor'
 ELSE 'Supporting Instructor'
 END AS Responsibility
FROM  [identity].[InstructorProfiles] AS INS
INNER JOIN [identity].[Users] AS U
ON INS.UserId=U.Id
INNER JOIN [delivery].[SectionInstructors] AS SECI
ON SECI.InstructorId=INS.Id
INNER JOIN [delivery].[Sections] AS S
ON SECI.SectionId=S.Id
INNER JOIN  [academic].[Courses] AS C
ON C.Id=S.CourseId
ORDER BY INS.HireDate,Instructor


-- Task 11

SELECT
ST.StudentNumber as [Student No],
CONCAT(U.FirstName,' ',U.LastName) As Name,
c.Code as Code,
C.Title AS COURSE,
S.SectionCode AS SECTION,
C.PassingScore AS [Pass Mark],
E.FinalScore AS Score,
(E.FinalScore-C.PassingScore) AS Difference,
CASE
WHEN E.FinalScore<C.PassingScore THEN 'Failed'
ELSE 'PASSED'
END AS RESULT 
FROM [identity].[StudentProfiles]  AS ST
INNER JOIN [identity].[Users] AS U
 ON U.ID = ST.UserId
INNER JOIN [delivery].[Enrollments] AS E
 ON E.StudentId=ST.Id
 INNER JOIN  [delivery].[Sections] AS S
 ON E.SectionId=S.Id
 INNER JOIN[academic].[Courses] AS C
 ON C.Id=S.CourseId
 ORDER BY Score DESC,COURSE

 -- Task 12

 SELECT
 C.Title AS COURSE,
 S.SectionCode AS Section,
 S.Capacity AS Capacity,
 COUNT(*) AS [Seats Taken],
 (S.Capacity -  COUNT(*)) AS [Seats Left],
 CASE 
 WHEN S.Capacity=0 THEN NULL
 ELSE ( COUNT(*) *100  / S.Capacity)
 END AS [Occupancy %]
 FROM [delivery].[Enrollments] AS E
 INNER JOIN [delivery].[Sections] AS S
 ON E.SectionId=S.ID
 INNER JOIN [academic].[Courses] AS C
 ON C.ID=S.CourseId
 WHERE C.IsActive=1 AND E.EnrollmentStatusId=2
 GROUP BY  C.Title, S.SectionCode, S.Capacity
 HAVING COUNT(*) >=20
 ORDER BY [Occupancy %] DESC,Section


-- Task 12
SELECT
    c.Title                                   AS Course,
    s.SectionCode                             AS Section,
    s.Capacity                                AS Capacity,
    COUNT(*)                                  AS SeatsTaken,
    s.Capacity - COUNT(*)                     AS SeatsLeft,
    CAST(COUNT(*) * 100.0 / NULLIF(s.Capacity, 0) AS DECIMAL(10,2)) AS OccupancyPercent
FROM delivery.Enrollments        AS e
INNER JOIN [ref].[EnrollmentStatuses] AS st 
ON st.Id = e.EnrollmentStatusId
INNER JOIN delivery.Sections     AS s 
ON s.Id = e.SectionId
INNER JOIN  [academic].[Courses]    AS c
ON c.Id = s.CourseId
WHERE st.Code = 'ENROLLED'      
  AND c.IsActive   = 1          
GROUP BY c.Title, s.SectionCode, s.Capacity, s.Id
HAVING COUNT(*) >= 20
ORDER BY OccupancyPercent DESC, s.SectionCode;


-- Task 13
select
C.Code AS Code,
C.Title AS Course,
COUNT(E.FinalScore) AS GRADED,
MAX(E.FinalScore) AS Highest,
MIN(E.FinalScore) AS Lowest,
AVG(E.FinalScore) AS Average,
SUM(
CASE
WHEN E.FinalScore>=C.PassingScore THEN 1
ELSE 0
END 
)AS PASSED,
SUM(
CASE
WHEN E.FinalScore<C.PassingScore THEN 1
ELSE 0
END 
)AS FAILED
from [delivery].[Enrollments] as E
INNER JOIN [delivery].[Sections] AS S
ON E.SectionId=S.Id
INNER JOIN [academic].[Courses] AS C
ON C.Id=S.CourseId
WHERE C.IsActive=1
GROUP BY C.Code,C.Title,C.Id
HAVING COUNT(E.FinalScore)>=10
ORDER BY Average DESC,Code ASC

-- TASK 14

SELECT 
YEAR(E.EnrolledAtUtc) AS [YEAR],
MONTH(E.EnrolledAtUtc) AS [MONHT#],
DATENAME(MONTH,E.EnrolledAtUtc)AS [Month],
COUNT(*) AS Enrollments,
COUNT(DISTINCT E.StudentId) AS STUDENTS,
COUNT(DISTINCT C.Id)AS COURSES
FROM [delivery].[Enrollments] AS E
INNER JOIN [delivery].[Sections] AS S
ON S.ID=E.SectionId
INNER JOIN [academic].[Courses] AS C
ON C.Id=S.CourseId
where YEAR(E.EnrolledAtUtc)=YEAR(SYSUTCDATETIME())
GROUP BY YEAR(E.EnrolledAtUtc) ,MONTH(E.EnrolledAtUtc),DATENAME(MONTH,E.EnrolledAtUtc)
HAVING COUNT(*) >=20
ORDER BY[YEAR],[MONHT#]


-- TASK 15
SELECT
C1.Code,
C1.Title,
C1.Price,
'PREMIUM'
FROM [academic].[Courses] AS C1
WHERE C1.IsActive=1 AND 
C1.Price >
(
SELECT AVG(C2.Price)
FROM [academic].[Courses] AS C2
WHERE C2.IsActive=1
)
ORDER BY  C1.Price DESC,C1.Code


-- TASK 16

SELECT
Code,
Title,
CreditHours,
PRICE
FROM [academic].[Courses]
WHERE  IsActive=1 AND CreditHours IN
(
SELECT DISTINCT TOP(2)  CreditHours
FROM [academic].[Courses]
WHERE IsActive=1
ORDER BY CreditHours DESC
)
ORDER BY CreditHours DESC , Price DESC,  Code ASC

-- TASK 17
SELECT
    Code,
    Title,
    CreditHours,
    Price
FROM [academic].[Courses]
WHERE IsActive = 1
  AND Price =
  (
      SELECT MAX(Price)
      FROM [academic].[Courses]
      WHERE IsActive = 1
        AND Price <
        (
            SELECT MAX(Price)
            FROM [academic].[Courses]
            WHERE IsActive = 1
        )
  )
ORDER BY
    CreditHours DESC,
    Title ASC,
    Code ASC;


-- TASK 18

SELECT
    D.Name AS Department,
    C.Code AS [Course Code],
    C.Title AS Course,
    C.Price
FROM [academic].[Courses] AS C
INNER JOIN [academic].[Departments] AS D
    ON C.DepartmentId = D.Id
WHERE C.IsActive = 1
  AND NOT EXISTS
  (
      SELECT 1
      FROM [academic].[Courses] AS C2
      WHERE C2.IsActive = 1
        AND C2.DepartmentId = C.DepartmentId
        AND C2.Price > C.Price
  )
ORDER BY
    D.Name ASC,
    C.Title ASC,
    C.Code ASC;


    -- TASK 19

   SELECT
   Department,
   COUNT(*) AS [Graded Courses],
   AVG(AVGCOURSE) AS [Department Average]
   FROM (
   select
   D.Name AS Department,
   AVG(E.FinalScore) AS AVGCOURSE
   from [delivery].[Enrollments] AS E
   INNER JOIN [delivery].[Sections] AS S
   ON E.SectionId=S.ID
   INNER JOIN [academic].[Courses] AS C
   ON C.ID=S.CourseId
   INNER JOIN  [academic].[Departments] AS D
   ON C.DepartmentId=D.Id
   WHERE E.FinalScore IS NOT NULL AND C.IsActive=1
   GROUP BY D.Name, D.Id,C.Id
   ) AS AVGCOURSES
   GROUP BY Department
   ORDER BY [Department Average] DESC , Department


   -- TASK 20


 -- Developer A
 SET STATISTICS IO ,TIME ON

   SELECT DISTINCT
s.Id,
s.StudentNumber
FROM [identity].[StudentProfiles] AS s
INNER JOIN delivery.Enrollments AS e
ON e.StudentId = s.Id
ORDER BY s.StudentNumber, s.Id;

 SET STATISTICS IO ,TIME OFF



-- Developer B
 SET STATISTICS IO ,TIME ON
SELECT
s.Id,
s.StudentNumber
FROM [identity].[StudentProfiles] AS s
WHERE EXISTS
(
SELECT 1
FROM delivery.Enrollments AS e
WHERE e.StudentId = s.Id
)
ORDER BY s.StudentNumber, s.Id;
 SET STATISTICS IO ,TIME OFF