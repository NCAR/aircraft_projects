      SUBROUTINE KCALC
c........,&dOHAWAII VERSION 1<850812.1738>       
      implicit integer*2 (I-N)
      COMMON IBUF(2050),NWD,IWD,IYR,IMO,IDY,IHR,IMIN,ISEC,
     A       MSEC, IRNGA, IRNGB, IRATE, IPROBE, 
     A       IAOVLD, IBOVLD, IX, IY, IA, IEDGE, JEDGE, NGAP,ITMWRD(2),
     A       I2DDP, IERR, ISPACE, 
     B       DECL, ISLOW, NREC, NFILE, LU,
     B       VALUE(64), PVALUE(64), IPRAM(5),AVALUE(64),
     $       JTMWRD(684)
C 
C....... these variables are for INS position calculations
C 
      DIMENSION ALTN(10),OFFV(10)    !altitudes and angle corrections, VORTACs
      DIMENSION VLAT(10),VLON(10)    !latitude and longitude of VORTACs 
      DIMENSION XR(10),YR(10),IFREQ(10)        !rel. psns wrt HILO, & freqs 
      DIMENSION XBACK(6),YBACK(6)              !for pointer calculations
      DIMENSION FLAGX(3),FLAGR(3)              !used for Lagr. interp.
C....... arrays of raw FSSP and 1DC counts - see equivalences 
      DIMENSION IASP(150), IONED(150) 
C....... for FSSP and 1D calculations 
      DIMENSION FF(15,4),SIZ(4) 
      DIMENSION FF2(15) 
      DIMENSION JDROP(10) 
      DIMENSION FF1(15)              !used in LWC calculations      
      DIMENSION BINSIZ(4)            !nominal bin sizes, FSSP 
C....... arrays for Cerni size corrections, FSSP
      DIMENSION C0(2,16),C1(2,16),C2(2,16)
C....... replace with single array and airspeed formula (RAF probe) 
      DIMENSION C3(16),CTAS(4)
C....... for accelerometer (must save last counts, two different outputs) 
      DIMENSION CSVA(2) 
C....... for 10-Hz gust components, attitude, etc.
      DIMENSION DPA(10),DPB(10),BOTTOM(10),DPR(10)
      DIMENSION ALPHAA(10),BETAA(10),GA(10),PITCHA(10),PMBA(10),
     1 WWA(10),TASA(10),TRFA(10),AIASA(10),PMB2A(10)    
C....... arrays for floating-pt analog channel 10-Hz values 
      DIMENSION COUNT(10,3) 
C....... output arrays for archive files (integer, type 0 and 11) 
      DIMENSION IVALUE(128),KVALUE(128) 
C....... section of input array containing analog-channel counts - see equiv's
      DIMENSION IALOG(31,10)  
C....... inertial data
      DIMENSION INS(110),VXI(10),VYI(10),WAI(5),THI(5)  
      DIMENSION AINS(55)
      INTEGER*4 AINSI(55) 
C....... note:  AINS are floating, AINSI are 23-bit integers, INS are 16-bit
      DIMENSION KVX(10),KVY(10) 
      DIMENSION KROLL(10),KPITCH(10),KAZ(10),KVZ(10)
      DIMENSION ROLLI(10),PITCHI(10),AZI(10),VZI(10),WPI(10)
C 
C....... equivalence block (see KAMSM for additional description) 
C 
      EQUIVALENCE (INS(1),KVX,AINS,AINSI,IBUF(907)) 
     $           ,(INS(21),KVY) 
     $           ,(INS(41),KROLL) 
     $           ,(INS(51),KPITCH)
     $           ,(INS(61),KAZ) 
     $           ,(INS(71),KVZ) 
     $           ,(INS(81),WAI) 
     $           ,(INS(91),THI)   
     $           ,(INS(101),ALATI)    
     $           ,(INS(103),ALONI)  
     $           ,(INS(105),TKI  )  
     $           ,(INS(107),GSI  )  
     $           ,(INS(109),KSTAT)  
     $           ,(INS(110),KSYNC)  
C....... the following equivalences are only to save space. 
      EQUIVALENCE (IASP,IBUF(1101)),(IONED,IBUF(1251))
      EQUIVALENCE (IPEVNT,IBUF(890)), (IFEVNT,IBUF(894))
C...   INS DISCRETE WORD ADDED 1/82 (INSEVT)
      EQUIVALENCE (ICEVNT,IBUF(891)), (ITEVNT,IBUF(892)), 
     $   (ITWEVT,IBUF(893)) ,(INSEVT,IBUF(905)) 
c....... following commented; originally, just to save space
c     EQUIVALENCE (ALPHAA,IBUF(1600)), (BETAA,IBUF(1620)),
c    $  (GA,IBUF(1640)), (PITCHA,IBUF(1660)), (ROLLA,IBUF(1680)), 
c    $  (WWA,IBUF(1700)), (TASA,IBUF(1720)), (TRFA,IBUF(1740)), 
c    $  (AIASA,IBUF(1760)),(PMBA,IBUF(1780)),(PMB2A,IBUF(1800)) 
c     EQUIVALENCE (COUNT,IBUF(1820))
C....... these are the output variables to the archive file 
      EQUIVALENCE   (VALUE,IVALUE)
C 
C############# ARCHIVE EQUIVALENCE BLOCK ################ 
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
C 
C....... type-11 archive file (INS):  AVALUE, KVALUE
      EQUIVALENCE (AVALUE,KVALUE) 
      EQUIVALENCE   (AVALUE(3),APMB),           (AVALUE(41),ATAS),
     $              (AVALUE(4),AROC),          (AVALUE(42),BHWDIR), 
     $              (AVALUE(5),AAIAS),        (AVALUE(43),BHWMAG),
     $              (AVALUE(6),WCUNC),            (AVALUE(44),AHWDIR),
     $              (AVALUE(7),BRALT2),           (AVALUE(45),AHWMAG),
     $              (AVALUE(8),BTHI), 
     $              (AVALUE(9),AHEAD),
     $              (AVALUE(10),WK2), 
     $              (AVALUE(11),TW1), 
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
     $              (AVALUE(34),TW2), 
     $              (AVALUE(35),BWW), 
     $              (AVALUE(36),AWW), 
     $              (AVALUE(37),PITCHC),
     $              (AVALUE(38),A1 ), 
     $              (AVALUE(39),B1 ), 
     $              (AVALUE(40),ATOVEN) 
C 
C################# END ARCHIVE EQUIVALENCE BLOCK ################ 
C 
C....... location in input buffer containing digital DME output 
      EQUIVALENCE (IBUF(903),IDME)  
C....... location in input buffer containing analog counts
      EQUIVALENCE (IBUF(340),IALOG)   
      LOGICAL START 
      DATA START/.TRUE./
C....... values for Nu-Re relationship in CSIRO-King probe dry air term 
      DATA AA1,BB1/.407,.515/                  ! UW King probe - July 1985
      DATA AA2,BB2/.087,.704/                  ! PMS King probe 
C....... Station altitude for Hilo (altitude at take-off) 
      DATA ZTRUE/11.3/               !meters
C....... data for position calculations:
C.......   - station frequencies (Hilo, Kona, Upola pt, Kamuela)
      DATA IFREQ/11690,11570,11230,11330,6*0/  !ITO,KOA,???,MUE 
C....... coordinates of stations wrt Hilo (added in using VOR/DME coords):
      DATA XR/0.,-105.9,-87.01,-68.5,6*0./
      DATA YR/0.,-7.44,32.75,53.07,6*0./
      DATA VLAT/19.725,19.658,20.203,20.02,6*0./
      DATA VLON/-155.013,-156.028,-155.847,-155.67,6*0./ !last not precise
      DATA ALTN/11.3,0.,814.,0.,6*0./         !chk 2,4
C....... conversion from deg. latitude to km
      DATA CKMDEG/111.19/ 
C....... lat/long of chosen reference point:
      DATA RLAT,RLON/19.725,-155.013/          !ITO=Hilo VORTAC 
C....... airspeed correction factor 
      DATA CAIAS/1.000/ 
C....... used to get differences in accelerometer counts (2 outputs)
      DATA IACCL/1/,CSVA/2*0./
C....... FSSP size bins as per Cerni (1982):
      DATA C0/2.035,  2.155,  4.903,  3.796,  7.169,  5.511,
     *        10.01,  7.492,  12.43,  9.273,  14.84,  10.99,
     *        18.22,  12.71,  20.77,  14.17,  24.45,  16.18,  
     *        27.93,  18.37,  31.50,  19.92,  35.08,  21.78,
     *        38.36,  23.73,  41.11,  26.94,  44.59,  28.99,    
     *        46.59,  31.21/    
      DATA C1/-.005578,-.007686,-.020260,-.017650,-.026180,-.023330,  
     *        -.04270, -.03529,-.04838, -.04725,-.05407, -.05466,     
     *        -.06431,-.06206,-.06544,-.06319,-.07569,-.07059,
     *        -.08593,-.08255,-.09618,-.08539,-.10810,-.08652,  
     *        -.1184, -.08765,  -.1195,  -.1104,  -.1315,  -.1116,  
     *        -.1280,  -.1190/    
      DATA C2/.5033E-4,.6536E-4,1.824E-4,1.569E-4,2.549E-4,2.222E-4,  
     *3.758E-4, 3.137E-4, 4.412E-4, 4.052E-4, 5.065E-4, 4.673E-4, 
     *6.013E-4, 5.294E-4, 6.373E-4, 5.654E-4, 7.320E-4, 6.275E-4,   
     *8.268E-4, 7.190E-4, 9.216E-4, 7.516E-4, 1.013E-3, 7.876E-4,   
     *1.108E-3, 8.235E-4, 1.144E-3, 9.706E-4, 1.235E-3, 1.007E-3,     
     *1.242E-3, 1.069E-3/     
      DATA C3/1.2, 2.9, 4.8, 8.3, 11.5, 13.4, 15.3, 18.9, 22.2, 25.9, 
     $     29.4, 33.1, 36.5, 38.5, 42.5, 44.9/
      DATA CTAS/0.901, .548E-2, -.692E-4, .169E-6/
      DATA DELT/0.1/
      DATA PI/3.141593/ 
C....... path length for Lyman-alpha (not used, this processing; use cal) 
      DATA PATH/.5333/
C....... some Lyman-alpha flags, etc.;  not used, this processing 
      DATA OFFS/0./ 
      DATA KLL,IIFLAG,INCLD/3*0/
      DATA JNCLD/0/ 
C 
C....... initialization for pitch error correction scheme, gyro 
C..      (not currently used) 
      DATA GSX2/0./,SGSX2/0./,TILT/0./,PITCHE/0./,ROLLE/0./ 
      DATA AMASS/12500./,AMASS0/12500./        !takeoff weight
      DATA PRATE/8./,QRATE/8./       !roll and pitch erection rates, Humphrey gyro
C....... these are superceded, range 0 and 1, by Cerni bin sizes
      DATA SIZ/1.5E-4,1.0E-4,0.5E-4,0.25E-4/   !nominal FSSP bin sizes
      DATA IFRS/0/
C 
C....... sample volume factors for 1DC as function of size
C..      (need to change for 260X probe)
C     DATA FF1/.024,.225,.692,1.313,1.944,2.643,3.386,4.147,4.898,
C    $   5.616,6.272,6.842,7.300,6.588,5.856/ 
      DATA FF1/0.059,0.456,1.354,2.571,3.868,5.390,7.117,9.055,11.290,
     $  13.610,15.945,18.529,21.255,24.096,27.036/
      DATA BINSIZ/3.,2.,1.,0.5/ 
      DATA FIRST/0./
C 
C 
C------------------------------------------------------------------------ 
C 
C                            CONSTANTS USED 
C 
C-------------------------------------------------------------------------
C 
      DATA R/8.31441E7/              !universal gas constant
      DATA AMDRY/28.9644/            !molecular weight of dry air 
C     CPBYMA=0.240*4.184E7
      DATA CPBYMA/1.00416E7/         !specific heat, dry air, erg/(g K) 
C     CP=CPBYMA*AMDRY 
      DATA CP/2.90849E8/             !specific heat at const pressure, per mole 
      DATA RBYCP/2.85867E-1/         !R/CP
      DATA TSTP/288.15/              !ref temp, ICAO standard atmosphere
      DATA PSTP/1013.250/            !ref pressure, "  " "
      DATA TZERO/273.15/             !conversion, Celsius to Kelvin scales
      DATA ALFRM/0.972/              !Rosemount temperature recovery factor 
      DATA ALFRF/0.6425/             !reverse flow temp. recovery factor
      DATA OFFMH/1.12/               !correction factor for magnetic heading
      DATA OFFTH/0.00/               !correction factor for INS heading 
      DATA CIAS/1.000/               !"fudge" for TAS 
      DATA AMWATR/18.0153/           !molecular weight of water 
      DATA RMWDAW/1.60777/           !ratio of molec wts, dry air to water
      DATA ALHV/2.49910E10/          !latent heat of vap., per g, at 0C 
      DATA ALHVCP/2.48875E3/         !ratio, latent heat of vap to Cp 
C....... conversion factors 
      DATA CMBPSI/68.9476/           !pressure from mb to psi 
      DATA CMBING/33.8639/           !pressure from mb to inches mercury
      DATA CRADEG/1.74533E-2/        !from radians to degrees 
      DATA CKTCMS/1.94254E-2/        !from kts to cm/s
      DATA CKMNMI/1.853248/          !from km to n mi 
      DATA CMSKTS/.514444/           !from m/s to kts 
      DATA CMSFPM/.00508/            !from m/s to ft/min
C....... constants for vertical wind calc, from Humphrey gyro, old way
      DATA VERT2/0.088/,VERT3/0.00/,VERT4/-.140/
C THE FOLLOWING COMMENTED.  BARO LOOP NOW DONE DIFFERENTLY. 
C     DATA VERC1/0.31415927/,VERC2/0.03289866/,VERC3/0.00114838/
      DATA BOOM/6.0/
C....... initialization for CSIRO-King liquid water probes
      DATA TBOIL/373.15/             !assumed boiling point 
C....... time constants for FSSP (transit, slow reset, fast reset)
      DATA TAU1/1.41E-6/, TAU2/5.8E-6/, TAU3/1.8E-6/
      DATA XL1/3.8/,XL2/4.2/                   ! lengths of King probe elements 
      DATA D1/.20/,D2/.18/                     ! diameters  "  "
C 
C-----------------------------------------------------------------------
C 
C                          END OF CONSTANTS.
C 
C-----------------------------------------------------------------------
C 
C....... statement function to change binary-coded-decimal to integer 
C     IUNP(J)=MOD(J,16)+MOD(J,256)/16*10+MOD(J,4096)/256*100+J/4096*1000
C....... this version is better, because it keeps most significant bit
      IUNP(J)=IAND(J,o'70000')/o'10000'*1000+IAND(J,o'7400')/o'400'*100 
     $   +IAND(J,o'360')/o'20'*10+IAND(J,o'17')
     $   +IAND(J,o'100000')/o'100000'*8000
C 
C 
C....... START OF EXECUTABLE CODE ........................................... 
C....... initialization 
      IF (START) THEN 
          START = .FALSE. 
          TWIRE1=403. 
          TWIRE2=443. 
          TWO31=2.1474836E9              !2**31 
          TWO13=8192                     !2**13     
          IRALTL=IALOG(30,1)             !initial radar altimeter reading 
          DATE=IYR*10000.+IMO*100+IDY 
C 
          DO 54 I=1,4          !liquid water content per cloud droplet
          SS=SIZ(I)*1.5        !nominal sizes 
          IF(I.EQ.1) SS=SS-0.5E-4 
          DO 54 J=1,15
          FF(J,I)=4./3.*3.141593*SS**3
          SS=SS+SIZ(I)
 54       CONTINUE
          SS1=5.00E-4 
          DO 55 J=1,15
          FF2(J)=4./3.*3.141593*SS1**3/FF1(J) 
55        SS1=SS1+5.00E-4 
          FF2(12)=(FF2(12)+FF2(13))/2.
          FF2(13)=(FF2(14)+FF2(15))/2.
          FF1(12)=FF1(12)+FF1(13) 
          FF1(13)=FF1(14)+FF1(15) 
C....... initialization for vertical wind calc., gyro 
          TILTT=0.1                      !deadband on erection mechanism, deg.
          GRAVT=9.80665                  !standard gravity
          TCP=200.    !time constant for baro loop, slow
          VERCS=2.*PI/TCP 
          VERCF=2.*PI/20.      !fast version used in and for 10 s after turns 
          GSX2=0.              !ground speed update term, pitch error correction
          TC2=20.              !time constant for horiz accel loop, pitch corr. 
          C4=(2.*PI/TC2)**2 
          C5=2.*PI*SQRT(2.)/TC2 
C....... time constant for position updating
          TCPOS=3.1415927*2./900. 
          TCP2=3.1415927*2./200.  
          ENDIF 
C 
C....... end of initialization
C 
C 
C 
C....... PMB - pressure (mb)                             PMB ######## 
10    CALL FLTA(IALOG(7,1),31,10,COUNT(1,1))   
C....... calibration of 841227 at RAF/NCAR
      CALL VPIV(.252077206,COUNT(1,1),1,-1.156019611,0,PMBA,1,10) 
      CALL VSUM(PMB,PMBA,1,10)
      PMB=PMB/10. 
C 
C....... ALT2 - altitude from #2 transducer (m)          ALT2 ########  
      CNT=AV(IALOG(11,1),31,10)   
      ALT2=2.606047031*CNT+38.29513726         !cal of 841227 NCAR/RAF
C 
C....... IAS - indicated airspeed                        IAS ######## 
C..      TAS - true airspeed                             TAS ######## 
C..      TR, TRF - reverse-flow temperature (deg C, K)   TRF ######## 
C....... find values at 10-Hz rate and average after calculating TAS,TRF
      TAS=0.
      AIAS=0. 
      TRF=0.
      DO 15 I=1,10
      DELP=.02065696*IALOG(1,I)+.14880475      !cal of 841227 NCAR/RAF
      DELP=DELP*CIAS                           !fudge if needed 
      AIAS2=2.*CPBYMA*TSTP*((1.+DELP/PSTP)**RBYCP-1.)    ![]=(cm/s)**2
      AIASA(I)=0.01        !for protection only, should not be needed 
      IF(AIAS2.GT.0.) AIASA(I)=SQRT(AIAS2)
      AIAS=AIAS+AIASA(I)
C....... calculate reverse flow temperature 
C..      must correct for sensor heating, dep on TAS, so solve TAS/TRF simultaneously 
C     TRFA(I)=(0.02442*IALOG(8,I)-50.+TZERO)   !nominal value 
C....... cal of 841227 at NCAR/RAF
      TRFA(I)=(.0246408*IALOG(8,I) - 50.643 + TZERO)
     $  /(1.+ALFRF*((1.+DELP/PMB)**RBYCP-1.))  !note, working in cgs units
      TRF=TRF+TRFA(I) 
      TAS2=2.*CPBYMA*TRFA(I)*((1.+DELP/PMB)**RBYCP-1.)
      TASA(I)=0.01         !protection against sqrt of -ve
      IF(TAS2.GT.0.) TASA(I)=SQRT(TAS2) 
15    TAS=TAS+TASA(I)      !TAS in cm/s 
      TAS=TAS/10. 
      TRF=TRF/10. 
      TR=TRF-TZERO
      AIAS=AIAS/10. 
C 
C....... TS, TRM - Rosemount temperature sensor          TR ########
C..          -modified from UW std, to keep TR independent of TRF 
C..          -this way, failure of TRF does not cause failure of TR 
      TRM=(0.024409*AV(IALOG(14,1),31,10) - 50.229 +TZERO)
     $     / (1.+ALFRM*((1.+DELP/PMB)**RBYCP-1.))           !TRM and TRF - Kelvin 
      TS = TRM - TZERO
C 
C....... TDP - dew point (deg C)                         !TDP ########
C     TFP=0.02442*AV(IALOG(13,1),31,10)-50.    !this in nominal cal. - CHK!!
C....... see Hawaii instrumentation note #1: cal vs TRF, valid (0<->20C)
      TFP=0.023778*AV(IALOG(13,1),31,10)-47.8 
      TDP=TFP 
C....... if measurement < 0C, assume to be frost point
      IF(TFP.LT.0) TDP = DEW(TFP) 
C 
C....... HEAD - heading (deg. magnetic)                  HEAD ########
      HEAD=479.9-0.02197*IBUF(898)
      HEAD=HEAD+OFFMH 
      IF(HEAD.GT.360.) HEAD=HEAD-360. 
C 
C....... VOR - radial from VORTAC                        VOR ######## 
      VOR= 31.-0.02197*IBUF(899)
      IF(VOR.LT.0.0) VOR=VOR+360. 
C 
C....... DME - distance from VORTAC                      DME ######## 
C..      (bcd encoded with complement, units of n mi) 
      IDIGIT = 100
      IF (IDME .GT. o'7777') IDIGIT = 0 
      JDIGIT = 15 - (IAND(IDME,o'7400')/256)
      KDIGIT = 15 - (IAND(IDME,o'360')/16) 
      LDIGIT = 15 - IAND(IDME,o'17')
      DME    = IDIGIT + 10*JDIGIT + KDIGIT + 0.1*LDIGIT 
      DME=DME*CKMNMI       !convert to km 
C 
C....... ROC - rate of climb from ALT2 transducer        ROC ######## 
      ROC=2.9304*AV(IALOG(12,1),31,10)-6000.0   
      ROC=ROC*CMSFPM       !convert to m/s
C 
C....... ROLL - roll angle from Humphrey gyro            ROLL ########
      ROLL=100.*AV(IALOG(9,1),31,10)/AV(IALOG(10,1),31,10)-50.  
      ROLL=-1.*ROLL                  !positive is right roll
C 
C....... ALPHA - angle of attack (deg), Rosemount 858    ALPHA ######## 
C..      BETA  - sideslip angle (deg),  Rosemount 858    BETA  ######## 
C..      PITCH - pitch angle (deg) from Humphrey gyro    PITCH ######## 
C..      G     - vertical acceleration, Humphrey gyro    G     ######## 
C....... find these parameters at 10 Hz rate, average in archived value 
      CALL FLTA(IALOG(5,1),31,10,COUNT(1,1))   
      CALL FLTA(IALOG(6,1),31,10,COUNT(1,2))   
      CALL VDIV(COUNT(1,1),1,COUNT(1,2),1,PITCHA,1,10)
      CALL VPIV(100.,PITCHA,1,-50.+VERT4,0,PITCHA,1,10) 
      CALL FLTA(IALOG(28,1),31,10,COUNT(1,1))  
C....... accelerometer counts enter as cumulative in two channels...
      DO 25 JN=1,10 
          CSV=COUNT(JN,1) 
          IACCL=3-IACCL 
          COUNT(JN,1)=COUNT(JN,1)-CSVA(IACCL) 
          IF(COUNT(JN,1).LT.0) COUNT(JN,1)=COUNT(JN,1)+4096.
25        CSVA(IACCL)=CSV 
      CALL VPIV(0.003861,COUNT(1,1),1,-1.8919/4058.3*IBUF(863),0, 
     $   GA,1,10) 
      CALL VPIV(9.780356*1.001545,GA,1,-9.780356*1.001545,0,GA,1,10)
C 
C....... TOVEN - Rosemount pressure sensor oven temp TOVEN ######## 
      TOVEN=AV(IALOG(23,1),31,10)*0.02442+0.0 
c     IF(ABS(TOVEN-51.5).GT.1.) 
c    1  WRITE(6,14411)IHR,IMIN,ISEC,TOVEN 
14411 FORMAT(3I2" ALT#1 OVEN TEMPERATURE OUT OF SPECIFICATION, T= "F5.1)  
C.. 
C....... DPA - diff pressure, Rosemount 858, vert        DPA ######## 
C..      DPB -  "      "          "      "   horiz       DPB ######## 
C..      DPR -  "      "          "      "   ref.        DPR ######## 
      CALL FLTA(IALOG(3,1),31,10,COUNT(1,1))      !DPA 
C....... cal of 840111 at NCAR
C..      (note, cal of 841227 was 7 mb different, DPA&DPB; not being used)
      CALL VPIV(-.0165208386,COUNT(1,1),1,33.80420,0,DPA,1,10)
      CALL FLTA(IALOG(4,1),31,10,COUNT(1,1))      !DPB 
      CALL VPIV(0.0247963697,COUNT,1,-50.86661,0,DPB,1,10)           !840101
      CALL FLTA(IALOG(2,1),31,10,COUNT(1,1))                !DPR 
C     CALL VPIV(0.0206888,COUNT,1,-0.3019,0,DPR,1,10)   
      CALL VPIV(.02067025,COUNT,1,0.076631,0,DPR,1,10)     !841227 NCAR 
      CALL VPIV(-0.5,DPB,1,DPR,1,BOTTOM,1,10) 
      CALL VSMY(VERT2,BOTTOM,1,BOTTOM,1,10) 
      CALL VSAD(VERT3,DPA,1,ALPHAA,1,10)
      CALL VDIV(ALPHAA,1,BOTTOM,1,ALPHAA,1,10)
      CALL VDIV(DPB,1,BOTTOM,1,BETAA,1,10)
      CALL VSUM(PITCH,PITCHA,1,10)
      CALL VSUM(G,GA,1,10)
      CALL VSUM(ALPHA,ALPHAA,1,10)
      CALL VSUM(BETA,BETAA,1,10)
      PITCH=PITCH/10. 
      G=G/10. 
      ALPHA=ALPHA/10. 
      BETA=BETA/10. 
C RODI WORKS IN COORDINATE SYSTEM WITH OPPOSITE SIGN CONVENTION FOR BETA
      BETAR=-BETA 
      YAW=BETA
C 
C....... TORQUE - measured torque, left engine (ft lb)     TORQUE ########
      TORQUE=.1688*IBUF(897)+831. 
      IF(IBUF(897).GT.12828.) TORQUE=TORQUE-2765. 
C 
C....... WC - liquid water content from JW probe           WC ########
C....... uses Lyle Lilly control box  
      WC=8.21468E-4*AV(IALOG(21,1),31,10)-0.34091   
C 
C....... RALT1 - radar altitude, cockpit altimeter (m)     RALT1 ######## 
      RALT1=.61035*AV(IALOG(22,1),31,10)*.3048             !5/(2048*.004)=.61035
C 
C....... calculate geometric altitude by integration of hypsometric equation
C 
C....... ZTRUE - true altitude by integration              !ZTRUE ########
      RATIO = PLAST / PMB 
      IF(RATIO.LE.0.) RATIO=1.
      DELTAZ=R/AMDRY*TRF*ALOG(RATIO)/GRAVT*1.E-4           !m 
      ZTRUE=ZTRUE+DELTAZ
      PLAST=PMB 
C 
C....... RALT2 - radar altitude from APN 159               RALT2 ######## 
C....... There is a phasing problem with this output.  The output varies
C..      through 16384 counts in 4000 ft, then recycles.  Use variable
C..      (IALTCY) to count cycles.  In the INS event "INSEVT" bit 8 is
C..      set if the APN-159 is off, and bit 7 is set if it is on but has
C..      failed.  Set variable IALTRR=1 to indicate that altitude cycling 
C..      has been lost, and new estimate of correct cycling is needed.
C 
C.......    RESOLUTION = 4000.*.3048/16384.=.0744140625 M 
      IF(IAND(INSEVT,o'200').EQ.o'200') THEN      
          IALTRR=1
          GOTO 5860 
          ENDIF 
      IF(IAND(INSEVT,o'100').EQ.o'100') THEN
          IALTRR=1
          RALT2=-999. 
          GOTO 5860 
          ENDIF 
      RALT2=0.
      DO 30 I=1,10  
      IRALT = IALOG(30,I) 
      IF(IRALT-IRALTL .GT. 8192) IALTCY=IALTCY-1
      IF(IRALT-IRALTL .LT. -8192) IALTCY=IALTCY+1 
      IRALTL=IRALT
30    RALT2=RALT2+(IRALT-o'200')*0.07441406+1219.2*IALTCY 
      RALT2=RALT2/10. 
      IF(IALTRR.GE.1) IALTRR=IALTRR+1          !wait to initialize for 5 s  
      IF(IALTRR.GE.6) THEN  
          IF(TAS.GT.5000.) THEN        !only reinit. if after T/0 
              IF(RALT1.LT.600. .AND. IRALTL.LE.8192) THEN     
                  IALTCY=0
              ELSE
C............        assumes flight over the ocean
                  IALTCY=IALTCY+(ZTRUE-RALT2+609.6)/1219.2
              ENDIF 
              WRITE(6,5544) IALTCY,ZTRUE,RALT2,IHR,IMIN,ISEC
5544          FORMAT(" INITIALIZING RADAR ALTIMETER ALTITUDE. I, ZTRUE,"
     $                 " RALT2,TIME=",I2,2F7.0,2X,3I2)
              IALTRR=0
          ELSE
              IALTCY=0
          ENDIF 
      ENDIF 
5860  CONTINUE
C 
C....... TURB - eddy dissipation rate from MRI meter       TURB ########
C.         (this is uncorrected for air density)
      TURB=2.442E-3*AV(IALOG(17,1),31,10)   
C 
C....... DMESEL - frequency selected for VOR/DME           DMESEL ########
      JDME = NOT (IBUF(902))
      DMESEL = IAND(JDME,o'360')/16 + 0.1*IAND(JDME,o'17') + 108.0
      IVALUE(94)=DMESEL*100.
C 
C...... FP1 - absolute pressure in filter lines (mb)     FP1 ######## 
C..     FP2 - differential pressure across filters       FP2 ######## 
C..     FFLOW - filter flow rate (L/min) - 48mmSart,.4um FFLOW ######## 
      FP1=(0.0070*AV(IALOG(15,1),31,10)+5.288)*CMBING   
      FP2=(0.006592*AV(IALOG(16,1),31,10)-3.570)*CMBING   
      FFLOW=5.9+(FP2-103.)*.041 
      IF(FFLOW.LT.2.) FFLOW=0.
      IF(IAND(IFEVNT,o'16').EQ.o'16') FFLOW=0.
      IF(IAND(IFEVNT,o'200').EQ.o'200') FFLOW=0.   !zero if input valve closed
C 
C---------------------------------------------------------------------
C      This is the end of the measured parameter list.  The following 
C      are derived from this basic set. 
C---------------------------------------------------------------------
C 
C....... THETA - potential temperature                   THETA $$$$$$$$ 
      THETA=TRF*(1000./PMB)**RBYCP
C 
C....... E - vapor pressure in mb                        E $$$$$$$$ 
C..      W - mixing ratio in g/g                         W $$$$$$$$ 
C..      Q - specific humidity in g/kg                   Q $$$$$$$$ 
C..      RHOV - absolute humidity in g/m**3              RHOV $$$$$$$$
C....... for derived parameters, use rev. flow temperature in place of
C..      dew point if dew point is greater.     
      TDPP=TDP
      IF(TDP .GT. TR)  TDPP=TR
C....... also, if in cloud, use TR in place of dewpoint 
C....... - use first 0.1 s FSSP total strobes.  500=>10/cm**3 
      IF(IUNP(IBUF(33)).GT.50.) TDPP=TR 
      E=VAPOR(TDPP) 
      W=E/(PMB-E)/RMWDAW
      Q=W/(1.+W)*1.E3 
      RHOV=E*1.E3*AMWATR/(R*TRF)*1.E6 
C 
C....... RHOVA - vapor density from Lyman-alpha sensor
C..      (revision needed)
      VOLTS=AV(IBUF(650),4,50)*(-5./4095.)
      VOLTL=-2.2222 - 1.1427*VOLTS
C RHOLA=-806./(387.*PATH)*VOLTL-OFFSET
      RHOLA=-3.90504*VOLTL
C 
C....... get turn rate, save for vert wind use
      ANG=(HEAD+DECL)*CRADEG
      SHEAD=SIN(ANG)
      CHEAD=COS(ANG)
      IF(IFRS.EQ.0) ANG0=ANG
      PSIDOT=HEAD-HEADL 
      IF(PSIDOT.GT.180.) PSIDOT=360.-PSIDOT 
      IF(PSIDOT.LT.-180.) PSIDOT=PSIDOT+360.
      HEADL=HEAD
C... SPECIAL FIX...2/82....LOOK AT IBUF(333)FOR GYRO DSBL 
      IF(IAND(IBUF(333),o'100000').EQ.o'100000')
     $   IPEVNT=IOR(IPEVNT,o'40000') 
C CHECK FOR GYRO DISABLED USING PILOT EVENT 15 AS TEST
      IRECT=0 
      IF(IAND(IPEVNT,o'40000').NE.0) IRECT=-1 
      IF(IRECT.NE.0) KK=11
      KK=KK-1 
C NOTE - CAN NOW USE KK.GT.0 AS TEST TO SPEED UPDATE LOOP FOR 
C        TURNS AND FOR 10 SEC AFTER TURNS.
C....... TV - virtual temperature                        TV $$$$$$$$
      TV=(1.+(RMWDAW-1.)*W)*TRF 
C 
C....... THV - virtual potential temperature             THV $$$$$$$$ 
      THV=THETA*(1.+(RMWDAW-1.)*W)
C 
C....... THETAE - equivalent potential temperature       THETAE $$$$$$$$
C..      (start with Inman approx to temperature at LCL)
      TL=TDPP-(0.212+0.001571*TDPP-0.000436*TR)*(TR-TDPP)+TZERO 
      IF(PMB.LE.E) PMB=E+1.          !protection only, should never be needed 
      THETAD=TRF*(1000./(PMB-E))**RBYCP 
      RBYCPM=RBYCP*(1.+0.608*W)/(1.+0.887*W)   !weighted average for water vapor
C....... use TL as 1st approx, use Gauss-Seidel iteration to improve. 
C..       Lagrange interpolation for inversion of temperature from vapor pressure 
      FLAGX(1)=-0.5 
      FLAGX(2)=0. 
      FLAGX(3)=0.5
      VAPR=VAPOR(TDPP)
      TLOLD=TL
      DO 691 I691=1,4 
      PL=PMB*(TL/TRF)**(1./RBYCPM)  
      FLAGR(1)=VAPOR(TL-TZERO-0.5)-VAPR*PL/PMB
      FLAGR(2)=VAPOR(TL-TZERO)-VAPR*PL/PMB
      FLAGR(3)=VAPOR(TL-TZERO+0.5)-VAPR*PL/PMB
      CALL LAGRG(0.,3,FLAGX,FLAGR,FLGR) 
      TL=TL+FLGR
691   CONTINUE
C....... linear adjustment of latent heat to Tlcl 
      ALHVCP=(ALHV+0.0234E10*(TL-TZERO))/1.005E7
C....... code for "Rossby" form, omitting effects of water vapor
C     THETAE=THETAD*EXP(ALHVCP*W/TL)
C....... Bolton form, adjusting for water vapor effects on av molec wt etc. 
      THETAE=TRF*(1000./PMB)**(0.2854*(1.-0.28*W))  
     $   *EXP((3.376/TL-0.00254)*W*(1000.+810.*W))
C....... see also THETAQ, after PMS info and after CSIRO LWC
C 
C....... Z - pressure altitude, ICAO standard atmosphere Z $$$$$$$$ 
      EX=8.31432E7*6.5E-5/(AMDRY*980.665) 
      Z=(1.-(PMB/PSTP)**EX)*TSTP/6.5E-5 
      Z=Z*.01              !convert to m  
C 
C-----------------------------------------------------------------------
C 
C....... convert some units to output values
C 
C-----------------------------------------------------------------------
C 
43    CONTINUE
      AIAS=AIAS*CKTCMS               !to kts
      IF(WC.GT.20.) WC=0.            !suppress large numbers when neg of off
      CALL VSMY(0.01,TASA,1,TASA,1,10)         !TAS to m/s
      TAS=TAS*0.01
C 
C....... WW - vertical wind (gyro)             !WW $$$$$$$$ 
C..      See Rodi (1980) thesis 
C..     -find velocities each 0.1 s 
      WW=0. 
      WPA=0.
C....... fuel consumption 500#/hr 
      AMASS=AMASS-500./3600.
C..      suppress calc until 90 s after reaching 100 kts
      IF(KFLAG.GT.90) GO TO 801 
      IF(AIAS.GT.100. .OR. KFLAG.GT.0) KFLAG=KFLAG+1
      GO TO 201 
801   CONTINUE
      VERC1=VERCS 
C FAST LOOP FOR CASE OF TURNS OR 10-SEC AFTER TURNS, OR IF GYRO DISABLED
      IF(KK.GT.0) VERC1=VERCF 
C 
      DO 200 I=1,10 
      PITCHC=PITCHA(I)-PITCHE 
      ROLLC= ROLL+ROLLE 
      PTH=PITCHA(I)*CRADEG
      PTHC=PITCHC*CRADEG
      RLL= ROLL*CRADEG
C MINUS SIGN IN FOLLOWING IS BECAUSE RODI WORKS IN DIFFERENT COORD. SYS.
      BET=-BETAA(I)*CRADEG
      ALP=ALPHAA(I)*CRADEG
      IF(IFRS.EQ.0) PITCHO=PTH
      IF(IFRS.EQ.0) ROLLO=RLL 
      DELPTH=PTH-PITCHO 
      DELRLL=RLL-ROLLO
      THEDOT=(PTH-PITCHO)/DELT
      PHIDOT=(RLL-ROLLO)/DELT 
      PITCHO=PTH
      ROLLO=RLL 
          CS=COS(ANG) 
          CH=COS(PTHC)
          CR=COS(RLL) 
          CA=COS(ALP) 
          CB=COS(BET) 
          SS=SIN(ANG) 
          SH=SIN(PTHC)
          SR=SIN(RLL) 
          SA=SIN(ALP) 
          SB=SIN(BET) 
      TERMA1=CA*CB*SIN(PTH) 
      TERMA2=CA*CB*SH 
      TERMB=-SB*CH*SR 
      TERMC=-SA*CH*CR 
      WBOOM=BOOM*THEDOT*CH
C EQUATION IGNORING HORIZ ACCEL EFFECT
C     WAP1=-TASA(I)*(TERMA1+TERMB+TERMC)
      WAP2=-TASA(I)*(TERMA2+TERMB+TERMC)
  196 CONTINUE
      IF(IFRS.NE.0) GO TO 695 
       ZG=Z 
      ZP=Z
      ZI=Z
      WP=0
      ROCA=0
      ADJUST=0
      WG=0
      IFRS=1
 695  CONTINUE
C USE AVERAGE RESULT OF LSQ FITS THAT ACCELEROMETER NEEDS .05 OFFSET. 
C (DATA WERE ALSO CONSISTENT WITH NO OFFSET, WITHIN 1 ST DEV) 
      DELTA=-.058 
C NEW BARO LOOP DOES NOT UPDATE ACCELERATION
      WG=WG+(GA(I)-DELTA)*DELT
      ZI=ZI+WG*DELT 
      WGG=WG-ADJUST 
      WPA=WPA+WGG 
C     EE=WGG-ROCA 
C CHANGE THIS TO ONE SECOND OLD WGG AVERAGE 
C     EE=WGG-ROC
      EE=WPA1-ROC 
      ADJUST=ADJUST+VERC1*EE*DELT 
      WCOR=ADJUST 
      WWA(I)=WGG+WAP2+WBOOM 
200   WW=WW+WWA(I)
      WW=WW/10. 
      WPA=WPA/10. 
C USE ONE SECOND OLD AVERAGE WGG FOR EE CALCULATION 
      WPA1=WPA
201   CONTINUE
C 
C---------------------------------------------------------- 
C 
C               P M S   P R O B E S 
C 
C---------------------------------------------------------- 
C 
C....... CONC - droplet concentration (/cm**3), FSSP       CONC $$$$$$$$
C..      VREJ - % accepted (not rejected),vel rej, FSSP    VREJ $$$$$$$$
C..      ACT  - FSSP activity fraction                     ACT  $$$$$$$$
C..      ONEDC - 1DC concentration                         ONEDC $$$$$$$$ 
C....... beam diameter 0.18 mm, DOF 2.82 mm 
      SVOL=.5076*TAS                   !before v rej test                   
      ONEDC=0.0                        !zero counters for loop thru data
      ONEDCC=0.0
      TSTROB=0.                        !counter for total strobes 
      FASTR=0.                         !fast resets instead of activity 
      DO 1030 I=1,15                   !zero arrays for spectra, archive block
      IVALUE(I+96)=0
1030  IVALUE(I+112)=0 
      TOT=1.E-6 
      DO 1040 I=1,10
      J=(I-1)*15
      JD=0
      DO 1050 K=1,15
      N=IASP(K+J) 
      IVALUE(K+112)=IVALUE(K+112)+N 
      IVALUE(K+96)=IVALUE(K+96)+IONED(K+J)
      JD=JD+N 
      IF(K.GT.13) GO TO 1050
      IF(K.LE.2) GO TO 1050                      !don't use first two channels, sum 
      ONEDC=ONEDC+IONED(K+J)/(FF1(K)*TAS) 
1050  CONTINUE
      FASTR=FASTR+IONED(J+15) 
      TSTROB=TSTROB+IONED(J+14) 
      JDROP(I)=JD 
      TOT=TOT+JD
1040  CONTINUE
      CONC=TOT/SVOL                              !prelim uncorrected value
      DCONC=SQRT(TOT)/SVOL                       !stat. uncertainty 
      if(tstrob.le.0) tstrob=1
      VREJ=TOT/TSTROB 
c....... if concentration low, assume VREJ = nominal value
      IF(TSTROB.LT.10.) VREJ=.40  
C....... correction for activity as per Baumgardner et al (1985)
C..      time constants for RAF probe:  
C..          beam transit time 1.4 us at 100 m/s           TAU1 
C..          slow reset time   5.8 us                      TAU2 
C..          fast reset time   1.8 us                      TAU3 
      TAU=TAU1*100./TAS 
      TAUR = TAU2 - TAU 
      IF(TAUR.LT.0.) TAUR=0.
      ACT = TSTROB * (TAU2-TAU) + FASTR * (TAUR)
      FRACC=1./(VREJ*(1.-ACT))
      CONC=CONC*FRACC 
      DCONC=DCONC*FRACC 
      IVALUE(110)=100.*VREJ 
C 
C....... ALWC - liquid water content (g/m**3), FSSP        ALWC $$$$$$$$
C..      ONEWC - lwc, 1DC                                  ONEWC $$$$$$$$ 
C..      DBAR - mean diameter (um), FSSP spectrum          DBAR $$$$$$$$
C..      SIGMA - stand. dev. of droplet diam, FSSP         SIGMA $$$$$$$$ 
C..      DISP - dispersion = SIGMA/DBAR                    DISP $$$$$$$$
      ALWC=0.                           
      ONEWC=0.
      ERLWC=0.
      DBAR=0. 
      ERDBAR=0. 
      SIGMA=0.
      IR=IRNGA+1             !range convention:  IR=1 and IRNGA=0 for 3-45 um 
      TAS2 = TAS**2 
      SIZE1=C0(IR,1)+C1(IR,1)*TAS+C2(IR,1)*TAS2 
C....... for range 0 (IR=1), replace with formula for NCAR/RAF probe
      TASFF=CTAS(1) + TAS * (CTAS(2) + TAS * (CTAS(3) + TAS * CTAS(4))) 
      IF(IR.EQ.1) SIZE1=C3(1)*TASFF 
      DO 1060 I=1,15
      SIZE=(I+0.5)*BINSIZ(IRNGA+1)
      SIZW=SIZE*1.E-4 
      IF(IR.GT.2) GO TO 1065
C     SIZE=C0(IR,I)+C1(IR,I)*TAS+C2(IR,I)*TAS**2           !airspeed dep sizes
      SIZE=SIZE1
      SIZE1=C0(IR,I+1)+C1(IR,I+1)*TAS+C2(IR,I+1)*TAS2 
      IF(IR.EQ.1) SIZE1=C3(I+1)/TASFF 
      SIZE=(SIZE+SIZE1)/2.
      SIZW=SIZE*1.E-4 
1065  DD=IVALUE(112+I)
      IF(I.LE.13) ONEWC=ONEWC+IVALUE(96+I)*FF2(I) 
      D=DD/SVOL 
      DBAR=DBAR+SIZE*DD 
      SIGMA=SIGMA+DD*SIZE**2
      ALWC=ALWC+D*3.14159/6.*SIZW**3
1060  CONTINUE
      IF(TOT.LE.0.9) TOT=1.E9          !overflow protection 
      DBAR=DBAR/TOT 
      SIGMA=SQRT(SIGMA/TOT-DBAR**2+.0001) 
      ALWC=ALWC*1.E6*FRACC
C 
C....... RVAR - relative variance FSSP 10 samples          RVAR $$$$$$$$
      BAR=TOT/10. 
      SIG=0.
      DO 1070 I=1,10
1070  SIG=SIG+(JDROP(I)-BAR)**2 
C....... expect SIG/10 to be st.dev.**2, or TOT/10. 
C..      so rel variance (SIG/10)/(TOT/10) = SIG/TOT
      RVAR=SIG/TOT
C 
C........ TWODC - 2DC total concentration ("shadow-or)     TWODC $$$$$$$$ 
C..       TWODI - 2DC pol-signal concentration             TWODI $$$$$$$$ 
      SVOL2=0.0488*TAS
      TWODC=IUNP(IBUF(259))/SVOL2 
      TWODI=IUNP(IBUF(35))/SVOL2
C....... correct for sample dead time if overload (signal not transmitted)
      DEAD=IUNP(IBUF(67)) 
      IF(DEAD.GE.999.) DEAD=-5.E10  
      TWODI=TWODI/(1.-DEAD*.001)
C 
C....... TWODP - 2DP concentration (/L)                    TWODP $$$$$$$$ 
C     SVOLP=TAS*1.709 
      SVOLP=TAS*0.855                  !100 um probe
      TWODP=IUNP(IBUF(51))/SVOLP       !beware of bcd word overflow 
C 
C..      ONEWC - lwc from 1DCn from 1DC probe              ONEWC $$$$$$$$ 
      ONEDC=ONEDC*1.E3
      ONEWC=ONEWC/TAS*1.E6
C 
C....... archive FSSP and 1DC spectra 
C        (note, multiplied by 100 to retain significance) 
      DO 1080 I=1,15
      ATEMPF=IVALUE(112+I)*100./(SVOL*BINSIZ(IRNGA+1))*FRACC
      IF(ATEMPF.GT.32767.) ATEMPF=32767.       ! avoid overflowing 16-bit integer 
      IVALUE(112+I)=ATEMPF
      IF(I.GT.13) GO TO 1080
      atempf=IVALUE(96+I)*1.E5/(FF1(I)*TAS)   ! (#/(L channel)*100) 
      IF(ATEMPF.GT.32767.) ATEMPF=32767.       ! avoid overflowing 16-bit integer 
      IVALUE(96+I)=atempf
1080  CONTINUE
      IVALUE(112)=IRNGA 
      IVALUE(128)=0                    !flag this as "slow" archive record
C 
C..     remove zero from JW measurement, adjust for airspeed
      WCUN=WC                          !SAVE UNCORRECTED VALUE
      IF(ALWC.GT.0.005) KFSSP=6 
      KFSSP=KFSSP-1 
      IF(KFSSP.LT.0) AJWOFF=AJWOFF*.95 + 0.05 * WC          !SLOW UPDATE
      WC=(WC-AJWOFF)*150./(TAS/0.51444) 
C....... QTOT - total water mixing ratio (vapor + liquid)-QTOT $$$$$$$$ 
      RHO=PMB*1.E3*AMDRY/(R*TRF)
      QTOT=W+(WC)*150./(TAS*0.51444)*1.E-6/RHO
      FACTOR=1.+QTOT*4.166667          ! Cw / Cp = 4.166667 
      THETAQ=TRF*(1000./(PMB-E))**(RBYCP/FACTOR)*EXP(W*ALHVCP/TL/FACTOR)
      QTOT=QTOT*1.E3         !convert to g/kg 
C....... save some events passed from RT program
      IF(IAND(IBUF(332),o'20000').NE.0) IPEVNT=IOR(IPEVNT,o'20000') 
C....... gyro erection flag 
      IF(IAND(IBUF(332),o'100000').NE.0) IPEVNT=IOR(IPEVNT,o'40000')
C 
C....... data from the LTN51 inertial nav. system 
C..      - transfer "slow" values to air motion archive record
      goto 97531
97532 CALL VMOV(VALUE,1,AVALUE,1,64)
C........ skip bad records, INS 
      KVALUE(128)=0 
      IF(IAND(INSEVT,o'100').EQ.o'100')GOTO 7000
      IF(INSEVT.EQ.0)GO TO 1090 
      KFRAME=KSTAT/256
      JSTAT=MOD(KSTAT,256)
c     IF(IAND(INSEVT,1).EQ.1)WRITE(6,'(1x,a6)')6HPRI-PR   
c     IF(IAND(INSEVT,2).EQ.2)WRITE(6,'(1x,a6)')6HAUX-PR   
c     IF(IAND(INSEVT,4).EQ.4)WRITE(6,'(1x,a6)')6HPLT-HD   
c     IF(IAND(INSEVT,8).EQ.8)WRITE(6,'(1x,a6)')6HHSI---   
c     IF(IAND(INSEVT,16).EQ.16)WRITE(6,'(1x,a6)')6HBAT OP   
c     IF(IAND(INSEVT,32).EQ.32)WRITE(6,'(1x,a6)')6HINS-MW   
c     IF(IAND(INSEVT,64).EQ.64)WRITE(6,'(1x,a6)')6H28-OFF   
C... INITIALIZE 
1090  IF(IIIFRS.NE.0)GO TO 1100 
      IIIFRS=99 
      JJFRS=0 
      OFFR= 45.*AINT(ROLL/22.5) 
      OFFP=45.*AINT(PITCH/22.5) 
      OFFA=HEAD+DECL-(KAZ(1)*45./16384.-22.5+WAI(1)*360.) 
      S45=SIGN(45.,OFFA)
      OFFA=INT((ABS(OFFA)+22.5)/45.)*S45
      IF(OFFA.GT.360.)OFFA=OFFA-360.
      IF(OFFA.LT.-360.)OFFA=OFFA+360. 
1098  L1=1
      L2=10 
      L3=1
1099  CONTINUE
      KRLL=KROLL(L1)
      KPIL=KPITCH(L1) 
      KAZL=KAZ(L1)
1100  IF(JJJFRS.NE.0)GO TO 1110 
      JJJFRS=99 
      HXX=0.
      HX=0. 
      WP3=0.
      VXC=0.
      EX=8.31432E7*6.5E-5/(AMDRY*980.665) 
      HI3=Z 
      CC1=.31415927 
      CC2=.03289866 
      CC3=.00114838 
      CC4=0.0 
      GWH=9.7959
      OMEGAE=7.292116E-5
      OMEGA3=0. 
      KVZL=KVZ(L1)  
      BOOML=7.
1110  CONTINUE
C...       VX,VY
      CALL GBYTES(INS(1),INS(1),4,16,16,10)
      CALL GBYTES(INS(21),INS(21),4,16,16,10)
      DO 1330 I=L1,L2,L3
      J=(I+1)/2 
C...  CHECK FOR "9/11 PROBLEM"
      IF(KVX(I).NE.(-1) .OR. KVY(I).NE.(-1))GOTO 1331
      WRITE(6,11199)IHR,IMIN,ISEC,I 
11199 FORMAT(" /INS: 9/11 PROBLEM AT "4I2)
C     WRITE(4,11188)INS 
c11188 FORMAT(10O7)
      KVX(I)=LVX
      KVY(I)=LVY
      KROLL(I)=LRLL 
      KPITCH(I)=LPIT
      KAZ(I)=LAZ
      KVZ(I)=LVZ
      WAI(J)=WAL
      THI(J)=THIL 
      ALATI=ALATL 
      ALONI=ALONL 
      GSI=GSIL
      TKI=TKIL
1331  LVX=KVX(I)
      LVY=KVY(I)
      LRLL=KROLL(I) 
      LPIT=KPITCH(I)
      LAZ=KAZ(I)
      LVZ=KVZ(I)
      WAL=WAI(J)
      THIL=THI(J) 
      ALATL=ALATI 
      ALONL=ALONI 
      GSIL=GSI
      TKIL=TKI
      VXI(I)=(KVX(I)/8+MOD(KVX(I),8)/8.)*.3048  
      VYI(I)=(KVY(I)/8+MOD(KVY(I),8)/8.)*.3048  
C     WRITE(4,10220)IHR,IMIN,ISEC,VXI(I),VYI(I)   
C10220 FORMAT(1X,3I2,2F10.2)  
1330  CONTINUE
C...      WANDER ANGLE, TRUE HEADING,LAT,LON,TRACK ANGLE, GROUND SPEED
      CALL GBYTES(INS(81),INS(81),1,16,0,28) 
      DO 1333 I=41,53 
      J=2*I 
      INS(J)=IAND(INS(J),o'160000') 
 1333 AINS(I)=AINSI(I)/TWO31      
C...       WANDER ANGLE, TRUE HEADING   
      THI1=THI(1)*360.
      WA1=WAI(1)*360. 
      BTHI=0. 
      BWAI=0. 
      DO 1335 I=1,5 
      WAI(I)=WAI(I)*360.  
      THI(I)=THI(I)*360.  
      BTHI=BTHI+THI(I)
      BWAI=BWAI+WAI(I)  
      IF(THI(I)-THI1.GT.180.)BTHI=BTHI-360. 
      IF(WAI(I)-WAI1.GT.180.)BWAI=BWAI-360. 
      IF(THI(I)-THI1.LT.-180.)BTHI=BTHI+360.
      IF(WAI(I)-WAI1.LT.-180.)BWAI=BWAI+360.
      IF(WAI(I).LT.0.)WAI(I)=WAI(I)+360.
      IF(THI(I).LT.0.)THI(I)=THI(I)+360.
C     WRITE(4,10800)IHR,IMIN,ISEC,WAI(I),THI(I)   
C10800 FORMAT(1X,3I2,8F9.1) 
1335  CONTINUE
      BTHI=BTHI/5.  
      BWAI=BWAI/5.
      IF(BTHI.LT.0.)BTHI=BTHI+360.
      IF(BWAI.LT.0.)BWAI=BWAI+360.
      TKI=TKI*360.
      IF(TKI.LT.0.)TKI=TKI+360. 
      ALATI=ALATI*360.
      ALONI=ALONI*360.
C..      GROUND SPEED 
      GSI=AINSI(54)*CMSKTS/TWO13  
C...... INS LONGITUDE ENTERED WRONG FOR ONE FLIGHT ONLY...SECOND
C...... FLIGHT WAS OK.
C...CORRECT GRAVITY FOR HEIGHT AND LATITUDE 
      GFACT=9.780356*(1.-.31391116E-6*Z)*(1.+.0052885*SIN(ALATI*CRADEG) 
     1 *SIN(ALATI*CRADEG))
      BTHF=0. 
      AZI1=AZI(1) 
      AVNS=0. 
      AVEW=0. 
      AWNS=0. 
      AWEW=0. 
      BG=0. 
      BWW=0.
      K=0 
      UXA=0.
      VYA=0.
      DO 1200 I=L1,L2,L3  
      K=K+1 
      J=(I+1)/2 
      IF(KROLL(I)-KRLL.GT. 8000)OFFR=OFFR-45. 
      IF(KPITCH(I)-KPIL.GT. 8000)OFFP=OFFP-45.  
      IF(KAZ(I)-KAZL.GT. 8000)OFFA=OFFA-45. 
      IF(KROLL(I)-KRLL.LT.-8000)OFFR=OFFR+45. 
      IF(KPITCH(I)-KPIL.LT.-8000)OFFP=OFFP+45.  
      IF(KAZ(I)-KAZL.LT.-8000)OFFA=OFFA+45. 
      KRLL=KROLL(I) 
      KPIL=KPITCH(I)
      KAZL=KAZ(I) 
      ROLLI(I)=KROLL(I)*45./16384.-22.5+OFFR
C     WRITE(4,10350)IHR,IMIN,ISEC,KK,ROLL,ROLLI(I),OFFR,KROLL(I),KRLL 
C    1  ,KVX(I),KVY(I)
C10350 FORMAT(1X,3I2,I4,3F10.1,4O9)   
      PITCHI(I)=KPITCH(I)*45./16384.-22.5+OFFP
      IF(OFFA.GT.360.)OFFA=OFFA-360.
      IF(OFFA.LT.-360.)OFFA=OFFA+360. 
      IF(JJFRS.NE.0)GOTO 1140 
      JJFRS=99
      OFFA=HEAD+DECL-(KAZ(I)*45./16384.-22.5+WAI(J))
C....... mod 850812:
C           for dates from 15-24 July 1985, use BTHI in place of HEAD 
C           because HEAD based on faulty mag compass
      IF(DATE.GE.850715. .AND. DATE.LE.850724.) THEN
          OFFA=BTHI-(KAZ(I)*45./16384.-22.5+WAI(J)) 
          ENDIF 
C....... end of 850812 heading-phase mod
      S45=SIGN(45.,OFFA)
      OFFA=INT((ABS(OFFA)+22.5)/45.)*S45
      IF(OFFA.LT.-180.)OFFA=OFFA+360. 
      IF(OFFA.GT. 180.)OFFA=OFFA-360. 
1140  AZI(I)=KAZ(I)*45./16384.-22.5+WAI(J)+OFFA 
      IF(AZI(I).LT.0.)AZI(I)=AZI(I)+360.  
      IF(AZI(I).GT.360.)AZI(I)=AZI(I)-360.  
      BTHF=BTHF+AZI(I)
      IF(AZI(I)-AZI1.GT.180.)BTHF=BTHF-360. 
      IF(AZI(I)-AZI1.LT.-180.)BTHF=BTHF+360.
C     WRITE(4,10700)IHR,IMIN,ISEC,KAZ(I),AZI(I),OFFA,WAI(J),THI(J)  
C    1   ,AZI(I),HEAD 
C0700 FORMAT(1X,3I2,O8,7F8.1)     
C...  DELVZ 
      DVZ=KVZ(I)-KVZL 
      KVZL=KVZ(I) 
      IF(DVZ.GT.2000.)DVZ=DVZ-4096. 
      IF(DVZ.LT.-2000.)DVZ=DVZ+4096.
C..  DATA REVERSED SIGN PRIOR TO 2/9/82 
      ACZ=DVZ*.04*.3048/DELT+(GWH-GFACT)+VCORAC 
      ACZ3=ACZ+2.*OMEGA3*OMEGA3*HI3-CC2*HX-CC3*HXX  
      WP3=WP3+ACZ3*DELT 
      WPI(I)=WP3
      HI3=HI3+(WP3-CC1*HX)*DELT 
      Z1=(1.-(PMBA(K)/PSTP)**EX)*TSTP/6.5E-5*.01
      DELZZZ=Z1-ALT2
C..  BEFORE JUNE 23, 1982, ALT1 IS INTERMITTENT, SO USE ALT2 AS REFERENCE 
      HX=HI3-Z1-CC4*WP3 
      HXX=HXX+HX*DELT 
C..  NOSE BOOM ANGULAR VELOCITIES 
      THEDOT=(PITCHI(I)-PITCH0)*CRADEG/DELT 
      DELTH=AZI(I)-AZI0 
      IF(ABS(DELTH).LT.180.)GO TO 1150
      IF(DELTH.GT.0.)AZI0=AZI0+360. 
      IF(DELTH.LT.0.)AZI0=AZI0-360. 
1150  PSIDOT=(AZI(I)-AZI0)*CRADEG/DELT
      PITCH0=PITCHI(I)
      AZI0=AZI(I) 
C...
C... PITCH, ROLL, AND AZIMUTH FINE RESOLVER PHASING..... CHECK IN 
C...   STRAIGHT LEGS ONLY 
C...      PSIDOT < .0087 FOR >2 SEC MEANS A TURN IS OCCURRING 
      IF(ABS(PSIDOT).GE..0087266)KKK=0
      IF(ABS(PSIDOT).LT..0087266)KKK=KKK+1
      IF(KKK.LT.40)GO TO 1151 
C... CHECK FINE ROLL PHASING. 
C....   OFFR SHOULD BE ZERO 
      IF(OFFR.NE.0)OFFR=0.
C...  CHECK FINE PITCH PHASING.  ABS(PITCH-PITCHI) MUST BE LESS THAN
C...  22.5 DEGREES OVER A 2 SECOND PERIOD.
      IF(ABS(PITCH-PITCHI(I)).LT.22.5)KKKK=20 
      KKKK=KKKK-1 
      IF(KKKK.LE.0)OFFP=0.
C...  CHECK FINE AZIMUTH PHASING.  ABS (THI(J)-AZI(I)) MUST BE LESS THAN
C...  2 DEGREES.  FIX IF IT PERSISTS FOR >1 SEC 
      DLAZ=HEAD+DECL-AZI(I) 
C....... mod 850812:
C           for dates from 15-24 July 1985, use BTHI in place of HEAD 
C           because HEAD based on faulty mag compass
      IF(DATE.GE.850715. .AND. DATE.LE.850724.) THEN
          DLAZ=BTHI-AZI(I)
          ENDIF 
C....... end of 850812 heading-phase mod
      IF(DLAZ.GT.180.)DLAZ=DLAZ-360.
      IF(DLAZ.LT.-180.)DLAZ=DLAZ+360. 
      IF(ABS(DLAZ).LT.5.)JJJJ=0 
      JJJJ=JJJJ+1 
C...  REINITIALIZE
      IF(JJJJ.GT.10)JJFRS=0 
C... COORDINATE TRANSFORMATION
C...  USE OFFSET FOR PITCH FROM PORPOISING MANEUVER OF 820621 
1151  PHI=(PITCHI(I)+0.45)*CRADEG 
      RLI=ROLLI(I)*CRADEG 
      THFI=AZI(I)*CRADEG
C     THFI=THI(J)*CRADEG
      ATTCK=ALPHAA(K)*CRADEG
      SDSLP=-BETAA(K)*CRADEG
      CS=COS(THFI)
      SS=SIN(THFI)
      CH=COS(PHI) 
      SH=SIN(PHI) 
      CR=COS(RLI) 
      SR=SIN(RLI) 
      CA=COS(ATTCK) 
      SA=SIN(ATTCK) 
      CB=COS(SDSLP) 
      SB=SIN(SDSLP) 
      A=CB*SH 
      B=-SB*CH*SR 
      C=-CH*CR
      D=CB*CS*CH
      E=-SB*(SS*CR-CS*SH*SR)
      F=CS*SH*CR+SS*SR
      G1=CB*SS*CH 
      H=SB*(CS*CR+SS*SH*SR) 
      P=SS*SH*CR-CS*SR
      AB=A*CA+B+C*SA
C..   WANDER ANGLE ROTATION OF INS PLATFORM COORDINATES 
      WAND=-WAI(J)*CRADEG   
      VNSI=VXI(I)*COS(WAND)-VYI(I)*SIN(WAND)
      VEWI=-VXI(I)*SIN(WAND)-VYI(I)*COS(WAND) 
      TKII=ATAN2(VEWI,VNSI)/CRADEG
      IF(TKII.LT.0.)TKII=TKII+360.
C..   BOOM ANGULAR VELOCITY CORRECTION TERMS  
      BVNS=BOOML*(PSIDOT*SS*CH+THEDOT*CS*SH)
      BVEW=BOOML*(THEDOT*SH*SS-PSIDOT*CS*CH)
      BVW=BOOML*THEDOT*CH 
C..   WIND COMPONENTS 
      XTAS=TASA(K)*CAIAS*(CA*G1+H+SA*P) 
      YTAS=TASA(K)*CAIAS*(CA*D+E+SA*F)  
      UI=-XTAS+VEWI-BVEW
      VI=-YTAS+VNSI-BVNS  
      XDL1=XDL1+XTAS*DELT*.001
      YDL1=YDL1+YTAS*DELT*.001
      WI=-TASA(K)*CAIAS*(CA*CB*SH-SB*CH*SR-SA*CH*CR)+WPI(I)+BVW 
      BWW=BWW+WI
C..   LONGITUDINAL AND LATERAL COMPONENTS 
      UX=UI*SS+VI*CS
      VY=-UI*CS+VI*SS 
      UXA=UXA+UX
      VYA=VYA+VY
C..   WIND SPEED AND DIRECTION
      HWMAGI=SQRT(UI*UI+VI*VI)
      HWDIRI=ATAN2(UI,VI)/CRADEG-180. 
      IF(HWDIRI.LT.0.)HWDIRI=HWDIRI+360.
      HWEWM=HWEW*.514444
      HWNSM=HWNS*.514444
      WAIR=-TASA(K)*CAIAS*(CA*CB*SH-SB*CH*SR-SA*CH*CR)
C     WRITE(4,10110)IHR,IMIN,ISEC,I,PITCH,PITCHI(I),OFFP  
C10110 FORMAT(1X,4I2,6F9.1,2F9.5) 
      AVNS=AVNS+VNSI
      AVEW=AVEW+VEWI
      AWNS=AWNS+VI
      AWEW=AWEW+UI
      BG=BG+ACZ3
C     WRITE(4,10351)IHR,IMIN,ISEC,I,WI,WWA(I),ALPHAA(I),PITCHI(I) 
C    1 ,WAIR,WPI(I) 
C10351 FORMAT(1X,4I2,6F10.2)  
C....  INTEGRATE POSITIONS
      XXI=XXI+VEWI*DELT*.001
      YYI=YYI+VNSI*DELT*.001
1200  CONTINUE
C..   WARN OF BAD ATTITUDE ANGLES 
      IF(ABS(ROLLI(1)-ROLL).GT.10.) 
     1WRITE(6,12388)IHR,IMIN,ISEC,ROLL,ROLLI(1),OFFR  
12388 FORMAT(" \KAMS: BAD ROLL OFFSET "3I2,3F10.1)    
      IF(ABS(PITCH-PITCHI(1)).GT.5.)  
     1WRITE(6,12389)IHR,IMIN,ISEC,PITCH,PITCHI(1),OFFP  
12389 FORMAT(" \KAMS: BAD PITCH OFFSET"3I2,3F10.1)  
      IF(ABS(DLAZ).GT.10.)WRITE(6,12390)IHR,IMIN,ISEC,
     1  THI(1),AZI(1),OFFA
12390 FORMAT(" \KAMS: AZIMUTH OFFSET ERROR "3I2,3F10.2)   
C.. 
      IF(ABS(DELZZZ).GT.60.)WRITE(6,30030)IHR,IMIN,ISEC,Z1,ALT2,DELZZZ  
30030 FORMAT(1X,3I2," \KAMS: ALT1 NE ALT2--Z1,ALT2,DELZZZ"3F10.2)   
      AVNS=AVNS/10. 
      AVEW=AVEW/10. 
      AWNS=AWNS/10. 
      AWEW=AWEW/10. 
      BTHF=BTHF/10. 
      IF(BTHF.LT.0.)BTHF=BTHF+360.
      BWW=BWW/10. 
      BG=BG/10. 
      UXA=UXA/10. 
      VYA=VYA/10. 
      IFRAME=KSTAT/256
      INSTAT=MOD(KSTAT,256)     
      BSYNCI=KSYNC/10.  
C     WRITE(5,10200)IHR,IMIN,ISEC,INSEVT,KSTAT,INSTAT,IFRAME,BSYNCI 
C10200 FORMAT(1X,3I2,2O10,2I10,F10.2)   
C     WRITE(4,10500)IHR,IMIN,ISEC,ALATI,ALONI,TKI,GSI   
C10500 FORMAT(1X,3I2,4F15.6)  
C..ADD NEW PARAMETERS 
      AROC=ROC
      AHI=ZI
      BHI=HI3 
      AWP=WGG 
      BWP=WPI(5)
      BHWDIR=ATAN2(AWEW,AWNS)/CRADEG+180. 
      IF(BHWDIR.LT.0.)BWHDIR=BHWDIR+360.  
      IF(BHWDIR.GT.360.)BHWDIR=BHWDIR-360.
      BHWMAG=SQRT(AWEW*AWEW+AWNS*AWNS)
      BGSI=GSI
      BGSF=SQRT(AVNS*AVNS+AVEW*AVEW)
      BLAT=ALATI
      BLON=ALONI
      BTKI=TKI
      CALL VSUM(BPITCH,PITCHI,1,10) 
      BPITCH=BPITCH/10. 
      CALL VSUM(BROLL,ROLLI,1,10) 
      BROLL=BROLL/10. 
      BTKF=ATAN2(AVEW,AVNS)/CRADEG
      IF(BTKF.LT.0.)BTKF=BTKF+360.
      BDA=BTKF-BTHF 
      IF(ABS(BDA).LT.90.)GO TO 1055   
      IF(BDA.GT.0.)BDA=BDA-180. 
      IF(BDA.LT.0.)BDA=BDA+180. 
      BHX=HX
      AAIAS=AIAS
1055  CONTINUE
C     WRITE(4,10310)IHR,IMIN,ISEC,BDA,DA  
C10310 FORMAT(1X,3I2,2F10.2)  
C     DO 1056 I=1,45
C     WRITE(4,10710)I,AVALUE(I),VALUE(I)  
C0710 FORMAT(1X,I5,2F15.3)  
C056  CONTINUE
C     WRITE(4,10810)IHR,IMIN,ISEC,THI(1),BTHI,AZI(1),BTHF,ROLL,BROLL  
C10810 FORMAT(1X,3I2,6F10.2)  
C...    INS POSITION ROUTINE.....<850812.1738>
C...    COMPUTE POSITION USING INS GS AND TRACK ANGLE.  DAMP USING DME
C..     DATA ONLY.  STORE IN XPNTR AND YPNTR SLOTS IN SLOW RECORD.
c943  IF(IFBRK(IDUM).EQ.0)GO TO 942 
c     WRITE(LU,720) 
      DELT1=1.
C.....DME SELECT FREQUENCY
      JFREQ=IVALUE(94)
      DO 4515 I=1,10
      IF(IFREQ(I).EQ.JFREQ) GO TO 4516
4515  CONTINUE
C.....NO MATCH, SO SKIP DME INFO
      DME=0.
4516  IST=I 
C..   CORRECT SLANT RANGE TO TRUE RANGE 
      DELZZ=ABS(Z-ALTN(IST))*.001   
      DMEC=DME
      IF(DME.GT.DELZZ)
     1DMEC=SQRT(DME*DME-DELZZ*DELZZ)
C...
      VORC=VOR+OFFV(IST)
      ANG=(BTHF-BETA)*CRADEG
      DEX=TAS*SIN(ANG)*.001 
      DEY=TAS*COS(ANG)*.001 
C SAVE POSITION 6-SEC EARLIER TO INITIALIZE POINTER.  (5 SEC IN KNG 
C  BUT FLAG IS RECORDED 1-SEC LATE) 
      NB6=NB6+1 
      IF(NB6.GT.6) NB6=1
      XBCK=XBCK+DEX-XBACK(NB6)
      YBCK=YBCK+DEY-YBACK(NB6)
      XBACK(NB6)=DEX
      YBACK(NB6)=DEY
      ANGN=(VORC+DECL)*CRADEG 
      XN=DMEC*SIN(ANGN) 
      YN=DMEC*COS(ANGN) 
      XI=(BLON-RLON)*CKMDEG*COS(BLAT*CRADEG)
      YI=(BLAT-RLAT)*CKMDEG 
      XIV=(BLON-VLON(IST))*CKMDEG*COS(BLAT*CRADEG)
      YIV=(BLAT-VLAT(IST))*CKMDEG 
      XIVC=XIV-XCOR   
      YIVC=YIV-YCOR   
      VORI=ATAN2(XIVC,YIVC)/CRADEG-DECL 
      IF(VORI.LT.0.)VORI=VORI+360.
      DMEI=SQRT(XIVC*XIVC+YIVC*YIVC)
      XX=XI-XCOR
      YY=YI-YCOR
C 
C.....DAMP ERROR IN INS POSITION USING 300 S TIME CONSTANT
C FIRST CHECK THAT DME IS GOOD
      IFLAG=1 
      IF(DME.GT.1.) GO TO 262 
      IFLAG=0 
      GO TO 263 
262   CONTINUE
      IF(ABS(DME-DMEOLD).GT.0.5) IFLAG=0
      DVOR=ABS(VOR-VOROLD)
      IF(DVOR.GT.180.) DVOR=360.-DVOR 
      IF(ABS(DVOR).GT. .5*57.296/DME+3.) IVFLG=20 
      IVFLG=IVFLG-1 
      IF(IVFLG.GT.0) IFLAG=0
      IF(IFLAG.EQ.0) GO TO 260
C..     FLAG BAD POSITIONS
      IF(ABS(XN-XIV).GT.5.  .OR.  ABS(YN-YIV).GT.5.)  
     1 WRITE(6,20010)IHR,IMIN,ISEC,XN,XIV,YN,YIV  
20010 FORMAT(3I2,"INS POSITION ERROR "4F10.3) 
      DERR=DMEI-DMEC
      XERR=0. 
      YERR=0. 
      IF(DMEI.LT.2.)GO TO 261 
      XERR=DERR*XIVC/DMEI 
      YERR=DERR*YIVC/DMEI 
261   XCOR=XCOR+TCPOS*XERR*DELT1  
      YCOR=YCOR+TCPOS*YERR*DELT1  
260   DMEOLD=DME
      VOROLD=VOR
263   CONTINUE
C NOW HAVE CORRECTED COORDINATES. 
C     STORE IN ARCHIVE SLOTS. 
C..... FIRST SMOOTH USING AVEW AND AVNS       
      IF(MMM.NE.0)GO TO 4000
      XXI=XX
      YYI=YY
      MMM=99
4000  CONTINUE
      XXS=XXI-PCORX 
      YYS=YYI-PCORY 
      PERRX=XXS-XX
      PERRY=YYS-YY
      PCORX=PCORX+TCP2*PERRX*DELT1  
      PCORY=PCORY+TCP2*PERRY*DELT1  
      VALUE(33)=XXS         
      VALUE(34)=YYS         
C CHECK FOR POINTER ACTIVE
      IF(NPTR.GE.-1)NPTR=NPTR-1 
C.. R-SEAT EVENT 5 ARMS FOR CLOUD SELECTION 
      IF(IAND(ICEVNT,o'20').EQ.o'20') LASTEV=5
C.. R-SEAT EVENT 7 TERMINATES STUDY 
C     IF(IAND(ICEVNT,100B).EQ.100B) LASTEV=7  
C IF EVENT INDICATES END OF STUDY, ENABLE ONLY FOR 3 MORE MINUTES TO
C FINISH VOLUME SCAN. 
C     IF(LASTEV.EQ.7) NPTR=180  
852   CONTINUE
C CHECK FOR POINTER UPDATE
      IF(IAND(IPEVNT,o'20000').NE.o'20000') GO TO 857   
C ENABLE POINTER FOR 60 MINUTES 
      NPTR=3600.
C INITIALIZE POINTER LOCATION 
      XDL=XBCK
      YDL=YBCK
      XDL1=XBCK 
      YDL1=YBCK 
857   CONTINUE
      IF(IAND(IBUF(332),o'20').NE.o'20')GO TO 858 
      XDL=XBCK
      YDL=YBCK
      XDL1=XBCK   
      YDL1=YBCK 
858   CONTINUE
      IF(IAND(IBUF(332),o'10').NE.o'10')GO TO 859 
      XDL=XXS 
      YDL=YYS 
      XDL1=XXS
      YDL1=YYS
859   XDL=XDL+DEX 
      YDL=YDL+DEY 
C CALCULATE POSITION RELATIVE TO RADAR
      XPNTR=XXS-XDL 
      YPNTR=YYS-YDL 
C ADD TO ARCHIVE RECORD ONLY IF PTR ACTIVE.  ZERO OTHERWISE 
      IF(NPTR.LT.0) GO TO 890 
      VALUE(37)=XPNTR         
      VALUE(38)=YPNTR         
      GO TO 891 
890   CONTINUE
      VALUE(37)=0.          
      VALUE(38)=0.          
891   CONTINUE
C..     END OF INS POSITION SECTION 
C.. 
      KVALUE(96)=INSTAT 
      KVALUE(97)=IFRAME 
      KVALUE(98)=KSYNC
      KVALUE(128)=11
C...
C... END OF INERTIAL NAVIGATION SECTION 
C...
C..  REPLACE SOME PARAMETERS IN BOTH RECORDS  
      VALUE(9)=BTHI 
      VALUE(10)=BGSF
      VALUE(11)=BDA 
      VALUE(13)=BG
      VALUE(14)=BPITCH
      VALUE(15)=BROLL 
      VALUE(36)=BWW 
      VALUE(44)=BHWDIR
      VALUE(45)=BHWMAG
      AVALUE(3)=PMB 
      AVALUE(7)=RALT2 
      AVALUE(40)=TOVEN
c
97531 continue
C 
C....... King probe code here to place some variables in INS-arc records
C 
C**************************************************************************** 
C         CONSTANTS NEEDED IN DATA STATEMENTS OR INCLUDED IN
C         CALCULATIONS: 
C                       TWIRE1: WYOMING PROBE WIRE TEMPERATURE = 403K 
C                       TWIRE2: RAF PROBE WIRE TEMPERATURE     = 403K 
C                       XL1   : WYOMING PROBE LENGTH           = 3.8 CM 
C                       XL2   : RAF PROBE LENGTH               = 4.2 CM 
C                       D1    : WYOMING PROBE DIAMETER         = 1.7 CM 
C                       D2    : RAF PROBE DIAMETER             = 1.8 CM 
C                       AA1   : NU VS RE COEFF., WYOMING PROBE = 0.407
C                       AA2   : NU VS RE COEFF., RAF PROBE     = ?
C                       BB1   : NU VS RE EXPO., WYOMING PROBE  = 0.515
C                       BB2   : NU VS RE EXPO., RAF PROBE      = ?
C 
C************************************************************************ 
7000  WK=100./4096.*AV(IBUF(652),4,50)         !power in watts, wyoming CSIRO 
      WK2=10.*10.2/4096.*AV(IBUF(651),4,50)     !PMS/RAF version  
      TFILM1=(TWIRE1+TRF)/2.0                   !film temp., UW probe 
      TFILM2=(TWIRE2+TRF)/2.0                   !  "    "  , RAF probe
      RHO1=PMB*3.4838E-4/TFILM1                 !air density, UW probe
      RHO2=PMB*3.4838E-4/TFILM2                 !  "    "   , RAF probe 
      REYN1=RHO1*TAS*1.2151E5*(273.15/TFILM1)**0.79       !TAS in m/s 
      REYN2=RHO2*TAS*1.2866E5*(273.15/TFILM2)**0.79       !TAS in m/s 
      ANU1=AA1*REYN1**BB1                       !Nusselt number, UW probe 
      ANU2=AA2*REYN2**BB2                       !Nusselt number, PMS probe
C....... must subtract power required in dry air
C.....DRY=3.14159*L*K*ANU*(TWIRE-TRF) 
C.....L IS THE SENSOR LENGTH AND K IS THE COEFFICIENT OF THERMAL
C.....CONDUCTIVITY
      XK1=2.42E-2*(398./(125.+TFILM1))*(TFILM1/273.)**1.5 
      XK2=2.42E-2*(398./(125.+TFILM2))*(TFILM2/273.)**1.5 
      DRY1=3.14159*XL1*XK1*ANU1*(TWIRE1-TRF)*.01
      DRY2=3.14159*XL2*XK2*ANU2*(TWIRE2-TRF)*.01
      IF(DRY1.LT.0.) DRY1=0.
      IF(DRY2.LT.0.) DRY2=0.
C....... calculate liquid water content from excess power 
C..         (using Tboil=100C)
      CLWC=(WK-DRY1)/(TAS*(2.3E6+4.22E3*(TBOIL-TRF)))*1.316E7 
      CLWCP=(WK2-DRY2)/(TAS*(2.3E6+4.22E3*(TBOIL-TRF)))*1.323E7 
      TW1=TWIRE1
      TW2=TWIRE2
C     WRITE(1,1942) WK,WK2,DRY1,DRY2,TWIRE1,TWIRE2,CLWC,CLWCP 
C1942 FORMAT(" WK,D,TW,CW=",4F7.1,2F7.1,2F7.2)
C....... calculate wire temperature iteratively.  (This is really an
C..      approximate way of correcting for dry-air heat losses.  The
C..      circuit is supposed to maintain the wire temperature constant, 
C..      although the effective temperature of the film may still vary. 
C..      However, this updating to adjust the wire temperature has little 
C..      effect on the final values of LWC, while it keeps the zero 
C..      adjusted properly out-of-cloud.) 
C 
C....... skip this if TAS < 50 m/s, to avoid bad starting values at takeoff.
      IF(TAS.LT.50.) GOTO 838 
C....... don't update wire temperature if there is lwc present
C..      If no LWC, use slow updating (10 s time constant)
C..      (skip if probe is off, power < 4 watts)
      IF(CONC.LT.1.) THEN 
          IF(WK.GT.4.)      
     $        TWIRE1=0.95*TWIRE1+0.05*(TRF+WK*(TWIRE1-TRF)/DRY1)
          IF(WK2.GT.4.) 
     $        TWIRE2=0.95*TWIRE2+0.05*(TRF+WK2*(TWIRE2-TRF)/DRY2) 
          ENDIF 
C 
838   CONTINUE
      WCUNC=WCUN*150./(TAS/0.51444) 
      RETURN
      END 
