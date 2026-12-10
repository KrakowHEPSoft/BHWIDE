!=======================================================================
!           Interface to Les Houches Event (LHE) record.               
! Based on the code provided by Karl Ehataht from FCC-ee software group.
! Customised by Wieslaw Placzek, December 2026.
!=======================================================================

      SUBROUTINE LHEinit(UnitLHE)
*     ***************************
!------------------------------------------------------------------!
!     Initialization of LHE format file - to be called before      !
!     generation starts.
!     Ouput: UnitLHE - unit of scratch file where events in LHE    !
!                      format are written.                         !
!------------------------------------------------------------------!
!     Wtitten by: Wieslaw Placzek            Krakow, December 2026 !
!     Last update: 03.12.2026         by: WP                       !
!------------------------------------------------------------------!
      IMPLICIT NONE
      INTEGER UnitLHE,IOStatus
      OPEN(NEWUNIT = UnitLHE,STATUS = 'SCRATCH', FORM = 'FORMATTED',
     &     IOSTAT = IOStatus)
      IF (IOStatus.NE.0) THEN
         WRITE(6,*) '>>> Could not open LHE scratch file!'
         STOP 1
      ENDIF
      END
 
      SUBROUTINE LHEwrite(UnitLHE,KeyWgt)
*     ***********************************
!------------------------------------------------------------------!
!     Writing a single event to LHE format file - to be called for !
!     each generated event.                                        ! 
!     Input: UnitLHE - unit of scratch file where events in LHE    !
!                      format are written.                         !
!            KeyWgt = 0/1: unweighted/weighted event option.       !     
!------------------------------------------------------------------!
!     Wtitten by: Wieslaw Placzek            Krakow, December 2026 !
!     Last update: 03.12.2026         by: WP                       !
!------------------------------------------------------------------!
      IMPLICIT REAL*8 (A-H,O-Z) 
      INTEGER UnitLHE
      COMMON / BHPAR2 / CMSEne,amel       
      COMMON / MOMSET / p1(4),q1(4),p2(4),q2(4),
     &                  phot(100,4),nphot
      COMMON / WGTALL / wtmod,wtcrud,wttrig,wtset(300)
      SAVE
      IF (KeyWgt .EQ. 0 .OR. wtcrud*wttrig .NE. 0d0) THEN
         WgtLHE = 1d0
         IF (KeyWgt .NE. 0) WgtLHE = wtmod
         NUP = 4 + nphot
         WRITE(UnitLHE,'(A)') '<event>'
         WRITE(UnitLHE,2) NUP,1,WgtLHE,CMSEne,0d0,0d0
         WRITE(UnitLHE,3) -11,-1,0,0,0,0,
     &        p1(1),p1(2),p1(3),p1(4),amel,0d0,9d0
         WRITE(UnitLHE,3)  11,-1,0,0,0,0,
     &        q1(1),q1(2),q1(3),q1(4),amel,0d0,9d0
         WRITE(UnitLHE,3) -11, 1,1,2,0,0,
     &        p2(1),p2(2),p2(3),p2(4),amel,0d0,9d0
         WRITE(UnitLHE,3)  11, 1,1,2,0,0,
     &        q2(1),q2(2),q2(3),q2(4),amel,0d0,9d0
         DO Iphot = 1,nphot
            WRITE(UnitLHE,3) 22,1,1,2,0,0,
     &           phot(Iphot,1),phot(Iphot,2),phot(Iphot,3),
     &           phot(Iphot,4),0d0,0d0,9d0
         ENDDO
         WRITE(UnitLHE,'(A)') '</event>'
      ENDIF
 2    FORMAT(I6,1X,I6,4(1X,ES20.12))
 3    FORMAT(6I6,7(1X,ES20.12))
      END

      SUBROUTINE LHEfinish(UnitLHE,xpar)
*     **********************************
!------------------------------------------------------------------!
!     Final stage of writing LHE file: copying events from scratch !
!     file to disk file with name provided in input file.          !
!     Should be called in the postgeneration stage of BHWIDE,      !
!     after all events have been generated and cross section has   !
!     has been computed.
!     Input: UnitLHE - unit of scratch file where events in LHE    !
!                      format are written.                         !
!            xpar - array with final BHWIDE results.               !     
!------------------------------------------------------------------!
!     Wtitten by: Wieslaw Placzek            Krakow, December 2026 !
!     Last update: 09.12.2026         by: WP                       !
!------------------------------------------------------------------!
      IMPLICIT REAL*8 (A-H,O-Z) 
      INTEGER UnitLHE, UnitFin
      DIMENSION xpar(*)
      COMMON / PRNAME / ProgName
      CHARACTER*80 ProgName
      COMMON / BHPAR2 / CMSEne,amel       
! Input/Output directory path-name
      COMMON / IODIRN / InpDir,OutDir
      CHARACTER*256 InpDir,OutDir
! Les Houches Event (LHE) format file name
      COMMON / LHEFLN / LHEFile
      CHARACTER*256 LHEFile,LHELine
      CHARACTER*256 LHEfpn
      SAVE
!
      Ebeam = 0.5d0*CMSEne
      Xsec = xpar(20)
      Erel = xpar(21)
      IDWTUP = 3
      IF (KeyWgt .NE. 0) IDWTUP = 4
      LHEfpn = TRIM(OutDir)//'/'//TRIM(LHEFile)
      OPEN(NEWUNIT = UnitFin, FILE=TRIM(LHEfpn), STATUS = 'REPLACE',
     &     IOSTAT = IOStatus)
      IF (IOStatus.NE.0) THEN
         WRITE(6,*) 'Could not open LHE file: ',TRIM(LHEfpn)
         STOP 1
      ENDIF
      WRITE(6,*) '>> Please wait! Storing event data in LHE File ...'
      WRITE(UnitFin,'(A)') '<LesHouchesEvents version="1.0">'
      WRITE(UnitFin,'(A)') '<header><generator name='
     &     //TRIM(ProgName)//'/></header>'
      WRITE(UnitFin,'(A)') '<init>'
      WRITE(UnitFin,4) -11,11,Ebeam,Ebeam,0,0,0,0,IDWTUP,1
      WRITE(UnitFin,5) Xsec,Xsec*Erel,0d0,1
      WRITE(UnitFin,'(A)') '</init>'
      REWIND(UnitLHE)
 6    READ(UnitLHE,'(A)', IOSTAT = Iostat) LHEline
      IF (Iostat .EQ. 0) THEN
         WRITE(UnitFin,'(A)') TRIM(LHEline)
         GOTO 6
      ENDIF
      WRITE(UnitFin,'(A)') '</LesHouchesEvents>'
      CLOSE(UnitLHE)
      CLOSE(UnitFin)
      WRITE(6,*) '>> Done! LHE File stored in: ',TRIM(LHEfpn)
 4    FORMAT(2I8,2(1X,ES20.12),4I5,2I6)
 5    FORMAT(3(1X,ES20.12),1X,I6)
      END
