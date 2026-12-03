       IDENTIFICATION DIVISION.
       PROGRAM-ID. EMPRPT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EMP-FILE ASSIGN TO EMPIN
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS WS-EMP-STATUS.
           SELECT RPT-FILE ASSIGN TO RPTOUT
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS WS-RPT-STATUS.
       DATA DIVISION.
       FILE SECTION.
       FD EMP-FILE.
       01 EMP-RECORD.
          05 EMP-ID         PIC X(4).
          05 EMP-NAME       PIC X(10).
          05 EMP-SALARY     PIC 9(5)V99.
       FD RPT-FILE.
       01 RPT-RECORD        PIC X(40).
       WORKING-STORAGE SECTION.
       01 WS-EMP-STATUS     PIC XX.
       01 WS-RPT-STATUS     PIC XX.
       01 WS-EOF            PIC X VALUE 'N'.
       01 WS-COUNT          PIC 9(3) VALUE 0.
       01 WS-TOTAL          PIC 9(7)V99 VALUE 0.
       01 WS-DETAIL.
          05 DT-ID          PIC X(4).
          05 FILLER         PIC X(2) VALUE SPACES.
          05 DT-NAME        PIC X(10).
          05 FILLER         PIC X(2) VALUE SPACES.
          05 DT-SALARY      PIC ZZ,ZZ9.99.
       01 WS-TOTAL-LINE.
          05 FILLER         PIC X(18) VALUE 'TOTAL SALARY    : '.
          05 TL-TOTAL       PIC Z,ZZZ,ZZ9.99.
       PROCEDURE DIVISION.
       0000-MAIN.
           OPEN INPUT EMP-FILE
                OUTPUT RPT-FILE
           IF WS-EMP-STATUS NOT = '00' OR WS-RPT-STATUS NOT = '00'
               DISPLAY 'OPEN FAILED: ' WS-EMP-STATUS ' ' WS-RPT-STATUS
               STOP RUN
           END-IF
           PERFORM UNTIL WS-EOF = 'Y'
               READ EMP-FILE
                   AT END
                       MOVE 'Y' TO WS-EOF
                   NOT AT END
                       PERFORM 2000-PROCESS
               END-READ
           END-PERFORM
           MOVE WS-TOTAL TO TL-TOTAL
           WRITE RPT-RECORD FROM WS-TOTAL-LINE
           CLOSE EMP-FILE RPT-FILE
           DISPLAY 'RECORDS WRITTEN: ' WS-COUNT
           STOP RUN.
       2000-PROCESS.
           ADD 1 TO WS-COUNT
           ADD EMP-SALARY TO WS-TOTAL
           MOVE EMP-ID     TO DT-ID
           MOVE EMP-NAME   TO DT-NAME
           MOVE EMP-SALARY TO DT-SALARY
           WRITE RPT-RECORD FROM WS-DETAIL.
           