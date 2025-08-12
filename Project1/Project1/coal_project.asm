INCLUDE Irvine32.inc

; ==================== Constants ====================
SCREEN_WIDTH            = 80
SCREEN_HEIGHT           = 25
MAX_BULLETS             = 10
MAX_ENEMIES             = 15
MAX_ENEMY_BULLETS       = 20
MAX_NAME_LEN            = 24

PLAYER_CHAR             = '^'
ENEMY_CHAR              = 'V'
BULLET_CHAR             = '|'
EMPTY_SPACE             = ' '
BORDER_CHAR             = '*'

; Colors
WHITE   = 15
GREEN   = 10
RED     = 12
YELLOW  = 14
BLUE    = 9


; ==================== Data Section ====================
.data
highScoreMsg    BYTE "High Score: ",0

; -- Themed Instructions & Lore Strings --
instr1  db "                              -: ABOUT GAME :-                               ",0
instr2  db "                                                                             ",0
instr3  db "   In 'PakMan', relive the legendary rivalry between the PAF and IAF!        ",0
instr4  db "   As an elite PAF pilot, your mission is not air superiority, but a daring  ",0
instr5  db "   quest in the eyes of the relentless IAF patrols. Navigate through         ",0
instr6  db "   secret hangars, dodge enemy fighters, and make the nation proud!          ",0
instr7  db "                                                                             ",0
instr8  db "                        -: HONORABLE MENTIONS :-                             ",0
instr9  db "        ^ : Player (You, PAF Ace)          V : IAF Squadron Leader           ",0
instr10 db "                                                                             ",0
instr11 db "                                                                             ",0
instr12 db "                                                                             ",0
instr13 db "                             -: HOW TO PLAY :-                               ",0
instr14 db "                                                                             ",0
instr15 db "   -> Use Arrow Keys to Move                -> Avoid IAF patrols              ",0
instr16 db "   -> Shoot with Spacebar                   -> Pause/Resume with P            ",0
instr17 db "   -> Kill or be killed                      -> Lives lost if hit/enemy fire  ",0
instr18 db "                                                                             ",0
instr19 db "                       [G]ood Luck, Fly High, Bring Glory!                   ",0
instr20 db "                                                                             ",0
instr21 db "                [E] TitleScreen           [P] Play Again                      ",0
instr22 db "      Asadullah Mughal : i2222323                       Umer Sani : i222365   ",0

; Pointer table for instruction lines
instrPtrs DWORD OFFSET instr1, OFFSET instr2, OFFSET instr3, OFFSET instr4, OFFSET instr5, OFFSET instr6, \
                OFFSET instr7, OFFSET instr8, OFFSET instr9, OFFSET instr10, OFFSET instr11, OFFSET instr12, \
                OFFSET instr13, OFFSET instr14, OFFSET instr15, OFFSET instr16, OFFSET instr17, OFFSET instr18, \
                OFFSET instr19, OFFSET instr20, OFFSET instr21, OFFSET instr22

; Game State Variables
gameRunning         BYTE 1
currentLevel        BYTE 1
score               DWORD 0
lives               BYTE 3
enemiesKilled       DWORD 0              ; total kills across game
enemiesKilledThisLevel BYTE 0            ; kills needed to advance level (target = 10)

; Player Data
playerX             BYTE 40
playerY             BYTE 22
playerChar          BYTE PLAYER_CHAR
playerName          BYTE MAX_NAME_LEN+1 DUP(0)

; Prev Player Pos (for erasing)
playerPrevX         BYTE 40
playerPrevY         BYTE 22

; Bullet Arrays
bulletX             BYTE MAX_BULLETS DUP(0)
bulletY             BYTE MAX_BULLETS DUP(0)
bulletActive        BYTE MAX_BULLETS DUP(0)

; Prev Bullet States
prevBulletX         BYTE MAX_BULLETS DUP(0)
prevBulletY         BYTE MAX_BULLETS DUP(0)
prevBulletActive    BYTE MAX_BULLETS DUP(0)

; Enemy Arrays
enemyX              BYTE MAX_ENEMIES DUP(0)
enemyY              BYTE MAX_ENEMIES DUP(0)
enemyActive         BYTE MAX_ENEMIES DUP(0)
enemyDirection      BYTE MAX_ENEMIES DUP(1)  ; 1 = right, -1 = left

; Prev Enemy States
prevEnemyX          BYTE MAX_ENEMIES DUP(0)
prevEnemyY          BYTE MAX_ENEMIES DUP(0)
prevEnemyActive     BYTE MAX_ENEMIES DUP(0)

; Enemy Bullet Arrays
enemyBulletX        BYTE MAX_ENEMY_BULLETS DUP(0)
enemyBulletY        BYTE MAX_ENEMY_BULLETS DUP(0)
enemyBulletActive   BYTE MAX_ENEMY_BULLETS DUP(0)

; Prev Enemy Bullet States
prevEnemyBulletX        BYTE MAX_ENEMY_BULLETS DUP(0)
prevEnemyBulletY        BYTE MAX_ENEMY_BULLETS DUP(0)
prevEnemyBulletActive   BYTE MAX_ENEMY_BULLETS DUP(0)

; Timing Variables
lastEnemySpawn      DWORD 0
lastEnemyShoot      DWORD 0
gameSpeed           DWORD 50

; Gradual drop timing (slow/gradual; per-level profiles in SetLevelSpeeds)
lastEnemyFall       DWORD 0
enemyFallDelay      DWORD 800
enemyFallMin        DWORD 400
enemyFallAccel      DWORD 10
lastAccelTime       DWORD 0
accelPeriod         DWORD 5000

; Input handling
inputChar           BYTE 0
extendedKey         BYTE 0
lastInputTime       DWORD 0
paused              BYTE 0

; One-time static frame drawn?
drawnFrame          BYTE 0

; High Score I/O
highScoreFile       BYTE "highscores.txt",0
highScoreLine       BYTE 128 DUP(0)
scoreBuf            BYTE 16 DUP(0)
noHighScoreMsg      BYTE "High Score: (none)",13,10,0

; Progress I/O (additional file handling per rubric)
progressFile        BYTE "progress.txt",0
progressPrefix1     BYTE "Name: ",0
progressPrefix2     BYTE " Level: ",0
progressPrefix3     BYTE " Score: ",0
progressPrefix4     BYTE " TotalKills: ",0

; Messages/UI
keyPressMsg      BYTE "Press any key to continue...",0

welcomeMsg      BYTE "=== PAF vs IAF - A Fighter Jet game ===",13,10,0
enterNameMsg    BYTE "Enter your name (max 24 chars): ",0
welcomeNameMsg  BYTE 13,10,"Welcome, ",0

menuMsg         BYTE "1. Start Game",13,10,"2. Instructions",13,10,"3. Exit",13,10,0
pausedMsg       BYTE "=== PAUSED === Press 'P' to resume",0
levelMsg        BYTE "Level: ",0
scoreMsg        BYTE "Score: ",0
livesMsg        BYTE "Lives: ",0

; Short controls hint (as requested)
controlsShortMsg BYTE "P: Pause | ESC: Exit",0

gameOverMsg     BYTE "GAME OVER! Press any key to restart or ESC to quit.",13,10,0
victoryMsg      BYTE "MISSION COMPLETE! All operations cleared.",13,10,"Press any key to restart.",13,10,0

; Level-up screen messages
lvlUpTitleMsg   BYTE "=== Mission Update ===",13,10,0
advancingMsg    BYTE "Advancing to: ",0
pressDeployMsg  BYTE 13,10,"Press any key to deploy...",0

; Level names
levelName1      BYTE "Boot Camp - Recruit",0
levelName2      BYTE "Spec Ops - Veteran",0
levelName3      BYTE "Black Ops - Elite",0
levelNamePtrs   DWORD OFFSET levelName1, OFFSET levelName2, OFFSET levelName3

; ==================== Code Section ====================
.code

; -------------------- main --------------------
main PROC
    call Clrscr
WelcomeScreen:
    mov edx, OFFSET welcomeMsg
    call WriteString
    mov edx, OFFSET enterNameMsg
    call WriteString
    mov ecx, MAX_NAME_LEN
    mov edx, OFFSET playerName
    call ReadString

    ; Echo player's name on welcome screen
    mov edx, OFFSET welcomeNameMsg
    call WriteString
    mov edx, OFFSET playerName
    call WriteString
    call Crlf
    mov edx, OFFSET keyPressMsg
    call WriteString
    call ReadChar

MenuLoop:
    call Clrscr
    mov edx, OFFSET welcomeMsg
    call WriteString
    ; Show player's name on menu
    mov edx, OFFSET welcomeNameMsg
    call WriteString
    mov edx, OFFSET playerName
    call WriteString
    call Crlf

    mov edx, OFFSET menuMsg
    call WriteString
    call ReadChar
    cmp al, '1'
    je StartGame
    cmp al, '2'
    je ShowInstructions
    cmp al, '3'
    je ExitNow
    jmp MenuLoop

; -------------------- Instructions Screen --------------------
ShowInstructionsWindow PROC
    call Clrscr

    ; Render each instruction line using pointer table
    mov ecx, LENGTHOF instrPtrs   ; number of lines
    mov edi, 0                    ; index
    mov bl, 2                     ; starting row

NextRow:
    cmp edi, ecx
    jge SIWDone

    ; Color sections
    mov eax, WHITE
    cmp edi, 0
    je SetYellow
    cmp edi, 8
    je SetYellow
    cmp edi, 13
    je SetYellow
    cmp edi, 19
    je SetGreen
    cmp edi, 21
    je SetBlue
    jmp ColorReady
SetYellow:
    mov eax, YELLOW
    jmp ColorReady
SetGreen:
    mov eax, GREEN
    jmp ColorReady
SetBlue:
    mov eax, BLUE
ColorReady:
    call SetTextColor

    ; Position first (uses DH/DL), then load EDX for WriteString
    mov dh, bl
    mov dl, 4
    call Gotoxy
    mov edx, instrPtrs[edi*4]
    call WriteString

    inc bl
    inc edi
    jmp NextRow

SIWDone:
    ; Bottom prompt
    mov eax, YELLOW
    call SetTextColor
    mov dh, 24
    mov dl, 2
    call Gotoxy
    mov edx, OFFSET keyPressMsg
    call WriteString
    call ReadChar
    ret
ShowInstructionsWindow ENDP

ShowInstructions PROC
    call ShowInstructionsWindow
    ret
ShowInstructions ENDP

; -------------------- Game Loop --------------------
StartGame:
    call InitializeGame
    call LevelChangeScreen
GameLoop:
    cmp gameRunning, 0
    je EndScreen
    call HandleInput
    cmp paused, 1
    je ShowPaused
    call UpdateGame
    call RenderGame
    mov eax, gameSpeed
    call Delay
    jmp GameLoop

ShowPaused:
    mov eax, WHITE
    call SetTextColor
    mov dh, 1
    mov dl, 2
    call Gotoxy
    mov edx, OFFSET pausedMsg
    call WriteString
WaitResume:
    call ReadChar
    cmp al, 'p'
    jne WaitResume
    mov paused, 0
    ; Erase paused message
    mov dh, 1
    mov dl, 2
    call Gotoxy
    mov ecx, 32
ErasePauseMsg:
    mov al, ' '
    call WriteChar
    loop ErasePauseMsg
    jmp GameLoop

EndScreen:
    call Clrscr
    mov edx, OFFSET scoreMsg
    call WriteString
    mov eax, score
    call WriteDec
    call Crlf
    mov edx, OFFSET playerName
    call WriteString
    call Crlf
    call LoadHighScore
    mov edx, OFFSET gameOverMsg
    call WriteString
    call ReadChar
    cmp al, 27
    je ExitNow
    jmp WelcomeScreen

ExitNow:
    exit
main ENDP

; -------------------- InitializeGame --------------------
InitializeGame PROC
    pushad
    mov gameRunning, 1
    mov currentLevel, 1
    mov score, 0
    mov lives, 3
    mov enemiesKilled, 0
    mov enemiesKilledThisLevel, 0
    mov playerX, 40
    mov playerY, 22
    mov playerPrevX, 40
    mov playerPrevY, 22
    mov drawnFrame, 0

    call ClearBullets
    call ClearEnemies
    call ClearEnemyBullets
    call ClearPrevStates

    call GetMseconds
    mov ebx, eax
    call Randomize

    call SetLevelSpeeds

    popad
    ret
InitializeGame ENDP

; -------------------- SetLevelSpeeds (per-level profiles) --------------------
SetLevelSpeeds PROC
    pushad
    movzx eax, currentLevel
    cmp eax, 1
    jne @L2
    ; Level 1 (slowest)
    mov enemyFallDelay, 800
    mov enemyFallMin,   400
    mov enemyFallAccel, 10
    mov accelPeriod,   5000
    jmp @Common
@L2:
    cmp eax, 2
    jne @L3
    ; Level 2
    mov enemyFallDelay, 650
    mov enemyFallMin,   300
    mov enemyFallAccel, 10
    mov accelPeriod,   4500
    jmp @Common
@L3:
    ; Level 3
    mov enemyFallDelay, 500
    mov enemyFallMin,   250
    mov enemyFallAccel, 15
    mov accelPeriod,   4000
@Common:
    call GetMseconds
    mov lastEnemyFall, eax
    mov lastAccelTime, eax
    popad
    ret
SetLevelSpeeds ENDP

; -------------------- HandleInput --------------------
HandleInput PROC
    pushad
    call GetMseconds
    mov ebx, eax
    sub ebx, lastInputTime
    cmp ebx, 30
    jl HIEnd
    mov lastInputTime, eax

    call SafeReadKey
    cmp eax, 0
    je HIEnd

    mov al, inputChar
    mov ah, extendedKey

    cmp al, 27
    jne checkPause
    mov gameRunning, 0
    jmp HIEnd

checkPause:
    cmp al, 'p'
    jne checkSpace
    xor paused, 1
    jmp HIEnd

checkSpace:
    cmp al, 32
    jne checkArrows
    call FireBullet
    jmp HIEnd

checkArrows:
    cmp al, 0
    jne HIEnd

    cmp ah, 75
    jne checkRight
    movzx eax, playerX
    cmp eax, 1
    jle HIEnd
    dec playerX
    jmp HIEnd

checkRight:
    cmp ah, 77
    jne HIEnd
    movzx eax, playerX
    cmp eax, SCREEN_WIDTH-2
    jge HIEnd
    inc playerX

HIEnd:
    popad
    ret
HandleInput ENDP

; -------------------- SafeReadKey --------------------
SafeReadKey PROC
    call ReadKey
    mov inputChar, al
    mov extendedKey, ah
    mov eax, 1
    ret
SafeReadKey ENDP

; -------------------- FireBullet --------------------
FireBullet PROC
    pushad
    mov esi, 0
    mov ecx, MAX_BULLETS
FindEmptyBulletSlot:
    cmp esi, MAX_BULLETS
    jge FireBulletDone
    cmp bulletActive[esi], 0
    je FoundEmptySlot
    inc esi
    loop FindEmptyBulletSlot
    jmp FireBulletDone

FoundEmptySlot:
    movzx eax, playerX
    cmp eax, 1
    jl FireBulletDone
    cmp eax, SCREEN_WIDTH-2
    jg FireBulletDone

    movzx ebx, playerY
    cmp ebx, 1
    jl FireBulletDone
    cmp ebx, SCREEN_HEIGHT-3
    jg FireBulletDone

    mov bulletX[esi], al
    dec ebx
    mov bulletY[esi], bl
    mov bulletActive[esi], 1

FireBulletDone:
    popad
    ret
FireBullet ENDP

; -------------------- UpdateGame --------------------
UpdateGame PROC
    pushad
    call UpdateEnemyFallTimer
    call UpdateBullets
    call UpdateEnemies
    call UpdateEnemyBullets
    call SpawnEnemies
    call EnemyShoot
    call CheckCollisions
    call CheckLevelByScore      ; now kills-based progression
    popad
    ret
UpdateGame ENDP

; -------------------- Level by Kills (10 per level) --------------------
; If enemiesKilledThisLevel >= 10 -> next level (until level 3). On level 3 after 10 kills -> Victory.
CheckLevelByScore PROC
    pushad
    movzx eax, enemiesKilledThisLevel
    cmp eax, 10
    jl @Done

    ; Threshold reached
    mov enemiesKilledThisLevel, 0

    movzx ecx, currentLevel
    cmp ecx, 3
    jl @LevelUp
    ; Already at level 3 -> victory on threshold
    call SaveProgress           ; save final progress snapshot
    call Victory
    jmp @Done

@LevelUp:
    inc currentLevel
    add score, 25               ; level completion bonus
    call SetLevelSpeeds
    call SaveProgress           ; save progress each level-up
    call LevelChangeScreen
    mov drawnFrame, 0
@Done:
    popad
    ret
CheckLevelByScore ENDP

; -------------------- Level Change Screen --------------------
LevelChangeScreen PROC
    pushad
    call Clrscr
    mov eax, YELLOW
    call SetTextColor
    mov edx, OFFSET lvlUpTitleMsg
    call WriteString
    call Crlf

    mov edx, OFFSET advancingMsg
    call WriteString

    ; Print level number and name
    movzx eax, currentLevel
    call WriteDec

    mov al, ' '
    call WriteChar
    mov al, '-'
    call WriteChar
    mov al, ' '
    call WriteChar

    ; get name ptr in EDX and print
    call GetCurrentLevelNamePtr
    call WriteString
    call Crlf

    mov edx, OFFSET pressDeployMsg
    call WriteString

    ; Wait for any key
    call ReadChar

    ; After this, redraw static frame on next render
    mov drawnFrame, 0
    popad
    ret
LevelChangeScreen ENDP

; GetCurrentLevelNamePtr: returns EDX = pointer to name string
GetCurrentLevelNamePtr PROC
    movzx ecx, currentLevel
    dec ecx
    mov edx, levelNamePtrs[ecx*4]
    ret
GetCurrentLevelNamePtr ENDP

; -------------------- UpdateEnemyFallTimer --------------------
UpdateEnemyFallTimer PROC
    pushad
    call GetMseconds
    mov ebx, eax

    ; Step down if enough time elapsed
    mov eax, ebx
    sub eax, lastEnemyFall
    mov edx, enemyFallDelay
    cmp eax, edx
    jl @CheckAccel
    call StepEnemiesDown
    mov lastEnemyFall, ebx

@CheckAccel:
    ; Gradually accelerate
    call GetMseconds
    mov ebx, eax
    mov eax, ebx
    sub eax, lastAccelTime
    mov edx, accelPeriod
    cmp eax, edx
    jl @Done

    mov eax, enemyFallDelay
    mov ecx, enemyFallAccel
    sub eax, ecx
    cmp eax, enemyFallMin
    jge @SetNewDelay
    mov eax, enemyFallMin
@SetNewDelay:
    mov enemyFallDelay, eax
    mov lastAccelTime, ebx
@Done:
    popad
    ret
UpdateEnemyFallTimer ENDP

; Step each active enemy down one row, handle bottom + life
StepEnemiesDown PROC
    pushad
    mov esi, 0
    mov ecx, MAX_ENEMIES
@Loop:
    cmp enemyActive[esi], 0
    je @Next
    call MoveEnemyVertical
@Next:
    inc esi
    loop @Loop
    popad
    ret
StepEnemiesDown ENDP

; -------------------- UpdateBullets --------------------
UpdateBullets PROC
    pushad
    mov esi, 0
    mov ecx, MAX_BULLETS
UpdateBulletLoop:
    cmp esi, MAX_BULLETS
    jge UpdateBulletsDone
    cmp bulletActive[esi], 0
    je NextBulletUpdate

    movzx eax, bulletY[esi]
    cmp eax, 1
    jle DeactivateBullet
    dec eax
    mov bulletY[esi], al
    jmp NextBulletUpdate

DeactivateBullet:
    mov bulletActive[esi], 0

NextBulletUpdate:
    inc esi
    loop UpdateBulletLoop

UpdateBulletsDone:
    popad
    ret
UpdateBullets ENDP

; -------------------- SpawnEnemies (timed) --------------------
SpawnEnemies PROC
    pushad
    call GetMseconds
    mov ebx, eax
    sub ebx, lastEnemySpawn

    ; Slower spawn: L1=3000ms, L2=2500ms, L3=2000ms
    mov eax, 3000
    movzx ecx, currentLevel
    cmp ecx, 2
    jne CheckLevel3Spawn
    mov eax, 2500
    jmp CheckSpawnTime
CheckLevel3Spawn:
    cmp ecx, 3
    jne CheckSpawnTime
    mov eax, 2000
CheckSpawnTime:
    cmp ebx, eax
    jl SpawnComplete

    call FindAndCreateEnemy

SpawnComplete:
    popad
    ret
SpawnEnemies ENDP

FindAndCreateEnemy PROC
    pushad
    mov ecx, MAX_ENEMIES
    mov esi, 0
FindEmptyEnemySlot:
    cmp enemyActive[esi], 0
    je CreateNewEnemy
    inc esi
    loop FindEmptyEnemySlot
    jmp CreateEnemyDone

CreateNewEnemy:
    mov eax, SCREEN_WIDTH-4
    call RandomRange
    add eax, 2
    mov enemyX[esi], al
    mov enemyY[esi], 1
    mov enemyActive[esi], 1
    call SetEnemyDirection

    call GetMseconds
    mov lastEnemySpawn, eax

CreateEnemyDone:
    popad
    ret
FindAndCreateEnemy ENDP

SetEnemyDirection PROC
    pushad
    movzx eax, currentLevel
    cmp eax, 1
    je SetDirectionZero
    mov eax, 2
    call RandomRange
    cmp eax, 0
    je SetDirectionLeft
    mov enemyDirection[esi], 1
    jmp SetDirectionComplete
SetDirectionLeft:
    mov enemyDirection[esi], -1
    jmp SetDirectionComplete
SetDirectionZero:
    mov enemyDirection[esi], 0
SetDirectionComplete:
    popad
    ret
SetEnemyDirection ENDP

; -------------------- Update Enemies (horizontal only) --------------------
UpdateEnemies PROC
    pushad
    mov ecx, MAX_ENEMIES
    mov esi, 0
UpdateEnemyLoop:
    cmp enemyActive[esi], 0
    je NextEnemyUpdate
    call MoveEnemyHorizontal
NextEnemyUpdate:
    inc esi
    loop UpdateEnemyLoop
    popad
    ret
UpdateEnemies ENDP

MoveEnemyVertical PROC
    pushad
    movzx eax, enemyY[esi]
    inc eax
    cmp eax, SCREEN_HEIGHT-3
    jge RemoveEnemy
    mov enemyY[esi], al
    jmp VerticalMoveDone
RemoveEnemy:
    mov enemyActive[esi], 0
    dec lives
VerticalMoveDone:
    popad
    ret
MoveEnemyVertical ENDP

MoveEnemyHorizontal PROC
    pushad
    movzx eax, currentLevel
    cmp eax, 1
    je HorizontalMoveDone
    movzx eax, enemyX[esi]
    movsx ebx, enemyDirection[esi]
    add eax, ebx
    cmp eax, 1
    jle BounceEnemyRight
    cmp eax, SCREEN_WIDTH-2
    jge BounceEnemyLeft
    mov enemyX[esi], al
    call CheckRandomDirectionChange
    jmp HorizontalMoveDone
BounceEnemyRight:
    mov enemyDirection[esi], 1
    mov enemyX[esi], 2
    jmp HorizontalMoveDone
BounceEnemyLeft:
    mov enemyDirection[esi], -1
    mov enemyX[esi], SCREEN_WIDTH-3
HorizontalMoveDone:
    popad
    ret
MoveEnemyHorizontal ENDP

CheckRandomDirectionChange PROC
    pushad
    movzx eax, currentLevel
    cmp eax, 3
    jne RandomChangeDone
    mov eax, 100
    call RandomRange
    cmp eax, 2
    jg RandomChangeDone
    mov eax, 2
    call RandomRange
    cmp eax, 0
    je SetRandomLeft
    mov enemyDirection[esi], 1
    jmp RandomChangeDone
SetRandomLeft:
    mov enemyDirection[esi], -1
RandomChangeDone:
    popad
    ret
CheckRandomDirectionChange ENDP

; -------------------- Enemy Shooting (slower per level) --------------------
EnemyShoot PROC
    pushad
    call GetMseconds
    mov ebx, eax
    sub ebx, lastEnemyShoot
    call GetShootDelay
    cmp ebx, eax
    jl EnemyShootComplete
    call FindShootingEnemyAndFire
EnemyShootComplete:
    popad
    ret
EnemyShoot ENDP

GetShootDelay PROC
    ; L1=4500ms, L2=3500ms, L3=2500ms
    mov eax, 4500
    movzx ecx, currentLevel
    cmp ecx, 2
    jne CheckLevel3ShootDelay
    mov eax, 3500
    jmp ShootDelayDone
CheckLevel3ShootDelay:
    cmp ecx, 3
    jne ShootDelayDone
    mov eax, 2500
ShootDelayDone:
    ret
GetShootDelay ENDP

FindShootingEnemyAndFire PROC
    pushad
    mov eax, MAX_ENEMIES
    call RandomRange
    mov esi, eax
    mov ecx, MAX_ENEMIES
FindActiveShooter:
    cmp enemyActive[esi], 1
    je ShooterFound
    inc esi
    cmp esi, MAX_ENEMIES
    jl NoShooterWrap
    mov esi, 0
NoShooterWrap:
    loop FindActiveShooter
    jmp FireEnemyBulletDone
ShooterFound:
    call CreateEnemyBullet
    call GetMseconds
    mov lastEnemyShoot, eax
FireEnemyBulletDone:
    popad
    ret
FindShootingEnemyAndFire ENDP

CreateEnemyBullet PROC
    pushad
    push esi
    mov ecx, MAX_ENEMY_BULLETS
    mov esi, 0
FindEmptyEnemyBulletSlot:
    cmp enemyBulletActive[esi], 0
    je CreateBullet
    inc esi
    loop FindEmptyEnemyBulletSlot
    pop esi
    jmp CreateBulletDone
CreateBullet:
    pop ebx
    mov al, enemyX[ebx]
    mov enemyBulletX[esi], al
    mov al, enemyY[ebx]
    inc al
    mov enemyBulletY[esi], al
    mov enemyBulletActive[esi], 1
CreateBulletDone:
    popad
    ret
CreateEnemyBullet ENDP

; -------------------- Collision Checks --------------------
CheckCollisions PROC
    pushad
    call CheckBulletEnemyCollisions
    call CheckEnemyBulletPlayerCollisions
    cmp lives, 0
    jg CollisionsDone
    call GameOver
CollisionsDone:
    popad
    ret
CheckCollisions ENDP

CheckBulletEnemyCollisions PROC
    pushad
    mov ecx, MAX_BULLETS
    mov esi, 0
CheckBulletLoop:
    cmp esi, MAX_BULLETS
    jge BulletCollisionsDone
    cmp bulletActive[esi], 0
    je NextBulletCheck
    push esi
    call CheckBulletAgainstEnemies
    pop esi
NextBulletCheck:
    inc esi
    loop CheckBulletLoop
BulletCollisionsDone:
    popad
    ret
CheckBulletEnemyCollisions ENDP

CheckBulletAgainstEnemies PROC
    pushad
    mov ecx, MAX_ENEMIES
    mov edi, 0
CheckEnemyLoop:
    cmp edi, MAX_ENEMIES
    jge EnemyCollisionsDone
    cmp enemyActive[edi], 0
    je NextEnemyCheck

    movzx eax, bulletX[esi]
    movzx ebx, bulletY[esi]
    movzx ecx, enemyX[edi]
    movzx edx, enemyY[edi]

    sub eax, ecx
    cmp eax, -1
    jl NextEnemyCheck
    cmp eax, 1
    jg NextEnemyCheck

    sub ebx, edx
    cmp ebx, -1
    jl NextEnemyCheck
    cmp ebx, 1
    jg NextEnemyCheck

    ; hit
    mov bulletActive[esi], 0
    mov enemyActive[edi], 0
    add score, 10
    inc enemiesKilled
    inc enemiesKilledThisLevel

NextEnemyCheck:
    inc edi
    loop CheckEnemyLoop
EnemyCollisionsDone:
    popad
    ret
CheckBulletAgainstEnemies ENDP

CheckEnemyBulletPlayerCollisions PROC
    pushad
    mov ecx, MAX_ENEMY_BULLETS
    mov esi, 0
CheckEnemyBulletLoop:
    cmp esi, MAX_ENEMY_BULLETS
    jge EnemyBulletCollisionsDone
    cmp enemyBulletActive[esi], 0
    je NextEnemyBulletCheck

    movzx eax, enemyBulletX[esi]
    movzx ebx, enemyBulletY[esi]
    movzx ecx, playerX
    movzx edx, playerY

    cmp eax, ecx
    jne NextEnemyBulletCheck
    cmp ebx, edx
    jne NextEnemyBulletCheck

    ; player hit
    mov enemyBulletActive[esi], 0
    dec lives

NextEnemyBulletCheck:
    inc esi
    loop CheckEnemyBulletLoop
EnemyBulletCollisionsDone:
    popad
    ret
CheckEnemyBulletPlayerCollisions ENDP

; -------------------- Render (no full clear each frame) --------------------
RenderGame PROC
    pushad

    ; Draw static frame once
    cmp drawnFrame, 1
    je FrameReady
    call DrawStaticFrame
    mov drawnFrame, 1

FrameReady:
    ; 1) Erase previous positions

    ; Erase previous player
    movzx edx, playerPrevY
    shl edx, 8
    movzx eax, playerPrevX
    or edx, eax
    call Gotoxy
    mov eax, WHITE
    call SetTextColor
    mov al, ' '
    call WriteChar

    ; Erase previous bullets
    mov esi, 0
    mov ecx, MAX_BULLETS
ErasePrevBullets:
    cmp prevBulletActive[esi], 1
    jne NextErasePrevBullet
    movzx edx, prevBulletY[esi]
    shl edx, 8
    movzx eax, prevBulletX[esi]
    or edx, eax
    call Gotoxy
    mov al, ' '
    call WriteChar
NextErasePrevBullet:
    inc esi
    loop ErasePrevBullets

    ; Erase previous enemies
    mov esi, 0
    mov ecx, MAX_ENEMIES
ErasePrevEnemies:
    cmp prevEnemyActive[esi], 1
    jne NextErasePrevEnemy
    movzx edx, prevEnemyY[esi]
    shl edx, 8
    movzx eax, prevEnemyX[esi]
    or edx, eax
    call Gotoxy
    mov al, ' '
    call WriteChar
NextErasePrevEnemy:
    inc esi
    loop ErasePrevEnemies

    ; Erase previous enemy bullets
    mov esi, 0
    mov ecx, MAX_ENEMY_BULLETS
ErasePrevEnemyBullets:
    cmp prevEnemyBulletActive[esi], 1
    jne NextErasePrevEnemyBullet
    movzx edx, prevEnemyBulletY[esi]
    shl edx, 8
    movzx eax, prevEnemyBulletX[esi]
    or edx, eax
    call Gotoxy
    mov al, ' '
    call WriteChar
NextErasePrevEnemyBullet:
    inc esi
    loop ErasePrevEnemyBullets

    ; 2) Draw current positions

    ; Draw player
    movzx edx, playerY
    shl edx, 8
    movzx eax, playerX
    or edx, eax
    call Gotoxy
    mov eax, GREEN
    call SetTextColor
    mov al, PLAYER_CHAR
    call WriteChar

    ; Draw bullets
    mov esi, 0
    mov ecx, MAX_BULLETS
DrawBullets:
    cmp bulletActive[esi], 0
    je NextBulletDraw
    movzx edx, bulletY[esi]
    shl edx, 8
    movzx eax, bulletX[esi]
    or edx, eax
    call Gotoxy
    mov eax, YELLOW
    call SetTextColor
    mov al, BULLET_CHAR
    call WriteChar
NextBulletDraw:
    inc esi
    loop DrawBullets

    ; Draw enemies
    mov esi, 0
    mov ecx, MAX_ENEMIES
DrawEnemies:
    cmp enemyActive[esi], 0
    je NextEnemyDraw
    movzx edx, enemyY[esi]
    shl edx, 8
    movzx eax, enemyX[esi]
    or edx, eax
    call Gotoxy
    mov eax, BLUE          ; IAF enemies in BLUE
    call SetTextColor
    mov al, ENEMY_CHAR
    call WriteChar
NextEnemyDraw:
    inc esi
    loop DrawEnemies

    ; Draw enemy bullets
    mov esi, 0
    mov ecx, MAX_ENEMY_BULLETS
DrawEnemyBullets:
    cmp enemyBulletActive[esi], 0
    je NextEnemyBulletDraw
    movzx edx, enemyBulletY[esi]
    shl edx, 8
    movzx eax, enemyBulletX[esi]
    or edx, eax
    call Gotoxy
    mov eax, RED
    call SetTextColor
    mov al, BULLET_CHAR
    call WriteChar
NextEnemyBulletDraw:
    inc esi
    loop DrawEnemyBullets

    ; 3) Update UI
    call DrawUI

    ; 4) Save current positions as previous

    mov al, playerX
    mov playerPrevX, al
    mov al, playerY
    mov playerPrevY, al

    mov esi, 0
    mov ecx, MAX_BULLETS
SavePrevBullets:
    mov al, bulletX[esi]
    mov prevBulletX[esi], al
    mov al, bulletY[esi]
    mov prevBulletY[esi], al
    mov al, bulletActive[esi]
    mov prevBulletActive[esi], al
    inc esi
    loop SavePrevBullets

    mov esi, 0
    mov ecx, MAX_ENEMIES
SavePrevEnemies:
    mov al, enemyX[esi]
    mov prevEnemyX[esi], al
    mov al, enemyY[esi]
    mov prevEnemyY[esi], al
    mov al, enemyActive[esi]
    mov prevEnemyActive[esi], al
    inc esi
    loop SavePrevEnemies

    mov esi, 0
    mov ecx, MAX_ENEMY_BULLETS
SavePrevEnemyBullets:
    mov al, enemyBulletX[esi]
    mov prevEnemyBulletX[esi], al
    mov al, enemyBulletY[esi]
    mov prevEnemyBulletY[esi], al
    mov al, enemyBulletActive[esi]
    mov prevEnemyBulletActive[esi], al
    inc esi
    loop SavePrevEnemyBullets

    mov eax, WHITE
    call SetTextColor

    popad
    ret
RenderGame ENDP

; -------------------- DrawUI (colored, minimal HUD) --------------------
; Target line:
;  Level: 1 - Boot Camp - Recruit  Score: 0  Lives: 3 P: Pause | ESC: Exit
DrawUI PROC
    pushad
    ; Clear status line
    mov dh, SCREEN_HEIGHT-1
    mov dl, 0
    call Gotoxy
    mov eax, WHITE
    call SetTextColor
    mov ecx, SCREEN_WIDTH
ClrUILoop:
    mov al, ' '
    call WriteChar
    loop ClrUILoop

    ; Begin HUD line
    mov dh, SCREEN_HEIGHT-1
    mov dl, 1
    call Gotoxy

    ; "Level: "
    mov eax, YELLOW
    call SetTextColor
    mov edx, OFFSET levelMsg
    call WriteString

    ; level number
    mov eax, GREEN
    call SetTextColor
    movzx eax, currentLevel
    call WriteDec

    ; " - "
    mov eax, WHITE
    call SetTextColor
    mov al, ' '
    call WriteChar
    mov al, '-'
    call WriteChar
    mov al, ' '
    call WriteChar

    ; level name
    mov eax, BLUE
    call SetTextColor
    call GetCurrentLevelNamePtr
    call WriteString

    ; "  Score: "
    mov eax, WHITE
    call SetTextColor
    mov al, ' '
    call WriteChar
    mov al, ' '
    call WriteChar
    mov eax, YELLOW
    call SetTextColor
    mov edx, OFFSET scoreMsg
    call WriteString

    mov eax, GREEN
    call SetTextColor
    mov eax, score
    call WriteDec

    ; "  Lives: "
    mov eax, WHITE
    call SetTextColor
    mov al, ' '
    call WriteChar
    mov al, ' '
    call WriteChar
    mov eax, YELLOW
    call SetTextColor
    mov edx, OFFSET livesMsg
    call WriteString

    movzx eax, lives
    cmp eax, 1
    jne LivesGreen
    mov eax, RED
    call SetTextColor
    movzx eax, lives
    call WriteDec
    jmp AfterLives
LivesGreen:
    mov eax, GREEN
    call SetTextColor
    movzx eax, lives
    call WriteDec
AfterLives:

    ; Controls hint at fixed column to avoid overlap
    mov dh, SCREEN_HEIGHT-1
    mov dl, 60
    call Gotoxy
    mov eax, WHITE
    call SetTextColor
    mov edx, OFFSET controlsShortMsg
    call WriteString

    popad
    ret
DrawUI ENDP

; -------------------- DrawStaticFrame --------------------
DrawStaticFrame PROC
    pushad
    mov eax, WHITE
    call SetTextColor

    ; Top border
    mov dh, 0
    mov dl, 0
    call Gotoxy
    mov ecx, SCREEN_WIDTH
    mov al, BORDER_CHAR
TopBorderLoop:
    call WriteChar
    loop TopBorderLoop

    ; Side borders 1..SCREEN_HEIGHT-3
    mov ebx, 1
SideBordersLoop:
    mov dh, bl
    mov dl, 0
    call Gotoxy
    mov al, BORDER_CHAR
    call WriteChar

    mov dl, SCREEN_WIDTH-1
    call Gotoxy
    mov al, BORDER_CHAR
    call WriteChar

    inc ebx
    cmp ebx, SCREEN_HEIGHT-2
    jl SideBordersLoop

    ; Bottom border
    mov dh, SCREEN_HEIGHT-2
    mov dl, 0
    call Gotoxy
    mov ecx, SCREEN_WIDTH
    mov al, BORDER_CHAR
BottomBorderLoop:
    call WriteChar
    loop BottomBorderLoop

    ; Clear interior
    mov ebx, 1
ClearRowsLoop:
    mov dh, bl
    mov dl, 1
    call Gotoxy
    mov ecx, SCREEN_WIDTH-2
ClearColsLoop:
    mov al, ' '
    call WriteChar
    loop ClearColsLoop
    inc ebx
    cmp ebx, SCREEN_HEIGHT-2
    jl ClearRowsLoop

    call DrawUI
    popad
    ret
DrawStaticFrame ENDP

; -------------------- GameOver/Victory --------------------
GameOver PROC
    pushad
    mov gameRunning, 0
    call SaveHighScore
    call SaveProgress
    call Clrscr
    mov eax, RED
    call SetTextColor
    mov edx, OFFSET gameOverMsg
    call WriteString
    mov edx, OFFSET scoreMsg
    call WriteString
    mov eax, score
    call WriteDec
    call Crlf
    mov edx, OFFSET playerName
    call WriteString
    call Crlf
    call LoadHighScore
    call ReadChar
    cmp al, 27
    je GameOverExit
    call InitializeGame
GameOverExit:
    popad
    ret
GameOver ENDP

Victory PROC
    pushad
    mov gameRunning, 0
    call SaveHighScore
    call SaveProgress
    call Clrscr
    mov eax, GREEN
    call SetTextColor
    mov edx, OFFSET victoryMsg
    call WriteString
    mov edx, OFFSET scoreMsg
    call WriteString
    mov eax, score
    call WriteDec
    call Crlf
    mov edx, OFFSET playerName
    call WriteString
    call Crlf
    call LoadHighScore
    call ReadChar
    call InitializeGame
    popad
    ret
Victory ENDP

; -------------------- Utilities: Clear arrays --------------------
ClearBullets PROC
    pushad
    mov ecx, MAX_BULLETS
    mov esi, 0
CBLoop:
    mov bulletActive[esi], 0
    mov bulletX[esi], 0
    mov bulletY[esi], 0
    inc esi
    loop CBLoop
    popad
    ret
ClearBullets ENDP

ClearEnemies PROC
    pushad
    mov ecx, MAX_ENEMIES
    mov esi, 0
CELoop:
    mov enemyActive[esi], 0
    mov enemyX[esi], 0
    mov enemyY[esi], 0
    mov enemyDirection[esi], 0
    inc esi
    loop CELoop
    popad
    ret
ClearEnemies ENDP

ClearEnemyBullets PROC
    pushad
    mov ecx, MAX_ENEMY_BULLETS
    mov esi, 0
CEBLoop:
    mov enemyBulletActive[esi], 0
    mov enemyBulletX[esi], 0
    mov enemyBulletY[esi], 0
    inc esi
    loop CEBLoop
    popad
    ret
ClearEnemyBullets ENDP

ClearPrevStates PROC
    pushad
    ; Bullets
    mov ecx, MAX_BULLETS
    mov esi, 0
CPS1:
    mov prevBulletActive[esi], 0
    mov prevBulletX[esi], 0
    mov prevBulletY[esi], 0
    inc esi
    loop CPS1

    ; Enemies
    mov ecx, MAX_ENEMIES
    mov esi, 0
CPS2:
    mov prevEnemyActive[esi], 0
    mov prevEnemyX[esi], 0
    mov prevEnemyY[esi], 0
    inc esi
    loop CPS2

    ; Enemy bullets
    mov ecx, MAX_ENEMY_BULLETS
    mov esi, 0
CPS3:
    mov prevEnemyBulletActive[esi], 0
    mov prevEnemyBulletX[esi], 0
    mov prevEnemyBulletY[esi], 0
    inc esi
    loop CPS3

    ; Player prev
    mov al, playerX
    mov playerPrevX, al
    mov al, playerY
    mov playerPrevY, al

    popad
    ret
ClearPrevStates ENDP

; -------------------- High Score I/O helpers (with level persistence) --------------------
BuildHighScoreLine PROC
    ; Returns: EDX = pointer to buffer (highScoreLine), ECX = length (bytes)
    pushad
    ; Zero buffer
    mov ecx, SIZEOF highScoreLine
    mov edi, OFFSET highScoreLine
    mov al, 0
    rep stosb

    ; Copy name
    mov esi, OFFSET playerName
    mov edi, OFFSET highScoreLine
CopyNameLoop:
    mov al, [esi]
    cmp al, 0
    je NameCopied
    mov [edi], al
    inc esi
    inc edi
    jmp CopyNameLoop
NameCopied:
    mov al, ' '
    mov [edi], al
    inc edi

    ; Convert score to decimal in scoreBuf
    push edi
    mov eax, score
    call UIntToStr          ; returns EDX, ECX
    mov esi, edx
    mov ebx, ecx
CopyScoreLoop:
    cmp ebx, 0
    je ScoreCopied
    mov al, [esi]
    mov [edi], al
    inc esi
    inc edi
    dec ebx
    jmp CopyScoreLoop
ScoreCopied:
    pop edi

    ; Append " L:<level>"
    mov al, ' '
    mov [edi], al
    inc edi
    mov al, 'L'
    mov [edi], al
    inc edi
    mov al, ':'
    mov [edi], al
    inc edi

    ; Convert currentLevel to decimal and append
    push edi
    xor eax, eax
    mov al, currentLevel
    call UIntToStr          ; returns EDX, ECX
    mov esi, edx
    mov ebx, ecx
CopyLvlLoop:
    cmp ebx, 0
    je LvlCopied
    mov al, [esi]
    mov [edi], al
    inc esi
    inc edi
    dec ebx
    jmp CopyLvlLoop
LvlCopied:
    pop edi

    ; CRLF
    mov BYTE PTR [edi], 13
    inc edi
    mov BYTE PTR [edi], 10
    inc edi

    mov edx, OFFSET highScoreLine
    mov ecx, edi
    sub ecx, edx

    mov [esp+28], edx    ; EDX out
    mov [esp+16], ecx    ; ECX out
    popad
    ret
BuildHighScoreLine ENDP

UIntToStr PROC
    pushad
    ; zero buffer
    mov ecx, SIZEOF scoreBuf
    mov edi, OFFSET scoreBuf
    mov al, 0
    rep stosb

    mov eax, [esp+32]
    mov ebx, 10
    mov edi, OFFSET scoreBuf + 15
    mov BYTE PTR [edi], 0
    dec edi
    cmp eax, 0
    jne UTSLoop
    mov BYTE PTR [edi], '0'
    jmp UTSDone
UTSLoop:
    xor edx, edx
    div ebx
    add dl, '0'
    mov [edi], dl
    dec edi
    test eax, eax
    jnz UTSLoop
    inc edi
UTSDone:
    mov edx, edi
    mov ecx, 0
LenLoop:
    cmp BYTE PTR [edx+ecx], 0
    je LenDone
    inc ecx
    jmp LenLoop
LenDone:
    mov [esp+28], edx
    mov [esp+16], ecx
    popad
    ret
UIntToStr ENDP

SaveHighScore PROC
    pushad
    call BuildHighScoreLine
    mov esi, edx
    mov edi, ecx

    mov edx, OFFSET highScoreFile
    call CreateOutputFile
    cmp eax, -1
    je SHSExit
    mov ebx, eax

    mov eax, ebx
    mov edx, esi
    mov ecx, edi
    call WriteToFile

    mov eax, ebx
    call CloseFile
SHSExit:
    popad
    ret
SaveHighScore ENDP

LoadHighScore PROC
    pushad
    mov edx, OFFSET highScoreFile
    call OpenInputFile
    cmp eax, -1
    je NoHigh
    mov ebx, eax

    mov eax, ebx
    mov edx, OFFSET highScoreLine
    mov ecx, SIZEOF highScoreLine - 1
    call ReadFromFile
    mov ebp, eax
    mov eax, ebp
    mov BYTE PTR [highScoreLine+eax], 0

    mov edx, OFFSET highScoreMsg
    call WriteString
    mov edx, OFFSET highScoreLine
    call WriteString
    call Crlf

    mov eax, ebx
    call CloseFile
    jmp LHSExit
NoHigh:
    mov edx, OFFSET noHighScoreMsg
    call WriteString
LHSExit:
    popad
    ret
LoadHighScore ENDP

; -------------------- Additional File Handling: SaveProgress --------------------
; Writes a single-line snapshot of progress to "progress.txt":
; "Name: <name> Level: <currentLevel> Score: <score> TotalKills: <enemiesKilled>"
SaveProgress PROC
    pushad
    ; Build line in highScoreLine buffer
    mov ecx, SIZEOF highScoreLine
    mov edi, OFFSET highScoreLine
    mov al, 0
    rep stosb
    mov edi, OFFSET highScoreLine

    ; "Name: "
    mov esi, OFFSET progressPrefix1
SP_CopyP1:
    mov al, [esi]
    cmp al, 0
    je SP_AfterP1
    mov [edi], al
    inc esi
    inc edi
    jmp SP_CopyP1
SP_AfterP1:
    ; player name
    mov esi, OFFSET playerName
SP_CopyName:
    mov al, [esi]
    cmp al, 0
    je SP_AfterName
    mov [edi], al
    inc esi
    inc edi
    jmp SP_CopyName
SP_AfterName:

    ; " Level: "
    mov esi, OFFSET progressPrefix2
SP_CopyP2:
    mov al, [esi]
    cmp al, 0
    je SP_AfterP2
    mov [edi], al
    inc esi
    inc edi
    jmp SP_CopyP2
SP_AfterP2:
    ; currentLevel -> decimal
    push edi
    xor eax, eax
    mov al, currentLevel
    call UIntToStr
    mov esi, edx
    mov ebx, ecx
SP_CopyLvl:
    cmp ebx, 0
    je SP_AfterLvl
    mov al, [esi]
    mov [edi], al
    inc esi
    inc edi
    dec ebx
    jmp SP_CopyLvl
SP_AfterLvl:
    pop edi

    ; " Score: "
    mov esi, OFFSET progressPrefix3
SP_CopyP3:
    mov al, [esi]
    cmp al, 0
    je SP_AfterP3
    mov [edi], al
    inc esi
    inc edi
    jmp SP_CopyP3
SP_AfterP3:
    ; score -> decimal
    push edi
    mov eax, score
    call UIntToStr
    mov esi, edx
    mov ebx, ecx
SP_CopyScore:
    cmp ebx, 0
    je SP_AfterScore
    mov al, [esi]
    mov [edi], al
    inc esi
    inc edi
    dec ebx
    jmp SP_CopyScore
SP_AfterScore:
    pop edi

    ; " TotalKills: "
    mov esi, OFFSET progressPrefix4
SP_CopyP4:
    mov al, [esi]
    cmp al, 0
    je SP_AfterP4
    mov [edi], al
    inc esi
    inc edi
    jmp SP_CopyP4
SP_AfterP4:
    ; enemiesKilled -> decimal
    push edi
    mov eax, enemiesKilled
    call UIntToStr
    mov esi, edx
    mov ebx, ecx
SP_CopyKills:
    cmp ebx, 0
    je SP_AfterKills
    mov al, [esi]
    mov [edi], al
    inc esi
    inc edi
    dec ebx
    jmp SP_CopyKills
SP_AfterKills:
    pop edi

    ; CRLF
    mov BYTE PTR [edi], 13
    inc edi
    mov BYTE PTR [edi], 10
    inc edi

    ; Write buffer to file (overwrite)
    mov edx, OFFSET progressFile
    call CreateOutputFile
    cmp eax, -1
    je SP_Done
    mov ebx, eax

    mov eax, ebx
    mov edx, OFFSET highScoreLine
    mov ecx, edi
    sub ecx, edx
    call WriteToFile

    mov eax, ebx
    call CloseFile
SP_Done:
    popad
    ret
SaveProgress ENDP

; -------------------- Update Enemy Bullets --------------------
UpdateEnemyBullets PROC
    pushad
    mov ecx, MAX_ENEMY_BULLETS
    mov esi, 0
UpdateEnemyBulletLoop:
    cmp enemyBulletActive[esi], 0
    je NextEnemyBullet
    ; Move bullet down one row
    movzx eax, enemyBulletY[esi]
    inc eax
    ; Stop at the row above the bottom border
    cmp eax, SCREEN_HEIGHT-2
    jge DeactivateEnemyBullet
    mov enemyBulletY[esi], al
    jmp NextEnemyBullet
DeactivateEnemyBullet:
    mov enemyBulletActive[esi], 0
NextEnemyBullet:
    inc esi
    loop UpdateEnemyBulletLoop
    popad
    ret
UpdateEnemyBullets ENDP

END main
