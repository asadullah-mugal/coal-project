; Space Ship Battle Game - x86 Assembly Language
; Using MASM32 and Irvine32 Library
; Author: Assembly Game Developer

INCLUDE Irvine32.inc

; Constants
SCREEN_WIDTH = 80
SCREEN_HEIGHT = 25
MAX_BULLETS = 10
MAX_ENEMIES = 15
MAX_ENEMY_BULLETS = 20

; Game Characters
PLAYER_CHAR = '^'
ENEMY_CHAR = 'V'
BULLET_CHAR = '|'
EMPTY_SPACE = ' '
BORDER_CHAR = '*'

; Colors
WHITE = 15
GREEN = 10
RED = 12
YELLOW = 14
BLUE = 9

.data
; Game State Variables
gameRunning BYTE 1
currentLevel BYTE 1
score DWORD 0
lives BYTE 3
enemiesKilled BYTE 0
enemiesNeeded BYTE 5, 10, 15    ; enemies needed for each level

; Player Data
playerX BYTE 40
playerY BYTE 22
playerChar BYTE PLAYER_CHAR

; Bullet Arrays
bulletX BYTE MAX_BULLETS DUP(0)
bulletY BYTE MAX_BULLETS DUP(0)
bulletActive BYTE MAX_BULLETS DUP(0)
bulletCount BYTE 0

; Enemy Arrays
enemyX BYTE MAX_ENEMIES DUP(0)
enemyY BYTE MAX_ENEMIES DUP(0)
enemyActive BYTE MAX_ENEMIES DUP(0)
enemyDirection BYTE MAX_ENEMIES DUP(1)  ; 1 = right, -1 = left
enemyCount BYTE 0

; Enemy Bullet Arrays
enemyBulletX BYTE MAX_ENEMY_BULLETS DUP(0)
enemyBulletY BYTE MAX_ENEMY_BULLETS DUP(0)
enemyBulletActive BYTE MAX_ENEMY_BULLETS DUP(0)
enemyBulletCount BYTE 0

; Timing Variables
lastEnemySpawn DWORD 0
lastEnemyShoot DWORD 0
gameSpeed DWORD 50

; Input handling variables
inputChar BYTE 0
extendedKey BYTE 0
lastInputTime DWORD 0

; Messages
titleMsg BYTE "=== SPACE SHIP BATTLE ===", 0
levelMsg BYTE "Level: ", 0
scoreMsg BYTE "Score: ", 0
livesMsg BYTE "Lives: ", 0
enemiesMsg BYTE "Enemies Left: ", 0
gameOverMsg BYTE "GAME OVER! Press any key to restart or ESC to quit.", 0
victoryMsg BYTE "VICTORY! You conquered all levels! Press any key to restart.", 0
controlsMsg BYTE "Arrow Keys: Move | Space: Shoot | ESC: Exit", 0

.code

;====================
; MAIN PROCEDURE
;====================
main PROC
    call Clrscr
    call InitializeGame
    
GameLoop:
    cmp gameRunning, 0
    je ExitGame
    
    call HandleInput
    call UpdateGame
    call RenderGame
    
    mov eax, gameSpeed
    call Delay
    
    jmp GameLoop

ExitGame:
    call Clrscr
    mov edx, OFFSET titleMsg
    call WriteString
    call Crlf
    call WaitMsg
    exit
main ENDP

;====================
; INITIALIZE GAME
;====================
InitializeGame PROC
    pushad
    
    ; Reset game state
    mov gameRunning, 1
    mov currentLevel, 1
    mov score, 0
    mov lives, 3
    mov enemiesKilled, 0
    
    ; Initialize player position
    mov playerX, 40
    mov playerY, 22
    
    ; Clear all arrays
    call ClearBullets
    call ClearEnemies
    call ClearEnemyBullets
    
    ; Seed random number generator
    call GetMseconds
    mov ebx, eax
    call Randomize
    
    popad
    ret
InitializeGame ENDP

;====================
; HANDLE INPUT
;====================
HandleInput PROC
    pushad
    
    ; Throttle input to prevent issues
    call GetMseconds
    mov ebx, eax
    sub ebx, lastInputTime
    cmp ebx, 50         ; 50ms between inputs
    jl HandleInputDone
    mov lastInputTime, eax
    
    ; Simple blocking read with immediate return if no key
    ; We'll structure this differently to avoid the access violation
    call SafeReadKey
    cmp eax, 0
    je HandleInputDone
    
    ; Process the key that was read
    mov al, inputChar
    mov ah, extendedKey
    
    ; Check for ESC key
    cmp al, 27          ; ESC ASCII
    jne CheckSpace
    mov gameRunning, 0
    jmp HandleInputDone
    
CheckSpace:
    ; Check for Space (shoot)
    cmp al, 32         ; Space ASCII
    jne CheckArrows
    call FireBullet
    jmp HandleInputDone
    
CheckArrows:
    ; Check for extended keys (arrows)
    cmp al, 0          ; Extended key indicator
    jne HandleInputDone
    
    ; Extended key - check scan code
    cmp ah, 75         ; Left arrow scan code
    jne CheckRight
    movzx eax, playerX
    cmp eax, 1
    jle HandleInputDone
    dec playerX
    jmp HandleInputDone

CheckRight:
    cmp ah, 77         ; Right arrow scan code
    jne HandleInputDone
    movzx eax, playerX
    cmp eax, SCREEN_WIDTH-2
    jge HandleInputDone
    inc playerX

HandleInputDone:
    popad
    ret
HandleInput ENDP

; Much simpler and safer key reading
SafeReadKey PROC
    pushad
    
    ; Default to no key read
    mov inputChar, 0
    mov extendedKey, 0
    mov eax, 0
    
    ; Just use ReadKey and handle any issues gracefully
    ; The game will work in a simple turn-based manner
    call ReadKey
    mov inputChar, al
    mov extendedKey, ah
    mov eax, 1      ; Key was read successfully
    
    mov [esp+28], eax   ; Store result
    popad
    ret
SafeReadKey ENDP

;====================
; FIRE BULLET
;====================
FireBullet PROC
    pushad
    
    ; Find empty bullet slot with bounds checking
    mov esi, 0
    mov ecx, MAX_BULLETS
    
FindEmptyBulletSlot:
    ; Bounds check
    cmp esi, MAX_BULLETS
    jge FireBulletDone        ; No empty slots available
    
    cmp bulletActive[esi], 0
    je FoundEmptySlot
    
    inc esi
    loop FindEmptyBulletSlot
    jmp FireBulletDone        ; No empty slots
    
FoundEmptySlot:
    ; Validate player position before setting bullet position
    movzx eax, playerX
    cmp eax, 0
    jle FireBulletDone
    cmp eax, SCREEN_WIDTH
    jge FireBulletDone
    
    movzx ebx, playerY
    cmp ebx, 0
    jle FireBulletDone
    cmp ebx, SCREEN_HEIGHT
    jge FireBulletDone
    
    ; Set bullet position safely
    mov bulletX[esi], al
    dec ebx                   ; Place bullet above player
    mov bulletY[esi], bl
    mov bulletActive[esi], 1
    
FireBulletDone:
    popad
    ret
FireBullet ENDP

;====================
; UPDATE GAME
;====================
UpdateGame PROC
    pushad
    
    call UpdateBullets
    call UpdateEnemies
    call UpdateEnemyBullets
    call SpawnEnemies
    call EnemyShoot
    call CheckCollisions
    call CheckLevelComplete
    
    popad
    ret
UpdateGame ENDP

;====================
; UPDATE BULLETS
;====================
UpdateBullets PROC
    pushad
    
    mov esi, 0
    mov ecx, MAX_BULLETS
    
UpdateBulletLoop:
    ; Bounds check
    cmp esi, MAX_BULLETS
    jge UpdateBulletsDone
    
    cmp bulletActive[esi], 0
    je NextBulletUpdate
    
    ; Move bullet up with bounds checking
    movzx eax, bulletY[esi]
    cmp eax, 0
    jle DeactivateBullet
    
    dec eax
    cmp eax, 1
    jl DeactivateBullet
    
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

;====================
; SPAWN ENEMIES
;====================
SpawnEnemies PROC
    pushad
    
    ; Check timing based on level
    call GetMseconds
    mov ebx, eax
    sub ebx, lastEnemySpawn
    
    ; Different spawn rates for different levels
    mov eax, 2000       ; Level 1: 2 seconds
    movzx ecx, currentLevel
    cmp ecx, 2
    jne CheckLevel3Spawn
    mov eax, 1500       ; Level 2: 1.5 seconds
    jmp CheckSpawnTime
    
CheckLevel3Spawn:
    cmp ecx, 3
    jne CheckSpawnTime
    mov eax, 1000       ; Level 3: 1 second
    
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
    
    ; Find empty enemy slot
    mov ecx, MAX_ENEMIES
    mov esi, 0
    
FindEmptyEnemySlot:
    cmp enemyActive[esi], 0
    je CreateNewEnemy
    inc esi
    loop FindEmptyEnemySlot
    jmp CreateEnemyDone
    
CreateNewEnemy:
    ; Set enemy position (random X)
    mov eax, SCREEN_WIDTH-4
    call RandomRange
    add eax, 2
    mov enemyX[esi], al
    mov enemyY[esi], 2
    mov enemyActive[esi], 1
    
    call SetEnemyDirection
    
    ; Update spawn time
    call GetMseconds
    mov lastEnemySpawn, eax
    
CreateEnemyDone:
    popad
    ret
FindAndCreateEnemy ENDP

SetEnemyDirection PROC
    pushad
    
    ; Set random direction for levels 2+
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

;====================
; UPDATE ENEMIES
;====================
UpdateEnemies PROC
    pushad
    
    mov ecx, MAX_ENEMIES
    mov esi, 0
    
UpdateEnemyLoop:
    cmp enemyActive[esi], 0
    je NextEnemyUpdate
    
    call MoveEnemyVertical
    call MoveEnemyHorizontal
    
NextEnemyUpdate:
    inc esi
    loop UpdateEnemyLoop
    
    popad
    ret
UpdateEnemies ENDP

MoveEnemyVertical PROC
    pushad
    
    ; Move enemy down
    movzx eax, enemyY[esi]
    inc eax
    cmp eax, SCREEN_HEIGHT-2
    jge RemoveEnemy
    mov enemyY[esi], al
    jmp VerticalMoveDone
    
RemoveEnemy:
    mov enemyActive[esi], 0
    dec lives           ; Player loses life if enemy reaches bottom
    
VerticalMoveDone:
    popad
    ret
MoveEnemyVertical ENDP

MoveEnemyHorizontal PROC
    pushad
    
    ; Move enemy sideways (levels 2+)
    movzx eax, currentLevel
    cmp eax, 1
    je HorizontalMoveDone
    
    movzx eax, enemyX[esi]
    movsx ebx, enemyDirection[esi]
    add eax, ebx
    
    ; Check boundaries and bounce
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
    
    ; Random direction change for level 3
    movzx eax, currentLevel
    cmp eax, 3
    jne RandomChangeDone
    
    mov eax, 100
    call RandomRange
    cmp eax, 2          ; 2% chance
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

;====================
; ENEMY SHOOT
;====================
EnemyShoot PROC
    pushad
    
    ; Check timing based on level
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
    mov eax, 3000       ; Level 1: 3 seconds
    movzx ecx, currentLevel
    cmp ecx, 2
    jne CheckLevel3ShootDelay
    mov eax, 2000       ; Level 2: 2 seconds
    jmp ShootDelayDone
    
CheckLevel3ShootDelay:
    cmp ecx, 3
    jne ShootDelayDone
    mov eax, 1000       ; Level 3: 1 second
    
ShootDelayDone:
    ret
GetShootDelay ENDP

FindShootingEnemyAndFire PROC
    pushad
    
    ; Find active enemy to shoot from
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
    
    ; Update shoot time
    call GetMseconds
    mov lastEnemyShoot, eax
    
FireEnemyBulletDone:
    popad
    ret
FindShootingEnemyAndFire ENDP

CreateEnemyBullet PROC
    pushad
    
    ; Find empty enemy bullet slot
    push esi            ; Save enemy index
    mov ecx, MAX_ENEMY_BULLETS
    mov esi, 0
    
FindEmptyEnemyBulletSlot:
    cmp enemyBulletActive[esi], 0
    je CreateBullet
    inc esi
    loop FindEmptyEnemyBulletSlot
    pop esi             ; Restore stack
    jmp CreateBulletDone
    
CreateBullet:
    pop ebx             ; Get enemy index back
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

;====================
; UPDATE ENEMY BULLETS
;====================
UpdateEnemyBullets PROC
    pushad
    
    mov ecx, MAX_ENEMY_BULLETS
    mov esi, 0
    
UpdateEnemyBulletLoop:
    cmp enemyBulletActive[esi], 0
    je NextEnemyBullet
    
    ; Move bullet down
    movzx eax, enemyBulletY[esi]
    inc eax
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

;====================
; CHECK COLLISIONS
;====================
CheckCollisions PROC
    pushad
    
    ; Check player bullets hitting enemies
    call CheckBulletEnemyCollisions
    
    ; Check enemy bullets hitting player
    call CheckEnemyBulletPlayerCollisions
    
    ; Check if game over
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
    ; Bounds check for bullet index
    cmp esi, MAX_BULLETS
    jge BulletCollisionsDone
    
    cmp bulletActive[esi], 0
    je NextBulletCheck
    
    ; Check against all enemies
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
    ; Bounds check for enemy index
    cmp edi, MAX_ENEMIES
    jge EnemyCollisionsDone
    
    cmp enemyActive[edi], 0
    je NextEnemyCheck
    
    ; Get bullet position
    movzx eax, bulletX[esi]
    movzx ebx, bulletY[esi]
    
    ; Get enemy position
    movzx ecx, enemyX[edi]
    movzx edx, enemyY[edi]
    
    ; Check X collision (within 1 pixel)
    sub eax, ecx
    cmp eax, -1
    jl NextEnemyCheck
    cmp eax, 1
    jg NextEnemyCheck
    
    ; Check Y collision (within 1 pixel)
    sub ebx, edx
    cmp ebx, -1
    jl NextEnemyCheck
    cmp ebx, 1
    jg NextEnemyCheck
    
    ; Collision detected!
    mov bulletActive[esi], 0
    mov enemyActive[edi], 0
    add score, 10
    inc enemiesKilled
    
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
    ; Bounds check for enemy bullet index
    cmp esi, MAX_ENEMY_BULLETS
    jge EnemyBulletCollisionsDone
    
    cmp enemyBulletActive[esi], 0
    je NextEnemyBulletCheck
    
    ; Get enemy bullet position
    movzx eax, enemyBulletX[esi]
    movzx ebx, enemyBulletY[esi]
    
    ; Get player position
    movzx ecx, playerX
    movzx edx, playerY
    
    ; Check X collision
    cmp eax, ecx
    jne NextEnemyBulletCheck
    
    ; Check Y collision
    cmp ebx, edx
    jne NextEnemyBulletCheck
    
    ; Player hit!
    mov enemyBulletActive[esi], 0
    dec lives
    
NextEnemyBulletCheck:
    inc esi
    loop CheckEnemyBulletLoop
    
EnemyBulletCollisionsDone:
    popad
    ret
CheckEnemyBulletPlayerCollisions ENDP

;====================
; CHECK LEVEL COMPLETE
;====================
CheckLevelComplete PROC
    pushad
    
    movzx eax, currentLevel
    dec eax
    movzx ebx, enemiesKilled
    cmp bl, enemiesNeeded[eax]
    jl LevelNotComplete
    
    ; Level complete!
    inc currentLevel
    mov enemiesKilled, 0
    
    ; Check if all levels complete
    cmp currentLevel, 4
    jl LevelNotComplete
    
    call Victory
    
LevelNotComplete:
    popad
    ret
CheckLevelComplete ENDP

;====================
; RENDER GAME
;====================
RenderGame PROC
    pushad
    
    call Clrscr
    
    ; Draw top border
    mov dh, 0
    mov dl, 0
    call Gotoxy
    mov ecx, SCREEN_WIDTH
    mov al, BORDER_CHAR
DrawTopBorder:
    call WriteChar
    loop DrawTopBorder
    
    ; Draw side borders
    mov ebx, 1
DrawSideBorders:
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
    cmp ebx, SCREEN_HEIGHT-1
    jl DrawSideBorders
    
    ; Draw bottom border
    mov dh, SCREEN_HEIGHT-1
    mov dl, 0
    call Gotoxy
    mov ecx, SCREEN_WIDTH
    mov al, BORDER_CHAR
DrawBottomBorder:
    call WriteChar
    loop DrawBottomBorder
    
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
    mov ecx, MAX_BULLETS
    mov esi, 0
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
    mov ecx, MAX_ENEMIES
    mov esi, 0
DrawEnemies:
    cmp enemyActive[esi], 0
    je NextEnemyDraw
    
    movzx edx, enemyY[esi]
    shl edx, 8
    movzx eax, enemyX[esi]
    or edx, eax
    call Gotoxy
    mov eax, RED
    call SetTextColor
    mov al, ENEMY_CHAR
    call WriteChar
    
NextEnemyDraw:
    inc esi
    loop DrawEnemies
    
    ; Draw enemy bullets
    mov ecx, MAX_ENEMY_BULLETS
    mov esi, 0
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
    
    ; Draw UI
    call DrawUI
    
    mov eax, WHITE
    call SetTextColor
    
    popad
    ret
RenderGame ENDP

;====================
; DRAW UI
;====================
DrawUI PROC
    pushad
    
    ; Position cursor at bottom for UI
    mov dh, SCREEN_HEIGHT
    mov dl, 0
    call Gotoxy
    
    mov eax, WHITE
    call SetTextColor
    
    ; Display level
    mov edx, OFFSET levelMsg
    call WriteString
    movzx eax, currentLevel
    call WriteDec
    
    ; Display score
    mov al, ' '
    call WriteChar
    call WriteChar
    mov edx, OFFSET scoreMsg
    call WriteString
    mov eax, score
    call WriteDec
    
    ; Display lives
    mov al, ' '
    call WriteChar
    call WriteChar
    mov edx, OFFSET livesMsg
    call WriteString
    movzx eax, lives
    call WriteDec
    
    ; Display enemies left
    mov al, ' '
    call WriteChar
    call WriteChar
    mov edx, OFFSET enemiesMsg
    call WriteString
    movzx eax, currentLevel
    dec eax
    movzx ebx, enemiesNeeded[eax]
    movzx eax, enemiesKilled
    sub ebx, eax
    mov eax, ebx
    call WriteDec
    
    ; Display controls
    call Crlf
    mov edx, OFFSET controlsMsg
    call WriteString
    
    popad
    ret
DrawUI ENDP

;====================
; GAME OVER
;====================
GameOver PROC
    pushad
    
    mov gameRunning, 0
    call Clrscr
    
    mov eax, RED
    call SetTextColor
    mov edx, OFFSET gameOverMsg
    call WriteString
    call Crlf
    
    mov edx, OFFSET scoreMsg
    call WriteString
    mov eax, score
    call WriteDec
    call Crlf
    
    call ReadChar
    cmp al, 27          ; ESC
    je GameOverExit
    
    ; Restart game
    call InitializeGame
    
GameOverExit:
    popad
    ret
GameOver ENDP

;====================
; VICTORY
;====================
Victory PROC
    pushad
    
    mov gameRunning, 0
    call Clrscr
    
    mov eax, GREEN
    call SetTextColor
    mov edx, OFFSET victoryMsg
    call WriteString
    call Crlf
    
    mov edx, OFFSET scoreMsg
    call WriteString
    mov eax, score
    call WriteDec
    call Crlf
    
    call ReadChar
    call InitializeGame
    
    popad
    ret
Victory ENDP

;====================
; UTILITY PROCEDURES
;====================

; Clear all bullets
ClearBullets PROC
    pushad
    mov ecx, MAX_BULLETS
    mov esi, 0
ClearBulletLoop:
    mov bulletActive[esi], 0
    inc esi
    loop ClearBulletLoop
    popad
    ret
ClearBullets ENDP

; Clear all enemies
ClearEnemies PROC
    pushad
    mov ecx, MAX_ENEMIES
    mov esi, 0
ClearEnemyLoop:
    mov enemyActive[esi], 0
    inc esi
    loop ClearEnemyLoop
    popad
    ret
ClearEnemies ENDP

; Clear all enemy bullets
ClearEnemyBullets PROC
    pushad
    mov ecx, MAX_ENEMY_BULLETS
    mov esi, 0
ClearEnemyBulletLoop:
    mov enemyBulletActive[esi], 0
    inc esi
    loop ClearEnemyBulletLoop
    popad
    ret
ClearEnemyBullets ENDP

END main
