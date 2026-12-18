FTN4X 
      PROGRAM KNG (),CALCULATES AND DISPLAYS DATA <850730.0016> 
C....... VERSION FOR HAWAII - WAC 
C.....EXECUTIVE PROGRAM FOR KING AIR REAL TIME AIRCRAFT SYSTEM
C.....     1.  GETS DATA FROM 68000 MICROPROCESSOR
C.....     2.  PROCESSES DATA FOR REAL TIME DISPLAY AND 
C.....         CONTROL
C.....     3.  SCHEDULES OTHER PROGRAMS FOR SPECIAL TASKS.  
C.....         THESE PROGRAMS ARE SELECTED THROUGH RUN STRING 
C.....         RU,KNG,IP1,IP2,IP3,IP4,IP5 
C.....         PRESENTLY, THESE PROGRAMS ARE
C.....             IP1=1       KPLOT     HANDLES MOST OF TERMINAL 
C.....                                   COMMUNICATIONS AND PLOTTING. 
C.....                                   PROMPTED BY TECH EVENT 5 ON
C.....                                   AIRCRAFT.
C.....             IP4=1       KSCPP     SCPP-1 CLOUD SELECTION.  NOT 
C.....                                   USED, HAWAII. CLD SEL IN MAIN PROG.
C.....     4.  USAGE: 
C.....                RU,KNG,1          (TO RUN KPLOT AUX PROGRAM)  
C.....        
C.....         NORMALLY:
C.....                RU,KNG,1  
C.....                           FOR BASIC DATA LOGGING AND DISPLAY 
C.....         MININUMUM SYSTEM:
C.....                RU,KNG,0     OR    RUN,KNG
C.....                           FOR BASIC DISPLAY WITHOUT TERMINAL 
C.....                           COMMUNICATIONS OR PLOTTING 
C.....         PROGRAM 'LOAD' MUST ALSO BE MEMORY RESIDENT FOR KPLOT
C.....               TO FUNCTION. 
C.....      
C.....     5.  SPECIAL FUNCTIONS
C.....           RU,KNG,1 
C.....           PRESS TECH EVENT 5 
C.....           ANSWER WITH "DM"  (DISPLAY MOMENTS)
C.....           THIS FUNCTION DISPLAYS ANALOG,DIGITAL AND HOUSEKEEPING 
C.....                 DATA ON CRT IN RAW COUNTS, STD. DEVIATION OF 
C.....                 VALUES DURING PERIOD, AND SCIENTIFIC UNITS.
C.....
C.....     6.  ALERT FUNCTIONS
C....         CHECKS FOLLOWING AND SETS BITS INTO IALERT
C.....FORMATS:
C.... 
C.................16TH  BIT IN IALERT  IS  DRAWER TEMP >95
C.................15TH  BIT IN IALERT  IS  FAA CLEARANCE MONITOR
C.................14TH  BIT IN IALERT  IS  MOCA ALTITUDE MONITOR  
C.................13TH  BIT IN IALERT  IS  ALT#1 OVEN TEMPERATURE 
C.................12TH  BIT IN IALERT  IS  INS FAIL (IF POWER ON) 
C.................11TH  BIT IN IALERT  IS  APN 159 RADAR ALT (IF ON)
C.................10TH  BIT IN IALERT  IS  UNASSIGNED 
C................. 9TH  BIT IN IALERT  IS  UNASSIGNED 
C................. 8TH  BIT IN IALERT  IS  UNASSIGNED 
C................. 7TH  BIT IN IALERT  IS  UNASSIGNED 
C................. 6TH  BIT IN IALERT  IS  ROSEMOUNT VS REV FLOW CHECK
C................. 5TH  BIT IN IALERT  IS  DEW POINT =< TEMP CHECK    
C................. 4TH  BIT IN IALERT  IS  PMB VS PMB (VCO) CHECK     
C................. 3TH  BIT IN IALERT  IS  ALT2 VS ALT1 CHECK         
C................. 2TH  BIT IN IALERT  IS  UNASSIGNED 
C................. 1TH  BIT IN IALERT  IS  UNASSIGNED 
C 
C******************************************************************** 
C 
C 
C*******************************************************************
C 
C****************************************************************** 
C*****   INPUT BUFFER FROM 68000 MICROPROCESSOR:
C****************************************************************** 
C        WORDS          CONTENT 
C...(STATUS BUFFER) 
C          1        177777B  =  BIT TEST PATTERN
C          2        0        =  BIT TEST PATTERN
C          3        6800/68000 STATUS 
C         4-7       ERROR CODES TO ELABORATE ON STATUS
C          8        SELECT CODES AND DATA FROM FRONT DISPLAY
C          9        SELECT CODES AND DATA FROM REAR  DISPLAY
C...(PMS BUFFER:  ALL BCD)
C         10        MINUTES*100+SECONDS 
C         11        0.1S*1000+RANGEA*100+RANGEB*10+8+DATA RATE
C         12        YEAR*100+MONTH
C         13        DAY*100+HOUR
C         14        2DA DEPOL-SIGNAL PARTICLES
C         15        2DB SHADOW-OR PARTICLE COUNT
C         16        2DA O'L, MSEC 
C         17        2DB O'L, MSEC 
C         18        TAS CLOCK FREQUENCY, KHZ
C         19        2D RATE*1000+CLOCK SOURCE*100+REC STATUS*10+TAPE# 
C         20        END ELEMENT A1
C         21        END ELEMENT B1
C         22        END ELEMENT A32 
C         23        END ELEMENT B32 
C         24        N.A.
C         25        N.A.
C         26        N.A.
C         27        N.A.
C         28        2DA SHADOW-OR SIGNAL
C         29        N.A.
C         30        N.A.
C         31        N.A.
C...(HOUSEKEEPING:  CH 5-29)
C.....(HOUSEKEEPING II: K81 202)
C         32  1     +5V, PROCESSOR BUSS (6.8K AND 68K)
C         33  2     +15 V, DIGITAL BUSS 
C         34  3     -15V, DIGITAL BUSS
C         35  4     +5V, KDM
C         36  5     -4.990V REFERENCE 
C.....(CURRENT MONITOR K77103)
C         37  6     MAIN 300A LEFT               (CURRENT MONITOR K77103) 
C         38  7     DATA SYSTEM MAIN 300A                    "
C         39  8     DEICE, 100A                              "
C         40  9     28VDC SUPPLY, 100A                       "
C         41 10     110V 60HZ 150A                           "
C         42 11     MAIN 300A, RIGHT                         "
C         43 12     110V 400HZ, 150A                         "
C         44 13     -4.990 V REFERENCE          (K81 202 HOUSE II)
C         45 14     ACCELEROMETER REFERENCE VOLTS    (K77104) 
C         46 15     NCAR ICE NUCLEUS CHAMBER TEMP (FOR SCPP)
C         47 16     400 HZ VOLTS (RMS)          (K77102   ) 
C         48 17     CONTROL DRAWER TEMPERATURE      " 
C         49 18     28VDC A/B-D/B                   " 
C         50 19     +15VDC A/B                      " 
C         51 20     -15VDC A/B                      " 
C         52 21     +9VDC   A/B                     " 
C         53 22     -9VDC   A/B                     " 
C         54 23     +5VDC  A/B-D/B                  " 
C         55 24     NCAR ICE NUCLEUS HUMIDITY BATH TEMP (SCPP)
C**********C         56 25     -12VDC  KDM 68K BUSS            "  
C         56 25     NCAR ICE NUCEUS COUNTS   (SCPP)   
C...(REFERENCE VOLTAGES)
C         57  1     -4.99V REFERENCE FOR CHANNELS 40,41 
C         ..  .            ........................ 
C         71 15     -4.99V REFERENCE FOR CHANNELS 68-69 
C...(DIGITAL BUSS CHANNELS) 
C         72        PILOT EVENTS
C         73        RIGHT-SEAT EVENTS 
C         74        TECHNICIAN EVENTS 
C         75        TECHNICIAN THUMBWHEEL EVENTS
C         76        FILTER SAMPLER EVENTS 
C         77        SPARE EVENTS
C         78        SPARE EVENTS
C         79  1     TORQUE
C         80  2     HEADING 
C         81  3     VOR 
C         82  4     DOPPLER DRIFT ANGLE - NOT AVAILABLE, HAWAII 
C         83  5     DOPPLER GROUND SPEED - NOT AVAILABLE, HAWAII
C         84  6     VOR/DME STATION FREQUENCY 
C         85  7     DME 
C         86  8     DECELERATOR - NOT USED, HAWAII
C         87  9     INS DISCRETES 
C         88 10     SPARE 
C...(FSSP AND 1D SPECTRA) 
C       89-103      FSSP SPECTRUM (15 CHANNELS) 
C      104-116       1D  SPECTRUM (13 CHANNELS) 
C        117        FSSP STROBES INCLUDING VREJ PULSES
C        118        FSSP FAST-RESETS * 10 (WHEN NCAR FSSP USED) 
C...(ANALOG CHANNELS, FIRST AND SECOND MOMENTS OF 10 SAMPLES) 
C   40 119-122  1   IAS                          K81101B
C   41 123-126  2   DPR                             " 
C   42 127-130  3   DPA                             " 
C   43 131-134  4   DPB                             " 
C   44 135-138  5   PITCH                           " 
C   45 139-142  6   PITCH REF                       " 
C   46 143-146  7   ALT#1                           " 
C   47 147-150  8   REVERSE FLOW TEMPERATURE (MINCO)    " 
C   48 151-154  9   ROLL                            " 
C   49 155-158  10  ROLL REFERENCE                  " 
C   50 159-162  11  ALTITUDE #2                     " 
C   51 163-166  12  RATE-OF-CLIMB                   " 
C   52 167-170  13  DEW POINT                       " 
C   53 171-174  14  ROSEMOUNT TEMPERATURE           " 
C   54 175-178  15  FILTER SAMPLER PRESSURE #1      " 
C   55 179-182  16  FILTER SAMPLER PRESSURE #2      " 
C   56 183-186  17  MRI TURBULENCE METER            " 
C   57 187-190  18  NOT USED, HAWAII
C   58 191-194  19  NOT USED, HAWAII
C   59 195-198  20  SPARE 
C   60 199-202  21  JW PROBE
C61-66 203-226 22-27 SPARES (10HZ)
C   67 227-230  28  LYMAN-ALPHA HUMIDITY
C   68 231-234  29  KING PROBE, PMS VERSION 
C   69 235-238  30  KING LW PROBE, UW VERSION 
C...(10 HZ DIGITAL CHANNELS FIRST AND SECOND MOMENTS) 
C      239-242  1   ACCELEROMETER                K77104 
C      243-246  2   VCO ALT#1 (NOT USED, HAWAII)    " 
C      247-250  3   RADAR ALTITUDE APN 159  
C      251-254  4   SPARE 
C      255-258  5   FSSP TOTAL STROBES
C...(10 HZ VALUES FOR VERTICAL VELOCITY)
C      259-268  1   ACCELEROMETER     (VERT1) 
C      269-278  2   IAS               (VERT2) 
C      279-288  3   DPR               (VERT3) 
C      289-298  4   DPA               (VERT4) 
C      299-308  5   DPB               (VERT5) 
C      309-318  6   PITCH             (VERT6) 
C      319-328  7   PITCH REFERENCE   (VERT7) 
C...(SPARES)
C      329-384      SPARES
C...(INS DATA ) 
C      385-394  1   VX                 (VXI)
C      395-404  11  VY                 (VYI)
C      405-414  21  ROLL               (ROLLI)
C      415-424  31  PITCH 
C      425-434  41  AZIMUTH            (YAWI) 
C      435-444  51  VZ COUNTS          (VZI)
C      445-454  61  WANDER ANGLE (5 DOUBLE WORDS)     (WAI) 
C      455-464  66  TRUE HEADING  "  "      "         (THI) 
C      465-466  71  LATITUDE  (DOUBLE WORD)           (ALATI) 
C      467-468  72  LONGITUDE    "    "               (ALONI) 
C      469-470  73  TRACK ANGLE  "    "               (TKI) 
C      471-472  74  GROUND SPEED "    "               (GSI) 
C      473      75  STATUS FRAME #                    (STATI) 
C      474      76  SYNC TIME                        (SYNCI) 
C****************************************************************** 
C 
C 
C 
C****************************************************************** 
C*****   OUTPUT BUFFER TO 68000 MICROPROCESSOR: 
C****************************************************************** 
C     WORD              CONTENT 
C      1-6      FRONT DISPLAY DECIMAL POINT CONTROL FOR 6 CHANNELS
C     7-12      REAR  DISPLAY DECIMAL POINT CONTROL FOR 6 CHANNELS
C     13-18     FRONT DISPLAY DATA FOR 6 CHANNELS 
C     19-24     REAR  DISPLAY DATA FOR 6 CHANNELS 
C     25-30     FRONT DISPLAY CHANNEL NUMBERS FOR DISPLAY 
C     31-36     REAR DISPLAY CHANNEL NUMBERS FOR DISPALY
C       37      TAS  (0-204 FOR 0-125 M/S)
C       38      CAMERA CONTROL (-1 TO CLOSE IRIS) 
C       39      REAR ERROR LIGHT (-1 TO LIGHT)
C       40      ERECTION CONTROL (-1 TO DISABLE)
C       41      SPARE 
C       42      SPARE 
C     43-50     8 WORD BUFFER TO BE COPIED ONTO TAPE: 
C                   43 - PROGRAM KEYWORD AND EVENT CODES. BIT 14 TO 
C                        INDICATE JWLW UPDATE, 13 FOR GYRO ERECT. DSBL. 
C                        BITS 7-0: FORMAT CODE=1 (MAY 1981) 
C                                             =2 (JAN 1982, JW PRIMARY) 
C                                             =3 (JAN 1982, FSSP PRIMARY) 
C                   44 - KEYWORD FROM COMPUTER, EXPLAINING MEANING OF 
C                        4-WD BUFFER TO FOLLOW
C                  45-48 -BUFFER FROM COMPUTER (MESSAGES, DECL, ALT SETTING,
C                         CREW,ETC.)
C...SCPP           45    CLOUD CATEGORY IN EFFEECT
C                  46    NUMBER IN A CATEGORY 
C                  47    NUMBER IN B CATEGORY 
C                  48    NUMBER IN C CATEGORY 
C                  49,50 -SELECT CODES, FRONT AND REAR DISPLAYS 
C*****************************************************************
C 
C 
C 
C*****************************************************************
C*****   CHANNEL ASSIGNMENTS FOR DISPLAY
C*****************************************************************
C   1     ANSWER FROM CLOUD TEST PASS 
C   2     10-S AVERAGE JW LWC (G M**-3) AT SELECTED POINT 
C   3     10-S AVERAGE 2DC CONCENTRATION AT SELECTED POINT
C   4     MAX 2DC CONC, 1 KM AVE, ON PASS (/L)
C   5     VERT VEL, 1 KM AVE AT POINT (M/S) 
C   6     AVE BUOYANCY, 1 KM AVE AT TEST POINT (VIRT POT TEMP, K) 
C   7     LENGTH OF TEST PASS IN CLOUD
C   8     VERTICAL ERROR, PARCEL TRACER (FT;  + => HIGH)
C   9     HORIZONTAL ERROR, PARCEL TRACER (M;  + => TOO FAR RIGHT)
C   10    AVE TEMPERATURE IN SELECTED REGION (C)
C   11    DISTANCE TO POSITION MARK #2 (RS EVENT 10)
C   12    HEADING TO POSITION MARK SET BY R-SEAT EVENT 10 
C   13    DIFFERENCE, ACTUAL - TARGET ALTITUDE, DURING TIMED DESCENT
C   14    AVERAGE WIND, 10-S RUNNING AVERAGE    
C   15    FSSP FRACTION PASSING V REJ TEST
C   16    FSSP TOTAL PARTICLE COUNTS
C   17    FSSP DROPLETS CM**-3
C   18    FSSP LWC (G/M**3) 
C   19    CSIRO LWM LIQUID WATER CONTENT (G/M**3)  (UW VERSION) 
C   20    CSIRO LWM LIQUID WATER CONTENT (G/M**3)  (PMS VERSION)
C   21    HEADING TO CANDIDATE CLOUD (DEG. MAGNETIC) (AUTOMATIC MARKER) 
C   22    DISTANCE TO CANDIDATE CLOUD (N. MI.)
C   23    CLOUD NUMBER
C   24    TIME AFTER FIRST PASS (MIN:SEC) 
C   25    TIMER, TIME REMAINING (MIN:SEC).  SET BY RIGHT SEAT EVENT 
C   26    QTOT
C   27    ESTIMATED TIME OF RETURN TO CLOUD, SINCE 1ST PASS (MIN:SEC) 
C   28    VOR OF TARGET, DRIFTING   
C   29    DME OF TARGET, DRIFTING 
C   30    MAXIMUM 2DP CONCENTRATION AT POINTER (/LITER) 
C   31    HEADING TO MAXIMUM 2DP POINT (DEG MAGNETIC) 
C   32    DISTANCE TO MAXIMUM 2DP POINT (N. MI.)
C   33    ESTIMATED TIME UNTIL RETURN TO POINTER LOCATION 
C   34    FSSP DEAD TIME (%)
C   35    FSSP TOTAL STROBES (INCL VEL-REJ PARTICLES) 
C   36    260X TOTAL PARTICLES/S  
C   37    LENGTH OF THIS (OR LATEST) PASS THROUGH CLOUD 
C   38    INS VERTICAL WIND (M/S) 
C   39    OAP 1D CH 3-15 PARTICLE CONCENTRATION (/LITER)
C   40    INDICATED AIRSPEED (KNOTS)
C   41    ALTITUDE #1 (IN HG) 
C   42    ALTITUDE #1 (MB)
C   43    ALTITUDE #1 (FT)
C   44    ROSEMOUNT TEMPERATURE (C) 
C   45    ROSEMOUNT POTENTIAL TEMPERATURE (K) 
C   46    DEW POINT (C) 
C   47    DEW POINT DEPRESSION  (C) 
C   48    SPECIFIC HUMIDITY (G/KG)
C   49    ROSEMOUNT EQUIVALENT POTENTIAL TEMPERATURE (K)
C   50    TRUE AIRSPEED (KTS) 
C   51    LEFT ENGINE TORQUE (FT-LBS) 
C   52    MRI TURBULENCE (IT UNITS) 
C   53    JW LIQUID WATER CONTENT (G/M**3)
C   54    DME (N. MI.)
C   55    VOR (DEG MAGNETIC)
C   56    HEADING (DEG MAGNETIC)
C   57    ALTITUDE #2 (FT)
C   58    HORIZONTAL WIND MAGNITUDE (KTS) 
C   59    RATE OF CLIMB (FT MIN)
C   60    HORIZONTAL WIND DIRECTION (DEG) 
C   61    GROUND SPEED FROM INS 
C   62    DOPPLER DRIFT ANGLE (DEG.  + IS RIGHT DRIFT) - NOT AVAILABLE, HAWAII
C   63    REVERSE FLOW TEMPERATURE (C)
C   64    HORIZONTAL WIND VECTOR (DIRECTION(TRUE)/10*100+MAGNITUDE(KTS)) <<-NOTE
C   65    JW LWC, CORRECTED FOR OFFSET AND TAS
C   66    POTENTIAL TEMPERATURE (K) CALCULATED FROM REV. FLOW TEMPERATURE 
C   67    VERTICAL WIND (M/S) 
C   68    WET-EQUIVALENT POTENTIAL TEMPERATURE
C   69    ACCUMULATED LITERS THROUGH FILTERS
C   70    FILTER SEQUENCER PRESSURE #1 (ABS PR IN VAC LINE, MB) 
C   71    FILTER SEQUENCER DIFF. PRESSURE (ACROSS FILTERS, MB)
C   72    TRUE AIRSPEED, M/S
C   73    HEADING TO POSITION MARK SET BY EVENT 9, PILOT OR RIGHT SEAT
C   74    DISTANCE TO POSITION MARK (N. MI.)
C   75    CONTROL DRAWER TEMPERATURE, DEG. F (FAULT LIGHT FLASHES IF .GT.90)
C   76    2DC SHADOW-OR PARTICLE COUNT SEC. 
C   77    2DC SHADOW-OR PARTICLES PER LITER 
C   78    EQUIVALENT POTENTIAL TEMPERATURE, REVERSE FLOW (K)
C   79    VAPOR DENSITY, G/M**3, FROM LYMAN-ALPHA 
C   80    2DC POLARIZED-LIGHT PULSES/SEC  
C   81    2DC POLARIZED-LIGHT PULSES/LITER  
C   82    2DP PARTICLES/SEC 
C   83    2DP PARTICLES/LITER 
C   84    DELTA PRESSURE ALPHA (mb) 
C   85    DELTA PRESSURE BETA (mb)  
C   86    DELTA PRESSURE REFERENCE (mb) 
C   87    ANGLE OF ATTACK (DEG) 
C   88    YAW ANGLE (DEG) 
C   89    PITCH ANGLE (DEG) 
C   90    ROLL ANGLE (deg - positive to right)
C   91    VERTICAL ACCELERATION (G'S) 
C   92    VOR USING INS  (DEG MAGNETIC) 
C   93    DME USING INS (N. MI.)  
C   94    FILTER FLOW, LITERS/MIN 
C   95    DEW POINT CALCULATED FROM LYMAN-ALPHA 
C   96    RVAR
C   97    VIRTUAL TEMPERATURE (C) 
C   98    VIRTUAL POTENTIAL TEMPERATURE (K) 
C   99    STATUS WORD 
C   100   FLAG, DISPLAY FROM INPUT BUFFER 
C   101   FLAG,DISPLAY FROM INPUT BUFFER (+200) 
C   102   FLAG,DISPLAY FROM INPUT BUFFER (+400) 
C   103   AVERAGE WIND DIRECTION (TRUE) 10 S RUNNING AVERAGE
C   104   AVERAGE WIND SPEED (M/S) 10 S RUNNING AVERAGE 
C   105   ALERT CODE - SEE MEANINGS AND MASK PROCEDURE
C   106   ALT#1 VCO CHANNEL (MB) - NOT AVAILABLE, HAWAII
C   107   DMESELECT FREQ
C   108   DISTANCE ABOVE TERRAIN (FROM MAP) - NOT AVAILABLE, HAWAII 
C   109   RADIAL WRT FRENCH CAMERA LOCATIONS (135 11.5 n mi from Hilo)
C   110   DISTANCE "  "     "  - n mi 
C   111   APN 159 RADAR ALTITUDE (FT) 
C   112   INS WIND DIRECTION (TRUE) 
C   113   INS WIND SPEED (KTS)
C   114   INS RATE OF CLIMB 
C   115   TRUE ALTITUDE (m) 
C   116   TRUE ALTITUDE (ft)
C   117   ALTITUDE AS READ BY CORRECTED-ALTIMETER 
C   118   INERTIAL X-VELOCITY 
C   119            Y-VELOCITY 
C   120            ROLL 
C   121            PITCH
C   122            PLATFORM HEADING 
C   123            VERTICAL ACCELERATION (UNDAMPED) 
C   124            PLATFORM WANDER ANGLE
C   125            TRUE HEADING 
C   126            LATITUDE 
C   127            LONGITUDE
C   128            TRACK ANGLE
C   129            GROUND SPEED 
C   130            STATUS WORD  
C   131            SYNC TIME (MS AFTER TIME 0.) 
C   132     +5V, PROCESSOR BUSS  VOLTAGE                   +4.91 V
C   133     +15V, DIGITAL BUSS   VOLTAGE                   +15.11 V 
C   134     -15V, DIGITAL BUSS   VOLTAGE                   -14.98 V 
C   135     +5V, KDM             VOLTAGE                   +4.91 V
C   136     -4.981 V REFERENCE   VOLTAGE                   -4.987 V 
C   137     MAIN (300 A) LEFT    CURRENT (%)               63.13%   
C   138     DATA SYSTEM MAIN (300 A) CURRENT (%)           53.75%   
C   139     DEICE (100A)         CURRENT (%)               40.81% 
C   140     28VDC SUPPLY (100 A) CURRENT (%)               74.99% 
C   141     110V 60 HZ (75A)    CURRENT (%)               51.02%  
C   142     MAIN (300 A) RIGHT   CURRENT (%)               NOT WORKING
C   143     110V 400HZ  (100 A)  CURRENT (%)               65.81% 
C   144     NOT USED, HAWAII
C   145     ACCELEROMETER REFERENCE VOLTAGE                -1.89 V
C   146     SPARE (SAMPLED 1 HZ)    
C   147     26 VAC (400 HZ) VOLTS  (FOR SYNCHROS)          24.40 V
C   148     CONTROL DRAWER TEMPERATURE  (F)                72.19 F
C   149     28VDC A/B-D/B        VOLTAGE                   +27.52 V 
C   150     +15VDC AB-DB         VOLTAGE                   +15.00 V 
C   151     -15VDC AB-DB         VOLTAGE                   NOT WORKING
C   152     +9VDC AB             VOLTAGE                   +7.39 V
C   153     -9VDC AB             VOLTAGE                   -7.39 V
C   154     +5VAB-DB             VOLTAGE                   +4.90 V
C   155     NOT USED, HAWAII
C   156     NOT USED, HAWAII
C***FORMERLY***C   156     -12VDC PROC BUS, KDM 
C   157     68000 TIMER WORD #1 
C   158     68K STATUS BUFFER TIME #2  "
C   159      68K STATUS BUFFER TIME #3   "
C   160      INS INTERFACE STATUS WORD
C   161      -- 
C   162      -- 
C   163      -- 
C   164      LATITUDE CORRECTION FACTOR 'CLAT' FROM DME UPDATE
C   165      LONGITUDE CORRECTION FACTOR 'CLON' FROM DME UPDATE 
C   166      KING LWM TEMPERATURE (K) - WYOMING PROBE 
C   167      KING LWM TEMPERATURE (K) - PMS PROBE 
C   168 
C   169       
C   170       
C   171       
C   172       
C   173     
C   174     
C   175      RADAR ALTIMETER ALTITUDE (FT) COCKPIT 0-2500 FT
C   176      WP1*100+WP2
C   177      DISTANCE TO NEXT WAYPOINT
C   178      CROSS-TRACK DISTANCE (RIGHT IS POSITIVE) NM
C   179      DESIRED TRACK TO NEXT WAYPOINT (MAGNETIC)
C   180      LATITUDE (DD.MM)   FROM RNAV ROUTINE 
C   181      LATITUDE (SS)     FROM RNAV ROUTINE
C   182      LONGITUDE (DD.MM) FROM RNAV ROUTINE
C   183      LONGITUDE (SS)    FROM RNAV ROUTINE
C   184     
C   185      **UNCORRECTED** APN-159 RADAR ALTITUDE (ft)
C   188      DEVIATION FROM X POSITION REFERENCE  
C   189      DISTANCE ALONG Y TRACK 
C   190      TRUE HEADING FROM INS (deg true) 
C   191     
C   192      WK2 - PMS-King power (watts) 
C   193      WK - UW King power (watts) 
C   194      ALT #1 OVEN TEMPERATURE (C) (WATTS)
C   199      FLAG, DISPLAY THE INCOMING AND OUTGOING BUFFERS ON CRT 
C   200 
C*******************************************************************
C 
C****TECH EVENT 5 ENABLES TERMINAL TO ACCEPT REQUESTS 
C 
C    RESPONSES      (** MEANS NOT IMPLEMENTED)
C 
C        LS       LOAD SOUNDING 
C        AT         **
C        PT       FLIGHT TRACK ON MAP OF AREA 
C        FA       CHANGE FAA CLEARANCE MONITOR
C        TP       TRACK RELATIVE TO AUTO. POINTER (RESET WITH 
C                           PTR RESET)
C        AL       ALTIMETER SETTING 
C        CK       LOAD CHECKLIST
C        LI       LIST PARAMETERS ON SCREEN (**)
C        CL       GENERAL CLEAR OF DISPLAY AND ANY OPERATIONS 
C        PS       PLOT SOUNDING, BUT DON'T LOAD BKGRD (ASSUMED LOADED)
C        PT       PLOT TRACK , BUT DON'T LOAD BKGRD (ASSUMES LOADED)
C        ST       STOP SOUNDING OR TRACK OR TS (USE FOR FMGR LOAD OF BKGRD) 
C        TS       PLOT TIMNE SERIES 
C 
C******END OF TERMINAL REQUESTS 
C 
C#####     BEGINNING OF COMMON AREA ####### 
      COMMON IN(978),IOUT(50),CHAN(200),ITBUF(40),ITFLAG,IPLOT,ILOAD
C     COMMON IN(978),IOUT(50),CHAN(200),ITBUF(40),ITFLAG,IPLOT,ILOAD
     1    ,ANALOG(34),G(34),OF(34),HG(25),HOF(25) 
     1    ,DIGB(25),DG(10),DOF(10)
     1    ,TIME,IALERT
      DIMENSION IDECP(6,2),IDSP(6,2),ICHNO(6,2) 
      DIMENSION VPA(5)
      DIMENSION RLAT(4),RLON(4),VFREQ(4)
      DIMENSION AJWA(10),DPOLA(10),VERTA(10),BUOYA(10),THVA(10) 
      DIMENSION TEMPA(10) 
      DIMENSION DEXA(5),DEYA(5) 
      EQUIVALENCE (IOUT,IDECP)    ,(IOUT(13),IDSP)    ,(IOUT(25),ICHNO) 
      EQUIVALENCE (CHAN(1),C01      )    ,(CHAN(21),C21   ) 
     $           ,(CHAN(2),C02      )    ,(CHAN(22),C22   ) 
     $           ,(CHAN(3),C03      )    ,(CHAN(23),C23   ) 
     $           ,(CHAN(4),C04      )    ,(CHAN(24),C24   ) 
     $           ,(CHAN(5),C05      )    ,(CHAN(25),ALENG ) 
     $           ,(CHAN(6),C06      )    ,(CHAN(26),QTOT )  
     $           ,(CHAN(7),C07      )    ,(CHAN(27),C27   ) 
     $           ,(CHAN(8),ZTRACE   )    ,(CHAN(28),C28   ) 
     $           ,(CHAN(9),OFFH     )    ,(CHAN(29),C29   ) 
     $           ,(CHAN(10),C10      )    ,(CHAN(30),C30   )
     $           ,(CHAN(11),C11      )    ,(CHAN(31),C31   )
     $           ,(CHAN(12),C12      )    ,(CHAN(32),C32   )  
     $           ,(CHAN(13),C13      )    ,(CHAN(33),C33   )
     $           ,(CHAN(14),AVWIND   )    ,(CHAN(34),ACTVTY)
     $           ,(CHAN(15),C15      )    ,(CHAN(35),TSTROB ) 
     $           ,(CHAN(16),C16      )    ,(CHAN(36),ONEDCP)
     $           ,(CHAN(17),CONC     )    ,(CHAN(37),CSIZE )
     $           ,(CHAN(18),ALWC     )    ,(CHAN(38),WI ) 
     $           ,(CHAN(19),CLWC     )    ,(CHAN(39),ONEDC )
     $           ,(CHAN(20),C20      )
      EQUIVALENCE (CHAN(40),AIASK   )    ,(CHAN(80),DEPOLS) 
     1           ,(CHAN(41),PINCH   )    ,(CHAN(81),DEPOLL) 
     1           ,(CHAN(42),PMB     )    ,(CHAN(82),TWODP ) 
     1           ,(CHAN(43),ZFT     )    ,(CHAN(83),TWODPL) 
     1           ,(CHAN(44),TROSE   )    ,(CHAN(84),DPA   ) 
     1           ,(CHAN(45),THETA2  )    ,(CHAN(85),DPB   ) 
     1           ,(CHAN(46),TDP     )    ,(CHAN(86),DPR   ) 
     1           ,(CHAN(47),DPD     )    ,(CHAN(87),ALPHA   ) 
     1           ,(CHAN(48),Q       )    ,(CHAN(88),BETA  ) 
     1           ,(CHAN(49),THE2    )    ,(CHAN(89),PITCH ) 
     1           ,(CHAN(50),TASK    )    ,(CHAN(90),ROLL  ) 
     1           ,(CHAN(51),TORQUE  )    ,(CHAN(91),GEES  ) 
     1           ,(CHAN(52),TURB    )    ,(CHAN(92),C92   ) 
     1           ,(CHAN(53),WC      )    ,(CHAN(93),C93   ) 
     1           ,(CHAN(54),DME     )    ,(CHAN(94),FFLOW ) 
     1           ,(CHAN(55),VOR     )    ,(CHAN(95),DPLA  ) 
     1           ,(CHAN(56),HEAD    )    ,(CHAN(96),C96   ) 
     1           ,(CHAN(57),ALT2    )    ,(CHAN(97),C97   ) 
     1           ,(CHAN(58),HWMAG   )    ,(CHAN(98),C98   ) 
     1           ,(CHAN(59),ROC     )    ,(CHAN(99),C99   ) 
     1           ,(CHAN(60),HWDIR   )    ,(CHAN(100),C100  )  
     1           ,(CHAN(61),GS      )    ,(CHAN(101),C101  )  
     1           ,(CHAN(62),DA      )    ,(CHAN(102),C102  )  
     1           ,(CHAN(63),TR      )    ,(CHAN(103),AVDIR1)  
     1           ,(CHAN(64),C64     )    ,(CHAN(104),AVMAG1)  
     1           ,(CHAN(65),WCC     )    ,(CHAN(105),IALCD )  
     1           ,(CHAN(66),THETA   )    ,(CHAN(106),PMB2  )  
     1           ,(CHAN(67),WW      )    ,(CHAN(107),DMESEL)  
     1           ,(CHAN(68),THETAQ  )    ,(CHAN(108),DISX  )  
     1           ,(CHAN(69),AFLOW   )    ,(CHAN(109),AFRNCH)  
     1           ,(CHAN(70),FP1     )    ,(CHAN(110),AMAGFR)  
     1           ,(CHAN(71),FP2     )    ,(CHAN(111),Z159F )  
     1           ,(CHAN(72),TASM    )    ,(CHAN(112),HWDIRI)  
     1           ,(CHAN(73),RADL9   )    ,(CHAN(113),HWMAGI)  
     1           ,(CHAN(74),HOWFR9  )    ,(CHAN(114),ROCI  )  
     1           ,(CHAN(75),DRAWT   )    ,(CHAN(115),ZTRUE )  
     1           ,(CHAN(76),TWODS   )    ,(CHAN(116),ZTRUEF)  
     1           ,(CHAN(77),TWODC   )    ,(CHAN(117),C117  )  
     1           ,(CHAN(78),THETAE  )    ,(CHAN(118),VXI   )  
     1           ,(CHAN(79),RHOV    )    ,(CHAN(119),VYI   )  
     1                               ,(CHAN(120),ROLLI )  
     1                               ,(CHAN(121),PITCHI)  
     1                               ,(CHAN(122),YAWI  )  
     1                               ,(CHAN(123),DELVZ2)  
     1                               ,(CHAN(124),WAI   )  
     1                               ,(CHAN(125),THI   )  
     1                               ,(CHAN(126),ALATI )  
     1                               ,(CHAN(127),ALONI )  
     1                               ,(CHAN(128),TKI   )  
     1                               ,(CHAN(129),GSI   )  
     1                               ,(CHAN(132),HOUSE )
     1                               ,(CHAN(164),CLAT  )
     1                               ,(CHAN(165),CLON  )
     1                               ,(CHAN(166),TWIRE )
     1                               ,(CHAN(167),TWIRE2)
     1                               ,(CHAN(168),DISTC )
     1                               ,(CHAN(169),AHWDIR)
     1                               ,(CHAN(170),AHWMAG)
     1                               ,(CHAN(171),ADIRF )
     1                               ,(CHAN(172),AMAGF )
     1                               ,(CHAN(173),ADIRG )
     1                               ,(CHAN(174),AMAGG )
     1                               ,(CHAN(175),ZRAD  )
     1                               ,(CHAN(176),CH176 )  
     1                               ,(CHAN(177),DXXN  )
     1                               ,(CHAN(178),SXX   )
     1                               ,(CHAN(179),DTRK  )
     1                               ,(CHAN(180),CH180 )
     1                               ,(CHAN(181),CH181 )
     1                               ,(CHAN(182),CH182 )
     1                               ,(CHAN(183),CH183 )
     1                               ,(CHAN(184),WCCU  )
     1                               ,(CHAN(185),Z159FC  )
     1                               ,(CHAN(186),C186  )
     1                               ,(CHAN(187),C187  )
     1                               ,(CHAN(188),XXS   )
     1                               ,(CHAN(189),YYS   )
     1                               ,(CHAN(190),THF   )
     1                               ,(CHAN(191),CIWC  )
     1                               ,(CHAN(192),WK2   )
     1                               ,(CHAN(193),WK    )
     1                               ,(CHAN(194),C194  )
     1                               ,(CHAN(195),C195  )
     1                               ,(CHAN(196),C196  )
     1                               ,(CHAN(197),C197  )
     1                               ,(CHAN(198),C198  )
     1                               ,(CHAN(199),HWEWI )
     1                               ,(CHAN(200),HWNSI )
C 
C#####     END OF COMMON AREA       ####### 
C 
C 
      INTEGER*4 ANLG(68)
      EQUIVALENCE (IN(119),ANLG)
C.....DIMENSION STATEMENTS
      DIMENSION IPARM(5)
      EQUIVALENCE(IPARM(1),IOPTP)   
     1          ,(IPARM(2),IOPTN) 
     1          ,(IPARM(3),IOPTM) 
     1          ,(IPARM(4),IOPTS) 
     1          ,(IPARM(5),IOPTT) 
      DIMENSION AVGA(34),AVGD(10),AVGH(25)
      DIMENSION AVGA2(34) 
      DIMENSION AVGAC(34),AVGDC(10),AVGHC(25) 
C     DIMENSION LABA(13,34),LABD(13,10),LABH(13,25) 
      DIMENSION IRB(40) 
      DIMENSION HOUSE(25) 
      DIMENSION C0(2,16),C1(2,16),C2(2,16)
      DIMENSION ANAL2(34) 
      DIMENSION ISELC(6,9)
      DIMENSION VSOUN(5),VSOUNA(5,6),VSW(3),VSWA(2,3) 
      DIMENSION HEADF(5)
      DIMENSION ICH1(12)
D     DIMENSION REFV(25)
      DIMENSION IPAR(5) 
      DIMENSION ISZ(19),NSZ(20),XSZ(17),ITMWRD(2) 
C INS DATA
      DIMENSION WAI1(5),THI1(5) 
      EQUIVALENCE (IN(445),WAI1)
     $           ,(IN(455),THI1)
     $           ,(IN(465),ALATI1)
     $           ,(IN(467),ALONI1)
     $           ,(IN(469),TKI1  )
     $           ,(IN(471),GSI1  )
D     DIMENSION AINS(76)
D     DIMENSION VXI(10),VYI(10),ROLLI(10),PITCHI(10),YAWI(10) 
D    1   ,VZI(10),WAI(10),THI(10) 
D     EQUIVALENCE (AINS,VXI)
D    1           ,(AINS(11),VYI)
D    1           ,(AINS(21),ROLLI)
D    1           ,(AINS(31),PITCHI) 
D    1           ,(AINS(41),YAWI  ) 
D    1           ,(AINS(51),VZI   ) 
D    1           ,(AINS(61),WAI   ) 
D    1           ,(AINS(66),THI   ) 
D    1           ,(AINS(71),ALATI ) 
D    1           ,(AINS(72),ALONI ) 
D    1           ,(AINS(73),TKI   ) 
D    1           ,(AINS(74),GSI   ) 
D    1           ,(AINS(75),STATI ) 
D    1           ,(AINS(76),SYNCI ) 
D     DIMENSION 
D    $ TASA(10),GA(10),PITCHA(10),ALPHAA(10),BETAA(10),AIASA(10),WWA(10)
      DIMENSION ICHAN(200)
D     DIMENSION SIZ(4)
      DIMENSION BINSIZ(4),FF1(15) 
      DIMENSION MESSG(7,6)
      DIMENSION C3(16),CTAS(4)                 !size and airspeed factors, RAF FSSP 
C 
C 
C 
C 
C.....DATA
C.....
C.....  MESSAGES
      DATA IAMASK/0/
      DATA IFLASH/0/
      DATA IFREC/0/ 
      DATA Z159L/0./
      DATA TAU1/1.41E-6/, TAU2/5.8E-6/, TAU3/1.8E-6/     !RAF-FSSP TIME CONST.
      DATA ZOFF/0./ 
      DATA KLM/0/ 
      DATA MESSG/'OF,KRSIM,1,NP ' 
     .          ,'OF,KPLOT,1,NP ' 
     .          ,'OF,RNAVP,1,NP ' 
     .          ,'OF,KMOCA,1,NP ' 
     .          ,'OF,KSCPP,1,NP ' 
     .          ,'OF,TERRN,1,NP '/
      DATA PI/3.1415927/
      DATA CRADEG/.0174533/ 
C..... CERNI CORRECTIONS FOR FSSP BIN SIZES 
      DATA C0/2.891,  2.770,  7.259,  5.347,  10.48,  7.622,
     *        13.59,  9.779,  16.59,  11.68,  19.81,  13.61,
     *        23.24,  16.02,  26.92,  17.50,  31.01,  19.53,  
     *        35.24,  21.52,  39.35,  23.53,  43.41,  25.90,
     *        47.44,  28.40,  51.36,  31.02,  55.21,  33.88,    
     *        59.16,  36.78/    
      DATA C1/-.02489, -.02267, -.06128, -.04183, -.08617, -.05761,   
     *        -.1098,  -.07344, -.1300,  -.08456, -.1524,  -.09789,     
     *        -.1773,  -.1211,  -.2028,  -.1227,  -.2314,  -.1347,  
     *        -.2609,  -.1484,  -.2883,  -.1604,  -.3159,  -.1750,    
     *        -.3439,  -.1902,  -.3710,  -.2059,  -.3971,  -.2246,  
     *        -.4254,  -.2416/    
      DATA C2/1.778E-4,1.667E-4,4.389E-4,3.167E-4,6.167E-4,4.389E-4,  
     *7.833E-4, 5.556E-4, 9.333E-4, 6.444E-4, 1.094E-3, 7.444E-4, 
     *1.272E-3, 8.889E-4, 1.456E-3, 9.333E-4, 1.661E-3, 1.028E-3,   
     *1.872E-3, 1.128E-3, 2.072E-3, 1.222E-3, 2.272E-3, 1.333E-3,   
     *2.472E-3, 1.450E-3, 2.667E-3, 1.572E-3, 2.856E-3, 1.711E-3,     
     *3.056E-3, 1.844E-3/     
      DATA C3/1.2, 2.9, 4.8, 8.3, 11.5, 13.4, 15.3, 18.9, 22.2, 25.9, 
     $   29.4, 33.1, 36.5, 38.5, 42.5, 44.9/
      DATA CTAS/0.901, 0.548E-2, -0.692E-4, 0.169E-6/ 
      DATA ISZ/50,100,150,200,250,300,400,500,600,800,1000, 
     $   1250,1500,2000,2500,3000,4000,5000,6000/ 
      DATA XSZ/25.,75.,125.,175.,225.,275.,350.,450.,550.,700.,900.,
     $         1125.,1375.,1750.,2250.,2750.,3500./ 
      DATA ITP,ITP2/2*1/  
      DATA ALTMIN,ALTMAX,VORQ,DMEQ,RADQ/2000.,30000.,0.,0.,200./  
      DATA IW1,IW2/18,19/ 
      DATA NFMTC/50/  
      DATA IMOD2/1/ 
      DATA JTFLAG/1/
      DATA ITSTAT/1/
      DATA ICH1/73, 74, 63, 46, 64, 19, 63, 46, 64, 39, 19, 17/           
C.....DECIMAL POINT CONTROL FOR DISPLAY CHANNELS
      DATA ICHAN/   1, 100,1000,  10,  10,  10,  10,   1,   1,  10
 11  $          ,  10,   1,   1,   1,  10,   0,   1, 100, 100, 100
 21  $          ,   1,  10,   1, 100, 100,  10, 100,   1,  10,  10
 31  $          ,   1,  10, 100,  10,   1,   1,  10,  10,  10,   1
 41  $          ,1000,  10,   1,  10,  10,  10,  10, 100,  10,   1
 51  $          ,   1,  10, 100,  10,   1,  10,   1,   1,   1,   1
 61  $          ,   1,   1,  10,   1, 100, 100,  10,  10,  10,   1
 71  $          ,   1,   1,   1,  10,  10,   1,  10,  10, 100,   1
 81  $          ,  10,   1, 100, 100, 100, 100,  10,  10,  10,  10
 91  $          , 100,   1,  10,  10,  10,   1,  10,  10,   1,   1
101  $          ,   1,   1,   1,  10,   1,   1,  10,   1,   1,  10  
111  $          ,   1,   1,  10,  10,   1,   1,   1, 100, 100, 100  
121  $          , 100, 100, 100, 100,  10,  10,  10,  10,  10,  10
131  $          ,  10, 100, 100, 100, 100,1000, 100, 100, 100, 100
141  $          , 100, 100, 100,1000, 100, 100, 100, 100, 100, 100
151  $          , 100, 100, 100, 100, 100,   1,  10,  10,  10,   1
161  $          ,  10,   1,   1, 100, 100,  10,  10,   1,   1,  10  
171  $          ,   1,  10,   1,  10,   1,   1,  10,  10,   1, 100  
181  $          ,  10, 100,  10, 100,   1, 100, 100,  10,  10,   1
191  $          ,  10,  10,  10, 100, 100,   1,  10,  10,  10,  10/ 
C     DATA ITIMSR/0/
      DATA IOP3/0/
      DATA IOP4/0/
      DATA IOP5/0/
      DATA LWTEST/0/
C 
C..      DATA STATEMENTS FROM KAMS
C....... DECLINATION .........................................
      DATA DECL/11.2/                          !HILO
      DATA TW/450./ 
      DATA TBOIL/373.15/
      DATA DELT/0.1/
C LYMAN ALPHA PATH LENGTH (CM)
      DATA PATH/.5333/
C LYMAN ALPHA FLAGS, ETC. 
      DATA OFFS/0./ 
      DATA KLL,IIFLAG,INCLD/3*0/
      DATA JNCLD/0/ 
C 
      DATA GSX2/0./,SGSX2/0./,TILT/0./,PITCHE/0./,ROLLE/0./ 
C TAKEOFF WEIGHT OF AIRCRAFT
      DATA AMASS/12500./,AMASS0/12500./ 
C RESPECTIVE ROLL AND PITCH ERECTION RATES (DEG/MIN)
      DATA PRATE/8./,QRATE/8./
D     DATA SIZ/1.5E-4,1.0E-4,0.5E-4,0.25E-4/
      DATA IFRS/0/
      DATA IFREQ/0/ 
      DATA FF1/.024,.225,.692,1.313,1.944,2.643,3.386,4.147,4.898,
     $   5.616,6.272,6.842,7.300,6.588,5.856/ 
      DATA BINSIZ/3.,2.,1.,0.5/ 
      DATA FIRST/0./
C 
C 
C UNIVERSAL GAS CONSTANT
      DATA RGAS/8.31441E7/
C MOLECULAR WEIGHT OF DRY AIR 
      DATA AMDRY/28.9644/ 
C 
C SPECIFIC HEAT OF DRY AIR, ERG/(G-K) 
C     CPBYMA=0.240*4.184E7
      DATA CPBYMA/1.00416E7/
C     CP=CPBYMA*AMDRY 
      DATA CP/2.90849E8/
C RATIO OF R TO CP
C     RBYCP=R/CP
      DATA RBYCP/2.85867E-1/
C REFERENCE POINT FOR ICAO STANDARD ATMOSPHERE
      DATA TSTP/288.15/ 
      DATA PSTP/1013.250/ 
C T AT OC 
      DATA TZERO/273.15/
C RECOVERY FACTORS FOR ROSEMOUNT AND REVERSE FLOW TEMPERATURE PROBES
      DATA ALFRM/0.972/ 
      DATA ALFRF/0.6425/
C TEMPERATURE OFFSETS 
      DATA OFFRM/-50./
C     DATA OFFRF/-50.91/
C CHANGED 781218 - SHOULD APPLY TO TIME SINCE ELEMENT BROKEN IN MLS IN
C                  JULY 1978. 
C     DATA OFFRF/-52.63/
C CHANGED 790617 - ELEMENT REPLACED 790617
      DATA OFFRF/-49.52/
C DRIFT ANGLE AND VANE OFFSETS
      DATA OFFDA/-1.02/ 
C...OFFSET IN MAG HEADING 
      DATA OFFMH/0.00/
C...AIRSPEED FACTOR 
      DATA CAIAS/1.000/ 
C MOLECULAR WEIGHT OF WATER 
      DATA AMWATR/18.0153/
C RATIO OF MOLECULAR WEIGHTS OF DRY AIR TO WATER
      DATA RMWDAW/1.60777/
C LATENT HEAT OF VAPORIZATION PER GRAM WATER, AT 0C 
C     ALHV=597.3*4.184E7
      DATA ALHV/2.49910E10/ 
C RATIO OF LATENT HEAT TO SPECIFIC HEAT 
C     ALHVCP=ALHV/CPBYMA
      DATA ALHVCP/2.48875E3/
C CONVERSION FACTORS
C TO MB FROM PSI
      DATA CMBPSI/68.9476/
C TO MB FROM IN HG
      DATA CMBING/33.8639/
C TO RADIANS FROM DEGREES 
D     DATA CRADEG/1.74533E-2/ 
C TO KNOTS FROM CM/SEC
      DATA CKTCMS/1.94254E-2/ 
      DATA CKTMPS/1.94254/
C CONVERT TO KM FROM N MI 
      DATA CKMNMI/1.853248/ 
C CONVERT TO MPS FROM KTS 
      DATA CMSKTS/.514444/
C CONVERT TO MPS FROM FT PER MIN
      DATA CMSFPM/.00508/ 
C MPS FROM FT PER SEC 
      DATA CMSFPS/.3048/
C CONSTANTS FOR VERTICAL WIND 
C     DATA VERT2/0.088/,VERT3/0.00/,VERT4/0.790/
C CHANGED MAY 8, 1980 
C     DATA VERT2/0.088/,VERT3/0.00/,VERT4/0.080/
C CHANGED BACK TO ORIGINAL VALUES ON JUNE 30, 1980 FOR ORIGINAL UNIT
      DATA VERT2/0.088/,VERT3/0.00/,VERT4/0.790/
C THE FOLLOWING COMMENTED.  BARO LOOP NOW DONE DIFFERENTLY. 
C     DATA VERC1/0.31415927/,VERC2/0.03289866/,VERC3/0.00114838/
      DATA BOOM/6.0/
C.....   CONVERSION OF DEG LATITUDE TO KM   
      DATA CKMDEG/111.03/ 
C..... LAT/LON OF HILO
C     DATA RLAT,RLON/19.725,-155.013/           !HILO VORTAC  
      DATA RLAT/19.725,19.658,20.203,20.02/           !HILO, KONA, UPOLA PT 
      DATA RLON/-155.013,-156.028,-155.847,-155.67/ 
      DATA VFREQ/116.90,115.70,112.30,113.30/ 
      DATA FALL/5./                  !fall speed for target, 5 m/s default
      DATA VPX/0./
C 
C.....STATEMENT FUNCTION FOR CONVERSION OF BCD INPUT TO BINARY
      IUNP(J)=IAND(J,70000B)/10000B*1000+IAND(J,7400B)/400B*100 
     $   +IAND(J,360B)/20B*10+IAND(J,17B) 
     $   +IAND(J,100000B)/100000B*8000
C   FUNCTION TO CHANGE BINARY CODING TO DECIMAL  (FROM KCALC) 
C     JUNP(J)=MOD(J,16)+MOD(J,256)/16*10+MOD(J,4096)/256*100+J/4096*1000
      CALL RMPAR(IPARM) 
      LU=LOGLU(I) 
C...... PLOTTING OPTION (PROGRAM KPLOT) 
      IF(IOPTP.NE.1)IOPTP=0 
C...... AREA NAVIGATION OPTION (SCPP) 
C     IF(IOPTN.NE.1)IOPTN=0 
C...... MOCA AVOIDANCE OPTION  (SCPP) 
C     IF(IOPTM.NE.1)IOPTM=0 
C...... SCPP-1 CLOUD SELECTION  (SCPP)
C     IF(IOPTS.NE.1)IOPTS=0 
C...... TERRAIN HEIGHT OPTION  (LLJ)
C     IF(IOPTT.NE.1)IOPTT=0 
C...... 
C...... 
      ITFLAG=0
      JTFLAG=0
      ISCND=0 
      CLAT=0. 
      CLON=0. 
C...  SCHEDULE TERRAIN PROGRAM TO READ TERRAIN FILE 
C...   ON FIRST CALL
C     IF(IOPTT.EQ.1)CALL EXEC(9,6HTERRN )       
      PI=3.1415927
      PI2=PI/2. 
      TWOPI=2.*PI 
      CRADEG=PI/180.
      ISYS=IOPSY(IDUM)
      WRITE(1,4321)ISYS 
4321  FORMAT("  EXECUTIVE VERSION  OF KA DATA SYSTEM <850730.0016>  
     1  SYS"I3)     
C.....SET CALIBRATION TERMS 
C             ANALOG(J)=G(J)*COUNTS+OF(J) 
C.....  ANALOG CHANNELS 
C.....IAS                           [MB]  **841227  [NCAR LAB]
      G(1)=0.02065696   
      OF(1)=0.1488005 
C.....DIFF. PRESSURE, REFERENCE     [MB]  **841227  [NCAR LAB] R=.9999999342
      G(2)=0.0206702
      OF(2)=-0.076631 
C.....DIFF. PRESSURE, ALPHA         [MB]  **840111  [NCAR LAB] R=.9999986 
      G(3)=-0.01652084  
      OF(3)=33.80420
C.....DIFF. PRESSURE, BETA          [MB]  **840111  [NCAR LAB] R=.999997924 
      G(4)=0.0247964
      OF(4)=-50.8666
C.....PITCH 
      G(5)=100. 
      OF(5)=0.
C.....PITCH REFERENCE 
      G(6)=1. 
      OF(6)=0.
C.....ALTITUDE #1                   [MB]  **841227  [NCAR LAB]
      G(7)=.2520772 
      OF(7)=-1.15602
C.....REV. FLOW TEMP (TOTAL T, DEG C)     *841227 CHANGED [NCAR LAB:R-BOX]
      G(8)=0.0246408
      OF(8)=-50.643 
C.....ROLL
      G(9)=100. 
      OF(9)=0.
C.....ROLL REFERENCE
      G(10)=1.
      OF(10)=0. 
C.....ALTITUDE #2 (FT)                    **821209
      G(11)=2.610547/.3048
      OF(11)=9.78563/.3048
C.....ROC (FT/MIN)
      G(12)=2.9304
      OF(12)=-6000. 
C.....DEW POINT (OR FROST POINT) (DEG C)  **830111   RESISTANCE CHECK 
      G(13)=0.024420  
      OF(13)=-50.00 
C.....ROSEMOUNT TEMPERATURE (TOTAL T, DEG C)    **841227 ICE BATH, STD SLOPE
      G(14)=0.024409  
      OF(14)=-50.229
C.....FILTER SAMPLER PRESSURE #1 (MB) 
      G(15)=0.2370
      OF(15)=179.07 
C.....FILTER SAMPLER PRESSURE #2 (MB) 
      G(16)=0.22323 
      OF(16)=-120.89
C.....MRI TURBULENCE METER
      G(17)=0.00244 
      OF(17)=0. 
      G(18)=0.002442
      OF(18)=0. 
      G(19)=0.0024414063
      OF(19)=0.     
C..SPARES 
      DO 11 I=22,26 
      G(I)=1. 
 11   OF(I)=0.
C.....TEMPERATURE IN LYMAN-ALPHA HOUSING(C) 
      G(27)=-.03212 
      OF(27)=65.79
C.....LYMAN ALPHA HUMIDITY
      G(28)=-0.001221 
      OF(28)=0. 
C.....JW (LILLY BOX) INSTALLED JANUARY 1, 1983  
      G(21)=.000811688
      OF(21)=-0.33117 
C..... RADAR ALTIMETER (4 MV PER FT)
C      G(22)=5./(2048*.004) 
      G(22)=.61035
      OF(22)=0. 
C..... TEMPERATURE IN ALT#1 OVEN        [C] 
C.....        OUTPUT 0-5 V FOR -100 TO 100 C
C.....        GAIN=2,  OFFSET = -5 V
      G(23)=.02441406 
      OF(23)=0. 
C.....PMS-CSIRO LWM POWER 
      G(29)=100./4096.
      OF(29)=0. 
C.....U W CSIRO LWM POWER 
      G(30)=100./4096.
      OF(30)=0. 
C.....VERTICAL ACCELEROMETER (GYRO) 
      G(31)=.00386095 
      OF(31)=0. 
C.....VCO ALT#1 (INCHES HG)  PMB2 
      G(32)=.101758469
      OF(32)=.58995 
C.....RADAR ALTITUDE APN 159
      G(33)=4000./16384.
      OF(33)=0. 
C 
C.....  HOUSEKEEPING CHANNELS 
C.....  UPDATED 16 DEC 81 
C.....+5VDC(PROCESSOR BUSS) 
C5
      HG(1)=3.0525E-3 
      HOF(1)=-6.25
C.....+15VDC (DIGITAL BUSS) 
C6
      HG(2)=9.1461E-3 
      HOF(2)=-18.73 
C.....-15VDC (DIGITAL BUSS) 
C7
      HG(3)=HG(2) 
      HOF(3)=HOF(2) 
C.....+5V BOARD 
C8
      HG(4)=HG(1) 
      HOF(4)=HOF(1) 
C.....-4.990V REFERENCE (FIXED VOLTS) 
C9
      HG(5)=2.4414E-3 
      HOF(5)=-5.
C.....CURRENT MONITORS (% FULL SCALE) 
C10-16
      DO 12 I=6,12
      HG(I)=4.8828E-2 
 12   HOF(I)=-100.
C.....-4.990VDC REFERENCE (FIXED) 
C17 
      HG(13)=2.4414E-3
      HOF(13)=-5. 
C.....ACCELEROMETER REFERENCE 
C18 
C     HG(14)=2.4414E-3
C     HOF(14)=-5. 
      HG(14)=-1.8919/4058.3 
      HOF(14)=0.
C.....NCAR COUNTER CHAMBER TEMPERATURE
C19 
      HG(15)=.01436 
      HOF(15)=-29.28
C.....400 HZ VOLTAGE(RMS) 
C20   .707*11*10 4096=1.899E-2; .707*11*-5=-38.89 
      HG(16)=1.899E-2 
      HOF(16)=-38.89
C.....CONTROL DRAWER TEMPERATURE
C21 
      HG(17)=.0222
      HOF(17)=39.67 
C.....28VDC 
C22 
      HG(18)=.01708 
      HOF(18)=-35.0 
C.....15VDC (ANALOG BUSS) 
C23 
      HG(19)=HG(2)
      HOF(19)=HOF(2)
C.....-15VDC (ANALOG BUSS)
C24 
      HG(19)=HG(2)
      HOF(19)=HOF(2)
C.....+6VDC POWER(ANALOG) ---WILL CHANGE
C25 
      HG(21)=4.5816E-3
      HOF(21)=-9.38 
C.....-6VDC POWER (ANALOG)-- WILL CHANGE
C26 
      HG(22)=HG(21) 
      HOF(22)=HOF(21) 
C.....+5VDC (ANALOG AND DIGITAL BUSS) 
C27 
      HG(23)=HG(1)
      HOF(23)=HOF(1)
C.....NCAR COUNTER BATH TEMERATURE (C)
C28 
      HG(24)=.01436 
      HOF(24)=-29.28
C.....-12VDC (PROCESSOR BUSS/KDM)GAIN=3 
C29 
C     HG(25)=7.324E-3 
C     HOF(25)=-15.0   
C     UNDER PROGRAM KMUX9 WITHIN 6802 PROCESSOR, CH29 IS ICE NUCLEUS
C       COUNTS, NOT 12 V KDM
C.....NCAR ICE NUCLEUS COUNTS 
      HG(25)=1.0
      HOF(25)=0.
C$$ 
      RG=10./4096 
      ROF=0.
C 
C.....  DIGITAL BUSS CHANNELS 
C.....TORQUE
      DG(1)=0.1688
      DOF(1)=831. 
C.....HEADING 
      DG(2)=-0.02197
      DOF(2)=479.9
C.....VOR 
      DG(3)=-0.02197
      DOF(3)=31.
C.....GROUND SPEED
      DG(5)=-0.06099
      DOF(5)=882.64 
C.....DRIFT ANGLE 
      DG(4)=-0.02125
      DOF(4)=116.08 
C.....STATION FREQUENCY, VOR-DME
      DG(6)=1.
      DOF(6)=0. 
C.....DME 
      DG(7)=1.
      DOF(7)=0. 
C.....DECELERATOR 
      DG(8)=1.
      DOF(8)=0. 
C.....SPARES
      DG(9)=1.
      DOF(9)=0. 
      DG(10)=1. 
      DOF(10)=0.
C..      JRQ IS BRANCH FLAG IN TERMINAL INPUT SECTION 
      JRQ=1 
C 
C LIQUID WATER CONTENT PER CLOUD DROPLET
C     DO 54 I=1,4 
C     SS=SIZ(I)*1.5 
C     IF(I.EQ.1) SS=SS-0.5E-4 
C     DO 54 J=1,15
C     FF(J,I)=4./3.*3.141593*SS**3
C     SS=SS+SIZ(I)
C54   CONTINUE
      FF1(12)=(FF1(12)+FF1(13))/2.
      FF1(13)=(FF1(14)+FF1(15))/2.
C INITIALIZATION FOR VERTICAL WIND CALCULATION
C DEADBAND ON ERECTION MECHANISM, DEGREES 
      TILTT=0.1 
      GRAVT=9.80665 
C TIME CONSTANT FOR BARO LOOP, SLOW AND FAST VERSIONS.  (FAST USED IN 
C AND FOR 10 SEC AFTER TURNS, TO SPEED CORRECTION OF ERRORS.) 
      TCP=200.
      VERCS=2.*PI/TCP 
      VERCF=2.*PI/20. 
      GSX2=0. 
C TIME CONSTANT FOR UPDOT LOOP
      TC2=20. 
      C4=(2.*PI/TC2)**2 
      C5=2.*PI*SQRT(2.)/TC2 
C....... INITIALIZE WIRE TEMPERATURE FOR CSIRO'S
      TWIRE=450.
      ZTRUE=11.3
      ZTRACE=0. 
      OFFH=0. 
      TWIRE2=400. 
C..   EMPTY SYSTEM COMMON 
      DO 2990 I=1,978 
2990  IN(I)=0 
      DO 2991 I=1,50
2991  IOUT(I)=0 
      DO 2992 I=1,200 
2992  CHAN(I)=0.
      DO 2993 I=1,40
2993  ITBUF(I)=020040B
      ITFLAG=0
      IPLOT=0 
      ILOAD=0 
C.....   INITIALIZE CHANNEL DISPLAYS......
      DO 679 MM=1,2 
      DO 679 MM2=1,6
      MMM=ICH1(MM2+(MM-1)*6)
      ICHNO(MM2,MM)=MMM 
      IDECP(MM2,MM)=ICHAN(MMM)
679   CONTINUE
C....  OFF AUX PROGRAMS TO GET FRESH COPIES (RTE.M SKIP)
      IF(ISYS.NE.9)GOTO 1     
      DO 990 I=1,6
 990  JA=MESSS(MESSG(1,I),14) 
C.....  END OF INITIALIZATION 
C 
C 
C 
C 
C******************************************************************** 
C.....START OF 1/SEC PROGRAM LOOP 
C******************************************************************** 
C 
C  USE THIS STATEMENT FOR KING AIR VERSION
1     CONTINUE
C...   SUSPEND LOAD PROGRAM SO IT DOESNT HANG KNG 
      IRB(1)=2HSS 
      IRB(2)=2H,L 
      IRB(3)=2HOA 
      IRB(4)=2HD  
      JA=MESSS(IRB,8) 
C     WRITE(LU,3333) ITWOD
C3333 FORMAT(1X,"HOUSE   ITWOD =",I6) 
      CALL KREAD(ISTAT) 
C...    NOW RESUME BACKGROUND LOADING 
      IRB(1)=2HGO 
      IRB(2)=2H,L 
      IRB(3)=2HOA 
      IRB(4)=2HD  
      JA=MESSS(IRB,8) 
      IRB(1)=2HST 
      IRB(2)=2H,L 
      IRB(3)=2HOA 
      IRB(4)=2HD  
      JA=MESSS(IRB,8) 
      ILOAD=0 
C     WRITE(LU,3377) (IRB(I),I=1,4) 
 3377 FORMAT(1X,"** ",4A2)
      IF(IRB(4).NE.2H0 )ILOAD=99
C     WRITE(1,4293) ILOAD,IRB(1),IRB(2),IRB(3),IRB(4) 
C4293 FORMAT(" ILOAD,IRB=",I5,4A2)
C....... skip first record, to avoid noise setting of various event codes 
      IF(IFREC.EQ.0) THEN 
          IFREC=1 
          GOTO 1
          ENDIF 
C....... ZERO OUTPUT BUFFER 
      DO 1377 J=43,50 
1377  IOUT(J)=0 
      TIME=MOD(IUNP(IN(13)),100)*10000.+IUNP(IN(10))
C     WRITE(LU,4422) TIME 
 4422 FORMAT(1X,"HOUSE TIME = ",I7) 
      IF(TIME.EQ.0)GO TO 1
C....... ALERT CODES: 
C          1:  CAMERA IRIS OVERRIDE. (USE FOR CLOUDY CASES, SUN BELOW HORIZ.) 
C          2:  FAA CLEARANCE WARNING
C          3:  WITHIN 15 KM OF THE K-BAND RADAR.
      IALERT=0
      IOUT(39)=0
      IF(ICHNO(1,2).NE.199) GO TO 1375
      DO 1376 I=1,474 
      IF(ILOAD.EQ.0 .AND. IPLOT.EQ.0) 
     $WRITE(1,377) I,IN(I),IN(I)
1376  CONTINUE
      IF(ILOAD.EQ.0 .AND. IPLOT.EQ.0) 
     $WRITE(1,378) (J,IOUT(J),IOUT(J),J=1,50) 
1375  CONTINUE
 2    CONTINUE
C..... SPECIAL TIMERS ON 68K BOARD
C       CHAN(157)=IN(5)/10. 
        CHAN(158)=IN(6)/10. 
        CHAN(159)=IN(7)/10. 
C.. 
C.. 
C..     COUNTER FOR RUNNING AVERAGE 
      LN=LN+1 
C.....CONVERSIONS TO ANALOG VALUES
C.....   ANALOG CHANNELS:  A=G*I+OF 
      J=1 
      I=0 
      DO 10 K=1,34
      I=I+1 
      A=ANLG(I) 
      I=I+1 
      A2=ANLG(I)
      A=A/10. 
      IF(MODEA.NE.0)AVGA(J)=AVGA(J)+A 
      A2=A2/10. 
      IF(MODEA.NE.0)AVGA2(J)=AVGA2(J)+A2
      ANALOG(J)=G(J)*A+OF(J)
C              IF(J.EQ.1) WRITE(1,803) G(1),OF(1),A,ANALOG(1) 
C803           FORMAT(" G,OF,A,ANALOG=",4G13.5) 
C     ANAL2(J)=G(J)**2*A2 
      IF(K.EQ.33) ANAL2(33)=A2-A*A
10    J=J+1 
C 
C.....  HOUSEKEEPING CHANNELS 
      J=1 
      DO 20 I=32,56 
      HOUSE(J)=IN(I)*HG(J)+HOF(J) 
      IF(MODEH.NE.0)AVGH(J)=AVGH(J)+IN(I) 
 20   J=J+1 
      CDTEMP=CHAN(148)
C 
C.....  REFERENCE VOLTAGES
D     J=1 
D     DO 30 I=57,71 
D     REFV(J)=IN(I)*RG+ROF
D     CHAN(I+100)=REFV(J) 
D30   J=J+1 
C 
C.....  DIGITAL BUSS CHANNELS 
      J=1 
      DO 40 I=79,88 
      DIGB(J)=IN(I)*DG(J)+DOF(J)
      IF(MODED.NE.0)AVGD(J)=AVGD(J)+IN(I) 
 40   J=J+1 
C 
C.....  END OF DIGITAL-TO-ANALOG CONVERSIONS
C     
C 
C.....  RUNNING AVERAGES FOR DISPLAY ON CRT 
C.....     DISPLAY ANALOG CHANNELS
      IF(ITBUF.NE.2HDM)GO TO 3000 
      KL=-1 
C     WRITE(1,19910)ITBUF     
C9910 FORMAT(40A2)
C     DECODE(10,19911,ITBUF)MODE,NAVG 
C9911 FORMAT(2X,I3,1X,I3) 
      IF(ILOAD.EQ.0 .AND. IPLOT.EQ.0) 
     $WRITE(1,19908)
19908 FORMAT(" MODE AND NUMBER TO AVERAGE  "  
     1 ," 1=ANALOG, 2=DIGITAL, 3=HOUSEKEEPING _") 
      READ(1,*)MODE,NAVG
      IF(ILOAD.EQ.0 .AND. IPLOT.EQ.0) 
     $WRITE(1,19912)MODE,NAVG 
19912 FORMAT(" MODE ="I5" NAVG= "I5)
      MODEA=0 
      MODEH=0 
      MODED=0 
      ITBUF(1)=020040B
      DO 3322 KK=1,34 
      AVGA(KK)=0. 
      AVGA2(KK)=0.
      AVGAC(KK)=0.
3322   CONTINUE 
      DO 3321 KK=1,10 
      AVGD(KK)=0. 
      AVGDC(KK)=0.
3321   CONTINUE 
      DO 3320 KK=1,25 
      AVGH(KK)=0. 
      AVGHC(KK)=0.
3320   CONTINUE 
      IF(MODE.EQ.1)MODEA=99 
      IF(MODE.EQ.2)MODED=99 
      IF(MODE.EQ.3)MODEH=99 
3000  KL=KL+1 
      IF(MODEA.EQ.0 .OR. KL.LT.NAVG)GO TO 50
      MODEA=0 
      IF(KL.LE.0)GOTO 50
      IF(ILOAD.EQ.0 .AND. IPLOT.EQ.0) 
     $WRITE(1,12390)
12390 FORMAT("hJ")
      IF(ILOAD.EQ.0 .AND. IPLOT.EQ.0) 
     $WRITE(1,12391)NAVG,TIME   
12391 FORMAT(I5" SEC AVERAGE OF 30 ANALOG AND 4 DIG CHANNELS AT"I7/ 
     1 " I  COUNTS    ST DEV     LABEL          VALUE   ")
13    DO 48 K=1,34  
      AVGA(K)=AVGA(K)/NAVG
      AVGA2(K)=AVGA2(K)/NAVG
      AVGA2(K)=AVGA2(K)-AVGA(K)*AVGA(K) 
      IF(AVGA2(K).LE.0.)AVGA2(K)=1.E-38 
      AVGA2(K)=SQRT(AVGA2(K)) 
48    AVGAC(K)=AVGA(K)*G(K)+OF(K) 
      DO 46 K=1,34  
      LLL=K+39
      IF(ILOAD.EQ.0 .AND. IPLOT.EQ.0) 
     $WRITE(1,12392)LLL,AVGA(K),AVGA2(K)
46    CONTINUE
12392 FORMAT(I2,2F10.2,1X,13A2,F10.3) 
C.....     DISPLAY DIGITAL CHANNELS 
50    IF(MODED.EQ.0 .OR. KL.LT.NAVG)GO TO 60
      MODED=0 
      IF(KL.LE.0)GOTO 60
      IF(ILOAD.EQ.0 .AND. IPLOT.EQ.0) 
     $WRITE(1,12390)
      IF(ILOAD.EQ.0 .AND. IPLOT.EQ.0) 
     $WRITE(1,12393)NAVG,TIME 
12393 FORMAT(I5" SEC AVERAGE OF 10 DIGITAL CHANNELS AT "I7/   
     1 " I   COUNTS    SCALED      LABEL       ") 
23    CONTINUE  
      DO 52 K=1,10
      AVGD(K)=AVGD(K)/NAVG
52    AVGDC(K)=AVGD(K)*DG(K)+DOF(K) 
      DO 56 K=1,10
      IF(ILOAD.EQ.0 .AND. IPLOT.EQ.0) 
     $WRITE(1,12394)K,AVGD(K),AVGDC(K)
56    CONTINUE
12394 FORMAT(I2,F10.3,F10.3,1X,13A2)  
C.....     DISPLAY HOUSEKEEPING CHANNELS
60    IF(MODEH.EQ.0 .OR. KL.LT.NAVG)GO TO 67  
      MODEH=0 
      IF(KL.LE.0)GOTO 67
      IF(ILOAD.EQ.0 .AND. IPLOT.EQ.0) 
     $WRITE(1,12390)
      IF(ILOAD.EQ.0 .AND. IPLOT.EQ.0) 
     $WRITE(1,12395)NAVG,TIME   
12395 FORMAT(I4" SEC AVERAGE OF  25 HOUSEKEEPING CHANNELS AT "I7/ 
     1 " I   COUNTS    SCALED      LABEL       ") 
      DO 62 K=1,25
      AVGH(K)=AVGH(K)/NAVG
62    AVGHC(K)=AVGH(K)*HG(K)+HOF(K) 
      DO 66 K=1,25
      IF(ILOAD.EQ.0 .AND. IPLOT.EQ.0) 
     $WRITE(1,12396)K,AVGH(K),AVGHC(K)
12396 FORMAT(I2,F9.3,F9.3,1X,13A2)
66    CONTINUE
67    CONTINUE
C.....  
C.....
C.....  END OF RUNNING AVERAGE CALCULATIONS 
C*********************************************************************
C 
C 
C.....BEGIN PARAMETER CALCULATIONS
      PMB=ANALOG(7) 
      CHAN(41)=PMB/33.8639
C.....   ALTITUDE CALCULATION, ICAO STANDARD ATMOSPHERE 
      EX=8.31432E7*6.5E-5/(AMDRY*980.665) 
      Z=(1.-(PMB/PSTP)**EX)*TSTP/6.5E-5 
C.....CONVERT FROM CM TO METERS, THEN STORE AS FEET:
      Z=Z*.01 
      ZFT=Z/0.3048  
C.....ALTITUDE #2 TRANSDUCER (FT) 
      CHAN(57)=ANALOG(11) 
      AIAS2=2.*CPBYMA*TSTP*((1.+ANALOG(1)/PSTP)**RBYCP-1.)
C.....INDICATED AIRSPEED IN (CM/SEC)**2 
C.....   FOLLOWING IS FOR PROTECTION ONLY.
      AIAS=0.01 
      IF(AIAS2.GT.0.) AIAS=SQRT(AIAS2)
C.....CONVERT TO KTS AND STORE
      CHAN(40)=AIAS*CKTCMS
C              WRITE(1,804) AIAS2,AIAS,CHAN(40) 
C804           FORMAT(" AIAS2,AIAS,CHAN(40)=",3E15.7) 
C.....REVERSE FLOW TEMPERATURE
C.....   CORRECT SENSOR FOR HEATING, DEPENDENT ON TAS 
C.....   HOWEVER, MUST HAVE TEMPERATURE TO GET TAS FROM IAS.
C......   SO, MUST SOLVE EQUATIONS SIMULTANEOUSLY:
      TRF=(ANALOG(8)+TZERO) 
     $  /(1.+ALFRF*((1.+ANALOG(1)/PMB)**RBYCP-1.))
C.....   (NOTE, WORKING IN CGS UNITS) 
      CHAN(63)=TRF-TZERO
C.....   TAS
      TAS2=2.*CPBYMA*TRF*((1.+ANALOG(1)/PMB)**RBYCP-1.) 
C.....PROTECTION: 
      TAS=0.01
      IF(TAS2.GT.0.) TAS=SQRT(TAS2) 
C.....CONVERT TO M/S
      TASM=TAS*0.01 
      TASK=TAS*CKTCMS 
C.....   ROSEMOUNT TEMPERATURE.  NOT COMPLETELY INDEPENDENT OF RF 
C..      WHEN CALCULATED THIS WAY, SINCE TAS CALCULATED USING RFT.
      TRM=ANALOG(14)+TZERO-ALFRM*TAS**2/(2.*CPBYMA) 
C.....   (TRF AND TRM AND IN K) 
      TROSE=TRM-TZERO 
C.....   DEW POINT, DEGREES C:
      TFP=ANALOG(13)
C.....   REPLACE FROST POINT BY DEW POINT:
C.....      (IF MEASUREMENT IS BELOW 0C, IT IS ASSUMED TO BE FROST POINT) 
      IF(TFP.GE.0) GO TO 201
C.....   GIVEN FROST POINT, DEW RETURNS DEW POINT 
      TDP=DEW(TFP)
      GO TO 210 
 201  TDP=TFP 
 210  CONTINUE
C.....   HEADING (DEGREES MAGNETIC):
      HEAD=DIGB(2)
      HEAD=HEAD+OFFMH 
      IF(HEAD.GT.360.) HEAD=HEAD-360. 
      IF(HEAD.LT.0.)HEAD=HEAD+360.  
C.....   DOPPLER GROUND SPEED (KTS) AND DRIFT ANGLE (DEGREES):
C     GS=DIGB(5)
C     CHAN(61)=GS 
      DA=DIGB(4)
      DA=DA+OFFDA 
C.....   VOR (DEGREES MAGNETIC):
      VOR=DIGB(3) 
      IF(VOR.LT.0.0) VOR=VOR+360. 
C.....   DME (NAUTICAL MILES):
C..      IT IS BCD-ENCODED WITH COMPLEMENT. 
      IDIGIT = 100
      IF (IN(85) .GT. 007777B) IDIGIT = 0 
      JDIGIT = 15 - (IAND(IN(85),007400B)/256)
      KDIGIT = 15 - (IAND(IN(85),000360B)/16) 
      LDIGIT = 15 - IAND(IN(85),000017B)
      DME    = IDIGIT + 10*JDIGIT + KDIGIT + 0.1*LDIGIT 
      CHAN(54)=DME
C.....   CONVERT TO KM: 
      DMEK=DME*CKMNMI 
C.....   RATE-OF-CLIMB: 
      ROC=ANALOG(12)
C.....   ROLL (DEGREES):
      ROLL=ANALOG(9)/ANALOG(10)-50. 
      ROLL=-1.*ROLL 
      CHAN(89)=ROLL 
C 
C 
C 
      CHAN(84)=ANALOG(3)
      CHAN(85)=ANALOG(4)
      CHAN(86)=ANALOG(2)
      PITCH=ANALOG(5)/ANALOG(6)-50.+VERT4 
      GRAV=IN(259)*.00386095+HOUSE(14)
      GRAV=9.780356*(GRAV-1.)*1.001545
      BOTTOM=VERT2*(ANALOG(2)-0.5*ANALOG(4))
      ALPHA=(ANALOG(3)+VERT3)/BOTTOM
      BETA=ANALOG(4)/BOTTOM 
      GEES=GRAV/9.78+1. 
C.....   RODI WORKS W/ COORD SYSTEM WITH OPPOSITE SIGN CONVENTION, BETA.
      BETAR=-BETA 
      YAW=BETA
C.....   TORQUE (FT-LBS): 
      TORQUE=DIGB(1)
      IF(IN(79).GT.12828) TORQUE=TORQUE-2765. 
C LIQUID WATER CONTENT FROM JW
C     WC=ANALOG(30) 
C....... CHANGED 810712 
      WC=ANALOG(21) 
C.....CSIRO LWM 
C$$ 
      WK2=ANALOG(29)
      WK=ANALOG(30) 
C.....REYNOLDS NUMBER CALCULATION 
C.....AIR DENSITY 
      RHOAIR=PMB*3.4838E-4/TRF
C.....TASM IN M/S 
      REYNO=RHOAIR*TASM*100.*1.2151E3*(273.15/TRF)**0.79  
      ANU=.586*ANU**.4467 
      IF(TASM.LT.40.)  GOTO 8023
C  JNCLD IS SET FOR ACTIVITY ON ANY OF (FSSP, 260X, 2D).  LCLOUD IS COUNTER 
C  FOR CONSECUTIVE POINTS OUT OF CLOUD. 
      IF(JNCLD.NE.0)LCLOUD=0
      IF(JNCLD.EQ.0) LCLOUD=LCLOUD+1
C.....NUSSELT NUMBER
      DRY=2.865E-3*ANU*(TWIRE-TRF)
      DRY2=2.865E-3*ANU*(TWIRE2-TRF)
C  CLWC=(WKCS-DRY)/(3.8*.17*TASM*100.*(539.+1.*(TBOIL-TRF)))*1.E6  g/m3   
      CLWC=(WK-DRY)/(TASM*(2.3E6+4.22E3*(TBOIL-TRF)))*1.316E7 
      CLWCP=(WK2-DRY2)/(TASM*(2.3E6+4.22E3*(TBOIL-TRF)))*1.316E7  
8005  CONTINUE
C  CALCULATE WIRE TEMPERATURE ITERATIVELY 
C  BRANCH IF THERE IS LIQUID CLOUD PRESENT
      IF(LCLOUD.LT.5.)  GOTO 8001 
         CWK=3.8287E-4*(PMB*TASM)**0.44 
         TWIRE=(TRF+WK/(CWK*((TWIRE+TRF)/2.)**0.122))*0.1+0.9*TWIRE 
         TWIRE2=(TRF+WK2/(CWK*((TWIRE2+TRF)/2.)**0.122))*0.1+0.9*TWIRE2 
 8001 CONTINUE
 8023 CONTINUE
C 
C.....RADAR ALTIMETER (FT)
      ZRAD=ANALOG(22) 
C.....ALT #1 OVEN TEMPERATURE 
      TOVEN=ANALOG(23)
C.....   INDICATED TURBULENCE FROM MRI TURBULENCE METER 
      TURB=ANALOG(17) 
C.....   DME SELECT FREQUENCY 
      JDME = NOT (IN(84)) 
      DMESEL = IAND(JDME,360B)/16 + 0.1*IAND(JDME,17B) + 108.0
C.....   FILTER SAMPLER PRESSURE MEASUREMENTS (ABSOLUTE, THEN DIFFERENTIAL):
      FP1=ANALOG(15)
      FP2=ANALOG(16)
C.....   FLOW THROUGH FILTERS, LITERS/MIN (ASSUMING 48 MM SARTORIOUS 0.4UM) 
      FFLOW=5.9+(FP2-103.)*.041 
      IF(FFLOW.LT.2.) FFLOW=1.E-5 
C     IF(IAND(IN(76),16B).EQ.16B) FFLOW=0.
C ZERO IF INPUT CLOSED
C     IF(IAND(IN(76),200B).EQ.200B) FFLOW=0.
      IF(IAND(IN(76),  4B).EQ.  4B) FFLOW=0.
      CHAN(94)=FFLOW
      ACFLOW=ACFLOW+FFLOW 
      IF(FFLOW.EQ.0.) ACFLOW=0. 
      CHAN(69)=ACFLOW 
C     WRITE(1,12397)TIME,PMB2,PMB   
12397 FORMAT(I8,2F10.3) 
C....... ZTRUE - true altitude by integration              !ZTRUE ########
      RATIO = PLAST / PMB 
      IF(RATIO.LE.0.) RATIO=1.
C     DELTAZ=RGAS/AMDRY*TRF*ALOG(RATIO)/GRAVT*1.E-4           !m  
      TBAR=(TRF+TLAST)/2. 
      DELTAZ=RGAS/AMDRY*TBAR*ALOG(RATIO)/GRAVT*1.E-4          !m  
      ZTRUE=ZTRUE+DELTAZ
      ZTRUEF=ZTRUE/0.3048 
      PLAST=PMB 
      TLAST=TRF 
C.... RADAR ALTITUDE-- APN 159--- ADDED JUNE 24, 1983 
C....   CHECK IF ON OR FAILED  (INS DISCRETE BIT 7=FAILED, 8=OFF) 
      IF(IAND(IN(87),200B).EQ.200B) THEN
         IALTRR=1 
         Z159F=0. 
         GOTO 5860
         ENDIF
      IF(IAND(IN(87),100B).EQ.100B) THEN
         IALTRR=1 
         Z159F=-999.
         GOTO 5860
         ENDIF
      Z159F=ANALOG(33)
      CHAN(185)=Z159F 
C 
C....... skip cycle calculation for large variance (caused by counter wrap-around)
C 
      IF(ANAL2(33).GT.1.E4 .OR. ANAL2(33).LT.-1.E4) Z159F=Z159L 
      DIFFZ=Z159F-Z159L 
      IF(DIFFZ .GT. 2000.)  ZOFF=ZOFF-4000. 
      IF(DIFFZ .LT. -2000.)  ZOFF=ZOFF+4000.  
      Z159L=Z159F 
      Z159F=Z159F+ZOFF
C 
C....... RESOLVE AMBIGUITY IF NECESSARY 
C 
      IF(IALTRR.GE.1) IALTRR=IALTRR+1          !wait to initialize for 5 s  
      IF(IALTRR.GE.6) THEN  
          IF(TASM.GT.50.) THEN        !only reinit. if after T/0  
C............        assumes flight over the ocean
              IALTCY=(ZTRUEF-Z159F+2000.)/4000. 
              ZOFF=ZOFF+4000.*IALTCY
          ELSE
              ZOFF=0. 
          ENDIF 
          IALTRR=0
      ENDIF 
5860  CONTINUE
C     WRITE(1,1492) Z159F,ZOFF,DIFFZ,ANAL2(33),IALTRR 
C1492 FORMAT(" Z159F,ZOFF,DIFFZ,A2,IALT=",3F7.0,G13.5,I4) 
C 
C.....END OF THE MEASURED PARAMETER LIST
C.....DERIVED PARAMETERS FOLLOW 
C.....   THETA (DRY ADIABATIC): 
      THETA=TRF*(1000./PMB)**RBYCP
C.....   (USING ROSEMOUNT): 
      THETA2=TRM*(1000./PMB)**RBYCP 
C.....   VAPOR PRESSURE IN MB:
C.....   FOR DERIVED PARAMETERS, USE DEWPOINT=TRF IF MSRD TDP > TRF:
      TDPP=TDP
      IF(TDP .GT. TRF-TZERO)  TDPP=TRF-TZERO
C.....   IF IN CLOUD, ALSO ASSUME THAT DEW POINT EQUALS TRF 
C NOTE THAT 500 CORRESPONDS TO ABOUT 10/CM**3 
      IF(IN(117).GT.500) TDPP=TRF-TZERO 
      E=VAPOR(TDPP) 
C.....   MIXING RATIO 
      W=E/(PMB-E)/RMWDAW
C.....   SPECIFIC HUMIDITY Q IN G/KG
      Q=W/(1.+W)*1.E3 
C.....   ABSOLUTE HUMIDITY
      RHOV=E*1.E3*AMWATR/(RGAS*TRF)*1.E6
      YAWR=YAW*CRADEG 
      ANG=(HEAD+DECL)*CRADEG
C SAVE SOME VALUES FOR VERTICAL WIND SECTION
      SHEAD=SIN(ANG)
      CHEAD=COS(ANG)
C DIGRESSION TO FIND TURN RATE AND SAVE IT FOR VERT WIND SECTION
      IF(IFRS.EQ.0) ANG0=ANG
      IFRS=99 
      PSIDOT=HEAD-HEADL 
      IF(PSIDOT.GT.180.) PSIDOT=360.-PSIDOT 
      IF(PSIDOT.LT.-180.) PSIDOT=PSIDOT+360.
      HEADL=HEAD
C... USE PSIDOT(>2 DEG/SEC FOR 3 SUCCESSIVE SECONDS) FOR ERECTION CONTROL  
      IF(ABS(PSIDOT).LT.2.)LL=0 
      LL=LL+1 
      IRECT=0 
      IF(LL.GT.3)IRECT=-1 
C CHECK FOR GYRO DISABLED USING PILOT EVENT 15 AS TEST
C.. THIS DOESN'T WORK (2/82)
C     IRECT=0 
C     IF(IAND(IN(72),40000B).NE.0) IRECT=-1 
      IF(IRECT.NE.0) KK=11
      KK=KK-1 
C NOTE - CAN NOW USE KK.GT.0 AS TEST TO SPEED UPDATE LOOP FOR 
C        TURNS AND FOR 10 SEC AFTER TURNS.
C     HWNS=TAS*CAIAS*COS(ANG-YAWR)-GS*COS(ANG+DR) 
C     HWEW=TAS*CAIAS*SIN(ANG-YAWR)-GS*SIN(ANG+DR) 
C     HWDIR=ATAN2(HWEW,HWNS)/CRADEG 
C     HWMAG=SQRT(HWNS*HWNS+HWEW*HWEW) 
C.....   VIRTUAL TEMPERATURE
      TV=(1.+(RMWDAW-1.)*W)*TRF 
C.....   VIRTUAL POTENTIAL TEMPERATURE
      THV=THETA*(1.+(RMWDAW-1.)*W)
C.....   EQUIVALENT POTENTIAL TEMPERATURE (USING TRF):
      TRFC=TRF-TZERO
      TL=TDP-(0.212+0.001571*TDP-0.000436*TRFC)*(TRFC-TDP)+TZERO
      IF(PMB.GT.E) GO TO 332
C.....   THIS IS ONLY FOR BAD INPUT, FOR PROTECTION.
      PMB=E+1.
 332  CONTINUE
      THETAD=TRF*(1000./(PMB-E))**RBYCP 
      THETAE=THETAD*EXP(ALHVCP*W/TL)
C.....   EQUIV. POT. TEMPERATURE USING ROSEMOUNT: 
      THE2=TRM*(1000./(PMB-E))**RBYCP*EXP(ALHVCP*W/TL)
C.....CONVERT SOME UNITS: 
C..      TEMPERATURES TO DEGREES C: 
      TS=TRM-TZERO
      TR=TRF-TZERO
C..      SUPPRESS LARGE NUMBERS WHEN JW NEGATIVE OR OFF:
      IF(WC.GT.20.) WC=0. 
C..      TAS FROM CM/S TO M/S:
      TAS=TAS*0.01
C..      WIND AND GROUND SPEED TO M/S:
C     GS=GS*CMSKTS
C 
C.....  INERTIAL NAVIGATION DATA
C.....       LOOK AT FIFTH VALUE IN 10 TO AVOID 9-11 PROBLEMS 
        VXI=(IN(390)/8+MOD(IN(390),8)/8.)*.3048 
        VYI=(IN(400)/8+MOD(IN(400),8)/8.)*.3048 
        IF(JJJFRS.NE.0.)GO TO 1233  
        JJJFRS=99 
        INRL=IN(410)
        INPL=IN(420)
        INYL=IN(430)
        HXX=0.
        HX=0. 
        WP3=0.
        HI3=Z 
        DELT=.1 
        CC1=.31415927 
        CC2=.03289866 
        CC3=.00114838 
        CC4=0.0 
        GWH=9.7959
 1233   CONTINUE
        THI=THI1(3)*360.  
        IF(THI.LT.0.)THI=THI+360. 
        ALATI=ALATI1*360. 
        ALONI=ALONI1*360. 
      GFACT=9.780356*(1.-.31391116E-6*Z)*(1.+.0052885*SIN(ALATI*CRADEG) 
     1 *SIN(ALATI*CRADEG))
        TKI=TKI1*360. 
        IF(TKI.LT.0.)TKI=TKI+360. 
        GSI=GSI1
        IF(IN(410)-INRL.GT.8000)OFFR=OFFR-45. 
        IF(IN(410)-INRL.LT.-8000)OFFR=OFFR+45.
        INRL=IN(410)
        IF(IN(420)-INPL.GT.8000)OFFP=OFFP-45. 
        IF(IN(420)-INPL.LT.-8000)OFFP=OFFP+45.
        INPL=IN(420)
        ROLLI=IN(410)*45./16384.-22.5+OFFR  
        PITCHI=IN(420)*45./16384.-22.5+OFFP     
        WAI=WAI1(3)*360.  
        IF(WAI.LT.0.)WAI=WAI+360. 
C.......
C.......TRUE HEADING FROM PLATFORM HEADING RESOLVER 
C.......
        IF(IN(430)-INYL.GT.8000)OFFA=OFFA-45. 
        IF(IN(430)-INYL.LT.-8000)OFFA=OFFA+45.
        INYL=IN(430)
        YAWI=IN(430)*45./16384.-22.5
C.......INITIALIZE OCTANT 
        IF(LLLFRS.NE.0)GOTO 1244
        LLLFRS=99 
        OFFA=HEAD+DECL-YAWI-WAI 
        S45=SIGN(45.,OFFA)
        OFFA=INT((ABS(OFFA)+22.5)/45.)*S45
        IF(OFFA.LT.-180.)OFFA=OFFA+360. 
        IF(OFFA.GT. 180.)OFFA=OFFA-360. 
1244  THF=WAI+YAWI+OFFA 
      IF(THF.LT.0.)THF=THF+360. 
      IF(THF.GE.360.)THF=THF-360. 
C...  
C... PITCH, ROLL, AND AZIMUTH FINE RESOLVER PHASING..... CHECK IN 
C...   STRAIGHT LEGS ONLY 
      IF(IRECT.NE.0)GO TO 1151  
C... CHECK FINE ROLL PHASING. 
C....   OFFR SHOULD BE ZERO 
      IF(OFFR.NE.0)OFFR=0.
C...  CHECK FINE PITCH PHASING.  ABS(PITCH-PITCHI) MUST BE LESS THAN
C...  22.5 DEGREES OVER A 2 SECOND PERIOD.
      IF(ABS(PITCH-PITCHI).LT.22.5)KKKK=2   
      KKKK=KKKK-1 
      IF(KKKK.LE.0)OFFP=0.
C...  CHECK FINE AZIMUTH PHASING.  ABS (HEAD+DECL-AZI(I)) MUST BE LESS THAN 
C...  10 DEGREES.  FIX IF IT PERSISTS FOR >1 SEC  
1151  DLAZ=HEAD+DECL-THF  
      IF(DLAZ.GT.180.)DLAZ=DLAZ-360.
      IF(DLAZ.LT.-180.)DLAZ=DLAZ+360. 
      IF(ABS(DLAZ).GT.5.)JJJJ=2 
      JJJJ=JJJJ-1 
C...  REINITIALIZE
      IF(JJJJ.GT.0)LLLFRS=0 
C.... 
C.... 
C.....       FOR VZI, LOOK AT DIFFERENCE IN 1 SECOND
        AVNSI=0.
        AVEWI=0.
        DO 1335 I=1,10
        ACZ=IN(434+I)*.04*.3048/DELT+(GWH-GFACT)
        ACZ3=ACZ-CC2*HX-CC3*HXX 
        WP3=WP3+ACZ3*DELT 
        HI3=HI3+(WP3-CC1*HX)*DELT 
        HX=HI3-Z-CC4*WP3
        HXX=HXX+HX*DELT 
1335    CONTINUE
      AVNSI=AVNSI/10. 
      AVEWI=AVEWI/10. 
        ROCI=WP3                     !OUTPUT IN M/S 
C..   WANDER ANGLE ROTATION OF INS PLATFORM COORDINATES 
      WAND=-WAI*CRADEG    
      VNSI=VXI*COS(WAND)-VYI*SIN(WAND)  
      VEWI=-VXI*SIN(WAND)-VYI*COS(WAND)   
      GSI=SQRT(VXI*VXI+VYI*VYI)*CKTMPS
      GS=GSI
      AVNSI=AVNSI+VNSI
      AVEWI=AVEWI+VEWI
C..   WIND COMPONENTS 
      ANGI=(THF-BETA)*CRADEG
      HWEWI=TAS*CAIAS*SIN(ANGI)-VEWI  
      HWNSI=TAS*CAIAS*COS(ANGI)-VNSI  
      WI=-TAS*CAIAS*SIN((PITCHI+0.45-ALPHA)*CRADEG)+WP3 
      WW=WI 
      HWMAGI=SQRT(HWEWI*HWEWI+HWNSI*HWNSI)*CKTMPS 
      HWDIRI=ATAN2(HWEWI,HWNSI)/CRADEG
      IF(HWDIRI.LT.0.)HWDIRI=HWDIRI+360.  
        CHAN(130)=MOD(IN(473),64) 
        CHAN(160)=IN(473)/64  
        SYNCI=IN(474) 
        CHAN(131)=SYNCI*.1  
C.... END OF INERTIAL SECTION 
C 
C....... CHECK R-SEAT RESET BUTTON TO UPDATE WAYPOINTS
C.......        READS THUMBWHEEL WHEN RESET BUTTON IS PRESSED 
C.......        100'S SWITCH =0 FOR "FROM", =1 FOR "TO" 
C     IF(IAND(IN(8),40000B).NE.0)GO TO 1332 
C     MMM=IAND(IN(8),377B)
C     MMM=MOD(MMM,16)+MMM/16*10 
C     IF(MMM.GT.20)GO TO 1332 
C     ITOFR=IAND(IN(8),100000B) 
C     IF(ITOFR.NE.100000B)IW2=MMM 
C     IF(ITOFR.EQ.100000B)IW1=MMM 
C1332  CHAN(176)=IW1*100.+IW2 
C 
      IF(DMESEL.NE.DMESO) THEN
         KOUNTT=0 
         IFREQ=0
         IF(DMESEL.EQ.VFREQ(1)) IFREQ=1 
         IF(DMESEL.EQ.VFREQ(2)) IFREQ=2 
         IF(DMESEL.EQ.VFREQ(3)) IFREQ=3 
         IF(DMESEL.EQ.VFREQ(4)) IFREQ=4 
         DMESO=DMESEL 
         ENDIF
C 
C...... DISTANCE IN KM FROM HILO VORTAC 
C....... ALONIC, ALATIC ARE CORRECTED VALUES BASED ON UPDATING USING DME
      ALONIC=ALONI+CLON 
      ALATIC=ALATI+CLAT 
      XSHR=(ALONIC-RLON(1))*CKMDEG*COS(ALATIC*CRADEG)  !NEEDED, HAWAII
      YSHR=(ALATIC-RLAT(1))*CKMDEG                     !NEEDED, HAWAII
      XINT=XINT+VEWI*.001 
      YINT=YINT+VNSI*.001 
      IF(KLM.GT.100) GOTO 1333
         KLM=KLM+1
         XINT=XSHR
         YINT=YSHR
         ALONIC=ALONI 
         ALATIC=ALATI 
         CLAT=0.
         CLON=0.
1333  XXS=XINT-PCORX
      YYS=YINT-PCORY
C....... SKIP THE REST FOR BAD LONG/LAT 
      IF(ALONI.GT.-1. .OR. ALATI.LT.1.) GOTO 761  
      PERRX=XXS-XSHR
      PERRY=YYS-YSHR
C...    FEEDBACK CONSTANT IS PI*1./300.=.010471975
C...    (THIS FEEDBACK UPDATES POSITION INTEGRATED FROM AC MOTION TO
C..      CORRECTED LONGITUDE AND LATITUDE, WHICH ARE UPDATED USING
C..      DME) 
      FEEDC=0.01047 
      PCORX=PCORX+FEEDC*PERRX 
      PCORY=PCORY+FEEDC*PERRY   
C....... THIS FEEDBACK IS TO OBTAIN AGREEMENT BETWEEN INS AND DME.
C....... BEST (LEAST-SQUARES) ADJUSTMENT IS TO SCALE BOTH X AND Y FROM
C..      VORTAC TO GIVE PROPER DISTANCE 
C....... CALCULATE DISTANCE TO VORTAC 
      IF(ABS(DME-DMEOLD).GT.0.5) GOTO 761 
      IF(DME.LT.2.0) GOTO 761 
      IF(IFREQ.EQ.0) GOTO 761 
C....... SLANT-RANGE CORRECTION 
         DMER2=DMEK**2-(Z*0.001)**2 
         XRFR=(ALONIC-RLON(IFREQ))*CKMDEG*COS(ALATIC*CRADEG)
         YRFR=(ALATIC-RLAT(IFREQ))*CKMDEG 
         DREF2=XRFR**2+YRFR**2
         CREF=SQRT(DMER2/DREF2)-1.
         CLGERR=XRFR*CREF/CKMDEG
         CLTERR=YRFR*CREF/(CKMDEG*COS(ALATIC*CRADEG)) 
         CLAT=CLAT+ FEEDC*CLTERR  
         CLON=CLON+FEEDC*CLGERR 
C 
C....... CALCULATE COORDINATES WRT FRENCH CAMERA SITE AND 135/11.5
      XFRNCH=XSS-12.5 
      YFRNCH=YSS+18.5 
      AFRNCH=ATAN2(XFRNCH,YFRNCH)/CRADEG-DECL 
      IF(AFRNCH.LE.0.) AFRNCH=AFRNCH+360. 
      AMAGFR=SQRT(XFRNCH**2+YFRNCH**2)*0.514444 
C     WRITE(1,4393) PCORX,PCORY,CLAT,CLON,CREF,CLTERR,CLGERR
C4393  FORMAT(7F11.3) 
761   DMEOLD=DME
C.. 
C.. 
C.. 
C.. 10-S AVERAGE WIND 
      AVEW1=AVEW1*0.9+HWEWI*0.1     
      AVNS1=AVNS1*0.9+HWNSI*0.1 
      AVDIR1=ATAN2(AVEW1,AVNS1)/CRADEG
      IF(AVDIR1.LE.0.)AVDIR1=AVDIR1+360.
      AVMAG1=SQRT(AVEW1*AVEW1+AVNS1*AVNS1)*CKTMPS 
      IDWW=(AVDIR1+5.)/10.
      AVWIND=IDWW*100.+AVMAG1 
C.. 
C.. 
C.. 
C---------------------------------------------------------- 
C 
C               P M S   P R O B E S 
C 
C---------------------------------------------------------- 
C 
C.....FSSP RANGE
      IRNGA=IUNP(IN(11))
      IRNGA=MOD(IRNGA,1000)/100 
      SVOL=0.5076*TAS                          !NCAR-RAF FSSP   
C.....NOTE THAT THIS SAMPLE VOLUME IS BEFORE REDUCTION BY VREJ. 
      ONEDC=0.0 
      TOT=1.E-6 
      TOT1D=0.
      DO 1050 K=1,15
      TOT=TOT+IN(88+K)
 1050 CONTINUE
C.....FOR 1D SUM, EXCLUDE FIRST TWO CHANNELS.  TOP TWO ARE COMBINED.
      DO 1051 K=3,13
      TOT1D=TOT1D+IN(103+K) 
 1051 ONEDC=ONEDC+IN(103+K)/FF1(K)
      ONEDC=ONEDC/TASM
      TSTROB=IN(117)  
      FASTR=IN(118)*10. 
      IF(IN(117).LT.0) TSTROB=IAND(IN(117),77777B)+32768. 
      CONC=TOT/SVOL 
      DCONC=SQRT(TOT)/SVOL
      VREJ=TOT/TSTROB 
C.....   IF CONC TOO LOW, FORCE VREJ TO ASSUMED 40% ACCEPTANCE: 
      IF(TSTROB.LT.10.) VREJ=.40  
      TAU=TAU1*100./TASM
      TAUR=TAU2-TAU 
      IF(TAUR.LT.0.) TAUR=0.
      ACT=TSTROB*(TAU2-TAU)+FASTR*TAUR
      FRACC=1./(VREJ*(1.-ACT))
      CONC=CONC*FRACC 
C.....   THESE FLAGS ARE FOR LYMAN-ALPHA CALCULATION: 
C.....   JNCLD ALSO FOR WARREN KING LWC METER CALCULATION 
      INCLD=0 
      IF(CONC.GT.50.)INCLD=1
      JNCLD=0 
C     IF(CONC.GT.1.) JNCLD=1
      IF(CONC.GT.1. .OR. ONEDC.GT..01 .OR. TWODC.GT.0.5) JNCLD=1
C 
      DCONC=DCONC*FRACC 
      ALWC=0. 
      DBAR=0. 
      SIGMA=0.
      IR=IRNGA+1
      TASM2=TASM**2 
      SIZE1=C0(IR,1)+C1(IR,1)*TASM+C2(IR,1)*TASM2 
      TASFF=CTAS(1)+TASM*(CTAS(2)+TASM*(CTAS(3)+TASM*CTAS(4)))
      IF(IR.EQ.1) SIZE1=C3(1)*TASFF 
      DO 1060 I=1,15
      SIZE=(I+0.5)*BINSIZ(IRNGA+1)
      SIZW=SIZE*1.E-4 
      IF(IR.GT.2) GO TO 1065
C     SIZE=C0(IR,I)+C1(IR,I)*TASM+C2(IR,I)*TASM**2
      SIZE=SIZE1
      SIZE1=C0(IR,I+1)+C1(IR,I+1)*TASM+C2(IR,I+1)*TASM2 
      IF(IR.EQ.1) SIZE1=C3(I+1)/TASFF 
      SIZE=(SIZE+SIZE1)/2.
      SIZW=SIZE*1.E-4 
1065  DD=IN(88+I) 
      D=DD/SVOL 
      DBAR=DBAR+SIZE*DD 
      SIGMA=SIGMA+DD*SIZE**2
      ALWC=ALWC+D*3.14159/6.*SIZW**3
1060  CONTINUE
      TOTZ=TOT
      IF(TOT.LE.0.9) TOTZ=1.E9
      DBAR=DBAR/TOTZ
      SIGMA=SQRT(SIGMA/TOTZ-DBAR**2+.0001)
      ALWC=ALWC*1.E6*FRACC
C.....   RVAR (RELATIVE VARIANCE) 
      TT=IN(255)*65536.+IN(256) 
      IF(TT.LE.0.) TT=1.
      RVAR=(IN(257)*65536.+IN(258)-TT**2/10.)/TT
      IF(RVAR.GT.1000.) RVAR=1000.
C.....   2DC CONCENTRATION (/LITER) 
      SVOL2=0.0488*TAS
      TWODC=IUNP(IN(28))/SVOL2
C.....   2DC DEPOLARIZATION CONCENTRATION 
C..     (MUST CORRECT FOR DEAD TIME, SINCE DEPOL SIGNAL NOT TRANSMITTED)
      TWODI=IUNP(IN(14))/SVOL2/(1.-IUNP(IN(16))*0.001)
C.....   2DP CONCENTRATION (/LITER) 
      SVOLP=TAS*1.709/2.             !100 um probe resolution, NCAR 2DP 
      TWODP=IUNP(IN(15))/SVOLP
C.....   NOTE THAT THIS WON'T WORK WHEN CONC GT 50/LITER.  OVERFLOWS. 
C.....   1DC CONCENTRATION (/LITER) 
      ONEDC=ONEDC*1.E3
C 
C************************************************************************ 
C                  END OF PMS PROBE SECTION 
C************************************************************************ 
C 
      RHO=PMB*1.E3*AMDRY/(RGAS*TRF) 
C.....   REMOVE ZERO FROM JW AND CORRECT FOR AIRSPEED:
      IF(ALWC.GT.0.005) KFSSP=6 
      KFSSP=KFSSP-1 
      IF(KFSSP.LT.0) AJWOFF=0.95*AJWOFF+0.05*WC          !20s exp update
C...    NEW JW (LILLY BOX) SET FOR AIRSPEED OF 150 KNTS 
      WCC=(WC-AJWOFF)*150./(TAS/0.51444)
      QTOT=W+(WCC-AJWOFF)*150./(TAS/0.51444)*1.E-6/RHO  
C...... CW/CPD=4.166667 
      FACTOR=1.+QTOT*4.166667 
      THETAQ=TRF*(1000./(PMB-E))**(RBYCP/FACTOR)*EXP(W*ALHVCP/TL/FACTOR)
      QTOT=QTOT*1.E3
C     CHAN(9)=THETAQ
      CHAN(26)=QTOT 
C 
C....... cloud size, this pass
C 
      IF(CONC.GT.10.) THEN
          ICIC=1
          IF(ICOOC.GT.20) CSIZE=0.
          ICOOC=0 
          ENDIF 
      IF(CONC.LE.1.) ICOOC=ICOOC+1
      IF(CONC.GT.1. .AND. ICIC.EQ.1) CSIZE=CSIZE+0.001*TAS
C 
C....... for event 8 with simultaneous event 1-6, set fall speed to other event 
C 
      IF(IAND(IN(73),200B).EQ.200B .AND. IAND(IN(73),77B).NE.0) 
     $    FALL=IAND(IN(73),77B) 
C 
C....... READY FOR CLOUD TESTING SECTION
C 
C..       
C....... RETURN RADIAL, SET BY PILOT OR R-SEAT EVENT 9
C     IF(IAND(IN(72),400B)+IAND(IN(73),400B).EQ.0) GO TO 8000 
      IF(IAND(IN(72),400B).EQ.0) GO TO 8000      !pilot only
      XDIST=0.
      YDIST=0.
8000  DAN=(HEAD-YAW)*CRADEG 
C..      1.853/3600.=.0005148 
      DEX=TAS*0.0005399*SIN(DAN)
      DEY=TAS*0.0005399*COS(DAN)
      XDIST=XDIST+DEX 
      YDIST=YDIST+DEY 
      RADIAL=ATAN2(XDIST,YDIST)/CRADEG+180. 
      HOWFAR=SQRT(XDIST*XDIST+YDIST*YDIST)
      CHAN(73)=RADIAL 
      CHAN(74)=HOWFAR 
C....... RETURN RADIAL, SET BY PILOT OR R-SEAT EVENT 10 
      IF(IAND(IN(72),1000B)+IAND(IN(73),1000B).EQ.0) GO TO 8100 
      XDISTA=0. 
      YDISTA=0. 
8100  XDISTA=XDISTA+DEX 
      YDISTA=YDISTA+DEY 
      RADILA=ATAN2(XDISTA,YDISTA)/CRADEG+180. 
      HOWFRA=SQRT(XDISTA*XDISTA+YDISTA*YDISTA)
      CHAN(11)=RADILA 
      CHAN(12)=HOWFRA 
C....... KEEP TRACK OF POSITION 5-SEC EARLIER, FOR POINTER SET
      N5=N5+1 
      IF(N5.GT.5) N5=1
      X5S=X5S+DEX-DEXA(N5)
      Y5S=Y5S+DEY-DEYA(N5)
      DEXA(N5)=DEX
      DEYA(N5)=DEY
C....... AND VERTICAL WIND AVERAGE FOR FALLING RAIN 
      VPX=VPX+WI-VPA(N5)
      VPA(N5)=WI
C 
C....... TIMED DESCENT - initialize from max 2DP concentration, or when 
C                        RS event 8 pressed.  Fall at variable rate.
      IF(IAND(IN(73),200B).EQ.200B)THEN 
           ZTARG=ZFT
           VFAL=VPX/5.
           WRITE(1,541) TIME,FALL,VFAL
541        FORMAT(" PRECIP FALL STARTED ",I6,", FALL SP & V W=",2F7.1)
           ENDIF
C 
C....... target altitude for orographic cloud study - parcel tracer 
C 
      IF(IAND(IN(73),20B).NE.0)  THEN 
          ZTRACE=0. 
          OFFH=0.                      !needed track correction, m (+ => dev to R)
          ENDIF 
C 
C....... integrate difference between hypso-eq and wind angle 
C        Result is difference between desired and true altitudes. 
C        Positive result indicates airplane is too high.
      ANGTR=ATAN2(VEWI,VNSI)
      TALPH=HWDIRI*CRADEG 
      COSTA=COS((TALPH+PI-ANGTR)) 
      IF(ABS(COSTA).LT.0.1) COSTA=SIGN(0.1,COSTA) 
      HWP=HWMAGI/CKTMPS*COSTA 
      IF(ABS(HWP).LT.1.) HWP=SIGN(1.,HWP) 
      ZTRACE=ZTRACE+(DELTAZ-TASM*WI/HWP)/0.3048 
C 
C....... similarly, integrate horizontal motions
C 
C....... calculate offset to target (along wind direction)
C....... unit vector perpendicular to wind direction
      UNITVX=COS(TALPH) 
      UNITVY=-SIN(TALPH)
C....... correct for flight along wind
      IF(COSTA.GT.0.) THEN
          UNITVX=-1.*UNITVX 
          UNITVY=-1.*UNITVY 
          ENDIF 
C....... project onto line, add increment to offset 
      OFFH=OFFH+VEWI*UNITVX+VNSI*UNITVY 
C     write(1,1492) ztrace,offh,angtr,talph,costa,hwp 
C1492 format(" ztrace,offh=",2f7.0,4g13.5)
C 
C....... let floating target for precip descend 
      ZTARG=ZTARG-(FALL-VFAL)/0.3048               !descent at 5 m/s
      CHAN(13)=ZFT-ZTARG               !altitude discrepancy (+=>high)
C....... SECTION TO FIND TARGET POINT AND TEST CLOUD
C....... BRANCH IF TEST PASS, END OF TEST, OR NOT TEST
      IF(ITP) 10010,10011,10012 
10010 IF(KONTR.NE.0) GO TO 10019
C..      ZERO COUNTERS, AVERAGES, ETC.
      DO 10040 N=1,10 
      AJWA(N)=0.
      DPOLA(N)=0. 
      VERTA(N)=0. 
      BUOYA(N)=0. 
      THVA(N)=0.
      TEMPA(N)=0. 
10040 CONTINUE
      DO 10241 N=1,5
      DEXA(5)=0.
10241 DEYA(5)=0.
      X5S=0.
      Y5S=0.
      N5=0
      AVJW=0. 
      CPT=0.
      CMAX=0. 
      WPT=0.
      AVDPOL=0. 
      AVW=0.
      ABUOY=0.
      ALENG=0.
      AJWMX=0.
      AVTMP=0.
      NSFLG=0 
      KDESC=0 
      KDEV=0
      KTHV=0
      ATHV=0. 
      THVAV=0.
      NCLOUD=NCLOUD+1 
10019 KONTR=KONTR+1 
      IF(KONTR.GT.10) KONTR=1 
C....... GET 10-S AVERAGE OF THETAV PRECEDING CLOUD ENTRY 
      IF(KTHV.EQ.0) GO TO 10013 
      IF(ALWC.GT.0.01) GO TO 10014
      IF(KTHV.GE.100) GO TO 10015 
10013 KTHV=KTHV+1 
      ATHV=ATHV+1.
      IF(KTHV.GT.10) KTHV=1 
      THVAV=THVAV+THV 
      IF(ATHV.GT.10.) THVAV=THVAV-THVA(KTHV)
10016 THVA(KTHV)=THV
      IF(ATHV.GT.10.) ATHV=10.
      THVZ=THVAV/ATHV 
      GO TO 10015 
10014 CONTINUE
C..      WHEN LIQUID WATER ENCOUNTERED, STOP THETAV CALCULATION 
      KTHV=100
10015 CONTINUE
C..      AVERAGE JW LWC 
      AVJW=AVJW+CHAN(65)-AJWA(KONTR)
      AJWA(KONTR)=CHAN(65)
C..      2D DEPOL SIGNAL
      AVDPOL=AVDPOL+TWODC-DPOLA(KONTR)  
      DPOLA(KONTR)=TWODC  
C..      VERTICAL VELOCITY
      AVW=AVW+WI-VERTA(KONTR) 
      VERTA(KONTR)=WI 
C..      BUOYANCY 
      BUOY=THV-THVZ 
      ABUOY=ABUOY+BUOY-BUOYA(KONTR) 
      BUOYA(KONTR)=BUOY 
C..      TEMPERATURE
      AVTMP=AVTMP+CHAN(63)-TEMPA(KONTR) 
      TEMPA(KONTR)=CHAN(63) 
C....... LENGTH OF TEST PASS
      IF(ALWC.GT.0.01) ALENG=ALENG+TAS*1.E-3
C....... IS THIS THE MAXIMUM LIQUID WATER CONTENT SO FAR? 
      IF(AVJW.GT.AJWMX) THEN
          AJWMX=AVJW
C....... FIRST SAVE DISTANCE, THEN RESET POINTER
          XDN=XDN+XDL-X5S   
          YDN=YDN+YDL-Y5S 
C..      (THESE ARE USED TO TEST DISTANCE FROM LAST SELECTED CLOUD) 
          XDL=X5S 
          YDL=Y5S 
C..      FORMERLY, SET PILOT EV14 AS FLAG.  NOW, SET BIT 13, WORD 10
          IOUT(43)=IOR(IOUT(43),20000B) 
C..      SAVE ICE CONC, VV, AND BUOYANCY AT POINT 
          CPT=AVDPOL
          WPT=AVW 
          BPT=ABUOY 
          TPT=TTOP
          TEMPPT=AVTMP
          SVHDG=HEAD
          NSEED=0                    !counter from start time 
          ENDIF 
10030 CONTINUE
C....... NOW LOOK FOR MAX. ICE POINT
      IF(AVDPOL.GT.CMAX) THEN 
          ZTARG=Z/0.3048                    !this is really max 2DP point, Hawaii 
          VFAL=VPX/5. 
          CMAX=AVDPOL 
          ENDIF 
      GO TO 10012 
C..       
C..       
C....... END OF TEST PASS.  GET ANSWER AND SAVE CHARACTERISTICS 
C..       
10011 IANS=0
      IF(AJWMX.LT.10.) IANS=1 
      IF(CPT.GT.25.) IANS=IANS+2       !flag if precip conc > 5 L 
      IF(CMAX.GT.50.) IANS=IANS+4      !flag if precip conc anywhere >10 L
      IF(WPT.LT.-10.) IANS=IANS+8      !flag if downdraft at selected point >2
C     IF(WPT.GT.100. .AND. BPT.GT.10.) IANS=IANS+16        !skip max buoyancy test
      IF(ALENG.LT.2. .OR. ALENG.GT.8.) IANS=IANS+32        !length test 2-8 km
      DIST=SQRT(XDN*XDN+YDN*YDN)
      IF(DIST*1.853.LT.1.5) IANS=IANS+64
      TEMPPT=TEMPPT/10. 
C..      SUPPRESS THIS TEST FOR 81
C     IF(TEMPPT.GT.-6. .OR. TEMPPT.LT.-12.) IANS=IANS+128 
C....... DISPLAY ANSWERS, AND SAVE UNTIL RESET  
      CHAN(1)=MOD(IANS,8)+MOD(IANS,64)/8*10+MOD(IANS,512)/64*100
      CHAN(2)=AJWMX/10. 
      CHAN(3)=CPT/10. 
      CHAN(4)=CMAX/10.
      CHAN(5)=WPT/10. 
      CHAN(6)=BPT/10. 
      CHAN(7)=ALENG 
      CHAN(8)=DIST
      CHAN(9)=TPT 
      CHAN(10)=TEMPPT 
C....... RESET MAX ICE POINTER FOR ICE PLUME
      AMXICE=0. 
C..      AND ZERO ARRAY 
      DO 10037 N=1,10 
      AJWA(N)=0.
10037 DPOLA(N)=0. 
      AVDPOL=0. 
      AVJW=0. 
C....... INITIALIZE CLOUD POINTER 
      XDL2=XDL
      YDL2=YDL
C..      SET TIMER
      IELT=120
C..      SET FLAG TO SKIP TEST SECTION UNTIL NEXT REQUEST 
      ITP=1 
10012 CONTINUE
C.. 
C..       
C....... CHECK FOR EVENTS TO TEST NEXT CLOUD  (EVENT 4) 
      IF(IAND(IN(73),10B).EQ.10B) ITP=-1
C....... CHECK FOR EVENT 7 TO STOP TEST AND DISPLAY RESULTS 
      IF(ITP.NE.-1) GO TO 10029 
      IF(IAND(IN(73),100B).NE.100B) GO TO 10029 
      ITP=0 
      KONTR=0 
C....... CHECK FOR INITIALIZATION OF PLOT RELATIVE TO POINTER 
C     IF(IPTRK-1) 10770,10771,10772 
C10772 CALL CLEAR(2)  
C     CALL RLINE
C     GO TO 10770 
C10771 IPTRK=2  
10770 CONTINUE
C....... POINTER TO TEST LOCATION 
10029 CONTINUE
      XDL=XDL+DEX 
      YDL=YDL+DEY 
      RADAL4=ATAN2(XDL,YDL)/CRADEG+180. 
      HOWFR4=SQRT(XDL*XDL+YDL*YDL)
      CHAN(21)=RADAL4 
      CHAN(22)=HOWFR4 
C....... ESTIMATE TIME TO POINTER LOCATION
      IESTM=HOWFR4/(TAS*0.0005399)
      MINS=IESTM/60 
      NSCS=IESTM-MINS*60
      CHAN(33)=(MINS*100+NSCS)*0.01 
C........ CALCULATE VOR-DME OF TARGET LOCATION
      XPTRL=XXS*0.5397-XDL
      YPTRL=YYS*0.5397-YDL
      CHAN(28)=ATAN2(XPTRL,YPTRL)/CRADEG-DECL 
      IF(CHAN(28).LT.0.) CHAN(28)=CHAN(28)+360. 
      CHAN(29)=SQRT(XPTRL**2+YPTRL**2)
C....... ADD TIME SINCE START 
      IESTM=IESTM+NSEED 
      MINS=IESTM/60 
      NSCS=IESTM-MINS*60
      CHAN(27)=(MINS*100+NSCS)*0.01 
C....... POINTER TO MAX RAIN CONCENTRATION SINCE LAST RS EVENT 7  
      IF(ITP.LE.0) GO TO 10038
      KOUNT2=KOUNT2+1 
      IF(KOUNT2.GT.10) KOUNT2=1 
      AVDPOL=AVDPOL+TWODP-DPOLA(KOUNT2) 
      DPOLA(KOUNT2)=TWODP 
      AVJW=AVJW+ALWC-AJWA(KOUNT2) 
      AJWA(KOUNT2)=ALWC 
C....... HIPLEX PROGRAM RESETS ICE POINTER ONLY WITHIN 2 KM OF TARGET.
C..      OMIT THAT TEST NOW.
C..      FOR HAWAII, ALSO OMIT TEST THAT ICE BE ASSOCIATED WITH 0.1G LWC
C        AND USE 2DP CONCENTRATION INSTEAD OF 2DI.
C     IF(AVJW.LT.1.) GO TO 10038
      IF(AVDPOL.LT.AMXICE) GO TO 10038
      AMXICE=AVDPOL 
      XDL2=X5S
      YDL2=Y5S
10038 CONTINUE
      XDL2=XDL2+DEX 
      YDL2=YDL2+DEY 
      RADAL5=ATAN2(XDL2,YDL2)/CRADEG+180. 
      HOWFR5=SQRT(XDL2*XDL2+YDL2*YDL2)
      CHAN(31)=RADAL5 
      CHAN(32)=HOWFR5 
      CHAN(30)=AMXICE/10. 
C....... CLOUD NUMBER 
      CHAN(23)=NCLOUD 
C....... TIME FROM LAST AUTOMATIC-POINTER-SET 
      MINS=NSEED/60 
      NSCS=NSEED-60*MINS
      CHAN(24)=(MINS*100+NSCS)*0.01 
C....... OMIT WARNING LIGHT FOR 17-MIN TIME 
C....... KEEP ELAPSED TIME WARNING LIGHT
C..      (NOW LIGHTS REAR DISPLAY)
      MINS=IELT/60
      NSCS=IELT-60*MINS 
      CHAN(25)=MINS*100+NSCS
C....... HEADING OF TEST PASS:
C     CHAN(12)=SVHDG
C 
C....... STORE SELECT CODES FROM DISPLAY STATIONS 
      IOUT(49)=IN(8)
      IOUT(50)=IN(9)
C....... CALCULATE VOR-DME FROM TRACK USED FOR PLOT:
      PVOR=ATAN2(XXS,YYS)/CRADEG
      IF(PVOR.LT.0.) PVOR=PVOR+360. 
      PDME=SQRT(XXS*XXS+YYS*YYS)/1.853  
      CHAN(92)=PVOR-DECL
      IF(CHAN(92).LT.0.) CHAN=CHAN+360. 
      CHAN(93)=PDME 
C....... CONVERT TO LATITUDE AND LONGITUDE
C     ALONG=105.*60.+57.+11./60.
C     ALONG=6357.18 
C     ALAT=46.*60.+22.+56./60.
C     ALAT=2782.93
C     ALAT=ALAT+YAC/1.853 
C....... CONVERT TO DEG,MIN,SEC 
C     IDEGLT=ALAT/60.   
C     IMINLT=AMOD(ALAT,60.) 
C     ISECLT=(ALAT-IDEGLT*60-IMINLT)*60.
C     FACTR=COS(ALAT/60.*CRADEG)
C     ALONG=ALONG-XAC/(1.853*FACTR) 
C     IDEGLG=ALONG/60.        
C     IMINLG=AMOD(ALONG,60.)
C     ISECLG=(ALONG-IDEGLG*60-IMINLG)*60. 
C     CHAN(110)=(IDEGLG*100.+IMINLG)/100. 
C     CHAN(111)=ISECLG
C     CHAN(112)=(IDEGLT*100.+IMINLT)/100. 
C     CHAN(113)=ISECLT
C....... RESET TIMER IF RS EVENT 8 PRESSED
      IF(IAND(IN(73),200B).NE.200B) GO TO 1081
      NSEED=0 
      IELT=-1 
C..      RESET DISTANCE FROM LAST CLOUD 
      XDN=0.
      YDN=0.
1081  CONTINUE
      NSEED=NSEED+1 
C....... ELAPSED TIME WARNING (LIGHTS TECH WARNING LIGHT) 
      MMM=IAND(IN(7),377B)
      MMM=MOD(MMM,16)+MMM/16*10 
C     IF(IAND(IN(73),1000B).EQ.1000B) IELT=60*MMM 
C     IELT=IELT-1 
C     IF(IELT.NE.0) GO TO 10060 
C     IF(IAND(40000B,IN(74)).EQ.40000B) GO TO 10060 
C     IELT=1
C     IOUT(39)=-1 
10060 CONTINUE
10080 CONTINUE
C..       
C..       
C....... SECTION TO SET SELECT CODES
C....... FRONT DISPLAYS SET BY EVENTS ACCORDING TO HPX1 CRITERIA
      INIT=0
      IF(IAND(IN(73),10B).EQ.10B) INIT=1
      IF(IAND(IN(73),100B).EQ.100B) INIT=2
      IF((IAND(IN(73),400B)+IAND(IN(72),400B)).NE.0) INIT=3 
      IF(INIT.EQ.0) GO TO 480 
      DO 475 N=1,6
      IF(ISELC(N,INIT).NE.0) ICHNO(N,1)=ISELC(N,INIT) 
475   CONTINUE
480   CONTINUE
C     IF(IAND(IN(73),10B).EQ.10B) ICHNO(1,1)=14 
C 
C.....   SET CHANNELS FOR DISPLAY 
C 
      CHAN(15)=VREJ 
      CHAN(16)=TOT
      CHAN(17)=CONC 
      CHAN(18)=ALWC 
      CHAN(34)=ACT*100.              !% OF TIME PROBE "DEAD"
      CHAN(35)=IN(117)
      CHAN(36)=TOT1D
      CHAN(39)=ONEDC
      CHAN(47)=CHAN(63)-CHAN(46)
C     IDW=(HWDIR+5.)/10.
      IDW=(HWDIRI+5.)/10. 
      HWDIR=HWDIRI                     !force old Doppler location to INS value 
      HWMAG=HWMAGI
      CHAN(64)=IDW*100.+HWMAGI  
C     IF(IN(72).GE.0) CHAN(64)=8888 
      CHAN(69)=ACFLOW 
      CHAN(75)=HOUSE(17)
      CHAN(76)=TWODC*SVOL2
      CHAN(77)=TWODC
      CHAN(79)=RHOLA
      CHAN(80)=IUNP(IN(14)) 
      CHAN(81)=TWODI
      CHAN(82)=TWODP*SVOLP
      CHAN(83)=TWODP
      CHAN(95)=TDA
      CHAN(96)=RVAR 
      CHAN(97)=TV-TZERO 
      CHAN(98)=THV  
      CHAN(99)=IN(3)  
C******************************************************************** 
C 
C.... 
C 
C     ISEC=IUNP(IN(10)) 
C     MIN=ISEC/100
      ICAMF=0 
C....... CAMERA CONTROL:
C..          USE ALTERNATING MODE:  FULL SCREEN VIEW OF RADAR OR OUTSIDE. 
C..          PRIORITY:  OUTSIDE UNLESS PILOT EVENT 1 ON OR IN CLOUD, THEN RADAR.
C..          SECOND PRIORITY VIEW STILL IS SHOWN FOR 3 S EACH 15 S, IN
C..          ALTERNATING MODE.
      ICLOUD=ICLOUD+1 
      IF(ALWC.LT..05)ICLOUD=0 
      NOUT=NOUT+1 
      IF(ALWC.GE..05) NOUT=0
C....... DEFAULT - OUTSIDE: 
      IOUT(38)=1B 
      IF(IAND(IN(72),1B).NE.0) IOUT(38)=2B  
      IF(ICLOUD.GT.3.) IOUT(38)=2B
      NPER=NPER+1 
      IF(MOD(NPER,15).GE.12)  IOUT(38)=3B-IOUT(38)
C....... POINTED INTO SUN:  IRIS CLOSED, SPLIT SCREEN 
C     IF(ICAMF.NE.0)IOUT(38)=2B 
C     ICAMOV=ICAMOV+1 
C     IF(IAND(IN(73),40B).EQ.0) ICAMOV=0
C     IF(ICAMOV.GE.9) IOUT(38)=1B 
C....... SPLIT SCREEN IF PILOT EV1 ON. REQUIRE FOR 3 SEC TO AVOID GLITCHES
C     ICAMSP=ICAMSP+1 
C     IF(IAND(IN(72),1B).EQ.0)ICAMSP=0
C     IF(ICAMSP.GE.3) IOUT(38)=IOR(IOUT(38),2B) 
C 
      IOUT(39)=0
      IOUT(40)=IRECT
C........ 
C........ 
C........SCHEDULE AUXILLARY PROGRAMS
C.....
C....    PLOTTING                        (KPLOT)
      IF(IOPTP.NE.1)GO TO 5000
C...   LOOK FOR TECH EVENT 5 TO REQUEST NEW PLOT
      ITFLAG=0
      IF(IAND(IN(74),20B).EQ.20B)ITFLAG=1 
C.... SKIP IF NO PLOTTING REQUESTED   
      IF(ILOAD.NE.0)GO TO 5000
      IF(ITFLAG.EQ.0   .AND.    IPLOT.EQ.0)GO TO 5000 
      IF(ITFLAG.EQ.0)CALL EXEC(9,6HKPLOT )      
      IF(ITFLAG.EQ.1)CALL EXEC(10,6HKPLOT ) 
C 
5000  CONTINUE
C.....
5040  CONTINUE
C.....
C.....
C.....SET UP BUFFER FOR RETURN TO 68000, FOR DISPLAYS 
C 
C.....*** HERE ARE THE VALUES I GOT FROM 68000 ***....... 
C     WRITE(1,291) (IN(KM),KM=1,9)
C291  FORMAT(" IN1-9=",1X,O7,1X,O7,I7,4I7,1X,O7,1X,O7)
C.....*** MY CHANNELS AND VALUES:***....... 
C     WRITE(1,102) ICHNO
C102  FORMAT(1X,"CH#",12I5) 
C.....LOOK FOR REQUESTED CHANGES IN DISPLAYS
      DO 350 IDS=1,2
      IF(IAND(IN(7+IDS),37400B).EQ.37400B) GO TO 350
      NC=IXOR(IN(7+IDS),37400B) 
      NC=IAND(NC,37400B)/400B 
      CC=NC 
      NC=ALOG(CC)/ALOG(2.)+1.1
      MMM=IAND(IN(7+IDS),377B)
      MMM=MOD(MMM,16)+MMM/16*10 
      ICHNO(NC,IDS)=MMM 
C.....*** CHANGE IN CHANNEL NUMBER:***......
C     WRITE(1,103) MMM,NC,IN(8) 
C103  FORMAT(" CHANNEL NO CHANGE, MMM,NC,IN(8)=",2I7,1X,O7) 
C.....CHECK FOR 100S SWITCH 
      IF(IAND(IN(7+IDS),100000B).NE.100000B)
     $   ICHNO(NC,IDS)=ICHNO(NC,IDS)+100
C     WRITE(1,104) ICHNO(NC,IDS)
C104  FORMAT(" CHANGE TO ADD 100S BIT, CHANNEL=",I7)
 350  CONTINUE
      DO 352 K=1,2
      DO 352 I=1,6
      N=ICHNO(I,K)
      IF(N.GT.197)GO TO 352 
      IDSP(I,K)=CHAN(N)*ICHAN(N)
      IDECP(I,K)=0
      IF(ICHAN(N).EQ.10) IDECP(I,K)=4000B 
      IF(ICHAN(N).EQ.100) IDECP(I,K)=10000B 
      IF(ICHAN(N).EQ.1000) IDECP(I,K)=20000B
 352  CONTINUE
C 
C.....RESET FOR SPECIAL DISPLAY OF INPUT BUFFERS
C     100 IN TOP DISPLAY FOR CHANNELS 1-199 
C     101 IN TOP DISPLAY FOR CHANNELS 200-399 
C     102 IN TOP DISPLAY FOR CHANNELS 400-599 
      DO 360 L=1,2
      NN=0
      IF(ICHNO(1,L).EQ.100) GO TO 353 
      IF(ICHNO(1,L).EQ.101) GO TO 354 
      IF(ICHNO(1,L).EQ.102) 357,355 
 354  NN=200
      GO TO 353 
 357  NN=400
 353  DO 356 I=2,6
      N=NN+ICHNO(I,L) 
      IDSP(I,L)=IN(N) 
C     IF(IN(N).GT.32767) IDSP(I,L)=32767
      IDECP(I,L)=0
 356  CONTINUE
 355  CONTINUE
 360  CONTINUE
C.....CHANNEL 199 IN TOP, TECH STATION, IS FLAG TO DISPLAY BUFFERS....
C     IF(ICHNO(1,2).NE.199) GO TO 375 
C     DO 376 I=1,328
C     WRITE(1,377) I,IN(I),IN(I)
377   FORMAT(1X,I4," I=",I7,",O=",O7) 
C376  CONTINUE
C     WRITE(1,378) (J,IOUT(J),IOUT(J),J=1,50) 
378   FORMAT(" OUTPUT ",I4," I=",I7,",O=",O7) 
C375  CONTINUE
C     IOUT(37)=TAS*204./100.
      IOUT(37)=TAS*200./100.         ! ADJUST FOR HAWAII - 1-2% TOO HIGH  
      IF(IOUT(37).GT.250) IOUT(37)=250         !CEILING AT 125 M/S
C******************************************************************** 
C 
C                     ALERT SECTION 
C 
C*********************************************************************
C.....
C.....
C....... ALERT DISPLAY MODE.  FLASHES ALTERNATELY THE ALERT CODE
C....... TO COCKPIT OR SYSTEM OPERATOR AS APPROPRIATE 
C.......
C....... ALTITUDE #1 OVEN TEMPERATURE 
C.......    SET IALERT 13TH BIT IF ALT#1 OVEN NOT RIGHT 
      IF((TOVEN-52.0).GT.1.)IALERT=IOR(IALERT,10000B) 
C......  APN 159 RADAR ALTIMETER FAIL FLAG      
C......    SET IALERT 11TH BIT IF 159 ALTIMETER FAIL IF POWER ON  
      ION=IAND(IN(87),200B) 
      IF(ION.EQ.0B   .AND.
     1  IAND(IN(87),100B).EQ.100B)IALERT=IOR(IALERT,2000B)  
C....... SET IALERT 9TH BIT IF OFF
      IF(ION.NE.0) IALERT=IOR(IALERT,400B)
C.....   INERTIAL NAV SYSTEM DISCRETES
C.....      SET IALERT 12TH BIT IF INS DISCRETES ARE SET IF POWERED ON
      ION=IAND(IN(87),40B)
      IF(ION.EQ.0B .AND.
     1  IAND(IN(87),37B).NE.0)IALERT=IOR(IALERT,4000B)  
C.....   CONTROL DRAWER TEMP > 95 F 
C.......     SET 16TH BIT 
      IF(CHAN(75).GE.95) IALERT=IOR(IALERT,100000B) 
C....... JW OFF (LARGE OR NEGATIVE VALUE, OR ZERO)
      IF(CHAN(53).LE.0. .OR. CHAN(53).GT.3.)  IALERT=IOR(IALERT,40000B) 
C....... UW KING PROBE OFF OR NG
      IF(CHAN(193).LT.1. .OR. CHAN(193).GT.100.)
     $   IALERT=IOR(IALERT,1000B) 
C....... FSSP RANGE NE 0 OR 2D RATE NE 3 - ALERT CODE 8 
      ITEST=IUNP(IN(11))
      IF(MOD(ITEST,1000)/100.NE.0) IALERT=IOR(IALERT,200B)
      ITEST2=IUNP(IN(19)) 
      IF(ITEST2/1000.NE.3) IALERT=IOR(IALERT,200B)
C....... DATA RATE NE 4 OR 2D CLOCK SOURCE NOT AUTOMATIC
      ITEST=MOD(ITEST,100)-8
      IF(MOD(ITEST,10).NE.4) IALERT=IOR(IALERT,20000B)
      IF(MOD(ITEST2,1000)/100.NE.2) IALERT=IOR(IALERT,20000B) 
C....... 2D END ELEMENTS LOW OR VOLTAGES BAD - BIT 4
      IBAD=0
      DO 4904 IBD=1,4 
      IF(IUNP(IN(19+IBD)).LT.40) IBAD=1 
4904  CONTINUE
      IF(IUNP(IN(24)).LT.135) IBAD=1
      IF(IUNP(IN(25)).LT.135) IBAD=1
      IF(IUNP(IN(29)).LT.135) IBAD=1
      IF(IUNP(IN(26)).LT.450) IBAD=1
      IF(IUNP(IN(27)).LT.450) IBAD=1
      IF(IBAD.EQ.1) IALERT=IOR(IALERT,10B)
C....... TEST PATTERNS FAIL - BIT 2 
      IF(IN(1).NE.177777B .OR. IN(2).NE.0) IALERT=IALERT+2
C.......  
C.....   REVERSE FLOW NOT EQUAL TO ROSEMENT   TEMPERATURE 
C.....       SET 6TH BIT
      IF(ABS(TR-TROSE).GT.1.)IALERT=IOR(IALERT,40B) 
C.....
C.....   DEW POINT GREATER THAN TEMPERATURE 
C.....       SET  5TH BIT 
      IF((TDP-TR).GT.1.)IALERT=IOR(IALERT,20B)
C.....
C.....
C.....    ALT#2 NE PALT FROM ALT#1
C.....        SET 3RD BIT 
      IF(ABS(ZFT-ALT2).GT.30.)IALERT=IOR(IALERT,4B) 
      IMOD2=3-IMOD2 
C....... CHECK TECH RESET BUTTON TO TOGGLE ALERT BITS 
C....... 100 IN THUMBWHEEL WILL RESET ALL BITS TO ACTIVE STATE
C....... ANY OTHER NUMBER (0-15) IN THUMBWHEEL TOGGLES THAT BIT 
C.......     SET BIT NUMBER (0-15) INTO THUMBWHEEL AND PRESS RESET
C.......        READS THUMBWHEEL WHEN RESET BUTTON IS PRESSED 
C.......      RESET BUTTON IS BIT 14, IN(9) TECH DISPLAY
      IF(IAND(IN(9),40000B).NE.0)GOTO 2333  
C.......       MASK LOWER 8 BITS      (THUMBWHEEL SETTING)
      MMM=IAND(IN(9),377B)
C.......        READ THUMBWHEEL SETTING 
      MMM=MOD(MMM,16)+MMM/16*10 
      IF(MMM.GT.16)GOTO 2333
C.......        CHECK 100'S SWITCH
      I100=IAND(IN(9),100000B)  
      IF(I100.NE.0)GOTO 2331
C.....ENABLE MASK 
      IF(MMM.NE.0)GOTO 2330     
C.....   ENABLE ALL  BITS 
      IAMASK=177777B
      GOTO 2333 
2330  IAMASK=IOR(IAMASK,2**(MMM-1)) 
      GOTO 2333 
C.....DISABLE MASK
2331  IF(MMM.EQ.0)GOTO 2332 
      IBMASK=IXOR(177777B,2**(MMM-1)) 
      IAMASK=IAND(IAMASK,IBMASK)
      GOTO 2333 
2332  IAMASK=0B 
2333  CONTINUE
      JALERT=IAND(IALERT,IAMASK)
      IF(JALERT.NE.0) THEN
C.....SHIFT UNTIL LEFT MOST SET BIT IS FOUND AND ANNOUNCE 
         DO 2335 JKI=16,1,-1  
         IF(IAND(JALERT,100000B).EQ.100000B)GOTO 2337 
         JALERT=ISHFT(JALERT,1) 
2335     CONTINUE 
 2337    CHAN(105)=JKI
         IFLASH=-1-IFLASH   
         IOUT(39)=IFLASH
      ENDIF 
C.. 
C***********************************************************************
C 
C               END OF ALERT SECTION
C 
C***********************************************************************
C     WRITE(1,105) (ICHNO(MJ,2),IDSP(MJ,2),MJ=1,6)
C105  FORMAT(" CHANNEL INFO SENT BACK TO 68000:",/,(1X,I7,I7))
      GOTO 1
      END 
      FUNCTION DEW(TFP) 
C SHOULD ONLY ENTER FOR TFP LESS THAN 0 
      DIMENSION T(47) 
      DATA T/0.002,1.133,2.265,3.392,4.516,5.640,6.760,7.883,9.000, 
     $  10.114,11.226,12.335,13.443,14.550,15.654,16.757,17.855,
     $  18.961,20.056,21.151,22.238,23.331,24.420,25.506,26.611,
     $  27.673,28.752,29.831,30.907,31.980,33.054,34.124,35.194,
     $  36.261,37.324,38.387,39.452,40.511,41.565,42.625,43.671,
     $  44.731,45.775,46.820,47.865,48.909,49.949/
C THESE VALUES ARE FROM SMITHSONIAN TABLES.  ROUTINE USES INTERPOLATION 
C BETWEEN THESE VALUES. 
      IF(TFP.GT.0.) GO TO 9 
      IF(TFP.LE.-46.) GO TO 8 
      J=-TFP
      I=J+1 
      DEW=-T(I)+(TFP+J)*(T(I+1)-T(I)) 
      RETURN
9     DEW=-999. 
      RETURN
8     DEW=-49.949+1.0436*(TFP+46.)
      RETURN
      END 
      FUNCTION VAPOR(TFP) 
C INPUT IS IN DEGREES C.  IF GT 0, ASSUMED TO BE DEW POINT.  IF 
C LESS THAN 0, ASSUMED TO BE FROST POINT. 
C ROUTINE CODES GOFF-GRATCH FORMULA 
      T=273.15+TFP
C THIS IS WATER SATURATION VAPOR PRESSURE 
      E=-7.90298*(373.16/T-1.)+5.02808*ALOGT(373.16/T)
     $  -1.3816E-7*(10.**(11.344*(1.-T/373.16))-1.) 
     $  +8.1328E-3*(10.**(3.49149*(1.-373.16/T))-1.)
      VAPOR=1013.246*10.**E 
      RETURN
      END 
      END$
