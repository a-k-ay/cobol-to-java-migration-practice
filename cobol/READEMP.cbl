        IDENTIFICATION DIVISION.
        PROGRAM-ID. READEMP.
        ENVIRONMENT DIVISION.
        INPUT-OUTPUT SECTION.
        FILE-CONTROL.
            SELECT EMP-FILE ASSIGN TO EMPIN
                ORGANIZATION IS LINE SEQUENTIAL
                FILE STATUS IS WS-EMP-STATUS.
        DATA DIVISION.
        FILE SECTION.
        FD EMP-FILE.
        01 EMP-RECORD.
            05 EMP-ID        PIC X(4).
            05 EMP-NAME      PIC X(10).
            05 EMP-SALARY    PIC 9(5)V99.
        WORKING-STORAGE SECTION.
        01 WS-EMP-STATUS     PIC XX.
        01 WS-EOF            PIC X VALUE 'N'.
        01 WS-COUNT          PIC 9(3) VALUE 0.
        01 WS-TOTAL          PIC 9(7)V99 VALUE 0.
        01 WS-TOTAL-OUT      PIC Z,ZZZ,ZZ9.99.
        PROCEDURE DIVISION.
        0000-MAIN.
            OPEN INPUT EMP-FILE
            IF WS-EMP-STATUS NOT = '00'
                DISPLAY 'OPEN FAILED, FILE STATUS: ' WS-EMP-STATUS
                STOP RUN
            END-IF
            PERFORM UNTIL WS-EOF = "Y"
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
            DISPLAY 'TOTAL SALARY : ' WS-TOTAL-OUT
            STOP RUN.
        2000-PROCESS.
            ADD 1 TO WS-COUNT
            ADD EMP-SALARY TO WS-TOTAL
            DISPLAY EMP-ID ' ' EMP-NAME ' ' EMP-SALARY.
