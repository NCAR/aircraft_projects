      PROGRAM KAMS
c.......(),&dOHAWAII VERSION 1<851112.1026>   
C.. 
C........ PROGRAM FOR NCAR PROGRAMS 260-263 (JOINT HAWAIIAN WARM RAIN PROJ).
C 
C........ PROGRAM USES A RUN CODE, STORED IN WORD 10 OF AMS RECORD, 
C..       FOR IDENTIFICATION OF FORMAT. 
C.. 
C........ PROGRAM STRUCTURE:
C..        >MAIN ROUTINE CALLS 'INPUT' TO READ RECORDS FROM TAPE AS BEFORE. 
C..        >FOR SLOW RECORDS, PROGRAM CALLS 'KCALC' FOR PROCESSING. 
C..        >FOR 2D RECORDS, PROGRAM CALLS 'PMS' FOR PROCESSING. 
C..        >ARCHIVE-FORMAT RECORDS ARE WRITTEN BY MAIN ROUTINE AFTER
C..         PROCESSING BY 'KCALC'.  ARCHIVE FORMAT IS VERY SIMILAR TO 
C..         THAT USED PREVIOUSLY, SO THAT SUBSEQUENT PROGRAMS WILL BE 
C..         COMPATIBLE. 
C.. 
C........ THE HIGH-RATE PROCESSING WILL HAVE TO BE DONE BY OTHER SETS OF
C..       PROGRAMS.  VALUES ARE AVERAGED FOR THE CHANNELS USED BY THIS
C..       PROGRAM.
C.. 
C.. 
C........ USES THE VECTOR-INSTRUCTION-SET OF HP TO SPEED PROCESSING.
C..       IN MOST CASES, THE EQUIVALENT FORTRAN STATEMENTS ASSOCIATED 
C..       WITH THE VECTOR INSTRUCTION ARE INCLUDED AS COMMENTED 
C..       STATEMENTS. 
C.. 
C.. 
C..       RUNS WITH STANDARD %TAPE FROM UWLIB   (CLASS I/O NOT USED 
C..       BECAUSE OF BUGS.) 
C.. 
C.. 
C &&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&
C 
C*********************************************************************
C.. 
C                 D A T A   F O R M A T S 
C.. 
C*********************************************************************
C.. 
C.. 
C........ TAPE RECORDER SYSTEM FOR WYOMING KING AIR N2UW JULY-AUG 1985
C.. 
C..     PMS DATA FIRST, ALL BCD.  322 WORDS 
C       WORD               CONTENTS 
C        1         MINUTES*100+SECONDS
C        2         0.1 SECS*1000+IRNGA*100+IRNGB*10+8+DATA RATE 
C....SUB-COM GROUP 0: 
C  (0)   3         YEAR*100+MONTH 
C  (1)   4         FSSP SIZE 1 PARTICLES / 0.1 SEC (IF DATA RATE=4) 
C  (2)   5         FSSP SIZE 2 PARTICLES / 0.1 SEC  
C       ..              ... 
C  (15)  18        FSSP SIZE 15 PARTICLES 
C  (16)  19        DAY*100+HOUR 
C  (17)  20        1DC (260X) SIZE 1 PARTICLES / 0.1 SEC  
C        ..               ... 
C  (28)  31        1DC (260X) SIZES 12 AND 13 (COMBINED) PARTICLES / 0.1 SEC  
C  (29)  32        1DC (260X) SIZES 14 AND 15 (COMBINED) PARTICLES / 0.1 SEC  
C  (30)  33        FSSP TOTAL STROBES INCLUDING VELOCITY-REJECT PARTICLES 
C  (31)  34        FSSP FAST RESETS * 0.1 (ie, multiply by 10 to get actual no.)
C....SUB-COM GROUP 1: 
C  (0)   35        2DA DEPOL. COUNTS / SEC (INHIBITED DURING OVERLOAD)
C.. 
C.. 
C........ THESE SUB-COM GROUPS ARE REPEATED 10 TIMES.  EACH GROUP OF 32 
C..          WORDS REPRESENTS 0.1 SEC OF DATA.  THE SUB-COM WORDS 0 AND 
C..          16 ARE THE FOLLOWING:
C     RECORD                    0                16 
C        0              YEAR*100+MONTH      DAY*100+HOUR
C        1              2DA DEPOL PARTICLES 2DB PARTICLES 
C        2              2DA O'L,MSEC        2DB O'L,MSEC
C        3              TAS FREQ,KH         2D RATE*1000+CLOCK SOURCE*100 
C        4              END ELEMENT A1      END ELEMENT B1
C        5              END ELEMENT A32     END ELEMENT B32 
C        6
C        7
C        8              2DA SHADOW-OR 
C        9
C.. 
C.. 
C........ THESE PMS DATA ARE FOLLOWED BY THE 'AMS' DATA, 584 WDS
C..          (TOTAL BUFFER SIZE FOR SLOW RECORDS =1024 WORDS) 
C.. 
C........ 'AMS' DATA: 
C  WORD     CONTENT 
C.. STATUS BUFFER (1-17)
C   1    BYTE TEST PATTERN: --FF
C   2    BYTE TEST PATTERN: 0000
C   3    STATUS WORD, 6800/68000       (SEE NOTE 1) 
C   4-7  ERROR INFORMATION RE. STATUS   (SEE NOTE 1)
C   8    INPUT FROM FRONT DISPLAY 
C   9    INPUT FROM REAR DISPLAY
C  10    REAL-TIME STATUS WORD  
C        BIT 15     CLOUD TEST  ENABLE (COPILOT EVENT 1 ON) 
C        BIT 14     CLOUD TEST IN PROGRESS (CLOUD SELECTION)  
C        BIT 13     CLOUD TEST: MAX LW REGION FOUND         
C        BIT  5     MAX LW PNTR BEING SET(PNT LOC STORED IN XPNTR AND YPNTR)  
C        BIT  4     MAX ICE PNTR BEING SET(PNT LOC STORED IN XPNTR AND YPNTR) 
C        BIT  3     RADAR ECHO POSITION EVENTED WITH RS EVENT 8 
C        BIT  2     SPARE 
C        BIT  1     SPARE 
C        BIT  0     FSSP  USED FOR TESTS  (0 => King) 
C  11    FORMAT CODE 
C  12    SPARE
C  13    SPARE
C 14-15  X LOCATION OF POINTER CNVRT((X+100)*1000)
C 16-17  Y LOCATION OF POINTER CNVRT((Y+100)*1000)
C.. 10HZ ANALOG DATA BUFFER 
C       (18-327: 310 WDS) 
C WORD CHANNEL CONTENT
C.
C  (SUB-COM GROUP 0, 0.0 SEC: WDS 18-48 
C  18  1  40  IAS 
C  19  2  41  DPR 
C  20  3  42  DPA 
C  21  4  43  DPB 
C  22  5  44  PITCH SIGNAL
C  23  6  45  PITCH REF.
C  24  7  46  ALT#1 
C  25  8  47  REV.FLOW TEMP.
C  26  9  48  ROLL SIGNAL 
C  27  10 49  ROLL REF. 
C  28  11 50  ALT#2 
C  29  12 51  ROC                    ...
C  30  13 52  DEW POINT 
C  31  14 53  ROSEMOUNT TEMP. 
C  32  15 54  FILT.SEQ.PR#1 
C  33  16 55  FILT. differential pressure 
C  34  17 56  IND.TURB.,MRI 
C  35  18 57  not used
C  36  19 58  SPARE 
C  37  20 59  SPARE 
C  38  21 60  JW LIQUID WATER METER 
C  39  22 61  RADAR ALTIMETER (COARSE)
C  40  23 62  TEMPERATURE IN ALTITUDE #1 OVEN 
C  ..     ..    ..
C  43  27 66  LYMAN-ALPHA TEMPERATURE (not used)
C  45  28 1   ACCELEROMETER 
C  46  29 2   ALT#1 VCO (10 HZ) (not used)
C  47  30 3   RADAR ALTIMETER (FINE) APN-159
C  48  31 4   SPARE (10HZ)
C  (SUB-COM GROUP 1, 0.1 SEC: WDS 49-79)
C                .... 
C  (SUB-COM GROUP 9, 0.9 SEC: WDS 297-327)
C 
C.. 50 HZ ANALOG DATA, AND 50 HZ FSSP TOTAL STROBES:
C 
C  (SUB-COM GROUP 0, 0.00 SEC:  WORDS 328-331 
C  328    67  LYMAN ALPHA HUMIDITY
C  329    68  PMS King liquid water content 
C  330    69  UW KING LIQUID WATER CONTENT
C  331    --  FSSP TOTAL STROBES
C  (SUB-COM GROUP 1, 0.02 SEC:  WORDS 332-335 
C          .....................
C  (SUB-COM GROUP 49, 0.98 SEC:  WORDS 524-527
C  528  5    +5VDC 6.8K AND 68K BUS 
C  529  6    +15VDC DIGITAL BUSS
C  530  7    -15VDC DIGITAL BUSS
C  531  8    +5VDC KDM
C  532  9    -4.990V REFERENCE
C  533  10   MAIN 300A LEFT 
C  534  11   DATA SYS MAIN 300A 
C  535  12   DEICE 100A 
C  536  13   28VDC SUPPLY 100A
C  537  14   115VAC 60HZ 75 A 
C  538  15   MAIN 300A RIGHT
C  539  16   115VAC 400HZ  150 A  
C  540  17   +4.990 REFERENCE 
C  541  18   ACCEL. REF. VOLTS
C  542  19   NCAR IN CHAMBER TEMPERATURE
C  543  20   26 VAC, 400HZ (SYNCRO EXCITATION)
C  544  21   CONTROL DRAWER TEMP. 
C  545  22   28VDC ANALOG AND DIGITAL BUSS
C  546  23   +15VDC ANALOG BUSS 
C  547  24   -15VDC ANALOG BUSS 
C  548  25   +9.0VDC ANALOG BUSS
C  549  26   -9 VDC  ANALOG BUSS
C  550  27   +5VDC ANALOG AND DIGITAL BUSS
C  551  28   NCAR IN COUNTER HUMIDITY BATH TEMPERATURE
C  552  29   NCAR IN COUNTER ACCUMULATED COUNTS 
C 
C.... REFERENCE VOLTAGES
C     (553-567: 15 WDS) 
C  553  70   REF V, CH. 40&41 
C  554  71
C   ..  ..        ..... 
C  567  84   REF V, CH. 68&69 
C 
C... DIGITAL DATA 
C  568  61   PILOT EVENTS       (SEE NOTE 2)
C  569  63   RIGHT-SEAT EVENTS  (SEE NOTE 2)
C  570  65   TECH EVENTS        (SEE NOTE 2)
C  571  67   SPARE EVENTS       (SEE NOTE 2)
C  572  69   FILTER SEQ. + TECH THUMBW.  (SEE NOTE 2) 
C  573  6B   SPARE EVENTS 
C  574  6D   SPARE EVENTS 
C  575  6F   TORQUE 
C  576  70   MAGNETIC HEADING 
C  577  71   VOR DATA 
C  578  72   not used 
C  579  73   not used 
C  580  79   VOR-DME STATION FREQ.
C  581  7A   DME DATA 
C  582  7B   not used 
C  583  7C   INS DISCRETES     (SEE NOTE 4) 
C  584 7D SPARE 
C 
C   INERTIAL NAVIGATION SYSTEM DATA 
C  585     1  X-VELOCITY (DOUBLE WORDS)   10 VALUES 
C  605    21  Y-VELOCITY                  10  " 
C  625    41  FINE ROLL (SINGLE WORDS)    10  " 
C  635    51  FINE PITCH                  10  " 
C  645    61  FINE HEADING                10  " 
C  655    71  DELTA Z VELOCITY            10  " 
C  665    81  WANDER ANGLE (DOUBLE WORDS)  5  " 
C  675    91  TRUE HEADING (DOUBLE WD)     5  " 
C  685   101  LATITUDE     (DOUBLE WD)     1  " 
C  687   103  LONGITUDE    (DOUBLE WD)     1  " 
C  689   105  TRACK ANGLE  (DOUBLE WD)     1  " 
C  691   107  GROUND SPEED (DOUBLE WD)     1  " 
C  693   109  STATUS/FRAME # WORD (SINGLE)         (SEE NOTE 4) 
C  694   110  SYNC TIME                            (SEE NOTE 4) 
C  (SPARES) 
C  695-702    UNUSED
C.. 
C.. NOTES ON AMS DATA FORMAT
C..  1.  THE MS BYTE OF WORD 3 SHOWS 68000 MICROPROCESSOR PROGRAM NUMBER. 
C..      THE LS BYTE INDICATES 6800/68000 ERROR CODES.  SEE CHANNEL # 
C..      LISTING FOR DESCRIPTION OF THESE CODES.  IF NOT ERROR CODES ARE
C..      PRESENT, WORDS 4,5, AND 6 ARE REPLACED WITH LOOP TIMES WITHIN
C..      68000 PROGRAM. 
C..  2.  SEE KING AIR N2UW MANUAL, SECTION ON BUSSES, FOR COMPLETE
C..      DESCRIPTION. 
C..  3.  SEE KING AIR N2UW MANUAL, SECTION ON BUSSES, FOR COMPLETE
C..      DESCRIPTION. 
C..  4.  SEE APPENDIX C, GUIDE TO USERS OF WYOMING DATA LISTINGS, FOR 
C..      A COMPLETE DESCRIPTION.
C.. 
C*********************************************************************
C 
C THE TWO-D FORMAT IS AS FOLLOWS: 
C        WORD     CONTENT 
C          1     MIN*100+SEC
C          2     MSEC*10+8*0+4*B-OL+2*A-OL+B/A
C       3-2050   2-D IMAGES AND TIME CODES
C                TIME CODES ARE RECOGNIZED BY AN ALL-1 WORD FOLLOWED BY A BINARY
C                TIME CODE FOLLOWED BY AN ALL-0 WORD,2D-P.  FOR 
C                2D-C, DEPOL SIGNAL IN HIGH ORDER 8 BITS. 
C                     (NEW FEATURE THIS YEAR:  THERE MAY BE BLANK FRAMES
C                      WITH MAX TIME WORD, TO INDICATE WRAP-AROUND OF 
C                      24 BIT POINTER)
C 
C SLOW RECORD ARCHIVE FORMAT #50  
C   WORD   VALUE   NAME   DEFINITION                 UNITS
C   1-2      1     YMD    YYMMDD - DATE 
C   3-4      2     HMS    HHMMSS - TIME              CUT
C   5-6      3     PMB    PRESSURE                   MB 
C   7-8      4     RALT1  Radar altimeter #1 (cockpit) m
C   9-10     5     AIAS   INDICATED AIRSPEED         KTS
C  11-12     6     TS     TEMPERATURE, ROSEMOUNT     DEG.C
C  13-14     7     TR     TEMPERATURE, REVERSE FLOW  DEG.C
C  15-16     8     TDP    DEW POINT                  DEG.C
C  17-18     9*    HEAD   HEADING (MAGNETIC)         DEG. MAG.
C  19-20    10*    GS     GROUND SPEED               M/SEC
C  21-22    11*    DA     DRIFT ANGLE (+ IS RIGHT)   DEG. 
C  23-24    12     RALT2  Radar altitude, APN159     m    
C  25-26    13*    G      VERTICAL ACCELERATION      M/S**2 
C  27-28    14*    PITCH  PITCH (POS. IS UP)         DEG. 
C  29-30    15*    ROLL   ROLL  (POS. IS RIGHT)      DEG. 
C  31-32    16     ALPHA  ANGLE OF ATTACK            DEG. 
C  33-34    17     BETA   YAW ANGLE (POSITIVE IS R.) DEG. 
C  35-36    18     VOR    VOR (ANGLE FROM STATION)   DEG. MAG.
C  37-38    19     DME    DME (DIST. FROM STATION)   KM 
C  39-40    20     ROC    RATE OF CLIMB              M/S
C  41-42    21     TORQUE ENGINE TORQUE (LEFT)       FT-LBS 
C  43-44    22     CLWCP  PMS King LWC               G/M**3 
C   45             SELECT CODE, FRONT DISPLAY 
C   46             SELECT CODE, REAR DISPLAY
C  47-48    24     TURB   INDICATED TURBULENCE       IT UNITS 
C  49-50    25     TWODC  2-D CONCENTRATION, 2D-C    /LITER 
C  51-52    26     TWODI  2-D DEPOL. CONC.           /LITER 
C  53-54    27     CONC   FSSP DROPLET CONC.         /CM**3 
C  55-56    28     ALWC   LIQ WATER CONTENT,FSSP     G/M**3 
C  57-58    29     WC     LIQUID WATER CONTENT, JW   G/M**3 
C  59-60    30     TWODP  2-D CONCENTRATION, 2D-P    /LITER 
C  61-62    31     ONEDC  1D-C CONC (GT 25 UM)       /LITER 
C  63-64    32     RVAR   RELATIVE VARIANCE, FSSP 
C  65-66    33     XRR    A/C POSITION, E. OF HILO (km) 
C  67-68    34     YRR    A/C POSITION, N. OF HILO (km) 
C  69-70    35     CLWC   CSIRO LWC                  G/M**3 
C  71-72    36*    WW     VERTICAL VELOCITY          M/SEC
C  73-74    37     XPNTR  LOCATION OF POINT WRT SHR  KM EAST
C  75-76    38     YPNTR  LOCATION OF POINT WRT SHR  KM NORTH 
C  77-78    39     RHOLA  LYMAN-ALPHA VAPOR DENSITY, G/M**3 
C  79-80    40     Z      ALTITUDE                   M
C  81-82    41     TAS    TRUE AIRSPEED              M/SEC
C  83-84    42     THETA  POTENTIAL TEMPERATURE      K
C  85-86    43     THETAE EQUIVALENT POTENTIAL T.    K
C  87-88    44*    HWDIR  HORIZ WIND DIRECTION       DEG. TRUE
C  89-90    45*    HWMAG  HORIZONTAL WIND SPEED      M/S
C   91                    PILOT EVENTS (BINARY) 
C   92                    COPILOT EVENTS (BINARY) 
C   93                    TECH. EVENTS (BINARY) 
C   94                    DME SELECT FREQUENCY
C                         FILTER EVENTS (BINARY) : 1 -> CLOSED
C                         (1=PURGE;2=BACK AISLE;3=BACK WALL;
C                          4=FRONT; 6=ROT FILTER,OVERRIDE;
C                          7=ROT FILTER, STOP AT CAM; 8=INPUT OPEN) 
C   95             THUMBWHEEL EVENT + FILTER EVENT
C   96             STATUS CODE FROM REAL-TIME PROGRAM 
C  97-109          ONED   1D SPECTRUM, 13 CHANNELS   (#/LITER/12 UM)
C   110            IVREJ  % ACCEPTED BY VEL REJ, FSSP 
C   111            FASTR  FSSP FAST RESETS * 0.1
C   112            IRNGA  FSSP RANGE (1 IS RANGE 3-31 UM) 
C  113-127         FSP    FSSP SPECTRUM              (#/CM**3/UM)*10
C   128            FLAG   100*(ARCH. FMT CODE=50) + FIXED ZERO, SLOW-REC ID 
C                         (*=INERTIAL DATA IF FMT CODE=51)
C 
C  -----------2D ARCHIVE RECORDS------------
C 
C   1-2      1     YMD    YYMMDD - DATE 
C   3-4      2     HMS    HHMMSS - TIME RECORDED
C   5-6      3     STIME  START TIME FOR RECORD*100.
C   7-8      4     ETIME  END TIME FOR RECORD *100. 
C    9             NICE   NO OF ACCEPTED PARTICLES   TOTAL NO.
C   10             NWAT   NO PARTICLES SPHERICAL     TOTAL NO 
C   11             NSTREK NO REJECTED AS STREAKERS   TOTAL NO 
C   12             IOL    OVERLOAD FLAG FOR 2D       0/1
C  13-14     7     TAS    TRUE AIRSPEED, 2-D         M/SEC
C  15-16     8     CONCA  AVE CONC, ALL PART.        /LITER 
C  17-18     9     DCONCA ERROR IN CONC, ALL PART    /LITER 
C  19-20    10     CONCW  CONC OF SPHERICAL PART.    /LITER 
C  21-22    11     DCONCW ERROR IN SPH. PART CONC    /LITER 
C  23-24    12      -     not used
C  25-26    13     DBZA   DBZ for all particles (rain)    
C  27-28    14     DBZW   DBZ for those spherical 
C  29-30    15     RRA    rain rate for all particles, mm/hr
C  31-32    16     RR     RAINFALL RATE, spherical   MM/HR
C  33-34    17      -     not used
C  35-36    18     AAWC   water contant, all, rain   G/M**3 
C  37-38    19     ARWC   water content, spherical   G/M**3 
C  39-40    20     SVOL2  SAMPLE VOLUME FOR RECORD   LITERS 
C  41-42    21     CONCD  DEPOL SIGNAL CONCENTRATION /LITER 
C  43-82           ICON   NO PARTICLES/SEC FROM STIME, BY SECONDS.
C  83-86                  SPARES
C   87             NDEPOL NUMBER OF DEPOL-SIGNAL PARTICLES
C  88-127          NSZ    40 SIZE CLASSES, ALL PRTCLS TOT # 
C                         (1ST 30, SIZE CLASSES; NEXT 9, SIZES, 40=TOTAL >30TH) 
C   128            IPROB  PROBE FLAG, 1=C, 2=P
C 
C  -----------AIR MOTION SENSING ARCHIVE RECORD ------- 
C 
C   WORD   VALUE   NAME   DEFINITION                   UNITS
C   1-2      1     YMD    YYMMDD - DATE 
C   3-4      2     HMS    HHMMSS - TIME RECORDED
C   5-6      3     PMB    PRESSURE                     MB 
C   7-8      4     ROC    PRESSURE RATE OF CLIMB       M/S
C   9-10     5     AIAS   INDICATED AIRSPEED           KTS
C  11-12     6     WCUNC  JW UNCORRECTED               G/M**3 
C  13-14     7     RALT2  RADAR ALTITUDE (FINE)        M      
C  15-16     8     THI    TRUE HEADING (INS 5 HZ)      DEG.TRUE 
C  17-18     9     HEAD   HEADING (MAGNETIC)           DEG.MAG
C  19-20    10     WK2    POWER, PMS KING PROBE        WATTS
C  21-22    11     TWIRE2 PMS-KING LWM WIRE TEMP       DEG. K 
C  23-24    12     GSI    GROUND SPEED (INS 1HZ)       M/S
C  25-26    13     G      VERTICAL ACCEL (GYRO)        M/S**2 
C  27-28    14     PITCH  PITCH(+ UP) (GYRO)           DEG
C  29-30    15     ROLL   ROLL (+ RIGHT)  (GYRO)       DEG
C  31-32    16     ALPHA  ANGLE OF ATTACK              DEG
C  33-34    17     BETA   SIDESLIP ANGLE (+RIGHT)      DEG
C  35-36    18     VOR    VOR (ANGLE FROM STATION)     DEG. MAG.
C  37-38    19     DME    DME (DIST. FROM STATION)     KM 
C  39-40    20     ACZ3   VERTICAL ACCEL (INS)         M/S**2 
C  41-42    21     PITCHI PITCH (INS)                  DEG
C  43-44    22     ROLLI  ROLL  (INS)                  DEG
C  45-46    23     THF    HEADING (INS, FINE RESOLV)   DEG.TRUE 
C  47-48    24     WAI    PLATFORM WANDER ANGLE (INS)  DEG.TRUE (CCW, TRUE) 
C  49-50    25     GSF    GROUND SPEED (10 HZ, INS)    M/S
C  51-52    26     DAI    DRIFT ANGLE (10 HZ, INS)     DEG
C  53-54    27     WGG    VERTICAL SPEED (GYRO)        M/S
C  55-56    28     WP3    VERTICAL SPEED (INS)         M/S
C  57-58    29     ALATI  LATITUDE (INS)               DEG(POS. NORTH)
C  59-60    30     ALONI  LONGITUDE (INS)              DEG(POS. EAST) 
C  61-62    31     TKI    TRACK ANGLE (1 HZ, INS)      DEG.TRUE 
C  63-64    32     TKF    TRACK ANGLE (10 HZ, INS)     DEG.TRUE 
C  65-66    33     WK     UW-KING LWM POWER            WATTS
C  67-68    34     TWIRE  UW-KING LWM WIRE TEMP        DEG. K 
C  69-70    35     WI     VERTICAL WIND SPEED (INS)    M/S
C  71-72    36     WW     VERTICAL WIND SPEED (GYRO)   M/S
C  73-74    37     PITCHC CORRECTED PITCH (GYRO)       DEG
C  75-76    38     A1     Y-INT FOR Re-Nu RELATION
C  77-78    39     B1     SLOPE FOR Re-Nu RELATION
C  79-80    40     TOVEN  ALTITUDE #1 OVEN TEMP        C
C  81-82    41     TAS    TRUE AIRSPEED                M/S
C  83-84    42     HWDIRI HORIZ WIND DIRECTION (INS)   DEG.TRUE 
C  85-86    43     HWMAGI HORIZ WIND MAGNITUDE (INS)   M/S
C  87-88    44     FP1    PRESSURE AT FILTER INLET     MB 
C  89-90    45     FP2    PRESSURE DIFFERENCE ACROSS FILTERS, MB
C   91                    PILOT EVENTS   (BINARY) 
C   92                    COPILOT EVENTS (BINARY) 
C   93                    TECH. EVENTS   (BINARY) 
C   94                    DME SELECT FREQUENCY (E.G.11320)
C   95                    INS EVENTS (BINARY) 
C   96                    INS STATUS (BINARY) 
C   97                    INS LAST FRAME NUMBER 
C   98                    SYNC TIME (MS*10) 
C  128             FLAG   100*(ARCH.CODE=51)+ 11
C 
C 
C                 2.  CHANGED ARCHIVING TO SAVE VREJ = FRACTION ACCEPTED, 
C 
C 
C*********************************************************************
C 
C 
      implicit integer*2 (I-N)
      COMMON IBUF(2050),NWD,IWD,IYR,IMO,IDY,IHR,IMIN,ISEC,
     A       MSEC, IRNGA, IRNGB, IRATE, IPROBE, 
     A       IAOVLD, IBOVLD, IX, IY, IA, IEDGE, JEDGE, NGAP,ITMWRD(2),
     A       I2DDP, IERR, ISPACE, 
     B       DECL, ISLOW, NREC, NFILE, LU,
     B       VALUE(64), PVALUE(64), IPRAM(5),AVALUE(64),
     $       JTMWRD(684)
      INTEGER*4 RECORD,BLOCKS 
c     CHARACTER NAME*32,DIRPATH*9,IFLNAM*6
      CHARACTER*15 NAME
      character*9 DIRPATH
      character*6 IFLNAM
      character*2 idrwfg
      DIMENSION IRECORD(2),IBLOCKS(2) 
      DIMENSION ISIZE(2), IDCB(16), 
     1          MESSG(20), IVALUE(128), JVALUE(128), KVALUE(128), 
     2          MESSGA(14) , MSG(4) 
      DIMENSION TASAVG(2),NTASAV(2),TASAV(2)
C 
      EQUIVALENCE (RECORD,IRECORD), (BLOCKS,IBLOCKS)
C 
C 
C############# ARCHIVE EQUIVALENCE BLOCK ################ 
C 
C.......  type-0 archive file:  VALUE, IVALUE 
      EQUIVALENCE   (VALUE(3),PMB),           (VALUE(41),TAS),
     $              (VALUE(4),RALT1),         (VALUE(42),THETA),
     $              (VALUE(5),AIAS),          (VALUE(43),THETAE), 
C....... (note: TS and TR are deg.C;  TRM and TRF are Kelvin) 
     $              (VALUE(6),TS),            (VALUE(44),HWDIR),
     $              (VALUE(7),TR),            (VALUE(45),HWMAG),
     $              (VALUE(8),TDP), 
     $              (VALUE(9),HEAD),
     $              (VALUE(10),GS),            !now INS value 
     $              (VALUE(11),DA),            !  " 
     $              (VALUE(12),RALT2 )         !APN-159 
      EQUIVALENCE   (VALUE(13),G),
     $              (VALUE(14),PITCH),
     $              (VALUE(15),ROLL), 
     $              (VALUE(16),ALPHA),
     $              (VALUE(17),BETA), 
     $              (VALUE(18),VOR),
     $              (VALUE(19),DME),
     $              (VALUE(20),ROC),
     $              (VALUE(21),TORQUE), 
     $              (VALUE(22),CLWCP)          !PMS (NCAR) version
      EQUIVALENCE   (IVALUE(45),ISC1),(IVALUE(46),ISC2), !select codes
     $              (VALUE(24),TURB),          !MRI turbulence meter
     $              (VALUE(25),TWODC),
     $              (VALUE(26),TWODI),         !2DC polarized-light signal
     $              (VALUE(27),CONC),          !FSSP concentration
     $              (VALUE(28),ALWC),          !FSSP lwc. 
     $              (VALUE(29),WC),            !JW
     $              (VALUE(30),TWODP),
     $              (VALUE(31),ONEDC),         !260X probe for Hawaii 
     $              (VALUE(32),RVAR ),         !rel. variance, FSSP counts
     $              (VALUE(33),XRR),           !location east of Hilo (km)
     $              (VALUE(34),YRR),           !location north of Hilo (km) 
     $              (VALUE(35),CLWC ),         !UW version, King probe
     $              (VALUE(36),WW),            !vertical wind 
     $              (VALUE(37),XPNTR),         !cloud reference point in use
     $              (VALUE(38),YPNTR),
     $              (VALUE(39),RHOLA ),        !Lyman-alpha vapor density 
     $              (VALUE(40),Z) 
      EQUIVALENCE (AVALUE,KVALUE) 
      EQUIVALENCE   (AVALUE(3),APMB),           (AVALUE(41),ATAS),
     $              (AVALUE(4),AROC),          (AVALUE(42),BHWDIR), 
     $              (AVALUE(5),AAIAS),        (AVALUE(43),BHWMAG),
     $              (AVALUE(6),WCUNC),            (AVALUE(44),AHWDIR),
     $              (AVALUE(7),RRALT2),           (AVALUE(45),AHWMAG),
     $              (AVALUE(8),BTHI), 
     $              (AVALUE(9),AHEAD),
     $              (AVALUE(10),WK2), 
     $              (AVALUE(11),TWIRE2),
     $              (AVALUE(12),BGSI) 
      EQUIVALENCE   (AVALUE(13),AG),
     $              (AVALUE(14),APITCH),
     $              (AVALUE(15),AROLL), 
     $              (AVALUE(16),AALPHA),
     $              (AVALUE(17),ABETA), 
     $              (AVALUE(18),AVOR),
     $              (AVALUE(19),ADME),
     $              (AVALUE(20),BG),
     $              (AVALUE(21),BPITCH),
     $              (AVALUE(22),BROLL)
      EQUIVALENCE   (AVALUE(23),BTHF),
     $              (AVALUE(24),BWAI),  
     $              (AVALUE(25),BGSF),
     $              (AVALUE(26),BDA), 
     $              (AVALUE(27),AWP), 
     $              (AVALUE(28),BWP), 
     $              (AVALUE(29),BLAT),
     $              (AVALUE(30),BLON),
     $              (AVALUE(31),BTKI),
     $              (AVALUE(32),BTKF),
     $              (AVALUE(33),WK),  
     $              (AVALUE(34),TWIRE), 
     $              (AVALUE(35),BWW), 
     $              (AVALUE(36),AWW), 
     $              (AVALUE(37),PITCHC),
     $              (AVALUE(38),A1 ), 
     $              (AVALUE(39),B1 ), 
     $              (AVALUE(40),TOVEN)
C 
C################# END ARCHIVE EQUIVALENCE BLOCK ################ 
C 
      LOGICAL START 
      EQUIVALENCE (BUF,JBUF),(MESSG(8),MESS8),
     .            (IPRAM(4),MINI),  (IPRAM(3),I2D), 
     1            (MESSG(14),MESS14), (IBUF(890),IPEVNT), 
     2            (IBUF(891),ICEVNT), (IBUF(892),ITEVNT), 
     3            (IBUF(894),IFEVNT), (VALUE,IVALUE), (PVALUE,JVALUE) 
      EQUIVALENCE (IBUF(905),INSEVT)
C...
      DATA DIRPATH/'./ARKIVE/'/
c     DATA MESSGA/2H *,2HAM,2HS*,2H E,2HNT,2HER,2H D,2HAT,2HA ,2HFI,
c    1            2HLE,2H N,2HAM,2HE /
c     DATA MSG/2HGL,2HIT,2HCH,2H  / 
      DATA TASAVG/2*0./,NTASAV/2*0/ 
c     DATA MSG1/2H01/,MSG2/2H02/
c     DATA MESSG /2H *,2HAM,2HS*,2H F,2HMP,2H E,2HRR,2H  ,2H  ,2H  ,
c    *            2H T,2HRA,2HP ,2H  ,2H F,2HIL,2HE ,2H  ,2H  ,2H  /
      DATA ISIZE /2000,2000/,  START /.TRUE./ 
C....... FORMAT CODE = 60 FOR masscomp version
C.......                 (51 IF INS IS INSTALLED) 
      DATA NFMT/50/ 
      DATA NMFL/0/  
      DATA IDRW2D/1/  
c     CALL RMPAR (IPRAM)
c     CALL FPARM(IFLNAM)
c     CALL LIBER(1) 
c     IF(IPRAM(3).EQ.0)IDRW2D=0 
c     LU=LOGLU(I) 
        lu=0
c     WRITE(6,5559) 
5559  FORMAT(1X,"DO YOU WANT 2D IMAGES? Y/N _") 
c     READ(5,5558) IDRWFG 
5558  FORMAT(A2)
c     IF(IDRWFG.EQ.'n ' .or. idrwfg.eq.'N ' )IDRW2D=0
c     write(0,'(" name of data file (6 char):"$)')
1234  FORMAT(14A2)
c     READ(5,'(A6)') IFLNAM 
c     CALL FMPBUILDPATH(NAME,DIRPATH,IFLNAM,0,0,0,1,ISIZE,0,0)
c     name=dirpath//iflnam
    5 CONTINUE
C   5 DO 10  I = 1, 3 
C        MESSG(I+17) = IFLNAM(I)
C  10 CONTINUE
c     ITRAP = 2HCR
C.....INITIALIZATION CALL 
c     CALL OUT(IDCB,IERR,NAME,ISIZE,1,0,11,999,VALUE,NMFL)  
C     CALL CREAT (IDCB,IERR,NAME,ISIZE,1,0,11)
c     IF (IERR .LT. 0) GO TO 900
C 
C------------------------------------------------------------------------ 
C 
C                        DECLINATION
C 
C------------------------------------------------------------------------ 
C 
C......... Hilo:  11.2
      DECL = 11.2 
C 
c     ITRAP = 2HWR
      DO 20 I=21,43 
 20   PVALUE(I)=0.
c     CALL VMOV(0.,0,PVALUE(21),1,23) 
C 
  100 CALL INPUT (ISTAT,IDRW2D,MINI)
C     WRITE(LU,3333) IDRW2D 
C3333 FORMAT(1X,"IDRW2D=",I6) 
      IRNGA=IRNGA-1 
      IRNGB=IRNGB-1 
      IF(ISLOW.EQ.-999)GO TO 800
      IF (ISTAT .EQ. 4) GO TO 800 
      IF (ISLOW .EQ. 0) GO TO 300 
C CORRECT SYSTEM MALFUNCTION, HOUR CHANGE IS ONE SEC LATE 
      IF(IMIN+ISEC.EQ.0) IHR=IHR+1
C 
101   IF(START) TIM1=IHR*3600.+IMIN*60.+ISEC
C..........BLOCK THE SLOW DATA. 
  200 START = .FALSE. 
      CALL KCALC
      IVALUE(91) = IPEVNT 
      IVALUE(92) = ICEVNT 
      IVALUE(93) = ITEVNT 
C....  IFEVNT NOW HAS FILTER EVENTS AND THUMBWHEEL
      IVALUE(95) = IFEVNT 
      IVALUE(96)=IBUF(332)
      ISC1=IBUF(330)
      ISC2=IBUF(331)
      VALUE(1)=10000.*IYR+100*IMO+IDY
      VALUE(2)=10000.*IHR+100*IMIN+ISEC 
C.....AVERAGE AIRSPEEDS FOR 2D PROBES 
      TASAVG(1)=TASAVG(1)+TAS 
      NTASAV(1)=NTASAV(1)+1 
      TASAVG(2)=TASAVG(2)+TAS 
      NTASAV(2)=NTASAV(2)+1 
C..     STORE FORMAT CODE 
      IVALUE(128)=100*NFMT
      IF(KVALUE(1).NE.0)IVALUE(128)=100*(NFMT+1) 
c902   CALL OUT(IDCB,IERR,NAME,ISIZE,1,0,11,0,VALUE,NMFL)  
902   continue
903   IF(IAND(INSEVT,o'100').EQ.o'100')GO TO 100
      IF(KVALUE(128).EQ.0)GO TO 100 
      AVALUE(1)=VALUE(1)
      AVALUE(2)=VALUE(2)
      KVALUE(91)=IPEVNT 
      KVALUE(92)=ICEVNT 
      KVALUE(93)=ITEVNT 
      KVALUE(95)=INSEVT 
      KVALUE(128)=100*NFMT+KVALUE(128)
c906   CALL OUT(IDCB,IERR,NAME,ISIZE,1,0,11,0,AVALUE,NMFL)   
906   continue
      GO TO 100 
C 
C..........BLOCK THE 2D DATA. 
  300 IF (START) GO TO 100
      IPROB=IAND(IBUF(2),1)+1
      IF(TASAVG(IPROB).LE.0.) GO TO 911 
      TASAV(IPROB)=TASAVG(IPROB)/(NTASAV(IPROB)+.0001)*1.02 
      TASAVG(IPROB)=0.
      NTASAV(IPROB)=0 
 911  CALL PMS (ISTAT,TIM1,TASAV(IPROB),IDRW2D) 
      IF (ISTAT .LT. 0) GO TO 100 
c904   CALL OUT(IDCB,IERR,NAME,ISIZE,1,0,11,0,PVALUE,NMFL)   
904   continue
      GO TO 100 
C 
C..........CLOSE THE FILE, TRUNCATE THE UN-NEEDED BLOCKS. 
c 800 ITRAP = 2HCL
800   continue
c     CALL OUT(IDCB,IERR,NAME,ISIZE,1,0,11,-999,VALUE,NMFL)   
c     IERR=FMPPOSITION(IDCB,IERR,RECORD,POSITION) 
c     IERR=FMPCLOSE(IDCB,IERR)
c     BLOCKS=RECORD+1 
c     TYPE=FMPOPEN(IDCB,IERR,NAME,'RWOXQ',0)
c     IERR=FMPTRUNCATE(IDCB,IERR,BLOCKS)
c     IERR=FMPCLOSE(IDCB,IERR)
c     IF (IERR .GE. 0) STOP 
      stop
C 
C..........FMP ERROR EXIT.
  900 WRITE(6,901) IERR 
901   FORMAT(" *AMS* FMP ERROR, CODE ",I4)
c     IERR=FMPCLOSE(IDCB,IERR)
      STOP
      END 
