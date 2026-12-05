# COBOL to Java Migration Practice

I am learning how mainframe COBOL programs are moved to Java.
In this repo I write small COBOL batch programs, run them on my
laptop with GnuCOBOL, rewrite each one in Java, and check that the
Java output matches the COBOL output exactly.

## What is inside

| Path | What it is |
|---|---|
| `cobol/READEMP.cbl` | Reads the employee file, prints each employee, count and total salary |
| `cobol/EMPRPT.cbl` | Reads the employee file and writes a salary report file |
| `src/ReadEmp.java` | Java version of READEMP |
| `src/EmpRpt.java` | Java version of EMPRPT |
| `data/employees.txt` | Input: fixed-width records (ID 4, name 10, salary 7) |
| `data/salary-report.txt` | Report written by the COBOL program |
| `data/salary-report-java.txt` | Report written by the Java program |
| `run.cmd` | My "laptop JCL": links the file names and runs EMPRPT |
| `mainframe-notes.md` | My notes on COBOL, JCL, VSAM, DB2 and CICS |

## Input record layout

| Field | Positions | COBOL PIC | Java |
|---|---|---|---|
| EMP-ID | 1-4 | `X(4)` | `substring(0, 4)` |
| EMP-NAME | 5-14 | `X(10)` | `substring(4, 14)` |
| EMP-SALARY | 15-21 | `9(5)V99` | `BigDecimal`, decimal point 2 places from the right |

## How to run

COBOL (Windows cmd, GnuCOBOL 3.2):

```
cobc -x cobol\EMPRPT.cbl
run.cmd
```

`run.cmd` sets `DD_EMPIN` and `DD_RPTOUT`. These play the role of
the DD lines in JCL, so the program only knows the names EMPIN and
RPTOUT, not the real file paths.

Java (JDK 21):

```
java src\EmpRpt.java
```

## Checking the outputs match

```
fc /b data\salary-report.txt data\salary-report-java.txt
```

Result: `FC: no differences encountered`. The two reports are the
same byte for byte.

## What I learned

- COBOL fields are fixed-width. One wrong size shifts every field
  after it, with no error.
- `V` in a PIC is a hidden decimal point. In Java I use `BigDecimal`
  for money, never `double`.
- Java counts positions from 0, COBOL from 1.
- Per-record work goes inside the loop; totals are written after it.
