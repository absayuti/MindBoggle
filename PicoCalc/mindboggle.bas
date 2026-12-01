' Mind Boggle (matermind)
'
' V 0.36  More tweaking + game_over() messages
' V 0.35  Message box format tweak
' V 0.34  Message box reformat
' V 0.33  TEXT BOX, titles etc
' V 0.32  Draw lines/frames FOR rows + numbers
' V 0.31  Matching routines
' V 0.30  Change input TO using cursor + enter
' V 0.20  24 Nov 2026
' V 0.10  Originally a C64 program "Mind Boggle" from Gazette Disk May 1984
'         This version was ported from FreeBASIC program
' 
' 
'
' Notes:
'  1. Edit this file on PC using TEXT ediTOr e.g. Notepad++
'  2. Connect PicoCalc TO PC via USB-serial
'  3. Open terminal program e.g. Tera Term on PC @ 115200 baud (8N1)
'  4. On PicoCalc, enter: XMODEM RECEIVE "B:filename.bas"
'  5. In Tera Term, choose: File >> Transfer >> XMMODEM >> Send...
'  6. SELECT file e.g. mindboggle010.bas
'  7. Wait until transfer is done
'
'-------------------------------------------------------------------------------

SCRWID  = 320
SCRHGT  = 320
BOTTOM  = SCRHGT-12
FRCOLOR = RGB(WHITE)
BGCOLOR = RGB(BLACK)
Dim COLOR(6) = (RGB(gray), RGB(red), RGB(blue), RGB(yellow), RGB(midgreen), RGB(orange), RGB(fuchsia))
Dim answer(4), selection(4), guess(4), a(4), x(4)
Dim ROW(10)
FOR i=1 TO 10
  ROW(i) = i*30-15
Next
Dim COL(5) = (60, 110, 140, 170, 200, 240)
RADIUS  = 13
' Offsets FOR the flag/match BOX
Dim fx(3) = (0,15,0,15)
Dim fy(3) = (-7,-7,7,7)

'-------------------------------------------------------------------------------
SUB message( title$, txt$ )
	BOX 34,134,260,80,4,RGB(gray)
	BOX 30,130,260,80,2,RGB(blue),RGB(black)
	FOR i=1 TO 8
		LINE 30,130+i*2,290,130+i*2,1,RGB(blue)
	NEXT
	TEXT 160,134," "+title$+" ",CT,,,RGB(white),RGB(black)
	TEXT 160,170,txt$,CT,,,RGB(white),RGB(black)
	sfx_beep(50)
END SUB

'-------------------------------------------------------------------------------
SUB message2( title$, txt$ )
	BOX 34,214,260,80,4,RGB(gray)
	BOX 30,210,260,80,2,RGB(blue),RGB(black)
	FOR i=1 TO 8
		LINE 30,210+i*2,290,210+i*2,1,RGB(blue)
	NEXT
	TEXT 160,214," "+title$+" ",CT,,,RGB(white),RGB(black)
	TEXT 160,250,txt$,CT,,,RGB(white),RGB(black)
	sfx_beep(50)
END SUB

'-------------------------------------------------------------------------------
SUB sfx_win
  PLAY TONE 350,400: PAUSE 200
  PLAY TONE 0,0: PAUSE 50
  PLAY TONE 400,350: PAUSE 200
  PLAY TONE 0,0: PAUSE 50
  PLAY TONE 700,650: PAUSE 1000
  PLAY TONE 0,0
END SUB

'-------------------------------------------------------------------------------
SUB sfx_draw
  FOR f=400 TO 600 STEP 20
    PLAY TONE f,f: PAUSE 50
  Next
    FOR f=600 TO 400 STEP -20
    PLAY TONE f,f: PAUSE 50
  Next
  PLAY TONE 0,0
END SUB

'-------------------------------------------------------------------------------
SUB sfx_lose
  FOR f=600 TO 300 STEP -50
    PLAY TONE f,f: PAUSE 200
  Next
  PLAY TONE 0,0
END SUB

'-------------------------------------------------------------------------------
SUB sfx_beep(n)
	PLAY TONE 1000,1000
	PAUSE n
	PLAY TONE 0,0
END SUB

'-------------------------------------------------------------------------------
SUB sfx_buzz(n)
	FOR i=1 TO n/20
		PLAY TONE 400,400: PAUSE 10
		PLAY TONE 0,0: PAUSE 10
	Next
END SUB

'-------------------------------------------------------------------------------
SUB sfx_random
	FOR i=1 TO 10
		n = INT(RND() * 500) + 500
		PLAY TONE n,n
		PAUSE 50
	Next
	PLAY TONE 0,0
END SUB

'-------------------------------------------------------------------------------
SUB introduction
	CLS
	TEXT 160,100, "MIND BOGGLE", CT, 2,2
	TEXT 160,150, "Loosely based on a C64 program", CT
	TEXT 160,170, "'Mind Boggle'", CT
	TEXT 160,190, "from COMPUTE!s Gazette Disk May 1984", CT
	TEXT 160,250, "(This PicoCalc version Nov 2026)", CT
	sfx_beep(100)
	PAUSE 1000
END SUB

'-------------------------------------------------------------------------------
SUB generate_answer
	CLS
	message("MIND BOGGLE", "I AM CHOOSING 4 COLOURS NOW")
	sfx_random
	answer(1) = int(rnd(1)*6)+1
	DO
		answer(2) = int(rnd(1)*6)+1
	LOOP while answer(2) = answer(1)
	DO 
		answer(3) = int(rnd(1)*6)+1
	LOOP while answer(1)=answer(3) or answer(2)=answer(3)
	DO
		answer(4) = int(rnd(1)*6)+1
	LOOP while answer(1)=answer(4) or answer(2)=answer(4) or answer(3)=answer(4)
	sfx_random
	PAUSE 1000
END SUB

'-------------------------------------------------------------------------------
SUB setup_screen
	CLS
	FOR i=1 TO 10
		TEXT COL(0), ROW(i)-5 ,Str$(i),,,,RGB(gray)
		Line 0, i*30, SCRWID, i*30,,RGB(gray)
		FOR n=1 TO 4
			CIRCLE COL(n), ROW(i), RADIUS,,,RGB(gray)
		Next
		FOR n=0 TO 3
			CIRCLE COL(5)+fx(n), ROW(i)+fy(n), RADIUS/2,,,RGB(gray)
		Next
	Next
END SUB

'-------------------------------------------------------------------------------
SUB get_selection
	TEXT COL(0), ROW(steps)-5 ,Str$(steps),,,,RGB(green)
	' Reset & draw initial guess/selection
	FOR i=1 TO 4 
    IF steps=1 THEN 
      guess(i) = 0
    ELSE 
      guess(i) = selection(i)
    END IF
		g = guess(i)
		CIRCLE COL(i), ROW(steps), RADIUS,,,RGB(WHITE), COLOR(g)
		PAUSE 50
	Next
	sfx_beep(50)
	' Get key press and change selection accordingly
	n = 1
	DO
		k = Asc(Inkey$)
		SELECT CASE k
			CASE 128
				guess(n) = guess(n) - 1
				IF guess(n)<1 THEN guess(n) = 6
			CASE 129
				guess(n) = guess(n) + 1
				IF guess(n)>6 THEN guess(n) = 1
			CASE 130
				n = n-1
				IF n<1 THEN n = 4
			CASE 131
				n = n+1
				IF n>4 THEN n = 1
			CASE 13
				IF guess(1)=0 OR guess(2)=0 OR guess(3)=0 OR guess(4)=0 THEN
					PRINT @(50,BOTTOM) "ALL 4 COLOURS MUST BE SET";
					sfx_buzz(100)
					PAUSE 1000
					PRINT @(50,BOTTOM) "                         ";
					k = 0
				END IF
		END SELECT 
		g = guess(n) 
		CIRCLE COL(n), ROW(steps), RADIUS,,,COLOR(g), BGCOLOR
		PAUSE 50
		CIRCLE COL(n), ROW(steps), RADIUS,,,RGB(WHITE), COLOR(g)
		PAUSE 150
	LOOP Until k=13
	' Set final selection/guess
	FOR i=1 TO 4 
		selection(i) = guess(i)
  Next
END SUB


'-------------------------------------------------------------------------------
SUB find_matches
	black = 0
	white = 0
	FOR j=1 TO 4					
		x(j) = selection(j)		
		a(j) = answer(j) 	
		IF x(j) = a(j) THEN			
			black = black + 1
			x(j) = 0
			a(j) = 0
		END IF
	next j						
	FOR j=1 TO 4
		IF a(j)<>0 THEN
			match = 0
			FOR k = 1 TO 4
				IF a(j) = x(k) THEN 
					match = 1 
					x(k) = 0
					a(j) = 0
				END IF
			next k
			white = white + match
		END IF
	next j
	'PRINT "black", black, "white", white	
END SUB


'-------------------------------------------------------------------------------
SUB print_matches
	n = 0
	'PRINT @(100,BOTTOM5) "      ";
	FOR i=1 TO black
		CIRCLE COL(5)+fx(n), ROW(steps)+fy(n), RADIUS/2,,,RGB(WHITE)
		n = n+1
		PLAY TONE 1300,1500
		PAUSE(50)
		PLAY TONE 0,0
		PAUSE(100)
	next
	FOR i=1 TO white
		CIRCLE COL(5)+fx(n), ROW(steps)+fy(n), RADIUS/2,,,RGB(WHITE),RGB(WHITE)
		n = n+1
		PLAY TONE 500,700
		PAUSE(50)
		PLAY TONE 0,0
		PAUSE(100)
	next
	PAUSE(500)
END SUB


'-------------------------------------------------------------------------------
SUB game_over
	IF win = 1 THEN
		SELECT CASE steps
			CASE 1
					message("CORRECT","LUCKY GUESS!")
					sfx_win
			CASE 2, 3, 4
					message("WELL DONE","EXPERT!!!")
					sfx_win
			CASE 5, 6, 7
					message2("GOOD","PRETTY GOOD!")
					sfx_win
			CASE 8, 9
					message("OKAY", "NOT BAD!")
					sfx_win
			CASE ELSE
					message("WOAH","YOU BARELY GOT IT!")
					sfx_draw
		END SELECT
	ELSE
		message("GAME OVER","TOO BAD YOU MISSED!")
		sfx_lose
		PAUSE 2000
		message("MIND BOGGLE","10 TRIES WAS ENOUGH")
		sfx_beep(30)
		PAUSE 2000
		message("CORRECT COLORS")
		FOR n=1 TO 4
			CIRCLE COL(n), 175, RADIUS,,,RGB(WHITE), COLOR(answer(n))
			sfx_beep(30)
		next
	END IF
	PAUSE 3000
	sfx_beep(100)
END SUB

'-------------------------------------------------------------------------------
Function play_again()
	CLS
	message("MIND BOGGLE", "WANT TO PLAY AGAIN?  Y/N")
	DO
		yn$ = Inkey$
	LOOP While yn$ = ""
	IF yn$ = "n" or yn$ = "N" THEN
		play_again = 0
		message("MIND BOGGLE", "TOO BAD...")
		sfx_lose
		PAUSE 100
		CLS
	ELSE
		play_again = 1
		sfx_beep(100)
	END IF
END function


'===============================================================================
'                                   M A I N
'===============================================================================

RANDOMIZE TIMER
introduction

DO
	generate_answer
	black = 0
	white = 0
	steps = 0
	gameover = 0
	win = 0
	setup_screen
	DO		
		steps = steps+1
		get_selection
		find_matches
		print_matches
		IF black = 4 THEN
			win = 1
			gameover = 1
		END IF
		IF steps = 10 THEN
			gameover = 1
		END IF
	LOOP until gameover = 1
	game_over
	playagain = play_again()
LOOP while playagain = 1

'===============================================================================
'                                    E N D
'===============================================================================

