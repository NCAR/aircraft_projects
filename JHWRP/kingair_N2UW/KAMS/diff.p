1,2c1,2
<       PROGRAM KAMS
< c.......(),&dOHAWAII VERSION 1<851112.1026>   
---
> FTN77 
>       PROGRAM KAMSH (),&dOHAWAII VERSION HR<851229.1026>   
410c410
< C                 2.  CHANGED ARCHIVING TO SAVE VREJ = FRACTION ACCEPTED, 
---
> C....... FORMATS FOR HIGH-RATE DATA, HAWAII:  RECORD TYPES 3-10 
411a412,422
> C   WORD     VALUE       #3     #4    #5    #6    #7    #8    #9    #10 
> C    1-2       1        DATE   DATE  DATE  DATE  DATE  DATE  DATE  DATE 
> C    3-4       2        TIME   TIME  TIME  TIME  TIME  TIME  TIME  TIME 
> C   5-24      3-12     HWDIR   RHOLA CLWC NSTROB NSPEC ALPHA CLWCP not used 
> C  25-44     13-22     HWMAG     "     "     "     "    BETA   "    "   " 
> C  45-64     23-32       WW      "     "  "/SV,F   "     G     "
> C  65-84     33-42      TAS      "     "   FLWC    "   PITCH   "
> C  85-104    43-52      PMB      "     "  NSPEC    "    ROLL   "
> C 105-124    53-62     TROSE    TDP   WC    "      "   FBYSV  TRF 
> C 125-127               --       --   --    --     --    --    -- 
> C   128                  3       4     5     6     7     8     9    10
412a424,442
> C.......  The following are archived as 10 consecutive floating-point words,
> C         as 10 Hz measurements:
> C              HWDIR, HWMAG, WW, TAS, PMB, TROSE, TDP, WC, FLWC, G, PITCH,
> C              ROLL, ALPHA, BETA, TRF 
> C.......  The following are archived as 50 consecutive floating-point words,
> C         as 50 Hz measurements:
> C              RHOLA, CLWC, CLWCP 
> C.......  The following are archived as 50 integer values for each 0.02 s of
> C         FSSP total strobe count:
> C               NSTROB
> C.......  The FSSP spectra are archived in NSPEC (15,10), as number of
> C         droplets counted per 0.1 s interval.  Multiply by FBYSV in #8 to get
> C         to droplet concentration.  Alternately, multiply by FRACC (wd 32),
> C         divide by SVOL (wd 31), multiply by 10 (for 0.1 s), to get number 
> C         per cm^3 per channel. 
> C         NSPEC(16,I) is 0.1 s total strobe count.
> C 
> C 
> C 
416d445
<       implicit integer*2 (I-N)
425,429c454,455
< c     CHARACTER NAME*32,DIRPATH*9,IFLNAM*6
<       CHARACTER*15 NAME
<       character*9 DIRPATH
<       character*6 IFLNAM
<       character*2 idrwfg
---
> C     CHARACTER NAME*32,DIRPATH*9,IFLNAM*6
>       CHARACTER NAME*32,DIRPATH*4,IFLNAM*6
531,534c557,561
<       DATA DIRPATH/'./ARKIVE/'/
< c     DATA MESSGA/2H *,2HAM,2HS*,2H E,2HNT,2HER,2H D,2HAT,2HA ,2HFI,
< c    1            2HLE,2H N,2HAM,2HE /
< c     DATA MSG/2HGL,2HIT,2HCH,2H  / 
---
> C     DATA DIRPATH/'/ARCHIVE/'/,IFLNAM(1:)/' '/ 
>       DATA DIRPATH/'/SP/'/,IFLNAM(1:)/' '/  
>       DATA MESSGA/2H *,2HAM,2HS*,2H E,2HNT,2HER,2H D,2HAT,2HA ,2HFI,
>      1            2HLE,2H N,2HAM,2HE /
>       DATA MSG/2HGL,2HIT,2HCH,2H  / 
536,538c563,565
< c     DATA MSG1/2H01/,MSG2/2H02/
< c     DATA MESSG /2H *,2HAM,2HS*,2H F,2HMP,2H E,2HRR,2H  ,2H  ,2H  ,
< c    *            2H T,2HRA,2HP ,2H  ,2H F,2HIL,2HE ,2H  ,2H  ,2H  /
---
>       DATA MSG1/2H01/,MSG2/2H02/
>       DATA MESSG /2H *,2HAM,2HS*,2H F,2HMP,2H E,2HRR,2H  ,2H  ,2H  ,
>      *            2H T,2HRA,2HP ,2H  ,2H F,2HIL,2HE ,2H  ,2H  ,2H  /
540c567
< C....... FORMAT CODE = 60 FOR masscomp version
---
> C....... FORMAT CODE = 50 FOR 1982 JAWS PROJECT 
545,551c572,579
< c     CALL RMPAR (IPRAM)
< c     CALL FPARM(IFLNAM)
< c     CALL LIBER(1) 
< c     IF(IPRAM(3).EQ.0)IDRW2D=0 
< c     LU=LOGLU(I) 
<         lu=0
< c     WRITE(6,5559) 
---
>       CALL RMPAR (IPRAM)
>       CALL FPARM(IFLNAM)
>       CALL LIBER(1) 
>       IF(IPRAM(3).EQ.0)IDRW2D=0 
>       LU=LOGLU(I) 
> C.....IF FILE NAME SPECIFIED, DEFAULT TO DISC AND TWOD IMAGES 
>       IF(IFLNAM(1:) .EQ. ' ')THEN 
>       WRITE(4,5559) 
553c581
< c     READ(5,5558) IDRWFG 
---
>       READ(5,5558) IDRWFG 
555,556c583,585
< c     IF(IDRWFG.EQ.'n ' .or. idrwfg.eq.'N ' )IDRW2D=0
< c     write(0,'(" name of data file (6 char):"$)')
---
>       IF(IDRWFG.EQ.2HN )IDRW2D=0
> C..........IF DATA FILE NAME WAS NOT SPECIFIED, REQUEST IT. 
>       WRITE(4,1234)(MESSGA(KK),KK=1,14) 
558,560c587,589
< c     READ(5,'(A6)') IFLNAM 
< c     CALL FMPBUILDPATH(NAME,DIRPATH,IFLNAM,0,0,0,1,ISIZE,0,0)
< c     name=dirpath//iflnam
---
>       READ(5,'(A6)') IFLNAM 
>       ENDIF 
>       CALL FMPBUILDPATH(NAME,DIRPATH,IFLNAM,0,0,0,1,ISIZE,0,0)
565c594
< c     ITRAP = 2HCR
---
>       ITRAP = 2HCR
567c596
< c     CALL OUT(IDCB,IERR,NAME,ISIZE,1,0,11,999,VALUE,NMFL)  
---
>       CALL OUT(IDCB,IERR,NAME,ISIZE,1,0,11,999,VALUE)   
569c598
< c     IF (IERR .LT. 0) GO TO 900
---
>       IF (IERR .LT. 0) GO TO 900
580,583c609,612
< c     ITRAP = 2HWR
<       DO 20 I=21,43 
<  20   PVALUE(I)=0.
< c     CALL VMOV(0.,0,PVALUE(21),1,23) 
---
>       ITRAP = 2HWR
> C     DO 20 I=21,43 
> C20   PVALUE(I)=0.
>       CALL VMOV(0.,0,PVALUE(21),1,23) 
587a617,628
> C 
> C....... select time intervals needed           
> C 
>       TIMER=IHR*10000.+IMIN*100.+ISEC 
>       IF(TIMER.GT.ENDTM) THEN 
>           WRITE(4,5301) 
> 5301      FORMAT(" NEXT TIME INTERVAL START,STOP (HHMMSS,HHMMSS):_")
> 5302      FORMAT(F6.0,1X,F6.0)
>           READ(5,5302) STARTM,ENDTM 
>           IF(ENDTM.LE.0.) GOTO 800
>           ENDIF 
>       IF(TIMER.LT.STARTM) GOTO 100
599c640
<       CALL KCALC
---
>       CALL KCALC(IDCB,NAME) 
608c649
<       VALUE(1)=10000.*IYR+100*IMO+IDY
---
>       VALUE=10000.*IYR+100*IMO+IDY
617,620c658,660
<       IF(KVALUE(1).NE.0)IVALUE(128)=100*(NFMT+1) 
< c902   CALL OUT(IDCB,IERR,NAME,ISIZE,1,0,11,0,VALUE,NMFL)  
< 902   continue
< 903   IF(IAND(INSEVT,o'100').EQ.o'100')GO TO 100
---
>       IF(KVALUE.NE.0)IVALUE(128)=100*(NFMT+1) 
> 902   CALL OUT(IDCB,IERR,NAME,ISIZE,1,0,11,0,VALUE)   
> 903   IF(IAND(INSEVT,100B).EQ.100B)GO TO 100
629,630c669
< c906   CALL OUT(IDCB,IERR,NAME,ISIZE,1,0,11,0,AVALUE,NMFL)   
< 906   continue
---
> 906   CALL OUT(IDCB,IERR,NAME,ISIZE,1,0,11,0,AVALUE)    
635c674
<       IPROB=IAND(IBUF(2),1)+1
---
>       IPROB=IAND(IBUF(2),1B)+1
642,643c681
< c904   CALL OUT(IDCB,IERR,NAME,ISIZE,1,0,11,0,PVALUE,NMFL)   
< 904   continue
---
> 904   CALL OUT(IDCB,IERR,NAME,ISIZE,1,0,11,0,PVALUE)    
647,657c685,693
< c 800 ITRAP = 2HCL
< 800   continue
< c     CALL OUT(IDCB,IERR,NAME,ISIZE,1,0,11,-999,VALUE,NMFL)   
< c     IERR=FMPPOSITION(IDCB,IERR,RECORD,POSITION) 
< c     IERR=FMPCLOSE(IDCB,IERR)
< c     BLOCKS=RECORD+1 
< c     TYPE=FMPOPEN(IDCB,IERR,NAME,'RWOXQ',0)
< c     IERR=FMPTRUNCATE(IDCB,IERR,BLOCKS)
< c     IERR=FMPCLOSE(IDCB,IERR)
< c     IF (IERR .GE. 0) STOP 
<       stop
---
>   800 ITRAP = 2HCL
>       CALL OUT(IDCB,IERR,NAME,ISIZE,1,0,11,-999,VALUE)    
>       IERR=FMPPOSITION(IDCB,IERR,RECORD,POSITION) 
>       IERR=FMPCLOSE(IDCB,IERR)
>       BLOCKS=RECORD+1 
>       TYPE=FMPOPEN(IDCB,IERR,NAME,'RWOXQ',0)
>       IERR=FMPTRUNCATE(IDCB,IERR,BLOCKS)
>       IERR=FMPCLOSE(IDCB,IERR)
>       IF (IERR .GE. 0) STOP 
660c696
<   900 WRITE(6,901) IERR 
---
>   900 WRITE(4,901) IERR 
662c698
< c     IERR=FMPCLOSE(IDCB,IERR)
---
>       IERR=FMPCLOSE(IDCB,IERR)
664a701
>       END$
