# Mainframe Notes (COBOL -> Java prep)

My reference notes, in the order I learned them.
Every program here was typed and run by me on onecompiler.com.

---

## 0. The big picture

A mainframe batch job:

    Input file  ->  COBOL program  ->  Output file / report

Modernization = rebuild the COBOL logic in Java, run it on AWS,
and PROVE the output is exactly the same for the same input.
Skip dead / "nuisance" code. Keep only the business rules.

| Mainframe     | Kitchen idea     | What it is                    |
|---------------|------------------|-------------------------------|
| COBOL         | The recipe       | Language with business logic  |
| JCL           | The order slip   | Runs program, names files     |
| Dataset/VSAM  | Storage shelves  | Mainframe files               |
| DB2           | Labelled fridge  | IBM database (SQL)            |
| CICS          | Front counter    | Online screens (live users)   |

How deep I need each:

| Topic   | Depth                                        |
|---------|----------------------------------------------|
| COBOL   | Deep. This is what I convert.                |
| JCL     | Read it: program, input, output.             |
| VSAM    | Understand it: key lookup file.              |
| DB2     | Light: it is SQL inside COBOL.               |
| CICS    | Know what it is. Explain in 2 lines.         |

---

## 1. First COBOL program (4 divisions)

    IDENTIFICATION DIVISION.
    PROGRAM-ID. HELLO.
    ENVIRONMENT DIVISION.
    DATA DIVISION.
    WORKING-STORAGE SECTION.
    01 WS-NAME PIC X(10) VALUE 'AKSHITA'.
    PROCEDURE DIVISION.
        DISPLAY 'HELLO, ' WS-NAME.
        STOP RUN.

Output:

    HELLO, AKSHITA

| COBOL division         | Java equivalent              |
|------------------------|------------------------------|
| IDENTIFICATION         | public class Hello           |
| ENVIRONMENT            | Which files to use           |
| DATA                   | Variables / fields           |
| PROCEDURE              | Logic, like main()           |

| COBOL                  | Java                         |
|------------------------|------------------------------|
| PIC X(10)              | String of exactly 10 chars   |
| VALUE 'AKSHITA'        | = "AKSHITA" (start value)    |
| DISPLAY                | System.out.println           |
| STOP RUN.              | End of program               |
| Full stop .            | Like ; (ends a sentence)     |

Note: old COBOL is strict about columns. Division names at
column 8, statements at column 12. (onecompiler is relaxed.)

---

## 2. Numbers and calculations

    IDENTIFICATION DIVISION.
    PROGRAM-ID. SALARY.
    DATA DIVISION.
    WORKING-STORAGE SECTION.
    01 WS-NAME       PIC X(10).
    01 WS-SALARY     PIC 9(5)V99.
    01 WS-BONUS      PIC 9(5)V99.
    01 WS-TOTAL      PIC 9(6)V99.
    01 WS-TOTAL-OUT  PIC ZZZ,ZZ9.99.
    PROCEDURE DIVISION.
        MOVE 'AKSHITA' TO WS-NAME.
        MOVE 25000.50 TO WS-SALARY.
        COMPUTE WS-BONUS = WS-SALARY * 0.10.
        COMPUTE WS-TOTAL = WS-SALARY + WS-BONUS.
        MOVE WS-TOTAL TO WS-TOTAL-OUT.
        DISPLAY 'NAME   : ' WS-NAME.
        DISPLAY 'SALARY : ' WS-SALARY.
        DISPLAY 'BONUS  : ' WS-BONUS.
        DISPLAY 'TOTAL  : ' WS-TOTAL-OUT.
        STOP RUN.

Output:

    NAME   : AKSHITA
    SALARY : 25000.50
    BONUS  : 02500.05
    TOTAL  :  27,500.55

| COBOL            | Meaning                                  |
|------------------|------------------------------------------|
| 9(5)             | 5 digits                                 |
| V                | Decimal point position (NOT stored)      |
| 99               | 2 digits after the point                 |
| ZZZ,ZZ9.99       | Print format: Z = space for leading 0,   |
|                  | comma and dot are printed for real       |
| MOVE a TO b      | b = a  (value first, then target)        |
| COMPUTE b = ...  | b = ... (math)                           |

What I noticed:
- NAME has 3 spaces after it: PIC X(10) is always 10 chars.
- BONUS has a leading zero: 9(5) is always 5 digits.
- Java does neither on its own. Java must add them to match.
- onecompiler shows the dot. A real IBM mainframe prints
  2500050 (no dot), because V is not stored.

---

## 3. COBOL cuts decimals, it does NOT round

25000.55 x 0.10 = 2500.055. The bonus holds only 2 decimals.

    COMPUTE WS-BONUS = WS-SALARY * 0.10.
    COMPUTE WS-BONUS ROUNDED = WS-SALARY * 0.10.

Output:

| Statement             | Result    |
|-----------------------|-----------|
| without ROUNDED       | 02500.05  |
| with ROUNDED          | 02500.06  |

Rule for conversion:
- No ROUNDED   -> Java must cut  (RoundingMode.DOWN)
- ROUNDED      -> Java must round (RoundingMode.HALF_UP)
- Always use BigDecimal for money, never double.

---

## 4. Decisions: IF and EVALUATE

    IDENTIFICATION DIVISION.
    PROGRAM-ID. BONUSCALC.
    DATA DIVISION.
    WORKING-STORAGE SECTION.
    01 WS-GRADE      PIC X(1)    VALUE 'B'.
    01 WS-SALARY     PIC 9(5)V99 VALUE 30000.00.
    01 WS-PERCENT    PIC V99.
    01 WS-BONUS      PIC 9(5)V99.
    PROCEDURE DIVISION.
        EVALUATE WS-GRADE
            WHEN 'A'
                MOVE 0.20 TO WS-PERCENT
            WHEN 'B'
                MOVE 0.10 TO WS-PERCENT
            WHEN OTHER
                MOVE 0.05 TO WS-PERCENT
        END-EVALUATE.
        COMPUTE WS-BONUS = WS-SALARY * WS-PERCENT.
        IF WS-BONUS > 2500
            DISPLAY 'HIGH BONUS: ' WS-BONUS
        ELSE
            DISPLAY 'NORMAL BONUS: ' WS-BONUS
        END-IF.
        STOP RUN.

Output:

| Grade | Output                  |
|-------|-------------------------|
| A     | HIGH BONUS: 06000.00    |
| B     | HIGH BONUS: 03000.00    |
| C     | NORMAL BONUS: 01500.00  |

| COBOL                         | Java                     |
|-------------------------------|--------------------------|
| IF ... ELSE ... END-IF        | if { } else { }          |
| EVALUATE x                    | switch (x)               |
| WHEN 'A'                      | case 'A':                |
| WHEN OTHER                    | default:                 |
| PIC V99                       | Only decimals (0.00-0.99)|

Watch out: no full stop INSIDE an IF / EVALUATE block.
A stray . ends the IF early. Classic old-code bug.

---

## 5. Paragraphs and loops: PERFORM

    IDENTIFICATION DIVISION.
    PROGRAM-ID. LOOPDEMO.
    DATA DIVISION.
    WORKING-STORAGE SECTION.
    01 WS-COUNT      PIC 9(2) VALUE 0.
    01 WS-TOTAL      PIC 9(4) VALUE 0.
    PROCEDURE DIVISION.
    0000-MAIN.
        PERFORM 1000-START
        PERFORM 2000-ADD-NUMBER
            VARYING WS-COUNT FROM 1 BY 1
            UNTIL WS-COUNT > 5
        PERFORM 9000-FINISH
        STOP RUN.
    1000-START.
        DISPLAY 'PROGRAM STARTED'.
    2000-ADD-NUMBER.
        ADD WS-COUNT TO WS-TOTAL
        DISPLAY 'ADDED ' WS-COUNT ' TOTAL IS ' WS-TOTAL.
    9000-FINISH.
        DISPLAY 'FINAL TOTAL: ' WS-TOTAL.

Output (correct):

    PROGRAM STARTED
    ADDED 01 TOTAL IS 0001
    ADDED 02 TOTAL IS 0003
    ADDED 03 TOTAL IS 0006
    ADDED 04 TOTAL IS 0010
    ADDED 05 TOTAL IS 0015
    FINAL TOTAL: 0015

Output WITHOUT STOP RUN (3 extra lines = fall-through bug):

    PROGRAM STARTED
    ADDED 06 TOTAL IS 0021
    FINAL TOTAL: 0021

Why: COBOL kept reading downward and ran every paragraph once
more. The loop had left WS-COUNT at 6, so 15 + 6 = 21.

| COBOL                              | Java                    |
|------------------------------------|-------------------------|
| Paragraph (2000-ADD-NUMBER.)       | Method with no params   |
| PERFORM 1000-START                 | start();                |
| PERFORM ... VARYING ... UNTIL > 5  | for (c=1; c<=5; c++)    |
| ADD a TO b                         | b = b + a;              |

Naming habit in real programs:

| Number | Job                                   |
|--------|---------------------------------------|
| 0000   | Main control                          |
| 1000   | Setup (open files, set values)        |
| 2000   | Real processing                       |
| 9000   | Finish (totals, close files)          |

Rule for conversion: Java must copy what COBOL ACTUALLY does,
including surprises like fall-through.

---

## 6. Record layouts (copybook idea)

Mainframe files are fixed width. Position = meaning.

    IDENTIFICATION DIVISION.
    PROGRAM-ID. RECDEMO.
    DATA DIVISION.
    WORKING-STORAGE SECTION.
    01 WS-LINE PIC X(21) VALUE 'E001AKSHITA   2500050'.
    01 EMP-RECORD.
       05 EMP-ID      PIC X(4).
       05 EMP-NAME    PIC X(10).
       05 EMP-SALARY  PIC 9(5)V99.
    PROCEDURE DIVISION.
        MOVE WS-LINE TO EMP-RECORD.
        DISPLAY 'ID     : [' EMP-ID ']'.
        DISPLAY 'NAME   : [' EMP-NAME ']'.
        DISPLAY 'SALARY : [' EMP-SALARY ']'.
        STOP RUN.

| Field      | Positions | Value        | Java cut           |
|------------|-----------|--------------|--------------------|
| EMP-ID     | 1-4       | E001         | substring(0, 4)    |
| EMP-NAME   | 5-14      | AKSHITA      | substring(4, 14)   |
| EMP-SALARY | 15-21     | 2500050      | substring(14, 21)  |

Output (correct, 3 spaces after AKSHITA):

    ID     : [E001]
    NAME   : [AKSHITA   ]
    SALARY : [25000.50]

Output (broken, only 2 spaces):

    ID     : [E001]
    NAME   : [AKSHITA  2]
    SALARY : [50005.00]

Lesson: one missing space shifted every field after it.
Salary went from 25,000.50 to 50,005.00 with NO error.
Java must cut at exactly the copybook positions.

- 01 = the whole record (group, no PIC)
- 05 = the pieces, in order (like fields of a Java class)
- Copybook = this layout kept in a shared file (COPY member)

---

## 7. Reading a real file, line by line

STDIN box input (each name padded to 10 chars):

    E001AKSHITA   2500050
    E002RAVI      3000000
    E003MEENA     1850075

Program:

    IDENTIFICATION DIVISION.
    PROGRAM-ID. READEMP.
    ENVIRONMENT DIVISION.
    INPUT-OUTPUT SECTION.
    FILE-CONTROL.
        SELECT EMP-FILE ASSIGN TO KEYBOARD
            ORGANIZATION IS LINE SEQUENTIAL.
    DATA DIVISION.
    FILE SECTION.
    FD EMP-FILE.
    01 EMP-RECORD.
       05 EMP-ID      PIC X(4).
       05 EMP-NAME    PIC X(10).
       05 EMP-SALARY  PIC 9(5)V99.
    WORKING-STORAGE SECTION.
    01 WS-EOF         PIC X VALUE 'N'.
    01 WS-COUNT       PIC 9(3) VALUE 0.
    01 WS-TOTAL       PIC 9(7)V99 VALUE 0.
    01 WS-TOTAL-OUT   PIC Z,ZZZ,ZZ9.99.
    PROCEDURE DIVISION.
    0000-MAIN.
        OPEN INPUT EMP-FILE
        PERFORM UNTIL WS-EOF = 'Y'
            READ EMP-FILE
                AT END
                    MOVE 'Y' TO WS-EOF
                NOT AT END
                    PERFORM 2000-PROCESS
            END-READ
        END-PERFORM
        CLOSE EMP-FILE
        MOVE WS-TOTAL TO WS-TOTAL-OUT
        DISPLAY 'EMPLOYEES READ : ' WS-COUNT
        DISPLAY 'TOTAL SALARY   : ' WS-TOTAL-OUT
        STOP RUN.
    2000-PROCESS.
        ADD 1 TO WS-COUNT
        ADD EMP-SALARY TO WS-TOTAL
        DISPLAY EMP-ID ' ' EMP-NAME ' ' EMP-SALARY.

Output:

    E001 AKSHITA    25000.50
    E002 RAVI       30000.00
    E003 MEENA      18500.75
    EMPLOYEES READ : 003
    TOTAL SALARY   :     73,501.25

| COBOL                         | Java                         |
|-------------------------------|------------------------------|
| SELECT ... ASSIGN TO          | Name the file in program     |
| ORGANIZATION LINE SEQUENTIAL  | Plain text file              |
| FD + 01 record                | Layout of each line          |
| OPEN INPUT                    | new BufferedReader(...)      |
| READ ... AT END               | readLine() == null           |
| NOT AT END                    | Got a line, process it       |
| CLOSE                         | reader.close()               |
| WS-EOF 'N' / 'Y'              | boolean eof                  |
| PERFORM UNTIL ... END-PERFORM | while (!eof) { }             |

On a real mainframe: ASSIGN TO EMPIN, and JCL says what EMPIN is.

---

## 8. JCL (reading only)

    //EMPJOB   JOB (ACCT),'SALARY REPORT',CLASS=A,MSGCLASS=X
    //*  STEP 1: RUN THE SALARY PROGRAM
    //STEP01   EXEC PGM=READEMP
    //EMPIN    DD DSN=HR.PROD.EMPLOYEE.DATA,DISP=SHR
    //RPTOUT   DD DSN=HR.PROD.SALARY.REPORT,
    //            DISP=(NEW,CATLG,DELETE),
    //            SPACE=(TRK,(5,5)),
    //            DCB=(RECFM=FB,LRECL=80)
    //SYSOUT   DD SYSOUT=*

| JCL part              | Meaning                                   |
|-----------------------|-------------------------------------------|
| //                    | Every JCL line starts with it             |
| //*                   | Comment                                   |
| JOB                   | Job header (name, admin details)          |
| EXEC PGM=READEMP      | Run this program (one step)               |
| DD                    | Data Definition: links program file name  |
|                       | (EMPIN) to a real dataset                 |
| DSN=                  | Dataset name (the real file)              |
| DISP=SHR              | Existing file, read it                    |
| DISP=(NEW,CATLG,      | Create new; keep if OK;                   |
|   DELETE)             | delete if step fails                      |
| LRECL=80              | Every record is 80 characters             |
| RECFM=FB              | Fixed length records, in blocks           |
| SYSOUT=*              | Where DISPLAY messages go (job log)       |
| EXEC PGM=SORT         | Sort step. Java must sort the same way.   |
| Return code (RC)      | 0 OK, 4 warning, 8+ error                 |

My answers (all correct):
1. Program: READEMP
2. Input: HR.PROD.EMPLOYEE.DATA
3. Output: HR.PROD.SALARY.REPORT, 80 bytes per record

| JCL                   | Java on AWS                               |
|-----------------------|-------------------------------------------|
| JOB                   | Java program(s) run in order              |
| EXEC PGM=             | Running main()                            |
| DD DSN=               | File in an S3 bucket                      |
| SORT step             | Sorting a list in Java                    |
| SYSOUT                | Logs                                      |
| Return code           | Exit code / success or failure            |

Memory trick: PGM= is the program (-> main()).
              DSN= is a file   (-> S3 file).

---

## 9. Kinds of datasets (files)

| Kind        | Example                  | Becomes in Java/AWS    |
|-------------|--------------------------|------------------------|
| Sequential  | HR.PROD.EMPLOYEE.DATA    | Text file in S3,       |
| (PS)        | (read top to bottom)     | read by BufferedReader |
| PDS member  | HR.PROD.COBLIB(READEMP)  | File in a Git folder   |
| GDG         | HR.DAILY.PAYMENTS(0)     | Dated S3 file          |
|             | (0) latest, (-1) older,  | payments-2026-12-03    |
|             | (+1) new one             |                        |
| VSAM KSDS   | INDEXED, RECORD KEY      | DB table (key = PK)    |
|             |                          | or HashMap if small    |

VSAM types: KSDS (by key, most common), ESDS (in order added),
RRDS (by record number, like array index).

    SELECT EMP-MASTER ASSIGN TO EMPMAST
        ORGANIZATION IS INDEXED
        ACCESS MODE IS RANDOM
        RECORD KEY IS EMP-ID
        FILE STATUS IS WS-FILE-STATUS.
    ...
    MOVE 'E002' TO EMP-ID
    READ EMP-MASTER
        INVALID KEY
            DISPLAY 'EMPLOYEE NOT FOUND'
    END-READ

Java: map.get("E002")  or  SELECT ... WHERE EMP_ID = 'E002'

FILE STATUS codes:

| Code | Meaning               | Java                       |
|------|-----------------------|----------------------------|
| 00   | Success               | All fine                   |
| 10   | End of file           | readLine() returned null   |
| 23   | Record not found      | map.get() returned null    |
| 35   | File does not exist   | FileNotFoundException      |

Interview line: "It's a VSAM KSDS; I'd turn it into a database
table with EMP-ID as the primary key."

---

## 10. How numbers are really stored

    IDENTIFICATION DIVISION.
    PROGRAM-ID. NUMTYPES.
    DATA DIVISION.
    WORKING-STORAGE SECTION.
    01 WS-PLAIN      PIC S9(5)V99 VALUE -1234.50.
    01 WS-PACKED     PIC S9(5)V99 COMP-3 VALUE -1234.50.
    01 WS-LEN        PIC 99.
    01 WS-REC1.
       05 WS-R1      PIC S9(5)V99 VALUE -1234.50.
    01 WS-REC2.
       05 WS-R2      PIC S9(5)V99 COMP-3 VALUE -1234.50.
    PROCEDURE DIVISION.
        DISPLAY 'PLAIN  AS NUMBER : ' WS-PLAIN.
        DISPLAY 'PACKED AS NUMBER : ' WS-PACKED.
        MOVE LENGTH OF WS-PLAIN TO WS-LEN.
        DISPLAY 'PLAIN  BYTES     : ' WS-LEN.
        MOVE LENGTH OF WS-PACKED TO WS-LEN.
        DISPLAY 'PACKED BYTES     : ' WS-LEN.
        DISPLAY 'PLAIN  AS TEXT   : [' WS-REC1 ']'.
        DISPLAY 'PACKED AS TEXT   : [' WS-REC2 ']'.
        STOP RUN.

Output:

| Line             | Output      | Meaning                        |
|------------------|-------------|--------------------------------|
| PLAIN AS NUMBER  | -01234.50   | COBOL understands it           |
| PACKED AS NUMBER | -01234.50   | Same value                     |
| PLAIN BYTES      | 07          | 1 digit per byte               |
| PACKED BYTES     | 04          | 2 digits per byte              |
| PLAIN AS TEXT    | [012345p]   | Sign hidden in last digit      |
|                  |             | (overpunch). IBM shows }       |
| PACKED AS TEXT   | [junk]      | Bytes 01 23 45 0D: digits      |
|                  |             | 0123450, D = negative          |

| COBOL                   | Stored as           | Java type      |
|-------------------------|---------------------|----------------|
| PIC S9(5)V99            | Digits, sign in     | BigDecimal     |
|                         | last digit          |                |
| PIC S9(5)V99 COMP-3     | Packed, 2 per byte, | BigDecimal     |
|                         | sign C=+ / D=-      |                |
| PIC S9(4) COMP          | Binary              | short          |
| PIC S9(9) COMP          | Binary              | int            |
| PIC S9(18) COMP         | Binary              | long           |

EBCDIC vs ASCII:
- Mainframe text = EBCDIC. PC / AWS text = ASCII / UTF-8.
- Text fields can be converted. COMP-3 and COMP fields must NOT
  be converted as text, or they get corrupted.
- They are decoded field by field, using the copybook.

Interview line: "A COMP-3 field can't be read as text. It has to
be unpacked using the copybook. Two digits per byte, and the
last half-byte is the sign: C positive, D negative."

---

## 11. DB2: SQL inside COBOL

Single row:

    01 HV-EMP-ID     PIC X(4).
    01 HV-EMP-NAME   PIC X(10).
    01 HV-SALARY     PIC S9(5)V99 COMP-3.
    ...
        MOVE 'E002' TO HV-EMP-ID
        EXEC SQL
            SELECT EMP_NAME, SALARY
              INTO :HV-EMP-NAME, :HV-SALARY
              FROM EMPLOYEE
             WHERE EMP_ID = :HV-EMP-ID
        END-EXEC
        EVALUATE SQLCODE
            WHEN 0
                DISPLAY 'FOUND: ' HV-EMP-NAME
            WHEN 100
                DISPLAY 'NOT FOUND'
            WHEN OTHER
                DISPLAY 'DB2 ERROR: ' SQLCODE
        END-EVALUATE

Many rows (cursor):

    EXEC SQL
        DECLARE EMPCUR CURSOR FOR
        SELECT EMP_ID, EMP_NAME, SALARY
          FROM EMPLOYEE
         WHERE DEPT = 'IT'
    END-EXEC
    EXEC SQL OPEN EMPCUR END-EXEC
    PERFORM UNTIL SQLCODE = 100
        EXEC SQL
            FETCH EMPCUR
             INTO :HV-EMP-ID, :HV-EMP-NAME, :HV-SALARY
        END-EXEC
        IF SQLCODE = 0
            DISPLAY HV-EMP-ID ' ' HV-EMP-NAME
        END-IF
    END-PERFORM
    EXEC SQL CLOSE EMPCUR END-EXEC

| Term                 | Meaning                                |
|----------------------|----------------------------------------|
| EXEC SQL..END-EXEC   | SQL block inside COBOL                 |
| Host variable :HV-   | COBOL variable used in SQL (colon)     |
| SQLCODE 0            | Success                                |
| SQLCODE 100          | No row found / no more rows            |
| SQLCODE negative     | Error (e.g. -803 duplicate key)        |
| DECIMAL(7,2)         | Same as PIC S9(5)V99 COMP-3            |

| File (step 7)  | Cursor (DB2)    | Java (JDBC)               |
|----------------|-----------------|---------------------------|
| OPEN           | OPEN EMPCUR     | executeQuery()            |
| READ           | FETCH EMPCUR    | rs.next()                 |
| AT END         | SQLCODE = 100   | rs.next() is false        |
| CLOSE          | CLOSE EMPCUR    | rs.close()                |

DB2 -> Amazon RDS / Aurora (PostgreSQL). :HV-X -> ? in a
PreparedStatement. The SQL itself stays almost the same.

My practice (onecompiler.com/mysql):

    CREATE TABLE EMPLOYEE (
      EMP_ID   CHAR(4) PRIMARY KEY,
      EMP_NAME VARCHAR(10),
      SALARY   DECIMAL(7,2),
      DEPT     CHAR(3)
    );
    INSERT INTO EMPLOYEE VALUES ('E001','AKSHITA',25000.50,'IT');
    INSERT INTO EMPLOYEE VALUES ('E002','RAVI',30000.00,'HR');
    INSERT INTO EMPLOYEE VALUES ('E003','MEENA',18500.75,'IT');

    SELECT EMP_NAME, SALARY FROM EMPLOYEE WHERE EMP_ID = 'E002';

    SELECT EMP_ID, EMP_NAME, SALARY FROM EMPLOYEE
     WHERE DEPT = 'IT'
     ORDER BY EMP_ID;

Output:

| EMP_NAME | SALARY   |
|----------|----------|
| RAVI     | 30000.00 |

| EMP_ID | EMP_NAME | SALARY   |
|--------|----------|----------|
| E001   | AKSHITA  | 25000.50 |
| E003   | MEENA    | 18500.75 |

---

## 12. CICS (awareness) + other mainframe words

|              | Batch (steps 1-11)     | Online (CICS)          |
|--------------|------------------------|------------------------|
| Started by   | JCL job, often night   | A person on a screen   |
| Works on     | Thousands of records   | One request at a time  |
| Answer       | File / report at end   | On screen in a second  |
| Example      | Monthly salary report  | Check one balance      |

    EXEC CICS RECEIVE MAP('EMPMAP') MAPSET('EMPSET')
         INTO(EMP-SCREEN)
    END-EXEC
    EXEC CICS READ FILE('EMPMAST')
         INTO(EMP-RECORD)
         RIDFLD(EMP-ID)
         RESP(WS-RESP)
    END-EXEC
    EXEC CICS SEND MAP('EMPMAP') MAPSET('EMPSET')
         FROM(EMP-SCREEN)
    END-EXEC
    EXEC CICS RETURN TRANSID('EMPQ')
         COMMAREA(WS-COMMAREA)
    END-EXEC

| CICS term          | Meaning                 | Modern version      |
|--------------------|-------------------------|---------------------|
| Transaction (EMPQ) | 4-char request code     | REST API endpoint   |
| MAP (BMS)          | Screen layout           | Web page (Angular)  |
| RECEIVE MAP        | Read what user typed    | Request body        |
| SEND MAP           | Show answer on screen   | Response JSON       |
| READ FILE..RIDFLD  | Read VSAM by key        | DB / repository call|
| RESP               | Response code           | Status / exception  |
| COMMAREA           | Data kept between steps | JSON / session      |
| LINK               | Call another program    | Call a service      |

Pseudo-conversational: the program ends after sending the
screen, and restarts when the user presses Enter again.

My interview answer:
"CICS is IBM's online transaction system: a user types a request
on a screen and a small COBOL program answers within a second.
When moved to Java on AWS, each CICS transaction becomes a REST
API endpoint, usually a Spring Boot controller, and the screen
becomes a web page."

Other words (one-line answers are enough):

| Word               | What it is                              |
|--------------------|-----------------------------------------|
| TSO / ISPF         | Mainframe screen and editor             |
| SDSF               | View job output and logs                |
| IMS                | Older IBM database + transaction system |
| MQ (IBM MQ)        | Messages between systems -> Amazon SQS  |
| REXX               | Mainframe scripting language            |
| Endevor/Changeman  | Version control, like Git               |

---

## Rules I must remember for conversion

1. Read JCL first: program, input files, output files.
2. Read the copybook: exact positions and types of every field.
3. Money = BigDecimal. Check every COMPUTE for ROUNDED.
4. Match fixed width: trailing spaces, leading zeros, formats.
5. COMP-3 / COMP fields must be decoded, not read as text.
6. Copy what COBOL ACTUALLY does (even fall-through, SORT order).
7. Run both on the same input. Compare outputs byte by byte.
