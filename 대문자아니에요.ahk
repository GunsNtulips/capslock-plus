#Requires AutoHotkey v2.0
#SingleInstance Off   ; 한 번만 실행되게 하는 처리는 아래에서 직접 함
; (Force 를 쓰면 일반 권한으로 다시 실행할 때 관리자 권한으로 도는 이전 실행을 닫지 못해
;  "Could not close the previous instance" 오류 창이 뜸)
; 관리자 권한으로 실행 - DART편집기처럼 관리자 권한으로 도는 앱에서도 단축키·키패드 팝업이 동작하게
; (UAC 확인 창에서 [아니요]를 누르면 일반 권한으로 그대로 실행)
if !A_IsAdmin {
    try {
        Run('*RunAs "' A_AhkPath '" /restart "' A_ScriptFullPath '"')
        ExitApp
    } catch {
        ; 거부함 → 일반 권한으로 계속. 이미 실행 중인 것이 있으면 그것을 그대로 두고 끝냄
        if OtherInstances().Length
            ExitApp
    }
} else
    CloseOtherInstances()       ; 관리자 권한이면 이전 실행(일반·관리자 모두)을 닫고 이어받음

; 이 파일로 실행 중인 다른 대문자아니에요 (자기 자신 제외)
OtherInstances() {
    out := []
    dh := DetectHiddenWindows(true)
    try {
        for hw in WinGetList(A_ScriptFullPath " ahk_class AutoHotkey")
            if (hw != A_ScriptHwnd)
                out.Push(hw)
    }
    DetectHiddenWindows(dh)
    return out
}

CloseOtherInstances() {
    for hw in OtherInstances() {
        pid := 0
        try pid := WinGetPID(hw)                         ; 숫자 hwnd 로 주면 숨은 창도 찾음
        try PostMessage(0x111, 65307, 0, , hw)     ; 정상 종료 요청 (트레이 메뉴의 Exit 와 같음)
        if pid && ProcessWaitClose(pid, 2)                   ; 2초 안에 안 닫히면 강제 종료
            try ProcessClose(pid)
    }
}
; ───────── 단축키 제한: Caps Lock 조합만 허용 ─────────
; 이 파일 안에 "CapsLock" 으로 시작하지 않는 단축키(예: ^!k::, F5::)가 있으면
; 안내 창을 띄우고 실행하지 않습니다. (숫자 키패드 표시용 키 감지는 단축키가 아니라 예외)
CheckCapsOnly()

CheckCapsOnly() {
    try src := FileRead(A_ScriptFullPath, "UTF-8")
    catch
        return
    bad := ""
    loop parse src, "`n", "`r" {
        line := A_LoopField
        if RegExMatch(line, "^\s*(;|#|:)")            ; 주석·지시어·핫스트링 제외
            continue
        if RegExMatch(line, "^\s*([^\s:;`"'(][^:`"'(]*?)::", &m) && !RegExMatch(m[1], "i)^CapsLock(\s*&|$)")
            bad .= "  " A_Index "번째 줄:  " Trim(line) "`n"
    }
    if (bad != "") {
        MsgBox "단축키는 Caps Lock 조합으로만 만들 수 있습니다.`n아래 줄을 Caps Lock + 키 로 고친 뒤 다시 실행해 주세요.`n`n" bad,
            "대문자아니에요 - 단축키 제한", "Icon!"
        ExitApp
    }
}
; =====================================================================
;  대문자아니에요.ahk  -  오토핫키 단축키 모음 (한 파일, 설정 파일과 함께 이 폴더에 보관)
;   1부: Caps Lock 단축키      (예전 CapsLock_S_인수인계.ahk)
;   2부: 엑셀 키패드 표시 팝업 (예전 엑셀_키패드_표시.ahk)
;   설정: 같은 폴더의 대문자아니에요.ini 하나 (없으면 기본값으로 시작하고 필요할 때 자동 생성)
; =====================================================================

; Caps Lock + E E →  (E를 빠르게 두 번) 크롬 새 창(탭·주소창 있는 보통 창)에서 e나라도움 로그인 페이지 열기(창 최대화)
; Caps Lock + X  →  엑셀 새 통합 문서 열기(창 최대화) - 엑셀이 켜져 있으면 그 엑셀에 새 문서 추가
; Caps Lock + C C →  (C를 빠르게 두 번) 카카오톡 QR코드 로그인 창 띄우기
; Caps Lock + 4  →  엣지 새 창에서 사회보험통합징수포털 열기(창 최대화)
; Caps Lock + Tab →  크롬 새 창에서 국세청 홈택스 열기(창 최대화)
; Caps Lock + M  →  크롬 새 창에서 새마을금고 기업인터넷뱅킹 로그인 페이지 열기(창 최대화)
; Caps Lock + G  →  크롬 새 창에서 Gmail 받은편지함 열기(창 최대화)
; Caps Lock + G G →  (G를 빠르게 두 번) 크롬 새 창에서 GitHub 로그인 페이지 열고 한국어로 번역(창 최대화)
; Caps Lock + N  →  크롬 새 창에서 네이버 메일(전체메일) 열기(창 최대화)
; Caps Lock + U  →  크롬 새 창에서 유튜브 열기(창 최대화)
; Caps Lock + K  →  크롬 새 창에서 코레일 승차권예매 열기(창 최대화)
; Caps Lock + L  →  메모장 실행 (지금 마우스가 있는 모니터의 오른쪽 절반 크기·위치)
; Caps Lock + P   →  탐색기·바탕화면에서 고른 PDF 를 엣지 새 창(따로 뜬 창, 확장 기능 보임)으로 열기
; Caps Lock + P P →  (P를 빠르게 두 번) 엣지: 현재 창의 PDF 탭 전부를 탭 순서대로 병합 / 탐색기: 선택한 PDF 병합 (qpdf 필요)
; Caps Lock + Space →  (엑셀에서만) Alt, W, F, F 입력 = 보기 › 틀 고정 › 틀 고정
; Caps Lock + Space Space →  (엑셀에서만, Space 빠르게 두 번) Alt, W, N 입력 = 보기 › 새 창
; Caps Lock + F4  →  열린 창 모두 닫기(팝업·안 닫힌 창에서 멈춤) → 모두 닫히면 시스템 종료(Win+X, U, U)
; Caps Lock + F4 F4 →  (F4를 빠르게 두 번) 열린 창 모두 닫기(팝업·안 닫힌 창에서 멈춤) → 모두 닫히면 다시 시작(Win+X, U, R)
;   (아이디·비밀번호는 크롬에 저장된 비밀번호로 자동 채워짐 - 이 파일에는 저장하지 않음)
;   단독 창 = 탭·주소창 없이 그 사이트 하나만 뜨는 앱 창 (크롬/엣지 --app). 2026-12-15 변경
;   → 2026-12-21: 웹 단축키는 모두 탭·주소창 있는 보통 새 창(--new-window, 최대화)으로 바꿈
; Caps Lock 을 단독으로 누르면 원래대로 대문자 고정(Caps Lock) 전환
; 끄려면: 작업 표시줄 오른쪽의 H 아이콘을 오른쪽 클릭 → Exit (Caps Lock 단축키와 키패드 팝업이 함께 꺼짐)
; 부팅 시 자동 실행을 원하지 않으면 시작프로그램 폴더(Win+R → shell:startup)의
; 대문자아니에요.lnk 를 삭제하세요.

targetFile := ""   ; (배포용: Caps Lock + S 없음)
dartIni := A_ScriptDir "\대문자아니에요.ini"   ; 설정 파일 하나에 모두 저장 ([DART] = Caps Lock + D 용 DART 편집기 경로)
aPressCount := 0   ; Caps Lock + A 를 누른 횟수 (한 번/두 번 구분용)
pPressCount := 0   ; Caps Lock + P 를 누른 횟수 (한 번 = PDF 새 창 열기 / 두 번 = 병합)
JobAbort := false, JobGui := "", JobWb := "", JobSheets := "", JobSeg := [0, 0, ""]   ; Caps Lock + J 진행 중 팝업 · 중단 버튼 · 시작 때 시트 목록
dPressCount := 0   ; Caps Lock + D 를 누른 횟수 (한 번/두 번 구분용)
SETDEL := {hwnd: 0}                ; 설정 창 [앱/웹 단축키] 탭의 Delete 키 처리용 (설정 창을 열 때 채움)
OnMessage(0x100, SettingsDelKey)   ; WM_KEYDOWN - 단축키(Hotkey)로 잡지 않고 설정 창 안의 키 입력만 봄
ePressCount := 0   ; Caps Lock + E 를 누른 횟수 (한 번/두 번 구분용)
cPressCount := 0   ; Caps Lock + C 를 누른 횟수 (한 번/두 번 구분용)
gPressCount := 0   ; Caps Lock + G 를 누른 횟수 (한 번 = Gmail / 두 번 = GitHub 로그인)
wPressCount := 0   ; Caps Lock + W 를 누른 횟수 (한 번 = 위하고 로그인 / 두 번 = 탐색기 파일 위하고 업로드)
f4PressCount := 0  ; Caps Lock + F4 를 누른 횟수 (한 번 = 종료 / 두 번 = 다시 시작)
spacePressCount := 0   ; Caps Lock + Space 를 누른 횟수 (엑셀 전용, 한 번/두 번 구분용)

; 처음 실행할 때 시작프로그램에 바로가기를 만들어 부팅 시 자동 실행
startupLink := A_Startup "\대문자아니에요.lnk"
; 바로가기가 항상 지금 이 파일을 가리키도록 (예전 위치·예전 파일을 가리키면 새로 만듦)
linkTarget := ""
try FileGetShortcut(startupLink, &linkTarget)
if (linkTarget != A_ScriptFullPath) {
    try FileDelete(startupLink)
    try FileCreateShortcut(A_ScriptFullPath, startupLink, A_ScriptDir)
}

; 이 파일이 고쳐지면 2초 안에 자동으로 다시 불러옴 (Reload Script 를 누르지 않아도 늘 최신 상태)
SCRIPT_MTIME := FileGetTime(A_ScriptFullPath, "M")
SetTimer(WatchSelf, 2000)

; 화면이 오래 꺼졌다 켜지거나 · 절전에서 깨어나거나 · 잠금을 풀면 스스로 다시 불러옴 - 2026-12-19
;   (윈도우가 오래 멈춘 동안 키보드·마우스 후크를 떼어 버리면 단축키·키패드 팝업이 조용히 안 되는 문제 대비)
WakeReloadSetup() {
    static guid := Buffer(16)
    DllCall("ole32\CLSIDFromString", "wstr", "{6FE69556-704A-47A0-8F24-C28D936FDA47}", "ptr", guid)   ; GUID_CONSOLE_DISPLAY_STATE
    try DllCall("RegisterPowerSettingNotification", "ptr", A_ScriptHwnd, "ptr", guid, "uint", 0, "ptr")
    try DllCall("wtsapi32\WTSRegisterSessionNotification", "ptr", A_ScriptHwnd, "uint", 0)
    OnMessage(0x218, WakePower)     ; WM_POWERBROADCAST
    OnMessage(0x2B1, WakeSession)   ; WM_WTSSESSION_CHANGE
}
WakePower(wp, lp, *) {
    static displayOff := false
    if (wp = 0x7 || wp = 0x12)                       ; 절전에서 깨어남
        SetTimer(WakeReload, -3000)
    else if (wp = 0x8013) {                          ; 화면 켜짐/꺼짐
        st := NumGet(lp, 20, "uint")                 ; 0 꺼짐, 1 켜짐, 2 어둡게
        if (st = 0)
            displayOff := true
        else if (st = 1 && displayOff) {
            displayOff := false
            SetTimer(WakeReload, -3000)
        }
    }
}
WakeSession(wp, *) {
    if (wp = 8)                                      ; WTS_SESSION_UNLOCK 잠금 풀림
        SetTimer(WakeReload, -2000)
}
WakeReload() {
    SafeReload()
}

; 다시 불러오기 전에 Caps Lock·Ctrl·Alt·Shift·Win 을 실제로 떼고 있을 때까지 기다림 (최대 10초)
;   누른 채로 다시 불러오면 새로 켜진 앱이 "Caps Lock 이 계속 눌려 있다"고 잘못 알아 일반 키가 Caps Lock + 키로 먹힘
SafeReload() {
    Loop 100 {
        held := false
        for k in ["CapsLock", "LCtrl", "RCtrl", "LAlt", "RAlt", "LShift", "RShift", "LWin", "RWin"]
            if GetKeyState(k, "P") {
                held := true
                break
            }
        if !held
            break
        Sleep 100
    }
    Sleep 200
    Reload
}
WakeReloadSetup()

WatchSelf() {
    global SCRIPT_MTIME
    try t := FileGetTime(A_ScriptFullPath, "M")
    catch
        return
    if (t != SCRIPT_MTIME) {
        SCRIPT_MTIME := t
        Sleep 800            ; 저장이 끝날 때까지 잠깐 기다림
        SafeReload()
    }
}
; 합치기 전 옛 파일(CapsLock_S_인수인계.ahk)을 가리키던 시작프로그램 바로가기 정리
try FileDelete(A_Startup "\CapsLock_S_인수인계.lnk")
try FileDelete(A_Startup "\엑셀_키패드_표시.lnk")
try FileDelete(A_Startup "\대문자아님.lnk")

; 합치기 전 옛 스크립트 2개가 아직 실행 중이면 닫기 (단축키·팝업이 두 번 동작하지 않게)
DetectHiddenWindows(true)
for oldName in ["CapsLock_S_인수인계.ahk", "엑셀_키패드_표시.ahk", "대문자아님.ahk"]
    if WinExist(oldName " ahk_class AutoHotkey")
        WinClose(), WinWaitClose(oldName " ahk_class AutoHotkey", , 3)
DetectHiddenWindows(false)

; ───────── 오작동 방지 (2026-12-12 수정) ─────────
; Caps Lock 을 실제로 누르고 있을 때만 아래 단축키가 동작하게 함.
; 관리자 권한 창(작업 관리자 등)이나 잠금 화면에서 Caps Lock 을 뗀 신호가 빠지면
; 스크립트가 Caps Lock 을 계속 누른 것으로 착각해 Alt+Tab → 홈택스, Win+X → 엑셀이
; 실행되던 문제를 막음. Alt·Win 키를 함께 누르고 있으면 Windows 기본 단축키를 우선함.
; 대문자아니에요 탭에서 [삭제]한 기본 단축키 (대문자아니에요.ini [capsoff] keys=space;k;...)
;   파일 속 코드는 그대로 두고 동작만 끔. 다시 쓰려면 ini 의 그 키를 지우면 됨
;   한 번·두 번 누름이 있는 키(W / W W 등): "w" = 한 번만 끔, "w w" = 두 번만 끔 - 둘 다 있어야 키 전체가 꺼짐 (2026-12-21)
CAPS_OFF := Map()
CAPS_DBL := Map("g", 1, "e", 1, "w", 1, "c", 1, "d", 1, "a", 1, "p", 1, "space", 1, "f4", 1)   ; 기본 단축키 중 두 번 누름이 있는 키
try {
    for k in StrSplit(IniRead(A_ScriptDir "\대문자아니에요.ini", "capsoff", "keys", ""), ";")
        if (Trim(k) != "" && StrLower(Trim(k)) != "capslock")      ; Caps Lock (단독)은 끌 수 없음
            CAPS_OFF[StrLower(Trim(k))] := 1
    ; 예전 기록("w" 하나 = 한 번·두 번 모두 끔)은 두 번 누름도 꺼진 것으로 옮김 (한 번만)
    if (IniRead(A_ScriptDir "\대문자아니에요.ini", "capsoff", "ver", "") != "2") {
        for k in [CAPS_OFF*]
            if CAPS_DBL.Has(k)
                CAPS_OFF[k " " k] := 1
        t := ""
        for kk in CAPS_OFF
            t .= (t = "" ? "" : ";") kk
        if (t != "")
            IniWrite(t, A_ScriptDir "\대문자아니에요.ini", "capsoff", "keys")
        IniWrite("2", A_ScriptDir "\대문자아니에요.ini", "capsoff", "ver")
    }
}
; 키 전체가 꺼졌는지 (두 번 누름이 있는 키는 한 번·두 번 모두 꺼져야)
CapsKeyOff(k) => CAPS_OFF.Has(k) && !(CAPS_DBL.Has(k) && !CAPS_OFF.Has(k " " k))
CapsOff(hk) => CapsKeyOff(StrLower(RegExReplace(hk, "i)^.*CapsLock\s*&\s*", "")))
; 한 번/두 번 누름 결정 뒤: 두 번이 꺼졌으면 한 번으로, 한 번이 꺼졌으면 0 (아무것도 안 함)
;   세 번 연속 금지: 두 번 누름 바로 뒤(1초 안) 같은 키 한 번은 무시 (2026-12-21)
CAPS_LASTDBL := Map()
CapsTripleBlock(k, n) {
    if (n >= 2) {
        CAPS_LASTDBL[k] := A_TickCount
        return false
    }
    return CAPS_LASTDBL.Has(k) && (A_TickCount - CAPS_LASTDBL[k] < 1000)
}
CapsDblPick(k, n) {
    if (n >= 3)                                     ; 세 번 이상 연속은 동작 안 함
        return 0
    if CapsTripleBlock(k, n)
        return 0
    if (n >= 2 && CAPS_OFF.Has(k " " k))
        n := 1
    if (n < 2 && CAPS_OFF.Has(k))
        return 0
    return n
}

; 목록 줄("Caps Lock + Space Space")의 키 이름 → "space",  "Caps Lock"(단독으로 누름) → "capslock"
CapsRowKey(label) {
    if (Trim(label) = "Caps Lock" || InStr(label, "Caps Lock (단독)"))   ; 예전 표기 "Caps Lock (단독)" 도 인식
        return "capslock"
    if !RegExMatch(label, "i)^Caps Lock \+ (\S+)", &m)
        return ""
    return StrLower(m[1])
}

; 목록 줄의 키 이름 (두 번 누름 포함): "Caps Lock + W W" → "w w", "Caps Lock + W" → "w"
CapsRowFull(label) {
    if RegExMatch(label, "i)^Caps Lock \+ (\S+) (\S+)$", &m) && (StrLower(m[1]) = StrLower(m[2]))
        return StrLower(m[1]) " " StrLower(m[2])
    return CapsRowKey(label)
}

CapsComboOK() {
    return GetKeyState("CapsLock", "P")
        && !GetKeyState("LAlt", "P") && !GetKeyState("RAlt", "P")
        && !GetKeyState("LWin", "P") && !GetKeyState("RWin", "P")
}

; 앱·사이트별로 사용자가 같은 Caps Lock 키를 다른 기능에 지정했으면(앱 단축키 탭) 그 앱에서는 그쪽이 먼저 동작
#HotIf CapsComboOK() && !UserCapsOverride(A_ThisHotkey) && !CapsOff(A_ThisHotkey)

; 기본 단축키를 단계 목록(BuiltinSteps)에 적힌 그대로 실행 - 단계 목록과 실제 동작을 같게 (2026-12-16)
RunBuiltinSteps(k) {
    b := BuiltinSteps(k)
    if !IsObject(b)
        return false
    UserCapsSend(KeyTipsToSend(b.keys))
    return true
}


; Caps Lock + E E (빠르게 두 번) → e나라도움(최대화) (한 번은 동작 없음)
CapsLock & e:: {
    global ePressCount
    ePressCount += 1
    SetTimer CapsE_Decide, -400   ; 두 번째 E 를 0.4초 기다림
    ; 세 번 연속 금지: 누를 때마다 기다림을 다시 시작해 몇 번 눌렀는지 센 뒤 결정 (세 번 이상이면 아무것도 안 함, 2026-12-21)
    ; 키를 누르고 있는 동안 생기는 자동 반복 입력을 두 번 누른 것으로 착각하지 않도록
    ; 키를 뗄 때까지 기다림 (그동안 들어오는 반복 입력은 무시됨)
    KeyWait "e"
}

CapsE_Decide() {
    global ePressCount
    SetTimer CapsE_Decide, 0
    count := ePressCount
    ePressCount := 0
    if !(count := CapsDblPick("e", count))        ; [삭제]로 끈 쪽(한 번/두 번)은 동작 안 함
        return
    if (count >= 2)
        OpenENaraDoum()     ; Caps Lock + E E → e나라도움
}

; 크롬 새 창(탭·주소창 있는 보통 창, 따로 뜸)에서 e나라도움 로그인 페이지 열고 창 최대화 (단독 창 대신, 2026-12-21)
OpenENaraDoum() {
    OpenInChrome("https://www.gosims.go.kr/hf/login/loginView.do", true)
}

; Caps Lock + W W - 2026-12-21
;   로그인해 둔 위하고 창(위하고 앱 또는 브라우저, 제목에 WEHAGO·위하고)을 앞으로 띄우는 데까지만 함
;   파일은 위하고의 "마우스로 파일을 끌어 놓으세요" 칸에 탐색기에서 직접 끌어다 놓음
WehagoUploadFromExplorer() {
    ; 제목이 WEHAGO 로 시작하는 창(위하고 앱) > 제목에 WEHAGO·위하고 가 든 브라우저 창 순으로 찾음
    ;   (탐색기 폴더·대문자아니에요 창은 제목에 위하고 가 있어도 제외. 최소화된 창도 찾음)
    wh := 0, best := 0
    DetectHiddenWindows(false)
    for id in WinGetList() {
        try {
            exe := StrLower(WinGetProcessName(id))
            if (exe = "explorer.exe" || InStr(exe, "autohotkey"))
                continue
            t := WinGetTitle(id)
            if (t = "" || DllCall("GetWindow", "ptr", id, "uint", 4, "ptr"))   ; 제목 없는 창·딸린 창 제외
                continue
            cloaked := 0
            DllCall("dwmapi\DwmGetWindowAttribute", "ptr", id, "uint", 14, "int*", &cloaked, "uint", 4)
            if cloaked                                    ; 다른 가상 데스크톱 등 숨은 창 제외
                continue
            isBrowser := (exe = "chrome.exe" || exe = "msedge.exe" || exe = "whale.exe")
            score := RegExMatch(t, "i)^\s*WEHAGO") ? (isBrowser ? 3 : 4)
                : isBrowser && (InStr(t, "WEHAGO") || InStr(t, "위하고")) ? 2
                : (InStr(t, "WEHAGO") || InStr(t, "위하고")) ? 1 : 0
            if (score > best)
                best := score, wh := id
        }
    }
    if !wh {
        MsgBox("위하고 창을 찾지 못했습니다.`n위하고에 로그인한 창을 띄워 둔 뒤 다시 눌러 주세요.", "Caps Lock + W W", "Icon! T8")
        return
    }
    try {
        if (WinGetMinMax("ahk_id " wh) = -1)
            WinRestore("ahk_id " wh)
        WinActivate("ahk_id " wh)
        if !WinWaitActive("ahk_id " wh, , 2) {          ; 윈도우가 앞으로 가져오기를 막으면 한 번 더
            WinMinimize("ahk_id " wh)
            WinRestore("ahk_id " wh)
            WinActivate("ahk_id " wh)
        }
    }
    ToolTip("Caps Lock + W W : " WinGetTitle("ahk_id " wh) " (" WinGetProcessName("ahk_id " wh) ")")
    SetTimer(() => ToolTip(), -2000)
    if !WinActive("ahk_id " wh)
        MsgBox("위하고 창을 앞으로 가져오지 못했습니다: " WinGetTitle("ahk_id " wh) "`n작업 표시줄에서 위하고를 눌러 주세요.", "Caps Lock + W W", "Icon! T6")
}

CapsLock & x:: ExcelNewWorkbook()

; 탐색기에서 선택한 이미지·PDF 를 엑셀 시트에 반 페이지 높이로 차례로 삽입 (Caps Lock + V, 탐색기에서) - 2026-12-16
;   · PDF 는 먼저 PDF 와 같은 폴더의 "PDF이름_이미지" 폴더에 쪽마다 PNG 로 변환한 뒤 그 이미지들을 넣음
;     (변환은 Windows 에 들어 있는 PDF 기능을 PowerShell 로 씀 - 따로 설치할 프로그램 없음)
;   · 파일을 열지 않고 선택만 한 상태에서 실행. 가장 최근에 쓴 엑셀 창의 현재 셀부터 아래로 차례로 넣음
;   · 크기: 가로세로 비율 유지, 높이 12.9 cm(반 페이지)
;   · 대문자아니에요가 관리자 권한이라도 일반 권한 엑셀에 연결되도록 엑셀 창에서 직접 엑셀을 가져옴
ExplorerImagesToExcel() {
    static exts := "|jpg|jpeg|jpe|png|bmp|gif|tif|tiff|emf|wmf|webp|"
    list := ""
    for f in GetExplorerSelection() {
        SplitPath(f, , , &ext)
        ext := StrLower(ext)
        if (ext = "pdf" || InStr(exts, "|" ext "|"))
            list .= f "`n"
    }
    list := RTrim(list, "`n")
    if (list = "") {
        MsgBox("파일 탐색기에서 이미지 파일(JPG, PNG 등)이나 PDF 를 선택한 뒤 다시 눌러 주세요.", "이미지 엑셀에 넣기", "Icon! T5")
        return
    }
    xlHwnd := WinExist("ahk_class XLMAIN")              ; 가장 최근에 앞에 있던 엑셀 창
    xl := xlHwnd ? ExcelAppFromWindow(xlHwnd) : ""
    if !IsObject(xl) {
        MsgBox("엑셀에 연결하지 못했습니다.`n엑셀에서 그림을 넣을 셀을 클릭해 두고 다시 눌러 주세요.", "이미지 엑셀에 넣기", "Icon! T6")
        return
    }
    ; PDF 는 이미지로 변환해서 그 자리에 쪽 순서대로 끼워 넣음
    files := [], failed := ""
    for f in StrSplit(Sort(list, "CLogical"), "`n") {   ; 탐색기 이름순과 같은 순서
        if (StrLower(SubStr(f, -3)) != "pdf") {
            files.Push(f)
            continue
        }
        pages := PdfToPngs(f)
        if pages.Length {
            for pg in pages
                files.Push(pg)
        } else
            failed .= "`n· " f " (PDF 변환 실패 - 암호가 걸렸는지 확인)"
    }
    hgt := 12.9 / 2.54 * 72                              ; 반 페이지 높이 12.9 cm → 포인트
    done := 0
    try {
        ws := xl.ActiveSheet
        cell := xl.ActiveCell
        col := cell.Column
        x := cell.Left, y := cell.Top
        last := ""
        for f in files {
            try {
                shp := ws.Shapes.AddPicture(f, 0, -1, x, y, -1, -1)   ; 파일 연결 안 함, 문서에 포함
                shp.LockAspectRatio := -1
                shp.Height := hgt                                      ; 비율 유지한 채 높이를 반 페이지로
                y := shp.Top + shp.Height + 8                          ; 다음 그림은 바로 아래에
                last := shp, done++
            } catch
                failed .= "`n· " f
        }
        if IsObject(last)                                              ; 다음 작업할 자리: 마지막 그림 아래 셀
            try ws.Cells(last.BottomRightCell.Row + 2, col).Select()
    } catch as err {
        MsgBox("그림을 넣지 못했습니다. 엑셀에서 셀을 편집 중이면 Esc 로 끝낸 뒤 다시 눌러 주세요.`n`n" err.Message, "이미지 엑셀에 넣기", "Icon! T8")
        return
    }
    try WinActivate("ahk_id " xlHwnd)
    if (failed != "")
        MsgBox(done "개를 넣었고, 아래는 넣지 못했습니다." failed, "이미지 엑셀에 넣기", "Icon! T15")
    else
        TrayTip("대문자아니에요", "이미지 " done "개를 반 페이지 높이로 엑셀에 넣었습니다.", 1)
}

; PDF → 쪽마다 PNG (PDF 와 같은 폴더의 "PDF이름_이미지" 폴더, 파일 이름 PDF이름_01.png …), 만든 파일 목록을 돌려줌
PdfToPngs(pdf) {
    static ps1 := A_Temp "\daemunja_pdf2png.ps1"
    static code := "
    (
param([string]$pdf, [string]$outDir, [double]$scale = 2)
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Runtime.WindowsRuntime
$null = [Windows.Storage.StorageFile, Windows.Storage, ContentType=WindowsRuntime]
$null = [Windows.Data.Pdf.PdfDocument, Windows.Data.Pdf, ContentType=WindowsRuntime]
$null = [Windows.Data.Pdf.PdfPageRenderOptions, Windows.Data.Pdf, ContentType=WindowsRuntime]
$null = [Windows.Storage.Streams.InMemoryRandomAccessStream, Windows.Storage.Streams, ContentType=WindowsRuntime]
$opName = 'IAsyncOperation' + [char]96 + '1'
$ms1 = [System.WindowsRuntimeSystemExtensions].GetMethods() | Where-Object { $_.Name -eq 'AsTask' -and $_.GetParameters().Count -eq 1 }
$asOp = ($ms1 | Where-Object { $_.GetParameters()[0].ParameterType.Name -eq $opName })[0]
$asAct = ($ms1 | Where-Object { $_.GetParameters()[0].ParameterType.Name -eq 'IAsyncAction' })[0]
function Await($op, [Type]$t) { $task = $asOp.MakeGenericMethod($t).Invoke($null, @($op)); $null = $task.Wait(-1); $task.Result }
function AwaitAct($a) { $task = $asAct.Invoke($null, @($a)); $null = $task.Wait(-1) }
$file = Await ([Windows.Storage.StorageFile]~~GetFileFromPathAsync($pdf)) ([Windows.Storage.StorageFile])
$doc = Await ([Windows.Data.Pdf.PdfDocument]~~LoadFromFileAsync($file)) ([Windows.Data.Pdf.PdfDocument])
$null = New-Item -ItemType Directory -Force -Path $outDir
$base = [IO.Path]~~GetFileNameWithoutExtension($pdf)
$n = [int]$doc.PageCount
$digits = [Math]~~Max(2, ([string]$n).Length)
for ($i = 0; $i -lt $n; $i++) {
    $page = $doc.GetPage([uint32]$i)
    $opt = New-Object Windows.Data.Pdf.PdfPageRenderOptions
    $opt.DestinationWidth = [uint32][Math]~~Round($page.Size.Width * $scale)
    $opt.DestinationHeight = [uint32][Math]~~Round($page.Size.Height * $scale)
    $mem = New-Object Windows.Storage.Streams.InMemoryRandomAccessStream
    AwaitAct ($page.RenderToStreamAsync($mem, $opt))
    $out = Join-Path $outDir ($base + '_' + ([string]($i + 1)).PadLeft($digits, '0') + '.png')
    $src = [System.IO.WindowsRuntimeStreamExtensions]~~AsStreamForRead($mem.GetInputStreamAt(0))
    $fs = [IO.File]~~Create($out)
    $src.CopyTo($fs)
    $fs.Close()
    $src.Dispose()
    $mem.Dispose()
    $page.Dispose()
}
    )"
    result := []
    SplitPath(pdf, , &dir, , &base)
    outDir := dir "\" base "_이미지"
    try FileDelete(ps1)
    try FileAppend(StrReplace(code, "~~", ":" ":"), ps1, "UTF-8")   ; 소스에 콜론 두 개를 그대로 쓰면 단축키 줄로 오인되어 ~~ 로 적어 둠
    ; 예전에 만든 같은 이름 쪽 이미지는 지우고 새로 만듦 (쪽 수가 줄었을 때 남지 않게)
    if DirExist(outDir)
        try FileDelete(outDir "\" base "_*.png")
    TrayTip("대문자아니에요", "PDF 를 이미지로 바꾸는 중…`n" base ".pdf", 1)
    try RunWait('powershell.exe -NoProfile -ExecutionPolicy Bypass -File "' ps1 '" -pdf "' pdf '" -outDir "' outDir '"', , "Hide")
    list := ""
    if DirExist(outDir)
        Loop Files, outDir "\" base "_*.png"
            list .= A_LoopFileFullPath "`n"
    list := RTrim(list, "`n")
    if (list != "")
        for f in StrSplit(Sort(list, "CLogical"), "`n")
            result.Push(f)
    return result
}

; 엑셀: 지금 통합 문서가 바이너리(.xlsb)가 아니면 같은 폴더·같은 이름의 .xlsb 로 다른 이름으로 저장 (Caps Lock + J 첫 단계) - 2026-12-16
;   이미 .xlsb 면 아무것도 하지 않음. 저장하지 못하면 "STOP" 을 돌려줘 남은 단계를 멈춤
ExcelSaveAsBinary() {
    hw := WinExist("ahk_class XLMAIN")
    xl := hw ? ExcelAppFromWindow(hw) : ""
    if !IsObject(xl) {
        MsgBox("엑셀에 연결하지 못했습니다. 엑셀 창을 한 번 클릭한 뒤 다시 눌러 주세요.", "바이너리로 저장", "Icon! T8")
        return "STOP"
    }
    try {
        wb := xl.ActiveWorkbook
        full := wb.FullName, dir := wb.Path
    } catch {
        MsgBox("열려 있는 통합 문서를 찾지 못했습니다. 셀을 편집 중이면 Esc 로 끝낸 뒤 다시 눌러 주세요.", "바이너리로 저장", "Icon! T8")
        return "STOP"
    }
    SplitPath(full, , , &ext, &nameNoExt)
    if (StrLower(ext) = "xlsb") {                       ; 이미 바이너리 파일 → 다른 이름으로 저장 생략
        try WinActivate("ahk_id " hw)
        return
    }
    if (dir = "") {
        MsgBox("아직 저장한 적 없는 파일입니다. 먼저 저장한 뒤 다시 실행해 주세요.", "바이너리로 저장", "Icon! T8")
        return "STOP"
    }
    target := dir "\" nameNoExt ".xlsb"
    if FileExist(target)
        && MsgBox(target "`n`n이 파일이 이미 있습니다. 덮어쓰고 계속할까요?", "바이너리로 저장", "YesNo Icon? 262144") != "Yes" {
        try WinActivate("ahk_id " hw)
        return "STOP"
    }
    try {
        xl.DisplayAlerts := false
        wb.SaveAs(target, 50)                           ; 50 = Excel 바이너리 통합 문서(.xlsb)
        xl.DisplayAlerts := true
    } catch as err {
        try xl.DisplayAlerts := true
        MsgBox("바이너리 파일로 저장하지 못했습니다.`n" target "`n`n" err.Message, "바이너리로 저장", "Icon! T10")
        return "STOP"
    }
    try WinActivate("ahk_id " hw)
    Sleep 300
}

; 엑셀: Caps Lock + J 첫 단계 - 지금 시트 1행(임시 행)에 표시가 있는지 확인, 없으면 제목으로 추천해 확인 팝업 (아니요 = 중단)
;   1행에 ^ 로 시작하는 제목이 하나도 없으면 임시 행 없음 → 중단. 있으면 꼭 필요한 표시도 확인
;   꼭: ^번호^ ^적요^ ^거래처^ ^차변^ + (^코드^ 또는 ^계정^). ^일자^ 는 있으면 씀
ExcelJournalCheckMarks() {
    hw := WinExist("ahk_class XLMAIN")
    xl := hw ? ExcelAppFromWindow(hw) : ""
    title := "임시 행 확인"
    if !IsObject(xl) {
        MsgBox("엑셀에 연결하지 못했습니다.", title, "Icon! T8")
        return "STOP"
    }
    try {
        ws := xl.ActiveSheet
        hv := ws.Range("A1:CZ2").Value2
    } catch {
        MsgBox("지금 시트의 1·2행을 읽지 못했습니다.", title, "Icon! T8")
        return "STOP"
    }
    have := Map(), row1 := Map(), row2 := Map()
    Loop 104 {
        v := XlText(SafeArrGet(hv, 1, A_Index)), w := XlText(SafeArrGet(hv, 2, A_Index))
        if (v != "")
            have[v] := true, row1[A_Index] := v
        if (w != "")
            row2[A_Index] := w
    }
    anyMark := false
    for v in have
        if (SubStr(v, 1, 1) = "^") {
            anyMark := true
            break
        }
    miss := JournalMissingMarks(have)
    if (anyMark && miss = "")
        return                                                       ; 표시 다 있음 → 계속
    ; 표시 추천: 임시 행이 있으면 2행 제목에서 빠진 표시만, 없으면 제목 행(1행, 1행이 비었으면 2행)에서 모두
    if anyMark {
        heads := row2, mode := "fill"
    } else if row1.Count {
        heads := row1, mode := "insert"
    } else {
        heads := row2, mode := "fill"
    }
    used := Map()
    for c, v in row1
        used[c] := 1                                                 ; 1행에 이미 글자가 있는 칸은 건드리지 않음
    if (mode = "insert")
        used := Map()
    sug := JournalSuggestMarks(heads, have, used)
    have2 := have.Clone()
    for c, m in sug
        have2[m] := true
    miss2 := JournalMissingMarks(have2)
    lst := ""
    for c, m in sug
        lst .= "  " RegExReplace(ws.Cells(1, c).Address(false, false), "\d+") "열  " heads[c] "  →  " m "`n"
    if (sug.Count = 0) {
        MsgBox((anyMark ? "1행(임시 행)에 아래 표시가 없어" : "1행에 ^ 로 시작하는 제목이 없어 = 임시 행이 없어")
            " Caps Lock + J 를 멈춥니다.`n`n" (anyMark ? miss "`n" : "") "제목에서 추천할 표시를 찾지 못했습니다."
            "`n제목 행 위에 임시 행을 넣고 ^번호^ 같은 표시를 적은 뒤 다시 실행해 주세요.", title, "Icon!")
        return "STOP"
    }
    ; 먼저 임시 행(없으면 1행 위에 새 행)에 추천 표시를 적고, 시트에서 보며 확인하는 팝업
    try {
        if (mode = "insert")
            ws.Rows(1).Insert()
        for c, m in sug
            ws.Cells(1, c).Value2 := m
        ws.Range("A1").Select()
    } catch as err {
        MsgBox("임시 행 표시를 적지 못했습니다.`n`n" err.Message, title, "Icon! T8")
        return "STOP"
    }
    try WinActivate("ahk_id " hw)
    head := (mode = "insert" ? "1행 위에 임시 행을 넣고 아래처럼 추천 표시를 적었습니다." : "1행(임시 행)에 아래처럼 추천 표시를 적었습니다.")
    if (miss2 != "") {
        MsgBox(head "`n`n" lst "`n찾지 못한 표시:`n" miss2 "`n시트 1행에 직접 적은 뒤 다시 Caps Lock + J 를 눌러 주세요.", "임시 행 표시 추천", "Icon! 262144")
        return "STOP"
    }
    if (MsgBox(head "`n시트 1행을 확인하고 맞으면 [예] 로 Caps Lock + J 를 계속합니다.`n`n" lst
        "`n[아니요] = 여기서 멈춤 (1행 표시를 고친 뒤 다시 Caps Lock + J)", "임시 행 표시 추천", "YesNo Icon? 262144") != "Yes")
        return "STOP"
    try WinActivate("ahk_id " hw)
}

SafeArrGet(arr, i, j) {
    try return arr[i, j]
    return ""
}

; Caps Lock + J 에 꼭 필요한 표시 중 없는 것 (글 목록, 다 있으면 "")
JournalMissingMarks(have) {
    miss := ""
    for m in ["^번호^", "^적요^", "^거래처^", "^차변^"]
        if !have.Has(m)
            miss .= "  " m "`n"
    if !have.Has("^코드^") && !have.Has("^계정^")
        miss .= "  ^코드^ 또는 ^계정^`n"
    return miss
}

; 제목(한글·영어)으로 임시 행 표시 추천 → Map(열 번호 → 표시). have 에 이미 있는 표시, used 의 열은 건너뜀
;   제목은 띄어쓰기·_·.·- 를 빼고 소문자로 비교. 표시마다 앞 규칙부터, 같은 규칙이면 왼쪽 열부터
JournalSuggestMarks(heads, have, used) {
    rules := [
        ["^일자^", "", ["^전표일자?$", "^전기일자?$", "^회계일자?$", "^postingdate$", "^pstngdate$", "^일자$", "^거래일자?$", "^documentdate$", "^docdate$", "^증빙일자?$", "^날짜$", "^date$", "일자", "date"]],
        ["^번호^", "사업자|등록|계좌|거래처|전화|우편|line|item|라인", ["^전표번호$", "^문서번호$", "^documentnumber$", "^documentno$", "^docno$", "^journalentry$", "^journalentryno$", "^entryno$", "^voucherno$", "^전표no$", "^번호$", "^no$", "전표번호", "documentnumber", "journalentry", "voucher"]],
        ["^거래처^", "코드|code|번호|no$|id$|number|번호", ["^거래처$", "^거래처명$", "^거래처명칭$", "^customer/vendor$", "^vendor/customer$", "^customervendor$", "^businesspartner$", "^bpname$", "^partner$", "^partnername$", "^vendor$", "^vendorname$", "^customer$", "^customername$", "^supplier$", "^suppliername$", "거래처", "partner", "vendor", "customer", "supplier"]],
        ["^계정^", "코드|code|번호|no$|number", ["^계정과목$", "^계정과목명$", "^계정명$", "^계정$", "^g/laccountname$", "^glaccountname$", "^g/lacctname$", "^accountname$", "^g/laccountshorttext$", "^g/lshorttext$", "^shorttext$", "^accountdescription$", "계정과목", "계정명", "accountname"]],
        ["^코드^", "거래처|partner|vendor|customer|supplier|tax|세금", ["^계정코드$", "^계정과목코드$", "^g/laccount$", "^glaccount$", "^g/lacct$", "^glacct$", "^g/l$", "^g/laccountnumber$", "^account$", "^accountcode$", "^accountnumber$", "^accountno$", "^code$", "^코드$", "계정코드", "g/laccount", "glaccount"]],
        ["^차변^", "대변|credit|cr$", ["^차변$", "^차변금액$", "^차변액$", "^debit$", "^debitamount$", "^debitamt$", "^dr$", "^amountinlocalcurrency$", "^amountincompanycodecurrency$", "^amountinlc$", "^amountlc$", "^localamount$", "^amount$", "^금액$", "차변", "debit", "amountin"]],
        ["^적요^", "코드|code", ["^적요$", "^적요내용$", "^적요명$", "^text$", "^itemtext$", "^lineitemtext$", "^linetext$", "^headertext$", "^description$", "^memo$", "^내역$", "^내용$", "적요", "itemtext", "description"]]
    ]
    norm := Map()
    for c, h in heads
        norm[c] := StrLower(RegExReplace(h, "[\s_.\-]"))
    taken := used.Clone(), sug := Map()
    for rule in rules {
        m := rule[1]
        if have.Has(m)
            continue
        hit := 0
        for pat in rule[3] {
            for c, h in norm {
                if taken.Has(c)
                    continue
                if (rule[2] != "" && RegExMatch(h, rule[2]) && !RegExMatch(pat, "^\^"))
                    continue
                if RegExMatch(h, pat) {
                    hit := c
                    break
                }
            }
            if hit
                break
        }
        if hit
            sug[hit] := m, taken[hit] := 1
    }
    return sug
}

; 엑셀: Caps Lock + J 의 이름 정의 - 맨 끝 시트(전표) 전용 이름으로, 바로 앞 시트(정리본)의 열을 가리킴 (2026-12-16)
;   이름 정의 창을 키로 조작하면 창이 늦게 떠서 어긋나는 일이 있어 엑셀에 직접 시킴. 시트 이름과 무관하게 시트 순서로 찾음
;   정리본 1행에 필터도 새로 걸어 둠 (2026-12-18)
ExcelJournalNames() {
    hw := WinExist("ahk_class XLMAIN")
    xl := hw ? ExcelAppFromWindow(hw) : ""
    if !IsObject(xl) {
        MsgBox("엑셀에 연결하지 못했습니다.", "이름 정의", "Icon! T8")
        return "STOP"
    }
    try {
        wb := xl.ActiveWorkbook
        n := wb.Worksheets.Count
        dst := wb.Worksheets.Item(n)                     ; 맨 끝 시트 = 전표
        src := wb.Worksheets.Item(n - 1)                 ; 바로 앞 시트 = 정리본
        sh := "='" StrReplace(src.Name, "'", "''") "'!"
        su := src.UsedRange
        last := Max(2, su.Row + su.Rows.Count - 1)                   ; 원본 자료의 실제 마지막 행까지만 (계산이 빨라짐)
        ; 열은 1행 제목으로 찾음 (2026-12-18 임시 행 방식: 열 위치가 파일마다 달라도 됨). 못 찾으면 예전 자리(C·G·H·N)
        cols := Map("일자-전표", "C", "C계정", "G", "+차변/-대변", "H", "적요", "N")
        hv := src.Range("A1:CZ1").Value2
        for h, def in cols.Clone() {
            loop 104 {
                if (Trim(SafeArrStr(hv, 1, A_Index)) = h) {
                    cols[h] := RegExReplace(src.Cells(1, A_Index).Address(false, false), "\d+")
                    break
                }
            }
        }
        for pair in [["분개_일자전표", "일자-전표"], ["분개_C계정", "C계정"], ["분개_금액", "+차변/-대변"], ["분개_적요", "적요"]] {
            c := cols[pair[2]]
            try dst.Names.Item(pair[1]).Delete()
            dst.Names.Add(pair[1], sh "$" c "$2:$" c "$" last)
        }
        ; 정리본 금액 열(+차변/-대변)은 숫자 → 오른쪽 정렬 (2026-12-18)
        try src.Range(cols["+차변/-대변"] "2:" cols["+차변/-대변"] last).HorizontalAlignment := -4152          ; xlRight
        ; 정리본 필터: 원본에 필터가 있었든 없었든 1행 제목에 새로 걸어 둠 (Ctrl+Shift+L 은 켜고 끄기라서 원본 상태에 따라 꺼질 수 있음, 2026-12-18)
        lastCol := 1
        loop 104
            if (Trim(SafeArrStr(hv, 1, A_Index)) != "")
                lastCol := A_Index
        try {
            src.AutoFilterMode := false
            src.Range(src.Cells(1, 1), src.Cells(last, lastCol)).AutoFilter()
        }
    } catch as err {
        MsgBox("이름을 정의하지 못했습니다.`n`n" err.Message, "이름 정의", "Icon! T10")
        return "STOP"
    }
    try WinActivate("ahk_id " hw)
}

; 엑셀: 전표 시트(Caps Lock + J 로 만든 모양)에서 일자-전표(B열)가 노란 음영인 행만 남기고 나머지 행 삭제,
;   그다음 계정 열마다 1행 절대값 합계가 0이면 열 숨기기, 0보다 크면 숨기기 취소 (Caps Lock + J J) - 2026-12-16
;   지금 앞에 있는 시트에서 동작 (시트 이름과 무관). 4행 = 제목, 5행부터 자료, D열부터 계정, 1행 = 절대값 합계
;   행을 지우기 전에 B열부터 끝 열까지(4행 아래)를 값으로 바꿈 (수식이 남아 있으면 지운 뒤 다시 채워져 음영과 어긋나므로)
ExcelJournalKeepYellow() {
    hw := WinExist("ahk_class XLMAIN")
    xl := hw ? ExcelAppFromWindow(hw) : ""
    title := "노란 전표만 남기기"
    if !IsObject(xl) {
        MsgBox("엑셀에 연결하지 못했습니다. 엑셀 창을 한 번 클릭한 뒤 다시 눌러 주세요.", title, "Icon! T8")
        return "STOP"
    }
    calcOld := ""
    try {
        ws := xl.ActiveSheet
        ; 마지막 행·열은 셀 값을 직접 읽어 찾음 (Ctrl+방향키 방식은 숨기거나 접은 열·거른 행을 건너뛰어 끝을 잘못 찾음)
        ur := ws.UsedRange
        uRow := ur.Row + ur.Rows.Count - 1, uCol := ur.Column + ur.Columns.Count - 1
        if (uRow < 5 || uCol < 4) {
            MsgBox("전표 시트 모양이 아닙니다.", title, "Icon! T8")
            return "STOP"
        }
        bv := ws.Range(ws.Cells(1, 2), ws.Cells(uRow, 2)).Value2
        lastRow := 4
        Loop uRow {
            if (A_Index > 4 && SafeArrStr(bv, A_Index, 1) != "")
                lastRow := A_Index                                     ; B열 마지막 행
        }
        hv := ws.Range(ws.Cells(4, 1), ws.Cells(4, uCol)).Value2
        jc := JournalCols(hv, uCol)                                    ; 계정 첫 열·끝 열, 적요 열 (빈 열 있는 예전 모양도 됨)
        first := jc.first, acctEnd := jc.acctEnd, lastCol := jc.lastCol
        if (!JournalBHead(SafeArrStr(hv, 1, 2)) || lastRow < 5 || acctEnd < first || acctEnd > lastCol) {
            MsgBox("전표 시트 모양이 아닙니다.`n(4행 B열 = +차변/-대변 또는 일자-전표, 5행부터 자료, C열부터 계정)`n`n전표 시트를 앞에 두고 다시 눌러 주세요.", title, "Icon! T10")
            return "STOP"
        }
        ; 제목 행 필터를 먼저 해제 (걸러져 가려진 행이 있으면 삭제·수식 복원에서 어긋남)
        if ws.AutoFilterMode
            ws.AutoFilterMode := false
        try ws.ShowAllData()
        ; 이 시트 전용 이름(분개_…)을 원본 자료의 실제 마지막 행까지만 가리키게 줄임 (10만 행 → 실제 행 수, 계산이 훨씬 빨라짐)
        JournalNamesTrim(ws)
        ; 남길 행 고르기: 노란 음영 + 같은 전표번호가 위에 이미 있으면 중복이라 뺌 (맨 위 것만 남김)
        n := lastRow - 4
        keepRow := Map(), seen := Map(), keep := 0, dup := 0
        Loop n {
            if GetKeyState("Esc", "P") {
                MsgBox("Esc 를 눌러 멈췄습니다. 아무것도 바꾸지 않았습니다.", title, "Iconi T5")
                return "STOP"
            }
            r := A_Index + 4
            if !IsYellowCell(ws.Cells(r, 2))
                continue
            v := SafeArrStr(bv, r, 1)
            if seen.Has(v) {
                dup++
                continue
            }
            seen[v] := 1, keepRow[r] := 1, keep++
        }
        del := n - keep
        if (keep = 0) {
            MsgBox("일자-전표(B열)에 노란 음영 셀이 없습니다.`n남길 전표에 노란 음영을 칠한 뒤 다시 눌러 주세요.", title, "Icon! T10")
            return "STOP"
        }
        if MsgBox("시트: " ws.Name "`n`n노란 음영 " keep "행만 남기고 " del "행을 삭제합니다." (dup ? "`n(노란 음영 중 중복 전표번호 " dup "행 포함)" : "") "`n삭제한 뒤에는 실행 취소(Ctrl+Z)가 되지 않습니다.`n`n계속할까요?", title, "YesNo Icon? 262144") != "Yes" {
            try WinActivate("ahk_id " hw)
            return "STOP"
        }
        TrayTip("대문자아니에요", "정리하는 중… (Esc = 멈춤)", 1)
        xl.ScreenUpdating := false
        calcOld := xl.Calculation
        xl.Calculation := -4135                                       ; 수동 계산 (지우는 동안 다시 계산하지 않게)
        ; ① 숨긴·접은 행을 모두 펼치고 행 윤곽을 1수준으로 (가려진 행이 삭제에서 빠지지 않게)
        rows := ws.Range(ws.Cells(5, 1), ws.Cells(lastRow, 1)).EntireRow
        rows.Hidden := false
        try rows.OutlineLevel := 1                                    ; 행 윤곽(그룹)은 모두 없앰
        ; ② B4:끝 열을 값으로 (수식이 남아 있으면 지운 뒤 다시 채워져 음영과 어긋남)
        blk := ws.Range(ws.Cells(4, 2), ws.Cells(lastRow, lastCol))
        blk.Value2 := blk.Value2
        ; ③ 지울 행을 한 번에 삭제: 빈 열에 표시 → 그 열로 거르기 → 보이는 행 삭제 → 표시 지움
        if (del > 0) {
            fc := lastCol + 3
            flags := ComObjArray(12, n + 1, 1)                        ; VT_VARIANT 2차원 배열 (0부터)
            flags[0, 0] := "삭제표시"
            Loop n
                flags[A_Index, 0] := keepRow.Has(A_Index + 4) ? "" : "x"
            fr := ws.Range(ws.Cells(4, fc), ws.Cells(lastRow, fc))
            fr.Value2 := flags
            fr.AutoFilter(1, "x")
            try ws.Range(ws.Cells(5, fc), ws.Cells(lastRow, fc)).SpecialCells(12).EntireRow.Delete()
            ws.AutoFilterMode := false
            ws.Columns(fc).Clear()
        }
        newLast := lastRow - del
        ; ④ 남은 행에 수식 복원: 계정 금액 = SUMIFS, 적요 = TEXTJOIN("/") 로 여러 적요 합침, Balance(A열) = 행 합계
        if (newLast >= 5) {
            ws.Range(ws.Cells(5, first), ws.Cells(newLast, acctEnd)).Formula := "=SUMIFS(분개_금액,분개_일자전표,$B5,분개_C계정," jc.letter "$4)"
            if (lastCol > acctEnd) {
                JournalGeneralFmt(ws.Range(ws.Cells(5, lastCol), ws.Cells(newLast, lastCol)))   ; 글자 서식(@)이면 수식이 글자로 보임
                ws.Range(ws.Cells(5, lastCol), ws.Cells(newLast, lastCol)).Formula2 := JournalNoteFormula(ws, 5)   ; 적요 = 모든 전표 시트에서 XLOOKUP (없으면 TEXTJOIN)
            }
            ws.Range(ws.Cells(5, 1), ws.Cells(newLast, 1)).Formula := JournalBalanceFormula(ws, first, acctEnd)   ; Balance = 계정 열만 (적요 전까지)
        }
        xl.Calculation := calcOld, calcOld := ""
        ws.Calculate()
        ; ⑤ 계정 열: 1행 절대값 합계 0 → 윤곽(그룹)으로 접기, 0보다 크면 그룹에서 빼고 펼침
        hid := 0, shown := 0
        r1 := ws.Range(ws.Cells(1, first), ws.Cells(1, acctEnd)).Value2
        cols := ws.Range(ws.Cells(1, first), ws.Cells(1, acctEnd)).EntireColumn
        cols.Hidden := false
        try cols.OutlineLevel := 1
        Loop acctEnd - first + 1 {
            v := ""
            try v := r1[1, A_Index]
            if (!IsNumber(v) || v = 0) {
                ws.Columns(A_Index + first - 1).OutlineLevel := 2
                hid++
            } else
                shown++
        }
        rowHid := 0
        ws.Outline.ShowLevels(0, 1)                                   ; 열 윤곽만 1수준까지 = 그룹 접기 ([+] 로 펼침), 행은 건드리지 않음
        xl.ScreenUpdating := true
        try ws.Range("B5").Select()
    } catch as err {
        try xl.Calculation := (calcOld != "" ? calcOld : -4105)
        try xl.ScreenUpdating := true
        MsgBox("작업 중 문제가 생겼습니다.`n`n" err.Message, title, "Icon! T10")
        return "STOP"
    }
    try WinActivate("ahk_id " hw)
    TrayTip("대문자아니에요", "전표 " keep "개만 남겼습니다. 계정 열 " shown "개 표시, " hid "개 접음.", 1)
}

; 시트 전용 이름(분개_…)이 가리키는 범위를 원본 시트의 실제 마지막 행까지로 줄임
JournalNamesTrim(ws) {
    for nm in ["분개_일자전표", "분개_C계정", "분개_금액", "분개_적요"] {
        try {
            nmObj := ws.Names.Item(nm)
            rr := nmObj.RefersToRange
            src := rr.Worksheet
            su := src.UsedRange
            last := su.Row + su.Rows.Count - 1
            if (last < 2)
                continue
            addr := src.Range(src.Cells(2, rr.Column), src.Cells(last, rr.Column)).Address
            nmObj.RefersTo := "='" StrReplace(src.Name, "'", "''") "'!" addr
        }
    }
}

; 엑셀: 지금 셀이 있는 열에서 자료가 이어진 영역(Ctrl+↑ ~ Ctrl+↓ 범위)을 소수점 둘째 자리 % 서식 + 오른쪽 정렬 (Caps Lock + 5 / %) - 2026-12-17
;   셀 선택(블록)은 바꾸지 않음. Shift 를 누른 채여도 키 입력이 아니라 엑셀에 직접 시켜서 영향 없음
ExcelColumnPercent() {
    hw := WinExist("ahk_class XLMAIN")
    xl := hw ? ExcelAppFromWindow(hw) : ""
    if !IsObject(xl) {
        MsgBox("엑셀에 연결하지 못했습니다.", "열 % 서식", "Icon! T8")
        return "STOP"
    }
    try {
        c := xl.ActiveCell
        ws := c.Worksheet
        isEmpty(cell) => (cell.Formula = "")
        top := c, bot := c
        if (c.Row > 1 && !isEmpty(c.Offset(-1, 0)))
            top := c.End(-4162)                         ; xlUp - 위로 이어진 자료의 맨 위
        if (c.Row < ws.Rows.Count && !isEmpty(c.Offset(1, 0)))
            bot := c.End(-4121)                         ; xlDown - 아래로 이어진 자료의 맨 아래
        rng := ws.Range(top, bot)
        rng.NumberFormat := "0.00%"
        rng.HorizontalAlignment := -4152                ; xlRight
    } catch as err {
        MsgBox("서식을 바꾸지 못했습니다. 셀을 편집 중이면 Esc 로 끝낸 뒤 다시 눌러 주세요.`n`n" err.Message, "열 % 서식", "Icon! T8")
        return "STOP"
    }
}

; 엑셀: Caps Lock + J 본체 - 임시 행(1행 표시)이 있는 분개장 원본 시트(지금 앞에 있는 시트)로 정리본(원장 (2))과 '모든 전표' 시트를 만듦
;   키 입력 대신 엑셀에 직접 시켜서 빠르고, 다른 창으로 가도 안전함. 표시 위치가 파일마다 달라도 됨 (SAP · 더존)
;   ① 원본 시트를 맨 끝에 복사 → 적요·거래처는 원본 열 그대로(2행 제목만 바꿈) → 맨 앞 A 일자-전표 · B C계정 · C +차변/-대변 → 값으로
;      수식에 쓴 원본 열(1행에 표시가 있는 열, 적요·거래처 빼고 + ^차변^ 오른쪽 대변 열) 삭제 → 임시 행 삭제
;      맑은 고딕 11, C열 숫자 서식·오른쪽 정렬, A1:C1 가운데, 1행 줄 바꿈, A~C열 너비 자동(적요 등 원본 열 너비는 그대로), 필터, C2 틀 고정
;   ② 맨 끝에 '모든 전표': 1행 ABS(절대값 합계) · 2행 합계 · 4행 제목 · 5행부터 전표, A열 Balance = 계정 열만 합계, 적요는 "/" 로 합침
ExcelJournalBuild() {
    hw := WinExist("ahk_class XLMAIN")
    xl := hw ? ExcelAppFromWindow(hw) : ""
    title := "분개장 정리"
    if !IsObject(xl) {
        MsgBox("엑셀에 연결하지 못했습니다. 엑셀 창을 한 번 클릭한 뒤 다시 눌러 주세요.", title, "Icon! T8")
        return "STOP"
    }
    calcOld := "", evOld := "", data := "", stage := 0, src := ""
    OV(r, c) {                                                         ; 원본 값 읽기 (범위 밖·오류 값은 빈칸)
        if (c < 1)
            return ""
        try return data[r, c]
        return ""
    }
    numFmt := "#,##0;[빨강](#,##0);-"
    colL(ws, c) => RegExReplace(ws.Cells(1, c).Address(false, false), "\d+")
    ; 진단 기록: 실행할 때마다 J_log.txt 를 새로 씀 (어느 단계에서 멈췄는지 확인용, 2026-12-21)
    logF := A_ScriptDir "\J_log.txt"
    try FileDelete(logF)
    JL(s) {
        try FileAppend(FormatTime(, "HH:mm:ss") "  " s "`r`n", logF, "UTF-8")
    }
    JL("시작  AHK " A_AhkVersion " " (A_PtrSize * 8) "bit")
    try {
        wb := xl.ActiveWorkbook
        org := xl.ActiveSheet
        ; 1행(임시 행) 표시 위치
        hv := org.Range("A1:CZ1").Value2
        mk := Map(), marked := Map()
        Loop 104 {
            v := Trim(SafeArrStr(hv, 1, A_Index))
            if (v = "")
                continue
            marked[A_Index] := v
            if !mk.Has(v)
                mk[v] := A_Index
        }
        miss := ""
        for m in ["^번호^", "^적요^", "^거래처^", "^차변^"]
            if !mk.Has(m)
                miss .= "  " m "`n"
        if !mk.Has("^코드^") && !mk.Has("^계정^")
            miss .= "  ^코드^ 또는 ^계정^`n"
        if (miss != "") {
            MsgBox("1행(임시 행)에 아래 표시가 없어 멈춥니다.`n`n" miss, title, "Icon! T10")
            return "STOP"
        }
        ; 원본 시트를 한 번에 읽음 (필터로 가려진 행도 포함). 시트 복사·클립보드·수식 계산 없이 앱 안에서 계산
        su := org.UsedRange
        oLastCol := su.Column + su.Columns.Count - 1
        last := su.Row + su.Rows.Count - 1
        ; UsedRange 가 서식 등으로 실제 자료보다 훨씬 크게 잡히면(오른쪽 끝·아래 끝까지) 빈 칸 수백만 개를 읽고 쓰다
        ; 메모리 부족(0x8007000E)이 남 → 열은 2행 제목이 있는 마지막 열까지, 행은 번호·일자 열의 마지막 자료 행까지만 (2026-12-21)
        hLast := 0
        try {
            h2 := org.Range(org.Cells(2, 1), org.Cells(2, oLastCol)).Value2
            Loop oLastCol
                if (Trim(SafeArrStr(h2, 1, A_Index)) != "")
                    hLast := A_Index
        }
        if hLast
            oLastCol := hLast
        for c in marked
            oLastCol := Max(oLastCol, c)
        oLastCol := Max(oLastCol, mk["^차변^"] + 1)
        try {
            lr := org.Cells(org.Rows.Count, mk["^번호^"]).End(-4162).Row          ; xlUp
            if mk.Has("^일자^")
                lr := Max(lr, org.Cells(org.Rows.Count, mk["^일자^"]).End(-4162).Row)
            if (lr >= 3)
                last := Min(last, lr)
        }
        if (last < 3) {
            MsgBox("원본 시트에 자료가 없습니다. (1행 임시 행 · 2행 제목 · 3행부터 자료)", title, "Icon! T8")
            return "STOP"
        }
        JL("읽기 범위  행 " last "  열 " oLastCol)
        data := org.Range(org.Cells(2, 1), org.Cells(last, oLastCol)).Value2   ; data[1, c] = 2행 제목, data[r, c] = 원본 r+1 행
        cNo := mk["^번호^"], cDt := mk.Has("^일자^") ? mk["^일자^"] : 0
        cDr := mk["^차변^"], cCr := cDr + 1
        cCd := mk.Has("^코드^") ? mk["^코드^"] : 0, cAc := mk.Has("^계정^") ? mk["^계정^"] : 0
        cJz := mk["^적요^"]
        ; 마지막 자료 행: 번호·일자가 모두 빈 행은 끝에서부터 뺌
        n := last - 2
        while (n > 0 && XlText(OV(n + 1, cNo)) = "" && XlText(OV(n + 1, cDt)) = "")
            n--
        if (n < 1) {
            MsgBox("원본 시트에 자료가 없습니다. (1행 임시 행 · 2행 제목 · 3행부터 자료)", title, "Icon! T8")
            return "STOP"
        }
        ; A 일자-전표 · B C계정 · C +차변/-대변
        kA := [], kB := [], kC := [], kJ := [], tot := 0
        Loop n {
            r := A_Index + 1
            no := XlText(OV(r, cNo))
            if cDt {
                dv := OV(r, cDt)
                a := (XlText(dv) = "" && no = "") ? "" : XlDate(dv) "-" no
            } else
                a := no
            kA.Push(a)
            kB.Push(XlText(OV(r, cCd)) XlText(OV(r, cAc)))
            amt := XlNum(OV(r, cDr)) - XlNum(OV(r, cCr))              ; 글자(SAP 의 KRW 등)는 0
            kC.Push(amt + 0.0), tot += amt                           ; 실수로 (큰 정수는 엑셀이 못 받는 64비트 정수가 됨)
            kJ.Push(XlText(OV(r, cJz)))
            if !Mod(A_Index, 300) {
                JobCheckAbort()                                       ; 진행 중 팝업 [중단]
                JobProgressFrac(0.35 * A_Index / n)
            }
        }
        JobCheckAbort()
        ; 남길 원본 열: 1행에 표시가 없는 열 + ^적요^ · ^거래처^ (수식에 쓴 열과 ^차변^ 오른쪽 대변 열은 뺌)
        del := Map()
        for c, v in marked
            if (v != "^적요^" && v != "^거래처^")
                del[c] := 1
        if !(marked.Has(cCr) && (marked[cCr] = "^적요^" || marked[cCr] = "^거래처^"))
            del[cCr] := 1
        keep := []
        Loop oLastCol
            if !del.Has(A_Index)
                keep.Push(A_Index)
        lastCol := 3 + keep.Length
        JL("자료 행 " n "  남길 열 " keep.Length)

        xl.ScreenUpdating := false
        try evOld := xl.EnableEvents, xl.EnableEvents := false
        calcOld := xl.Calculation
        xl.Calculation := -4135                                       ; 수동 계산

        ; ── ① 정리본 (원본 시트는 바꾸지 않음) ──
        JobProgressFrac(0.35)
        stage := 1
        JL("① 정리본 만들기")
        src := wb.Worksheets.Add(, wb.Worksheets.Item(wb.Worksheets.Count))
        base := SubStr(org.Name, 1, 26)
        Loop 9 {
            try {
                src.Name := base " (" (A_Index + 1) ")"
                break
            }
        }
        src.Cells.Font.Name := "맑은 고딕"
        src.Cells.Font.Size := 11
        ; 제목
        hd := ["일자-전표", "C계정", "+차변/-대변"]
        for c in keep {
            h := (c = cJz) ? "적요" : (c = mk["^거래처^"]) ? "거래처" : OV(1, c)
            hd.Push(h)
        }
        src.Range(src.Cells(1, 1), src.Cells(1, lastCol)).Value2 := ComArr1(hd)
        ; A·B 는 글자로 ("00001" 이 숫자로 바뀌지 않게), C 는 숫자
        src.Range("A:B").NumberFormat := "@"
        ab := ComObjArray(12, n, 2), cv := ComObjArray(12, n, 1)
        Loop n {
            ab[A_Index - 1, 0] := kA[A_Index], ab[A_Index - 1, 1] := kB[A_Index]
            cv[A_Index - 1, 0] := kC[A_Index]
        }
        src.Range("A2:B" (n + 1)).Value2 := ab
        src.Range("C2:C" (n + 1)).Value2 := cv
        ; 남긴 원본 열: 원본 표시 형식·너비 그대로, 숫자처럼 보이는 글자가 있는 열은 글자 형식
        if keep.Length {
            for k, c in keep {
                txt := false
                Loop n {
                    x := OV(A_Index + 1, c)
                    if (Type(x) = "String" && RegExMatch(x, "^\s*([-+0-9.,/:\s]+|=.*)$") && Trim(x) != "") {
                        txt := true
                        break
                    }
                }
                col := src.Columns(3 + k)
                try col.NumberFormat := txt ? "@" : org.Cells(3, c).NumberFormat
                try col.ColumnWidth := org.Columns(c).ColumnWidth
                try col.HorizontalAlignment := org.Cells(3, c).HorizontalAlignment
            }
            ; 큰 분개장은 한 번에 쓰면 메모리 부족(0x8007000E) → 행을 나눠서 씀 (2026-12-21)
            nK := keep.Length, step := Max(100, 50000 // nK), r0 := 0
            while (r0 < n) {
                cnt := Min(step, n - r0)
                kv := ComObjArray(12, cnt, nK)
                Loop cnt {
                    i := A_Index
                    for k, c in keep
                        try kv[i - 1, k - 1] := OV(r0 + i + 1, c)
                }
                JL("  남긴 열 쓰기 " (r0 + 1) "~" (r0 + cnt) " 행")
                src.Range(src.Cells(r0 + 2, 4), src.Cells(r0 + cnt + 1, lastCol)).Value2 := kv
                kv := ""
                r0 += cnt
                JobCheckAbort()
                JobProgressFrac(0.4 + 0.2 * r0 / n)
            }
        }
        src.Columns(3).NumberFormatLocal := numFmt
        src.Columns(3).HorizontalAlignment := -4152                   ; 오른쪽
        src.Range(src.Cells(1, 1), src.Cells(1, lastCol)).NumberFormat := "@"
        src.Range("A1:C1").HorizontalAlignment := -4108               ; 새 제목 가운데
        src.Rows(1).WrapText := true
        src.Range("A:C").EntireColumn.AutoFit()                       ; 너비 자동은 새 A~C열만 (적요 등 원본 열은 원본 너비)
        src.Rows(1).AutoFit()
        ; 필터는 걸지 않음 (다음 단계가 더 빠름. 필요하면 Ctrl+Shift+L)
        last := n + 1
        ; 통합 문서 이름 "JET_DATA" = 정리본 전체 범위 (J 의 피벗 만들기 Key Tips 가 원본 범위로 입력. 범위 칸에 한글 입력이 꼬이지 않게 영문 이름, 2026-12-21)
        try wb.Names.Item("JET_DATA").Delete()
        try wb.Names.Add("JET_DATA", "='" StrReplace(src.Name, "'", "''") "'!$A$1:$" colL(src, lastCol) "$" last)
        stage := 2                                                    ; 정리본 완성
        JobProgressFrac(0.65)
        ; 차대 검증: +차변/-대변 합계가 0 이 아니면 정리본까지만 만들고 멈춤 (원 단위 미만 오차는 무시)
        if (Abs(tot) >= 0.5) {
            xl.Calculation := calcOld, calcOld := ""
            try xl.EnableEvents := evOld
            xl.ScreenUpdating := true
            src.Activate()
            MsgBox("+차변/-대변 합계가 0 이 아닙니다: " Format("{:.0f}", tot) "`n차변·대변이 맞지 않아 여기서 멈춥니다. (정리본 시트 " src.Name " 까지만 만들었습니다)`n`n원본 자료나 임시 행 표시(^차변^ 위치)를 확인해 주세요.", title, "Icon!")
            return "STOP"
        }
        jz := 0
        for k, c in keep
            if (c = cJz)
                jz := 3 + k

        ; ── ② 모든 전표: 전표별 × 계정별 금액을 앱 안에서 합산해 값으로 씀 (무거운 동적 배열 수식 없음) ──
        order := [], idx := Map(), gs := Map(), sums := Map(), notes := [], seen := []
        Loop n {
            k := kA[A_Index]
            if (k = "")
                continue
            if !idx.Has(k) {
                order.Push(k), idx[k] := order.Length
                notes.Push([]), seen.Push(Map())
            }
            i := idx[k]
            g := kB[A_Index]
            if (g != "") {
                gs[g] := 1
                key := k "`t" g
                sums[key] := (sums.Has(key) ? sums[key] : 0) + kC[A_Index]
            }
            j := kJ[A_Index]
            if (j != "" && !seen[i].Has(j))
                seen[i][j] := 1, notes[i].Push(j)
            if !Mod(A_Index, 300) {
                JobCheckAbort()
                JobProgressFrac(0.65 + 0.15 * A_Index / n)
            }
        }
        accts := []
        if gs.Count {
            s := ""
            for g in gs
                s .= (s = "" ? "" : "`n") g
            Loop Parse Sort(s), "`n"
                accts.Push(A_LoopField)
        }
        nV := Max(order.Length, 1), nA := Max(accts.Length, 1)
        JL("② 모든 전표  전표 " order.Length "  계정 " accts.Length)
        data := ""                                                    ; 원본 읽은 값은 더 안 씀 → 메모리 비움

        JobCheckAbort()
        JobProgressFrac(0.8)
        ws := wb.Worksheets.Add(, src)                                ; 정리본 바로 뒤(맨 끝)
        try ws.Name := "모든 전표"
        sh := "='" StrReplace(src.Name, "'", "''") "'!"
        jzL := colL(src, Max(jz, 1))
        for pair in [["분개_일자전표", "$A$2:$A$" last], ["분개_C계정", "$B$2:$B$" last], ["분개_금액", "$C$2:$C$" last], ["분개_적요", "$" jzL "$2:$" jzL "$" last]] {
            try ws.Names.Item(pair[1]).Delete()
            ws.Names.Add(pair[1], sh pair[2])                         ; 이 시트 전용 이름 (전표 검색 시트·J J 가 씀)
        }
        acctEnd := 2 + nA, jcol := acctEnd + 1, lastRow := 4 + nV
        aL := colL(ws, acctEnd)
        ws.Cells.Font.Name := "맑은 고딕"
        ws.Cells.Font.Size := 11
        ws.Cells.NumberFormatLocal := numFmt
        ws.Range("A4").Value2 := "Balance"
        ws.Range("B4").Value2 := "+차변/-대변"                          ; B4 제목 (2026-12-21 일자-전표 → +차변/-대변)
        ws.Cells(4, jcol).Value2 := "적요"
        ws.Range("B1").Value2 := "ABS"
        if accts.Length {
            r4 := ws.Range(ws.Cells(4, 3), ws.Cells(4, acctEnd))
            r4.NumberFormat := "@"
            r4.Value2 := ComArr1(accts)
        }
        if order.Length {
            bv := ComObjArray(12, nV, 1), jv := ComObjArray(12, nV, 1)
            longest := 0
            for i, k in order {
                bv[i - 1, 0] := k
                t := ""
                for x in notes[i]
                    t .= (t = "" ? "" : "/") x
                if (StrLen(t) > 32000)                                ; 엑셀 셀 한 칸 글자 한도(32767) 넘으면 자름
                    t := SubStr(t, 1, 32000)
                longest := Max(longest, StrLen(t))
                jv[i - 1, 0] := t
            }
            JL("  일자-전표 쓰기")
            ws.Range("B5:B" lastRow).NumberFormat := "@"
            ws.Range("B5:B" lastRow).Value2 := bv
            bv := ""
            ; 적요: 글자 형식으로 먼저 바꿔 쓰고(엑셀이 "-…"·"=…"·"1/2" 같은 글을 수식·날짜로 바꾸려다 0x8007000E 가 남),
            ;       2000행씩 나눠 쓰며 실패한 묶음은 한 칸씩 씀. 다 쓴 뒤 일반 서식으로 되돌림 (전표 검색·J J 가 수식을 넣음) (2026-12-21)
            JL("  적요 쓰기  가장 긴 적요 " longest " 자")
            jr := ws.Range(ws.Cells(5, jcol), ws.Cells(lastRow, jcol))
            jr.NumberFormat := "@"
            r0 := 0
            while (r0 < nV) {
                cnt := Min(2000, nV - r0)
                cv2 := ComObjArray(12, cnt, 1)
                Loop cnt
                    cv2[A_Index - 1, 0] := jv[r0 + A_Index - 1, 0]
                try
                    ws.Range(ws.Cells(5 + r0, jcol), ws.Cells(4 + r0 + cnt, jcol)).Value2 := cv2
                catch as e2 {
                    JL("    적요 " (r0 + 1) "~" (r0 + cnt) " 묶음 실패 → 한 칸씩: " e2.Message)
                    Loop cnt {
                        i := r0 + A_Index
                        try
                            ws.Cells(4 + i, jcol).Value2 := jv[i - 1, 0]
                        catch
                            JL("    적요 못 씀 " (4 + i) " 행: " SubStr(jv[i - 1, 0], 1, 80))
                    }
                }
                cv2 := ""
                r0 += cnt
            }
            jv := ""
            JournalGeneralFmt(jr)
            ; 전표 × 계정 금액: 큰 분개장(전표 수 × 계정 수)은 한 번에 쓰면 메모리 부족(0x8007000E) → 행을 나눠서 씀 (2026-12-21)
            if accts.Length {
                step := Max(50, 50000 // nA), r0 := 0
                while (r0 < nV) {
                    cnt := Min(step, nV - r0)
                    mv := ComObjArray(12, cnt, nA)
                    Loop cnt {
                        i := A_Index, k := order[r0 + i]
                        for a, g in accts {
                            key := k "`t" g
                            if sums.Has(key)                   ; 그 전표에 없는 계정은 빈칸 (0 을 모두 채우면 엑셀 메모리가 모자람)
                                mv[i - 1, a - 1] := sums[key] + 0.0
                        }
                    }
                    JL("  금액 쓰기 " (r0 + 1) "~" (r0 + cnt) " 행 × " nA " 열")
                    ws.Range(ws.Cells(5 + r0, 3), ws.Cells(4 + r0 + cnt, acctEnd)).Value2 := mv
                    mv := ""
                    r0 += cnt
                    JobCheckAbort()
                    JobProgressFrac(0.8 + 0.12 * r0 / nV)
                }
            }
        }
        JL("  합계 수식")
        ws.Range("A5:A" lastRow).Formula := "=SUM(C5:" aL "5)"            ; Balance = 계정 열만 (적요 전까지)
        ws.Range("C2:" aL "2").Formula := "=SUM(C5:C100001)"
        ws.Range("C1:" aL "1").Formula2 := "=SUM(ABS(C5:C100001))"
        ws.Range("A2").Formula := "=SUM(A5:A100001)"
        ws.Range("B2").Formula := "=SUM(C2:" aL "2)"
        hdr := ws.Range(ws.Cells(4, 1), ws.Cells(4, jcol))
        for c in [hdr, ws.Range("B1")] {
            c.Font.Bold := true
            c.HorizontalAlignment := -4108                            ; 가운데
            c.Interior.Color := 0xF2F2F2                              ; 연한 회색
        }
        hdr.WrapText := true
        ws.Columns(1).ColumnWidth := 15.3
        ws.Range(ws.Cells(1, 3), ws.Cells(1, acctEnd)).EntireColumn.ColumnWidth := 18.4
        ws.Columns(jcol).ColumnWidth := 17.3
        JobProgressFrac(0.95)
        JL("  계산 · 틀 고정")
        ; 계산 한 번 (가벼운 합계 수식만 남음)
        xl.Calculation := calcOld, calcOld := ""
        try xl.EnableEvents := evOld
        ws.Columns(2).AutoFit()                                       ; B열(일자-전표) 너비 자동
        ws.Rows(4).AutoFit()
        xl.ScreenUpdating := true                                     ; 틀 고정은 화면을 켠 뒤에
        ; 틀 고정: 정리본 C2, 모든 전표 C5
        src.Activate()
        win := xl.ActiveWindow
        win.FreezePanes := false
        win.ScrollRow := 1, win.ScrollColumn := 1
        src.Range("C2").Select()
        win.FreezePanes := true
        src.Range("A1").Select()
        ws.Activate()
        win := xl.ActiveWindow
        win.FreezePanes := false
        win.ScrollRow := 1, win.ScrollColumn := 1
        ws.Range("C5").Select()
        win.FreezePanes := true
    } catch as err {
        try xl.Calculation := (calcOld != "" ? calcOld : -4105)
        try xl.EnableEvents := (evOld != "" ? evOld : true)
        if (err.Message = "__ABORT__") {                              ; 진행 중 팝업에서 [중단] → 새 시트 정리는 J 가 함
            try xl.ScreenUpdating := true
            return "STOP"
        }
        try xl.ScreenUpdating := true
        JL("오류: " err.Message "  (줄 " err.Line ", " err.What ")")
        MsgBox("분개장을 정리하지 못했습니다.`n`n" err.Message, title, "Icon! T10")
        return "STOP"
    }
    try WinActivate("ahk_id " hw)
}

; 적요 수식 (r 행 기준): '모든 전표' 시트가 따로 있으면 그 시트의 적요(전표별로 이미 "/" 로 합친 값)를 XLOOKUP 으로 가져옴 - 빠름
;   지금 시트가 모든 전표 자신이거나 모든 전표 시트·적요 열을 못 찾으면 예전 TEXTJOIN(UNIQUE(FILTER)) 수식
JournalNoteFormula(ws, r) {
    old := '=TEXTJOIN("/",TRUE,UNIQUE(FILTER(분개_적요,분개_일자전표=$B' r ',"")))'
    try {
        all := ws.Parent.Worksheets.Item("모든 전표")
        if (all.Name = ws.Name)
            return old
        hr := JournalHeaderRow(all)
        if !hr
            return old
        ur := all.UsedRange
        uc := ur.Column + ur.Columns.Count - 1
        hv := all.Range(all.Cells(hr, 1), all.Cells(hr, uc)).Value2
        jz := 0
        Loop uc
            if (SafeArrStr(hv, 1, A_Index) = "적요")
                jz := A_Index
        if (jz < 3)
            return old
        L := RegExReplace(all.Cells(1, jz).Address(false, false), "\d+")
        s1 := hr + 1
        q := '"'
        return "=XLOOKUP($B" r ",'모든 전표'!$B$" s1 ":$B$100001,'모든 전표'!$" L "$" s1 ":$" L "$100001," q q ")&" q q
    }
    return old
}

; 칸 서식을 일반으로 (안 되면 표시 형식 "G/표준", 그래도 안 되면 그대로 둠 - 오류로 멈추지 않게)
JournalGeneralFmt(rng) {
    try {
        rng.NumberFormat := "General"
        return
    }
    try {
        rng.NumberFormatLocal := "G/표준"
        return
    }
    try rng.ClearFormats()
}

; 엑셀 셀 값(Value2) → 글자. 정수인 숫자는 소수점 없이 (1.0 → "1"), 오류 값 등은 빈칸
XlText(v) {
    try {
        if (Type(v) = "Float") {
            if (v = Floor(v) && Abs(v) < 1e15)
                return Format("{:d}", Integer(v))
            return RTrim(RTrim(Format("{:.10f}", v), "0"), ".")
        }
        if (Type(v) = "Integer")
            return String(v)
        if (Type(v) = "String")
            return Trim(v)
    }
    return ""
}

; 엑셀 셀 값 → 숫자 (숫자가 아니면 0, 엑셀 N() 과 같음)
XlNum(v) {
    t := Type(v)
    return (t = "Float" || t = "Integer") ? v : 0
}

; 엑셀 날짜(일련번호) → yyyy-mm-dd (엑셀 TEXT(x,"yyyy-mm-dd") 과 같게: 빈칸은 1900-01-00, 글자는 그대로)
XlDate(v) {
    t := Type(v)
    if (t = "Float" || t = "Integer") {
        d := Floor(v)
        if (d < 1)
            return "1900-01-00"
        if (d < 61)
            d += 1                                                    ; 엑셀 1900-02-29 오류 보정
        return FormatTime(DateAdd("18991230", Integer(d), "Days"), "yyyy-MM-dd")
    }
    s := XlText(v)
    return (s = "") ? "1900-01-00" : s
}

; AHK 배열 → 엑셀 한 줄(1행 n열)에 넣을 2차원 배열
ComArr1(a) {
    arr := ComObjArray(12, 1, a.Length)
    for i, v in a
        arr[0, i - 1] := v
    return arr
}

; 엑셀: Caps Lock + H - '모든 전표' 시트에서 주말·공휴일(대체·임시 공휴일 포함) 전표만 남긴 시트를 같은 모양으로 만듦
;   일자-전표(B열) 앞 10글자(yyyy-mm-dd)로 판단. 일자가 없는 전표는 뺌
;   공휴일 목록은 KoreaHolidays(). 목록에 없는 날(새로 지정된 임시 공휴일 등)은 대문자아니에요.ini [holidays] 의 extra= 에 2027-01-02,2027-03-04 처럼 더 적으면 됨
ExcelHolidaySheet() {
    hw := WinExist("ahk_class XLMAIN")
    xl := hw ? ExcelAppFromWindow(hw) : ""
    title := "주말·공휴일 전표"
    if !IsObject(xl) {
        MsgBox("엑셀에 연결하지 못했습니다. 엑셀 창을 한 번 클릭한 뒤 다시 눌러 주세요.", title, "Icon! T8")
        return "STOP"
    }
    calcOld := ""
    try {
        wb := xl.ActiveWorkbook
        src := ""
        try src := wb.Worksheets.Item("모든 전표")
        if !IsObject(src) {
            MsgBox("'모든 전표' 시트가 없습니다. 먼저 Caps Lock + J 로 만들어 주세요.", title, "Icon! T10")
            return "STOP"
        }
        hr := JournalHeaderRow(src)
        if !hr {
            MsgBox("'모든 전표' 시트 모양이 아닙니다. (B열 제목 = +차변/-대변)", title, "Icon! T10")
            return "STOP"
        }
        ur := src.UsedRange
        uRow := ur.Row + ur.Rows.Count - 1, uCol := ur.Column + ur.Columns.Count - 1
        if (uRow <= hr) {
            MsgBox("'모든 전표' 시트에 전표가 없습니다.", title, "Icon! T8")
            return "STOP"
        }
        bv := src.Range(src.Cells(hr + 1, 2), src.Cells(uRow, 2)).Value2
        n := uRow - hr
        hol := KoreaHolidays()
        keepRow := Map(), keep := 0, last := 0
        Loop n {
            k := SafeArrStr(bv, A_Index, 1)
            if (k = "")
                continue
            last := A_Index
            if !RegExMatch(k, "^(\d{4})-(\d{2})-(\d{2})", &dm)
                continue
            d := dm[1] dm[2] dm[3]
            wd := ""
            try wd := FormatTime(d, "WDay")                            ; 1 = 일요일, 7 = 토요일
            if (wd = "")
                continue
            if (wd = 1 || wd = 7 || hol.Has(dm[0])) {
                keepRow[A_Index] := 1, keep++
            }
        }
        if !keep {
            MsgBox("'모든 전표' 에 주말·공휴일 전표가 없습니다.", title, "Iconi T8")
            return "STOP"
        }
        calcOld := xl.Calculation
        xl.Calculation := -4135
        xl.ScreenUpdating := false
        src.Copy(, wb.Worksheets.Item(wb.Worksheets.Count))          ; 맨 끝에 복사 (모양 그대로)
        ws := wb.Worksheets.Item(wb.Worksheets.Count)
        nm := "주말·공휴일 전표"
        Loop 9 {
            try {
                ws.Name := (A_Index = 1) ? nm : nm " (" A_Index ")"
                break
            }
        }
        if ws.AutoFilterMode
            ws.AutoFilterMode := false
        ; 지울 행(주말·공휴일이 아닌 전표)을 빈 열에 표시 → 그 열로 걸러 보이는 행만 한 번에 삭제
        del := last - keep
        if (del > 0) {
            fc := uCol + 3
            flags := ComObjArray(12, last + 1, 1)
            flags[0, 0] := "삭제표시"
            Loop last
                flags[A_Index, 0] := keepRow.Has(A_Index) ? "" : "x"
            fr := ws.Range(ws.Cells(hr, fc), ws.Cells(hr + last, fc))
            fr.Value2 := flags
            fr.AutoFilter(1, "x")
            try ws.Range(ws.Cells(hr + 1, fc), ws.Cells(hr + last, fc)).SpecialCells(12).EntireRow.Delete()
            ws.AutoFilterMode := false
            ws.Columns(fc).Clear()
        }
        xl.Calculation := calcOld, calcOld := ""
        xl.ScreenUpdating := true
        ws.Activate()
        win := xl.ActiveWindow
        win.FreezePanes := false
        win.ScrollRow := 1, win.ScrollColumn := 1
        ws.Cells(hr + 1, 3).Select()
        win.FreezePanes := true
        ws.Cells(hr + 1, 2).Select()
    } catch as err {
        try xl.Calculation := (calcOld != "" ? calcOld : -4105)
        try xl.AutoFilterMode := false
        try xl.ScreenUpdating := true
        MsgBox("주말·공휴일 전표 시트를 만들지 못했습니다.`n`n" err.Message, title, "Icon! T10")
        return "STOP"
    }
    TrayTip("대문자아니에요", "주말·공휴일 전표 " keep "건을 '" ws.Name "' 시트로 만들었습니다.", 1)
    try WinActivate("ahk_id " hw)
}

; 대한민국 공휴일 (설·추석 연휴, 대체 공휴일, 선거일·임시 공휴일 포함) → Map("yyyy-mm-dd" → 1)
;   ini [holidays] extra= 에 쉼표로 더 적은 날도 포함
KoreaHolidays() {
    static base := "
    (Join,
        2022-01-01,2022-01-31,2022-02-01,2022-02-02,2022-03-01,2022-03-09,2022-05-05,2022-05-08,2022-06-01,2022-06-06,2022-08-15,2022-09-09,2022-09-10,2022-09-11,2022-09-12,2022-10-03,2022-10-09,2022-10-10,2022-12-25
        2023-01-01,2023-01-21,2023-01-22,2023-01-23,2023-01-24,2023-03-01,2023-05-05,2023-05-27,2023-05-29,2023-06-06,2023-08-15,2023-09-28,2023-09-29,2023-09-30,2023-10-02,2023-10-03,2023-10-09,2023-12-25
        2024-01-01,2024-02-09,2024-02-10,2024-02-11,2024-02-12,2024-03-01,2024-04-10,2024-05-05,2024-05-06,2024-05-15,2024-06-06,2024-08-15,2024-09-16,2024-09-17,2024-09-18,2024-10-01,2024-10-03,2024-10-09,2024-12-25
        2025-01-01,2025-01-27,2025-01-28,2025-01-29,2025-01-30,2025-03-01,2025-03-03,2025-05-05,2025-05-06,2025-06-03,2025-06-06,2025-08-15,2025-10-03,2025-10-05,2025-10-06,2025-10-07,2025-10-08,2025-10-09,2025-12-25
        2026-01-01,2026-02-16,2026-02-17,2026-02-18,2026-03-01,2026-03-02,2026-05-01,2026-05-05,2026-05-24,2026-05-25,2026-06-03,2026-06-06,2026-07-17,2026-08-15,2026-08-17,2026-09-24,2026-09-25,2026-09-26,2026-10-03,2026-10-05,2026-10-09,2026-12-25
        2027-01-01,2027-02-06,2027-02-07,2027-02-08,2027-02-09,2027-03-01,2027-05-01,2027-05-03,2027-05-05,2027-05-13,2027-06-06,2027-07-17,2027-07-19,2027-08-15,2027-08-16,2027-09-14,2027-09-15,2027-09-16,2027-10-03,2027-10-04,2027-10-09,2027-10-11,2027-12-25,2027-12-27
    )"
    m := Map()
    extra := ""
    try extra := IniRead(INI, "holidays", "extra", "")
    for d in StrSplit(base "," extra, ",", " `t")
        if RegExMatch(d, "^\d{4}-\d{2}-\d{2}$")
            m[d] := 1
    return m
}

; 지금 창의 한글 입력기를 영문으로 (Key Tips 단계 앞에 씀 - 한글 상태면 Alt, H 같은 키가 "ㅗ" 로 입력됨)
ImeEnglish() {
    try {
        hw := WinExist("A")
        ime := DllCall("imm32\ImmGetDefaultIMEWnd", "ptr", hw, "ptr")
        if ime
            DllCall("SendMessage", "ptr", ime, "uint", 0x283, "ptr", 0x002, "ptr", 0)   ; WM_IME_CONTROL, IMC_SETCONVERSIONMODE = 0 (영문)
    }
    Sleep 100
}

; 엑셀: 지금 칸의 행 전체 선택 (Shift+Space 는 한/영 전환 키로 잡혀 행이 선택되지 않아 대신 씀)
ExcelSelectRow() {
    hw := WinExist("ahk_class XLMAIN")
    xl := hw ? ExcelAppFromWindow(hw) : ""
    try xl.ActiveCell.EntireRow.Select()
    Sleep 100
}

; 엑셀: Caps Lock + P - 같은 행의 숫자 셀(상수)을 찾아 지금 칸에 =LET(d,숫자셀,EOMONTH(d,-MONTH(d))) (전년도 말일)
;   + 가운데 정렬, 11pt, yyyy-mm-dd, 열 너비 자동 맞춤. 키 입력 대신 엑셀에 직접 시켜 한/영·속도 영향 없음
; 엑셀: Caps Lock + O / O O - 블록(선택 영역)만, 항상 첫 줄 = 제목행으로 정렬 → 중복 제거 (2026-12-21)
;   Key Tips 로는 "내 데이터에 머리글 표시" 체크를 늘 켠 상태로 맞출 수 없어(누를 때마다 켜짐/꺼짐) 엑셀에 직접 시킴. 경고 창도 안 뜸
;   dir = asc(오름차순) / desc(내림차순). 서식(맑은 고딕 11)은 다음 Key Tips 단계에서
ExcelSelSortUnique(dir := "asc") {
    hw := WinExist("ahk_class XLMAIN")
    xl := hw ? ExcelAppFromWindow(hw) : ""
    if !IsObject(xl)
        return "STOP"
    try {
        rng := xl.Selection.Areas.Item(1)
        if (rng.Rows.Count < 2)
            return "STOP"
        rng.Sort(rng.Columns(1), (dir = "desc" ? 2 : 1), , , , , , 1)   ; 1 오름차순 / 2 내림차순, 8번째 Header = 1 xlYes (제목행 있음)
        nc := rng.Columns.Count
        cols := ComObjArray(12, nc)
        Loop nc
            cols[A_Index - 1] := A_Index
        rng.RemoveDuplicates(cols, 1)                                ; 1 = xlYes (제목행 있음)
    } catch
        return "STOP"
}

ExcelPrevYearEnd() {
    hw := WinExist("ahk_class XLMAIN")
    xl := hw ? ExcelAppFromWindow(hw) : ""
    title := "전년도 말일"
    if !IsObject(xl) {
        MsgBox("엑셀에 연결하지 못했습니다. 엑셀 창을 한 번 클릭한 뒤 다시 눌러 주세요.", title, "Icon! T8")
        return "STOP"
    }
    try c := xl.ActiveCell
    catch {
        MsgBox("셀을 편집 중이면 Esc 로 끝낸 뒤 다시 눌러 주세요.", title, "Icon! T8")
        return "STOP"
    }
    ws := c.Worksheet
    r := c.Row, col := c.Column
    last := 0
    try last := ws.Cells(r, ws.Columns.Count).End(-4159).Column   ; xlToLeft
    src := ""
    loop last {
        if (A_Index = col)
            continue
        cell := ws.Cells(r, A_Index)
        try {
            if (cell.HasFormula && InStr(cell.Formula, "EOMONTH"))    ; 수식 셀도 참조 (이 기능이 넣은 전년도 말일 셀만 건너뜀, 2026-12-21)
                continue
            v := cell.Value2
            if (Type(v) = "Float" || Type(v) = "Integer") {
                src := cell
                break
            }
        }
    }
    if !IsObject(src) {
        MsgBox("이 행(" r "행)에 숫자 셀이 없습니다.", title, "Icon! T8")
        return "STOP"
    }
    a := src.Address(0, 0)
    ok := false
    try {
        c.Formula2 := "=LET(d," a ",EOMONTH(d,-MONTH(d)))"
        ok := true
    }
    if !ok
        try {
            c.Formula := "=EOMONTH(" a ",-MONTH(" a "))"
            ok := true
        }
    if !ok {
        MsgBox("수식을 넣지 못했습니다. 셀을 편집 중이면 Esc 로 끝내고, 시트 보호를 확인해 주세요.", title, "Icon! T10")
        return "STOP"
    }
    try c.HorizontalAlignment := -4108   ; 가운데
    try c.Font.Size := 11
    try c.NumberFormat := "yyyy-mm-dd"
    catch
        try c.NumberFormatLocal := "yyyy-mm-dd"
    try c.EntireColumn.AutoFit()
}

; 엑셀: 블록(선택 영역)에 사용자 지정 서식 - Caps Lock + , = 천 단위 #,##0,;[Red](#,##0,);- / Caps Lock + , , = 백만 단위 #,##0,,;[Red](#,##0,,);-
ExcelThousandFmt() => ExcelSelNumFmt("#,##0,;[Red](#,##0,);-")
ExcelMillionFmt() => ExcelSelNumFmt("#,##0,,;[Red](#,##0,,);-")
ExcelSelNumFmt(fmt) {
    hw := WinExist("ahk_class XLMAIN")
    xl := hw ? ExcelAppFromWindow(hw) : ""
    title := "숫자 서식"
    if !IsObject(xl) {
        MsgBox("엑셀에 연결하지 못했습니다. 엑셀 창을 한 번 클릭한 뒤 다시 눌러 주세요.", title, "Icon! T8")
        return "STOP"
    }
    sel := ""
    try sel := xl.Selection
    ; 1) 영어 서식  2) 한글 서식([Red] → [빨강])  3) 엑셀4 매크로 FORMAT.NUMBER  - 하나라도 되면 끝
    try {
        sel.NumberFormat := fmt
        return
    }
    try {
        sel.NumberFormatLocal := StrReplace(fmt, "[Red]", "[빨강]")
        return
    }
    try {
        xl.ExecuteExcel4Macro('FORMAT.NUMBER("' fmt '")')
        if (sel.NumberFormat = fmt)
            return
    }
    why := ""
    try {
        ws := xl.ActiveSheet
        if ws.ProtectContents && !ws.Protection.AllowFormattingCells
            why := "이 시트는 보호되어 있어 서식을 바꿀 수 없습니다.`n[검토] → [시트 보호 해제] 후 다시 눌러 주세요."
    }
    try {
        if (why = "" && xl.ActiveWorkbook.ProtectStructure = 0 && xl.ActiveWorkbook.MultiUserEditing)
            why := "공유 통합 문서라 서식을 바꿀 수 없습니다."
    }
    if (why = "")
        why := "엑셀이 서식 넣기를 거부했습니다. 셀을 편집 중이면 Esc 로 끝낸 뒤 다시 눌러 주세요.`n(통합 문서의 서식 개수가 한도를 넘었거나, 보호·공유 상태일 수 있습니다)"
    MsgBox("서식을 넣지 못했습니다.`n`n" why, title, "Icon! T10")
}

; 엑셀: 지금 통합 문서 저장 (Caps Lock + J 마지막) - 2026-12-18
ExcelSaveActive() {
    hw := WinExist("ahk_class XLMAIN")
    xl := hw ? ExcelAppFromWindow(hw) : ""
    if !IsObject(xl)
        return
    try xl.ActiveWorkbook.Save()
}

; 엑셀: Caps Lock + J 마지막 - 맨 끝 시트(모든 전표)를 복사해 "전표 검색" 시트를 만듦 - 2026-12-17
;   제목(3행, 예전 파일은 4행) 바로 아래 한 줄(틀)에만 모든 수식(Balance·계정 금액·적요)을 넣고, 그 줄의 일자-전표는 비움
;   틀 아래 줄부터 전표번호를 붙여 넣고 Caps Lock + J J 를 누르면 틀 수식이 채워짐. 틀 고정은 C열 + 틀 아래 줄
ExcelMakeSearchSheet() {
    hw := WinExist("ahk_class XLMAIN")
    xl := hw ? ExcelAppFromWindow(hw) : ""
    title := "전표 검색 시트 만들기"
    if !IsObject(xl) {
        MsgBox("엑셀에 연결하지 못했습니다.", title, "Icon! T8")
        return "STOP"
    }
    calcOld := ""
    try {
        wb := xl.ActiveWorkbook
        src := wb.Worksheets.Item(wb.Worksheets.Count)          ; 맨 끝 시트 = 모든 전표
        if !JournalHeaderRow(src) {
            MsgBox("맨 끝 시트가 전표 시트 모양이 아닙니다. (B열 제목 = +차변/-대변)", title, "Icon! T10")
            return "STOP"
        }
        calcOld := xl.Calculation
        xl.Calculation := -4135                                  ; 수동 계산 (복사본의 큰 수식을 다시 계산하지 않게)
        xl.ScreenUpdating := false
        src.Copy(, src)                                          ; 바로 뒤(맨 끝)에 복사
        ws := wb.Worksheets.Item(wb.Worksheets.Count)
        try ws.Name := "전표 검색"
        ws.Activate()
        hr := JournalHeaderRow(ws), tr := hr + 1, ds := hr + 2   ; 제목 행 · 틀 행 · 전표번호 시작 행
        ur := ws.UsedRange
        uRow := ur.Row + ur.Rows.Count - 1, uCol := ur.Column + ur.Columns.Count - 1
        hv := ws.Range(ws.Cells(hr, 1), ws.Cells(hr, uCol)).Value2
        jc := JournalCols(hv, uCol)
        first := jc.first, acctEnd := jc.acctEnd, lastCol := jc.lastCol
        ws.Cells(tr, 2).ClearContents()                          ; 일자-전표 목록(펼침 수식) 지움 → 틀 행 일자-전표는 빈칸
        if (uRow >= ds)
            ws.Range(ws.Cells(ds, 1), ws.Cells(uRow, uCol)).ClearContents()
        JournalWriteFormulas(ws, tr, tr, jc)
        xl.Calculation := calcOld, calcOld := ""
        xl.ScreenUpdating := true
        win := xl.ActiveWindow
        win.FreezePanes := false
        win.ScrollRow := 1, win.ScrollColumn := 1
        ws.Cells(ds, 3).Select()
        win.FreezePanes := true
        ws.Cells(ds, 2).Select()
    } catch as err {
        try xl.Calculation := (calcOld != "" ? calcOld : -4105)
        try xl.ScreenUpdating := true
        MsgBox("전표 검색 시트를 만들지 못했습니다.`n`n" err.Message, title, "Icon! T10")
        return "STOP"
    }
    try WinActivate("ahk_id " hw)
}

; 전표 시트 B열 제목: 예전 "일자-전표", 2026-12-21 부터 "+차변/-대변" - 둘 다 알아봄
JournalBHead(v) => (Trim(v) = "일자-전표" || Trim(v) = "+차변/-대변")

; 전표 시트에서 "일자-전표"(또는 "+차변/-대변") 제목이 있는 행 (B열 1~8행에서 찾음). 새 모양 = 3행, 예전 모양 = 4행. 없으면 0 - 2026-12-17
JournalHeaderRow(ws) {
    Loop 8 {
        try {
            if JournalBHead(ws.Cells(A_Index, 2).Text)
                return A_Index
        }
    }
    return 0
}

; 전표 시트 r1~r2 행에 Balance(A열)·계정 금액(SUMIFS)·적요(TEXTJOIN "/") 수식을 씀 (제목 행 = 계정 이름) - 2026-12-17
JournalWriteFormulas(ws, r1, r2, jc) {
    hr := JournalHeaderRow(ws)
    if (jc.acctEnd >= jc.first)
        ws.Range(ws.Cells(r1, jc.first), ws.Cells(r2, jc.acctEnd)).Formula := "=SUMIFS(분개_금액,분개_일자전표,$B" r1 ",분개_C계정," jc.letter "$" hr ")"
    if (jc.lastCol > jc.acctEnd) {
        JournalGeneralFmt(ws.Range(ws.Cells(r1, jc.lastCol), ws.Cells(r2, jc.lastCol)))   ; 글자 서식(@)이면 수식이 글자로 보임
        ws.Range(ws.Cells(r1, jc.lastCol), ws.Cells(r2, jc.lastCol)).Formula2 := JournalNoteFormula(ws, r1)   ; 적요 = 모든 전표 시트에서 XLOOKUP (없으면 TEXTJOIN)
    }
    ws.Range(ws.Cells(r1, 1), ws.Cells(r2, 1)).Formula := JournalBalanceFormula(ws, jc.first, jc.acctEnd, r1)   ; Balance = 계정 열만 (적요 전까지)
    if (jc.acctEnd >= jc.first)
        ws.Range("B2").Formula := JournalBalanceFormula(ws, jc.first, jc.acctEnd, 2)   ; B2 = 2행 계정 합계도 계정 열만 (적요 전까지)
}

; 엑셀: Caps Lock + J 마지막 - "거래처 검색" 시트에 피벗 테이블을 만듦 (2026-12-17)
;   원본 = 정리본 시트(1행 제목에 일자-전표 · C계정 · +차변/-대변 · 거래처가 있는 시트 중 맨 뒤)
;   필터 = C계정(계정과목을 고르면 그 계정만), 행 = 일자-전표, 열 = 거래처, 값 = +차변/-대변 합계 (2026-12-18 행·열 바꿈)
;   다 만든 뒤 원래 보던 시트(전표 검색)로 돌아감
ExcelMakePartnerPivot() {
    hw := WinExist("ahk_class XLMAIN")
    xl := hw ? ExcelAppFromWindow(hw) : ""
    title := "거래처 검색 시트 만들기"
    if !IsObject(xl) {
        MsgBox("엑셀에 연결하지 못했습니다.", title, "Icon! T8")
        return "STOP"
    }
    try {
        wb := xl.ActiveWorkbook
        back := xl.ActiveSheet
        need := ["일자-전표", "C계정", "+차변/-대변", "거래처"]
        src := ""
        for sh in wb.Worksheets {
            hv := sh.Range("A1:CZ1").Value2
            found := 0
            for h in need {
                Loop 104 {
                    if (SafeArrStr(hv, 1, A_Index) = h) {
                        found++
                        break
                    }
                }
            }
            if (found = need.Length)
                src := sh                                   ; 맨 뒤에 있는 것(정리본)을 씀
        }
        if !IsObject(src) {
            MsgBox("정리본 시트(1행 제목: 일자-전표 · C계정 · +차변/-대변 · 거래처)를 찾지 못했습니다.", title, "Icon! T10")
            return "STOP"
        }
        su := src.UsedRange
        lastRow := su.Row + su.Rows.Count - 1
        hv := src.Range("A1:CZ1").Value2
        lastCol := 0
        Loop 104 {
            if (SafeArrStr(hv, 1, A_Index) != "")
                lastCol := A_Index
        }
        rng := src.Range(src.Cells(1, 1), src.Cells(lastRow, lastCol))
        xl.ScreenUpdating := false
        ws := wb.Worksheets.Add(, wb.Worksheets.Item(wb.Worksheets.Count))   ; 맨 끝에 새 시트
        try ws.Name := "거래처 검색"
        pc := wb.PivotCaches().Create(1, rng)                ; 1 = xlDatabase
        pt := pc.CreatePivotTable(ws.Range("A3"), "거래처검색")
        pt.ManualUpdate := true
        pt.PivotFields("C계정").Orientation := 3            ; 필터 (xlPageField)
        pt.PivotFields("일자-전표").Orientation := 1        ; 행 (xlRowField)
        pt.PivotFields("거래처").Orientation := 2           ; 열 (xlColumnField)
        df := pt.AddDataField(pt.PivotFields("+차변/-대변"), "합계 : +차변/-대변", -4157)   ; -4157 = xlSum
        pt.ManualUpdate := false
        ; 숫자 서식은 피벗을 다 만든 뒤에 (만드는 중에는 엑셀이 거부함). 안 되면 값 영역 셀에 직접, 그래도 안 되면 건너뜀 - 2026-12-18
        try df.NumberFormat := "#,##0;[Red](#,##0);-"
        catch
            try pt.DataBodyRange.NumberFormat := "#,##0;[Red](#,##0);-"
        ws.Cells.Font.Name := "맑은 고딕"
        ws.Cells.Font.Size := 11
        ; 일자·번호가 빈 행(1900-01-00-)은 숨기고, A열(일자-전표) 너비 자동 맞춤 - 2026-12-18
        try pt.PivotFields("일자-전표").PivotItems("1900-01-00-").Visible := false
        try ws.Columns("A").AutoFit()
        xl.ScreenUpdating := true
        ; 틀 고정 B5 (1~4행 필터·제목, A열 일자-전표 고정) - 2026-12-18
        ws.Activate()
        win := xl.ActiveWindow
        win.FreezePanes := false
        win.ScrollRow := 1, win.ScrollColumn := 1
        ws.Range("B5").Select()
        win.FreezePanes := true
        try wb.ShowPivotTableFieldList := false             ; 오른쪽 피벗 테이블 필드 목록 창 숨김
        try xl.CommandBars("PivotTable Field List").Visible := false
        try back.Activate()
    } catch as err {
        try xl.ScreenUpdating := true
        MsgBox("거래처 검색 피벗 테이블을 만들지 못했습니다.`n`n" err.Message, title, "Icon! T10")
        return "STOP"
    }
    try WinActivate("ahk_id " hw)
}

; 엑셀: Caps Lock + J J 첫 단계 - 전표 시트를 수식 채우기 전 상태로 정리 (지금 앞에 있는 시트) - 2026-12-17
;   제목 행(3행, 예전 파일 4행) 바로 아래 = 틀 행, 그 아래부터 전표번호
;   ① 필터 해제, 윤곽(그룹)·숨긴 행/열 모두 풀기 (접힌 열이 있으면 Ctrl+방향키 이동이 어긋남)
;   ② 틀 행 전표번호 비우기, 그 아래 지난 결과(A열, C열~) 지우기
;   ③ 전표번호의 빈칸·중복을 없애고 오름차순으로 정렬해 위로 모음
;   ④ 틀 고정 (제목·틀 행까지, A~B열)
ExcelJournalPrep() {
    hw := WinExist("ahk_class XLMAIN")
    xl := hw ? ExcelAppFromWindow(hw) : ""
    title := "전표 준비"
    if !IsObject(xl) {
        MsgBox("엑셀에 연결하지 못했습니다.", title, "Icon! T8")
        return "STOP"
    }
    try {
        ws := xl.ActiveSheet
        hr := JournalHeaderRow(ws)
        if !hr {
            MsgBox("전표 시트 모양이 아닙니다. (B열 제목 = +차변/-대변)`n전표 시트를 앞에 두고 다시 눌러 주세요.", title, "Icon! T10")
            return "STOP"
        }
        tr := hr + 1, ds := hr + 2                                  ; 틀 행 · 전표번호 시작 행
        xl.ScreenUpdating := false
        if ws.AutoFilterMode
            ws.AutoFilterMode := false
        ur := ws.UsedRange
        uRow := ur.Row + ur.Rows.Count - 1, uCol := ur.Column + ur.Columns.Count - 1
        try ws.Cells.ClearOutline()
        ws.Range(ws.Cells(1, 1), ws.Cells(1, uCol)).EntireColumn.Hidden := false
        ws.Range(ws.Cells(1, 1), ws.Cells(uRow, 1)).EntireRow.Hidden := false
        ; 전표번호 모으기 (빈칸·중복 제거, 순서 유지)
        list := [], seen := Map()
        if (uRow >= ds) {
            bv := ws.Range(ws.Cells(1, 2), ws.Cells(uRow, 2)).Value2
            Loop uRow - ds + 1 {
                v := SafeArrStr(bv, A_Index + ds - 1, 1)
                if (v = "" || seen.Has(v))
                    continue
                seen[v] := 1, list.Push(v)
            }
        }
        if !list.Length {
            xl.ScreenUpdating := true
            MsgBox("B" ds " 아래에 전표번호가 없습니다.`n전표번호를 B" ds " 부터 붙여 넣은 뒤 다시 눌러 주세요.", title, "Icon! T10")
            return "STOP"
        }
        ws.Cells(tr, 2).ClearContents()
        if (uRow >= ds)
            ws.Range(ws.Cells(ds, 1), ws.Cells(uRow, Max(uCol, 2))).ClearContents()
        ; 적요 열(제목 행 마지막 열) 틀 행 아래 서식을 보통 칸으로 (제목 서식이 잘못 복사된 경우 복구)
        hv := ws.Range(ws.Cells(hr, 1), ws.Cells(hr, uCol)).Value2
        lastCol := 0
        Loop uCol {
            if (SafeArrStr(hv, 1, A_Index) != "")
                lastCol := A_Index
        }
        if (lastCol > 3) {
            er := ws.Range(ws.Cells(tr, lastCol), ws.Cells(Max(uRow, tr), lastCol))
            er.Interior.ColorIndex := -4142
            er.Font.Bold := false
            er.HorizontalAlignment := 1
        }
        ; 오름차순 정렬 (일자-전표 글자 순 = 날짜·전표번호 순)
        joined := ""
        for v in list
            joined .= (A_Index > 1 ? "`n" : "") v
        list := StrSplit(Sort(joined), "`n")
        arr := ComObjArray(12, list.Length, 1)
        for i, v in list
            arr[i - 1, 0] := v
        ws.Range(ws.Cells(ds, 2), ws.Cells(ds - 1 + list.Length, 2)).Value2 := arr
        xl.ScreenUpdating := true
        ; 틀 고정: 틀 행까지 + A·B열
        win := xl.ActiveWindow
        win.FreezePanes := false
        win.ScrollRow := 1, win.ScrollColumn := 1
        ws.Cells(ds, 3).Select()
        win.FreezePanes := true
        ws.Cells(tr, 2).Select()
    } catch as err {
        try xl.ScreenUpdating := true
        MsgBox("전표 시트를 정리하지 못했습니다.`n`n" err.Message, title, "Icon! T10")
        return "STOP"
    }
    try WinActivate("ahk_id " hw)
}

; 엑셀: Caps Lock + J J 둘째 단계 - 전표번호가 있는 행(틀 행 아래 ~ 마지막)에 Balance·계정 금액·적요 수식을 씀 (B열 전표번호는 그대로) - 2026-12-17
;   틀 행 수식도 늘 맞게 다시 씀 (Balance 는 계정 열만, 계정 수가 바뀌어도 맞춤)
ExcelJournalFill() {
    hw := WinExist("ahk_class XLMAIN")
    xl := hw ? ExcelAppFromWindow(hw) : ""
    title := "전표 수식 채우기"
    if !IsObject(xl) {
        MsgBox("엑셀에 연결하지 못했습니다.", title, "Icon! T8")
        return "STOP"
    }
    calcOld := ""
    try {
        ws := xl.ActiveSheet
        hr := JournalHeaderRow(ws)
        if !hr {
            MsgBox("전표 시트 모양이 아닙니다. (B열 제목 = +차변/-대변)", title, "Icon! T8")
            return "STOP"
        }
        tr := hr + 1, ds := hr + 2
        ur := ws.UsedRange
        uRow := ur.Row + ur.Rows.Count - 1, uCol := ur.Column + ur.Columns.Count - 1
        hv := ws.Range(ws.Cells(hr, 1), ws.Cells(hr, uCol)).Value2
        jc := JournalCols(hv, uCol)
        last := tr
        if (uRow >= ds) {
            bv := ws.Range(ws.Cells(1, 2), ws.Cells(uRow, 2)).Value2
            Loop uRow - ds + 1 {
                if (SafeArrStr(bv, A_Index + ds - 1, 1) != "")
                    last := A_Index + ds - 1
            }
        }
        if (last < ds) {
            MsgBox("B" ds " 아래에 전표번호가 없습니다.", title, "Icon! T8")
            return "STOP"
        }
        xl.ScreenUpdating := false
        calcOld := xl.Calculation
        xl.Calculation := -4135                                       ; 수동 계산
        dup := JournalSplitDupCols(ws, hr, ds, last, jc)             ; 한 전표에 같은 계정이 여러 줄이면 그 계정 열을 줄 수만큼 (2026-12-23)
        if dup.Count {
            ur := ws.UsedRange, uCol := ur.Column + ur.Columns.Count - 1
            jc := JournalCols(ws.Range(ws.Cells(hr, 1), ws.Cells(hr, uCol)).Value2, uCol)
        }
        JournalWriteFormulas(ws, tr, last, jc)                        ; 틀 행 + 전표 행 모두
        JournalDupFormulas(ws, hr, tr, last, jc, dup)                 ; 여러 줄 계정 열만 n번째 줄 금액으로
        xl.Calculation := calcOld, calcOld := ""
        xl.ScreenUpdating := true
    } catch as err {
        try xl.Calculation := (calcOld != "" ? calcOld : -4105)
        try xl.ScreenUpdating := true
        MsgBox("수식을 채우지 못했습니다.`n`n" err.Message, title, "Icon! T10")
        return "STOP"
    }
    try WinActivate("ahk_id " hw)
}

; 엑셀: Caps Lock + J J - 한 전표 안에 같은 계정이 여러 줄이면(예: 차변 8억·대변 8억 상계) 그 계정 열을 줄 수만큼 나란히 둠 - 2026-12-23
;   ① 전에 넣은 열(바로 왼쪽 열과 제목이 같은 열)을 먼저 지움 ② 찾은 전표들에서 (전표, 계정)별 줄 수를 세어 계정마다 가장 많은 줄 수
;   ③ 2줄 이상인 계정 열 오른쪽에 (줄 수 - 1)개 열을 넣고 그 열을 통째로 복사(제목·1·2행 합계 수식·서식)
;   반환: Map(계정 제목 → 줄 수) - 2줄 이상인 계정만. 이름(분개_…)을 못 찾으면 빈 Map
JournalSplitDupCols(ws, hr, ds, last, jc) {
    dup := Map()
    c := jc.acctEnd
    while (c > jc.first) {                                          ; ① 지난번에 넣은 열 지우기
        if (Trim(ws.Cells(hr, c).Text) != "" && Trim(ws.Cells(hr, c).Text) = Trim(ws.Cells(hr, c - 1).Text))
            ws.Columns(c).Delete()
        c--
    }
    JournalNamesTrim(ws)                                            ; 이름(분개_…)을 원본의 실제 마지막 행까지로
    try {
        rd := ws.Names.Item("분개_일자전표").RefersToRange
        ra := ws.Names.Item("분개_C계정").RefersToRange
    } catch
        return dup
    vset := Map()
    bv := ws.Range(ws.Cells(1, 2), ws.Cells(last, 2)).Value2
    Loop last - ds + 1
        if ((v := SafeArrStr(bv, A_Index + ds - 1, 1)) != "")
            vset[v] := 1
    if !vset.Count
        return dup
    dv := rd.Value2, av := ra.Value2                                ; ② (전표, 계정)별 줄 수
    nr := Min(rd.Rows.Count, ra.Rows.Count)
    cnt := Map(), mx := Map()
    Loop nr {
        i := A_Index
        v := SafeArrStr(dv, i, 1)
        if !vset.Has(v)
            continue
        a := SafeArrStr(av, i, 1)
        k := v "|" a
        cnt[k] := (cnt.Has(k) ? cnt[k] : 0) + 1
        if (cnt[k] > (mx.Has(a) ? mx[a] : 0))
            mx[a] := cnt[k]
    }
    ur := ws.UsedRange, uCol := ur.Column + ur.Columns.Count - 1
    jc2 := JournalCols(ws.Range(ws.Cells(hr, 1), ws.Cells(hr, uCol)).Value2, uCol)
    c := jc2.acctEnd                                                ; ③ 오른쪽부터 넣어야 앞 열 위치가 안 바뀜
    while (c >= jc2.first) {
        a := Trim(ws.Cells(hr, c).Text)
        if (mx.Has(a) && mx[a] > 1) {
            n := mx[a] - 1
            dst := ws.Range(ws.Cells(1, c + 1), ws.Cells(1, c + n)).EntireColumn
            dst.Insert()
            ws.Columns(c).Copy(ws.Range(ws.Cells(1, c + 1), ws.Cells(1, c + n)).EntireColumn)
            dup[a] := mx[a]
        }
        c--
    }
    return dup
}

; 여러 줄 계정 열(같은 제목이 나란히 있는 열들)에 "그 전표의 그 계정 n번째 줄 금액" 수식 - n = 왼쪽부터 같은 제목이 몇 번째인지
;   예) =IFERROR(INDEX(FILTER(분개_금액,(분개_일자전표=$B6)*(분개_C계정=E$4)),COUNTIF($C$4:E$4,E$4)),0)
JournalDupFormulas(ws, hr, r1, r2, jc, dup) {
    if !dup.Count
        return
    colLetter(c) => RegExReplace(ws.Cells(1, c).Address(false, false), "\d+")
    F := colLetter(jc.first)
    c := jc.first
    while (c <= jc.acctEnd) {
        a := Trim(ws.Cells(hr, c).Text)
        if !dup.Has(a) {
            c++
            continue
        }
        e := c
        while (e + 1 <= jc.acctEnd && Trim(ws.Cells(hr, e + 1).Text) = a)
            e++
        L := colLetter(c)
        f := "=IFERROR(INDEX(FILTER(분개_금액,(분개_일자전표=$B" r1 ")*(분개_C계정=" L "$" hr ")),COUNTIF($" F "$" hr ":" L "$" hr "," L "$" hr ")),0)"
        ws.Range(ws.Cells(r1, c), ws.Cells(r2, e)).Formula2 := f
        c := e + 1
    }
}

; 엑셀: 전표 시트에서 계정 열(C열~마지막 계정, 예전 모양은 D열~)마다 1행 절대값 합계가 0이면 윤곽 그룹으로 접고, 0보다 크면 그룹에서 빼고 펼침
;   (Caps Lock + J J 의 마지막 단계) 지금 앞에 있는 시트에서 동작. 이 시트 전용 이름(분개_…)도 원본 자료의 실제 행까지로 줄임 - 2026-12-16
ExcelCollapseZeroCols() {
    hw := WinExist("ahk_class XLMAIN")
    xl := hw ? ExcelAppFromWindow(hw) : ""
    title := "빈 계정 열 접기"
    if !IsObject(xl) {
        MsgBox("엑셀에 연결하지 못했습니다.", title, "Icon! T8")
        return "STOP"
    }
    try {
        ws := xl.ActiveSheet
        ur := ws.UsedRange
        uCol := ur.Column + ur.Columns.Count - 1
        hr := JournalHeaderRow(ws)
        if !hr {
            MsgBox("전표 시트 모양이 아닙니다. (B열 제목 = +차변/-대변)", title, "Icon! T8")
            return "STOP"
        }
        hv := ws.Range(ws.Cells(hr, 1), ws.Cells(hr, uCol)).Value2
        jc := JournalCols(hv, uCol)
        first := jc.first, acctEnd := jc.acctEnd
        if (acctEnd < first)
            return
        JournalNamesTrim(ws)
        ws.Calculate()
        r1 := ws.Range(ws.Cells(1, first), ws.Cells(1, acctEnd)).Value2
        cols := ws.Range(ws.Cells(1, first), ws.Cells(1, acctEnd)).EntireColumn
        cols.Hidden := false
        try cols.OutlineLevel := 1
        hid := 0
        Loop acctEnd - first + 1 {
            v := ""
            try v := r1[1, A_Index]
            if (!IsNumber(v) || v = 0) {
                ws.Columns(A_Index + first - 1).OutlineLevel := 2
                hid++
            }
        }
        ws.Outline.ShowLevels(0, 1)                     ; 열 윤곽만 1수준까지 = 그룹 접기
    } catch as err {
        MsgBox("계정 열을 정리하지 못했습니다.`n`n" err.Message, title, "Icon! T10")
        return "STOP"
    }
    try WinActivate("ahk_id " hw)
    TrayTip("대문자아니에요", "계정 열 " (acctEnd - first + 1 - hid) "개 표시, " hid "개 접음.", 1)
}

; 전표 시트 4행 제목으로 열 위치 찾기 (2026-12-17)
;   새 모양: A Balance · B 일자-전표 · C열부터 계정 · 바로 다음 열 적요 (빈 열 없음)
;   예전 모양: C열·적요 앞이 빈 열 → 계정은 D열부터. 둘 다 동작
;   반환: first(계정 첫 열) · acctEnd(계정 끝 열) · lastCol(4행 마지막 제목 열 = 적요) · letter(계정 첫 열 글자)
JournalCols(hv, uCol) {
    lastCol := 0
    Loop uCol {
        if (SafeArrStr(hv, 1, A_Index) != "")
            lastCol := A_Index
    }
    first := (SafeArrStr(hv, 1, 3) != "") ? 3 : 4
    acctEnd := first - 1
    c := first
    while (c <= uCol) {
        h := SafeArrStr(hv, 1, c)
        if (h = "" || h = "적요")
            break
        acctEnd := c
        c++
    }
    return {first: first, acctEnd: acctEnd, lastCol: lastCol, letter: (first = 3 ? "C" : "D")}
}

; Balance(A열) 수식: 5행 기준 첫 계정 열 ~ 마지막 계정 열(적요 바로 앞)만 더함 (2026-12-17) 예) =SUM(C5:DN5)
JournalBalanceFormula(ws, first, acctEnd, row := 5) {
    c1 := RegExReplace(ws.Cells(1, first).Address(false, false), "\d+")
    c2 := RegExReplace(ws.Cells(1, Max(acctEnd, first)).Address(false, false), "\d+")
    return "=SUM(" c1 row ":" c2 row ")"
}

; 엑셀: Caps Lock + J - 맨 끝 시트(모든 전표)의 빈 열 두 개를 지움 (2026-12-17)
;   ① C열(일자-전표와 첫 계정 사이) ② 마지막 계정과 적요 사이 열
;   4행 제목과 5행 아래가 모두 비어 있을 때만 지움 (1·2행 합계 칸만 있는 것은 지움). 수식은 엑셀이 알아서 옮겨 줌
ExcelJournalDropGaps() {
    hw := WinExist("ahk_class XLMAIN")
    xl := hw ? ExcelAppFromWindow(hw) : ""
    title := "빈 열 지우기"
    if !IsObject(xl) {
        MsgBox("엑셀에 연결하지 못했습니다.", title, "Icon! T8")
        return "STOP"
    }
    try {
        wb := xl.ActiveWorkbook
        ws := wb.Worksheets.Item(wb.Worksheets.Count)
        if !JournalBHead(ws.Cells(4, 2).Text) {
            MsgBox("맨 끝 시트가 전표 시트 모양이 아닙니다. (4행 B열 = +차변/-대변 또는 일자-전표)", title, "Icon! T10")
            return "STOP"
        }
        ws.Calculate()
        ; 적요와 마지막 계정 사이 빈 열부터 (오른쪽 먼저 지워야 왼쪽 열 번호가 안 바뀜)
        loop 2 {
            pass := A_Index
            ur := ws.UsedRange
            uRow := ur.Row + ur.Rows.Count - 1, uCol := ur.Column + ur.Columns.Count - 1
            hv := ws.Range(ws.Cells(4, 1), ws.Cells(4, uCol)).Value2
            lastCol := 0
            Loop uCol {
                if (SafeArrStr(hv, 1, A_Index) != "")
                    lastCol := A_Index
            }
            gap := (pass = 1) ? lastCol - 1 : 3
            if (gap < 3 || SafeArrStr(hv, 1, gap) != "")
                continue
            if (xl.WorksheetFunction.CountA(ws.Range(ws.Cells(4, gap), ws.Cells(Max(uRow, 5), gap))) = 0)
                ws.Columns(gap).Delete()
        }
        ; Balance(A열) 수식을 계정 열만(첫 계정 ~ 적요 바로 앞) 더하게 다시 씀
        ur := ws.UsedRange
        uRow := ur.Row + ur.Rows.Count - 1, uCol := ur.Column + ur.Columns.Count - 1
        hv := ws.Range(ws.Cells(4, 1), ws.Cells(4, uCol)).Value2
        jc := JournalCols(hv, uCol)
        bv := ws.Range(ws.Cells(1, 2), ws.Cells(Max(uRow, 5), 2)).Value2
        last := 5
        Loop Max(uRow, 5) - 4 {
            if (SafeArrStr(bv, A_Index + 4, 1) != "")
                last := A_Index + 4
        }
        if (jc.acctEnd >= jc.first) {
            ws.Range(ws.Cells(5, 1), ws.Cells(last, 1)).Formula := JournalBalanceFormula(ws, jc.first, jc.acctEnd)
            ws.Range("B2").Formula := JournalBalanceFormula(ws, jc.first, jc.acctEnd, 2)   ; B2 = 2행 계정 합계도 계정 열만 (적요 전까지)
        }
        ; 1·2행 합계와 4행 제목 사이 빈 3행 지움 (제목 3행, 자료 4행부터) - 2026-12-17
        if (JournalHeaderRow(ws) = 4 && xl.WorksheetFunction.CountA(ws.Rows(3)) = 0)
            ws.Rows(3).Delete()
    } catch as err {
        MsgBox("빈 열을 지우지 못했습니다.`n`n" err.Message, title, "Icon! T10")
        return "STOP"
    }
    try WinActivate("ahk_id " hw)
}

; 엑셀: Caps Lock + T - 선택한 셀 서식: 맑은 고딕 11 · 가운데 정렬 · 글자 빨간색 · 굵은 바깥쪽 테두리 검은색 (2026-12-17)
;   예전에는 셀 서식 창·리본을 키로 눌렀는데, 테두리 색이 마지막에 쓴 색(빨강 등)으로 바뀌는 일이 있어 엑셀에 직접 시킴
ExcelFormatT() {
    hw := WinExist("ahk_class XLMAIN")
    xl := hw ? ExcelAppFromWindow(hw) : ""
    if !IsObject(xl) {
        MsgBox("엑셀에 연결하지 못했습니다.", "셀 서식", "Icon! T8")
        return "STOP"
    }
    try {
        sel := xl.Selection
        sel.Font.Name := "맑은 고딕"
        sel.Font.Size := 11
        sel.Font.Color := 0x0000FF                      ; 빨강 (엑셀 색은 BGR 순서)
        sel.HorizontalAlignment := -4108                ; 가운데
        sel.BorderAround(1, -4138, , 0x000000)          ; 실선 · 굵게(Medium) · 검은색 바깥쪽 테두리
    } catch as err {
        MsgBox("셀 서식을 바꾸지 못했습니다. 셀을 편집 중이면 Esc 로 끝낸 뒤 다시 눌러 주세요.`n`n" err.Message, "셀 서식", "Icon! T8")
        return "STOP"
    }
}

; 엑셀: Caps Lock + 3 - 글자 날짜(2018/10/02 · 2018.10.02 · 2018-10-02 · 2018.10.02.)를 엑셀 날짜로 바꿈 (2026-12-18)
;   블록 지정 없이(한 칸만 골라 둔 상태) 누르면 지금 시트 전체(자료가 있는 범위)를 검색, 여러 칸을 블록 지정했으면 그 안에서만
;   이미 날짜·숫자인 칸, 날짜 모양이 아닌 칸, 수식 칸은 그대로 둠
;   설정 창에서 과정이 보이도록 4단계로 나눔: ① 검색 ② 날짜로 바꾸기 ③ 서식 yyyy-mm-dd ④ 바꾼 칸 블록 지정
;   Caps Lock + 3 (2026-12-18 바꿈): 기능 ExcelDateBlock (검색 + 날짜 열 전범위 블록) 뒤로는 Key Tips: 바꾸기(Ctrl+H) . → - , 서식 yyyy-mm-dd
;   Caps Lock + M M 은 ExcelTextToDate (화면 없이 한 번에) 를 그대로 씀
global DATE_TODO              ; [[주소, 날짜 일련번호, 행, 열], ...]  ① 에서 채우고 다음 단계에서 씀
global DATE_WS                ; ① 에서 검색한 시트

ExcelTextToDate() {                                           ; 네 단계를 한 번에 (Caps Lock + M M 에서 씀)
    for f in [ExcelDateFind, ExcelDateConvert, ExcelDateFormat, ExcelDateSelect]
        if (f() = "STOP")
            return "STOP"
}

; ① 검색: 날짜 모양 글자가 든 칸을 찾아 목록에 담음
ExcelDateFind() {
    global DATE_TODO, DATE_WS
    DATE_TODO := [], DATE_WS := ""
    hw := WinExist("ahk_class XLMAIN")
    xl := hw ? ExcelAppFromWindow(hw) : ""
    if !IsObject(xl) {
        MsgBox("엑셀에 연결하지 못했습니다.", "날짜로 바꾸기", "Icon! T8")
        return "STOP"
    }
    try {
        ws := xl.ActiveSheet
        sel := xl.Selection
        used := ws.UsedRange
        if (sel.Count = 1)                                    ; 블록 지정이 없으면 시트 전체를 검색
            sel := used
        for area in sel.Areas {
            rg := xl.Intersect(area, used)
            if !IsObject(rg)
                continue
            nR := rg.Rows.Count, nC := rg.Columns.Count
            v := rg.Value2
            one := (nR = 1 && nC = 1)
            Loop nR {
                i := A_Index
                Loop nC {
                    j := A_Index
                    cur := one ? v : v[i, j]
                    if !(cur is String)
                        continue                              ; 빈칸·숫자·이미 날짜인 칸은 그대로
                    s := Trim(cur)
                    if RegExMatch(s, "^(\d{4})\s*[./-]\s*(\d{1,2})\s*[./-]\s*(\d{1,2})\.?$", &m) {
                        ymd := Format("{:04}{:02}{:02}", m[1], m[2], m[3])
                        if IsTime(ymd)
                            {
                            c := rg.Cells(i, j)
                            DATE_TODO.Push([c.Address(false, false), DateDiff(ymd, "18991230", "Days"), c.Row, c.Column])
                        }
                    }
                }
            }
        }
        DATE_WS := ws
    } catch as err {
        MsgBox("날짜 글자를 찾지 못했습니다.`n`n" err.Message, "날짜로 바꾸기", "Icon! T8")
        return "STOP"
    }
    if !DATE_TODO.Length {
        TrayTip("대문자아니에요", "바꿀 날짜 글자를 찾지 못했습니다.", 1)
        return ""                                             ; 다음 단계는 할 일이 없어 그냥 지나감 (M M 은 계속)
    }
}

; Caps Lock + 3 기능: 날짜 글자 칸을 찾고, 날짜가 든 열마다 첫 날짜 칸부터 마지막 날짜 칸까지 전범위를 블록으로 (바꾸기 Ctrl+H 가 이 안에서만 일어나게)
;   텍스트 서식(@) 칸은 일반으로 (그래야 바꾸기 뒤에 엑셀이 날짜로 읽음)
;   찾은 칸이 없으면 멈춤 (한 칸만 골라진 채로 Ctrl+H 를 누르면 시트 전체가 바뀌므로)
ExcelDateBlock() {
    global DATE_TODO, DATE_WS
    if (ExcelDateFind() = "STOP")                             ; 먼저 날짜 글자 칸을 찾음
        return "STOP"
    if !DATE_TODO.Length || !IsObject(DATE_WS)
        return "STOP"
    try {
        xl := DATE_WS.Application
        cols := Map()                                         ; 열 → [첫 행, 마지막 행]
        for t in DATE_TODO {
            if !cols.Has(t[4])
                cols[t[4]] := [t[3], t[3]]
            else {
                if (t[3] < cols[t[4]][1])
                    cols[t[4]][1] := t[3]
                if (t[3] > cols[t[4]][2])
                    cols[t[4]][2] := t[3]
            }
        }
        un := ""
        for col, rr in cols {
            r := DATE_WS.Range(DATE_WS.Cells(rr[1], col), DATE_WS.Cells(rr[2], col))
            un := IsObject(un) ? xl.Union(un, r) : r
        }
        if (un.Count = 1) {                                   ; 한 칸뿐이면 Ctrl+H 가 시트 전체에 걸리므로 바로 바꾸고 멈춤
            ExcelDateFormat()
            un.Select()
            TrayTip("대문자아니에요", "날짜로 바꾼 칸 1개", 1)
            return "STOP"
        }
        for t in DATE_TODO {                                   ; 바꾸기로 날짜가 되도록 글자를 2018.10.02 모양으로 고름 (띄어쓰기·끝 점 빼고, - · / 는 . 로)
            c := DATE_WS.Range(t[1])
            if (c.NumberFormat = "@")
                c.NumberFormat := "General"
            d := DateAdd("18991230", t[2], "Days")
            c.Value2 := FormatTime(d, "yyyy.MM.dd")
        }
        try DATE_WS.Cells.Find("§§§", , -4123, 2, 1, 1, false)   ; 찾기 옵션을 '셀 내용 일부 · 수식' 으로 (전체 셀 일치가 켜져 있으면 바꾸기가 안 됨)
        un.Select()
    } catch as err {
        MsgBox("블록을 지정하지 못했습니다. 셀을 편집 중이면 Esc 로 끝낸 뒤 다시 눌러 주세요.`n`n" err.Message, "날짜로 바꾸기", "Icon! T8")
        return "STOP"
    }
}

; Caps Lock + 3 ⑤ 알림: 엑셀 날짜로 바뀐 칸 수 (블록은 그대로 둠)
ExcelDateDone() {
    global DATE_TODO, DATE_WS
    if !IsSet(DATE_TODO) || !IsSet(DATE_WS) || !DATE_TODO.Length || !IsObject(DATE_WS)
        return
    n := 0
    try {
        for t in DATE_TODO
            if !(DATE_WS.Range(t[1]).Value2 is String)
                n++
    }
    TrayTip("대문자아니에요", "날짜로 바꾼 칸 " n "개" (n < DATE_TODO.Length ? " (못 바꾼 칸 " DATE_TODO.Length - n "개)" : ""), 1)
}

; ② 날짜로 바꾸기: 찾은 칸에 엑셀 날짜 일련번호를 넣음 (텍스트 서식 칸이면 숫자가 글자로 들어가므로 서식을 먼저 일반으로)
ExcelDateConvert() {
    global DATE_TODO, DATE_WS
    if !IsSet(DATE_TODO) || !IsSet(DATE_WS) || !DATE_TODO.Length || !IsObject(DATE_WS)
        return
    try {
        DATE_WS.Application.ScreenUpdating := false
        for t in DATE_TODO {
            c := DATE_WS.Range(t[1])
            if (c.NumberFormat = "@")
                c.NumberFormat := "General"
            c.Value2 := t[2]
        }
        DATE_WS.Application.ScreenUpdating := true
    } catch as err {
        try DATE_WS.Application.ScreenUpdating := true
        MsgBox("날짜로 바꾸지 못했습니다. 셀을 편집 중이면 Esc 로 끝낸 뒤 다시 눌러 주세요.`n`n" err.Message, "날짜로 바꾸기", "Icon! T8")
        return "STOP"
    }
}

; ③ 서식: 바꾼 칸을 yyyy-mm-dd 로 (Caps Lock + 3 에서는 ④ 마무리: 바꾸기로 안 바뀐 칸도 날짜로)
ExcelDateFormat() {
    global DATE_TODO, DATE_WS
    if !IsSet(DATE_TODO) || !IsSet(DATE_WS) || !DATE_TODO.Length || !IsObject(DATE_WS)
        return
    try {
        for t in DATE_TODO {
            c := DATE_WS.Range(t[1])
            if (c.Value2 is String) {                         ; 바꾸기로 날짜가 안 된 칸(2018-10-02 글자, 2018.10.02. 등)은 직접 바꿈
                if (c.NumberFormat = "@")
                    c.NumberFormat := "General"
                c.Value2 := t[2]
            }
            c.NumberFormat := "yyyy-mm-dd"
        }
    } catch as err {
        MsgBox("날짜 서식을 넣지 못했습니다.`n`n" err.Message, "날짜로 바꾸기", "Icon! T8")
        return "STOP"
    }
}

; ④ 바꾼 칸들을 블록 지정해 보여 줌 (주소 글자는 255자 제한이 있어 조금씩 묶어 합침)
ExcelDateSelect() {
    global DATE_TODO, DATE_WS
    if !IsSet(DATE_TODO) || !IsSet(DATE_WS) || !DATE_TODO.Length || !IsObject(DATE_WS)
        return
    try {
        xl := DATE_WS.Application
        un := "", chunk := ""
        for t in DATE_TODO {
            if (StrLen(chunk) + StrLen(t[1]) + 1 > 240) {
                r := DATE_WS.Range(chunk)
                un := IsObject(un) ? xl.Union(un, r) : r
                chunk := ""
            }
            chunk .= (chunk = "" ? "" : ",") t[1]
        }
        if (chunk != "") {
            r := DATE_WS.Range(chunk)
            un := IsObject(un) ? xl.Union(un, r) : r
        }
        un.Select()
    }
    TrayTip("대문자아니에요", "날짜로 바꾼 칸 " DATE_TODO.Length "개 (블록 지정해 둠)", 1)
}

; 엑셀: Caps Lock + M M 의 채우기 부분을 한 번에 (2026-12-18 - 키 입력 방식이 복잡해 잘 안 되어 기능으로 되돌림)
;   임시 행 하나에 ^d^(시작일 열) · ^D^(끝일 열) · ^M^(개월 수 열)을 적어 둠 → 그 아래 행이 제목 행
;   (^M^ 을 제목 행에 직접 적어도 됨 - 그 칸을 제목 칸으로 봄)
;   제목 칸을 M 으로, 그 아래부터 자료 마지막 행까지 수식 → 서식 0 · 오른쪽 정렬 · 열 너비 자동 맞춤 → 임시 행 삭제
;   숨긴 행(필터)이 있어도 모든 행에 들어감
ExcelMonthFill(only := "") {      ; only = "formula": 수식만 넣고 채운 칸을 블록 지정 (나머지는 Key Tips 로)
    hw := WinExist("ahk_class XLMAIN")
    xl := hw ? ExcelAppFromWindow(hw) : ""
    title := "개월 수"
    if !IsObject(xl) {
        MsgBox("엑셀에 연결하지 못했습니다.", title, "Icon! T8")
        return "STOP"
    }
    try {
        ws := xl.ActiveSheet
        ur := ws.UsedRange
        uRow := ur.Row + ur.Rows.Count - 1, uCol := ur.Column + ur.Columns.Count - 1
        scanR := Min(uRow, 30)
        v := ws.Range(ws.Cells(1, 1), ws.Cells(scanR, uCol)).Value2
        mr := 0, sCol := 0, eCol := 0, mRow := 0, col := 0
        Loop scanR {
            i := A_Index, fs := 0, fe := 0
            Loop uCol {
                s := Trim(SafeArrStr(v, i, A_Index))
                if (s == "^d^")
                    fs := A_Index
                else if (s == "^D^")
                    fe := A_Index
                else if (s == "^M^" && !mRow)
                    mRow := i, col := A_Index
            }
            if (fs && fe && !mr)
                mr := i, sCol := fs, eCol := fe
        }
        if !mr {
            MsgBox("^d^(시작일)와 ^D^(끝일)가 적힌 행을 찾지 못했습니다.`n(시트 위쪽 30행 안, 같은 행에 둘 다 있어야 함)", title, "Icon! T10")
            return "STOP"
        }
        if !mRow {
            MsgBox("개월 수를 넣을 열 위에 ^M^ 을 적어 주세요.", title, "Icon! T10")
            return "STOP"
        }
        if (col = sCol || col = eCol) {
            MsgBox("^M^ 이 ^d^ · ^D^ 와 같은 열에 있습니다.", title, "Icon! T10")
            return "STOP"
        }
        hr := (mRow = mr) ? mr + 1 : mRow                    ; 제목 칸 (^M^ 이 임시 행에 있으면 바로 아래 칸)
        first := hr + 1
        sv := ws.Range(ws.Cells(1, sCol), ws.Cells(uRow, sCol)).Value2
        ev := ws.Range(ws.Cells(1, eCol), ws.Cells(uRow, eCol)).Value2
        last := 0
        Loop uRow {
            if (A_Index >= first && (SafeArrStr(sv, A_Index, 1) != "" || SafeArrStr(ev, A_Index, 1) != ""))
                last := A_Index
        }
        if (last < first) {
            MsgBox("채울 자료 행이 없습니다.", title, "Icon! T8")
            return "STOP"
        }
        a1 := ws.Cells(first, sCol).Address(false, false)
        b1 := ws.Cells(first, eCol).Address(false, false)
        rg := ws.Range(ws.Cells(first, col), ws.Cells(last, col))
        if (only = "formula") {                               ; 수식만 넣고 그 칸들을 블록 지정 (2026-12-18)
            rg.Formula := '=IF(OR(' a1 '="",' b1 '=""),"",(YEAR(' b1 ')-YEAR(' a1 '))*12+MONTH(' b1 ')-MONTH(' a1 ')+1)'
            rg.Select()
            return
        }
        rg.NumberFormat := "0"
        rg.Formula := '=IF(OR(' a1 '="",' b1 '=""),"",(YEAR(' b1 ')-YEAR(' a1 '))*12+MONTH(' b1 ')-MONTH(' a1 ')+1)'
        rg.HorizontalAlignment := -4152
        ws.Cells(hr, col).Value2 := "M"
        ws.Columns(col).AutoFit()
        ; 표시 글자(^d^ · ^D^ · ^M^)만 지움. 그 행에 다른 값(예: 다른 수식이 쓰는 기준일)이 있으면 행은 남김 (2026-12-18)
        ws.Cells(mr, sCol).ClearContents(), ws.Cells(mr, eCol).ClearContents()
        if (mRow = mr)
            ws.Cells(mr, col).ClearContents()
        delRow := (xl.WorksheetFunction.CountA(ws.Rows(mr)) = 0)
        if delRow
            ws.Rows(mr).Delete()                              ; 빈 행이 되었으면 삭제 (수식은 엑셀이 알아서 한 행 위로 맞춤)
        ws.Cells(first - (delRow && mr < first ? 1 : 0), col).Select()
    } catch as err {
        MsgBox("개월 수를 넣지 못했습니다. 셀을 편집 중이면 Esc 로 끝낸 뒤 다시 눌러 주세요.`n`n" err.Message, title, "Icon! T8")
        return "STOP"
    }
    TrayTip("대문자아니에요", "개월 수 " (last - first + 1) "행 입력, 표시(^d^ · ^D^ · ^M^) 지움" (delRow ? " + 빈 임시 행 삭제" : " (그 행에 다른 값이 있어 행은 남김)"), 1)
}

ExcelMonthFormula() => ExcelMonthFill("formula")   ; Caps Lock + M M: 수식 채우기만 기능으로

; 엑셀: Caps Lock + M M 을 과정이 보이게 나눈 기능들 (2026-12-18) - 키 입력으로 할 수 없는 것만 기능으로
;   (키) Ctrl+F 로 ^d^ · ^D^ 를 찾아 그 열을 날짜로 바꿈 (Caps Lock + 3 과 같은 키)
;   ExcelMonthGoFill: ^d^ · ^D^ · ^M^ 위치를 찾아 채울 칸들을 블록 지정, 수식 글자를 클립보드에 (열 위치에 따라 수식이 달라 키로는 못 함)
;   (키) F2, Ctrl+V, Ctrl+Enter, 서식 0, 오른쪽 정렬, 열 너비 자동 맞춤 → Ctrl+F ^M^ → "M" → Ctrl+F ^d^ → Shift+Space, Ctrl+- (행 삭제)
;   ExcelMonthDone  : 클립보드를 되돌리고 개월 수 첫 칸을 고름
;   (ExcelMonthFind · GoEnd · GoHead · GoMark 는 예전 단계용으로 남겨 둠)
global MC_INFO                ; ExcelMonthFind 에서 채우고 다음 단계에서 씀
McOk() => IsSet(MC_INFO) && IsObject(MC_INFO)

MonthCell(r, c) {
    hw := WinExist("ahk_class XLMAIN")
    xl := hw ? ExcelAppFromWindow(hw) : ""
    if !IsObject(xl) || !McOk()
        return "STOP"
    try {
        ws := xl.ActiveSheet
        ws.Cells(r, c).Select()
    } catch as err {
        MsgBox("칸을 고르지 못했습니다. 셀을 편집 중이면 Esc 로 끝낸 뒤 다시 눌러 주세요.`n`n" err.Message, "개월 수", "Icon! T8")
        return "STOP"
    }
}

ExcelMonthFind() {
    global MC_INFO
    MC_INFO := ""
    hw := WinExist("ahk_class XLMAIN")
    xl := hw ? ExcelAppFromWindow(hw) : ""
    title := "개월 수"
    if !IsObject(xl) {
        MsgBox("엑셀에 연결하지 못했습니다.", title, "Icon! T8")
        return "STOP"
    }
    try {
        ws := xl.ActiveSheet
        act := xl.ActiveCell
        ur := ws.UsedRange
        uRow := ur.Row + ur.Rows.Count - 1, uCol := ur.Column + ur.Columns.Count - 1
        scanR := Min(uRow, 30)
        v := ws.Range(ws.Cells(1, 1), ws.Cells(scanR, uCol)).Value2
        mr := 0, sCol := 0, eCol := 0, hr := 0, col := 0      ; ^d^ · ^D^ 표시 행, ^M^ 제목 칸 (2026-12-18)
        Loop scanR {
            i := A_Index, fs := 0, fe := 0
            Loop uCol {
                s := Trim(SafeArrStr(v, i, A_Index))
                if (s == "^d^")                               ; 대소문자 구분 (== )
                    fs := A_Index
                else if (s == "^D^")
                    fe := A_Index
                else if (s == "^M^" && !hr)
                    hr := i, col := A_Index
            }
            if (fs && fe && !mr)
                mr := i, sCol := fs, eCol := fe
        }
        if !mr {
            MsgBox("^d^(시작일)와 ^D^(끝일)가 적힌 행을 찾지 못했습니다.`n(시트 위쪽 30행 안, 같은 행에 둘 다 있어야 함)", title, "Icon! T10")
            return "STOP"
        }
        if !hr {
            MsgBox("개월 수를 넣을 열의 제목 칸에 ^M^ 을 적어 주세요.`n(시트 위쪽 30행 안)", title, "Icon! T10")
            return "STOP"
        }
        if (col = sCol || col = eCol) {
            MsgBox("^M^ 이 ^d^ · ^D^ 와 같은 열에 있습니다.", title, "Icon! T10")
            return "STOP"
        }
        first := hr + 1                                       ; ^M^ 제목 행 아래 첫 자료 행
        startRow := first
        sv := ws.Range(ws.Cells(1, sCol), ws.Cells(uRow, sCol)).Value2
        ev := ws.Range(ws.Cells(1, eCol), ws.Cells(uRow, eCol)).Value2
        last := 0
        Loop uRow {
            if (A_Index >= first && (SafeArrStr(sv, A_Index, 1) != "" || SafeArrStr(ev, A_Index, 1) != ""))
                last := A_Index
        }
        if (last < startRow) {
            MsgBox("채울 자료 행이 없습니다.", title, "Icon! T8")
            return "STOP"
        }
        MC_INFO := {mr: mr, hr: hr, sCol: sCol, eCol: eCol, col: col, first: first, startRow: startRow, last: last, clip: ""}
        ws.Cells(first, sCol).Select()
    } catch as err {
        MsgBox("^d^ · ^D^ · ^M^ 위치를 찾지 못했습니다. 셀을 편집 중이면 Esc 로 끝낸 뒤 다시 눌러 주세요.`n`n" err.Message, title, "Icon! T8")
        return "STOP"
    }
}

ExcelMonthGoEnd() => McOk() ? MonthCell(MC_INFO.first, MC_INFO.eCol) : "STOP"
ExcelMonthGoHead() => McOk() ? MonthCell(MC_INFO.hr, MC_INFO.col) : "STOP"
ExcelMonthGoMark() => McOk() ? MonthCell(MC_INFO.mr, MC_INFO.col) : "STOP"

ExcelMonthGoFill() {
    global MC_INFO
    hw := WinExist("ahk_class XLMAIN")
    xl := hw ? ExcelAppFromWindow(hw) : ""
    if !IsObject(xl)
        return "STOP"
    if (ExcelMonthFind() = "STOP")                               ; ^d^ · ^D^ · ^M^ 위치를 여기서 찾음 (2026-12-18 - 나머지 칸 고르기는 Ctrl+F 키로)
        return "STOP"
    try {
        ws := xl.ActiveSheet
        m := MC_INFO
        b1 := ws.Cells(m.startRow, m.eCol).Address(false, false)   ; 끝일(D)
        a1 := ws.Cells(m.startRow, m.sCol).Address(false, false)   ; 시작일(d)
        ws.Range(ws.Cells(m.startRow, m.col), ws.Cells(m.last, m.col)).Select()
        ws.Cells(m.startRow, m.col).Activate()
        MC_INFO.clip := ClipboardAll()                           ; 클립보드는 ⑥ 에서 되돌림
        A_Clipboard := '=IF(OR(' a1 '="",' b1 '=""),"",(YEAR(' b1 ')-YEAR(' a1 '))*12+MONTH(' b1 ')-MONTH(' a1 ')+1)'
        ClipWait(1)
    } catch as err {
        MsgBox("채울 칸을 고르지 못했습니다.`n`n" err.Message, "개월 수", "Icon! T8")
        return "STOP"
    }
}

ExcelMonthDone() {
    global MC_INFO
    if !McOk()
        return
    m := MC_INFO
    try {
        if (m.clip != "")
            A_Clipboard := m.clip
    }
    MonthCell(m.startRow - (m.mr < m.startRow ? 1 : 0), m.col)   ; 표시 행이 위에 있었으면 지워져 한 행 위로
    TrayTip("대문자아니에요", "개월 수 " (m.last - m.startRow + 1) "행 입력, ^d^ · ^D^ 표시 행 삭제", 1)
    MC_INFO := ""
}

; 엑셀: Caps Lock + M M - 개월 수(시작·끝 월 포함) 채우기 (2026-12-18)
;   제목 행 바로 위 행에 소문자 d(시작일 열)와 대문자 D(끝일 열)를 적어 두고, 개월 수를 넣을 열의 칸을 골라 누름
;   ⓪ 가장 먼저 Caps Lock + 3 (시트 전체의 글자 날짜를 엑셀 날짜로)
;   ① d · D 위치를 한 번만 찾음 (시트 위쪽 30행 안, 대소문자 구분) → d 행 + 1 = 제목 행, 그 아래부터 자료
;   ② 고른 칸이 있는 열에, 고른 칸(제목 행 이하면 첫 자료 행)부터 자료 마지막 행까지 수식
;      =IF(OR(d="",D=""),"",(YEAR(D)-YEAR(d))*12+MONTH(D)-MONTH(d)+1)
;   ③ 그 열 제목을 M 으로, 자료 칸 오른쪽 정렬, 열 너비 자동 맞춤
;   ④ 마지막에 d · D 가 적힌 행을 삭제
ExcelMonthCount() {
    hw := WinExist("ahk_class XLMAIN")
    xl := hw ? ExcelAppFromWindow(hw) : ""
    title := "개월 수"
    if !IsObject(xl) {
        MsgBox("엑셀에 연결하지 못했습니다.", title, "Icon! T8")
        return "STOP"
    }
    ; 가장 먼저 Caps Lock + 3 (글자 날짜 → 엑셀 날짜, 시트 전체) 을 실행하고, 고른 칸을 다시 고름 (2026-12-18)
    try {
        ws0 := xl.ActiveSheet, actAddr := xl.ActiveCell.Address
        ws0.Range(actAddr).Select()                           ; 한 칸만 고른 상태로 → 시트 전체 검색
        if (ExcelTextToDate() = "STOP")
            return "STOP"
        ws0.Range(actAddr).Select()
    }
    try {
        ws := xl.ActiveSheet
        act := xl.ActiveCell
        ur := ws.UsedRange
        uRow := ur.Row + ur.Rows.Count - 1, uCol := ur.Column + ur.Columns.Count - 1
        scanR := Min(uRow, 30)
        v := ws.Range(ws.Cells(1, 1), ws.Cells(scanR, uCol)).Value2
        mr := 0, sCol := 0, eCol := 0
        Loop scanR {
            i := A_Index, fs := 0, fe := 0
            Loop uCol {
                s := SafeArrStr(v, i, A_Index)
                if (s == "d")                                 ; 대소문자 구분 (== )
                    fs := A_Index
                else if (s == "D")
                    fe := A_Index
            }
            if (fs && fe) {
                mr := i, sCol := fs, eCol := fe
                break
            }
        }
        if !mr {
            MsgBox("제목 행 위에 소문자 d(시작일)와 대문자 D(끝일)가 적힌 행을 찾지 못했습니다.`n(시트 위쪽 30행 안, 같은 행에 둘 다 있어야 함)", title, "Icon! T10")
            return "STOP"
        }
        col := act.Column
        if (col = sCol || col = eCol) {
            MsgBox("개월 수를 넣을 열의 칸을 골라 주세요. (지금 고른 칸이 d · D 열입니다)", title, "Icon! T10")
            return "STOP"
        }
        first := mr + 2                                       ; 제목 행(mr+1) 아래 첫 자료 행
        startRow := Max(act.Row, first)
        ; 자료 마지막 행 = d 열 또는 D 열에 값이 있는 마지막 행
        sv := ws.Range(ws.Cells(1, sCol), ws.Cells(uRow, sCol)).Value2
        ev := ws.Range(ws.Cells(1, eCol), ws.Cells(uRow, eCol)).Value2
        last := 0
        Loop uRow {
            if (A_Index >= first && (SafeArrStr(sv, A_Index, 1) != "" || SafeArrStr(ev, A_Index, 1) != ""))
                last := A_Index
        }
        if (last < startRow) {
            MsgBox("채울 자료 행이 없습니다.", title, "Icon! T8")
            return "STOP"
        }
        b1 := ws.Cells(startRow, eCol).Address(false, false)   ; 끝일(D)
        a1 := ws.Cells(startRow, sCol).Address(false, false)   ; 시작일(d)
        rg := ws.Range(ws.Cells(startRow, col), ws.Cells(last, col))
        rg.NumberFormat := "0"
        rg.Formula := '=IF(OR(' a1 '="",' b1 '=""),"",(YEAR(' b1 ')-YEAR(' a1 '))*12+MONTH(' b1 ')-MONTH(' a1 ')+1)'
        ws.Cells(mr + 1, col).Value2 := "M"                   ; 개월 수 열 제목 = M (2026-12-18)
        rg.HorizontalAlignment := -4152                       ; 자료 칸만 오른쪽 정렬 (제목 행 제외)
        ws.Columns(col).AutoFit()                             ; 열 너비 자동 맞춤
        ws.Rows(mr).Delete()                                  ; d · D 표시 행 삭제 (수식은 엑셀이 알아서 한 행 위로 맞춤)
        ws.Cells(startRow - 1, col).Select()
    } catch as err {
        MsgBox("개월 수를 넣지 못했습니다. 셀을 편집 중이면 Esc 로 끝낸 뒤 다시 눌러 주세요.`n`n" err.Message, title, "Icon! T8")
        return "STOP"
    }
    TrayTip("대문자아니에요", "개월 수 " (last - startRow + 1) "행 입력, d · D 표시 행 삭제", 1)
}

; 엑셀에서 읽은 값 배열(Value2)의 한 칸을 글자로 (빈칸·오류는 "")
SafeArrStr(arr, i, j) {
    try {
        v := arr[i, j]
        return Trim(String(v))
    }
    return ""
}

; 셀 바탕이 노란색인지 (채우기 있음 + 빨강·초록이 밝고 파랑이 낮은 색)
IsYellowCell(cell) {
    try {
        f := cell.DisplayFormat.Interior                ; 보이는 그대로의 채우기 (조건부 서식 음영도 포함)
        if (Integer(f.ColorIndex) = -4142)              ; xlNone = 채우기 없음
            return false
        c := Integer(f.Color)                           ; BGR - 엑셀이 소수(Double)로 돌려줘 정수로 바꿔야 비트 계산이 됨
        r := c & 0xFF, g := (c >> 8) & 0xFF, b := (c >> 16) & 0xFF
        return (r >= 200 && g >= 180 && b <= 160)
    }
    return false
}

; 엑셀 창(XLMAIN)에서 Excel.Application 가져오기 - 권한(관리자/일반)이 달라도 연결됨
ExcelAppFromWindow(xlHwnd) {
    static iid := 0
    try {
        if !iid {
            DllCall("LoadLibrary", "Str", "oleacc.dll", "Ptr")
            iid := Buffer(16)
            DllCall("ole32\CLSIDFromString", "Str", "{00020400-0000-0000-C000-000000000046}", "Ptr", iid)
        }
        ctl := ControlGetHwnd("EXCEL71", "ahk_id " xlHwnd)          ; 시트 영역 창
        pdisp := 0
        if (DllCall("oleacc\AccessibleObjectFromWindow", "Ptr", ctl, "UInt", 0xFFFFFFF0, "Ptr", iid, "Ptr*", &pdisp) = 0 && pdisp)
            return ComValue(9, pdisp).Application
    }
    try return ComObjActive("Excel.Application")                     ; 안 되면 기존 방식
    return ""
}

; 엑셀 새 통합 문서 (Key Tips 단계 "기능:ExcelNewWorkbook" 으로도 씀)
; 엑셀에서 선택한 시트들을 새 통합 문서로 복사 (Caps Lock + M) - 2026-12-16
;   이동/복사 창을 키로 조작하면 엑셀 버전마다 목록 동작이 달라 실패할 수 있어, 엑셀에 직접 시킴
;   (시트를 한 개 또는 Ctrl+클릭으로 여러 개 고른 상태에서 실행. 원본 파일의 시트는 그대로 둠)
ExcelCopySheetsToNew() {
    xl := ""
    try xl := ComObjActive("Excel.Application")
    if !IsObject(xl) {
        MsgBox("엑셀에 연결하지 못했습니다. 엑셀 창을 한 번 클릭한 뒤 다시 눌러 주세요.", "시트 새 통합 문서로 복사", "Icon! T5")
        return
    }
    try {
        n := xl.ActiveWindow.SelectedSheets.Count
        xl.ActiveWindow.SelectedSheets.Copy()           ; 위치를 주지 않으면 새 통합 문서로 복사됨
        try WinActivate("ahk_id " xl.Hwnd)
        TrayTip("대문자아니에요", "시트 " n "개를 새 통합 문서로 복사했습니다.", 1)
    } catch as err {
        MsgBox("복사하지 못했습니다. 셀을 편집 중이면 Esc 로 끝낸 뒤 다시 눌러 주세요.`n`n" err.Message, "시트 새 통합 문서로 복사", "Icon! T8")
    }
}

ExcelNewWorkbook() {
    ; 엑셀을 "새 통합 문서" 로, 창 최대화해서 띄움
    ; ① 엑셀이 이미 실행 중이면 그 엑셀에 새 통합 문서 추가
    if WinExist("ahk_class XLMAIN") {
        xl := ""
        try xl := ComObjActive("Excel.Application")
        if IsObject(xl) {
            try {
                xl.Workbooks.Add()
                hwnd := xl.Hwnd
                WinActivate "ahk_id " hwnd
                WinMaximize "ahk_id " hwnd
                return
            }
        }
        ; COM 이 안 되면(셀 편집 중 등) 엑셀 창에서 Ctrl+N
        WinActivate "ahk_class XLMAIN"
        if WinWaitActive("ahk_class XLMAIN", , 3) {
            Send "{Esc}^n"
            Sleep 500
            WinMaximize "A"
        }
        return
    }
    ; ② 엑셀이 꺼져 있으면 실행 → 새 통합 문서 추가 → 최대화
    ;    (예전에는 시작 화면에서 Esc 를 눌렀는데, 지금 엑셀은 Esc 를 누르면 문서 없이 빈 창만 남음 - 2026-12-21)
    excel := "C:\Program Files\Microsoft Office\root\Office16\EXCEL.EXE"
    if FileExist(excel)
        Run '"' excel '"', , "Max"
    else
        Run "excel.exe", , "Max"
    if !WinWait("ahk_class XLMAIN", , 20)
        return
    ; 창 제목이 "통합 문서1 - Excel" 처럼 " - " 가 들어가면 새 문서가 열린 것
    loop 20 {
        try {
            WinActivate "ahk_class XLMAIN"
            if InStr(WinGetTitle("ahk_class XLMAIN"), " - ")
                break
        }
        added := false
        try {
            xl := ComObjActive("Excel.Application")
            if (xl.Workbooks.Count = 0)
                xl.Workbooks.Add()
            added := true
        }
        if (!added && Mod(A_Index, 5) = 4 && WinActive("ahk_class XLMAIN"))   ; 엑셀에 연결이 안 되면 가끔 Ctrl+N
            Send "^n"
        Sleep 700
    }
    try WinMaximize "ahk_class XLMAIN"
    try WinActivate "ahk_class XLMAIN"
}

; Caps Lock + C C (빠르게 두 번) → 카카오톡 QR코드 로그인 창 (한 번은 동작 없음)
CapsLock & c:: {
    global cPressCount
    cPressCount += 1
    SetTimer CapsC_Decide, -400   ; 두 번째 C 를 0.4초 기다림
    ; 세 번 연속 금지: 누를 때마다 기다림을 다시 시작해 몇 번 눌렀는지 센 뒤 결정 (세 번 이상이면 아무것도 안 함, 2026-12-21)
    KeyWait "c"   ; 키를 누르고 있을 때 자동 반복 입력을 두 번 누름으로 착각하지 않도록
}

CapsC_Decide() {
    global cPressCount
    SetTimer CapsC_Decide, 0
    count := cPressCount
    cPressCount := 0
    if !(count := CapsDblPick("c", count))        ; [삭제]로 끈 쪽(한 번/두 번)은 동작 안 함
        return
    if (count >= 2)
        OpenKakaoQR()     ; Caps Lock + C C → 카카오톡 QR코드 로그인
}


; 카카오톡 로그인 창을 띄우고 QR코드 로그인 화면으로 전환
;  - 처음 화면(노란 화면)이면 [QR코드 로그인] 버튼 클릭
;  - 이미 QR코드 화면이면 새로고침 버튼을 눌러 새 QR코드 발급(유효 시간 초기화)
;  - 이미 로그인되어 있으면 카카오톡 창만 앞으로 가져옴
OpenKakaoQR() {
    kakao := KakaoExe()
    if (kakao = "") {
        MsgBox "카카오톡 실행 파일을 찾지 못했습니다.", "Caps Lock + C C", "Icon!"
        return
    }
    RunBuiltinSteps("c c")   ; 단계 목록과 똑같이: 실행 → 빈 줄 3개(0.9초) → QR코드 로그인 클릭 (2026-12-16)
}

KakaoExe() {
    for k in ["C:\Program Files (x86)\Kakao\KakaoTalk\KakaoTalk.exe", "C:\Program Files\Kakao\KakaoTalk\KakaoTalk.exe"]
        if FileExist(k)
            return k
    return ""
}

; 카카오톡 로그인 창에서 [QR코드 로그인] 버튼 누르기 (이미 QR 화면이면 새로고침) - Key Tips 단계 "기능:KakaoQRClick"
KakaoQRClick() {
    win := "ahk_exe KakaoTalk.exe"
    if !WinWait(win, , 15)
        return
    Sleep 900   ; 빈 줄 3개(0.3초×3)와 같게 (2026-12-16)
    ; 카카오톡이 만든 창 중 화면에 보이는 큰 창(로그인 창 또는 메인 창)을 고름
    hwnd := 0
    for id in WinGetList(win) {
        WinGetPos , , &ww, &hh, id
        if (ww >= 250 && hh >= 300 && (WinGetStyle(id) & 0x10000000)) {   ; WS_VISIBLE
            hwnd := id
            break
        }
    }
    if !hwnd
        return
    if WinGetMinMax(hwnd) = -1
        WinRestore hwnd
    WinActivate hwnd
    WinWaitActive hwnd, , 2
    Sleep 300
    CoordMode "Pixel", "Window"
    CoordMode "Mouse", "Window"
    WinGetPos , , &w, &h, hwnd
    ; 로그인 창은 크기가 고정(가로:세로 ≈ 1:1.64). 비율이 다르면 이미 로그인된 메인 창
    if (h / w < 1.55 || h / w > 1.75)
        return
    if IsKakaoYellow(PixelGetColor(Round(w * 0.5), Round(h * 0.15))) {
        Click Round(w * 0.498), Round(h * 0.639)      ; [QR코드 로그인] 버튼
    } else if IsKakaoYellow(PixelGetColor(Round(w * 0.24), Round(h * 0.578))) {
        Click Round(w * 0.680), Round(h * 0.722)      ; QR코드 새로고침 버튼
    }
}

IsKakaoYellow(c) {
    c := Integer(c)
    r := (c >> 16) & 0xFF, g := (c >> 8) & 0xFF, b := c & 0xFF
    return r > 200 && g > 180 && b < 100
}

RunDartEditor() {
    global dartIni
    exe := FindDartExe()
    if (exe = "")
        return
    SplitPath exe, &exeName, &exeDir
    win := "ahk_exe " exeName
    ; 이미 실행 중이면 새로 띄우지 않고 그 창을 최대화해서 맨 앞으로
    if !WinExist(win) {
        try Run '"' exe '"', exeDir, "Max"
        catch as e {
            MsgBox "DART 편집기를 실행하지 못했습니다:`n" exe "`n`n" e.Message
                . "`n`n다음에 Caps Lock + D 를 누르면 실행 파일을 다시 선택할 수 있습니다.", "Caps Lock + D", "Icon!"
            try IniDelete dartIni, "DART", "Path"
            return
        }
    }
    ; 창이 뜨면 최대화 후 맨 앞으로 (Max 옵션이 무시되는 경우 대비)
    if WinWait(win, , 20) {
        Sleep 300
        if WinGetMinMax(win) = -1
            WinRestore win
        WinMaximize win
        WinActivate win
    }
}

; DART 편집기 실행 파일 경로 찾기
;  1) 이 스크립트 폴더의 대문자아니에요.ini [DART] 에 저장된 경로 (설치/제거 프로그램이면 무시)
;  1-1) 기본 설치 위치 C:\DART\Bin\DartEditor.exe
;  2) 시작 메뉴·바탕화면에서 이름에 "DART"/"다트"가 들어간 바로가기 ("편집기" 포함 우선)
;  3) 그래도 없으면 파일 선택 창에서 직접 선택 → ini 에 저장

FindDartExe() {
    global dartIni
    path := IniRead(dartIni, "DART", "Path", "")
    if (path != "" && FileExist(path) && !IsInstaller(path))
        return path
    ; 기본 설치 위치 우선 확인
    if FileExist("C:\DART\Bin\DartEditor.exe") {
        IniWrite "C:\DART\Bin\DartEditor.exe", dartIni, "DART", "Path"
        return "C:\DART\Bin\DartEditor.exe"
    }

    best := "", fallback := ""
    for dir in [A_StartMenu, A_StartMenuCommon, A_Desktop, A_DesktopCommon] {
        Loop Files, dir "\*.lnk", "R" {
            name := A_LoopFileName
            if !(InStr(name, "DART") || InStr(name, "다트"))
                continue
            target := ""
            try FileGetShortcut A_LoopFileFullPath, &target
            if (target = "" || !FileExist(target) || SubStr(target, -4) != ".exe" || IsInstaller(target)
                || InStr(name, "제거") || InStr(name, "삭제") || InStr(name, "설치") || InStr(name, "Uninstall"))
                continue
            if (InStr(name, "편집기") || InStr(name, "Editor")) {
                best := target
                break 2
            }
            if (fallback = "")
                fallback := target
        }
    }
    found := best != "" ? best : fallback
    if (found = "") {
        found := FileSelect(3, A_MyDocuments, "DART 편집기 실행 파일(.exe)을 선택해 주세요", "프로그램 (*.exe)")
        if (found = "")
            return ""
    }
    IniWrite found, dartIni, "DART", "Path"
    return found
}

; 설치/제거 프로그램(setup.exe, InstallShield 등)은 DART 편집기로 쓰지 않음
IsInstaller(path) {
    SplitPath path, &fname
    return InStr(path, "InstallShield") || InStr(path, "Uninstall Information")
        || RegExMatch(fname, "i)^(setup|uninst|unins|install)")
}

; 더존 ERP iU 실행 (Key Tips 단계 "기능:OpenIU" 으로도 씀)
OpenIU() {
    exe := "C:\ERPU\Browser\NeoWeb.exe"   ; 바탕화면 "더존 ERP iU Browser" 바로가기의 대상
    win := "ahk_exe NeoWeb.exe"
    if !WinExist(win) {
        if !FileExist(exe) {
            MsgBox "더존 ERP iU 실행 파일을 찾을 수 없습니다:`n" exe, "Caps Lock + I", "Icon!"
            return
        }
        Run '"' exe '"', "C:\ERPU\Browser", "Max"
    }
    ; 로그인 후 열리는 메인 창까지 90초 동안 지켜보며 최대화 가능한 창은 최대화
    global iuDeadline := A_TickCount + 90000
    SetTimer MaximizeIU, 500
    if WinWait(win, , 20)
        WinActivate win
}

MaximizeIU() {
    global iuDeadline
    for hwnd in WinGetList("ahk_exe NeoWeb.exe") {
        try {
            style := WinGetStyle(hwnd)
            ; 최대화 버튼이 있고 보이는 창만 (로그인 창 등 크기 고정 창은 그대로 둠)
            if (style & 0x10000) && (style & 0x10000000) && WinGetMinMax(hwnd) != 1
                WinMaximize hwnd
        }
    }
    if (A_TickCount > iuDeadline)
        SetTimer MaximizeIU, 0
}

CapsLock & 4:: OpenInEdge("https://si4n.nhis.or.kr/jpza/JpZaa00101.do", true)   ; 엣지 새 창

; 엣지 새 창으로 주소 열기 (maximize 가 true 면 새로 뜬 창을 최대화, app 이 true 면 단독 창)
OpenInEdge(url, maximize := false, app := false) {
    edge := "C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe"
    if !FileExist(edge)
        edge := "C:\Program Files\Microsoft\Edge\Application\msedge.exe"
    if !FileExist(edge)
        edge := "msedge.exe"
    OpenInBrowserWindow("msedge.exe", edge, url, maximize, app)
}

; 크롬 새 창으로 주소 열기 (maximize 가 true 면 새로 뜬 창을 최대화, app 이 true 면 단독 창)
OpenInChrome(url, maximize := false, app := false) {
    chrome := "C:\Program Files\Google\Chrome\Application\chrome.exe"
    if !FileExist(chrome)
        chrome := "C:\Program Files (x86)\Google\Chrome\Application\chrome.exe"
    if !FileExist(chrome)
        chrome := "chrome.exe"
    OpenInBrowserWindow("chrome.exe", chrome, url, maximize, app)
}

; 브라우저 새 창으로 주소를 열고, 새로 뜬 창을 맨 앞으로 (+ 최대화)
;   app 이 true 면 단독 창(--app: 탭·주소창 없이 그 사이트 하나만 뜨는 앱 창)으로 엶
OpenInBrowserWindow(exeName, exePath, url, maximize, app := false) {
    ; 실행 전 이미 열려 있던 창 목록 (새 창만 골라 최대화하기 위해)
    before := Map()
    for hwnd in WinGetList("ahk_exe " exeName)
        before[hwnd] := true

    if app
        Run '"' exePath '" --app="' url '"' (maximize ? " --start-maximized" : "")
    else
        Run '"' exePath '" --new-window "' url '"'

    ; 새 창이 나타날 때까지 최대 10초 기다린 뒤 맨 앞으로 (+ 최대화)
    deadline := A_TickCount + 10000
    while (A_TickCount < deadline) {
        for hwnd in WinGetList("ahk_exe " exeName) {
            if before.Has(hwnd)
                continue
            try {
                ; 제목이 있고 보이는 창만
                if (WinGetTitle(hwnd) = "") || !(WinGetStyle(hwnd) & 0x10000000)
                    continue
                Sleep 300
                if WinGetMinMax(hwnd) = -1
                    WinRestore hwnd
                if maximize
                    WinMaximize hwnd
                ActivateHard(hwnd)
            } catch
                continue
            return
        }
        Sleep 200
    }
    ; 새 창을 못 찾았으면 현재 브라우저 창이라도 맨 앞으로
    if hwnd := WinExist("ahk_exe " exeName) {
        if WinGetMinMax(hwnd) = -1
            WinRestore hwnd
        if maximize
            WinMaximize hwnd
        ActivateHard(hwnd)
    }
}

; 창을 맨 앞으로 — Windows 가 포커스 이동을 막으면 한 번 더 시도
ActivateHard(hwnd) {
    WinActivate hwnd
    if !WinWaitActive(hwnd, , 1) {
        WinMinimize hwnd
        WinRestore hwnd
        WinActivate hwnd
    }
}

; 크롬 새 창(탭·주소창 있는 보통 창)에서 국세청 홈택스 열고 창 최대화
CapsLock & Tab:: OpenInChrome("https://hometax.go.kr", true)

; 크롬 새 창(탭·주소창 있는 보통 창)에서 새마을금고 기업인터넷뱅킹 로그인 페이지 열고 창 최대화
CapsLock & m:: OpenInChrome("https://biz.kfcc.co.kr/ib20/mnu/CIB000000000110?ib20_redirect_org_mnu=CIB000000000023", true)

; Caps Lock + G 한 번 → 크롬 새 창에서 Gmail 받은편지함 / 0.4초 안에 G 를 한 번 더 → GitHub 로그인 페이지 (창 최대화)
CapsLock & g:: {
    global gPressCount
    gPressCount += 1
    SetTimer CapsG_Decide, -400   ; 두 번째 G 를 0.4초 기다림 (세 번 이상이면 아무것도 안 함)
    KeyWait "g", "T2"             ; 누르고 있는 동안의 자동 반복을 두 번으로 착각하지 않게
}

CapsG_Decide() {
    global gPressCount
    SetTimer CapsG_Decide, 0
    count := gPressCount
    gPressCount := 0
    if !(count := CapsDblPick("g", count))        ; [삭제]로 끈 쪽(한 번/두 번)은 동작 안 함
        return
    if (count >= 2)
        RunBuiltinSteps("g g")   ; Caps Lock + G G → GitHub 로그인 + 한국어 번역 (단계 목록과 똑같이, 설정 창에서 고칠 수 있음)
    else
        OpenInChrome("https://mail.google.com/mail/u/0/#inbox", true)   ; Caps Lock + G   → Gmail
}

; 크롬 새 창(탭·주소창 있는 보통 창)에서 네이버 메일(전체메일) 열고 창 최대화
CapsLock & n:: OpenInChrome("https://mail.naver.com/v2/folders/0/all", true)

; 크롬 새 창(탭·주소창 있는 보통 창)에서 유튜브 열고 창 최대화
CapsLock & u:: OpenInChrome("https://www.youtube.com", true)

; 크롬 새 창(탭·주소창 있는 보통 창)에서 코레일 승차권예매 열고 창 최대화
CapsLock & k:: OpenInChrome("https://www.korail.com/ticket/main", true)

; 메모장을 실행해 마우스가 있는 모니터의 오른쪽 절반(작업 표시줄 제외)에 놓음 (Caps Lock + L) - 2026-12-17
CapsLock & l:: OpenNotepadRight()

OpenNotepadRight() {
    before := Map()
    for h in WinGetList("ahk_exe notepad.exe")
        before[h] := 1
    try Run("notepad.exe")
    catch as err {
        MsgBox("메모장을 실행하지 못했습니다.`n`n" err.Message, "Caps Lock + L", "Icon!")
        return
    }
    hwnd := 0
    deadline := A_TickCount + 5000
    while (A_TickCount < deadline && !hwnd) {             ; 새 메모장 창을 기다림 (최대 5초)
        Sleep 100
        for h in WinGetList("ahk_exe notepad.exe")
            if !before.Has(h) && (WinGetStyle(h) & 0x10000000) {   ; 새로 생긴 보이는 창
                hwnd := h
                break
            }
    }
    if !hwnd                                               ; Windows 11 메모장이 기존 창에 탭으로 연 경우
        hwnd := WinExist("ahk_exe notepad.exe")
    if !hwnd
        return
    ; 마우스가 있는 모니터의 작업 영역
    CoordMode("Mouse", "Screen")
    MouseGetPos(&mx, &my)
    mon := MonitorGetPrimary()
    Loop MonitorGetCount() {
        MonitorGet(A_Index, &l, &t, &r, &b)
        if (mx >= l && mx < r && my >= t && my < b) {
            mon := A_Index
            break
        }
    }
    MonitorGetWorkArea(mon, &wl, &wt, &wr, &wb)
    half := (wr - wl) // 2
    try WinRestore("ahk_id " hwnd)
    WinMove(wl + half, wt, (wr - wl) - half, wb - wt, "ahk_id " hwnd)
    try WinActivate("ahk_id " hwnd)
}

; 크롬 프로필 이름(또는 구글 계정 이름·이메일)으로 프로필 폴더를 찾아 그 프로필로 새 창 열기
OpenChromeProfile(profileName) {
    chrome := "C:\Program Files\Google\Chrome\Application\chrome.exe"
    if !FileExist(chrome) {
        MsgBox "크롬 실행 파일을 찾지 못했습니다.", "Caps Lock + O", "Icon!"
        return
    }
    dir := FindChromeProfileDir(profileName)
    if (dir = "") {
        MsgBox 'Chrome 프로필 "' profileName '" 을(를) 찾지 못했습니다.`n크롬 오른쪽 위 프로필 아이콘에 표시되는 이름을 확인해 주세요.', "Caps Lock + O", "Icon!"
        return
    }
    before := Map()
    for id in WinGetList("ahk_exe chrome.exe")
        before[id] := true
    Run '"' chrome '" --profile-directory="' dir '" --new-window --start-maximized', , "Max"
    ; 새로 생긴 크롬 창을 찾아 최대화 후 맨 앞으로
    deadline := A_TickCount + 15000
    while (A_TickCount < deadline) {
        Sleep 300
        for id in WinGetList("ahk_exe chrome.exe") {
            if before.Has(id) || WinGetTitle(id) = ""
                continue
            if WinGetMinMax(id) != 1
                WinMaximize id
            WinActivate id
            return
        }
    }
}

; Chrome 의 Local State 파일에서 이름이 일치하는 프로필 폴더(Default, Profile 1 …)를 찾음
FindChromeProfileDir(profileName) {
    stateFile := EnvGet("LOCALAPPDATA") "\Google\Chrome\User Data\Local State"
    if !FileExist(stateFile)
        return ""
    txt := FileRead(stateFile, "UTF-8")
    esc := ""   ; JSON 에 \uXXXX 형태로 저장된 경우 대비
    Loop Parse profileName
        esc .= Format("\u{:04x}", Ord(A_LoopField))
    for key in ["name", "gaia_name", "gaia_given_name", "user_name", "shortcut_name"] {
        for val in [profileName, esc] {
            pos := InStr(txt, '"' key '":"' val '"')
            if !pos
                continue
            ; 일치한 위치 바로 앞에 있는 프로필 폴더 이름("Default" 또는 "Profile N")을 찾음
            dir := "", p := 1
            while (p := RegExMatch(txt, '"(Default|Profile \d+)":\{', &m, p)) {
                if (p > pos)
                    break
                dir := m[1], p += m.Len
            }
            if (dir != "")
                return dir
        }
    }
    return ""
}

; ───────── Caps Lock + P P : PDF 병합 (Caps Lock + P 한 번 = PDF 새 창 열기) ─────────
; ● 엣지 창이 앞에 있을 때: 그 창에 열린 PDF 탭을 모두 탭 순서대로 병합
;     - 내 PC 파일(file:///…)을 연 탭은 그 파일을, 인터넷 PDF 탭은 내려받아 병합
;     - 저장: 첫 번째 PDF 와 같은 폴더(첫 PDF 가 인터넷 PDF 면 다운로드 폴더)
; ● 파일 탐색기·바탕화면이 앞에 있을 때: 선택한 PDF 파일들을 파일 이름 순으로 병합(같은 폴더에 저장)
; 결과 파일 이름: 병합_yyyyMMdd_HHmmss.pdf
; 병합에는 무료 프로그램 qpdf 가 필요합니다. 설치: 명령 프롬프트에서  winget install qpdf.qpdf
; Caps Lock + P (한 번): 탐색기·바탕화면에서 고른 PDF 를 엣지 새 창(따로 뜬 창, 확장 기능 보임)으로 열기
CapsLock & p:: {
    global pPressCount
    pPressCount += 1
    SetTimer CapsP_Decide, -500   ; 두 번째 P 를 0.5초 기다림
    ; 세 번 연속 금지: 누를 때마다 기다림을 다시 시작해 몇 번 눌렀는지 센 뒤 결정 (세 번 이상이면 아무것도 안 함, 2026-12-21)
    KeyWait "p", "T2"
}

CapsP_Decide() {
    global pPressCount
    SetTimer CapsP_Decide, 0
    count := pPressCount
    pPressCount := 0
    if !(count := CapsDblPick("p", count))        ; [삭제]로 끈 쪽(한 번/두 번)은 동작 안 함
        return
    if (count >= 2)
        PdfMerge()
    else
        OpenSelectedPdfsPopup()
}

; 고른 파일 중 PDF 를 각각 엣지 단독 창으로 (고른 파일은 복사(Ctrl+C)로 읽음 - 윈도우 11 탭 탐색기에서도 지금 탭 기준)
OpenSelectedPdfsPopup() {
    cls := WinGetClass("A")
    if !(cls = "CabinetWClass" || cls = "ExploreWClass" || cls = "Progman" || cls = "WorkerW") {
        TrayTip("대문자아니에요", "파일 탐색기나 바탕화면에서 PDF 를 고르고 Caps Lock + P", 2)
        return
    }
    sel := []
    saved := ClipboardAll()
    A_Clipboard := ""
    Send "^c"
    if ClipWait(1)
        for line in StrSplit(A_Clipboard, "`n", "`r")
            if (line != "" && StrLower(SubStr(line, -4)) = ".pdf" && FileExist(line) && !InStr(FileExist(line), "D"))
                sel.Push(line)
    A_Clipboard := saved
    if (sel.Length = 0) {
        TrayTip("대문자아니에요", "고른 PDF 가 없습니다.", 2)
        return
    }
    edge := "C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe"
    if !FileExist(edge)
        edge := "C:\Program Files\Microsoft\Edge\Application\msedge.exe"
    for f in sel {
        before := Map()
        for hw in WinGetList("ahk_exe msedge.exe")
            before[hw] := true
        url := PathToFileUrl(f)
        ; 이 앱은 관리자 권한으로 돌아서, 그대로 엣지를 띄우면 엣지가 일반 권한으로 다시 뜨며 --app 주소를 버림(빈 새 탭)
        ;   → 탐색기(일반 권한)를 통해 실행
        ; 단독 창(--app)은 확장 기능 아이콘이 안 보여서 → 도구 모음이 있는 새 창(--new-window)으로 따로 엶
        try ShellRunUnelevated(edge, '--new-window "' url '"')
        catch
            OpenInEdge(url, false, false)
        EdgeCloseBlankTab(before)
    }
}

; 새로 뜬 엣지 창에 PDF 와 함께 빈 "새 탭" 이 같이 생기면 그 빈 탭만 닫음
EdgeCloseBlankTab(before) {
    hw := 0
    deadline := A_TickCount + 8000
    while !hw && (A_TickCount < deadline) {
        Sleep 200
        for h in WinGetList("ahk_exe msedge.exe")
            if !before.Has(h) && (WinGetTitle(h) != "") && (WinGetStyle(h) & 0x10000000) {
                hw := h
                break
            }
    }
    if !hw
        return
    Sleep 800                                           ; 탭이 다 뜰 때까지 잠깐
    try {
        WinActivate(hw)
        WinWaitActive(hw, , 2)
        Loop 2 {
            Send "^1"                                   ; 첫 번째 탭으로
            Sleep 300
            if RegExMatch(WinGetTitle(hw), "i)^(새 탭|New tab)")
                Send "^w"                               ; 빈 새 탭 닫기
            else
                break
            Sleep 300
        }
        Send "^1"
    }
}

; Caps Lock + M M (탐색기·바탕화면, M 을 빠르게 두 번): 고른 PDF(1개 이상)를 마르크다운 앱으로 .md 변환 - 2026-12-22
;   단축키 지정은 대문자아니에요.ini [capsmap] (설정 창에서 키를 바꿀 수 있음). 여러 개면 파일 이름순으로 마르크다운이 차례로 변환
PdfToMarkdown() {
    cls := WinGetClass("A")
    if !(cls = "CabinetWClass" || cls = "ExploreWClass" || cls = "Progman" || cls = "WorkerW") {
        TrayTip("대문자아니에요", "파일 탐색기나 바탕화면에서 PDF 를 고르고 눌러 주세요.", 2)
        return
    }
    ; 고른 파일은 복사(Ctrl+C)로 읽음 - 윈도우 11 탭 탐색기에서도 지금 탭 기준
    list := ""
    saved := ClipboardAll()
    A_Clipboard := ""
    Send "^c"
    if ClipWait(1)
        for line in StrSplit(A_Clipboard, "`n", "`r")
            if (StrLower(SubStr(line, -4)) = ".pdf" && FileExist(line) && !InStr(FileExist(line), "D"))
                list .= line "`n"
    A_Clipboard := saved
    if (list = "") {
        TrayTip("대문자아니에요", "고른 PDF 가 없습니다.", 2)
        return
    }
    if !MarkdownApp(&pyw, &script) {
        MsgBox("마르크다운 앱을 찾지 못했습니다.`n`n· 처음이면 내려받기: https://github.com/GunsNtulips/markdowN. (주소 끝의 마침표까지)`n· 마르크다운 폴더의 PDF_MD_설치_해제.bat 을 실행해 1(설치)을 한 뒤 다시 눌러 주세요. (폴더를 옮겼어도 다시 설치)", "마르크다운", "Icon!")
        return
    }
    args := '"' script '"'
    for f in StrSplit(Sort(RTrim(list, "`n"), "CL"), "`n")   ; 파일 이름순
        args .= ' "' f '"'
    try ShellRunUnelevated(pyw, args)               ; 일반 권한으로 (만들어진 .md 가 관리자 소유가 되지 않게)
    catch
        Run('"' pyw '" ' args)
}

; 마르크다운 앱 위치: 설치할 때 등록한 오른쪽 클릭 메뉴 명령에서 읽음 (폴더를 옮기고 다시 설치해도 따라감)
MarkdownApp(&pyw, &script) {
    pyw := "", script := ""
    try cmd := RegRead("HKCU\Software\Classes\SystemFileAssociations\.pdf\shell\ConvertToMD\command")
    catch
        return false
    if !RegExMatch(cmd, '^"([^"]+)"\s+"([^"]+)"', &m)
        return false
    pyw := m[1], script := m[2]
    return FileExist(pyw) && FileExist(script)
}

; 관리자 권한 앱에서 프로그램을 일반 권한으로 실행 (바탕화면 탐색기의 ShellExecute 사용)
ShellRunUnelevated(file, args := "") {
    shellWindows := ComObject("Shell.Application").Windows
    desktop := shellWindows.FindWindowSW(0, 0, 8, 0, 1)            ; SWC_DESKTOP, SWFO_NEEDDISPATCH
    sb := ComObjQuery(desktop, "{4C96BE40-915C-11CF-99D3-00AA004AE837}", "{000214E2-0000-0000-C000-000000000046}")   ; IShellBrowser
    ComCall(15, sb, "ptr*", sv := ComValue(13, 0))                  ; QueryActiveShellView
    iid := Buffer(16)
    NumPut("int64", 0x20400, "int64", 0x46000000000000C0, iid)      ; IID_IDispatch
    ComCall(15, sv, "uint", 0, "ptr", iid, "ptr*", disp := ComValue(9, 0))   ; GetItemObject(SVGIO_BACKGROUND)
    disp.Application.ShellExecute(file, args)
}

; C:\폴더\파일 이름.pdf → file:///C:/%ED%8F%B4%EB%8D%94/%ED%8C%8C%EC%9D%BC%20%EC%9D%B4%EB%A6%84.pdf
;   (한글·공백 등은 UTF-8 로 % 인코딩 - 엣지 단독 창(--app)이 주소를 버리고 빈 새 탭을 여는 것 방지)
PathToFileUrl(path) {
    buf := Buffer(StrPut(path, "UTF-8"))
    n := StrPut(path, buf, "UTF-8") - 1
    out := "file:///"
    Loop n {
        b := NumGet(buf, A_Index - 1, "uchar")
        if (b = 0x5C)                                       ; \ → /
            out .= "/"
        else if ((b >= 0x30 && b <= 0x39) || (b >= 0x41 && b <= 0x5A) || (b >= 0x61 && b <= 0x7A)
              || b = 0x2D || b = 0x2E || b = 0x5F || b = 0x7E || b = 0x3A || b = 0x2F)
            out .= Chr(b)
        else
            out .= Format("%{:02X}", b)
    }
    return out
}

; PDF 병합 (Key Tips 단계 "기능:PdfMerge" 으로도 씀)
PdfMerge() {
    if WinActive("ahk_exe msedge.exe")
        MergeEdgePdfTabs()
    else
        MergeExplorerPdfs()
}

MergeExplorerPdfs() {
    pdfs := []
    for f in GetExplorerSelection()
        if (StrLower(SubStr(f, -4)) = ".pdf")
            pdfs.Push(f)
    if (pdfs.Length < 2) {
        MsgBox "병합할 PDF 를 2개 이상 준비해 주세요.`n`n"
            . "· 엣지: PDF 탭들이 열린 엣지 창에서 Caps Lock + P P`n"
            . "· 파일 탐색기: PDF 파일을 2개 이상 선택하고 Caps Lock + P P", "Caps Lock + P P", "Icon!"
        return
    }
    list := ""
    for f in pdfs
        list .= f "`n"
    pdfs := StrSplit(Sort(RTrim(list, "`n"), "CL"), "`n")   ; 파일 이름 순
    SplitPath pdfs[1], , &dir
    MergePdfs(pdfs, dir)
}

; 현재 엣지 창의 탭을 처음부터 끝까지 돌며 PDF 탭 주소를 모아 병합
MergeEdgePdfTabs() {
    hwnd := WinActive("ahk_exe msedge.exe")
    savedClip := ClipboardAll()
    startTitle := WinGetTitle(hwnd)
    tabs := []           ; 모든 탭의 주소 (순서대로)
    Send "^1"            ; 첫 번째 탭으로
    Sleep 400
    Loop 60 {
        url := EdgeGetUrl(hwnd)
        title := WinGetTitle(hwnd)
        key := url "|" title
        if (A_Index > 1 && key = tabs[1].key)
            break        ; 한 바퀴 돌아 첫 탭으로 돌아옴
        tabs.Push({url: url, title: title, key: key})
        Send "^{Tab}"
        Sleep 400
    }
    ; 원래 보던 탭으로 돌아가기
    Loop tabs.Length {
        if (WinGetTitle(hwnd) = startTitle)
            break
        Send "^{Tab}"
        Sleep 200
    }
    A_Clipboard := savedClip

    pdfUrls := []
    for t in tabs
        if IsPdfUrl(t.url, t.title)
            pdfUrls.Push(t.url)
    if (pdfUrls.Length < 2) {
        MsgBox "이 엣지 창에서 PDF 탭을 " pdfUrls.Length "개만 찾았습니다.`n병합하려면 PDF 탭이 2개 이상 필요합니다.", "Caps Lock + P P", "Icon!"
        return
    }

    ; 각 탭을 파일 경로로 바꾸기 (인터넷 PDF 는 임시 폴더로 내려받기)
    tmpDir := A_Temp "\PdfMerge_" A_TickCount
    DirCreate tmpDir
    files := [], failed := ""
    for i, u in pdfUrls {
        if (SubStr(u, 1, 8) = "file:///") {
            path := StrReplace(UrlDecode(SubStr(u, 9)), "/", "\")
            path := RegExReplace(path, "[?#].*$")
            if FileExist(path)
                files.Push(path)
            else
                failed .= "`n- " u
        } else {
            dest := tmpDir "\" Format("{:03}", i) ".pdf"
            try {
                Download u, dest
                files.Push(dest)
            } catch
                failed .= "`n- " u
        }
    }
    if (failed != "") {
        r := MsgBox("다음 PDF 탭은 가져오지 못했습니다(로그인이 필요한 사이트일 수 있음):" failed
            . "`n`n나머지 " files.Length "개만 병합할까요?", "Caps Lock + P P", "YesNo Icon!")
        if (r != "Yes" || files.Length < 2) {
            try DirDelete tmpDir, true
            return
        }
    }
    ; 저장 위치: 첫 PDF 가 내 PC 파일이면 그 폴더, 아니면 다운로드 폴더
    if (InStr(files[1], tmpDir) = 1)
        outDir := EnvGet("USERPROFILE") "\Downloads"
    else
        SplitPath files[1], , &outDir
    MergePdfs(files, outDir)
    try DirDelete tmpDir, true
}

; 엣지 주소창의 주소 읽기 (Ctrl+L → Ctrl+C → Esc)
EdgeGetUrl(hwnd) {
    A_Clipboard := ""
    WinActivate hwnd
    Send "^l"
    Sleep 120
    Send "^c"
    ClipWait 1
    Send "{Esc}"
    Sleep 80
    return Trim(A_Clipboard)
}

IsPdfUrl(url, title) {
    u := StrLower(RegExReplace(url, "[?#].*$"))
    return (SubStr(u, -4) = ".pdf") || (StrLower(SubStr(Trim(title), -4)) = ".pdf")
        || RegExMatch(StrLower(title), "\.pdf - (개인|personal|업무|work|microsoft)")
}

; %XX 인코딩(UTF-8) 풀기
UrlDecode(str) {
    buf := Buffer(StrPut(str, "UTF-8"))
    n := 0, i := 1, len := StrLen(str)
    while (i <= len) {
        ch := SubStr(str, i, 1)
        if (ch = "%" && i + 2 <= len && RegExMatch(SubStr(str, i + 1, 2), "^[0-9A-Fa-f]{2}$")) {
            NumPut "UChar", Integer("0x" SubStr(str, i + 1, 2)), buf, n
            n += 1, i += 3
        } else {
            n += StrPut(ch, buf.Ptr + n, "UTF-8") - 1
            i += 1
        }
    }
    return StrGet(buf, n, "UTF-8")
}

; PDF 목록을 순서대로 합쳐 outDir\병합_날짜시간.pdf 로 저장
MergePdfs(pdfs, outDir) {
    qpdf := FindQpdf()
    if (qpdf = "") {
        MsgBox "PDF 병합 프로그램(qpdf)이 설치되어 있지 않습니다.`n`n"
            . "명령 프롬프트(cmd)를 열고 아래 명령으로 설치한 뒤 다시 시도해 주세요.`n`n"
            . "    winget install qpdf.qpdf", "Caps Lock + P P", "Icon!"
        return false
    }
    out := outDir "\병합_" FormatTime(, "yyyyMMdd_HHmmss") ".pdf"
    args := ""
    for f in pdfs
        args .= ' "' f '"'
    try {
        code := RunWait('"' qpdf '" --empty --pages' args ' -- "' out '"', outDir, "Hide")
    } catch as e {
        MsgBox "병합 실행 중 오류가 났습니다:`n" e.Message, "Caps Lock + P P", "Icon!"
        return false
    }
    ; qpdf 종료 코드 0 = 성공, 3 = 경고는 있으나 성공
    if ((code = 0 || code = 3) && FileExist(out)) {
        TrayTip pdfs.Length "개 PDF를 병합했습니다.`n" out, "PDF 병합 완료"
        Run 'explorer.exe /select,"' out '"'
        return true
    }
    MsgBox "PDF 병합에 실패했습니다. (종료 코드 " code ")`n암호가 걸린 PDF가 있는지 확인해 주세요.", "Caps Lock + P P", "Icon!"
    return false
}

; 활성 파일 탐색기 창(또는 바탕화면)에서 선택된 파일 경로 목록
GetExplorerSelection() {
    result := []
    hwnd := WinActive("A")
    cls := WinGetClass(hwnd)
    if (cls = "Progman" || cls = "WorkerW") {
        ; 바탕화면: 선택 항목을 클립보드로 복사해서 가져옴
        saved := ClipboardAll()
        A_Clipboard := ""
        Send "^c"
        if ClipWait(1)
            for line in StrSplit(A_Clipboard, "`n", "`r")
                if (line != "" && FileExist(line))
                    result.Push(line)
        A_Clipboard := saved
        return result
    }
    if (cls != "CabinetWClass" && cls != "ExploreWClass")
        return result
    for win in ComObject("Shell.Application").Windows {
        try {
            if (win.HWND != hwnd)
                continue
            for item in win.Document.SelectedItems
                result.Push(item.Path)
            break
        }
    }
    return result
}

; qpdf.exe 위치 찾기 (PATH → Program Files 의 qpdf* 폴더)
FindQpdf() {
    for dir in StrSplit(EnvGet("PATH"), ";")
        if (dir != "" && FileExist(RTrim(dir, "\") "\qpdf.exe"))
            return RTrim(dir, "\") "\qpdf.exe"
    for root in [A_ProgramFiles, EnvGet("ProgramFiles(x86)"), EnvGet("LOCALAPPDATA") "\Programs"] {
        if (root = "")
            continue
        Loop Files, root "\qpdf*", "D"
            if FileExist(A_LoopFileFullPath "\bin\qpdf.exe")
                return A_LoopFileFullPath "\bin\qpdf.exe"
    }
    Loop Files, EnvGet("LOCALAPPDATA") "\Microsoft\WinGet\Packages\qpdf*", "D"
        Loop Files, A_LoopFileFullPath "\qpdf.exe", "R"
            return A_LoopFileFullPath
    return ""
}

#HotIf

; ───────── 엑셀 전용: Caps Lock + Space ─────────
; Space 한 번        → Alt, W, F, F (보기 › 틀 고정 › 틀 고정)
; Space 0.4초 안에 두 번 → Alt, W, N    (보기 › 새 창)
; 엑셀 창이 앞에 있을 때만 동작. 다른 프로그램에서는 Space 가 그대로 입력됨.
#HotIf CapsComboOK() && WinActive("ahk_exe EXCEL.EXE") && !UserCapsOverride(A_ThisHotkey) && !CapsOff(A_ThisHotkey)
CapsLock & Space:: {
    global spacePressCount
    spacePressCount += 1
    SetTimer CapsSpace_Decide, -400   ; 두 번째 Space 를 0.4초 기다림
    ; 세 번 연속 금지: 누를 때마다 기다림을 다시 시작해 몇 번 눌렀는지 센 뒤 결정 (세 번 이상이면 아무것도 안 함, 2026-12-21)
    KeyWait "Space", "T2"   ; 자동 반복 입력을 두 번 누름으로 착각하지 않도록
}
#HotIf

CapsSpace_Decide() {
    global spacePressCount
    SetTimer CapsSpace_Decide, 0
    count := spacePressCount
    spacePressCount := 0
    if !(count := CapsDblPick("space", count))        ; [삭제]로 끈 쪽(한 번/두 번)은 동작 안 함
        return
    if !WinActive("ahk_exe EXCEL.EXE")
        return
    if (count >= 2)
        ExcelKeyTips(["w", "n"])        ; Caps Lock + Space Space → 새 창
    else
        ExcelKeyTips(["w", "f", "f"])   ; Caps Lock + Space       → 틀 고정
}

; Alt 를 눌러 리본 바로가기 키를 띄운 뒤 키를 하나씩 입력
ExcelKeyTips(keys) {
    Send "{Alt down}{Alt up}"
    for k in keys {
        Sleep 150
        Send k
    }
}

; Caps Lock 단독 입력 시 원래 기능 유지 (삭제 금지)
CapsLock:: SetCapsLockState !GetKeyState("CapsLock", "T")


; #####################################################################
; ##  2부: 엑셀 키패드 표시 팝업 (예전 엑셀_키패드_표시.ahk)
; #####################################################################
#HotIf
; =====================================================================
;  대문자아니에요 (AutoHotkey v2)  - 엑셀 및 선택한 프로그램에서 동작
;  - 대상 프로그램(기본: 엑셀)이 활성 창일 때 숫자 키패드를 누르면
;    그 프로그램 창 오른쪽 아래에 검은 반투명 팝업이 뜨고, 누른 키가 파랗게 켜집니다.
;  - 팝업 왼쪽 위 ⚙(톱니바퀴)가 있는 Num 칸 어디를 눌러도 설정 창이 열립니다. (트레이 메뉴 "설정...", Caps Lock + F1 도 동일)
;    · 사용 켜기/끄기, 대상 프로그램 선택(체크 또는 실행파일 이름 직접 추가),
;      투명도, 눌린 키 색상, 팝업 크기·위치 초기화
;    · Caps Lock + F3 : 지금 사용 중인 프로그램을 대상에 바로 추가/제거
;  - 팝업이 사라지는 때
;    · 엑셀: 선택 셀(커서)이 다른 셀로 이동할 때 (방향키, Enter, 마우스 클릭 등)
;    · 그 밖의 프로그램: 셀 정보를 읽을 수 없으므로 커서를 옮기는 동작
;      (Enter·Tab·방향키·PgUp/PgDn·Home/End, NumLock 꺼진 키패드 방향키, 마우스 클릭) 때
;    · 공통: 대상 프로그램에서 다른 프로그램으로 전환할 때
;  - 마지막으로 누른 키는 다음 키를 누를 때까지 파란색으로 유지됩니다.
;  - 입력 커서(엑셀 선택 셀 / 다른 프로그램의 글자 커서)가 팝업에 가려지면
;    팝업을 커서 왼쪽으로 옮깁니다. (왼쪽에 자리가 없으면 커서 오른쪽)
;  - 다른 팝업(대화상자·알림 등)과 겹치면 왼쪽 아래로 자동 이동합니다(최대 3번).
;    그래도 겹치면 키패드 팝업을 강제로 닫고 안내 메시지를 잠깐 띄웁니다.
;    (겹친 팝업이 닫힐 때까지는 키패드 팝업을 다시 띄우지 않습니다)
;  - 팝업 가장자리를 끌면 크기 조절, 키 위를 끌면 위치 이동 (둘 다 자동 저장)
;  - 팝업을 눌러도 원래 프로그램의 포커스는 그대로 유지됩니다.
;  - Caps Lock + F2 : 표시 켜기/끄기   (트레이 아이콘 메뉴에서도 가능)
;  - 설정 창의 [대문자아니에요] 탭: 오토핫키 단축키(Caps Lock 단축키 + 이 프로그램)를
;    한눈에 보고 검색할 수 있습니다. (트레이 메뉴 "대문자아니에요 단축키 보기"로 바로 열기)
;    Caps Lock 단축키는 같은 폴더의 .ahk 파일에서 열 때마다 자동으로 읽어 오므로
;    단축키를 새로 만들거나 지워도 목록이 저절로 맞춰집니다.
;  - 설정 창의 [앱 단축키] 탭: MS·구글·한컴 프로그램의 단축키를 회사·프로그램별로 보고 검색.
;    목록에서 고른 단축키를 Caps Lock + 키 로 지정하면 그 프로그램에서 기본 단축키가 대신 입력됩니다.
;    (기본 단축키와 지정한 Caps Lock 단축키가 한 줄에 나란히 표시, 지정 내용은 대문자아니에요.ini [capsmap])
; =====================================================================
Persistent

; ---------- 설정 ----------
INI := A_ScriptDir "\대문자아니에요.ini"   ; 키패드 팝업 설정도 같은 파일 ([size] [pos] [apps] [opt])
NORMAL  := IniRead(INI, "opt", "keybg", "2B2B2B")     ; 평소 키 바탕색 (설정 › 모양 에서 바꿈)
ALPHA   := Integer(IniRead(INI, "opt", "alpha", 180))       ; 투명도 (0=투명 ~ 255=불투명)
PRESSED := IniRead(INI, "opt", "color", "1E90FF")           ; 눌렀을 때 키 색
POLL_MS := 150         ; 엑셀 선택 셀·활성 창 확인 주기(ms)
MAXLEN  := 18          ; 입력 기록 최대 글자 수
IDLE_MS := Integer(IniRead(INI, "opt", "idle", 5)) * 1000   ; 키패드를 이만큼(초) 안 누르면 팝업 자동 숨김 (ini [opt] idle=, 0 이면 안 숨김)
; 대상 창 오른쪽/아래쪽 끝에서 떨어질 거리 (마우스로 옮기면 자동 저장)
MARGIN_R := Integer(IniRead(INI, "pos", "right", 70))
MARGIN_B := Integer(IniRead(INI, "pos", "bottom", 45))

GW := Integer(IniRead(INI, "size", "w", 260))   ; 팝업 너비 (저장된 값)
GH := Integer(IniRead(INI, "size", "h", 325))   ; 팝업 높이

; 대상 프로그램 목록 (실행파일 이름, 대소문자 구분 없음)
targets := LoadTargets()

enabled := true
typed   := ""
newLine := false
shown   := false
lastKey := ""          ; 마지막으로 누른 키 (파란색 유지)
curCell := ""          ; 엑셀의 현재 선택 셀 (계속 추적)
XL_NOCOM := false      ; true = 엑셀에 연결이 안 돼 선택 셀을 알 수 없음
baseCell := ""         ; 팝업이 뜰 때의 선택 셀
targetHwnd := 0        ; 팝업을 띄운 대상 창
tdlg := 0              ; 대상 프로그램 선택 창
blockedBy := 0         ; 겹쳐서 강제 종료하게 만든 다른 팝업 창
MY_PID := DllCall("GetCurrentProcessId")
OVERLAP_MS  := 300     ; 겹침 확인 주기(ms)
MAX_MOVES   := 3       ; 겹칠 때 자동 이동 최대 횟수
CLOSE_MSG   := "현재 팝업과 해당 어플의 팝업이 겹쳐 강제 종료했습니다."
CoordMode("ToolTip", "Screen")
CoordMode("Caret", "Screen")
cellRect := ""         ; 엑셀 선택 셀의 화면 위치 [x1, y1, x2, y2]

; ---------- 팝업 창 ----------
; +Resize: 가장자리로 크기 조절 / E0x08000000: 클릭해도 원래 프로그램의 포커스를 빼앗지 않음
g := Gui("+AlwaysOnTop -Caption +ToolWindow +Resize +MinSize120x150 +E0x08000000")
g.BackColor := "000000"
g.MarginX := 0, g.MarginY := 0

disp := g.Add("Text", "x0 y0 w10 h10 Right +0x200 cFFFFFF Hidden", "")

; [id, 표시글자, 열, 행, 가로칸수, 세로칸수]
layout := [
    ["NumLock","Num",0,0,1,1], ["Div","/",1,0,1,1], ["Mult","*",2,0,1,1], ["Sub","-",3,0,1,1],
    ["7","7",0,1,1,1], ["8","8",1,1,1,1], ["9","9",2,1,1,1], ["Add","+",3,1,1,2],
    ["4","4",0,2,1,1], ["5","5",1,2,1,1], ["6","6",2,2,1,1],
    ["1","1",0,3,1,1], ["2","2",1,3,1,1], ["3","3",2,3,1,1], ["Enter","Enter",3,3,1,2],
    ["0","0",0,4,2,1], ["Dot",".",2,4,1,1]
]
keys := Map()
numBg := g.Add("Text", "x0 y0 w10 h10 +0x4000000 Background" NORMAL, "")   ; Num 칸 바탕 (글자는 아래쪽에, 위쪽은 ⚙ 자리)
KEY_TXT := IniRead(INI, "opt", "keytxt", "7CFC00")   ; 키패드 글자(숫자)색 (설정 › 모양 에서 바꿈)
for k in layout   ; +0x4000000(WS_CLIPSIBLINGS): 위에 겹친 ⚙ 버튼을 덮어 그리지 않음
    keys[k[1]] := g.Add("Text", "x0 y0 w10 h10 Center +0x200 +0x4000000 c" KEY_TXT " Background" NORMAL, k[2])
; ⚙ 설정 버튼 (Num 키 왼쪽 위 모서리) - SS_NOTIFY(0x100)로 클릭을 받음
gear := g.Add("Text", "x1 y0 w28 h28 Center +0x200 +0x100 Background" NORMAL " cBBBBBB", Chr(0x2699))
gear.OnEvent("Click", (*) => OpenSettings())

g.OnEvent("Size", OnResize)
DoLayout(GW, GH)

; 입력 기록에 쓸 글자
chars := Map("0","0","1","1","2","2","3","3","4","4","5","5","6","6","7","7","8","8","9","9"
           , "Div","/", "Mult","*", "Sub","-", "Add","+", "Dot",".", "Enter","⏎")

; 실제 키 이름 → 화면 키 id (NumLock 꺼짐 상태의 키 이름도 포함)
hkmap := Map(
    "Numpad0","0", "Numpad1","1", "Numpad2","2", "Numpad3","3", "Numpad4","4",
    "Numpad5","5", "Numpad6","6", "Numpad7","7", "Numpad8","8", "Numpad9","9",
    "NumpadIns","0", "NumpadEnd","1", "NumpadDown","2", "NumpadPgDn","3", "NumpadLeft","4",
    "NumpadClear","5", "NumpadRight","6", "NumpadHome","7", "NumpadUp","8", "NumpadPgUp","9",
    "NumpadDot","Dot", "NumpadDel","Dot",
    "NumpadDiv","Div", "NumpadMult","Mult", "NumpadSub","Sub", "NumpadAdd","Add",
    "NumpadEnter","Enter", "NumLock","NumLock"
)
; NumLock이 꺼진 상태에서 커서를 옮기는 키패드 키 (엑셀 외 프로그램에서 팝업 숨김)
navPad := Map("NumpadIns",0, "NumpadEnd",1, "NumpadDown",1, "NumpadPgDn",1, "NumpadLeft",1,
              "NumpadRight",1, "NumpadHome",1, "NumpadUp",1, "NumpadPgUp",1)

; ---------- 단축키 등록 (대상 프로그램이 활성일 때만, 키 입력은 그대로 전달) ----------
HotIf((*) => enabled && IsTargetActive())
for hk, id in hkmap {
    Hotkey("~*" hk, Press.Bind(id, hk))
    Hotkey("~*" hk " Up", Release.Bind(id, hk))
}
HotIf()

; 모든 대상 프로그램(엑셀 포함): 커서를 옮기는 키 때 팝업 숨김 (엑셀은 선택 셀 감시와 함께 이중으로)
HotIf((*) => shown && IsTargetActive())
for hk in ["Enter", "Tab", "Up", "Down", "Left", "Right", "PgUp", "PgDn", "Home", "End"]
    Hotkey("~*" hk " Up", (*) => HidePad())
HotIf()
; 엑셀 외 대상 프로그램(또는 엑셀 연결 안 됨): 마우스 클릭 때 팝업 숨김
HotIf((*) => shown && (!IsExcelActive() || XL_NOCOM) && IsTargetActive())
Hotkey("~*LButton", ClickHide)
HotIf()

; 설정 창 [앱/웹 단축키] 탭에서 Delete 키 = [체크한 단축키 삭제] 버튼과 같은 동작
;  (글을 쓰는 입력 칸에 커서가 있을 때는 원래대로 글자 지우기)
SettingsDelKey(wParam, lParam, msg, hwnd) {
    global SETDEL, SET_HKCOPY
    if (wParam = 0x43 && GetKeyState("Ctrl") && IsSet(SET_HKCOPY) && IsObject(SET_HKCOPY) && hwnd = SET_HKCOPY.hwnd) {   ; 대문자아니에요 목록에서 Ctrl+C
        SetTimer(SET_HKCOPY.copy, -10)
        return 0
    }
    if (wParam != 0x2E || !SETDEL.hwnd)
        return
    try {
        if (DllCall("GetAncestor", "ptr", hwnd, "uint", 2, "ptr") != SETDEL.hwnd)
            return
        if (WinGetClass(hwnd) = "Edit" && !(WinGetStyle(hwnd) & 0x800))   ; ES_READONLY 가 아닌 입력 칸
            return
        if (SETDEL.tabs.Value != 3)
            return
    } catch
        return
    SetTimer(SETDEL.del3, -10)
    return 0
}

; ───────── Caps Lock + F4 : 열린 창 모두 닫기 ─────────
;   맨 앞 창부터 하나씩 닫음(창의 X 와 같음). 닫는 중에 팝업(저장할지 묻는 창 등)이 뜨거나 3초 안에 안 닫히면 그 자리에서 멈춤
;   팝업에는 대신 답하지 않음 - 사용자가 직접 고른 뒤 다시 Caps Lock + F4
;   닫지 않는 창: 작업 표시줄·바탕화면, 이 앱(대문자아니에요) 창
;   모든 창을 닫으면 마지막에 Win+X, U, U = 시스템 종료 (멈췄을 때는 종료하지 않음)
;   Caps Lock + F4 F4 (빠르게 두 번) = 같은 순서로 닫은 뒤 Win+X, U, R = 다시 시작 (2026-12-21)
CloseAllWindows(restart := false) {
    targets := []
    for id in WinGetList()
        if CawClosable(id)
            targets.Push(id)
    closed := 0
    for id in targets {
        if !WinExist("ahk_id " id)
            continue
        before := CawVisibleSet()
        title := ""
        try title := WinGetTitle(id)
        try WinClose("ahk_id " id)                                         ; 닫기 요청만 보냄 (강제 종료 아님)
        popup := 0, gone := false
        Loop 30 {                                                          ; 최대 3초
            Sleep 100
            for nid in WinGetList() {                                      ; 새로 뜬 창 = 팝업
                if before.Has(nid)
                    continue
                try {
                    if DllCall("IsWindowVisible", "ptr", nid) && (WinGetTitle(nid) != "" || WinGetClass(nid) = "#32770") {
                        popup := nid
                        break
                    }
                }
            }
            if popup
                break
            if !WinExist("ahk_id " id) {
                gone := true
                break
            }
        }
        if (popup || !gone) {                                              ; 팝업에는 대신 답하지 않고 앞으로 띄운 채 멈춤
            try WinActivate("ahk_id " (popup ? popup : id))
            TrayTip("모든 창 닫기 멈춤", (popup ? "팝업이 떠서 멈췄습니다: " : "창이 닫히지 않아 멈췄습니다: ") title
                "`n닫은 창 " closed "개. 팝업을 처리한 뒤 다시 Caps Lock + F4" (restart ? " F4" : ""), 2)
            return
        }
        closed++
    }
    ; 모든 창을 닫았을 때만 마지막에 Win+X, U, U (시스템 종료) / F4 F4 는 Win+X, U, R (다시 시작). 팝업·안 닫힌 창으로 멈췄으면 위에서 이미 끝남
    Sleep 500
    Send "#x"
    Sleep 600
    Send "u"
    Sleep 400
    Send restart ? "r" : "u"
}

; Caps Lock + F4 한 번 → 모든 창 닫고 시스템 종료 / 0.9초 안에 F4 를 한 번 더 → 모든 창 닫고 다시 시작
CapsF4Press() {
    global f4PressCount
    f4PressCount += 1
    SetTimer CapsF4_Decide, -900   ; 두 번째 F4 를 0.9초 기다림 (F4 는 손이 멀어 0.4초로는 두 번이 한 번으로 잡힘 - 2026-12-21 0.9초)
    ; 세 번 연속 금지: 누를 때마다 기다림을 다시 시작해 몇 번 눌렀는지 센 뒤 결정 (세 번 이상이면 아무것도 안 함, 2026-12-21)
    KeyWait "F4"   ; 누르고 있을 때 자동 반복을 두 번 누름으로 착각하지 않도록
}

CapsF4_Decide() {
    global f4PressCount
    SetTimer CapsF4_Decide, 0
    count := f4PressCount
    f4PressCount := 0
    if !(count := CapsDblPick("f4", count))        ; [삭제]로 끈 쪽(한 번/두 번)은 동작 안 함
        return
    CloseAllWindows(count >= 2)
}

CawVisibleSet() {
    m := Map()
    for id in WinGetList() {
        try {
            if DllCall("IsWindowVisible", "ptr", id)
                m[id] := 1
        }
    }
    return m
}

; Caps Lock + F4 로 닫을 창인지: 보이는 창 + 제목 있음 + 도구 창·딸린 창·숨은 스토어 앱 창이 아님 + 작업 표시줄·이 앱이 아님
CawClosable(id) {
    static skipCls := Map("Shell_TrayWnd", 1, "Shell_SecondaryTrayWnd", 1, "Progman", 1, "WorkerW", 1, "Windows.UI.Core.CoreWindow", 1, "AutoHotkeyGUI", 1, "AutoHotkey", 1)
    static skipExe := Map("autohotkey.exe", 1, "autohotkey64.exe", 1, "autohotkey32.exe", 1, "autohotkeyux.exe", 1, "shellexperiencehost.exe", 1, "searchhost.exe", 1, "startmenuexperiencehost.exe", 1, "textinputhost.exe", 1, "lockapp.exe", 1)
    try {
        if !DllCall("IsWindowVisible", "ptr", id)
            return false
        if (WinGetTitle(id) = "")
            return false
        if skipCls.Has(WinGetClass(id)) || skipExe.Has(StrLower(WinGetProcessName(id)))
            return false
        if (WinGetExStyle(id) & 0x80)                                      ; WS_EX_TOOLWINDOW (작은 도구 창)
            return false
        if DllCall("GetWindow", "ptr", id, "uint", 4, "ptr")               ; 다른 창에 딸린 창(대화 상자 등)은 따로 닫지 않음
            return false
        cloaked := 0
        DllCall("dwmapi\DwmGetWindowAttribute", "ptr", id, "uint", 14, "int*", &cloaked, "uint", 4)   ; 숨겨진 스토어 앱 창
        return !cloaked
    }
    return false
}

; 단축키는 모두 Caps Lock 조합만 사용
#HotIf CapsComboOK() && !CapsOff(A_ThisHotkey)
CapsLock & F1::OpenSettings()
CapsLock & F2::TogglePad()
CapsLock & F3::ToggleActiveApp()
CapsLock & F4::CapsF4Press()
#HotIf

A_TrayMenu.Add()
A_TrayMenu.Add("키패드 표시 켜기/끄기 (Caps Lock + F2)", (*) => TogglePad())
A_TrayMenu.Add("설정... (Caps Lock + F1)", (*) => OpenSettings())
A_TrayMenu.Add("대문자아니에요 단축키 보기", (*) => OpenSettings(2))
A_TrayMenu.Add("앱/웹 단축키", (*) => OpenSettings(3))
A_TrayMenu.Add("팝업 크기·위치 초기화", (*) => ResetSize())
A_TrayMenu.Default := "설정... (Caps Lock + F1)"
UpdateTip()

; ---------- MS·구글·한컴 앱 단축키 (설정 › [앱 단축키] 탭) ----------
; 형식: 회사|프로그램|분류|기본 단축키|기능   (줄을 더하거나 고치면 목록에 바로 반영)
PROG_TEXT := "
(
MS|Windows|창·화면|Win|시작 메뉴 열기
MS|Windows|창·화면|Win + D|바탕 화면 보기 / 되돌리기
MS|Windows|창·화면|Win + M|모든 창 최소화
MS|Windows|창·화면|Win + Shift + ←|창을 왼쪽 모니터로 옮기기
MS|Windows|창·화면|Win + Shift + →|창을 오른쪽 모니터로 옮기기
MS|Windows|창·화면|Alt + Tab|열린 창 전환
MS|Windows|창·화면|Win + Tab|작업 보기 (모든 창·가상 데스크톱)
MS|Windows|창·화면|Win + Ctrl + D|새 가상 데스크톱 만들기
MS|Windows|창·화면|Win + Ctrl + ←|왼쪽 가상 데스크톱으로 전환
MS|Windows|창·화면|Win + Ctrl + →|오른쪽 가상 데스크톱으로 전환
MS|Windows|창·화면|Win + Ctrl + F4|현재 가상 데스크톱 닫기
MS|Windows|창·화면|Alt + F4|현재 창(프로그램) 닫기
MS|Windows|창·화면|Win + P|디스플레이(프로젝터) 모드 전환
MS|Windows|창·화면|Win + +|돋보기 확대
MS|Windows|창·화면|Win + -|돋보기 축소
MS|Windows|도구|Win + E|파일 탐색기 열기
MS|Windows|도구|Win + R|실행 창 열기
MS|Windows|도구|Win + I|설정 열기
MS|Windows|도구|Win + S|검색
MS|Windows|도구|Win + X|빠른 링크 메뉴 (장치 관리자·터미널 등)
MS|Windows|도구|Win + A|빠른 설정 (Wi-Fi·소리 등)
MS|Windows|도구|Win + N|알림 센터
MS|Windows|도구|Win + V|클립보드 기록
MS|Windows|도구|Win + .|이모지·특수문자
MS|Windows|도구|Win + H|음성 입력
MS|Windows|도구|Win + L|PC 잠금
MS|Windows|도구|Ctrl + Shift + Esc|작업 관리자
MS|Windows|도구|Ctrl + Alt + Delete|보안 화면 (잠금·로그아웃·작업 관리자)
MS|Windows|캡처|Win + Shift + S|화면 영역 캡처 (캡처 도구)
MS|Windows|캡처|PrtScn|화면 전체 캡처 (설정에 따라 캡처 도구)
MS|Windows|캡처|Win + PrtScn|화면 전체를 사진\스크린샷 폴더에 저장
MS|Windows|캡처|Alt + PrtScn|현재 창만 캡처
MS|Windows|파일 탐색기|F2|이름 바꾸기
MS|Windows|파일 탐색기|Ctrl + Shift + N|새 폴더
MS|Windows|파일 탐색기|Alt + Enter|속성
MS|Windows|파일 탐색기|Shift + Delete|휴지통을 거치지 않고 삭제
MS|Windows|파일 탐색기|Alt + ↑|상위 폴더로
MS|Windows|파일 탐색기|Alt + ←|뒤로
MS|Windows|파일 탐색기|Alt + →|앞으로
MS|Windows|파일 탐색기|Ctrl + L|주소 표시줄로 이동
MS|Windows|파일 탐색기|Alt + D|주소 표시줄로 이동
MS|Windows|파일 탐색기|Ctrl + E|검색 상자로 이동
MS|Windows|파일 탐색기|Ctrl + F|검색 상자로 이동
MS|Windows|파일 탐색기|Ctrl + W|탐색기 창 닫기
MS|Windows|파일 탐색기|Shift + F10|오른쪽 클릭 메뉴
MS|Windows|공통 편집|Ctrl + C|복사
MS|Windows|공통 편집|Ctrl + X|잘라내기
MS|Windows|공통 편집|Ctrl + V|붙여넣기
MS|Windows|공통 편집|Ctrl + Z|실행 취소
MS|Windows|공통 편집|Ctrl + Y|다시 실행
MS|Windows|공통 편집|Ctrl + A|모두 선택
MS|Excel|파일|Ctrl + N|새 통합 문서
MS|Excel|파일|Ctrl + O|열기
MS|Excel|파일|Ctrl + S|저장
MS|Excel|파일|F12|다른 이름으로 저장
MS|Excel|파일|Ctrl + P|인쇄
MS|Excel|파일|Ctrl + W|통합 문서 닫기
MS|Excel|편집|Ctrl + Z|실행 취소
MS|Excel|편집|Ctrl + Y|다시 실행
MS|Excel|편집|F4|마지막 작업 반복 (수식 편집 중에는 $ 참조 전환)
MS|Excel|편집|F2|셀 편집
MS|Excel|편집|Ctrl + Enter|선택한 모든 셀에 같은 값 입력
MS|Excel|편집|Ctrl + D|위 셀 내용으로 아래 채우기
MS|Excel|편집|Ctrl + R|왼쪽 셀 내용으로 오른쪽 채우기
MS|Excel|편집|Ctrl + E|빠른 채우기
MS|Excel|편집|Ctrl + Alt + V|선택하여 붙여넣기
MS|Excel|편집|Ctrl + ;|오늘 날짜 입력
MS|Excel|편집|Ctrl + Shift + ;|현재 시간 입력
MS|Excel|편집|Ctrl + F|찾기
MS|Excel|편집|Ctrl + H|바꾸기
MS|Excel|편집|Ctrl + G|이동
MS|Excel|편집|F5|이동
MS|Excel|편집|Ctrl + K|하이퍼링크
MS|Excel|편집|Shift + F2|메모(노트) 넣기·편집
MS|Excel|이동·선택|Ctrl + Home|A1 셀로 이동
MS|Excel|이동·선택|Ctrl + End|마지막 사용 셀로 이동
MS|Excel|이동·선택|Ctrl + Space|열 전체 선택
MS|Excel|이동·선택|Shift + Space|행 전체 선택
MS|Excel|이동·선택|Ctrl + A|현재 영역(두 번: 시트 전체) 선택
MS|Excel|이동·선택|Ctrl + PgUp|이전 시트
MS|Excel|이동·선택|Ctrl + PgDn|다음 시트
MS|Excel|이동·선택|Ctrl + [|수식이 참조하는 셀로 이동
MS|Excel|행·열·시트|Ctrl + Shift + +|셀·행·열 삽입
MS|Excel|행·열·시트|Ctrl + -|셀·행·열 삭제
MS|Excel|행·열·시트|Ctrl + 9|행 숨기기
MS|Excel|행·열·시트|Ctrl + 0|열 숨기기
MS|Excel|행·열·시트|Ctrl + Shift + 9|행 숨기기 취소
MS|Excel|행·열·시트|Shift + F11|새 워크시트
MS|Excel|서식|Ctrl + 1|셀 서식
MS|Excel|서식|Ctrl + B|굵게
MS|Excel|서식|Ctrl + I|기울임
MS|Excel|서식|Ctrl + U|밑줄
MS|Excel|서식|Ctrl + 5|취소선
MS|Excel|서식|Ctrl + Shift + 1|숫자 서식 (#,##0.00)
MS|Excel|서식|Ctrl + Shift + 3|날짜 서식
MS|Excel|서식|Ctrl + Shift + 4|통화 서식
MS|Excel|서식|Ctrl + Shift + 5|백분율 서식
MS|Excel|서식|Ctrl + Shift + 7|바깥쪽 테두리
MS|Excel|서식|Ctrl + Shift + -|테두리 없애기
MS|Excel|수식·데이터|Shift + F3|함수 삽입
MS|Excel|수식·데이터|F9|모두 계산
MS|Excel|수식·데이터|Ctrl + ``|수식 보기 / 값 보기 전환
MS|Excel|수식·데이터|Ctrl + Shift + U|수식 입력줄 펼치기 / 접기
MS|Excel|수식·데이터|Ctrl + F3|이름 관리자
MS|Excel|수식·데이터|Ctrl + T|표 만들기
MS|Excel|수식·데이터|Ctrl + Shift + L|필터 켜기 / 끄기
MS|Excel|수식·데이터|F11|차트 시트 만들기
MS|Excel|보기|Ctrl + F1|리본 메뉴 접기 / 펼치기
MS|Word|파일|Ctrl + N|새 문서
MS|Word|파일|Ctrl + O|열기
MS|Word|파일|Ctrl + S|저장
MS|Word|파일|F12|다른 이름으로 저장
MS|Word|파일|Ctrl + P|인쇄
MS|Word|파일|Ctrl + W|문서 닫기
MS|Word|편집|Ctrl + Z|실행 취소
MS|Word|편집|Ctrl + Y|다시 실행
MS|Word|편집|F4|마지막 작업 반복
MS|Word|편집|Ctrl + F|탐색 창 (찾기)
MS|Word|편집|Ctrl + H|바꾸기
MS|Word|편집|Ctrl + G|이동
MS|Word|편집|Ctrl + K|하이퍼링크
MS|Word|편집|Shift + F3|대소문자 바꾸기
MS|Word|편집|F7|맞춤법 검사
MS|Word|편집|Ctrl + Alt + M|메모 넣기
MS|Word|편집|Ctrl + Shift + E|변경 내용 추적 켜기 / 끄기
MS|Word|편집|Alt + Shift + D|오늘 날짜 넣기
MS|Word|편집|Alt + Shift + T|현재 시간 넣기
MS|Word|글자 서식|Ctrl + B|굵게
MS|Word|글자 서식|Ctrl + I|기울임
MS|Word|글자 서식|Ctrl + U|밑줄
MS|Word|글자 서식|Ctrl + D|글꼴 대화상자
MS|Word|글자 서식|Ctrl + ]|글자 크기 1pt 크게
MS|Word|글자 서식|Ctrl + [|글자 크기 1pt 작게
MS|Word|글자 서식|Ctrl + Shift + >|글자 크기 한 단계 크게
MS|Word|글자 서식|Ctrl + Shift + <|글자 크기 한 단계 작게
MS|Word|글자 서식|Ctrl + Space|글자 서식 지우기
MS|Word|글자 서식|Ctrl + Shift + C|서식 복사
MS|Word|글자 서식|Ctrl + Shift + V|서식 붙여넣기
MS|Word|글자 서식|Ctrl + =|아래 첨자
MS|Word|글자 서식|Ctrl + Shift + =|위 첨자
MS|Word|문단 서식|Ctrl + L|왼쪽 맞춤
MS|Word|문단 서식|Ctrl + E|가운데 맞춤
MS|Word|문단 서식|Ctrl + R|오른쪽 맞춤
MS|Word|문단 서식|Ctrl + J|양쪽 맞춤
MS|Word|문단 서식|Ctrl + 1|줄 간격 1줄
MS|Word|문단 서식|Ctrl + 2|줄 간격 2줄
MS|Word|문단 서식|Ctrl + 5|줄 간격 1.5줄
MS|Word|문단 서식|Ctrl + M|들여쓰기
MS|Word|문단 서식|Ctrl + Shift + M|들여쓰기 줄이기
MS|Word|문단 서식|Ctrl + T|내어쓰기
MS|Word|문단 서식|Ctrl + Alt + 1|제목 1 스타일
MS|Word|문단 서식|Ctrl + Alt + 2|제목 2 스타일
MS|Word|문단 서식|Ctrl + Alt + 3|제목 3 스타일
MS|Word|문단 서식|Ctrl + Shift + N|표준 스타일
MS|Word|문단 서식|Ctrl + Shift + 8|편집 기호 표시 / 숨기기
MS|Word|나누기|Ctrl + Enter|페이지 나누기
MS|Word|나누기|Ctrl + Shift + Enter|단 나누기
MS|Word|나누기|Shift + Enter|줄 바꿈 (같은 문단)
MS|PowerPoint|슬라이드|Ctrl + M|새 슬라이드
MS|PowerPoint|슬라이드|Ctrl + D|선택 항목·슬라이드 복제
MS|PowerPoint|개체|Ctrl + G|그룹
MS|PowerPoint|개체|Ctrl + Shift + G|그룹 해제
MS|PowerPoint|개체|Ctrl + Shift + C|서식 복사
MS|PowerPoint|개체|Ctrl + Shift + V|서식 붙여넣기
MS|PowerPoint|개체|Shift + Drag|비율 유지하며 크기 조절 / 수평·수직 이동
MS|PowerPoint|개체|Ctrl + Drag|개체 복사
MS|PowerPoint|텍스트|Ctrl + ]|글자 크게
MS|PowerPoint|텍스트|Ctrl + [|글자 작게
MS|PowerPoint|텍스트|Alt + Shift + ←|목록 수준 올리기
MS|PowerPoint|텍스트|Alt + Shift + →|목록 수준 내리기
MS|PowerPoint|텍스트|Ctrl + L|왼쪽 맞춤
MS|PowerPoint|텍스트|Ctrl + E|가운데 맞춤
MS|PowerPoint|텍스트|Ctrl + R|오른쪽 맞춤
MS|PowerPoint|쇼|F5|처음부터 슬라이드 쇼
MS|PowerPoint|쇼|Shift + F5|현재 슬라이드부터 쇼
MS|PowerPoint|쇼|Alt + F5|발표자 보기로 시작
MS|PowerPoint|쇼|0~9, Enter|쇼 중 해당 번호 슬라이드로 이동
MS|PowerPoint|쇼|B|쇼 중 검은 화면
MS|PowerPoint|쇼|W|쇼 중 흰 화면
MS|PowerPoint|쇼|Esc|쇼 끝내기
MS|Outlook|메일|Ctrl + Shift + M|새 메일
MS|Outlook|메일|Ctrl + R|회신
MS|Outlook|메일|Ctrl + Shift + R|전체 회신
MS|Outlook|메일|Ctrl + F|전달
MS|Outlook|메일|Alt + S|보내기
MS|Outlook|메일|Ctrl + Enter|보내기
MS|Outlook|메일|Ctrl + Q|읽음으로 표시
MS|Outlook|메일|Ctrl + U|읽지 않음으로 표시
MS|Outlook|메일|Ctrl + Shift + V|폴더로 이동
MS|Outlook|메일|Ctrl + K|받는 사람 이름 확인
MS|Outlook|메일|Ctrl + E|검색
MS|Outlook|이동|Ctrl + 1|메일
MS|Outlook|이동|Ctrl + 2|일정
MS|Outlook|이동|Ctrl + 3|연락처
MS|Outlook|이동|Ctrl + 4|작업
MS|Outlook|일정|Ctrl + Shift + A|새 약속
MS|Outlook|일정|Ctrl + Shift + Q|새 모임 요청
MS|메모장|파일|Ctrl + N|새 탭
MS|메모장|파일|Ctrl + Shift + N|새 창
MS|메모장|파일|Ctrl + O|열기
MS|메모장|파일|Ctrl + S|저장
MS|메모장|파일|Ctrl + Shift + S|다른 이름으로 저장
MS|메모장|파일|Ctrl + Alt + S|모두 저장
MS|메모장|파일|Ctrl + P|인쇄
MS|메모장|파일|Ctrl + W|탭 닫기
MS|메모장|파일|Ctrl + Shift + W|창 닫기
MS|메모장|편집|Ctrl + Z|실행 취소
MS|메모장|편집|Ctrl + Y|다시 실행
MS|메모장|편집|Ctrl + X|잘라내기
MS|메모장|편집|Ctrl + C|복사
MS|메모장|편집|Ctrl + V|붙여넣기
MS|메모장|편집|Ctrl + A|모두 선택
MS|메모장|편집|Ctrl + Backspace|앞 단어 지우기
MS|메모장|편집|F5|시간/날짜 넣기
MS|메모장|찾기|Ctrl + F|찾기
MS|메모장|찾기|F3|다음 찾기
MS|메모장|찾기|Shift + F3|이전 찾기
MS|메모장|찾기|Ctrl + H|바꾸기
MS|메모장|찾기|Ctrl + G|줄 번호로 이동
MS|메모장|서식|Ctrl + B|굵게 (서식 사용 시)
MS|메모장|서식|Ctrl + I|기울임꼴 (서식 사용 시)
MS|메모장|서식|Ctrl + K|링크 넣기 (서식 사용 시)
MS|메모장|보기|Ctrl + +|확대
MS|메모장|보기|Ctrl + -|축소
MS|메모장|보기|Ctrl + 0|기본 크기로 되돌리기
MS|메모장|탭|Ctrl + Tab|다음 탭
MS|메모장|탭|Ctrl + Shift + Tab|이전 탭
MS|메모장|탭|Ctrl + 1|1번 탭으로 이동
MS|메모장|탭|Ctrl + 2|2번 탭으로 이동
MS|메모장|탭|Ctrl + 3|3번 탭으로 이동
MS|메모장|탭|Ctrl + 4|4번 탭으로 이동
MS|메모장|탭|Ctrl + 5|5번 탭으로 이동
MS|메모장|탭|Ctrl + 6|6번 탭으로 이동
MS|메모장|탭|Ctrl + 7|7번 탭으로 이동
MS|메모장|탭|Ctrl + 8|8번 탭으로 이동
MS|메모장|탭|Ctrl + 9|마지막 탭으로 이동
구글|Chrome|탭·창|Ctrl + T|새 탭
구글|Chrome|탭·창|Ctrl + N|새 창
구글|Chrome|탭·창|Ctrl + Shift + N|시크릿 창
구글|Chrome|탭·창|Ctrl + W|탭 닫기
구글|Chrome|탭·창|Ctrl + Shift + T|닫은 탭 다시 열기
구글|Chrome|탭·창|Ctrl + Tab|다음 탭
구글|Chrome|탭·창|Ctrl + Shift + Tab|이전 탭
구글|Chrome|탭·창|Ctrl + 1|1번째 탭으로
구글|Chrome|탭·창|Ctrl + 2|2번째 탭으로
구글|Chrome|탭·창|Ctrl + 3|3번째 탭으로
구글|Chrome|탭·창|Ctrl + 4|4번째 탭으로
구글|Chrome|탭·창|Ctrl + 5|5번째 탭으로
구글|Chrome|탭·창|Ctrl + 6|6번째 탭으로
구글|Chrome|탭·창|Ctrl + 7|7번째 탭으로
구글|Chrome|탭·창|Ctrl + 8|8번째 탭으로
구글|Chrome|탭·창|Ctrl + 9|마지막 탭으로
구글|Chrome|탭·창|Ctrl + Shift + M|프로필 전환
구글|Chrome|탭·창|Shift + Esc|Chrome 작업 관리자
구글|Chrome|탐색|Ctrl + L|주소창으로 이동
구글|Chrome|탐색|Alt + D|주소창으로 이동
구글|Chrome|탐색|F6|주소창으로 이동
구글|Chrome|탐색|Alt + ←|뒤로
구글|Chrome|탐색|Alt + →|앞으로
구글|Chrome|탐색|F5|새로고침
구글|Chrome|탐색|Ctrl + R|새로고침
구글|Chrome|탐색|Ctrl + Shift + R|캐시 무시하고 새로고침
구글|Chrome|탐색|Ctrl + F5|캐시 무시하고 새로고침
구글|Chrome|탐색|Alt + Home|홈페이지
구글|Chrome|페이지|Ctrl + F|페이지에서 찾기
구글|Chrome|페이지|Ctrl + P|인쇄
구글|Chrome|페이지|Ctrl + S|페이지 저장
구글|Chrome|페이지|Ctrl + +|확대
구글|Chrome|페이지|Ctrl + -|축소
구글|Chrome|페이지|Ctrl + 0|원래 크기
구글|Chrome|페이지|F11|전체 화면
구글|Chrome|페이지|Ctrl + U|페이지 소스 보기
구글|Chrome|페이지|F12|개발자 도구
구글|Chrome|북마크·기록|Ctrl + D|북마크 추가
구글|Chrome|북마크·기록|Ctrl + Shift + B|북마크바 보이기 / 숨기기
구글|Chrome|북마크·기록|Ctrl + Shift + O|북마크 관리자
구글|Chrome|북마크·기록|Ctrl + H|방문 기록
구글|Chrome|북마크·기록|Ctrl + J|다운로드
구글|Chrome|북마크·기록|Ctrl + Shift + Delete|인터넷 사용 기록 삭제
구글|Google 스프레드시트|도움말|Ctrl + /|단축키 목록 보기
구글|Google 스프레드시트|편집|Ctrl + Shift + V|값만 붙여넣기
구글|Google 스프레드시트|편집|Ctrl + D|아래로 채우기
구글|Google 스프레드시트|편집|Ctrl + R|오른쪽으로 채우기
구글|Google 스프레드시트|편집|Ctrl + ;|오늘 날짜
구글|Google 스프레드시트|편집|Ctrl + Shift + ;|현재 시간
구글|Google 스프레드시트|편집|Alt + Enter|셀 안에서 줄 바꿈
구글|Google 스프레드시트|편집|Ctrl + Enter|셀 안에서 줄 바꿈
구글|Google 스프레드시트|편집|Ctrl + K|링크 넣기
구글|Google 스프레드시트|편집|Ctrl + Alt + M|댓글 넣기
구글|Google 스프레드시트|행·열|Ctrl + Alt + =|행·열 삽입 메뉴
구글|Google 스프레드시트|행·열|Ctrl + Alt + -|행·열 삭제 메뉴
구글|Google 스프레드시트|이동·선택|Ctrl + Space|열 선택
구글|Google 스프레드시트|이동·선택|Shift + Space|행 선택
구글|Google 스프레드시트|이동·선택|Ctrl + Shift + PgDn|다음 시트
구글|Google 스프레드시트|이동·선택|Ctrl + Shift + PgUp|이전 시트
구글|Google 스프레드시트|이동·선택|Shift + F11|새 시트
구글|Google 스프레드시트|서식|Ctrl + B|굵게
구글|Google 스프레드시트|서식|Ctrl + I|기울임
구글|Google 스프레드시트|서식|Ctrl + U|밑줄
구글|Google 스프레드시트|서식|Alt + Shift + 5|취소선
구글|Google 스프레드시트|서식|Ctrl + Shift + E|가운데 맞춤
구글|Google 스프레드시트|서식|Ctrl + Shift + L|왼쪽 맞춤
구글|Google 스프레드시트|서식|Ctrl + Shift + R|오른쪽 맞춤
구글|Google 스프레드시트|서식|Ctrl + Shift + 1|숫자 서식
구글|Google 스프레드시트|서식|Ctrl + Shift + 5|백분율 서식
구글|Google 스프레드시트|서식|Ctrl + Shift + 7|바깥쪽 테두리
구글|Google 스프레드시트|서식|Ctrl + \|서식 지우기
구글|Google 문서|도움말|Ctrl + /|단축키 목록 보기
구글|Google 문서|서식|Ctrl + Alt + 1|제목 1
구글|Google 문서|서식|Ctrl + Alt + 2|제목 2
구글|Google 문서|서식|Ctrl + Alt + 3|제목 3
구글|Google 문서|서식|Ctrl + Alt + 4|제목 4
구글|Google 문서|서식|Ctrl + Alt + 5|제목 5
구글|Google 문서|서식|Ctrl + Alt + 6|제목 6
구글|Google 문서|서식|Ctrl + Alt + 0|일반 텍스트
구글|Google 문서|서식|Ctrl + Shift + 7|번호 목록
구글|Google 문서|서식|Ctrl + Shift + 8|글머리 기호 목록
구글|Google 문서|서식|Ctrl + Alt + C|서식 복사
구글|Google 문서|서식|Ctrl + Alt + V|서식 붙여넣기
구글|Google 문서|서식|Ctrl + \|서식 지우기
구글|Google 문서|편집|Ctrl + Shift + V|서식 없이 붙여넣기
구글|Google 문서|편집|Ctrl + Enter|페이지 나누기
구글|Google 문서|편집|Ctrl + K|링크 넣기
구글|Google 문서|편집|Ctrl + Alt + M|댓글 넣기
구글|Google 문서|도구|Ctrl + Shift + C|단어 수
구글|Google 문서|도구|Ctrl + Alt + X|맞춤법 검사
구글|Google 문서|도구|Ctrl + Shift + S|음성 입력
구글|Gmail|안내|설정 > 단축키 사용|아래 한 글자 단축키는 이 설정을 켜야 동작
구글|Gmail|안내|Shift + ?|단축키 목록 보기
구글|Gmail|작성|c|새 메일 작성
구글|Gmail|작성|r|답장
구글|Gmail|작성|a|전체답장
구글|Gmail|작성|f|전달
구글|Gmail|작성|Ctrl + Enter|보내기
구글|Gmail|정리|e|보관처리
구글|Gmail|정리|#|삭제
구글|Gmail|정리|s|별표 표시 / 해제
구글|Gmail|정리|x|대화 선택
구글|Gmail|정리|Shift + i|읽음으로 표시
구글|Gmail|정리|Shift + u|읽지 않음으로 표시
구글|Gmail|정리|z|마지막 작업 취소
구글|Gmail|이동|/|검색창으로
구글|Gmail|이동|j|다음 대화
구글|Gmail|이동|k|이전 대화
구글|Gmail|이동|G, I|받은편지함으로
구글|Gmail|이동|G, S|별표 편지함으로
한컴|세종대왕|안내|Ctrl + N, T 형식|Ctrl+N을 눌렀다 뗀 뒤 T를 누르는 겹글쇠 단축키
한컴|세종대왕|파일|Alt + N|새 문서
한컴|세종대왕|파일|Ctrl + Alt + T|새 탭
한컴|세종대왕|파일|Ctrl + Alt + N|문서마당
한컴|세종대왕|파일|Alt + O|불러오기
한컴|세종대왕|파일|Alt + F3|최근 작업 문서
한컴|세종대왕|파일|Alt + S|저장하기
한컴|세종대왕|파일|Ctrl + S|저장하기
한컴|세종대왕|파일|Alt + V|다른 이름으로 저장
한컴|세종대왕|파일|Alt + P|인쇄
한컴|세종대왕|파일|Alt + X|끝 (한글 종료)
한컴|세종대왕|편집|Ctrl + Z|되돌리기
한컴|세종대왕|편집|Ctrl + Shift + Z|다시 실행
한컴|세종대왕|편집|Ctrl + C|복사
한컴|세종대왕|편집|Ctrl + X|오려 두기
한컴|세종대왕|편집|Ctrl + V|붙이기
한컴|세종대왕|편집|Ctrl + Alt + V|골라 붙이기
한컴|세종대왕|편집|Alt + C|모양 복사
한컴|세종대왕|편집|Ctrl + F|찾기
한컴|세종대왕|편집|Ctrl + Q, F|찾기
한컴|세종대왕|편집|Ctrl + H|찾아 바꾸기
한컴|세종대왕|편집|Ctrl + F2|찾아 바꾸기
한컴|세종대왕|편집|Alt + G|찾아가기
한컴|세종대왕|편집|F3|블록 설정
한컴|세종대왕|지우기|Ctrl + T|한 단어 지우기
한컴|세종대왕|지우기|Ctrl + Delete|한 단어 지우기
한컴|세종대왕|지우기|Ctrl + BackSpace|앞 단어 지우기
한컴|세종대왕|지우기|Ctrl + Y|한 줄 지우기
한컴|세종대왕|지우기|Alt + Y|커서 뒤 줄 끝까지 지우기
한컴|세종대왕|이동|Ctrl + PgUp|문서 처음으로
한컴|세종대왕|이동|Ctrl + PgDn|문서 끝으로
한컴|세종대왕|보기|Ctrl + G, T|문단 부호 보이기 / 숨기기
한컴|세종대왕|보기|Ctrl + G, C|조판 부호 보이기 / 숨기기
한컴|세종대왕|보기|Ctrl + G, L|쪽 윤곽
한컴|세종대왕|보기|Ctrl + G, P|화면 확대 쪽 맞춤
한컴|세종대왕|보기|Ctrl + G, W|화면 확대 폭 맞춤
한컴|세종대왕|보기|Ctrl + G, Q|화면 확대 100%
한컴|세종대왕|보기|Ctrl + G, Z|전체 화면
한컴|세종대왕|입력|Ctrl + N, T|표 만들기
한컴|세종대왕|입력|Ctrl + N, I|그림 넣기
한컴|세종대왕|입력|Ctrl + N, M|수식 편집기 (닫기: Shift + Esc)
한컴|세종대왕|입력|Ctrl + N, N|각주
한컴|세종대왕|입력|Ctrl + N, E|미주
한컴|세종대왕|입력|Ctrl + N, H|머리말 / 꼬리말
한컴|세종대왕|입력|Ctrl + N, B|글상자
한컴|세종대왕|입력|Ctrl + K, H|하이퍼링크
한컴|세종대왕|입력|Ctrl + K, B|책갈피
한컴|세종대왕|입력|Ctrl + F10|문자표
한컴|세종대왕|입력|F9|한자 변환
한컴|세종대왕|서식|Alt + L|글자 모양
한컴|세종대왕|서식|Alt + T|문단 모양
한컴|세종대왕|서식|F6|스타일
한컴|세종대왕|서식|Ctrl + B|진하게
한컴|세종대왕|서식|Ctrl + I|기울임
한컴|세종대왕|서식|Ctrl + U|밑줄
한컴|세종대왕|서식|Alt + Shift + E|글자 크게
한컴|세종대왕|서식|Alt + Shift + R|글자 작게
한컴|세종대왕|서식|Alt + Shift + W|자간 넓게
한컴|세종대왕|서식|Alt + Shift + N|자간 좁게
한컴|세종대왕|서식|Alt + Shift + Z|줄 간격 넓게
한컴|세종대왕|서식|Alt + Shift + A|줄 간격 좁게
한컴|세종대왕|서식|Ctrl + Shift + L|왼쪽 정렬
한컴|세종대왕|서식|Ctrl + Shift + C|가운데 정렬
한컴|세종대왕|서식|Ctrl + Shift + R|오른쪽 정렬
한컴|세종대왕|서식|Ctrl + Shift + M|양쪽 정렬
한컴|세종대왕|서식|Ctrl + Shift + T|배분 정렬
한컴|세종대왕|서식|Ctrl + 1|바탕글 스타일
한컴|세종대왕|서식|Ctrl + 2|본문 스타일
한컴|세종대왕|쪽|Ctrl + Enter|쪽 나누기
한컴|세종대왕|쪽|Ctrl + J|쪽 나누기
한컴|세종대왕|쪽|Ctrl + Shift + Enter|단 나누기
한컴|세종대왕|쪽|F7|편집 용지
한컴|세종대왕|쪽|Ctrl + N, P|쪽 번호 매기기
한컴|세종대왕|쪽|Ctrl + N, S|쪽 감추기
한컴|세종대왕|도구|F8|맞춤법 검사
한컴|세종대왕|표|F5|셀 블록 (두 번: 확장, 세 번: 표 전체)
한컴|세종대왕|표|M|셀 합치기
한컴|세종대왕|표|S|셀 나누기
한컴|세종대왕|표|L|셀 테두리 / 배경
한컴|세종대왕|표|H|셀 높이를 같게
한컴|세종대왕|표|W|셀 너비를 같게
한컴|세종대왕|표|Ctrl + ←|표 전체 크기를 바꾸며 셀 크기 조절
한컴|세종대왕|표|Ctrl + →|표 전체 크기를 바꾸며 셀 크기 조절
한컴|세종대왕|표|Ctrl + ↑|표 전체 크기를 바꾸며 셀 크기 조절
한컴|세종대왕|표|Ctrl + ↓|표 전체 크기를 바꾸며 셀 크기 조절
한컴|세종대왕|표|Alt + ←|표 크기는 두고 셀 크기만 조절
한컴|세종대왕|표|Alt + →|표 크기는 두고 셀 크기만 조절
한컴|세종대왕|표|Alt + ↑|표 크기는 두고 셀 크기만 조절
한컴|세종대왕|표|Alt + ↓|표 크기는 두고 셀 크기만 조절
한컴|세종대왕|표|Ctrl + Enter|아래에 줄 추가
한컴|세종대왕|표|Ctrl + BackSpace|줄 삭제
한컴|세종대왕|표|Alt + Insert|줄 / 칸 추가
한컴|세종대왕|표|Alt + Delete|줄 / 칸 지우기
한컴|세종대왕|표|Ctrl + N, A|표 나누기
한컴|세종대왕|표|Ctrl + N, Z|표 붙이기
한컴|세종대왕|표|Ctrl + N, F|계산식
한컴|세종대왕|표|Ctrl + Shift + H|블록 가로 합계
한컴|세종대왕|표|Ctrl + Shift + V|블록 세로 합계
한컴|세종대왕|표|Ctrl + Shift + J|블록 가로 평균
한컴|세종대왕|표|Ctrl + Shift + B|블록 세로 평균
한컴|세종대왕|표|Ctrl + Shift + K|블록 가로 곱
한컴|세종대왕|표|Ctrl + Shift + N|블록 세로 곱
한컴|한셀|안내|-|대부분 엑셀과 같은 단축키 사용
한컴|한셀|편집|F2|셀 편집
한컴|한셀|편집|Alt + Enter|셀 안에서 줄 바꿈
한컴|한셀|편집|Ctrl + ;|오늘 날짜
한컴|한셀|서식|Ctrl + 1|셀 서식
한컴|한셀|수식|F4|$ 참조 전환
한컴|한쇼|쇼|F5|처음부터 쇼
한컴|한쇼|쇼|Shift + F5|현재 슬라이드부터 쇼
한컴|한쇼|쇼|Esc|쇼 끝내기
)"
PROG_LIST := []
for line in StrSplit(PROG_TEXT, "`n", "`r") {
    f := StrSplit(line, "|")
    if (f.Length = 5)
        PROG_LIST.Push({co: f[1], prog: f[2], cat: f[3], keys: f[4], desc: f[5]})
}
; [업데이트]·[현재 메뉴에서 단축키 읽기]·[현재 웹페이지에서 단축키 읽기]로 받아 온 단축키
;   → 대문자아니에요.ini 의 [추가단축키:앱이름] 섹션 (번호=회사|앱|분류|단축키|기능). 따로 파일을 만들지 않음.
;   예전 버전이 만든 프로그램단축키_추가.txt 가 있으면 ini 로 옮기고 휴지통으로 보냄
PROG_EXTRA_FILE := A_ScriptDir "\프로그램단축키_추가.txt"
RenameAppInIni("한글", "세종대왕")                 ; 앱 이름 변경: 한글 → 세종대왕 (예전 설정도 옮김)
DropDeletedBuiltin()
LoadProgExtra()
DropDeletedShortcuts()                           ; 사용자가 하나씩 삭제한 단축키 빼기
MergeSameKeys()                                  ; 같은 앱/웹의 같은 단축키는 한 줄로 (기능은 "/" 로 합침)

; 같은 앱/웹에서 단축키가 같은 줄들을 한 줄로 합침 - 기능 설명은 "/" 로 이어 붙임 (같은 설명은 한 번만, "/" 앞뒤 띄어쓰기 없음)
;  ini·기본 목록의 원래 줄은 그대로 두고 화면(메모리)에서만 합침. 합친 원래 줄들은 e.parts 에 남겨 둠 (삭제·중복 확인용)
MergeSameKeys() {
    first := Map(), out := []
    for e in PROG_LIST {
        if !e.HasOwnProp("parts")
            e.parts := [{keys: e.keys, desc: e.desc}]       ; 원래 설명 (삭제·중복 확인용)
        e.desc := RegExReplace(e.desc, "\s*/\s*", "/")    ; 화면에 보일 설명: "/" 앞뒤 띄어쓰기 없앰
        e.keys := NormPlus(e.keys)                          ; 화면에 보일 단축키: "Ctrl + T" → "Ctrl+T", "Alt,H" → "Alt, H" (원래 표기는 e.parts 에)
        if (Trim(e.keys) = "" || e.keys = "-" || e.keys = "(직접 지정)" || e.cat = "안내") {
            out.Push(e)
            continue
        }
        k := StrLower(e.prog) "|" NormKeys(e.keys)
        if !first.Has(k) {
            first[k] := e, out.Push(e)
            continue
        }
        m := first[k]
        for pt in e.parts {
            have := false
            for q in m.parts
                if (StrLower(RegExReplace(Trim(q.desc), "\s*/\s*", "/")) = StrLower(RegExReplace(Trim(pt.desc), "\s*/\s*", "/")))
                    have := true
            if !have
                m.desc .= "/" RegExReplace(Trim(pt.desc), "\s*/\s*", "/")
            m.parts.Push(pt)
        }
    }
    PROG_LIST.Length := 0
    for e in out
        PROG_LIST.Push(e)
}

; 비교·저장용 기능 설명: "/" 앞뒤 띄어쓰기 없앰
NormDesc(d) => RegExReplace(Trim(d), "\s*/\s*", "/")
; 저장용 단축키 표기: "+" 앞뒤 띄어쓰기 없앰 ("Ctrl + T" → "Ctrl+T"), "," 뒤에 글자가 오면 한 칸 띄움 ("Alt,H" → "Alt, H")
NormPlus(k) => RegExReplace(RegExReplace(Trim(k), "\s*\+\s*", "+"), ",(?=[^\s,])", ", ")

; 합쳐진 줄이면 원래 줄들, 아니면 자기 자신 하나
EntryParts(e) => e.HasOwnProp("parts") ? e.parts : [{keys: e.keys, desc: e.desc}]

; 제거한 프로그램의 기본 단축키(이 파일에 들어 있는 것)는 다음 실행 때도 빼 둠  [progupd] deleted=이름;이름
DropDeletedBuiltin() {
    del := ProgDeletedSet()
    if !del.Count
        return
    i := PROG_LIST.Length
    while (i >= 1) {
        if del.Has(PROG_LIST[i].prog)
            PROG_LIST.RemoveAt(i)
        i--
    }
}

ProgDeletedSet() {
    m := Map()
    try {
        for n in StrSplit(IniRead(INI, "progupd", "deleted", ""), ";")
            if (Trim(n) != "")
                m[Trim(n)] := 1
    }
    return m
}

; 프로그램 하나의 단축키 목록을 모두 삭제 (메모리 + ini 의 [추가단축키:앱] + 기본 목록은 다음 실행 때도 제외)
DeleteProgEntries(n) {
    cnt := 0, i := PROG_LIST.Length
    while (i >= 1) {
        if (PROG_LIST[i].prog = n)
            PROG_LIST.RemoveAt(i), cnt++
        i--
    }
    try IniDelete(INI, ExtraSec(n))
    del := ProgDeletedSet()
    del[n] := 1
    t := ""
    for k in del
        t .= (t = "" ? "" : ";") k
    IniWrite(t, INI, "progupd", "deleted")
    return cnt
}

ExtraSec(prog) => "추가단축키:" prog

; ini 안의 앱 이름 바꾸기 (업데이트 주소·Caps Lock 지정·받아 온 단축키·숨김/삭제 목록·Key Tips 대상)
RenameAppInIni(old, new) {
    try {
        v := IniRead(INI, "progsrc", old, "")
        if (v != "") {
            IniWrite(v, INI, "progsrc", new)
            IniDelete(INI, "progsrc", old)
        }
    }
    try {
        sec := IniRead(INI, "capsmap")
        changed := false, t := ""
        for line in StrSplit(sec, "`n", "`r") {
            if (p := InStr(line, "=")) {
                f := StrSplit(SubStr(line, p + 1), "|")
                if (f.Length >= 6 && f[4] = old) {
                    f[4] := new, changed := true
                    v := ""
                    for x in f
                        v .= (A_Index = 1 ? "" : "|") x
                    line := SubStr(line, 1, p) v
                }
            }
            t .= line "`n"
        }
        if changed {
            IniDelete(INI, "capsmap")
            IniWrite(RTrim(t, "`n"), INI, "capsmap")
        }
    }
    try {
        all := IniExtraSections()
        if all.Has(old) {
            t := "", i := 0
            for l in all[old] {
                f := StrSplit(l, "|")
                if (f.Length = 5 && f[2] = old)
                    l := f[1] "|" new "|" f[3] "|" f[4] "|" f[5]
                t .= ++i "=" l "`n"
            }
            IniDelete(INI, ExtraSec(old))
            IniWrite(RTrim(t, "`n"), INI, ExtraSec(new))
        }
    }
    for key in ["hidden", "deleted"] {
        try {
            v := IniRead(INI, "progupd", key, "")
            if InStr(";" v ";", ";" old ";")
                IniWrite(Trim(StrReplace(";" v ";", ";" old ";", ";" new ";"), ";"), INI, "progupd", key)
        }
    }
    try {
        if (IniRead(INI, "keytips", "app", "") = old)
            IniWrite(new, INI, "keytips", "app")
    }
}

; 단축키 한 줄 다듬기 (회사|앱|분류|단축키|기능) → 고친 줄, 버릴 줄이면 ""
CleanShortcutLine(line) {
    f := StrSplit(line, "|", , 5)
    if (f.Length != 5)
        return line
    k := Trim(f[4]), d := Trim(f[5])
    if (k = "메뉴 경로" && d = "기능") || (k = "" || d = "")        ; 표 제목 줄·빈 줄
        return ""
    ; (엑셀의 Alt+… 단축키 제외 규칙은 2026-12-15 해제 - 사용자 요청)
    k := StrReplace(k, "⌘/Ctrl", "Ctrl")                            ; ⌘/Ctrl → Ctrl (윈도우에서도 같은 키)
    if InStr(k, "⌘") || InStr(k, "⌥") || RegExMatch(k, "i)\b(cmd|command|option|fn|control|return)\b")   ; 맥 전용 단축키 (Cmd·Option·Fn·Control·Return)
        return ""
    if (p := InStr(k, "MacBook")) {                                  ; "Ctrl+Home MacBook에서 …" → "Ctrl+Home"
        k := Trim(SubStr(k, 1, p - 1))
        if (SubStr(k, -1) = "+")
            k .= "Delete"
        if (k = "홈")
            k := "Home"
    }
    if RegExMatch(d, "%%|%d|0x%|메모리가 부족|열 수 없습니다|찾을 수 없습니다")   ; 프로그램 오류 문구 (명령 이름이 아님)
        return ""
    ; 키 이름 짧게: Windows 키+마침표(.) → Win+.,  오른쪽 화살표 키 → →,  Page down 키 → PgDn,  Esc 키 → Esc
    k := StrReplace(k, "Windows 메뉴 키", "Menu")                  ; 오른쪽 클릭 메뉴 키 (Win 키와 다름)
    k := RegExReplace(k, "Windows 로고 키|Windows 키", "Win")
    k := RegExReplace(k, "[가-힣]+(?: [가-힣]+)*\s*\((.)\)", "$1")
    for dn, ar in Map("왼쪽", "←", "오른쪽", "→", "위쪽", "↑", "아래쪽", "↓")
        k := RegExReplace(k, dn " 화살표( 키)?", ar)
    k := RegExReplace(k, "i)\bPage down\b", "PgDn"), k := RegExReplace(k, "i)\bPage up\b", "PgUp")
    k := StrReplace(k, "스페이스바", "Space"), k := StrReplace(k, "백스페이스", "Backspace")
    if (k = "홈")
        k := "Home"
    k := RegExReplace(k, "\b(Esc|Enter|Tab|Delete|Insert|Home|End|PgUp|PgDn|Space|Backspace|F\d{1,2}|Alt|Ctrl|Shift|Win) 키", "$1")
    k := Trim(RegExReplace(k, "\s*\([^()]*[가-힣][^()]*\)", ""))      ; 키 칸의 (설명) 괄호는 없앰 - 예) "Ctrl+End(표시 모드)" → "Ctrl+End"
    k := RegExReplace(k, "i)\b(Tilde|Caret)\((.)\)", "$2")         ; Tilde(~) → ~,  Caret(^) → ^
    k := RegExReplace(k, "i)\bAt\s*@", "@")                             ; At @ → @
    if RegExMatch(k, "[가-힣]")                                      ; 기본 단축키 칸에 한글(설명 문장)이 남으면 받지 않음 (사용자 요청)
        return ""
    return f[1] "|" f[2] "|" f[3] "|" k "|" d
}

; 받아 온 단축키 줄들을 ini 에 덧붙임 (앱별 섹션)
SaveExtraLines(lines) {
    byProg := Map()
    ; "A 또는 B" 처럼 키가 여럿이면 줄을 나눔 (각 키가 Ctrl/Alt/Shift/Win+… 또는 F키처럼 완전한 키일 때만)
    exp := []
    for line in lines {
        line := StrReplace(line, Chr(0xA0), " ")
        f := StrSplit(line, "|", , 5)
        if (f.Length = 5 && InStr(f[4], " 또는 ")) {
            ps := StrSplit(f[4], " 또는 "), ok := true
            for q in ps
                if !RegExMatch(Trim(q), "i)\+|^F\d+$|^(Esc|Enter|Tab|Delete|Home|End|PgUp|PgDn)( 키)?$")
                    ok := false
            if ok {
                for q in ps
                    exp.Push(f[1] "|" f[2] "|" f[3] "|" Trim(q) "|" f[5])
                continue
            }
        }
        exp.Push(line)
    }
    lines := exp
    for line in lines {
        line := CleanShortcutLine(line)                ; 맥 전용·표 제목·오류 문구 등은 빼거나 고침
        if (line = "")
            continue
        f := StrSplit(line, "|")
        if (f.Length != 5)
            continue
        if !byProg.Has(f[2])
            byProg[f[2]] := []
        byProg[f[2]].Push(line)
    }
    for prog, arr in byProg {
        t := "", i := 0
        all := IniExtraSections()
        if all.Has(prog)
            for l in all[prog]
                t .= ++i "=" l "`n"
        for l in arr
            t .= ++i "=" l "`n"
        IniWrite(RTrim(t, "`n"), INI, ExtraSec(prog))
    }
}

; ini 파일을 한 번에 읽어 [추가단축키:앱] 섹션들의 값만 모음 (섹션이 커도 잘리지 않게 직접 읽음)
IniExtraSections() {
    m := Map(), cur := ""
    try txt := FileRead(INI)
    catch
        return m
    for l in StrSplit(txt, "`n", "`r") {
        if RegExMatch(l, "^\s*\[(.*)\]\s*$", &h) {
            cur := (SubStr(h[1], 1, 6) = "추가단축키:") ? SubStr(h[1], 7) : ""
            if (cur != "" && !m.Has(cur))
                m[cur] := []
            continue
        }
        if (cur != "" && (p := InStr(l, "=")))
            m[cur].Push(SubStr(l, p + 1))
    }
    return m
}

ReadExtraLines() {
    out := []
    for prog, arr in IniExtraSections()
        for l in arr
            out.Push(l)
    return out
}

LoadProgExtra() {
    global PROG_LIST
    if FileExist(PROG_EXTRA_FILE) {                 ; 예전 파일 → ini 로 옮기고 휴지통으로
        lines := []
        for line in StrSplit(FileRead(PROG_EXTRA_FILE, "UTF-8"), "`n", "`r")
            if (line != "")
                lines.Push(line)
        try {
            SaveExtraLines(lines)
            FileRecycle(PROG_EXTRA_FILE)
        }
    }
    have := Map()                                   ; 같은 키라도 기능이 다르면 따로 둠
    for e in PROG_LIST
        have[e.prog "|" NormKeys(e.keys) "|" e.desc] := 1
    for line in ReadExtraLines() {
        f := StrSplit(line, "|")
        if (f.Length != 5)
            continue
        k := f[2] "|" NormKeys(f[4]) "|" f[5]
        if have.Has(k)
            continue
        have[k] := 1
        PROG_LIST.Push({co: f[1], prog: f[2], cat: f[3], keys: f[4], desc: f[5]})
    }
}

; 목록에 이미 있는 (프로그램|단축키) 모음
ProgKeySet() {
    m := Map()
    for e in PROG_LIST
        m[e.prog "|" NormKeys(e.keys)] := 1
    return m
}

; 비교용 단축키 표기 통일 (대소문자·공백·Control/Windows 로고 키 등)
NormKeys(k) {
    k := StrLower(k)
    k := RegExReplace(k, "windows\s*로고\s*키|windows\s*키|windows logo key|win\s*키|⊞", "win")
    k := StrReplace(k, "control", "ctrl")
    k := RegExReplace(k, "\s+|키$", "")
    return k
}

; ---------- 온라인 업데이트 (각 회사의 공식 도움말에서 새 단축키 받아 오기) ----------
; 하루에 한 번만 할 수 있음 (대문자아니에요.ini [progupd] last=yyyyMMdd)
; 받아 올 주소는 대문자아니에요.ini [progsrc] 에서 고칠 수 있음  (프로그램=회사|주소)
PROG_SRC_DEFAULT := [
    ["Excel", "MS", "https://support.microsoft.com/ko-kr/office/1798d9d5-842a-42b8-9c99-9b7213f0040f"],
    ["Word", "MS", "https://support.microsoft.com/ko-kr/office/95ef89dd-7142-4b50-afb2-f762f663ceb2"],
    ["PowerPoint", "MS", "https://support.microsoft.com/ko-kr/office/ebb3d20e-dcd4-444f-a38e-bb5c5ed180f4"],
    ["Outlook", "MS", "https://support.microsoft.com/ko-kr/office/3cdeb221-7ae5-4c1d-8c1d-9e63216c1efd"],
    ["Windows", "MS", "https://support.microsoft.com/ko-kr/windows/dcc61a57-8ff0-cffe-9796-cb9706c75eec"],
    ["Chrome", "구글", "https://support.google.com/chrome/answer/157179?hl=ko"],
    ["Google 문서", "구글", "https://support.google.com/docs/answer/179738?hl=ko"],
    ["Google 스프레드시트", "구글", "https://support.google.com/docs/answer/181110?hl=ko"],
    ["Gmail", "구글", "https://support.google.com/mail/answer/6594?hl=ko"],
    ["세종대왕", "한컴", "http://help.hancom.com/hoffice/webhelp/9.0/ko_kr/hwp/view/toolbar/shortcut(table).htm"]
]

ProgSources() {
    src := []
    try sec := IniRead(INI, "progsrc")
    catch
        sec := ""
    inited := ""
    try inited := IniRead(INI, "progupd", "srcinit", "")
    if (Trim(sec) = "" && inited != "1") {
        for s in PROG_SRC_DEFAULT
            src.Push([s[1], s[2], s[3], "", ""])
        SaveProgSources(src)
        return src
    }
    for line in StrSplit(sec, "`n", "`r") {
        if !RegExMatch(line, "^\s*([^=;]+?)\s*=\s*([^|]*?)\s*\|\s*([^|]*?)\s*(?:\|\s*([^|]*?)\s*)?(?:\|\s*([^|]*?)\s*)?$", &m)
            continue
        src.Push([m[1], m[2], m[3], m[4], m[5]])
    }
    return src
}

; [progsrc] 다시 쓰기:  프로그램=회사|업데이트 주소|실행파일
SaveProgSources(src) {
    try IniDelete(INI, "progsrc")
    t := ""
    for x in src
        t .= x[1] "=" x[2] "|" x[3] "|" x[4] "|" (x.Length >= 5 ? x[5] : "") "`n"
    if (t != "")
        IniWrite(RTrim(t, "`n"), INI, "progsrc")
    IniWrite("1", INI, "progupd", "srcinit")
}

; 제거한(숨긴) 프로그램  [progupd] hidden=이름;이름
ProgHidden() {
    m := Map()
    try {
        for n in StrSplit(IniRead(INI, "progupd", "hidden", ""), ";")
            if (Trim(n) != "")
                m[Trim(n)] := 1
    }
    return m
}

SaveProgHidden(m) {
    t := ""
    for n in m
        t .= (t = "" ? "" : ";") n
    IniWrite(t, INI, "progupd", "hidden")
}

; ---------- 컴퓨터에 설치된 앱 목록 (시작 메뉴 바로가기 + 설치된 프로그램 + 스토어 앱) ----------
INSTALLED_APPS := 0

; 검색용: 띄어쓰기 없애고 소문자로 ("DART편집기" 로 "DART 편집기" 찾기)
SearchKey(s) => StrLower(RegExReplace(s, "\s+"))

InstalledAppsReady() => (IsSet(INSTALLED_APPS) && IsObject(INSTALLED_APPS))

InstalledApps() {
    global INSTALLED_APPS
    if InstalledAppsReady()
        return INSTALLED_APPS
    list := [], seen := Map()
    skip := "i)uninstall|unins|제거|삭제|readme|read me|도움말|help|website|웹 ?사이트|release notes|license|설명서"
    AddApp(name, exe, path := "") {
        name := Trim(name)
        if (name = "" || RegExMatch(name, skip) || InStr(name, "|") || InStr(name, "="))
            return
        k := StrLower(name)
        if seen.Has(k) {
            if (exe != "" && list[seen[k]].exe = "")
                list[seen[k]].exe := exe
            if (path != "" && list[seen[k]].path = "")
                list[seen[k]].path := path
            return
        }
        list.Push({name: name, exe: exe, path: path})
        seen[k] := list.Length
    }
    ; 1) 시작 메뉴 바로가기
    for dir in [A_StartMenuCommon "\Programs", A_StartMenu "\Programs"] {
        loop files dir "\*.lnk", "R" {
            tgt := ""
            try FileGetShortcut(A_LoopFileFullPath, &tgt)
            if !RegExMatch(tgt, "i)\.exe$")
                continue
            SplitPath(tgt, &exe)
            AddApp(RegExReplace(A_LoopFileName, "i)\.lnk$"), exe, tgt)
        }
    }
    ; 1-1) 바탕화면 바로가기
    for dir in [A_Desktop, A_DesktopCommon] {
        loop files dir "\*.lnk" {
            tgt := ""
            try FileGetShortcut(A_LoopFileFullPath, &tgt)
            if !RegExMatch(tgt, "i)\.exe$")
                continue
            SplitPath(tgt, &exe)
            AddApp(RegExReplace(A_LoopFileName, "i)\.lnk$"), exe, tgt)
        }
    }
    ; 1-2) DART 편집기 (시작 메뉴에 없이 C:\DART 에만 설치되는 경우가 많음 - Caps Lock + D 가 쓰는 경로)
    dp := ""
    try dp := IniRead(INI, "DART", "Path", "")
    if (dp = "" || !FileExist(dp)) && FileExist("C:\DART\Bin\DartEditor.exe")
        dp := "C:\DART\Bin\DartEditor.exe"
    if (dp = "" || !FileExist(dp)) && DirExist("C:\DART")
        loop files "C:\DART\*.exe", "R"
            if RegExMatch(A_LoopFileName, "i)^dart.*edit") {
                dp := A_LoopFileFullPath
                break
            }
    if (dp != "" && FileExist(dp)) {
        SplitPath(dp, &exe, &ddir)
        if FileExist(ddir "\DartMain.exe") && StrLower(exe) != "dartmain.exe"
            exe .= ";DartMain.exe"                          ; DartEditor.exe 는 실행기, 편집 창은 DartMain.exe
        AddApp("DART 편집기", exe, dp)
    }
    ; 2) 설치된 프로그램 (제어판 › 프로그램 제거 목록)
    for root in ["HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall",
                 "HKLM\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall",
                 "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall"] {
        try {
            loop reg root, "K" {
                key := A_LoopRegKey "\" A_LoopRegName
                name := "", icon := "", sys := 0
                try name := RegRead(key, "DisplayName")
                try sys := RegRead(key, "SystemComponent")
                if (name = "" || sys = 1)
                    continue
                try icon := RegRead(key, "DisplayIcon")
                exe := RegExMatch(icon, "i)([^\\`"]+\.exe)", &m) ? m[1] : ""
                AddApp(name, exe, RegExMatch(icon, "i)^`"?([^`",]+\.exe)", &m2) ? m2[1] : "")
            }
        }
    }
    ; 3) 스토어 앱 (메모장·계산기 등) - 시작 메뉴 앱 이름
    tmp := A_Temp "\daemun_startapps.txt"
    try {
        try FileDelete(tmp)
        RunWait("powershell.exe -NoProfile -ExecutionPolicy Bypass -Command `"Get-StartApps | ForEach-Object { $_.Name } | Out-File -Encoding utf8 -FilePath '" tmp "'`"", , "Hide")
        for n in StrSplit(FileRead(tmp, "UTF-8"), "`n", "`r")
            AddApp(n, "")
        FileDelete(tmp)
    }
    INSTALLED_APPS := list
    return list
}

; ---------- 앱 창의 메뉴에서 단축키 읽기 ----------
; 실행파일(여러 개는 ;)의 창 가운데 메뉴가 있는 창
; 열려 있는 브라우저(크롬·엣지·웨일) 창마다 지금 보고 있는 주소  Map(창 → 주소)
; 브라우저 창마다 지금 주소 (hwnd → 주소)
;   단독 창(탭이 하나뿐인 창, 또는 앱처럼 연 창)만 셈 - 여러 탭 창은 뒤에 숨은 탭 때문에
;   로그인·로그아웃·탭 이동에 따라 들쭉날쭉해지므로 빼기
OpenBrowserUrls() {
    m := Map()
    for id in WinGetList() {
        try p := StrLower(WinGetProcessName(id))
        catch
            continue
        if !(p = "chrome.exe" || p = "msedge.exe" || p = "whale.exe")
            continue
        try {
            if (WinGetTitle(id) = "" || !DllCall("IsWindowVisible", "ptr", id))
                continue
        }
        if (BrowserTabCount(id) > 1)
            continue
        u := BrowserUrl(id)
        if (u != "")
            m[id] := u
    }
    return m
}

; 브라우저 창의 탭 개수 (UI Automation 의 TabItem 개수, 읽지 못하면 1)
BrowserTabCount(hwnd) {
    static uia := 0, cond := 0
    try {
        if !uia {
            uia := ComObject("{ff48dba4-60ef-4201-aa87-54103eef594e}", "{30cbe57d-d9d0-452a-ab13-7ac5ac4825ee}")
            v := Buffer(24, 0)
            NumPut("ushort", 3, v, 0), NumPut("int", 50019, v, 8)          ; ControlType = TabItem
            c := 0
            ComCall(23, uia, "int", 30003, "ptr", v, "ptr*", &c)           ; CreatePropertyCondition
            cond := c
        }
        root := 0, arr := 0, n := 0
        ComCall(6, uia, "ptr", hwnd, "ptr*", &root)                         ; ElementFromHandle
        if !root
            return 1
        ComCall(6, root, "int", 4, "ptr", cond, "ptr*", &arr)              ; FindAll(하위)
        ObjRelease(root)
        if !arr
            return 1
        ComCall(3, arr, "int*", &n)                                         ; get_Length
        ObjRelease(arr)
        return n
    }
    return 1
}

; 브라우저 안에서 쓰는 기본 웹 앱의 사이트 (크롬이 켜져 있다고 실행 중으로 보지 않게)
WEB_APP_SITE := Map("Google 스프레드시트", "docs.google.com/spreadsheets", "Google 문서", "docs.google.com/document", "Gmail", "mail.google.com")

; 앱이 지금 실행 중인지: "실행 중" / "접속 중"(웹 앱 사이트가 열려 있음) / ""(아님)
AppRunState(name, exe, site, urls, tb := "") {
    if (site != "") {
        for id, u in urls
            if InStr(StrLower(u), StrLower(site))
                return "접속 중"
        return ""
    }
    if (exe = "")
        return (name = "Windows") ? "실행 중" : ""
    for x in StrSplit(exe, ";")
        if (Trim(x) != "" && (IsObject(tb) ? tb.Has(StrLower(Trim(x))) : ProcessExist(Trim(x))))
            return "실행 중"
    return ""
}

; 작업 표시줄에 버튼이 있는 창의 앱들  Map(실행파일(소문자) → {title, known})
TaskbarApps() {
    m := Map()
    static skip := Map("autohotkey64.exe", 1, "autohotkey32.exe", 1, "autohotkey.exe", 1, "applicationframehost.exe", 1,
        "textinputhost.exe", 1, "shellexperiencehost.exe", 1, "searchhost.exe", 1, "startmenuexperiencehost.exe", 1, "systemsettings.exe", 0)
    for id in WinGetList() {
        try {
            if !DllCall("IsWindowVisible", "ptr", id)
                continue
            t := WinGetTitle(id)
            if (t = "" || t = "Program Manager")
                continue
            ex := WinGetExStyle(id)
            owner := DllCall("GetWindow", "ptr", id, "uint", 4, "ptr")          ; GW_OWNER
            if (ex & 0x80) || (owner && !(ex & 0x40000))                       ; 도구 창·딸린 창은 작업 표시줄에 없음
                continue
            p := StrLower(WinGetProcessName(id))
        } catch
            continue
        if (skip.Has(p) && skip[p])
            continue
        if (p = "explorer.exe" && WinGetClass(id) != "CabinetWClass")
            continue
        if !m.Has(p)
            m[p] := {title: t, known: false}
    }
    return m
}

; 새 앱 이름: 설치된 앱 목록에서 실행파일로 찾고, 없으면 실행파일 이름
TaskbarAppName(exe) {
    static fixed := Map("msedge.exe", "Edge", "explorer.exe", "파일 탐색기")
    if fixed.Has(exe)
        return fixed[exe]
    for a in InstalledApps()
        if (a.exe != "" && InStr(";" StrLower(a.exe) ";", ";" exe ";"))
            return a.name
    return RegExReplace(exe, "i)\.exe$")
}

FindMenuWindow(exeList) {
    for x in StrSplit(exeList, ";") {
        x := Trim(x)
        if (x = "")
            continue
        try ids := WinGetList("ahk_exe " x)
        catch
            continue
        for id in ids
            if DllCall("GetMenu", "ptr", id, "ptr")
                return id
    }
    return 0
}

; 실행파일 전체 경로: 실행 중인 창 → 설치된 앱 목록 → DART 편집기 경로(대문자아니에요.ini)
AppExePath(exeList) {
    for x in StrSplit(exeList, ";") {
        x := Trim(x)
        if (x = "")
            continue
        try return WinGetProcessPath("ahk_exe " x)
        for a in InstalledApps()
            if (a.path != "" && StrLower(a.exe) = StrLower(x) && FileExist(a.path))
                return a.path
        dp := ""
        try dp := IniRead(INI, "DART", "Path", "")
        if (dp != "" && FileExist(dp)) {
            SplitPath(dp, &dexe)
            if (StrLower(dexe) = StrLower(x))
                return dp
        }
    }
    return ""
}

; 실행파일 안의 단축키 표(Accelerator)와 명령 설명(문자열 표)을 읽음 - 앱을 실행하지 않고 파일만 읽음
ReadAccelShortcuts(path) {
    pairs := []
    hMod := DllCall("LoadLibraryExW", "str", path, "ptr", 0, "uint", 0x22, "ptr")   ; 데이터 파일로만 열기
    if !hMod
        return pairs
    names := []
    cb := CallbackCreate((h, t, n, prm) => (names.Push(n > 0xFFFF ? StrGet(n) : n), 1), , 4)
    DllCall("EnumResourceNamesW", "ptr", hMod, "ptr", 9, "ptr", cb, "ptr", 0)       ; 9 = RT_ACCELERATOR
    CallbackFree(cb)
    seen := Map()
    for nm in names {
        hRes := (Type(nm) = "Integer")
            ? DllCall("FindResourceW", "ptr", hMod, "ptr", nm, "ptr", 9, "ptr")
            : DllCall("FindResourceW", "ptr", hMod, "str", nm, "ptr", 9, "ptr")
        if !hRes
            continue
        size := DllCall("SizeofResource", "ptr", hMod, "ptr", hRes, "uint")
        pData := DllCall("LockResource", "ptr", DllCall("LoadResource", "ptr", hMod, "ptr", hRes, "ptr"), "ptr")
        if !pData
            continue
        loop size // 8 {
            off := (A_Index - 1) * 8
            f := NumGet(pData, off, "ushort"), key := NumGet(pData, off + 2, "ushort"), id := NumGet(pData, off + 4, "ushort")
            keys := AccelKeyText(f, key)
            if (keys != "") {
                desc := ResCmdName(hMod, id)
                if (desc != "" && !seen.Has(keys "|" desc))
                    seen[keys "|" desc] := 1, pairs.Push([keys, desc])
            }
            if (f & 0x80)                                   ; 표의 마지막 항목
                break
        }
    }
    DllCall("FreeLibrary", "ptr", hMod)
    ; 설명이 명령 이름이 아니라 오류·안내 문구로 읽힌 경우가 많으면 (번호가 다른 문자열과 겹친 것) 통째로 버림
    bad := 0, keep := []
    for pr in pairs {
        if RegExMatch(pr[2], "%|0x|없습니다|십시오|하십시오") || StrLen(pr[2]) > 40
            bad++
        else
            keep.Push(pr)
    }
    return (pairs.Length && bad * 4 > pairs.Length) ? [] : keep
}

AccelKeyText(f, key) {
    if (f & 1) {                                            ; 가상 키
        name := GetKeyName(Format("vk{:02X}", key))
        if (name = "" || RegExMatch(name, "i)^(Control|Shift|Alt|LButton|RButton|MButton)$"))
            return ""
        if (StrLen(name) = 1)
            name := StrUpper(name)
    } else if (key < 32) {                                  ; Ctrl+글자 (ASCII 제어문자)
        name := Chr(key + 64), f |= 8
    } else {
        name := StrUpper(Chr(key))
    }
    return ((f & 8) ? "Ctrl + " : "") ((f & 0x10) ? "Alt + " : "") ((f & 4) ? "Shift + " : "") name
}

; 명령 번호의 설명 ("설명\n풍선 도움말" 형식이면 풍선 도움말)
ResCmdName(hMod, id) {
    buf := Buffer(2048, 0)
    n := DllCall("LoadStringW", "ptr", hMod, "uint", id, "ptr", buf, "int", 1024, "int")
    if (n <= 0)
        return ""
    parts := StrSplit(StrGet(buf, n), "`n")
    d := (parts.Length > 1 && Trim(parts[2]) != "") ? parts[2] : parts[1]
    d := RegExReplace(d, "\s*\((Ctrl|Alt|Shift|F\d)[^)]*\)\s*$", "")
    return Trim(StrReplace(StrReplace(d, "|", "/"), "`r"))
}

; 메뉴 글자 "저장(&S)\tCtrl+S" → [단축키, "파일 › 저장"] 목록
ReadMenuShortcuts(hwnd) {
    pairs := []
    hMenu := DllCall("GetMenu", "ptr", hwnd, "ptr")
    if hMenu
        WalkMenu(hMenu, "", pairs, 0)
    return pairs
}

WalkMenu(hMenu, path, pairs, depth) {
    if (depth > 6)
        return
    cnt := DllCall("GetMenuItemCount", "ptr", hMenu, "int")
    loop (cnt > 0 ? cnt : 0) {
        i := A_Index - 1
        len := DllCall("GetMenuStringW", "ptr", hMenu, "uint", i, "ptr", 0, "int", 0, "uint", 0x400, "int")
        txt := ""
        if (len > 0) {
            buf := Buffer((len + 1) * 2, 0)
            DllCall("GetMenuStringW", "ptr", hMenu, "uint", i, "ptr", buf, "int", len + 1, "uint", 0x400, "int")
            txt := StrGet(buf)
        }
        label := MenuLabel(txt)
        sub := DllCall("GetSubMenu", "ptr", hMenu, "int", i, "ptr")
        if sub {
            WalkMenu(sub, path = "" ? label : path " › " label, pairs, depth + 1)
            continue
        }
        if (p := InStr(txt, "`t")) {
            keys := Trim(StrReplace(SubStr(txt, p + 1), "|", "/"))
            if (keys != "" && label != "")
                pairs.Push([keys, path = "" ? label : path " › " label])
        }
    }
}

MenuLabel(t) {
    if (p := InStr(t, "`t"))
        t := SubStr(t, 1, p - 1)
    t := RegExReplace(t, "\(&.\)", "")                 ; "저장(&S)" → "저장"
    t := StrReplace(t, "&&", Chr(1)), t := StrReplace(t, "&"), t := StrReplace(t, Chr(1), "&")
    t := RegExReplace(t, "(\.\.\.|…)\s*$", "")
    return Trim(StrReplace(t, "|", "/"))
}

; ---------- 브라우저 화면(웹페이지)에서 단축키 읽기 - Windows UI Automation ----------
ReadWebShortcuts(hwnd, &scanned) {
    pairs := [], seen := Map(), scanned := 0
    try {                                               ; 크롬 화면 내용 읽기 켜기
        rw := ControlGetHwnd("Chrome_RenderWidgetHostHWND1", "ahk_id " hwnd)
        SendMessage(0x3D, 0, 1, rw)
    }
    Sleep 300
    uia := ComObject("{ff48dba4-60ef-4201-aa87-54103eef594e}", "{30cbe57d-d9d0-452a-ab13-7ac5ac4825ee}")
    root := 0, cond := 0, arr := 0, cnt := 0, cr := 0
    ComCall(6, uia, "ptr", hwnd, "ptr*", &root)        ; ElementFromHandle
    if !root
        return pairs
    ComCall(21, uia, "ptr*", &cond)                     ; CreateTrueCondition
    ComCall(20, uia, "ptr*", &cr)                       ; CreateCacheRequest - 한 번에 받아 와 빠르게
    for pid in [30005, 30006, 30007, 30013]             ; Name, AcceleratorKey, AccessKey, HelpText
        ComCall(3, cr, "int", pid)                      ; AddProperty
    ComCall(8, root, "int", 4, "ptr", cond, "ptr", cr, "ptr*", &arr)   ; FindAllBuildCache(하위 전체)
    ObjRelease(cr), ObjRelease(cond), ObjRelease(root)
    if !arr
        return pairs
    ComCall(3, arr, "int*", &cnt)
    scanned := Min(cnt, 20000)
    prevName := ""                                      ; 바로 앞 글자 (메뉴 이름) - "재무비율보기" 다음 칸에 "Shift+F9" 처럼 따로 있는 경우
    static KO := "i)^(?:(?:Ctrl|Control|Alt|Shift)\s*\+\s*)+(?:F(?:1[0-2]|[1-9])|[A-Za-z0-9]|Enter|Esc|Tab|Delete|Del|Insert|Home|End|PgUp|PgDn|Space|Backspace)$|^F(?:1[0-2]|[1-9])$"
    loop scanned {
        el := 0
        ComCall(4, arr, "int", A_Index - 1, "ptr*", &el)
        if !el
            continue
        nm := UiaCached(el, 30005), acc := UiaCached(el, 30006), ak := UiaCached(el, 30007), hp := UiaCached(el, 30013)
        ObjRelease(el)
        if (nm != "") {
            if (acc != "")
                AddWebPair(pairs, seen, acc, nm)        ; aria-keyshortcuts
            if (ak != "")
                AddWebPair(pairs, seen, ak, nm)         ; accesskey
        }
        WebTextPairs(nm, pairs, seen)
        WebTextPairs(hp, pairs, seen)                   ; 풍선 도움말(title)
        if (nm != "") {
            if RegExMatch(nm, KO) {                      ; 단축키만 있는 칸 → 바로 앞 메뉴 이름과 짝
                if (prevName != "")
                    AddWebPair(pairs, seen, nm, prevName)
            } else if (StrLen(nm) <= 30 && !RegExMatch(nm, "[\(\[]"))
                prevName := nm
        }
    }
    ObjRelease(arr)
    return pairs
}

; 미리 받아 둔(캐시) 속성 값 - 글자(BSTR)일 때만
UiaCached(el, pid) {
    v := Buffer(24, 0)
    try ComCall(12, el, "int", pid, "ptr", v)          ; GetCachedPropertyValue
    catch
        return ""
    s := ""
    if (NumGet(v, 0, "ushort") = 8) {                   ; VT_BSTR
        b := NumGet(v, 8, "ptr")
        if b
            s := StrGet(b)
    }
    DllCall("oleaut32\VariantClear", "ptr", v)
    return Trim(RegExReplace(s, "\s+", " "))
}

WebTextPairs(t, pairs, seen) {
    if (t = "" || StrLen(t) > 80)
        return
    static K := "(?:(?:Ctrl|Control|Alt|Shift)\s*\+\s*)+(?:F(?:1[0-2]|[1-9])|[A-Za-z0-9]|Enter|Esc|Tab|Delete|Del|Insert|Ins|Home|End|PgUp|PgDn|PageUp|PageDown|Space|Backspace|[←→↑↓])|F(?:1[0-2]|[1-9])(?![0-9])|Enter|Esc|Delete|Insert|PgUp|PgDn"
    if RegExMatch(t, "i)^(.{1,30}?)\s*[\(\[]\s*(" K ")\s*[\)\]]\s*$", &m)          ; 저장(F8), 조회 (Ctrl+F)
        AddWebPair(pairs, seen, m[2], m[1])
    else if RegExMatch(t, "i)^(" K ")\s*[:：=\-]\s*(.{1,40})$", &m)                  ; F2 : 코드도움
        AddWebPair(pairs, seen, m[1], m[2])
    else if RegExMatch(t, "i)^(.{1,20}?)\s+(F(?:1[0-2]|[1-9]))$", &m)                 ; 삭제 F5
        AddWebPair(pairs, seen, m[2], m[1])
}

AddWebPair(pairs, seen, keys, desc) {
    keys := RegExReplace(Trim(keys), "i)control", "Ctrl")
    keys := RegExReplace(keys, "\s*\+\s*", " + ")
    keys := RegExReplace(keys, " \+ ([a-z])$", " + $U1")
    desc := Trim(RegExReplace(desc, "[\s:：\-]+$", ""))
    if (keys = "" || desc = "" || StrLen(desc) > 40 || InStr(desc, "|") || InStr(keys, "|"))
        return
    k := StrLower(keys) "|" desc
    if seen.Has(k)
        return
    seen[k] := 1
    pairs.Push([keys, desc])
}

; 설치된 앱을 앱 단축키 목록에 추가 (업데이트 주소는 비워 둠)
AddInstalledApp(name, exe) {
    src := ProgSources(), found := false
    for x in src
        if (x[1] = name)
            found := true
    if !found {
        src.Push([name, "", "", exe])
        SaveProgSources(src)
    }
    hid := ProgHidden()
    if hid.Has(name) {
        hid.Delete(name)
        SaveProgHidden(hid)
    }
    if (exe != "")
        PROG_EXE[name] := exe
}

; 업데이트 실패 사유를 알기 쉬운 말로
UpdateFailReason(msg) {
    static known := [
        ["HTTP 404", "페이지를 찾을 수 없음 (주소가 바뀌었거나 틀림)"],
        ["HTTP 403", "사이트가 접근을 거부함"],
        ["HTTP 401", "로그인이 필요한 페이지"],
        ["HTTP 5", "사이트 서버 오류 (잠시 뒤 다시 시도)"],
        ["HTTP 3", "다른 주소로 옮겨진 페이지 (새 주소 확인 필요)"],
        ["80072EE2", "응답 시간 초과 (인터넷이 느리거나 사이트가 응답하지 않음)"],
        ["80072EE7", "사이트 주소를 찾을 수 없음 (인터넷 연결 또는 주소 확인)"],
        ["80072EFD", "사이트에 연결할 수 없음 (인터넷 연결·방화벽 확인)"],
        ["80072EFE", "연결이 끊김"],
        ["80072F8F", "보안 연결(인증서) 오류"],
        ["80072F7D", "보안 연결(SSL) 오류"],
        ["80072EE6", "주소 형식이 잘못됨"]]
    for k in known
        if InStr(msg, k[1])
            return k[2] " [" Trim(StrSplit(msg, "`n")[1]) "]"
    return Trim(StrSplit(msg, "`n")[1])
}

; 업데이트가 끝난 뒤 실패한 앱과 사유를 창으로 보여 줌
ShowUpdateFails(fails, ownerHwnd) {
    if !fails.Length
        return
    fg := Gui("+Owner" ownerHwnd " -MinimizeBox +AlwaysOnTop", "업데이트 실패 목록")
    fg.SetFont("s9", "맑은 고딕")
    fg.Add("Text", "w640 cRed", "다음 " fails.Length "개 앱은 업데이트하지 못했습니다. 다른 앱의 업데이트 결과는 그대로 반영되었습니다.")
    lv := fg.Add("ListView", "w640 r" Min(Max(fails.Length, 3), 12) " -Multi ReadOnly Grid", ["앱", "실패 사유", "주소"])
    for f in fails
        lv.Add("", f[1], f[2], f[3])
    lv.ModifyCol(1, 120), lv.ModifyCol(2, 330), lv.ModifyCol(3, 170)
    fg.Add("Text", "w640 cGray", "주소가 틀렸으면 [앱/웹 단축키 추가/제거] 에서 고친 뒤 [체크한 앱/웹 업데이트] 로 다시 받아 올 수 있습니다. (기본 앱은 다음 날 [온라인 업데이트])")
    b := fg.Add("Button", "x560 w92 Default", "닫기")
    b.OnEvent("Click", (*) => fg.Destroy())
    fg.OnEvent("Escape", (*) => fg.Destroy())
    fg.OnEvent("Close", (*) => fg.Destroy())
    fg.Show()
}

; 받아 온 단축키를 목록과 대문자아니에요.ini 에 넣음
; ---------- 사용자가 삭제한 단축키 ([삭제한단축키] 섹션: 번호=앱|단축키|기능) - 다음 실행·업데이트 때도 빼 둠 ----------
DelShortcutKey(e) => StrLower(e.prog "|" NormKeys(e.keys) "|" Trim(e.desc))

LoadDeletedShortcuts() {
    m := Map()
    try {
        for ln in StrSplit(IniRead(INI, "삭제한단축키"), "`n", "`r")
            if (p := InStr(ln, "="))
                m[SubStr(ln, p + 1)] := 1
    }
    return m
}

SaveDeletedShortcuts(m) {
    t := "", i := 0
    for k in m
        t .= ++i "=" k "`n"
    try IniDelete(INI, "삭제한단축키")
    if (t != "")
        IniWrite(RTrim(t, "`n"), INI, "삭제한단축키")
}

DropDeletedShortcuts() {
    m := LoadDeletedShortcuts()
    if !m.Count
        return
    i := PROG_LIST.Length
    while (i >= 1) {
        if m.Has(DelShortcutKey(PROG_LIST[i]))
            PROG_LIST.RemoveAt(i)
        i--
    }
}

; undelete = true(기본) 이면 예전에 삭제한 것이라도 다시 살림 (업데이트·직접 올리기 모두 - 사용자 요청), false 면 삭제한 것은 건너뜀
AddProgEntries(added, undelete := true) {
    if !added.Length
        return
    dm := LoadDeletedShortcuts(), dmChanged := false, keep := []
    for e in added {
        k := DelShortcutKey(e)
        if dm.Has(k) {
            if !undelete
                continue
            dm.Delete(k), dmChanged := true
        }
        keep.Push(e)
    }
    if dmChanged
        SaveDeletedShortcuts(dm)
    added := keep
    if !added.Length
        return
    t := ""
    for e in added {
        e.keys := NormPlus(e.keys), e.desc := NormDesc(e.desc)   ; 업데이트·직접 올리기 모두 띄어쓰기 없는 표기로 저장
        PROG_LIST.Push(e)
        t .= e.co "|" e.prog "|" e.cat "|" e.keys "|" e.desc "`n"
    }
    SaveExtraLines(StrSplit(RTrim(t, "`n"), "`n"))
    MergeSameKeys()
}

; ---------- 단축키 직접 올리기 (한 줄씩 넣기 / 파일에서 올리기) ----------
; 같은 앱/웹에 같은 단축키·같은 기능이 이미 있으면 올리지 않음 (같은 키에 다른 기능이면 물어봄)
UserShortcutDlg(ownerHwnd, curApp, onDone, fixed := false) {
    ud := Gui("+Owner" ownerHwnd " -MinimizeBox", "단축키 직접 올리기 - " curApp)   ; 대상 앱/웹은 [앱/웹 단축키 추가/제거]에서 체크한 것
    ud.SetFont("s9", "맑은 고딕")
    ud.MarginX := 12, ud.MarginY := 12
    ud.Add("Text", "xm w60", "단축키")
    eKey := ud.Add("Edit", "x+0 yp-3 w260")
    SendMessage(0x1501, 1, StrPtr("예) Ctrl+Shift+S"), eKey)
    ud.Add("Text", "xm y+12 w60", "기능")
    eDesc := ud.Add("Edit", "x+0 yp-3 w380")
    SendMessage(0x1501, 1, StrPtr("예) 다른 이름으로 저장"), eDesc)
    bOne := ud.Add("Button", "xm y+14 w100 Default", "추가")
    bClose := ud.Add("Button", "x+8 w70", "닫기")
    info := ud.Add("Text", "xm y+10 w440 cGray", "같은 앱/웹에 같은 단축키·같은 기능이 이미 있으면 올리지 않습니다. '+'·'/' 앞뒤는 붙여 쓰고, ',' 뒤는 한 칸 띄웁니다.")
    bOne.OnEvent("Click", AddOne)
    bClose.OnEvent("Click", (*) => ud.Destroy())
    ud.OnEvent("Escape", (*) => ud.Destroy())
    ud.Show()

    ; 이미 있는지 확인: 0 = 없음, 1 = 같은 키·같은 기능(중복), 2 = 같은 키·다른 기능 (그 기능 설명을 other 로)
    DupState(app, keys, desc, &other := "") {
        nk := NormKeys(keys), d := StrLower(Trim(desc))
        st := 0
        for e in PROG_LIST
            if (e.prog = app && NormKeys(e.keys) = nk) {
                for pt in EntryParts(e)
                    if (StrLower(Trim(pt.desc)) = d)
                        return 1
                st := 2, other := e.desc
            }
        return st
    }

    MakeEntry(app, keys, desc) {
        co := ""
        for e in PROG_LIST
            if (e.prog = app) {
                co := e.co
                break
            }
        return {co: co, prog: app, cat: "직접 추가 " FormatTime(, "yyyy-MM-dd"), keys: keys, desc: desc}
    }

    Clean(t) => Trim(StrReplace(StrReplace(t, "|", "/"), "`t", " "))

    AddOne(*) {
        app := curApp, k := Clean(eKey.Value), d := Clean(eDesc.Value)
        ud.Opt("+OwnDialogs")
        if (app = "" || k = "" || d = "") {
            MsgBox("단축키와 기능을 모두 넣어 주세요.", "단축키 직접 올리기", "Icon!")
            return
        }
        if RegExMatch(k, ",[^\s,]") {                                   ; 표기 규칙: "," 뒤에 글자가 오면 반드시 한 칸 띄움
            MsgBox("입력 오류: 단축키의 ',' 뒤에 글자가 올 때는 반드시 한 칸 띄어 써야 합니다.`n"
                . "예) Alt,H,O → Alt, H, O,   Ctrl+N,T → Ctrl+N, T`n`n띄어쓰기를 넣은 뒤 다시 [추가] 하세요. (저장하지 않았습니다)", "단축키 직접 올리기", "Iconx")
            return
        }
        if RegExMatch(k, "\s\+|\+\s") || RegExMatch(d, "\s/|/\s") {   ; 표기 규칙: "+"·"/" 앞뒤 띄어쓰기 없음
            MsgBox("입력 오류: " (RegExMatch(k, "\s\+|\+\s") ? "단축키의 '+'" : "기능의 '/'") " 앞뒤에 띄어쓰기를 넣을 수 없습니다.`n"
                . "예) Ctrl + Shift + S → Ctrl+Shift+S,   탭 닫기 / 창 닫기 → 탭 닫기/창 닫기`n`n띄어쓰기를 지운 뒤 다시 [추가] 하세요. (저장하지 않았습니다)", "단축키 직접 올리기", "Iconx")
            return
        }
        st := DupState(app, k, d, &other)
        if (st = 1) {
            MsgBox("[" app "] 에 이미 같은 단축키가 있습니다.`n" k "  →  " d "`n`n중복이라 올리지 않았습니다.", "단축키 직접 올리기", "Icon!")
            return
        }
        if (st = 2 && MsgBox("[" app "] 의 " k " 에는 이미 다른 기능이 있습니다.`n  " other "`n`n그래도 추가할까요?", "단축키 직접 올리기", "YesNo Icon?") != "Yes")
            return
        AddProgEntries([MakeEntry(app, k, d)], true)
        eKey.Value := "", eDesc.Value := ""
        eKey.Focus()
        info.Value := "추가했습니다: [" app "] " k "  →  " d
        onDone()
    }

}

UsdJoin(arr) {
    s := ""
    for v in arr
        s .= (s = "" ? "" : "`n") v
    return s
}

; ---------- 프로그램 추가/제거 창 ----------
; onChange: 바뀌었을 때 설정 창 목록을 새로 그리는 함수
ProgManageDlg(ownerHwnd, onChange) {
    md := Gui("+Owner" ownerHwnd " -MinimizeBox", "앱/웹 단축키 추가/제거")
    dupCnt := [0]                                       ; 업데이트 때 이미 있던 것과 겹친(덮어 저장한) 단축키 수
    md.SetFont("s9", "맑은 고딕")
    md.MarginX := 12, md.MarginY := 12
    md.Add("Text", "w910", "작업 표시줄에 떠 있는 앱과 브라우저에 열려 있는 웹 앱입니다. 단축키를 받아 올 앱에 체크하고 [체크한 앱/웹 업데이트] 를 누르세요.`n업데이트 주소는 줄을 두 번 누르거나 [주소 입력] 으로 직접 넣습니다.`n※ 웹은 탭 하나뿐인 단독 창으로 열려 있을 때만 보입니다.")
    mlv := md.Add("ListView", "w910 h200 -Multi ReadOnly Grid Checked", ["앱/웹", "상태", "단축키 수", "업데이트 주소", "실행파일"])
    ; (추가 / 고치기 칸은 화면에서 뺌 - 안쪽 처리용으로만 숨겨 둠)
    mlv.GetPos(, &mly, , &mlh)
    eName := md.Add("Edit", "xm y0 w10 Hidden"), eExe := md.Add("Edit", "xm y0 w10 Hidden")
    instLb := md.Add("ListBox", "xm y0 w10 r1 Hidden"), instInfo := md.Add("Text", "xm y0 w10 Hidden")
    eUrl := md.Add("Edit", "xm y0 w10 Hidden"), eSite := md.Add("Edit", "xm y0 w10 Hidden")
    bAdd := md.Add("Button", "xm y0 w10 Hidden", "추가")
    ; 버튼은 작업 순서대로: 주소 넣기 → 업데이트 → (다른 읽기 방법) → 직접 올리기 → 제거 → 닫기
    bUrl := md.Add("Button", "xm y" (mly + mlh + 12) " w80", "주소 입력")
    bOne := md.Add("Button", "x+7 w150", "체크한 앱/웹 업데이트")
    bMenu := md.Add("Button", "x+7 w165", "현재 메뉴에서 단축키 읽기")
    bWeb := md.Add("Button", "x+7 w190", "현재 웹페이지에서 단축키 읽기")
    bUp := md.Add("Button", "x+7 w135", "단축키 직접 올리기")
    bUp.OnEvent("Click", DoUserUpload)
    bDel := md.Add("Button", "x+7 w80", "제거")
    bClose := md.Add("Button", "x+7 w65", "닫기")
    bUrl.OnEvent("Click", EditUrl)
    mlv.OnEvent("DoubleClick", EditUrl)
    mlv.OnEvent("ContextMenu", UrlMenu)                ; 오른쪽 클릭: 주소 복사 / 주소 입력
    mlv.OnNotify(-155, (ctl, lp) => ((NumGet(lp, A_PtrSize * 3, "ushort") = 0x43 && GetKeyState("Ctrl")) ? (SetTimer(CopyUrl, -10), 1) : 0))   ; Ctrl+C = 주소 복사
    bWeb.OnEvent("Click", DoWebRead)
    bOne.OnEvent("Click", DoChecked)
    bMenu.OnEvent("Click", DoMenuRead)
    bAdd.OnEvent("Click", DoAdd)
    bDel.OnEvent("Click", DoDel)
    bClose.OnEvent("Click", (*) => md.Destroy())
    md.OnEvent("Escape", (*) => md.Destroy())
    mlv.OnEvent("ItemSelect", PickRow)
    eName.OnEvent("Change", FindInstalled)
    instLb.OnEvent("Change", PickInstalled)
    rows := [], instShown := [], st := {filling: false}
    Fill()
    md.Show()

    ; 켜져 있는 앱 창의 메뉴(파일·편집 …)에 적힌 단축키를 읽어 목록에 추가
    ; (공식 단축키 페이지가 없는 DART 편집기 같은 앱용 - 하루 한 번 제한 없음)
    DoMenuRead(*) {
        n := Trim(eName.Value), x := Trim(eExe.Value)
        if (n = "") {
            row := mlv.GetNext(0)
            if row
                n := rows[row].name, x := rows[row].exe
        }
        if (n = "") {
            MsgBox("목록에서 앱을 고르거나 앱 이름을 넣어 주세요.", "현재 메뉴에서 단축키 읽기", "Iconi Owner" md.Hwnd)
            return
        }
        if (x = "" && PROG_EXE.Has(n))
            x := PROG_EXE[n]
        if (x = "") {
            MsgBox("[" n "] 의 실행파일을 알아야 창을 찾을 수 있습니다.`n실행파일 칸을 채우거나 [설치된 앱] 에서 골라 주세요.", "현재 메뉴에서 단축키 읽기", "Icon! Owner" md.Hwnd)
            return
        }
        ; 1) 켜져 있는 창의 일반 메뉴  2) 실행파일 안에 저장된 단축키 표(리본 메뉴 앱도 대부분 있음)
        pairs := [], got := Map()
        hwnd := FindMenuWindow(x)
        if hwnd
            for pr in ReadMenuShortcuts(hwnd)
                if !got.Has(NormKeys(pr[1]))
                    got[NormKeys(pr[1])] := 1, pairs.Push(pr)
        path := AppExePath(x), fromFile := ""
        if (path != "")
            for pr in ReadAccelShortcuts(path)
                if !got.Has(NormKeys(pr[1]) "|" pr[2])
                    got[NormKeys(pr[1]) "|" pr[2]] := 1, pairs.Push(pr)
        ; 실행파일이 실행기(런처)뿐이면 같은 폴더의 다른 실행파일에서 찾음
        ; (예: DART 편집기 = DartEditor.exe 가 DartMain.exe 를 띄움 - 단축키는 DartMain.exe 안에 있음)
        SplitPath(path, , &pdir)
        if (!pairs.Length && path != "" && !InStr(pdir "\", A_WinDir "\")) {   ; Windows 폴더(탐색기 등)는 다른 exe 를 뒤지지 않음 (메모장 문구가 섞이던 원인)
            SplitPath(path, , &dir)
            best := [], bestExe := ""
            loop files dir "\*.exe" {
                if (A_Index > 40)
                    break
                if (A_LoopFileFullPath = path)
                    continue
                pr2 := ReadAccelShortcuts(A_LoopFileFullPath)
                if (pr2.Length > best.Length)
                    best := pr2, bestExe := A_LoopFileName
            }
            if best.Length {
                pairs := best, fromFile := bestExe
                if !InStr(";" StrLower(x) ";", ";" StrLower(bestExe) ";")
                    x := x ";" bestExe                      ; Caps Lock 단축키가 실제 창(bestExe)에서도 동작하도록
            }
        }
        if !pairs.Length {
            MsgBox("[" n "] 에서 단축키를 찾지 못했습니다. (" x ")`n"
                . (path = "" ? "실행파일 위치를 찾지 못했습니다. 앱을 실행해 두고 다시 눌러 주세요."
                             : "이 앱은 메뉴와 실행파일에 단축키 정보가 없습니다.`n(" path ")"),
                "현재 메뉴에서 단축키 읽기", "Icon! Owner" md.Hwnd)
            return
        }
        ; 목록에 없는 앱이면 먼저 추가
        known := false
        for r in rows
            if (r.name = n)
                known := true
        if !known
            AddInstalledApp(n, x)
        else if fromFile {
            src := ProgSources(), hit := false
            for i, sx in src
                if (sx[1] = n)
                    src[i] := [sx[1], sx[2], sx[3], x, sx.Length >= 5 ? sx[5] : ""], hit := true
            if !hit
                src.Push([n, "", "", x])
            SaveProgSources(src)
        }
        if fromFile {
            PROG_EXE[n] := x
            eExe.Value := x
        }
        co := ""
        for e in PROG_LIST
            if (e.prog = n) {
                co := e.co
                break
            }
        have := Map(), added := []                      ; 같은 키라도 기능이 다르면 따로 (예: 표 안/밖 Ctrl+Enter)
        for e in PROG_LIST
            if (e.prog = n)
                for pt in EntryParts(e)
                    have[NormKeys(pt.keys) "|" NormDesc(pt.desc)] := 1
        stamp := "메뉴에서 읽음 " FormatTime(, "yyyy-MM-dd")
        dupCnt[1] := 0
        for p in pairs {
            k := NormKeys(p[1]) "|" NormDesc(p[2])
            if have.Has(k) {
                dupCnt[1] += 1
                continue
            }
            have[k] := 1
            added.Push({co: co, prog: n, cat: stamp, keys: p[1], desc: p[2]})
        }
        AddProgEntries(added)
        Fill()
        onChange()
        DupNotice("현재 메뉴에서 단축키 읽기")
        MsgBox("[" n "] " (fromFile ? fromFile " 파일" : "메뉴") "에서 단축키 " pairs.Length "개를 읽었고, 그중 새 단축키 " added.Length "개를 추가했습니다.", "현재 메뉴에서 단축키 읽기", "Iconi Owner" md.Hwnd)
    }

    ; 로그인해 둔 브라우저(크롬·엣지·웨일) 화면에서 단축키 읽기 (예: WEHAGO Smart A)
    ; 화면의 글자·풍선 도움말 가운데 "저장(F8)", "F2 : 코드도움", "조회 (Ctrl+F)" 같은 것을 찾음
    ; [현재 웹페이지에서 단축키 읽기]: 사용자가 붙여넣은 주소(URL)의 웹페이지만 읽음
    ;   그 주소가 열린 크롬·엣지·웨일 창을 찾아 읽고, 열려 있지 않으면 크롬 새 창으로 열어서 읽음
    DoWebRead(*) {
        md.Opt("+OwnDialogs")
        ; 넣을 곳 = 체크(☑)한 앱/웹 하나
        sel := [], r := 0
        while (r := mlv.GetNext(r, "C"))
            if (r <= rows.Length)
                sel.Push(rows[r])
        if (sel.Length != 1) {
            MsgBox(sel.Length ? "단축키를 넣을 앱/웹을 하나만 체크하세요." : "단축키를 넣을 앱/웹을 먼저 체크(☑)하세요.", "현재 웹페이지에서 단축키 읽기", "Iconi")
            return
        }
        a := sel[1], n := a.name
        ib := InputBox("단축키를 읽을 웹페이지 주소(URL)를 붙여넣으세요.`n(로그인이 필요한 사이트는 미리 로그인해 두세요)", "현재 웹페이지에서 단축키 읽기", "w560 h140")
        if (ib.Result != "OK")
            return
        want := Trim(ib.Value)
        if !RegExMatch(want, "i)^https?://[^/#?\s:]+\.[^/#?\s]*") {
            MsgBox("http:// 또는 https:// 로 시작하는 주소를 넣어 주세요.", "현재 웹페이지에서 단축키 읽기", "Icon!")
            return
        }
        ; 비교 기준 = 사이트 + 경로 (물음표 뒤 값·http·www·끝 / 는 무시) - 주소창에는 한글로 풀린 값이 보이는 등 그대로 비교하면 어긋남
        UrlKey(u) => RTrim(RegExReplace(RegExReplace(StrLower(Trim(u)), "^https?://(www\.)?"), "\?.*$"), "/")
        UrlHost(u) => RegExMatch(StrLower(Trim(u)), "^(?:https?://)?(?:www\.)?([^/#?\s:]+)", &hm2) ? hm2[1] : ""
        wk := UrlKey(want), wh := UrlHost(want)
        FindWin() {
            sameHost := 0
            for id in WinGetList() {
                try p := StrLower(WinGetProcessName(id))
                catch
                    continue
                if (p = "chrome.exe" || p = "msedge.exe" || p = "whale.exe") {
                    bu := BrowserUrl(id)
                    uk := UrlKey(bu)
                    if (uk != "" && (uk = wk || InStr(uk, wk) = 1 || InStr(wk, uk) = 1 && InStr(uk, "/")))
                        return id                       ; 같은 페이지
                    if (!sameHost && UrlHost(bu) = wh)
                        sameHost := id                  ; 같은 사이트의 다른 화면 (예비)
                }
            }
            return sameHost
        }
        hwnd := FindWin()
        if !hwnd {                                        ; 열려 있지 않으면 크롬 새 창으로 열고 기다림
            try Run('chrome.exe --new-window "' want '"')
            catch
                Run(want)
            loop 30 {
                Sleep 500
                if (hwnd := FindWin())
                    break
            }
        }
        if !hwnd {
            MsgBox("그 주소의 웹페이지를 찾지 못했습니다.`n" want "`n`n페이지가 다 열린 뒤 다시 눌러 주세요. (다른 주소로 넘어가면 찾지 못합니다)", "현재 웹페이지에서 단축키 읽기", "Icon!")
            return
        }
        proc := StrLower(WinGetProcessName(hwnd))
        url := BrowserUrl(hwnd), host := ""
        if RegExMatch(url != "" ? url : want, "i)^(?:https?://)?([^/#?\s:]+)", &hm)
            host := StrLower(hm[1])
        eName.Value := n, eSite.Value := PROG_SITE.Has(n) ? PROG_SITE[n] : "", eExe.Value := ""
        if (MsgBox("이 웹페이지에서 단축키를 읽어 [" n "] 에 넣을까요?`n`n" WinGetTitle(hwnd) "`n(" host ")`n`n"
                 . "※ 지금 화면에 보이는 것만 읽습니다. 다른 메뉴 화면도 열고 여러 번 누르면 계속 더해집니다.",
                 "현재 웹페이지에서 단축키 읽기", "YesNo Icon? Owner" md.Hwnd) != "Yes")
            return
        if a.isNew {                                       ; 새 앱/웹이면 먼저 등록
            AddInstalledApp(a.name, a.exe)
            PROG_EXE[a.name] := a.exe
            if (a.site != "") {
                src2 := ProgSources()
                for j2, sx in src2
                    if (sx[1] = a.name)
                        src2[j2] := [sx[1], sx[2], sx[3], sx.Length >= 4 && sx[4] != "" ? sx[4] : a.exe, a.site]
                SaveProgSources(src2)
                PROG_SITE[a.name] := a.site
            }
        }
        ; 마우스를 올려야 펼쳐지는 메뉴도 읽을 수 있게: 그 창을 앞으로 띄우고 5초 기다린 뒤 읽음
        md.Opt("+Disabled")
        try WinActivate(hwnd)
        loop 5 {
            ToolTip("단축키가 보이는 메뉴를 펼쳐 두세요 (마우스를 메뉴 위에 올려 두기)`n" (6 - A_Index) "초 뒤에 읽습니다…")
            Sleep 1000
        }
        ToolTip()
        try pairs := ReadWebShortcuts(hwnd, &scanned)
        catch as err {
            md.Opt("-Disabled")
            MsgBox("화면을 읽지 못했습니다.`n" err.Message, "현재 웹페이지에서 단축키 읽기", "Iconx Owner" md.Hwnd)
            return
        }
        md.Opt("-Disabled")
        if !pairs.Length {
            MsgBox("화면 요소 " scanned "개를 살폈지만 단축키 표시를 찾지 못했습니다.`n"
                . "단축키가 적힌 버튼·메뉴·도움말 화면을 열어 두고 다시 해 보세요.", "현재 웹페이지에서 단축키 읽기", "Icon! Owner" md.Hwnd)
            return
        }
        x := Trim(eExe.Value)
        if (x = "")
            x := PROG_EXE.Has(n) && PROG_EXE[n] != "" ? PROG_EXE[n] : proc
        known := false
        for r in rows
            if (r.name = n)
                known := true
        if !known && !PROG_EXE.Has(n) && !PROG_SITE.Has(n)
            AddInstalledApp(n, x)
        ; (사이트 기록은 하지 않음 - 체크한 앱/웹에 그대로 넣기만 함)
        have := Map(), added := []
        for e in PROG_LIST
            if (e.prog = n)
                for pt in EntryParts(e)
                    have[NormKeys(pt.keys) "|" NormDesc(pt.desc)] := 1
        stamp := "웹에서 읽음 " FormatTime(, "yyyy-MM-dd")
        dupCnt[1] := 0
        for pr in pairs {
            k := NormKeys(pr[1]) "|" NormDesc(pr[2])
            if have.Has(k) {
                dupCnt[1] += 1
                continue
            }
            have[k] := 1
            added.Push({co: "", prog: n, cat: stamp, keys: pr[1], desc: pr[2]})
        }
        AddProgEntries(added)
        Fill()
        onChange()
        DupNotice("현재 웹페이지에서 단축키 읽기")
        MsgBox("[" n "] 화면에서 단축키 " pairs.Length "개를 찾았고, 그중 새 단축키 " added.Length "개를 추가했습니다.", "현재 웹페이지에서 단축키 읽기", "Iconi Owner" md.Hwnd)
    }

    ; 앱 이름을 넣으면 설치된 앱 찾기 (띄어쓰기·대소문자 무시, 실행파일 이름으로도)
    FindInstalled(*) {
        if st.filling
            return
        q := SearchKey(eName.Value)
        instShown.Length := 0
        instLb.Delete()
        if (q = "") {
            instInfo.Value := "앱 이름 칸에 글자를 넣으면 이 컴퓨터에 설치된 앱을 찾습니다. 고르면 이름과 실행파일이 채워집니다."
            return
        }
        if !InstalledAppsReady() {
            instInfo.Value := "설치된 앱을 찾는 중입니다... (처음 한 번 1~2초)"
            Sleep 10
        }
        items := []
        for a in InstalledApps()
            if InStr(SearchKey(a.name), q) || InStr(SearchKey(a.exe), q) {
                instShown.Push(a)
                items.Push(a.name (a.exe != "" ? "    (" a.exe ")" : ""))
            }
        if items.Length
            instLb.Add(items)
        instInfo.Value := items.Length ? "설치된 앱 " items.Length "개를 찾았습니다. 하나를 고르세요."
                                       : "이 컴퓨터에서 '" eName.Value "' 이(가) 들어간 앱을 찾지 못했습니다."
    }

    PickInstalled(*) {
        i := instLb.Value
        if (i < 1 || i > instShown.Length)
            return
        a := instShown[i]
        st.filling := true
        eName.Value := a.name
        eExe.Value := a.exe
        st.filling := false
        instInfo.Value := "[" a.name "] 을(를) 골랐습니다. 주소(공식 단축키 도움말)를 알면 넣고 [추가]를 누르세요."
    }

    Fill() {
        rows.Length := 0
        hid := ProgHidden(), src := ProgSources(), cnt := Map(), co := Map(), order := []
        for e in PROG_LIST {
            if hid.Has(e.prog)
                continue
            if !cnt.Has(e.prog)
                cnt[e.prog] := 0, co[e.prog] := e.co, order.Push(e.prog)
            cnt[e.prog]++
        }
        srcOf := Map()
        for x in src {
            srcOf[x[1]] := x
            if !cnt.Has(x[1]) && !hid.Has(x[1])
                cnt[x[1]] := 0, co[x[1]] := x[2], order.Push(x[1])
        }
        urls := OpenBrowserUrls()                          ; 브라우저 창마다 지금 보고 있는 주소
        tb := TaskbarApps()                                ; 작업 표시줄에 떠 있는 앱 (실행파일 → 창 제목)
        mlv.Opt("-Redraw")
        mlv.Delete()
        for n in order {
            url := srcOf.Has(n) ? srcOf[n][3] : ""
            exe := PROG_EXE.Has(n) ? PROG_EXE[n] : ""
            site := (srcOf.Has(n) && srcOf[n].Length >= 5) ? srcOf[n][5] : ""
            if (site = "" && WEB_APP_SITE.Has(n))
                site := WEB_APP_SITE[n]                     ; 구글 웹 앱은 그 사이트가 열려 있을 때만 "접속 중"
            state := AppRunState(n, exe, site, urls, tb)
            for x in StrSplit(exe, ";")                    ; 등록된 앱의 실행파일은 "새 앱" 에서 뺌
                if tb.Has(StrLower(Trim(x))) && site = ""
                    tb[StrLower(Trim(x))].known := true
            if (state = "")
                continue                                    ; 작업 표시줄에 떠 있거나 접속 중인 것만
            rows.Push({name: n, co: co[n], url: url, exe: exe, cnt: cnt[n], site: site, isNew: false})
            mlv.Add("", n, state = "" ? "-" : state, cnt[n], url = "" ? "(없음)" : url, exe = "" ? "(모든 프로그램)" : exe)
        }
        ; 작업 표시줄에 떠 있지만 아직 등록 안 된 앱 (체크하고 업데이트하면 등록 + 단축키 읽기)
        for px, w in tb {
            if w.known
                continue
            nm := TaskbarAppName(px)
            rows.Push({name: nm, co: "", url: "", exe: px, cnt: 0, site: "", isNew: true})
            mlv.Add("", nm, "새 앱", 0, "(없음)", px)
        }
        ; 브라우저에 열려 있지만 아직 등록 안 된 웹 (예: 로그인한 WEHAGO) - 창마다 지금 보고 있는 탭 기준
        regSites := []
        for x in src
            if (x.Length >= 5 && x[5] != "")
                regSites.Push(StrLower(x[5]))
        for wn, wst in WEB_APP_SITE
            regSites.Push(StrLower(wst))
        newWeb := Map()
        for id, u in urls {
            if !RegExMatch(u, "i)^(?:https?://)?([^/#?\s:]+)", &um) || RegExMatch(u, "i)^(chrome|edge|about|whale)[:-]")
                continue
            h := StrLower(um[1])
            if (h = "" || !InStr(h, ".") || newWeb.Has(h))
                continue
            known := false
            for rs in regSites
                if InStr(h, rs) || InStr(rs, h)
                    known := true
            if known
                continue
            bx := ""
            try bx := StrLower(WinGetProcessName(id))
            newWeb[h] := 1
            rows.Push({name: h, co: "", url: "", exe: bx, cnt: 0, site: h, isNew: true})
            mlv.Add("", h, "새 웹", 0, "(없음)", bx)
        }
        mlv.ModifyCol(1, 160), mlv.ModifyCol(2, 70), mlv.ModifyCol(3, "65 Integer"), mlv.ModifyCol(4, 330), mlv.ModifyCol(5, 150)
        try LvHeaderCenter(mlv)                         ; 제목 줄 가운데 정렬
        mlv.Opt("+Redraw")
    }

    ; [단축키 직접 올리기]: 체크한 앱/웹 하나에 단축키를 손으로 넣음 (실행 중·접속 중인 것만 목록에 있음)
    DoUserUpload(*) {
        sel := [], r := 0
        while (r := mlv.GetNext(r, "C"))
            if (r <= rows.Length)
                sel.Push(rows[r])
        if (sel.Length != 1) {
            MsgBox(sel.Length ? "단축키를 올릴 앱/웹을 하나만 체크하세요." : "단축키를 올릴 앱/웹을 먼저 체크(☑)하세요.", "단축키 직접 올리기", "Iconi Owner" md.Hwnd)
            return
        }
        a := sel[1]
        if a.isNew {                                       ; 새 앱/웹이면 먼저 등록
            AddInstalledApp(a.name, a.exe)
            PROG_EXE[a.name] := a.exe
            if (a.site != "") {
                src2 := ProgSources()
                for j, sx in src2
                    if (sx[1] = a.name)
                        src2[j] := [sx[1], sx[2], sx[3], sx.Length >= 4 && sx[4] != "" ? sx[4] : a.exe, a.site]
                SaveProgSources(src2)
                PROG_SITE[a.name] := a.site
            }
        }
        UserShortcutDlg(md.Hwnd, a.name, (*) => (Fill(), onChange()), true)
    }

    ; 업데이트 주소 복사 (오른쪽 클릭 메뉴 / Ctrl+C)
    CopyUrl(*) {
        row := mlv.GetNext(0, "F")
        if (row < 1 || row > rows.Length)
            return
        u := rows[row].url
        if (u = "") {
            MsgBox("[" rows[row].name "] 에는 업데이트 주소가 없습니다.", "주소 복사", "Iconi Owner" md.Hwnd)
            return
        }
        A_Clipboard := u
        ToolTip("주소를 복사했습니다: " u)
        SetTimer(() => ToolTip(), -1500)
    }

    UrlMenu(ctl, item, isRight, x, y) {
        if (item < 1 || item > rows.Length)
            return
        mlv.Modify(item, "Select Focus")
        um := Menu()
        um.Add("업데이트 주소 복사`tCtrl+C", CopyUrl)
        um.Add("업데이트 주소 입력…", EditUrl)
        if (rows[item].url = "")
            um.Disable("업데이트 주소 복사`tCtrl+C")
        um.Show()
    }

    ; 업데이트 주소 직접 입력 (공식 단축키 도움말 페이지 주소)
    EditUrl(*) {
        row := mlv.GetNext(0, "F")
        if (row < 1 || row > rows.Length) {
            MsgBox("목록에서 앱/웹을 먼저 고르세요.", "주소 입력", "Iconi Owner" md.Hwnd)
            return
        }
        r := rows[row]
        md.Opt("+OwnDialogs")
        ib := InputBox("[" r.name "] 의 단축키 안내 페이지 주소를 넣으세요. (https:// 로 시작, 비우면 주소 지움)", "주소 입력", "w560 h130", r.url)
        if (ib.Result != "OK")
            return
        u := Trim(ib.Value)
        if (u != "" && !RegExMatch(u, "i)^https?://\S+$")) {
            MsgBox("주소는 http:// 또는 https:// 로 시작해야 합니다.", "주소 입력", "Icon! Owner" md.Hwnd)
            return
        }
        src := ProgSources(), hit := false
        for i, sx in src
            if (sx[1] = r.name) {
                src[i] := [sx[1], sx[2], u, sx.Length >= 4 ? sx[4] : r.exe, sx.Length >= 5 ? sx[5] : ""]
                hit := true
            }
        if !hit
            src.Push([r.name, r.co, u, r.exe, r.site])
        SaveProgSources(src)
        r.url := u
        mlv.Modify(row, "Col4", u = "" ? "(없음)" : u)
    }

    PickRow(ctl, row, isSel) {
        if (!isSel || row < 1 || row > rows.Length)
            return
        r := rows[row]
        eName.Value := r.name, eUrl.Value := r.url, eExe.Value := r.exe, eSite.Value := r.site
    }

    DoAdd(*) {
        n := Trim(StrReplace(StrReplace(eName.Value, "|", ""), "=", ""))
        c := ""                                       ; 회사는 화면에서 쓰지 않음 (기존 값은 유지)
        for r in rows
            if (r.name = Trim(eName.Value))
                c := r.co
        u := Trim(eUrl.Value), x := Trim(StrReplace(eExe.Value, "|", ""))
        st := Trim(StrReplace(eSite.Value, "|", ""))
        st := RegExReplace(st, "i)^https?://", "")
        if (n = "") {                                 ; 회사는 모르면 비워 둬도 됨
            MsgBox("앱 이름을 넣어 주세요.", "앱 추가", "Icon! Owner" md.Hwnd)
            return
        }
        if (u != "" && !RegExMatch(u, "i)^https?://\S+$")) {
            MsgBox("주소는 http:// 또는 https:// 로 시작해야 합니다.", "앱 추가", "Icon! Owner" md.Hwnd)
            return
        }
        if (x != "" && !RegExMatch(x, "i)^[^\\/:*?`"<>]+\.exe(;[^\\/:*?`"<>]+\.exe)*$")) {
            MsgBox("실행파일은 notepad.exe 처럼 파일 이름만 넣어 주세요. (여러 개는 `; 로 구분)", "앱 추가", "Icon! Owner" md.Hwnd)
            return
        }
        src := ProgSources(), found := false
        for i, s in src
            if (s[1] = n) {
                src[i] := [n, c, u, x, st], found := true
                break
            }
        if !found
            src.Push([n, c, u, x, st])
        SaveProgSources(src)
        if (st != "")
            PROG_SITE[n] := st
        else if PROG_SITE.Has(n)
            PROG_SITE.Delete(n)
        hid := ProgHidden()
        if hid.Has(n) {
            hid.Delete(n)
            SaveProgHidden(hid)
        }
        PROG_EXE[n] := x
        for e in PROG_LIST                            ; 이미 있는 프로그램이면 회사 이름도 맞춤
            if (e.prog = n)
                e.co := c
        Fill()
        onChange()
        msg := "[" n "] 을(를) " (found ? "고쳤습니다." : "추가했습니다.")
        if (u = "") {
            MsgBox(msg "`n업데이트 주소가 없어 단축키를 받아 오지 않습니다.", "앱 추가", "Iconi Owner" md.Hwnd)
            return
        }
        if (MsgBox(msg "`n`n지금 이 프로그램의 단축키를 받아 올까요?`n(프로그램별 업데이트는 하루 한 번 제한이 없습니다.)",
                 "앱 추가", "YesNo Icon? Owner" md.Hwnd) = "Yes")
            UpdateOne(n)
    }

    ; [체크한 앱/웹 업데이트]: 체크한 앱만 단축키를 받아 옴 (하루 한 번 제한 없음)
    ;   웹 앱 → 열려 있는 그 사이트 화면에서,  실행 중인 앱 → 창 메뉴와 실행파일 속 단축키 표에서,
    ;   직접 추가한 앱에 업데이트 주소가 있으면 → 그 주소에서도
    DoChecked(*) {
        sel := [], r := 0
        while (r := mlv.GetNext(r, "C"))
            if (r <= rows.Length)
                sel.Push(rows[r])
        if !sel.Length {
            MsgBox("단축키를 받아 올 앱에 체크(☑)하세요.", "체크한 앱/웹 업데이트", "Iconi Owner" md.Hwnd)
            return
        }
        md.Opt("+Disabled")
        dupCnt[1] := 0
        report := "", total := 0, urls := OpenBrowserUrls()
        for a in sel {
            pairs := [], how := ""
            try {
                if (a.site != "") {
                    hw := 0
                    for id, u in urls
                        if InStr(StrLower(u), StrLower(a.site))
                            hw := id
                    if hw {
                        for pr in ReadWebShortcuts(hw, &sc)
                            pairs.Push(pr)
                        how .= " 웹 화면"
                    }
                } else if (a.exe != "") {
                    if (hwnd := FindMenuWindow(a.exe)) {
                        for pr in ReadMenuShortcuts(hwnd)
                            pairs.Push(pr)
                        how .= " 메뉴"
                    }
                    if ((path := AppExePath(a.exe)) != "") {
                        for pr in ReadAccelShortcuts(path)
                            pairs.Push(pr)
                        how .= " 실행파일"
                    }
                }
            }
            if a.isNew {                                       ; 새 앱이면 먼저 등록
                AddInstalledApp(a.name, a.exe)
                PROG_EXE[a.name] := a.exe
                if (a.site != "") {                            ; 새 웹: 사이트도 기록 (그 사이트에서만 동작)
                    src2 := ProgSources()
                    for j, sx in src2
                        if (sx[1] = a.name)
                            src2[j] := [sx[1], sx[2], sx[3], sx.Length >= 4 && sx[4] != "" ? sx[4] : a.exe, a.site]
                    SaveProgSources(src2)
                    PROG_SITE[a.name] := a.site
                }
            }
            n := AddPairsTo(a.name, pairs)
            isDef := false
            for d in PROG_SRC_DEFAULT
                if (d[1] = a.name)
                    isDef := true
            if (a.url != "" && !isDef) {                        ; 직접 추가한 앱의 업데이트 주소
                try {
                    got := FetchProgUpdates(&rep2, &ok2, a.name)
                    AddProgEntries(got)
                    n += got.Length, how .= " 주소"
                }
            }
            total += n
            report .= "  " a.name ": 새 단축키 " n "개" (how != "" ? "  (" Trim(how) ")" : "  (읽을 곳을 찾지 못함)") "`n"
        }
        md.Opt("-Disabled")
        Fill()
        onChange()
        DupNotice("체크한 앱/웹 업데이트")
        MsgBox("체크한 앱 " sel.Length "개 업데이트를 마쳤습니다. 새 단축키 모두 " total "개`n`n" report, "체크한 앱/웹 업데이트", "Iconi Owner" md.Hwnd)
    }

    ; 읽어 온 [단축키, 기능] 을 앱 목록에 추가 (같은 키·같은 기능은 건너뜀)
    ; 업데이트 때 중복된 단축키가 있었으면 "덮어서 저장했다" 알림
    DupNotice(title) {
        if dupCnt[1]
            MsgBox("이미 있는 단축키와 중복되는 단축키가 " dupCnt[1] "개 있습니다.`n중복되는 단축키는 덮어서 저장했습니다. (같은 줄이 두 번 생기지 않습니다)", title, "Iconi Owner" md.Hwnd)
    }

    AddPairsTo(app, pairs) {
        have := Map(), co := "", added := []
        for e in PROG_LIST
            if (e.prog = app) {
                co := e.co
                for pt in EntryParts(e)
                    have[NormKeys(pt.keys) "|" NormDesc(pt.desc)] := 1
            }
        stamp := "업데이트 " FormatTime(, "yyyy-MM-dd")
        for p in pairs {
            k := NormKeys(p[1]) "|" NormDesc(p[2])
            if have.Has(k) {
                dupCnt[1] += 1                          ; 이미 있는 단축키 = 덮어 저장 (같은 줄을 두 번 만들지 않음)
                continue
            }
            have[k] := 1
            added.Push({co: co, prog: app, cat: stamp, keys: p[1], desc: p[2]})
        }
        AddProgEntries(added)
        return added.Length
    }

    DoOne(*) {
        row := mlv.GetNext(0)
        if !row {
            MsgBox("목록에서 업데이트할 앱을 고르세요.", "앱 업데이트", "Iconi Owner" md.Hwnd)
            return
        }
        for d in PROG_SRC_DEFAULT
            if (d[1] = rows[row].name) {
                MsgBox("[" d[1] "] 은(는) 기본 앱이라 [온라인 업데이트](하루 한 번)로만 받아 옵니다.`n"
                    . "따로 업데이트는 직접 추가한 앱만 할 수 있습니다.", "앱 업데이트", "Iconi Owner" md.Hwnd)
                return
            }
        if (rows[row].url = "") {
            MsgBox("[" rows[row].name "] 은(는) 업데이트 주소가 없습니다. 주소를 넣고 [추가]로 고친 뒤 다시 해 주세요.", "앱 업데이트", "Icon! Owner" md.Hwnd)
            return
        }
        UpdateOne(rows[row].name)
    }

    ; 프로그램 하나만 받아 오기 - 전체 업데이트의 하루 한 번 횟수와 상관없음
    UpdateOne(n) {
        md.Opt("+Disabled")
        added := FetchProgUpdates(&report, &okCount, n, &fails)
        md.Opt("-Disabled")
        if (okCount = 0) {
            ShowUpdateFails(fails, md.Hwnd)
            return
        }
        AddProgEntries(added)
        Fill()
        onChange()
        MsgBox("[" n "] 업데이트를 마쳤습니다.`n`n" report, "앱 업데이트", "Iconi Owner" md.Hwnd)
    }

    DoDel(*) {
        row := mlv.GetNext(0)
        if !row {
            MsgBox("목록에서 제거할 앱을 고르세요.", "앱 제거", "Iconi Owner" md.Hwnd)
            return
        }
        n := rows[row].name
        cm := LoadCapsMap(), keep := [], nCaps := 0
        for e in cm {
            if (e.prog = n)
                nCaps++
            else
                keep.Push(e)
        }
        if (MsgBox("[" n "] 을(를) 목록과 업데이트 대상에서 뺍니다."
                 . (nCaps ? "`n이 프로그램에 지정한 Caps Lock 단축키 " nCaps "개도 해제됩니다." : "")
                 . "`n이 프로그램의 단축키 목록 " rows[row].cnt "개도 모두 삭제됩니다. (되돌릴 수 없음)"
                 . "`n(같은 이름으로 다시 추가하면 빈 목록에서 시작하고, 업데이트로 다시 받아 올 수 있습니다.) 제거할까요?",
                 "앱 제거", "YesNo Icon? Owner" md.Hwnd) != "Yes")
            return
        src := ProgSources(), ns := []
        for x in src
            if (x[1] != n)
                ns.Push(x)
        SaveProgSources(ns)
        hid := ProgHidden()
        hid[n] := 1
        SaveProgHidden(hid)
        DeleteProgEntries(n)
        if PROG_SITE.Has(n)
            PROG_SITE.Delete(n)
        if nCaps {
            SaveCapsMap(keep)
            RegisterUserCaps()
        }
        eName.Value := "", eUrl.Value := "", eExe.Value := "", eSite.Value := ""
        Fill()
        onChange()
    }
}

ProgUpdateDoneToday() {
    try return IniRead(INI, "progupd", "last", "") = FormatTime(, "yyyyMMdd")
    return false
}

HttpGetText(url) {
    req := ComObject("WinHttp.WinHttpRequest.5.1")
    req.SetTimeouts(5000, 5000, 10000, 20000)
    req.Open("GET", url, false)
    req.SetRequestHeader("User-Agent", "Mozilla/5.0 (Windows NT 10.0; Win64; x64)")
    req.SetRequestHeader("Accept-Language", "ko-KR,ko;q=0.9")
    req.Send()
    if (req.Status != 200)
        throw Error("HTTP " req.Status)
    body := req.ResponseBody
    txt := DecodeBody(body, "utf-8")
    if RegExMatch(SubStr(txt, 1, 3000), "i)charset\s*=\s*[`"']?(euc-kr|ks_c_5601-1987|cp949)")
        txt := DecodeBody(body, "euc-kr")
    return txt
}

DecodeBody(body, cs) {
    st := ComObject("ADODB.Stream")
    st.Type := 1, st.Open(), st.Write(body), st.Position := 0
    st.Type := 2, st.Charset := cs
    t := st.ReadText()
    st.Close()
    return t
}

HtmlText(h) {
    h := RegExReplace(h, "is)<br\s*/?>", " ")
    h := RegExReplace(h, "s)<[^>]+>", "")
    for a, b in Map("&nbsp;", " ", "&lt;", "<", "&gt;", ">", "&quot;", '"', "&#39;", "'", "&amp;", "&")
        h := StrReplace(h, a, b)
    h := RegExReplace(h, "&#(\d+);", "")
    h := RegExReplace(h, "\s+", " ")
    return Trim(StrReplace(h, "|", "/"))
}

LooksLikeKeys(s) {
    if (s = "" || StrLen(s) > 60)
        return false
    return RegExMatch(s, "i)^(ctrl|control|alt|shift|win|windows|⊞|esc|tab|enter|home|end|page|pgup|pgdn|delete|del|backspace|space|insert|ins|f\d{1,2}\b|↑|↓|←|→|위쪽|아래쪽|왼쪽|오른쪽|스페이스|cmd|⌘|print|prtscn|menu|메뉴|홈|엔드)")
}

; 표의 각 행에서 (기능, 단축키) 짝을 뽑음
ParseShortcutPairs(html) {
    pairs := []
    pos := 1
    while (pos := RegExMatch(html, "is)<tr\b.*?</tr>", &tr, pos)) {
        pos += tr.Len
        cells := []
        cp := 1
        while (cp := RegExMatch(tr[0], "is)<t[dh]\b[^>]*>(.*?)</t[dh]>", &c, cp)) {
            cp += c.Len
            cells.Push(HtmlText(c[1]))
        }
        if (cells.Length < 2)
            continue
        keys := "", desc := ""
        for v in cells {
            if (keys = "" && LooksLikeKeys(v))
                keys := v
            else if (desc = "" && v != "" && !LooksLikeKeys(v))
                desc := v
        }
        if (keys != "" && desc != "" && StrLen(desc) <= 120)
            pairs.Push([keys, desc])
    }
    return pairs
}

; 모든 주소에서 받아 와 목록에 없는 단축키만 돌려줌. report 에 프로그램별 결과를 적음
; only 를 주면 그 프로그램만 받아 옴 (프로그램 추가 때의 개별 업데이트 - 하루 한 번 제한 없음)
FetchProgUpdates(&report, &okCount, only := "", &fails := "") {
    have := ProgKeySet()
    added := [], report := "", okCount := 0, fails := []          ; fails: [앱, 실패 사유, 주소]
    stamp := "업데이트 " FormatTime(, "yyyy-MM-dd")
    hid := ProgHidden()
    for s in ProgSources() {
        if (s[3] = "" || hid.Has(s[1]) || (only != "" && s[1] != only))
            continue
        try {
            pairs := ParseShortcutPairs(HttpGetText(s[3]))
        } catch as e {
            why := UpdateFailReason(e.Message)
            report .= "  " s[1] ": 받지 못함 (" why ")`n"
            fails.Push([s[1], why, s[3]])
            continue
        }
        if !pairs.Length {                                     ; 페이지는 받았지만 단축키 표가 없음
            report .= "  " s[1] ": 페이지에서 단축키를 찾지 못함`n"
            fails.Push([s[1], "페이지는 열렸지만 단축키 표를 찾지 못함 (페이지 모양이 바뀌었거나 다른 페이지 주소)", s[3]])
            continue
        }
        okCount++
        n := 0
        for p in pairs {
            k := s[1] "|" NormKeys(p[1])
            if have.Has(k)
                continue
            have[k] := 1
            added.Push({co: s[2], prog: s[1], cat: stamp, keys: p[1], desc: p[2]})
            n++
        }
        report .= "  " s[1] ": 새 단축키 " n "개 (페이지에서 읽은 " pairs.Length "개)`n"
    }
    return added
}
; 프로그램별 실행파일: 지정한 Caps Lock 단축키는 그 프로그램이 앞에 있을 때만 동작 (비우면 모든 프로그램)
PROG_EXE := Map("Windows", "", "메모장", "notepad.exe", "Excel", "excel.exe", "Word", "winword.exe", "PowerPoint", "powerpnt.exe",
    "Outlook", "outlook.exe;olk.exe", "Chrome", "chrome.exe",
    "Google 스프레드시트", "chrome.exe;msedge.exe;whale.exe", "Google 문서", "chrome.exe;msedge.exe;whale.exe",
    "Gmail", "chrome.exe;msedge.exe;whale.exe", "세종대왕", "hwp.exe", "한셀", "hcell.exe", "한쇼", "hshow.exe")
for s in ProgSources()
    if (s[4] != "")
        PROG_EXE[s[1]] := s[4]

; 사용자가 지정한 Caps Lock 단축키 (대문자아니에요.ini 의 [capsmap])
;   번호=Caps키|실행파일|보낼 키(AHK 표기, 겹글쇠는 쉼표로 이음)|프로그램|기본 단축키|기능
USER_CAPS := Map()
RegisterUserCaps()

UserCapsCrit(hk) => CapsComboOK() && UserCapsOverride(hk)

; "CapsLock & Space" → "space"
CapsKeyOf(hk) => StrLower(RegExReplace(hk, "i)^.*CapsLock\s*&\s*", ""))

UserCapsOverride(hk) => IsObject(UserCapsMatch(CapsKeyOf(hk))) || IsObject(UserCapsMatch(CapsKeyOf(hk), true))

; "1 1" (빠르게 두 번) → "1",  "1" → "1"
CapsBaseKey(ck) => RegExMatch(ck, "^(\S+) \1$", &bm) ? bm[1] : ck

; 지금 앞에 있는 앱(과 사이트 주소)에 맞는 사용자 지정 찾기
;   사이트까지 맞는 지정 > 앱만 맞는 지정 > 모든 앱(Windows) 지정
UserCapsMatch(k, dbl := false) {          ; dbl = true: "빠르게 두 번" 지정만 찾음
    if !USER_CAPS.Has(k)
        return ""
    act := "", hwnd := 0
    try {
        hwnd := WinExist("A")
        act := StrLower(WinGetProcessName("A"))
    }
    best := "", bestScore := 0, url := "", urlDone := false
    for e in USER_CAPS[k] {
        if ((e.ck != k) != dbl)                     ; 한 번 / 두 번 지정을 나눠서 찾음
            continue
        if (e.exe != "" && !InStr(";" e.exe ";", ";" act ";"))
            continue
        site := (IsSet(PROG_SITE) && PROG_SITE.Has(e.prog)) ? PROG_SITE[e.prog] : ""
        if (site != "") {
            if !urlDone
                url := BrowserUrl(hwnd), urlDone := true
            if !InStr(StrLower(url), StrLower(site))
                continue
            score := 3
        } else
            score := (e.exe != "") ? 2 : 1
        if (score > bestScore)
            best := e, bestScore := score
    }
    return best
}

; 브라우저(크롬·엣지·웨일) 주소창의 주소 - Windows UI Automation
BrowserUrl(hwnd) {
    static uia := 0, cond := 0
    if !hwnd
        return ""
    try {
        if !uia {
            uia := ComObject("{ff48dba4-60ef-4201-aa87-54103eef594e}", "{30cbe57d-d9d0-452a-ab13-7ac5ac4825ee}")
            v := Buffer(24, 0)
            NumPut("ushort", 3, v, 0), NumPut("int", 50004, v, 8)          ; ControlType = Edit
            c := 0
            ComCall(23, uia, "int", 30003, "ptr", v, "ptr*", &c)           ; CreatePropertyCondition
            cond := c
        }
        root := 0, el := 0
        ComCall(6, uia, "ptr", hwnd, "ptr*", &root)                         ; ElementFromHandle
        if !root
            return ""
        ComCall(5, root, "int", 4, "ptr", cond, "ptr*", &el)               ; FindFirst(하위) - 주소창
        ObjRelease(root)
        if !el
            return ""
        v := Buffer(24, 0)
        ComCall(10, el, "int", 30045, "ptr", v)                             ; GetCurrentPropertyValue(Value)
        ObjRelease(el)
        s := ""
        if (NumGet(v, 0, "ushort") = 8 && NumGet(v, 8, "ptr"))
            s := StrGet(NumGet(v, 8, "ptr"))
        DllCall("oleaut32\VariantClear", "ptr", v)
        return s
    }
    return ""
}

; 앱별 사이트 주소(주소에 이 글자가 들어 있을 때만 그 앱으로 봄) - [progsrc] 5번째 칸
PROG_SITE := Map()
for s in ProgSources()
    if (s[5] != "")
        PROG_SITE[s[1]] := s[5]

LoadCapsMap() {
    m := []
    try sec := IniRead(INI, "capsmap")
    catch
        return m
    for line in StrSplit(sec, "`n", "`r") {
        p := InStr(line, "=")
        if !p
            continue
        f := StrSplit(SubStr(line, p + 1), "|")
        if (f.Length >= 6 && Trim(f[1]) != "" && f[3] != "")
            m.Push({ck: StrLower(Trim(f[1])), exe: StrLower(Trim(f[2])), send: f[3], prog: f[4], keys: f[5], desc: f[6]})
    }
    return m
}

SaveCapsMap(m) {
    s := ""
    for i, e in m
        s .= i "=" e.ck "|" e.exe "|" e.send "|" e.prog "|" e.keys "|" e.desc "`n"
    try IniDelete(INI, "capsmap")
    if (s != "")
        IniWrite(RTrim(s, "`n"), INI, "capsmap")
    RegisterUserCaps()
}

; [capsmap] 을 읽어 Caps Lock + 키 를 등록 (지운 키는 끔)
RegisterUserCaps() {
    global USER_CAPS
    HotIf(UserCapsCrit)
    for k in USER_CAPS
        try Hotkey("CapsLock & " k, "Off")
    USER_CAPS := Map()
    for e in LoadCapsMap() {
        bk := CapsBaseKey(e.ck)                     ; "1 1"(두 번)도 Caps Lock & 1 로 등록
        if !USER_CAPS.Has(bk) {
            USER_CAPS[bk] := []
            try Hotkey("CapsLock & " bk, UserCapsFire.Bind(bk), "On")
        }
        USER_CAPS[bk].Push(e)
    }
    HotIf()
}

; 사용자 Caps Lock 키를 누른 횟수 (한 번/두 번 구분용)
UserCapsCnt() {
    static m := Map()
    return m
}

UserCapsFire(k, *) {
    static fns := Map()
    dbl := false
    for e in USER_CAPS[k]
        if (e.ck != k)
            dbl := true
    if !dbl {                                       ; 두 번 지정이 없는 키는 기다리지 않고 바로
        e := UserCapsMatch(k)
        if IsObject(e)
            UserCapsSend(e.send)
        return
    }
    cm := UserCapsCnt()
    cm[k] := (cm.Has(k) ? cm[k] : 0) + 1
    if !fns.Has(k)
        fns[k] := UserCapsDecide.Bind(k)
    SetTimer(fns[k], -500)                          ; 두 번째 누름을 0.5초 기다림 (Caps Lock + A A 와 같음)
    try KeyWait(k, "T2")                            ; 누르고 있는 동안의 자동 반복을 두 번으로 착각하지 않게
}

UserCapsDecide(k) {
    cm := UserCapsCnt()
    cnt := cm.Has(k) ? cm[k] : 0
    cm[k] := 0
    if (cnt >= 3) || CapsTripleBlock(k, cnt)        ; 세 번 연속 금지: 세 번 이상이면, 두 번 누름 바로 뒤 한 번도 무시
        return
    e := (cnt >= 2) ? UserCapsMatch(k, true) : ""
    if !IsObject(e)                                 ; 한 번 눌렀거나, 이 앱에 두 번 지정이 없으면 한 번 지정
        e := UserCapsMatch(k)
    if IsObject(e) {
        UserCapsSend(e.send)
        return
    }
    ; 이 앱에 두 번 지정만 있는 키(탐색기 M M 등)를 한 번 눌렀으면 원래 기본 단축키(M = 새마을금고)를 실행 - 2026-12-22
    b := (cnt >= 2 && IsObject(BuiltinSteps(k " " k))) ? k " " k : k
    if !CAPS_OFF.Has(b)
        RunBuiltinSteps(b)
}

; 겹글쇠(예: 한글 Ctrl+N, T → ^n,t)는 쉼표마다 잠깐 쉬고 차례로 입력
UserCapsSend(s) {
    global JobWb
    if RegExMatch(s, "i)^https?://") {                  ; 주소면 그 화면으로 이동 (브라우저면 지금 탭에서)
        act := ""
        try act := StrLower(WinGetProcessName("A"))
        if (act = "chrome.exe" || act = "msedge.exe" || act = "whale.exe") {
            Send "^l"
            Sleep 120
            SendText s
            Send "{Enter}"
        } else
            Run s
        return
    }
    ImeEnglish()                                        ; 모든 Caps Lock 단계 앞에 입력기를 영문으로 (한글 상태면 Key Tips 가 글자로 입력됨)
    ; Caps Lock + J 처럼 여러 기능 단계가 이어지면 끝날 때까지 진행 중 팝업 (중단 버튼)
    prog := InStr(s, "{Func ExcelJournalCheckMarks}"), fi := 0, nF := 0
    if prog {
        RegExReplace(s, "\{Func ", "", &nF)
        JobSnapshotSheets()                                     ; 중단하면 이번에 새로 생긴 시트를 지우려고 시작 때 시트 목록을 기억
        JobProgressShow("Caps Lock + J", nF)
    }
    try {
        for part in StrSplit(s, ",") {
            if RegExMatch(part, "i)^\{Sleep (\d+)\}$", &dm) {   ; 지연 단계 (Smart Actions 의 "지연"과 같음)
                Sleep Integer(dm[1])
                continue
            }
            if RegExMatch(part, "^\{Web (\w+) ([012]) (.+)\}$", &wm) {   ; 웹 주소 열기 단계 (1 새 창, 2 단독 창)
                OpenWebStep(wm[1], Integer(wm[2]), wm[3])
                continue
            }
            if RegExMatch(part, "^\{Func (\w+)(?: (.+))?\}$", &fm) {   ; 대문자아니에요 기능 단계
                try {
                    fn := %fm[1]%
                    if prog {
                        if JobAbort {                           ; 진행 중 팝업에서 [중단] → 새 시트 지우고 남은 단계 멈춤
                            JobAbortCleanup()
                            return
                        }
                        fi++
                        JobProgressStep(fi, nF, fm[1])
                    }
                    r := (fm[2] != "") ? fn(fm[2]) : fn()
                    if (r = "STOP") {                           ; 기능이 "STOP" 을 돌려주면 남은 단계는 멈춤 (2026-12-16)
                        if (prog && JobAbort)
                            JobAbortCleanup()
                        return
                    }
                } catch as err
                    MsgBox("기능을 실행하지 못했습니다: " fm[1] "`n" err.Message, "대문자아니에요", "Icon!")
                continue
            }
            if (part = "{Maximize}") {                          ; 창 최대화 단계 (지금 앞에 있는 창)
                try WinMaximize("A")
                continue
            }
            if RegExMatch(part, "^\{Run (.+)\}$", &rm) {       ; 앱 실행 단계 (Smart Actions 의 "애플리케이션"과 같음)
                try Run(rm[1])
                catch
                    MsgBox("앱을 실행하지 못했습니다.`n" rm[1], "대문자아니에요", "Icon!")
                continue
            }
            if (A_Index > 1)
                Sleep 120
            Send part
        }
    } finally {
        if prog {
            JobProgressClose()
            JobWb := ""   ; 통합 문서 연결을 놓아 줌 (붙잡고 있으면 엑셀을 닫아도 뒤에 남음)
        }
        ; 단계 중 보낸 Ctrl·Alt·Shift·Win 이 눌린 채로 남지 않게 모두 뗌 (키보드가 이상하게 입력되는 것 방지)
        Send "{Blind}{Ctrl up}{Alt up}{Shift up}{LWin up}{RWin up}"
    }
}

; 진행 중 팝업 (화면 아래쪽 가운데, 맨 위, 엑셀 창을 가리지 않게 포커스는 가져오지 않음)
JobProgressShow(title, total) {
    global JobAbort, JobGui
    JobProgressClose()
    JobAbort := false
    g := Gui("+AlwaysOnTop +ToolWindow -MinimizeBox", title " 진행 중")
    g.SetFont("s10", "맑은 고딕")
    g.AddText("w270 vMsg", "준비 중…")
    g.AddText("x+5 w55 Right vPct", "0%")
    g.AddProgress("xm w330 h14 vBar Range0-100", 0)
    g.AddText("xm w220 vSub cGray", "끝날 때까지 엑셀을 건드리지 마세요")
    b := g.AddButton("x+10 yp-4 w100 vBtn", "중단")
    b.OnEvent("Click", JobAbortClick)
    g.OnEvent("Close", (*) => (JobAbortClick(), true))      ; X 를 눌러도 중단으로
    g.Show("NoActivate Hide")
    g.GetPos(, , &w, &h)
    ; 엑셀 창이 있는 모니터의 아래쪽 가운데, 작업 표시줄에서 조금 띄움
    mon := MonitorGetPrimary()
    try {
        WinGetPos(&ex, &ey, &ew, &eh, "ahk_class XLMAIN")
        cx := ex + ew // 2, cy := ey + eh // 2
        Loop MonitorGetCount() {
            MonitorGet(A_Index, &mL, &mT, &mR, &mB)
            if (cx >= mL && cx < mR && cy >= mT && cy < mB) {
                mon := A_Index
                break
            }
        }
    }
    MonitorGetWorkArea(mon, &waL, &waT, &waR, &waB)
    g.Show("NoActivate x" (waL + (waR - waL - w) // 2) " y" (waB - h - 120))
    JobGui := g
}

JobProgressStep(i, total, f) {
    global JobGui, JobSeg
    ; 단계별 비중(%) - 정리본·모든 전표 만들기가 가장 오래 걸림
    static w := Map("ExcelJournalCheckMarks", 3, "CapsRun", 12, "ExcelJournalBuild", 85)   ; 전표 검색 시트·마지막 저장은 Key Tips 라 비중 없음 (2026-12-21)
    start := 0, sum := 0
    for k, v in w
        sum += v
    ; 앞 단계들의 비중 합 = 이 단계 시작 %. 이름을 모르는 단계는 고르게
    if w.Has(f) && (sum = 100) {
        for k in ["ExcelJournalCheckMarks", "CapsRun", "ExcelJournalBuild"] {
            if (k = f)
                break
            start += w[k]
        }
        len := w[f]
    } else
        start := (i - 1) * 100 / Max(total, 1), len := 100 / Max(total, 1)
    JobSeg := [start, len, "(" i "/" total ") " JobStepName(f) " …"]
    if !IsObject(JobGui)
        return
    try JobGui["Msg"].Text := JobSeg[3]
    JobProgressFrac(0)
}

; 지금 단계 안에서 얼마나 했는지 (0~1) → 전체 % 갱신
JobProgressFrac(frac) {
    global JobGui, JobSeg
    if !IsObject(JobGui)
        return
    p := Round(JobSeg[1] + JobSeg[2] * Min(Max(frac, 0), 1))
    try {
        JobGui["Bar"].Value := p
        JobGui["Pct"].Text := p "%"
    }
}

JobProgressClose() {
    global JobGui
    if IsObject(JobGui)
        try JobGui.Destroy()
    JobGui := ""
}

JobAbortClick(*) {
    global JobAbort, JobGui
    JobAbort := true
    try {
        JobGui["Msg"].Text := "중단하는 중… 지금 하는 일을 정리하고 멈춥니다."
        JobGui["Btn"].Enabled := false
    }
}

; Caps Lock + J 시작 때 지금 통합 문서의 시트 이름 목록을 기억
JobSnapshotSheets() {
    global JobWb, JobSheets
    JobWb := "", JobSheets := Map()
    try {
        hw := WinExist("ahk_class XLMAIN")
        xl := hw ? ExcelAppFromWindow(hw) : ""
        JobWb := xl.ActiveWorkbook
        for sh in JobWb.Sheets
            JobSheets[sh.Name] := 1
    }
}

; [중단] 뒤 정리: 시작 때 없던 시트(정리본·모든 전표·전표 검색·거래처 검색 등)를 모두 지우고 알림
JobAbortCleanup() {
    global JobWb, JobSheets
    JobProgressClose()
    n := 0
    try {
        xl := JobWb.Application
        try xl.ScreenUpdating := true
        del := []
        for sh in JobWb.Sheets
            if !JobSheets.Has(sh.Name)
                del.Push(sh)
        xl.DisplayAlerts := false
        for sh in del
            try sh.Delete(), n++
        xl.DisplayAlerts := true
    }
    MsgBox("Caps Lock + J 를 중단했습니다." (n ? "`n이번에 새로 만든 시트 " n "개를 지웠습니다." : ""), "대문자아니에요", "Iconi T8")
}

; 긴 작업 중간에 부름: [중단] 을 눌렀으면 "__ABORT__" 오류를 던짐
JobCheckAbort() {
    global JobAbort
    if JobAbort
        throw Error("__ABORT__")
}

JobStepName(f) {
    static names := Map(
        "ExcelJournalCheckMarks", "임시 행 표시 확인",
        "ExcelSaveAsBinary", ".xlsb 로 저장",
        "CapsRun", "Caps Lock + B (.xlsb 로 저장)",
        "ExcelJournalBuild", "정리본 · 모든 전표 만들기",
        "ExcelMakeSearchSheet", "전표 검색 시트 만들기",
        "ExcelMakePartnerPivot", "거래처 검색 시트 만들기",
        "ExcelSaveActive", "저장")
    return names.Has(f) ? names[f] : f
}

; 기본 단축키를 Key Tips 단계로 (대문자아니에요 탭 [불러오기] 에서 씀)
;   단계로 옮길 수 없는 부분은 "기능:함수이름" 단계 (대문자아니에요 안의 기능을 그대로 부름)
BuiltinSteps(k) {
    global targetFile
    chromeNew(u, mx := true) => "웹:크롬 새창:" u (mx ? ", 창 최대화" : "")
    t := Map(
        "e e",         "웹:크롬 새창:https://www.gosims.go.kr/hf/login/loginView.do, 창 최대화",
        "x",           "기능:ExcelNewWorkbook",
        "c c",         "실행:" KakaoExe() ", 0.3초, 0.3초, 0.3초, 기능:KakaoQRClick",
        "4",           "웹:엣지 새창:https://si4n.nhis.or.kr/jpza/JpZaa00101.do, 창 최대화",
        "tab",         chromeNew("https://hometax.go.kr"),
        "m",           chromeNew("https://biz.kfcc.co.kr/ib20/mnu/CIB000000000110?ib20_redirect_org_mnu=CIB000000000023"),
        "g",           chromeNew("https://mail.google.com/mail/u/0/#inbox"),
        "g g",         "웹:크롬 새창:https://github.com/login, 창 최대화, 0.3초, 0.3초, 0.3초, 0.3초, 0.3초, 0.3초, 0.3초, 0.3초, 0.3초, 0.3초, Alt+Shift+A, 0.3초, 0.3초, 0.3초, Right, 0.3초, 0.3초, 0.3초, 0.3초, Esc",   ; 3초(번역 창이 뜰 때까지) 기다린 뒤 저절로 뜬 번역 창으로 포커스(Alt+Shift+A = 크롬 "비활성된 대화상자에 포커스") → Right(한국어 탭 = 바로 번역 시작) → 1.2초 → Esc(창 닫기, Enter 는 영어로 되돌려서 뺌) (예비: Esc, 0.3초, Shift+F10, 0.3초, 0.3초, Up, Up, Up, 0.3초, Enter = 오른쪽 클릭 메뉴의 "한국어(으)로 번역")
        "n",           chromeNew("https://mail.naver.com/v2/folders/0/all"),
        "u",           chromeNew("https://www.youtube.com"),
        "k",           chromeNew("https://www.korail.com/ticket/main"),
        "p",           "기능:OpenSelectedPdfsPopup",
        "p p",         "기능:PdfMerge",
        "space",       "Alt, W, F, F",
        "space space", "Alt, W, N")
    k := StrLower(Trim(k))
    if !t.Has(k) || (k = "c c" && KakaoExe() = "")
        return ""
    return {keys: t[k], app: InStr(k, "space") ? "Excel" : "모두의 AI⁺⁺"}
}

; "기능" 단계 설명 (단계 편집 창·미리보기에 보임)
; 단계 "Caps Lock+": 다른 Caps Lock + 단축키를 이름으로 불러 실행 (그 단축키를 고치면 여기도 따라 바뀜, 2026-12-18)
;   예) {Func CapsRun 3} = 지금 앱의 Caps Lock + 3 단계들을 그대로 실행
CapsRun(k) {
    static depth := 0
    k := StrLower(Trim(k)), p := StrSplit(k, " ")
    e := UserCapsMatch(p[1], p.Length = 2 && p[1] = p[2])
    if !IsObject(e) {
        MsgBox("Caps Lock + " k " 단축키를 찾지 못했습니다. (지금 앱에 지정된 것만 부를 수 있음)", "대문자아니에요", "Icon! T8")
        return "STOP"
    }
    if (depth >= 3)                                           ; 서로 부르며 끝없이 도는 것을 막음
        return "STOP"
    depth++
    try UserCapsSend(e.send)
    depth--
}

; 단계 목록: 비워 둔 줄(0.3초 지연)의 "0.3초 대기" 를 회색 글자로 (보이기만, 저장·복사되는 값은 그대로, 2026-12-22)
;   getArr = 지금 단계 배열을 돌려주는 함수. NM_CUSTOMDRAW 에서 "내용" 칸(3번째 열)만 색을 바꿈
LvGrayEmptyDraw(getArr, ctl, lp) {
    p := A_PtrSize
    stage := NumGet(lp, p * 3, "uint")
    if (stage = 1)                                       ; CDDS_PREPAINT
        return 0x20                                      ; CDRF_NOTIFYITEMDRAW
    if (stage = 0x10001)                                 ; CDDS_ITEMPREPAINT
        return 0x20                                      ; CDRF_NOTIFYSUBITEMDRAW
    if (stage = 0x30001) {                               ; CDDS_SUBITEM | CDDS_ITEMPREPAINT
        offItem := (p = 8) ? 56 : 36, offClr := (p = 8) ? 80 : 48
        row := NumGet(lp, offItem, "uptr") + 1
        sub := NumGet(lp, offClr + 8, "int")
        arr := getArr()
        gray := (sub = 2 && row >= 1 && row <= arr.Length && arr[row].t = "empty")
        NumPut("uint", gray ? 0x999999 : DllCall("GetSysColor", "int", 8, "uint"), lp, offClr)   ; 회색 / 보통 글자색
        return 2                                         ; CDRF_NEWFONT
    }
    return 0
}

CapsRunDesc(k) {
    k := StrLower(Trim(k))
    for x in LoadCapsMap()
        if (x.ck = k) {
            d := RegExReplace(x.desc, "\((기능:|Key Tips).*$")
            d := RegExReplace(d, "\([^()]*(,|기능:)[^()]*\)$")
            return "Caps Lock + " KeyLabel(k) " 실행: " d
        }
    return "Caps Lock + " KeyLabel(k) " 실행"
}

BuiltinFuncDesc(name, arg := "") {
    static d := Map(
        "KakaoQRClick",      "카카오톡 로그인 창에서 [QR코드 로그인] 버튼 누르기 (이미 QR 화면이면 새로고침)",
        "RunDartEditor",     "DART 편집기 실행 + 창 최대화",
        "ExcelNewWorkbook",  "엑셀 새 통합 문서 열기 + 창 최대화 (엑셀이 켜져 있으면 그 엑셀에 추가)",
        "ExcelCopySheetsToNew", "엑셀: 선택한 시트(여러 개 가능)를 새 통합 문서로 복사 (원본은 그대로)",
        "ExcelJournalCheckMarks", "엑셀: 지금 시트 1행(임시 행)에 Caps Lock + J 표시(^번호^ ^적요^ ^거래처^ ^차변^, ^코드^ 또는 ^계정^)가 있는지 확인, 없으면 제목(한글·영어)으로 표시를 추천해 확인 팝업 → 예: 적고 계속 / 아니요: 중단",
        "ExcelJournalNames", "엑셀: 맨 끝 시트 전용 이름(분개_일자전표·C계정·금액·적요)을 바로 앞 시트(정리본)의 1행 제목으로 찾아 정의 + 정리본 필터",
        "ExcelJournalKeepYellow", "엑셀: 전표 시트에서 일자-전표가 노란 음영인 행만 남기고 삭제 + 절대값 합계 0인 계정 열은 윤곽(그룹)으로 접기(0보다 크면 그룹에서 빼고 펼침)",
        "ExcelCollapseZeroCols", "엑셀: 전표 시트에서 1행 절대값 합계가 0인 계정 열은 윤곽 그룹으로 접고, 0보다 크면 펼침",
        "ExcelJournalPrep", "엑셀: 전표 시트 준비 - 필터·윤곽 풀기, 틀 행 전표번호 비우기, 지난 결과 지우기, 틀 아래 전표번호 중복·빈칸 제거 + 오름차순 정렬",
        "ExcelMakeSearchSheet", "엑셀: 맨 끝 시트(모든 전표)를 복사해 전표 검색 시트 만들기 (제목 바로 아래 한 줄에만 수식, 일자-전표는 빈칸)",
        "ExcelJournalDropGaps", "엑셀: 맨 끝 시트(모든 전표)에서 빈 열 두 개(C열, 마지막 계정과 적요 사이)와 빈 3행을 지우고 Balance 를 계정 열만 더하게 고침",
        "ExcelMakePartnerPivot", "엑셀: 거래처 검색 시트에 피벗 테이블 (필터 C계정 · 행 일자-전표 · 열 거래처 · 값 +차변/-대변 합계)",
        "ExcelJournalBuild", "엑셀: 임시 행(1행 표시)이 있는 분개장 원본 시트를 한 번에 읽어 앱 안에서 계산 → 정리본(원장 (2))과 모든 전표(값) 시트 만들기",
        "ExcelSaveActive", "엑셀: 지금 통합 문서 저장",
        "ExcelThousandFmt", "엑셀: 블록(선택 영역)에 사용자 지정 서식 #,##0,;[Red](#,##0,);- 넣기",
        "ExcelHolidaySheet", "엑셀: '모든 전표' 시트에서 주말·공휴일(대체·임시 공휴일 포함) 전표만 남긴 시트를 같은 모양으로 만들기",
        "ExcelSelectRow", "엑셀: 지금 칸의 행 전체 선택 (Shift+Space 대신)",
        "WehagoUploadFromExplorer", "로그인해 둔 위하고 창(앱·브라우저)을 앞으로 띄우기",
        "ExcelSelSortUnique", "엑셀: 블록(선택 영역)만 첫 줄 = 제목행으로 정렬 → 중복 제거 (인자 asc 오름차순 / desc 내림차순)",
        "ExcelPrevYearEnd", "엑셀: 같은 행 숫자 셀의 전년도 말일 수식(EOMONTH)을 지금 칸에 넣고 가운데·11pt·yyyy-mm-dd·열 너비 맞춤",
        "ImeEnglish", "지금 창의 입력기를 영문으로 바꾸기 (한글 상태에서 Key Tips 가 글자로 입력되는 것 방지)",
        "ExcelMillionFmt", "엑셀: 블록(선택 영역)에 사용자 지정 서식 #,##0,,;[Red](#,##0,,);- 넣기 (백만 단위)",
        "ExcelJournalFill", "엑셀: 전표 시트에서 전표번호가 있는 행(틀 행 아래~마지막)에 Balance·계정 금액·적요 수식을 씀",
        "ExcelFormatT", "엑셀: 선택한 셀을 맑은 고딕 11 · 가운데 정렬 · 글자 빨간색 · 굵은 바깥쪽 테두리 검은색으로",
        "ExcelTextToDate", "엑셀: 선택한 칸의 글자 날짜(2018/10/02 · 2018.10.02 등)를 엑셀 날짜(yyyy-mm-dd)로 바꿈",
        "ExcelDateFind", "엑셀: 날짜 글자(2018/10/02 · 2018.10.02 등) 검색 - 블록 지정이 없으면 시트 전체, 있으면 그 안",
        "ExcelDateConvert", "엑셀: 찾은 칸을 엑셀 날짜로 바꿈",
        "ExcelDateFormat", "엑셀: 날짜 칸 서식을 yyyy-mm-dd 로 (아직 글자로 남은 날짜 칸은 날짜로 바꾼 뒤)",
        "ExcelMonthFormula", "엑셀: 임시 행의 ^d^·^D^·^M^ 로 ^M^ 열의 자료 행마다 개월 수 수식을 넣고 그 칸들을 블록 지정 (숨긴 행 포함)",
        "ExcelMonthFill", "엑셀: 임시 행의 ^d^(시작일)·^D^(끝일)·^M^(개월 수) 로 ^M^ 아래 제목 칸을 M 으로, 자료 행에 개월 수 수식 + 서식·정렬·너비 → 표시 글자 지움(빈 행이면 삭제)",
        "ExcelMonthFind", "엑셀: ^d^(시작일)·^D^(끝일) 표시 행과 ^M^ 제목 칸을 찾아 기억하고 ^d^ 열 첫 자료 칸을 고름 (^M^ 아래에 개월 수를 넣음)",
        "ExcelMonthGoEnd", "엑셀: ^D^(끝일) 열 첫 자료 칸을 고름",
        "ExcelMonthGoHead", "엑셀: ^M^ 제목 칸을 고름 (M 으로 바꿈)",
        "ExcelMonthGoFill", "엑셀: ^d^·^D^·^M^ 위치를 찾아 ^M^ 아래 채울 칸들을 블록 지정하고 수식 글자를 클립보드에 담음",
        "ExcelMonthGoMark", "엑셀: ^d^·^D^ 가 적힌 행의 칸을 고름",
        "ExcelMonthDone", "엑셀: 클립보드를 되돌리고 개월 수 첫 칸을 고름 + 알림",
        "ExcelDateBlock", "엑셀: 날짜 글자(2018/10/02 · 2018.10.02 등) 검색 후 날짜가 든 열을 첫 날짜~마지막 날짜까지 전범위 블록 지정 (다음 바꾸기 Ctrl+H 가 이 안에서만)",
        "ExcelDateDone", "엑셀: 날짜로 바뀐 칸 수 알림",
        "ExcelDateSelect", "엑셀: 바꾼 칸들을 블록 지정 + 몇 칸 바꿨는지 알림",
        "ExcelMonthCount", "엑셀: 제목 위 d(시작일)·D(끝일) 열로 고른 열에 개월 수 수식을 채우고 d·D 행 삭제",
        "ExcelColumnPercent", "엑셀: 지금 셀이 있는 열의 자료 영역을 소수점 둘째 자리 % 서식 + 오른쪽 정렬",
        "ExcelSaveAsBinary", "엑셀: 바이너리(.xlsb)가 아니면 같은 이름의 .xlsb 로 다른 이름으로 저장 (이미 .xlsb 면 건너뜀)",
        "ExplorerImagesToExcel", "탐색기: 선택한 이미지·PDF(쪽마다 이미지로 변환)를 엑셀 현재 셀부터 아래로 반 페이지 높이(12.9 cm)로 넣기",
        "OpenIU",            "더존 ERP iU 실행 + 창 최대화 (로그인 뒤 열리는 창도 최대화)",
        "PdfToMarkdown",     "탐색기·바탕화면: 선택한 PDF(여러 개 가능)를 마르크다운 앱으로 .md 변환",
        "PdfMerge",          "엣지: 지금 창의 PDF 탭 병합 / 탐색기: 선택한 PDF 병합")
    if (name = "OpenChromeProfile")
        return "크롬 '" arg "' 프로필로 새 창 열기 + 창 최대화"
    if (name = "CapsRun")
        return CapsRunDesc(arg)
    return d.Has(name) ? d[name] : name (arg != "" ? "(" arg ")" : "")
}

; 웹 주소 열기 단계: br = chrome / edge / whale / default, newWin = 1 새 창 / 2 단독 창(앱 창) (둘 다 맨 앞으로 가져옴)
OpenWebStep(br, newWin, url) {
    app := (newWin = 2)
    if (br = "default") {
        try Run(url)
        return
    }
    if newWin {
        if (br = "chrome")
            OpenInChrome(url, false, app)
        else if (br = "edge")
            OpenInEdge(url, false, app)
        else {
            whale := "C:\Program Files\Naver\Naver Whale\Application\whale.exe"
            if !FileExist(whale)
                whale := "C:\Program Files (x86)\Naver\Naver Whale\Application\whale.exe"
            OpenInBrowserWindow("whale.exe", FileExist(whale) ? whale : "whale.exe", url, false, app)
        }
        return
    }
    exe := Map("chrome", "chrome.exe", "edge", "msedge.exe", "whale", "whale.exe")[br]
    try Run(exe ' "' url '"')                           ; 새 창이 아니면 그 브라우저의 새 탭으로
    catch
        try Run(url)
}

; 파일에 이미 정의된 Caps Lock 키 (겹치지 않게 막음)
ReservedCapsKeys() {
    r := Map("f1", 1, "f2", 1, "f3", 1, "space", 1, "tab", 1)
    for row in LoadCapsHotkeys()
        if RegExMatch(row[2], "^Caps Lock \+ (\S+)", &m)
            r[StrLower(m[1])] := 1
    for k in CAPS_OFF                                  ; [삭제]한 기본 단축키는 다시 지정할 수 있음 (한 번·두 번 모두 지웠을 때)
        if r.Has(k) && CapsKeyOff(k)
            r.Delete(k)
    return r
}

; 대문자아니에요 탭에 보여 줄 사용자 지정 Caps Lock 단축키
UserCapsRows() {
    rows := []
    for e in LoadCapsMap()
        if (SubStr(e.keys, 1, 9) = "Key Tips:")              ; Key Tips 탭에서 만든 것: 작성자가 쓴 "동작" 그대로
            rows.Push(["Caps Lock", "Caps Lock + " KeyLabel(e.ck), e.desc, "Key Tips 탭에서 지정 (" e.prog ")", e])
        else
            rows.Push(["Caps Lock", "Caps Lock + " KeyLabel(e.ck), "[" e.prog "] " e.desc "  (기본: " e.keys ")", "앱 단축키 탭에서 지정", e])
    return rows
}

; "Ctrl + Shift + V" → "^+v", "Ctrl + N, T" → "^n,t" (바꿀 수 없으면 "")
ToAhkSend(keys) {
    k := keys
    if (p := InStr(k, " (또는"))
        k := SubStr(k, 1, p - 1)
    if (p := InStr(k, " / "))
        k := SubStr(k, 1, p - 1)
    names := Map("enter","{Enter}", "esc","{Esc}", "tab","{Tab}", "space","{Space}", "delete","{Delete}",
        "backspace","{BS}", "insert","{Insert}", "home","{Home}", "end","{End}", "pgup","{PgUp}", "pgdn","{PgDn}",
        "prtscn","{PrintScreen}", "←","{Left}", "→","{Right}", "↑","{Up}", "↓","{Down}",
        "+","{+}", "#","{#}", "!","{!}", "^","{^}")
    mods := Map("win","#", "ctrl","^", "alt","!", "shift","+")
    out := ""
    for part in StrSplit(k, ",") {
        part := Trim(part)
        if (part = "")
            return ""
        toks := StrSplit(part, " + ")
        m := ""
        loop toks.Length - 1 {
            t := StrLower(Trim(toks[A_Index]))
            if !mods.Has(t)
                return ""
            m .= mods[t]
        }
        last := Trim(toks[toks.Length])
        ll := StrLower(last)
        if (ll = "win" && m = "")
            key := "{LWin}"
        else if names.Has(ll)
            key := names[ll]
        else if RegExMatch(last, "i)^F([1-9]|1[0-2])$")
            key := "{" last "}"
        else if (StrLen(last) = 1 && last != " ")
            key := ll
        else
            return ""
        out .= (out = "" ? "" : ",") m key
    }
    return out
}

; ---------- 대상 프로그램 ----------
LoadTargets() {
    t := []
    for p in StrSplit(IniRead(INI, "apps", "list", "EXCEL.EXE"), "|")
        if (Trim(p) != "")
            t.Push(Trim(p))
    return t
}

SaveTargets() {
    s := ""
    for p in targets
        s .= (s = "" ? "" : "|") p
    IniWrite(s, INI, "apps", "list")
    UpdateTip()
}

UpdateTip() {
    s := ""
    for p in targets
        s .= (s = "" ? "" : ", ") p
    A_IconTip := "대문자아니에요`n대상: " (s = "" ? "(없음)" : s)
}

HasTarget(name) {
    for i, p in targets
        if (StrLower(p) = StrLower(name))
            return i
    return 0
}

IsTargetActive() {
    try {
        if HasTarget(WinGetProcessName("A")) > 0
            return true
    } catch
        return false
    ; 웹 대상 (site:주소) - 브라우저에서 그 사이트를 보고 있을 때
    for p in targets
        if (SubStr(p, 1, 5) = "site:") {
            h := ActiveSiteHost()
            return (h != "" && HasTarget("site:" h) > 0)
        }
    return false
}

; 지금 앞에 있는 브라우저 창의 사이트 주소(호스트). 창 제목이 바뀔 때만 새로 읽음
ActiveSiteHost() {
    static lastHw := 0, lastTitle := "", lastHost := ""
    try {
        hw := WinExist("A")
        p := StrLower(WinGetProcessName(hw))
        if !(p = "chrome.exe" || p = "msedge.exe" || p = "whale.exe")
            return ""
        t := WinGetTitle(hw)
    } catch
        return ""
    if (hw = lastHw && t = lastTitle)
        return lastHost
    host := ""
    if RegExMatch(BrowserUrl(hw), "i)^(?:https?://)?([^/#?\s:]+)", &m)
        host := StrLower(m[1])
    lastHw := hw, lastTitle := t, lastHost := host
    return host
}

IsExcelActive() => WinActive("ahk_exe EXCEL.EXE") ? true : false

ToggleActiveApp() {
    try
        name := WinGetProcessName("A")
    catch
        return
    if (i := HasTarget(name)) {
        targets.RemoveAt(i)
        msg := name " 을(를) 대상에서 제거했습니다."
        if shown
            HidePad()
    } else {
        targets.Push(name)
        msg := name " 을(를) 대상에 추가했습니다."
    }
    SaveTargets()
    TrayTip("대문자아니에요", msg, 1)
}

; ---------- 오토핫키 단축키 목록 ([구분, 단축키, 동작, 파일]) ----------
; Caps Lock 단축키는 고정 목록이 아니라, 목록을 열 때마다 이 파일과 같은 폴더의
; 모든 .ahk 파일을 읽어서 만듭니다. (단축키를 새로 만들거나 지우면 자동 반영)
;  - 실제로 정의된 "CapsLock & 키::" 만 목록에 나옵니다. (지운 단축키는 사라짐)
;  - 설명은 파일 맨 위의 "; Caps Lock + 키  →  설명" 줄에서 가져옵니다.
;    설명 줄이 없으면 단축키 바로 위의 주석을, 그것도 없으면 "(설명 없음)"을 보여 줍니다.
KEYPAD_HOTKEYS := [
    ["키패드",    "Caps Lock + F1",          "키패드 설정 창 열기 (⚙ 버튼과 같음)",                 A_ScriptName],
    ["키패드",    "Caps Lock + F2",          "키패드 팝업 켜기/끄기",                        A_ScriptName],
    ["키패드",    "Caps Lock + F3",          "앱/웹을 키패드 팝업 대상에 추가/제거",   A_ScriptName]
]

KeyLabel(k) {
    k := Trim(k)
    if RegExMatch(k, "^(\S+) \1$", &dm)              ; 빠르게 두 번: "a a" → "A A"
        return KeyLabel(dm[1]) " " KeyLabel(dm[1])
    return (StrLen(k) = 1) ? StrUpper(k) : StrUpper(SubStr(k, 1, 1)) SubStr(k, 2)
}

; 같은 폴더의 .ahk 파일에서 Caps Lock 단축키를 모두 읽어 옴
; ---------- 목록 제목 줄 꾸미기: 가운데 정렬, 아래 굵은 줄, 칸 사이 진한 줄 ----------
LvHeaderCenter(lv, leftCols := "") {                    ; leftCols: 왼쪽 정렬로 둘 칸 번호들 (예: [5])
    hHdr := SendMessage(0x101F, 0, 0, lv)               ; LVM_GETHEADER
    n := SendMessage(0x1200, 0, 0, hHdr)                ; HDM_GETITEMCOUNT
    hi := Buffer(A_PtrSize = 8 ? 72 : 48, 0)
    fo := (A_PtrSize = 8) ? 28 : 20                     ; HDITEM.fmt 위치
    loop n {
        NumPut("uint", 4, hi, 0)                        ; HDI_FORMAT
        SendMessage(0x120B, A_Index - 1, hi, hHdr)      ; HDM_GETITEMW
        left := false
        if IsObject(leftCols)
            for c in leftCols
                if (c = A_Index)
                    left := true
        NumPut("uint", 4, hi, 0), NumPut("int", (NumGet(hi, fo, "int") & ~3) | (left ? 0 : 2), hi, fo)   ; HDF_LEFT / HDF_CENTER
        SendMessage(0x120C, A_Index - 1, hi, hHdr)      ; HDM_SETITEMW
    }
    return hHdr
}

; 탭 이름 칸마다 진한 테두리(위·왼쪽·오른쪽)를 그림
TabBorders(g, tabCtl, names, col := "606060", selBg := "2E9E44") {
    tabCtl.Opt("+0x4000000")                            ; 탭이 테두리 위를 덮어 그리지 않게
    sc := 96 / A_ScreenDPI
    n := SendMessage(0x1304, 0, 0, tabCtl)              ; TCM_GETITEMCOUNT
    rc := Buffer(16, 0)
    out := [], rects := []
    loop n {
        SendMessage(0x130A, A_Index - 1, rc, tabCtl)    ; TCM_GETITEMRECT (탭 안 좌표)
        DllCall("MapWindowPoints", "ptr", tabCtl.Hwnd, "ptr", g.Hwnd, "ptr", rc, "uint", 2)
        l := NumGet(rc, 0, "int"), t := NumGet(rc, 4, "int"), r := NumGet(rc, 8, "int"), b := NumGet(rc, 12, "int")
        th := Max(1, Round(1 * sc) + 0)
        rects.Push({l: Round(l * sc), t: Round(t * sc), w: Round((r - l) * sc), h: Round((b - t) * sc), th: th})
        out.Push(g.Add("Text", Format("x{} y{} w{} h{} Background{}", Round(l * sc), Round(t * sc), Round((r - l) * sc), th, col)))   ; 위
        out.Push(g.Add("Text", Format("x{} y{} w{} h{} Background{}", Round(l * sc), Round(t * sc), th, Round((b - t) * sc), col)))   ; 왼쪽
        out.Push(g.Add("Text", Format("x{} y{} w{} h{} Background{}", Round(r * sc) - th, Round(t * sc), th, Round((b - t) * sc), col)))   ; 오른쪽
    }
    for c in out
        DllCall("SetWindowPos", "ptr", c.Hwnd, "ptr", 0, "int", 0, "int", 0, "int", 0, "int", 0, "uint", 0x13)
    ; 고른 탭: 녹색 바탕 (탭 위에 같은 이름의 녹색 칸을 덮음)
    g.SetFont("Bold")
    sel := g.Add("Text", "x0 y0 w10 h10 Center +0x200 Background" selBg " cFFFFFF", "")
    g.SetFont("Norm")
    SetSel(*) {
        i := tabCtl.Value
        if (i < 1 || i > rects.Length)
            return
        r := rects[i]
        sel.Text := (i <= names.Length) ? names[i] : ""
        sel.Move(r.l + r.th, r.t + r.th, r.w - 2 * r.th, r.h - r.th)
        DllCall("SetWindowPos", "ptr", sel.Hwnd, "ptr", 0, "int", 0, "int", 0, "int", 0, "int", 0, "uint", 0x13)
        sel.Redraw()
    }
    SetSel()
    return SetSel
}

; 목록의 기본 제목 줄 대신 직접 그린 제목 줄 (색·테두리를 정할 수 있게)
LvCustomHeader(g, lv, titles, bg := "DDEBF7") {
    sc := 96 / A_ScreenDPI
    lv.GetPos(&lx, &ly, &lw, &lh)
    hh := 26
    lv.Move(, ly + hh + 3, , lh - hh - 3)
    x := lx
    g.SetFont("Bold")
    out := []
    loop titles.Length {
        cw := SendMessage(0x101D, A_Index - 1, 0, lv) * sc      ; LVM_GETCOLUMNWIDTH
        if (A_Index = titles.Length)
            cw := lx + lw - x                                   ; 마지막 칸은 목록 끝까지
        out.Push(g.Add("Text", Format("x{} y{} w{} h{} Center 0x200 Border Background{}", Round(x), ly, Round(cw), hh, bg), titles[A_Index]))
        x += Round(cw)
    }
    g.SetFont("Norm")
    out.Push(g.Add("Text", Format("x{} y{} w{} h3 Background303030", lx, ly + hh, lw)))   ; 아래 굵은 줄
    return out
}

LvHeaderStyle(g, lv) {
    hHdr := LvHeaderCenter(lv)
    ; 칸 너비를 마우스로 바꾸면 줄이 어긋나므로 너비 조절을 막음 (HDS_NOSIZING)
    sfx := (A_PtrSize = 8) ? "Ptr" : ""
    try DllCall("SetWindowLong" sfx, "ptr", hHdr, "int", -16, "ptr", DllCall("GetWindowLong" sfx, "ptr", hHdr, "int", -16, "ptr") | 0x800)
    sc := 96 / A_ScreenDPI                              ; 화면 픽셀 → 창 좌표(배율 보정)
    rc := Buffer(16, 0)
    DllCall("GetWindowRect", "ptr", hHdr, "ptr", rc)
    DllCall("MapWindowPoints", "ptr", 0, "ptr", g.Hwnd, "ptr", rc, "uint", 2)
    hx := NumGet(rc, 0, "int"), hy := NumGet(rc, 4, "int")
    hw := NumGet(rc, 8, "int") - hx, hh := NumGet(rc, 12, "int") - hy
    out := []
    out.Push(g.Add("Text", Format("x{} y{} w{} h{} Background303030", Round(hx * sc), Round((hy + hh - 2) * sc), Round(hw * sc), Max(2, Round(3 * sc)))))
    ir := Buffer(16, 0)
    n := SendMessage(0x1200, 0, 0, hHdr)
    loop n - 1 {
        SendMessage(0x1207, A_Index - 1, ir, hHdr)      ; HDM_GETITEMRECT
        bx := hx + NumGet(ir, 8, "int") - 1
        out.Push(g.Add("Text", Format("x{} y{} w{} h{} Background707070", Round(bx * sc), Round(hy * sc), Max(1, Round(2 * sc)), Round(hh * sc))))
    }
    for c in out
        DllCall("SetWindowPos", "ptr", c.Hwnd, "ptr", 0, "int", 0, "int", 0, "int", 0, "int", 0, "uint", 0x13)   ; 목록 위에
    return out
}

; 실행파일 → 앱 이름 (앱 단축키 탭의 이름, 없으면 실행파일 이름)
AppNameOfExe(exe) {
    exe := StrLower(exe)
    if !IsSet(PROG_EXE)
        return exe
    for n, x in PROG_EXE
        if (x != "" && InStr(";" StrLower(x) ";", ";" exe ";"))
            return n
    return exe
}

; 대문자아니에요 탭의 [앱] 칸: 동작하는 앱 이름, 특정 앱이 아니면 모두의 AI⁺⁺
HkAppOf(h) {
    if (h.Length >= 5 && IsObject(h[5])) {
        e := h[5]
        site := (IsSet(PROG_SITE) && PROG_SITE.Has(e.prog)) ? PROG_SITE[e.prog] : ""
        return (e.exe = "" && site = "") ? "모두의 AI⁺⁺" : e.prog
    }
    return (h.Length >= 6 && h[6] != "") ? h[6] : "모두의 AI⁺⁺"
}

LoadCapsHotkeys() {
    rows := []
    loop files A_ScriptDir "\*.ahk" {
        if (StrLower(A_LoopFileExt) != "ahk")      ; 이 파일 자신(Caps Lock 단축키 포함)도 읽음
            continue
        try txt := FileRead(A_LoopFileFullPath, "UTF-8")
        catch
            continue
        desc  := Map(), order := []      ; 머리말 설명: "E E" → 설명
        found := Map(), keyOrder := []   ; 실제 단축키: "E" → 바로 위 주석
        lone := false, prevComment := ""
        curApp := "", foundApp := Map()     ; #HotIf WinActive("ahk_exe EXCEL.EXE") 아래 단축키 → 앱 이름
        loop parse txt, "`n", "`r" {
            line := A_LoopField
            if RegExMatch(line, "i)^\s*#HotIf\b(.*)$", &hm) {
                curApp := RegExMatch(hm[1], "i)ahk_exe\s+([\w.]+)", &am) ? AppNameOfExe(am[1]) : ""
                continue
            }
            if RegExMatch(line, "^\s*;\s*Caps\s*Lock\s*\+\s*([A-Za-z0-9]+(?:\s+[A-Za-z0-9]+)?)\s*→\s*(.+?)\s*$", &m) {
                k := m[1]
                if !desc.Has(StrLower(k))
                    desc[StrLower(k)] := m[2], order.Push(k)
                continue
            }
            if RegExMatch(line, "i)^\s*CapsLock\s*&\s*(\S+?)\s*::", &m) {
                k := KeyLabel(m[1])
                if !found.Has(StrLower(k))
                    found[StrLower(k)] := prevComment, keyOrder.Push(k), foundApp[StrLower(k)] := curApp
                prevComment := ""
                continue
            }
            if RegExMatch(line, "i)^\s*CapsLock\s*::")
                lone := true
            if RegExMatch(line, "^\s*;\s*(.*\S)", &m)
                prevComment := m[1]
            else if (Trim(line) != "")
                prevComment := ""
        }
        ; 키 이름순 정렬 (글자 → 숫자 → Space·Tab 등)
        sorted := []
        for grp in [1, 2, 3]
            for k in SortKeys(keyOrder)
                if (grp = (StrLen(k) > 1 ? 3 : (IsDigit(k) ? 2 : 1)))
                    sorted.Push(k)
        for k in sorted {
            n := 0
            for hk in order {
                if (StrLower(StrSplit(hk, " ")[1]) = StrLower(k)) {
                    label := ""
                    for t in StrSplit(hk, " ")
                        label .= (label = "" ? "" : " ") KeyLabel(t)
                    rows.Push(["Caps Lock", "Caps Lock + " label, desc[StrLower(hk)], A_LoopFileName, "", foundApp.Has(StrLower(k)) ? foundApp[StrLower(k)] : ""])
                    n++
                }
            }
            if (n = 0) {
                c := found[StrLower(k)]
                rows.Push(["Caps Lock", "Caps Lock + " k, (c != "" ? c : "(설명 없음)"), A_LoopFileName, "", foundApp.Has(StrLower(k)) ? foundApp[StrLower(k)] : ""])
            }
        }
        if lone
            rows.Push(["Caps Lock", "Caps Lock", "대문자 고정 켜기/끄기", A_LoopFileName])
    }
    return rows
}

SortKeys(arr) {
    s := ""
    for k in arr
        s .= (s = "" ? "" : "`n") k
    return (s = "") ? [] : StrSplit(Sort(s), "`n")
}

; Caps Lock 단축키(파일에서 읽음) + 이 프로그램의 단축키
AllHotkeys() {
    list := []
    for r in LoadCapsHotkeys()
        if !CAPS_OFF.Has(CapsRowFull(r[2]))            ; [삭제]한 기본 단축키는 목록에서 뺌 (W W 만 지웠으면 W 는 남음)
            list.Push(r)
    for r in UserCapsRows()                  ; 설정 › [앱 단축키] 에서 지정한 것
        list.Push(r)
    ; 맨 끝 순서 고정: Caps Lock + F1 → F2 → F3 → Caps Lock (단독으로 누름)
    tail := ["Caps Lock + F1", "Caps Lock + F2", "Caps Lock + F3", "Caps Lock"]
    hideTail := Map("Caps Lock + F1", 1, "Caps Lock + F2", 1, "Caps Lock + F3", 1)   ; F1~F3 은 [설정] 탭에 한 줄로 보여 주고 목록에서는 뺌
    fixed := Map()
    for h in KEYPAD_HOTKEYS                  ; F1~F3 은 설명이 있는 키패드 목록을 우선 사용
        if !CAPS_OFF.Has(CapsRowKey(h[2]))
        fixed[h[2]] := h
    rest := []
    for r in list {
        isTail := false
        for t in tail
            if (r[2] = t) {
                isTail := true
                if !fixed.Has(t)
                    fixed[t] := r
            }
        if !isTail
            rest.Push(r)
    }
    for t in tail
        if fixed.Has(t) && !hideTail.Has(t)
            rest.Push(fixed[t])
    return rest
}

; ⚙ 설정 창 (tab: 1 = 설정, 2 = 대문자아니에요, 3 = 앱 단축키 / Key Tips 는 2번 탭 아래쪽)
; Key Tips 글자 → 보낼 키:  "Alt, W, F, F" → "{Alt},w,f,f"  (Alt 를 한 번 눌렀다 떼고 차례로 누름)
; Key Tips 글자 → 보낼 키. 키 이름을 쉼표로 구분 (예: "Alt, W, F, F" → "{Alt},w,f,f", "Ctrl+Shift+S, Enter" → "^+s,{Enter}")
;   맨 앞이 글자·숫자 한 개면 Alt 를 붙임 (예: "W, F, F" = "Alt, W, F, F")
; 동작 설명에 붙일 Key Tips: 단계 나눔 표시(¦ = 키 입력 단계끼리의 경계, 저장용·보낼 키 아님)는 뺌
KeyTipsClean(lbl) => Trim(RegExReplace(RegExReplace(lbl, "\s*,\s*¦(?=\s*(,|$))", ""), "^\s*¦\s*,\s*", ""))

KeyTipsToSend(s) {
    out := ""
    for t in KeyTipsTokens(s)
        if (t != "¦")                               ; 단계 나눔 표시(¦)는 보낼 키가 아님 (2026-12-16)
            out .= (out = "" ? "" : ",") KeyTokenToSend(t)
    return out
}

KeyTipsLabel(s) {
    out := ""
    for t in KeyTipsTokens(s)
        out .= (out = "" ? "" : ", ") StrReplace(t, "|", "/")   ; | 는 ini 칸 구분자라 / 로
    return out
}

; Key Tips 를 Smart Actions 처럼 단계로 (예: 1) 키 입력: Ctrl+A, Alt, H  2) 글 입력: 맑은 고딕  3) 0.5초 지연)
KeyTipsSteps(s) {
    steps := [], keys := ""
    for t in KeyTipsTokens(s) {
        isTxt := (SubStr(t, 1, 1) = '"')
        isWait := !isTxt && RegExMatch(t, "^(\d+(?:\.\d+)?)초$")
        isApp := (SubStr(t, 1, 3) = "실행:")
        isWeb := RegExMatch(t, "^웹:(.+?):(.+)$", &wm)
        isMax := (t = "창 최대화")
        isFn := RegExMatch(t, "^기능:(\w+)(?:\((.*)\))?$", &fm)
        if (t = "¦") {                             ; 단계 나눔: 앞의 키 입력을 여기서 끊음
            if (keys != "")
                steps.Push("키 입력: " keys), keys := ""
            continue
        }
        if (isTxt || isWait || isApp || isWeb || isMax || isFn) {
            if (keys != "")
                steps.Push("키 입력: " keys), keys := ""
            SplitPath(SubStr(t, 4), &appName)
            steps.Push(isWait ? StrReplace(t, "초") "초 지연" : isApp ? "앱 실행: " appName
                : isWeb ? "웹 열기(" StrReplace(StrReplace(wm[1], "단독창", "단독 창"), "새창", "새 창") "): " wm[2] : isMax ? "창 최대화"
                : isFn ? "기능: " BuiltinFuncDesc(fm[1], fm[2]) : "글 입력: " SubStr(t, 2, StrLen(t) - 2))
        } else
            keys .= (keys = "" ? "" : ", ") t
    }
    if (keys != "")
        steps.Push("키 입력: " keys)
    out := ""
    for i, st in steps
        out .= (i = 1 ? "" : "   →   ") i ") " st
    return out
}

KeyTipsTokens(s) {
    s := Trim(s)
    toks := []
    if (s = "")
        return toks
    ; "…" 안의 글(한글·숫자 등)은 쉼표·띄어쓰기가 있어도 한 덩어리로 둠 (닫는 " 가 없으면 끝까지)
    quoted := []
    pos := 1
    while (p1 := InStr(s, '"', , pos)) {
        p2 := InStr(s, '"', , p1 + 1)
        seg := p2 ? SubStr(s, p1, p2 - p1 + 1) : SubStr(s, p1) '"'
        quoted.Push(seg)
        s := SubStr(s, 1, p1 - 1) Chr(1) quoted.Length Chr(1) (p2 ? SubStr(s, p2 + 1) : "")
        pos := p1 + StrLen(quoted.Length) + 2
    }
    raw := (InStr(s, ",") || RegExMatch(s, "실행:|웹:|창 최대화|기능:")) ? StrSplit(s, ",") : StrSplit(RegExReplace(s, "\s+", " "), " ")   ; 앱 경로·웹 단계에는 띄어쓰기가 있을 수 있음
    for t in raw {
        t := Trim(t)
        if (t = "")
            continue
        if RegExMatch(t, "^\x01(\d+)\x01$", &qm) {
            if (quoted[Integer(qm[1])] != '""')
                toks.Push(quoted[Integer(qm[1])])
            continue
        }
        if InStr(t, Chr(1)) {                             ; 키와 글이 붙어 있으면 따로 나눔
            for piece in StrSplit(RegExReplace(t, "\x01(\d+)\x01", Chr(2) "$0" Chr(2)), Chr(2)) {
                piece := Trim(piece)
                if (piece = "")
                    continue
                if RegExMatch(piece, "^\x01(\d+)\x01$", &qm)
                    toks.Push(quoted[Integer(qm[1])])
                else
                    toks.Push(KeyTokenNorm(piece))
            }
        } else                                          ; (중괄호 필수: 없으면 else 가 for 에 붙어 키가 하나도 안 들어감)
            toks.Push(KeyTokenNorm(t))
    }
    if (toks.Length && RegExMatch(toks[1], "^[A-Z0-9]$"))
        toks.InsertAt(1, "Alt")
    return toks
}

; Key Tips 글자 ↔ 단계 목록 (설정 창 단계 편집용, 전역 함수)
StepsOfKeys(s) {
    steps := [], brk := false
    for t in KeyTipsTokens(s) {
        if (t = "¦") {                             ; 단계 나눔(¦): 다음 키는 새 단계로 (2026-12-16)
            brk := true
            continue
        }
        if (SubStr(t, 1, 1) = '"')
            steps.Push({t: "text", v: SubStr(t, 2, StrLen(t) - 2)})
        else if RegExMatch(t, "^(\d+(?:\.\d+)?)초$", &dm)
            steps.Push((dm[1] + 0 = 0.3) ? {t: "empty", v: ""} : {t: "wait", v: dm[1]})   ; 0.3초 = 비워 둔 줄 (2026-12-16)
        else if (SubStr(t, 1, 3) = "실행:")
            steps.Push({t: "app", v: Trim(SubStr(t, 4))})
        else if RegExMatch(t, "^웹:(크롬|엣지|웨일|기본)( 새창| 단독창)?:(.+)$", &wm)
            steps.Push({t: "web", v: Trim(wm[3]), br: wm[1], nw: wm[2] = " 단독창" ? 2 : wm[2] != "" ? 1 : 0})
        else if (t = "창 최대화")
            steps.Push({t: "max", v: ""})
        else if RegExMatch(t, "^기능:(\w+)(?:\((.*)\))?$", &fm)
            steps.Push({t: "func", v: fm[1], a: fm[2]})
        else if (!brk && steps.Length && steps[steps.Length].t = "key")
            steps[steps.Length].v .= ", " t                 ; 이어지는 키는 한 단계로 묶음 (Logi 의 "키 입력")
        else
            steps.Push({t: "key", v: t})
        brk := false
    }
    return steps
}

StepsJoinKeys(steps) {
    out := "", prevKey := false
    for st in steps {
        if (st.t = "empty") {                               ; 비워 둔 단계(종류·내용 없음) = 0.3초 지연 (2026-12-16)
            out .= (out = "" ? "" : ", ") "0.3초", prevKey := false
            continue
        }
        if (st.t = "key" && prevKey)                        ; 키 입력 단계가 연달아 있으면 나눔 표시(¦)를 넣어 단계가 합쳐지지 않게 (2026-12-16)
            out .= ", " "¦"
        prevKey := (st.t = "key")
        v := (st.t = "text") ? '"' st.v '"' : (st.t = "wait") ? st.v "초" : (st.t = "app") ? "실행:" st.v
            : (st.t = "web") ? "웹:" st.br (st.nw = 2 ? " 단독창" : st.nw ? " 새창" : "") ":" st.v : (st.t = "max") ? "창 최대화"
            : (st.t = "func") ? "기능:" st.v (st.a != "" ? "(" st.a ")" : "") : st.v
        out .= (out = "" ? "" : ", ") v
    }
    return out
}

; 키 이름 하나를 보기 좋게 (lalt → Alt, control → Ctrl, w → W, Ctrl+s → Ctrl+S)
KeyTokenNorm(t) {
    if (SubStr(t, 1, 1) = '"')                         ; "…" 글 덩어리는 그대로
        return t
    if (SubStr(t, 1, 3) = "실행:")                       ; 앱 실행 단계 (예: 실행:C:\Windows\notepad.exe)
        return "실행:" Trim(SubStr(t, 4))
    if (SubStr(t, 1, 2) = "웹:" || Trim(t) = "창 최대화" || SubStr(t, 1, 3) = "기능:")   ; 웹 주소 열기 / 창 최대화 / 대문자아니에요 기능
        return Trim(t)
    if RegExMatch(t, "^(\d+(?:\.\d+)?)\s*초$", &dm)    ; 지연 단계 (예: 0.5초)
        return dm[1] "초"
    if (t = "+")
        return "+"
    if (InStr(t, "+") && StrLen(t) > 1) {
        arr := StrSplit(t, "+")
        key := arr.Pop()
        if (key = "")
            key := "+"
        out := ""
        for m in arr
            if (m != "")
                out .= KeyName1(m) "+"
        return out KeyName1(key)
    }
    return KeyName1(t)
}

KeyName1(k) {
    static m := Map("lalt", "Alt", "ralt", "Alt", "alt", "Alt", "lcontrol", "Ctrl", "rcontrol", "Ctrl", "control", "Ctrl",
        "ctrl", "Ctrl", "lctrl", "Ctrl", "rctrl", "Ctrl", "lshift", "Shift", "rshift", "Shift", "shift", "Shift",
        "lwin", "Win", "rwin", "Win", "win", "Win", "escape", "Esc", "esc", "Esc", "return", "Enter", "enter", "Enter",
        "space", "Space", "spc", "Space", ",", "Comma", "comma", "Comma")
    k := Trim(k)
    if m.Has(StrLower(k))
        return m[StrLower(k)]
    if (StrLen(k) = 1)
        return StrUpper(k)
    return StrUpper(SubStr(k, 1, 1)) SubStr(k, 2)
}

; 키 이름 하나 → AHK Send 표기 (쉼표는 보낼 키 구분자라 {vkBC} 로)
KeyTokenToSend(t) {
    static mods := Map("Ctrl", "^", "Alt", "!", "Shift", "+", "Win", "#")
    if (SubStr(t, 1, 3) = "실행:")                       ; 앱 실행 단계 → {Run 경로} (UserCapsSend 에서 실행)
        return "{Run " Trim(SubStr(t, 4)) "}"
    if RegExMatch(t, "^웹:(크롬|엣지|웨일|기본)( 새창| 단독창)?:(.+)$", &wm)   ; 웹 주소 열기 → {Web chrome 1 주소}
        return "{Web " Map("크롬", "chrome", "엣지", "edge", "웨일", "whale", "기본", "default")[wm[1]] " " (wm[2] = " 단독창" ? 2 : wm[2] != "" ? 1 : 0) " " Trim(wm[3]) "}"
    if (t = "창 최대화")                                   ; 창 최대화 → {Maximize}
        return "{Maximize}"
    if RegExMatch(t, "^기능:(\w+)(?:\((.*)\))?$", &fm)   ; 대문자아니에요 기능 → {Func 이름 인자}
        return "{Func " fm[1] (fm[2] != "" ? " " fm[2] : "") "}"
    if RegExMatch(t, "^(\d+(?:\.\d+)?)초$", &dm)        ; 지연 단계: 0.5초 → {Sleep 500} (UserCapsSend 에서 기다림)
        return "{Sleep " Round(dm[1] * 1000) "}"
    if (SubStr(t, 1, 1) = '"' && StrLen(t) >= 2) {      ; "한글 abc 123 !@#" → 글자를 그대로 입력 (한/영 상태와 관계없이)
        out := "", body := SubStr(t, 2, StrLen(t) - 2), i := 1
        while (i <= StrLen(body)) {
            c := Ord(SubStr(body, i))                   ; 이모지처럼 두 칸짜리 글자도 한 글자로
            out .= Format("{{}U+{:04X}{}}", c)
            i += (c > 0xFFFF) ? 2 : 1
        }
        return out
    }
    pre := "", key := t
    if (InStr(t, "+") && StrLen(t) > 1) {
        arr := StrSplit(t, "+")
        key := arr.Pop()
        if (key = "")
            key := "+"
        for m in arr
            if mods.Has(m)
                pre .= mods[m]
    }
    if (key = "Comma" || key = ",")
        k := "{vkBC}"
    else if (StrLen(key) = 1)
        k := RegExMatch(key, "^[A-Za-z0-9]$") ? StrLower(key) : "{" key "}"
    else if (key = "Win")
        k := "{LWin}"
    else
        k := "{" key "}"
    return pre k
}

; 설정 창의 글자: 일반 Text 대신 테두리 없는 읽기 전용 Edit 로 만들어 마우스로 드래그해 선택·복사(Ctrl+C)할 수 있게 함
SelText(g, opts, txt := "") {
    lines := RegExMatch(opts, "(^|\s)h\d") ? " Multi -VScroll" : (StrLen(txt) > 60 ? " Multi -VScroll r2" : " r1")
    return g.Add("Edit", opts lines " ReadOnly -E0x200 -TabStop -WantReturn", txt)
}

OpenSettings(tab := 1) {
    global SETDEL
    global tdlg
    if IsObject(tdlg) {
        try tdlg.Destroy()
        tdlg := 0
    }
    dlg := Gui("+AlwaysOnTop", "대문자아니에요 - 설정")
    dlg.SetFont("s10", "맑은 고딕")

    ; 창 높이를 화면(작업 표시줄 제외)에 맞춤 - 화면보다 길면 아래쪽(Key Tips·저장 버튼)이 잘려 보이지 않음
    try {
        MonitorGetWorkArea(MonitorGetPrimary(), , &waT, , &waB)
        tabH := Max(560, Min(900, Round((waB - waT) * 96 / A_ScreenDPI) - 140))
    } catch
        tabH := 760
    shrink := 900 - tabH
    tabs := dlg.Add("Tab3", "w780 h" tabH, ["설정", "대문자아니에요", "앱/웹 단축키"])   ; Key Tips 는 대문자아니에요 탭 아래쪽에 합침
    tabs.UseTab(1)
    chkOn := dlg.Add("CheckBox", "w460 Hidden" (enabled ? " Checked" : ""), "키패드 팝업 사용 (Caps Lock + F2)")   ; 화면에서 뺌 (위치 기준·값 유지용)
    chkOn.GetPos(&tx, &ty) ; 탭 안쪽 왼쪽 위 (이후 컨트롤의 기준 x, 두 번째 탭의 시작 y)
    xm := "x" tx

    ; 키패드 단축키 F1~F3 을 한 줄로 나란히
    ;   체크 = 사용, 체크 해제 = 끔 ([저장] 때 대문자아니에요.ini [capsoff] 에 기록)
    fChk := []
    for fi, fx in [["Caps Lock + F1", "설정 창 열기", "f1"], ["Caps Lock + F2", "키패드 켜기/끄기", "f2"], ["Caps Lock + F3", "대상에 추가/제거", "f3"]] {
        fChk.Push(dlg.Add("CheckBox", "x" (tx + (fi - 1) * 250) " y" (ty + 3) " w18 h18" (CAPS_OFF.Has(fx[3]) ? "" : " Checked") (fi = 1 ? " Hidden" : ""), ""))   ; F1(설정 창)은 끌 일이 없어 체크박스를 숨김
        SelText(dlg, "x+4 y" ty " w110 c0B6E99", fx[1])
        SelText(dlg, "x+0 yp w115", fx[2])
    }
    tgGrp := dlg.Add("GroupBox", xm " y" (ty + 34) " w480 h290 Section", "대상 앱/웹")   ; y 를 꼭 지정 (안 하면 탭 아래 바깥으로 밀려 안 보임)
    SelText(dlg, "xs+10 ys+22 w460", "키패드 팝업을 띄울 앱/웹을 체크하세요. (웹은 탭 하나뿐인 단독 창만)")
    lv := dlg.Add("ListView", "xs+10 y+6 w460 r10 Checked -Multi", ["앱/웹", "구분", "창 제목"])
    lvKeys := []                                       ; 줄마다 저장할 값 (앱 = 실행파일, 웹 = site:주소)
    tgSeen := Map()
    tgApps := TaskbarApps()
    tgWebs := Map()                                    ; 접속 중인 사이트 주소 → 창 제목
    for tgId, tgU in OpenBrowserUrls()
        if RegExMatch(tgU, "i)^(?:https?://)?([^/#?\s:]+)", &tgM) && !tgWebs.Has(StrLower(tgM[1])) {
            tgT := ""
            try tgT := WinGetTitle(tgId)
            tgWebs[StrLower(tgM[1])] := tgT
        }
    for tgP in targets {                               ; 이미 고른 것 (체크)
        tgK := StrLower(tgP), tgSeen[tgK] := 1
        if (SubStr(tgK, 1, 5) = "site:") {
            tgH := SubStr(tgK, 6)
            lv.Add("Check", tgH, "웹", tgWebs.Has(tgH) ? tgWebs[tgH] : "(접속 중 아님)")
        } else
            lv.Add("Check", tgP, "앱", tgApps.Has(tgK) ? tgApps[tgK].title : RunningTitle(tgP))
        lvKeys.Push(tgP)
    }
    for tgK, tgX in tgApps                             ; 작업 표시줄의 앱
        if !tgSeen.Has(tgK)
            tgSeen[tgK] := 1, lv.Add("", tgK, "앱", tgX.title), lvKeys.Push(tgK)
    for tgH, tgT in tgWebs                             ; 접속 중인 웹
        if !tgSeen.Has("site:" tgH)
            tgSeen["site:" tgH] := 1, lv.Add("", tgH, "웹", tgT), lvKeys.Push("site:" tgH)
    lv.ModifyCol(1, 160), lv.ModifyCol(2, 50), lv.ModifyCol(3, 230)
    LvHeaderCenter(lv)                                ; 제목 줄 가운데 정렬
    ; 실행파일 이름 직접 추가 칸은 뺌 (안쪽 처리용으로만 숨겨 둠)
    ed := dlg.Add("Edit", "xp yp w1 h1 Hidden")
    btnAdd := dlg.Add("Button", "xp yp w1 h1 Hidden", "")
    ; 묶음 테두리가 목록과 겹치지 않게 목록 아래 끝 + 여백까지 늘림
    lv.GetPos(, &tgLy, , &tgLh)
    tgGrp.GetPos(, &tgGy)
    tgGrp.Move(, , , tgLy + tgLh + 12 - tgGy)
    tgGrp.GetPos(, &tgGy, , &tgGh)

    ; "모양" 묶음은 탭 맨 아래에 붙임 (크기는 안쪽 칸에 맞춰 아래에서 다시 정함)
    tabs.GetPos(, &shTy, , &shTh)
    shGrp := dlg.Add("GroupBox", xm " y" (shTy + shTh - 175) " w480 h160 Section", "모양")
    shC := []
    shC.Push(SelText(dlg, "xs+10 ys+26 w90", "투명도"))
    ; 왼쪽 = 더 투명, 오른쪽 = 더 진하게. 움직이는 즉시 팝업에 적용(미리보기)
    sl := dlg.Add("Slider", "x+5 yp-4 w280 Range60-255 ToolTip", ALPHA)
    slv := SelText(dlg, "x+8 yp+4 w90", "불투명 " Round(ALPHA / 255 * 100) "%")
    sl.OnEvent("Change", PreviewAlpha)
    shC.Push(sl, slv)
    shC.Push(SelText(dlg, "xs+10 y+18 w90", "눌린 키 색상"))
    colorNames := ["파랑", "초록", "노랑", "주황", "빨강", "보라"]
    colorCodes := ["1E90FF", "2EAD4B", "FFD400", "FF8C00", "E53935", "8E44AD"]
    sel := 1
    for i, c in colorCodes
        if (c = PRESSED)
            sel := i
    dd := dlg.Add("DropDownList", "x+5 yp-4 w120 Choose" sel, colorNames)
    dd.OnEvent("Change", PreviewColor)
    shC.Push(dd)
    ; 바탕색·글자(숫자)색 - [변경…] 을 누르면 색 고르기 창
    pickBg := [NORMAL], pickTxt := [KEY_TXT]
    shC.Push(SelText(dlg, "xs+10 y+16 w90", "바탕색"))
    swBg := dlg.Add("Progress", "x+5 yp-2 w40 h22 -Theme Border c" NORMAL, 100)   ; 탭 안에서는 Text 바탕색이 안 칠해져 Progress 로 색 칸을 만듦
    shC.Push(swBg)
    shC.Push(dlg.Add("Button", "x+8 yp-3 w80", "변경…"))
    shC[shC.Length].OnEvent("Click", (*) => PickPadColor("bg"))
    shC.Push(SelText(dlg, "x+30 yp+5 w90", "글자·숫자색"))
    swTxt := dlg.Add("Progress", "x+5 yp-2 w40 h22 -Theme Border c" KEY_TXT, 100)
    shC.Push(swTxt)
    shC.Push(dlg.Add("Button", "x+8 yp-3 w80", "변경…"))
    shC[shC.Length].OnEvent("Click", (*) => PickPadColor("txt"))
    ; 테두리가 안쪽 칸과 겹치지 않게 크기를 맞추고, 아래 끝은 탭 바닥 위에 붙임
    shR := 0, shB := 0
    for c in shC {
        c.GetPos(&shX1, &shY1, &shW1, &shH1)
        shR := Max(shR, shX1 + shW1), shB := Max(shB, shY1 + shH1)
    }
    shGrp.GetPos(&shGx, &shGy)
    shGh := shB + 14 - shGy
    shD := (shGy + shGh) - (shTy + shTh - 15)          ; 아래로 넘친 만큼 위로 올림
    shGrp.Move(, shGy - shD, shR + 14 - shGx, shGh)
    if shD
        for c in shC {
            c.GetPos(&shX1, &shY1)
            c.Move(, shY1 - shD)
        }


    ; 오른쪽: 키패드 팝업 미리보기 (초기화된 크기·모양 그대로)
    pvX := tx + 505, pvY := ty + 44, pvW := 230, pvH := Round(230 * 325 / 260)
    SelText(dlg, "x" pvX " y" (ty + 34 - 4) " w" pvW " h20", "미리보기")
    ; 미리보기는 그림(비트맵)으로 그려서 붙임 - 탭 안에서는 글자 칸 바탕색이 제대로 칠해지지 않아서
    pvPic := dlg.Add("Picture", Format("x{} y{} w{} h{} Border", pvX, pvY + 18, pvW, pvH))   ; Border = 바깥 가는 테두리
    PvPaint()
    btnReset := dlg.Add("Button", Format("x{} y{} w150", pvX + (pvW - 150) // 2, pvY + 18 + pvH + 10), "크기·위치 초기화")   ; 미리보기 바로 아래, 가운데
    btnReset.OnEvent("Click", ResetPreview)

    ; ----- 대문자아니에요 탭 -----
    tabs.UseTab(2)
    ; y를 꼭 지정: 지정하지 않으면 첫 탭 맨 아래 컨트롤 밑에 놓여 탭 밖으로 밀려나 보이지 않음
    SelText(dlg, xm " y" ty " w480", "Caps Lock 단축키는 이 파일과 같은 폴더의 .ahk 파일에서 자동으로 읽어 옵니다.")
    ; [검색] 칸은 뺌 (안쪽 처리용으로만 숨겨 둠 - 늘 빈칸 = 전체 표시)
    cnt := SelText(dlg, xm " y+13 w120", "")
    flt := dlg.Add("Edit", "xp yp w1 h1 Hidden")
    btnDown := dlg.Add("Button", "x" (tx + 740 - 185) " yp-4 w90", "다운로드 ▾")   ; 목록 오른쪽 끝에 맞춤   ; [다시 읽기]는 뺌 - 저장·삭제 때 목록이 자동으로 새로 채워짐
    btnDown.OnEvent("Click", ShowDownloadMenu)
    ; [불러오기] 버튼은 뺌 - 줄을 체크하면 바로 불러옴 (한 번에 한 줄만 체크). 그 자리에 [삭제] (2026-12-15)
    btnImp := dlg.Add("Button", "x+5 w90", "삭제")      ; 체크한 줄(불러온 단축키) 삭제
    btnImp.OnEvent("Click", DelHotkey)
    ; [불러오기 취소] 버튼도 뺌 - 체크를 풀면 불러오기 취소 (2026-12-15)
    ; [복사후수정] 버튼은 뺌 (2026-12-16, 사용자 요청)
    hlv := dlg.Add("ListView", xm " y+10 w740 h" Max(120, 275 - shrink) " ReadOnly Grid Checked -Hdr +0x4000000", ["", "대문자아니에요", "앱/웹", "대문자는 Shift로"])   ; 왼쪽 체크박스: 체크한 줄만 삭제·다운로드
    hkList := AllHotkeys()
    hkShown := []                                       ; 목록에 보이는 줄 (검색 결과) 순서
    hlv.OnNotify(-155, (ctl, lp) => (NumGet(lp, A_PtrSize * 3, "ushort") = 0x2E ? (SetTimer(DelHotkey, -10), 1) : 0))   ; LVN_KEYDOWN: Delete 키 = 삭제
    hlv.OnEvent("ContextMenu", HkRowMenu)               ; 오른쪽 클릭: 복사
    global SET_HKCOPY := {hwnd: hlv.Hwnd, copy: HkCopyRows}   ; 목록에 커서가 있을 때 Ctrl+C (SettingsDelKey 에서도 받음)
    hkBulk := [0]                                       ; 목록을 한꺼번에 채우거나 전체 체크하는 동안(이 시각까지)은 체크 → 불러오기를 하지 않음
    hkLoaded := [""]                                    ; 체크해서 불러온 줄 (체크를 풀면 불러오기 취소)
    flt.OnEvent("Change", FillHotkeys)
    hkAll := ""
    hSort := [0, 2]                                     ; 정렬: [1] 0 = 기본 순서, 1 = 오름차순, -1 = 내림차순 / [2] 기준 칸 (2 대문자아니에요, 3 앱/웹)
    hdrs := ""
    FillHotkeys()
    hdrs := LvCustomHeader(dlg, hlv, ["", "대문자아니에요", "앱/웹", "대문자는 Shift로"])   ; 제목 줄: 색 칸, 가운데 정렬, 굵게, 진한 테두리 + 아래 굵은 줄
    ; 제목 줄 첫 칸 = 전체 체크
    hdrs[1].GetPos(&ax, &ay, &aw, &ah)
    hdrs[1].Opt("+0x4000000")                           ; WS_CLIPSIBLINGS: 위에 놓인 체크박스를 덮어 그리지 않게
    hkAll := dlg.Add("CheckBox", Format("x{} y{} w13 h13 BackgroundDDEBF7 Hidden", Round(ax + (aw - 13) / 2), Round(ay + (ah - 13) / 2)), "")   ; (한 줄만 체크하므로 전체 체크는 숨김)
    DllCall("SetWindowPos", "ptr", hkAll.Hwnd, "ptr", 0, "int", 0, "int", 0, "int", 0, "int", 0, "uint", 0x3)   ; 맨 위로 (HWND_TOP, 크기·위치 그대로)
    hkAll.OnEvent("Click", (*) => (hkBulk[1] := A_TickCount + 500, hlv.Modify(0, hkAll.Value ? "Check" : "-Check"), HkCntUpd()))
    hlv.OnEvent("ItemCheck", HkItemCheck)               ; 체크 = 불러오기 / 체크 해제 = 불러오기 취소 (+ 개수 갱신)
    ; [대문자아니에요] 제목 클릭 = 오름차순 ▲ / 내림차순 ▼ (이 칸만)
    hdrs[2].Opt("+0x100")                               ; SS_NOTIFY (클릭 받기)
    hdrs[2].OnEvent("Click", HSortClick.Bind(2))
    hdrs[3].Opt("+0x100")                               ; [앱/웹] 제목도 클릭하면 정렬 (2026-12-16)
    hdrs[3].OnEvent("Click", HSortClick.Bind(3))

    ; ----- 앱 단축키 탭 (MS·구글·한컴 + Caps Lock 지정) -----
    tabs.UseTab(3)
    SelText(dlg, xm " y" ty " w55", "앱/웹")
    ddPg := dlg.Add("DropDownList", "x+0 yp-3 w220", ["All"])
    pcnt := SelText(dlg, "x+15 yp+3 w260", ""), pTot := [0]
    pgEd := dlg.Add("Edit", "xp yp w10 Hidden")         ; (앱 검색 칸 - 화면에서 뺌, 내부용)
    pflt := dlg.Add("Edit", "xp yp w10 Hidden")         ; (단축키 검색 칸 - 화면에서 뺌, 내부용)
    pgEd.OnEvent("Change", CoChanged)
    plv := dlg.Add("ListView", xm " y+10 w750 h" Max(300, 680 - shrink) " -Multi ReadOnly Grid Checked -Hdr +0x4000000",
        ["번호", "앱/웹", "기능", "shortcuts/keytips"])   ; 체크박스 = 삭제할 단축키 고르기
    plv.ModifyCol(1, "70 Integer Center"), plv.ModifyCol(2, 125), plv.ModifyCol(3, 335), plv.ModifyCol(4, 195)
    pHdrs := LvCustomHeader(dlg, plv, ["번호", "앱/웹", "기능", "shortcuts/keytips"])   ; 제목 줄: 테두리 + 아래 굵은 줄 (다른 목록과 같은 모양)
    ; 제목 줄 번호 칸 왼쪽 = 전체 체크
    pHdrs[1].GetPos(&pax, &pay, , &pah)
    pHdrs[1].Opt("+0x4000000")
    pAll := dlg.Add("CheckBox", Format("x{} y{} w13 h13 BackgroundDDEBF7", pax + 6, Round(pay + (pah - 13) / 2)), "")
    DllCall("SetWindowPos", "ptr", pAll.Hwnd, "ptr", 0, "int", 0, "int", 0, "int", 0, "int", 0, "uint", 0x3)
    pAll.OnEvent("Click", (*) => (plv.Modify(0, pAll.Value ? "Check" : "-Check"), SetTimer(PCntUpd, -30)))
    ; 제목 클릭 = 그 칸 기준 오름차순 ▲ / 내림차순 ▼ 정렬 (번호 칸은 제외)
    pSort := [0, 1], pTitles := ["번호", "앱/웹", "기능", "shortcuts/keytips"]
    loop 3 {
        pHdrs[A_Index + 1].Opt("+0x100")                                ; SS_NOTIFY (클릭 받기)
        pHdrs[A_Index + 1].OnEvent("Click", PSortClick.Bind(A_Index + 1))
    }
    plv.GetPos(&pvLx, &pvLy, &pvLw, &pvLh)              ; 제목 줄을 붙인 뒤라 아래 칸은 목록 끝 기준으로
    pupd := SelText(dlg, xm " y" (pvLy + pvLh + 8) " w1 Hidden", "")              ; (업데이트 상태 글 - 화면에서 뺌)
    pBtnW := 170 + 100 + 150 + 170 + 80 + 10 * 4           ; 아래 버튼 5개 + 사이 간격 → 목록 너비 가운데에 맞춤 (2026-12-15)
    btnPMng := dlg.Add("Button", "x" (pvLx + Max(0, (pvLw - pBtnW) // 2)) " yp-4 w170", "앱/웹 단축키 추가/제거")
    btnPMng.OnEvent("Click", (*) => ProgManageDlg(dlg.Hwnd, ProgChanged))
    btnPDown := dlg.Add("Button", "x+10 w100", "다운로드 ▾")
    btnPDown.OnEvent("Click", ProgDownloadMenu)
    btnPDel := dlg.Add("Button", "x+10 w150", "체크한 단축키 삭제")
    btnPDel.OnEvent("Click", DelProgShortcuts)
    SETDEL := {hwnd: dlg.Hwnd, tabs: tabs, del3: DelProgShortcuts}   ; Delete 키 = 체크한 단축키 삭제 (탭 어디에 커서가 있어도 - SettingsDelKey)
    ; [대문자아니에요로 보내기] · [해제] 는 [체크한 단축키 삭제] 오른쪽 같은 줄에 (2026-12-15, 사용자 요청)
    btnAssign := dlg.Add("Button", "x+10 yp w170", "대문자아니에요로 보내기")
    btnAssign.OnEvent("Click", SendToKt)                ; (예전 [지정] = AssignCaps 는 쓰지 않음)
    btnRemove := dlg.Add("Button", "x+10 yp w80", "해제")
    btnRemove.OnEvent("Click", RemoveCaps)
    btnUpd := dlg.Add("Button", "x+10 yp w110 Hidden", "온라인 업데이트")   ; (화면에서 뺌)
    btnUpd.OnEvent("Click", UpdateProg)
    ShowUpdState()
    SelText(dlg, xm " y+10 w750", "목록에서 하나를 고르고 [대문자아니에요로 보내기]를 누르면 [대문자아니에요] 탭 아래 칸에 채워집니다. "
        . "그곳에서 Caps Lock + 키·단계를 마저 고친 뒤 [저장]하세요.")
    pinfo := SelText(dlg, xm " y+6 w750", "")               ; 해제 결과 등 안내 (설명 줄 아래)
    ; [Caps Lock +] · [보낼 키] 칸은 화면에서 뺌 (2026-12-15, 사용자 요청) - 안쪽 처리용으로만 숨겨 둠
    ckEd := dlg.Add("Edit", "xp yp w1 h1 Hidden Limit5 -TabStop")
    sdEd := dlg.Add("Edit", "xp yp w1 h1 Hidden -TabStop")
    ddPg.OnEvent("Change", PgChanged)
    pflt.OnEvent("Change", FillProg)
    plv.OnEvent("ItemSelect", ProgSelected)
    plv.OnEvent("ItemCheck", (*) => SetTimer(PCntUpd, -30))    ; 체크할 때마다 체크 개수 갱신
    shownRows := []
    pgMatch := Map(), pgInst := Map()
    CoChanged()

    ; ----- Key Tips 탭 (Alt 다음에 차례로 누르는 리본 메뉴 키) -----
    ; 지금은 대상(앱 또는 웹 화면)을 고르는 부분만 있음. 고른 대상은 대문자아니에요.ini [keytips] 에 저장
    tabs.UseTab(2)                                     ; 대문자아니에요 탭 아래쪽
    hlv.GetPos(, &hvy, , &hvh)
    ktHdY := hvy + hvh + 14
    SelText(dlg, xm " y" ktHdY " w300 h20", "■ shortcuts/keytips에 Caps Lock+ 적용")   ; 일반 글씨
    ; (A) 대상(앱/웹 화면 선택)은 화면에서 뺌 - (B) 에서 앱을 고르면 앱, (C)·(E) 를 쓰면 웹 화면으로 자동 판단
    ktApp := dlg.Add("Radio", "xp y+0 w1 h1 Hidden Group Checked", "앱")
    ktWeb := dlg.Add("Radio", "xp yp w1 h1 Hidden", "웹 화면")
    SelText(dlg, "x" (tx + 305) " y" (ktHdY - 2) " w40", "대상")   ; 제목 · (A) 대상 · (J) 를 한 줄에
    ktPg := dlg.Add("DropDownList", "x+0 yp-3 w170", ["(고르세요)"])
    ; (C) 웹 화면 · (D) 새로 고침은 화면에서 뺌 (안쪽 처리용으로만 숨겨 둠)
    ktWin := dlg.Add("DropDownList", "xp yp w1 Hidden", ["(브라우저 창이 없습니다)"])
    ktRef := dlg.Add("Button", "xp yp w1 h1 Hidden", "")
    ; (E) 사이트도 화면에서 뺌 - 앱과 웹을 똑같이 (A) 대상 목록에서 고름 (웹 앱은 등록된 사이트로 동작)
    ktSite := dlg.Add("Edit", "xp yp w1 h1 Hidden")
    ktInfo := SelText(dlg, xm " y+28 w740 h1 Hidden", "")   ; 안내 줄은 화면에서 뺌 (경고는 알림으로)
    ; 왼쪽: Key Tips 입력 / 오른쪽: Caps Lock 단축키
    ; (F)·(I) 묶음 상자는 뺌 - (G) 동작 · (J) Caps Lock + 를 한 줄로
    ktGrp := dlg.Add("GroupBox", xm " y+6 w365 h26 Hidden Section", "")
    SelText(dlg, "xs ys+3 w70", "동작")
    ktName := dlg.Add("Edit", "x+0 yp-3 w670")   ; (J)를 제목 줄로 옮겨 넓게
    SendMessage(0x1501, 1, StrPtr("대문자아니에요 탭 [동작] 칸에 그대로 보일 설명"), ktName)   ; 안내 글(빈 칸일 때)
    dlg.Add("GroupBox", "xs+385 ys w355 h26 Hidden Section", "")
    SelText(dlg, "x" (tx + 535) " y" (ktHdY - 2) " w105", "Caps Lock +")   ; 같은 줄 오른쪽
    ktCk := dlg.Add("Edit", "x+0 yp-3 w80 Limit5")
    ktSend := SelText(dlg, "xs+12 y+12 w225 Hidden", "")   ; (보낼 키 미리보기 - 화면에서 뺌)
    ktGrp.GetPos(, &kgy, , &kgh)
    ; (H) Key Tips 칸은 뺌 (안쪽 처리용으로만 숨겨 둠) - 대신 단계 편집을 이 탭 안에 펼침
    stY := kgy + kgh + 10
    ktKeys := dlg.Add("Edit", xm " y" stY " w1 h1 Hidden")
    stArr := [], stBusy := [false]                     ; 단계 목록 (ktKeys 와 늘 같은 내용)
    stLvH := Max(184, shTy + shTh - 15 - stY - 8 - 62)   ; 탭 바닥까지 남는 높이를 단계 목록에 씀 (아래 버튼 두 줄 자리 빼고)
    stLv := dlg.Add("ListView", xm " y" stY " w740 h" stLvH " -Multi Grid -Hdr +0x4000000", ["번호", "종류", "내용"])   ; ([단계 결합] 을 빼면서 체크박스도 뺌 2026-12-18)
    stLv.ModifyCol(1, 60), stLv.ModifyCol(2, 75), stLv.ModifyCol(3, 580)
    LvCustomHeader(dlg, stLv, ["번호", "종류", "내용"])   ; 제목 줄: 가운데 정렬 + 테두리 + 아래 굵은 줄 (위 단축키 목록과 같은 모양)
    stLv.OnEvent("DoubleClick", StEdit)
    stLv.OnNotify(-12, LvGrayEmptyDraw.Bind(() => stArr))   ; 빈 줄의 "0.3초 대기" 를 회색으로 (2026-12-22)
    stLv.OnNotify(-109, (ctl, lp) => (SetTimer(StDragRun.Bind(NumGet(lp, A_PtrSize * 3, "int") + 1), -1), 0))   ; LVN_BEGINDRAG: 줄을 끌어서 순서 바꾸기 (2026-12-18)
    ; 목록 칸 글이 잘려 보이면 마우스를 올렸을 때 전체 글을 풍선 도움말로 (단계 목록·위 단축키 목록, 2026-12-18)
    lvTipLast := [""], lvTipDlg := dlg.Hwnd
    LvHoverTick() {
        if !DllCall("IsWindow", "ptr", lvTipDlg) {            ; 창이 닫혔을 때만 멈춤 (WinExist 는 아직 안 보이는 창도 없다고 봐서, 창이 뜨기 전에 타이머가 꺼지던 문제 2026-12-18)
            SetTimer(LvHoverTick, 0)
            ToolTip(, , , 19)
            return
        }
        if !DllCall("IsWindowVisible", "ptr", lvTipDlg) {     ; 숨겨진 동안은 쉬기만 함
            if (lvTipLast[1] != "")
                lvTipLast[1] := "", ToolTip(, , , 19)
            return
        }
        ctl := 0
        try MouseGetPos(, , , &ctl, 2)
        for lv in [stLv, hlv] {
            if !IsObject(lv) || (ctl != lv.Hwnd)
                continue
            ht := Buffer(24, 0)                             ; LVHITTESTINFO
            DllCall("GetCursorPos", "ptr", ht)
            DllCall("ScreenToClient", "ptr", lv.Hwnd, "ptr", ht)
            SendMessage(0x1039, 0, ht.Ptr, lv)              ; LVM_SUBITEMHITTEST
            row := NumGet(ht, 12, "int") + 1, col := NumGet(ht, 16, "int") + 1
            key := "", txt := ""
            if (row >= 1) {
                try txt := lv.GetText(row, col)
                if (txt != "") {
                    w := SendMessage(0x1057, 0, StrPtr(txt), lv)          ; LVM_GETSTRINGWIDTHW
                    cw := SendMessage(0x101D, col - 1, 0, lv)            ; LVM_GETCOLUMNWIDTH
                    if (w + 14 > cw)                                     ; 잘려 보일 때만
                        key := lv.Hwnd ":" row ":" col
                }
            }
            if (key != lvTipLast[1]) {
                lvTipLast[1] := key
                if (key != "")
                    ToolTip(txt, , , 19)
                else
                    ToolTip(, , , 19)
            }
            return
        }
        if (lvTipLast[1] != "") {
            lvTipLast[1] := ""
            ToolTip(, , , 19)
        }
    }
    SetTimer(LvHoverTick, 250)
    ; 단계 버튼은 목록 아래에 두 줄로 (윗줄 = 추가 6개, 아랫줄 = 고치기 등 5개)
    stBy := stY + stLvH + 8
    for stI, stIt in [["키 입력", "key"], ["텍스트", "text"], ["앱 실행", "app"], ["웹 주소 열기", "web"], ["창 최대화", "max"], ["Caps Lock+ 복제", "caps"]]   ; [지연] 버튼은 뺌 - 비워 둔 줄(종류·내용 없음)이 0.3초 지연 (2026-12-16) / [Caps Lock+ 복제] = 다른 단축키의 단계를 이 내용에 넣음 (2026-12-18)
        dlg.Add("Button", "x" (tx + (stI - 1) * 124) " y" stBy " w119 h28", stIt[1]).OnEvent("Click", StAdd.Bind(stIt[2]))   ; 6칸을 목록 너비에 맞춤
    for stI, stIt in [["단계 복제", StDup], ["단계 삭제", StDel]]   ; [▶ 체험하기]·[단계 고치기]는 뺌 (2026-12-16 - 고치기는 줄 더블클릭으로), [단계 결합]도 뺌, [▲ 위로]·[▼ 아래로]도 뺌 (2026-12-18)
        dlg.Add("Button", "x" (tx + (stI - 1) * 372) " y" (stBy + 32) " w367 h28", stIt[1]).OnEvent("Click", stIt[2])   ; 2칸을 목록 너비에 맞춤
    ; (Key Tips 칸 안내 줄은 뺌)
    ktSteps := SelText(dlg, "x0 y0 w1 h1 Hidden", "")   ; 단계 미리보기 (화면에서 뺌 - 위 단계 목록으로 대신)
    tabs.GetPos(, &ktby, , &ktbh)
    ; 아래 목록은 화면에서 뺌 (내부 처리용으로만 숨겨 둠)
    hy := kgy + kgh + 8
    dlg.SetFont("Bold")
    ktLv := dlg.Add("ListView", xm " y" hy " w740 h80 Hidden -Multi ReadOnly Grid -Hdr +0x4000000",
        ["", "Key Tips", "Caps Lock", "키"])             ; 표 글자도 굵게. 첫 칸은 너비 0 (윈도우 목록의 첫 칸은 가운데 정렬이 안 되어서)
    ktCell := dlg.Add("Edit", "x0 y0 w10 h10 Hidden Limit5 -TabStop Center")
    dlg.SetFont("Norm")
    ktRows := []
    ktKeys.OnEvent("Change", KtPreview)
    ; Key Tips 칸: 누르는 키를 그대로 기록 (Alt·Ctrl·Shift·Win·F1~F12·방향키·Tab·Esc 등 모든 키)
    ;   Enter = 아래 목록으로 옮기기, Backspace = 마지막 키 지우기
    ktIH := [0], ktMods := Map(), ktEnter := [false]     ; ktEnter: 바로 앞에 누른 키가 Enter 인지
    ktTxt := [false]                                   ; true = " 를 눌러 한글·영문·숫자·특수문자 글 입력 중 (다시 " 를 누르면 끝)
    ktKeys.OnEvent("Focus", KtRecStart)
    ktKeys.OnEvent("LoseFocus", KtRecStop)
    ktLv.OnEvent("ItemSelect", KtPickTip)
    ; 목록 오른쪽 칸(키)을 누르면 그 자리에 글자 입력 커서가 생김 → 키 입력 후 Enter(저장) / Esc(취소)
    ktCellRow := [0]
    ktLv.OnEvent("Click", KtLvClick)
    ktCell.OnEvent("LoseFocus", (*) => KtCellCommit())
    ktPending := []                                    ; Key Tips 만 넣고 아직 Caps Lock 키를 정하지 않은 줄
    ktNew := Map()                                     ; (A) 대상에 처음 보이는 앱/웹 → {exe, site} (저장 때 등록)
    ktEdit := [""]                                     ; [불러오기] 로 불러와 고치는 중인 단축키 (저장하면 이것을 바꿈)
    ktCkEnt := [false]                              ; Caps Lock + 칸: 바로 앞에 Enter 를 눌렀는지
    ktCk.OnEvent("Change", (*) => (ktCkEnt[1] := false))
    ; Caps Lock + 칸: 키보드 키를 누르면 그 키 이름이 그대로 들어감 (예: 스페이스바 → Space)
    ;   Enter 두 번 = 아래 목록으로 보내기, Backspace·Delete = 지우기
    ktCkIH := [0]
    ktCk.OnEvent("Focus", KtCkRecStart)
    ktCk.OnEvent("LoseFocus", KtCkRecStop)
    global KT_CELL := {hwnd: ktCell.Hwnd, commit: KtCellCommit, cancel: KtCellCancel, keysHwnd: ktKeys.Hwnd, keysEnter: KtKeysEnter,
        ckHwnd: ktCk.Hwnd, ckEnter: KtCkEnter}
    ktWins := []
    ktApp.OnEvent("Click", KtModeChanged)
    ktWeb.OnEvent("Click", KtModeChanged)
    ktPg.OnEvent("Change", KtPgPicked)
    ktWin.OnEvent("Change", KtWinPicked)
    ktRef.OnEvent("Click", (*) => KtFillWins())
    ktSite.OnEvent("Change", KtSiteTyped)
    KtLoad()
    KtFillTips()

    tabs.UseTab()      ; 아래 버튼은 모든 탭 공통
    tabs.GetPos(&tbx, &tby, &tbw, &tbh)
    selTabUpd := TabBorders(dlg, tabs, ["설정", "대문자아니에요", "앱/웹 단축키"])   ; 탭 테두리 진하게 + 고른 탭은 녹색
    ; [삭제]: 대문자아니에요 탭에서만 보임 (저장 버튼 왼쪽)
    btnHkDel := dlg.Add("Button", "x" (tbx + tbw - 430) " y" (tby + tbh + 10) " w100 Hidden", "체크 삭제")   ; 체크한 단축키 삭제 (아래 단계 [단계 삭제] 와 구분)
    btnHkDel.OnEvent("Click", DelHotkey)
    btnSave := dlg.Add("Button", "x" (tbx + tbw - 320) " y" (tby + tbh + 10) " w100 Default", "저장")
    btnSave.OnEvent("Click", SaveSel)
    btnCancel := dlg.Add("Button", "x+10 w100", "취소")
    btnCancel.OnEvent("Click", RevertDlg)              ; [취소] = 저장하지 않은 변경만 되돌림, 창은 닫지 않음 (2026-12-15)
    btnClose := dlg.Add("Button", "x+10 w100", "닫기")      ; 설정 창 닫기 (저장하지 않은 변경은 [취소]처럼 되돌림)
    btnClose.OnEvent("Click", CancelDlg)
    dlg.OnEvent("Close", CancelDlg)
    dlg.OnEvent("Escape", CancelDlg)
    tabs.Choose(tab)
    TabButtons(*) {
        btnHkDel.Visible := (tabs.Value = 2)
        try selTabUpd()
    }
    tabs.OnEvent("Change", TabButtons)
    TabButtons()
    global SET_TABCHG := TabButtons
    dlg.Show()
    ; 처음 열 때 [설정] 탭 안 칸들이 안 그려지는 경우가 있어 창 전체를 한 번 더 그림
    DllCall("RedrawWindow", "ptr", dlg.Hwnd, "ptr", 0, "ptr", 0, "uint", 0x185)   ; INVALIDATE·ERASE·ALLCHILDREN·UPDATENOW
    tdlg := dlg
    ; Tab 키로 이동할 순서 (탭마다)
    global SET_TABS := tabs
    global SET_ORDER := Map(1, [tabs, lv, sl, dd, btnReset, btnSave, btnCancel, btnClose],
                            2, [tabs, btnDown, hlv, ktApp, ktWeb, ktPg, ktName, stLv, ktCk, btnHkDel, btnSave, btnCancel, btnClose],
                            3, [tabs, ddPg, plv, btnPMng, btnPDown, btnAssign, btnRemove, btnSave, btnCancel, btnClose])

    FillHotkeys(*) {
        q := StrLower(Trim(flt.Value))
        hkBulk[1] := A_TickCount + 500
        hlv.Opt("-Redraw")
        hlv.Delete()
        hkShown.Length := 0
        ; 정렬: 모두의 AI⁺⁺ 는 맨 위, 나머지는 앱/웹 이름 오름차순 (같은 앱 안에서는 원래 순서)
        hkOrd := "", apps := []
        for i, h in hkList {
            app := HkAppOf(h)
            apps.Push(app)
            if (q != "" && !InStr(StrLower(h[1] " " h[2] " " app " " h[3] " " h[4]), q))
                continue
            hkOrd .= (hkOrd = "" ? "" : "`n") (CapsRowKey(h[2]) = "capslock" ? "2" : app = "모두의 AI⁺⁺" ? "0" : "1") StrLower(app) Chr(1) Format("{:05}", i)   ; Caps Lock(단독) 줄은 늘 맨 아래
        }
        for ln in (hkOrd = "" ? [] : StrSplit(Sort(hkOrd), "`n")) {
            i := Integer(SubStr(ln, InStr(ln, Chr(1)) + 1))
            h := hkList[i]
            hkShown.Push(h)
            hlv.Add("", "", h[2], apps[i], RegExReplace(h[3], "\s*/\s*", "/"))   ; 첫 칸 = 체크박스만           ; 구분(h[1])·파일(h[4])은 표시하지 않음
        }
        HkCenterChk(), hlv.ModifyCol(2, 170), hlv.ModifyCol(3, 130), hlv.ModifyCol(4, 600)
        try hkAll.Value := 0                            ; 목록을 다시 채우면 전체 체크 해제
        hlv.Opt("+Redraw")
        HkCntUpd()
        if hSort[1]
            HSortApply()                                ; 목록을 다시 채워도 고른 정렬 유지
    }

    HSortClick(col, *) {
        hSort[1] := (hSort[2] = col && hSort[1] = 1) ? -1 : 1   ; 같은 칸을 다시 누르면 오름차순 ↔ 내림차순, 다른 칸은 오름차순부터
        hSort[2] := col
        HSortApply()
    }

    ; 보이는 줄을 [대문자아니에요] 칸 기준으로 다시 늘어놓음 (체크 상태 유지)
    HSortApply() {
        desc := (hSort[1] = -1), col := hSort[2]
        try hdrs[2].Value := "대문자아니에요" (col = 2 ? (desc ? " ▼" : " ▲") : "")
        try hdrs[3].Value := "앱/웹" (col = 3 ? (desc ? " ▼" : " ▲") : "")
        n := hlv.GetCount()
        if !n
            return
        chk := Map(), r := 0
        while (r := hlv.GetNext(r, "C"))
            chk[r] := 1
        s := "", last := []                             ; Caps Lock(단독) 줄은 정렬하지 않고 늘 맨 아래
        loop n {
            if (CapsRowKey(hlv.GetText(A_Index, 2)) = "capslock") {
                last.Push(A_Index)
                continue
            }
            key := StrLower(hlv.GetText(A_Index, col)) (col = 3 ? Chr(2) StrLower(hlv.GetText(A_Index, 2)) : "")   ; 앱/웹 같으면 단축키 순
            s .= (s = "" ? "" : "`n") key Chr(1) Format("{:06}", desc ? 999999 - A_Index : A_Index)
        }
        data := []
        for ln in (s = "" ? [] : StrSplit(Sort(s, desc ? "R" : ""), "`n")) {
            i := Integer(SubStr(ln, InStr(ln, Chr(1)) + 1))
            i := desc ? 999999 - i : i
            data.Push([hkShown[i], hlv.GetText(i, 2), hlv.GetText(i, 3), hlv.GetText(i, 4), chk.Has(i)])
        }
        for i in last
            data.Push([hkShown[i], hlv.GetText(i, 2), hlv.GetText(i, 3), hlv.GetText(i, 4), chk.Has(i)])
        hkBulk[1] := A_TickCount + 500
        hlv.Opt("-Redraw")
        hlv.Delete()
        hkShown.Length := 0
        for d in data {
            hkShown.Push(d[1])
            hlv.Add(d[5] ? "Check" : "", "", d[2], d[3], d[4])
        }
        hlv.Opt("+Redraw")
        HkCntUpd()
    }

    ; 첫 칸(체크박스) 너비를 상자 양쪽 여백이 같게 맞춤 = 가운데 정렬
    HkCenterChk() {
        w := 16, hh := 16, lft := 4
        il := SendMessage(0x1002, 2, 0, hlv)                    ; LVM_GETIMAGELIST (LVSIL_STATE)
        if il
            DllCall("comctl32\ImageList_GetIconSize", "ptr", il, "int*", &w, "int*", &hh)
        if hlv.GetCount() {
            rb := Buffer(16, 0), ri := Buffer(16, 0)
            NumPut("int", 0, rb), SendMessage(0x100E, 0, rb.Ptr, hlv)   ; LVM_GETITEMRECT LVIR_BOUNDS
            NumPut("int", 1, ri), SendMessage(0x100E, 0, ri.Ptr, hlv)   ; LVIR_ICON (상자 바로 오른쪽)
            g := NumGet(ri, 0, "int") - NumGet(rb, 0, "int") - w
            if (g >= 0 && g <= 12)
                lft := g
        }
        SendMessage(0x101E, 0, 2 * lft + w, hlv)                ; LVM_SETCOLUMNWIDTH (픽셀)
    }

    ; 개수 표시: 체크한 줄 수 / 전체 줄 수
    ; 체크하면 그 줄을 [불러오기], 체크를 풀면 [불러오기 취소] (2026-12-15)
    HkItemCheck(ctl, item, checked) {
        SetTimer(HkCntUpd, -30)
        if (A_TickCount < hkBulk[1] || !item || item > hkShown.Length)
            return
        key := hkShown[item][2] "|" hlv.GetText(item, 3)
        if checked {
            hkBulk[1] := A_TickCount + 300              ; 한 번에 한 줄만 체크: 다른 줄의 체크는 풂
            r := 0
            while (r := hlv.GetNext(r, "C"))
                if (r != item)
                    hlv.Modify(r, "-Check")
            hkBulk[1] := 0
            hlv.Modify(0, "-Select")
            hlv.Modify(item, "Select Focus Vis")
            hkLoaded[1] := key
            SetTimer(LoadPickedQuiet, -10)
        } else if (hkLoaded[1] = key) {
            hkLoaded[1] := ""
            SetTimer(LoadCancel, -10)
        }
    }

    ; 고른(블록 지정한) 줄을 복사: 늘 제목 줄과 함께 - 대문자아니에요 · 앱/웹 · 설명 (탭으로 구분, 엑셀에 붙여 넣으면 칸이 나뉨)
    ;   고른 줄이 없으면 체크한 줄을 복사. 둘 다 없으면 알림 (예전 클립보드가 그대로 붙여 넣어지지 않게)
    HkCopyRows(*) {
        t := "", n := 0
        for opt in ["", "C"] {                          ; "" = 파랗게 고른 줄, "C" = 체크한 줄
            r := 0
            while (r := hlv.GetNext(r, opt))
                t .= hlv.GetText(r, 2) "`t" hlv.GetText(r, 3) "`t" hlv.GetText(r, 4) "`r`n", n++
            if n
                break
        }
        if !n {
            TrayTip("대문자아니에요", "복사할 줄을 먼저 고르거나 체크하세요.", 2)
            return
        }
        A_Clipboard := ""
        A_Clipboard := "대문자아니에요`t앱/웹`t대문자는 Shift로`r`n" RTrim(t, "`r`n")
        if !ClipWait(1) {
            TrayTip("대문자아니에요", "클립보드에 복사하지 못했습니다. 다시 시도해 주세요.", 3)
            return
        }
        TrayTip("대문자아니에요", "제목 줄과 함께 복사했습니다. (" n "줄)", 1)
    }

    HkRowMenu(ctl, item, isRightClick, x, y) {
        if (item && !hlv.GetNext(0))
            hlv.Modify(item, "Select Focus")
        m := Menu()
        m.Add("복사`tCtrl+C", HkCopyRows)
        if !hlv.GetNext(0)
            m.Disable("복사`tCtrl+C")
        m.Add("삭제`tDelete", (*) => HkDelRow(item))
        if (!item && !hlv.GetNext(0, "C"))
            m.Disable("삭제`tDelete")
        m.Show(x, y)
    }

    ; 오른쪽 클릭 [삭제]: 누른 줄을 체크(= 불러오기)한 뒤 삭제
    HkDelRow(item) {
        if (item && item <= hlv.GetCount() && hlv.GetNext(item - 1, "C") != item)
            hlv.Modify(item, "Check")
        SetTimer(DelHotkey, -150)
    }

    HkCntUpd(*) {
        n := 0, r := 0
        while (r := hlv.GetNext(r, "C"))
            n += 1
        cnt.Value := n " / " hlv.GetCount() "개"
    }

    ; ----- Key Tips 탭 동작 -----
    KtLoad() {
        ; (A) 대상 목록 = 설정 창을 열 때 실행 중인 앱(작업 표시줄) + 접속 중인 웹 (+ 모두의 AI⁺⁺)
        ;   등록된 앱/웹이면 그 이름으로, 처음 보는 앱/웹이면 실행파일·사이트 이름으로 (저장할 때 자동 등록)
        names := ["(고르세요)", "모두의 AI⁺⁺"], seen := Map("모두의 AI⁺⁺", 1)   ; 모두의 AI⁺⁺ = 모든 프로그램
        ktNew.Clear()
        runExe := TaskbarApps()
        runHost := Map()
        for hw, u in OpenBrowserUrls()
            if RegExMatch(u, "i)^(?:https?://)?([^/#?\s:]+)", &um)
                try runHost[StrLower(um[1])] := StrLower(WinGetProcessName(hw))
        allNames := []
        for e in PROG_LIST
            allNames.Push(e.prog)
        for x in ProgSources()
            allNames.Push(x[1])
        usedExe := Map(), usedHost := Map(), hid := ProgHidden()
        for n in allNames {
            if seen.Has(n) || hid.Has(n)                     ; [앱/웹 단축키 추가/제거]에서 제거한 것은 빼기
                continue
            st := PROG_SITE.Has(n) ? StrLower(PROG_SITE[n]) : ""
            hit := false
            if (st != "") {                                  ; 웹 앱: 그 사이트가 열려 있으면
                for h in runHost
                    if InStr(h, st) || InStr(st, h)
                        hit := true, usedHost[h] := 1
            } else if PROG_EXE.Has(n) && PROG_EXE[n] != "" {  ; 데스크톱 앱: 실행파일이 작업 표시줄에 있으면
                for xe in StrSplit(StrLower(PROG_EXE[n]), ";")
                    if (xe != "" && runExe.Has(Trim(xe)))
                        hit := true, usedExe[Trim(xe)] := 1
            }
            if hit
                seen[n] := 1, names.Push(n)
        }
        static brw := Map("chrome.exe", 1, "msedge.exe", 1, "whale.exe", 1)
        for xe, x in runExe                                  ; 처음 보는 앱
            if !usedExe.Has(xe) && !brw.Has(xe) && !seen.Has(xe)
                seen[xe] := 1, names.Push(xe), ktNew[xe] := {exe: xe, site: ""}
        for h, bx in runHost                                 ; 처음 보는 웹
            if !usedHost.Has(h) && !seen.Has(h)
                seen[h] := 1, names.Push(h), ktNew[h] := {exe: bx, site: h}
        ktPg.Delete(), ktPg.Add(names)
        typ := "", app := "", site := ""
        try typ := IniRead(INI, "keytips", "type", "app")
        try app := IniRead(INI, "keytips", "app", "")
        try site := IniRead(INI, "keytips", "site", "")
        ktPg.Choose(1)                                  ; (B) 앱은 열 때마다 항상 (고르세요)
        ktSite.Value := ""                              ; (E) 사이트는 열 때마다 항상 빈칸
        ktApp.Value := 1                                ; 앱·웹 구분 없음
        KtFillWins()
        KtModeChanged()
    }

    ; 열려 있는 크롬·엣지·웨일 창 목록
    KtFillWins() {
        ktWins.Length := 0
        items := []
        for id in WinGetList() {
            try p := StrLower(WinGetProcessName(id))
            catch
                continue
            if !(p = "chrome.exe" || p = "msedge.exe" || p = "whale.exe")
                continue
            t := ""
            try t := WinGetTitle(id)
            if (t = "" || !DllCall("IsWindowVisible", "ptr", id))
                continue
            ktWins.Push({hwnd: id, proc: p, title: t})
            items.Push(t)
        }
        ktWin.Delete()
        ktWin.Add(items.Length ? items : ["(브라우저 창이 없습니다)"])
        ktWin.Choose(0)                                 ; (C) 웹 화면은 처음에 항상 빈칸
    }

    KtModeChanged(*) {
        ktPg.Enabled := true                                ; (A) 를 없애서 모든 칸을 늘 쓸 수 있게
        ktWin.Enabled := true, ktRef.Enabled := true, ktSite.Enabled := true
        KtSave()
    }

    ; (B) 에서 앱을 고르면 앱 / (C)·(E) 를 쓰면 웹 화면 - (A) 대상을 자동으로 맞춤
    KtPgPicked(*) {
        ktApp.Value := 1                                    ; 앱·웹 구분 없이 (A) 대상으로만 고름
        ktSite.Value := "", ktWin.Choose(0)
        KtSave()
    }

    KtSiteTyped(*) {
        if (Trim(ktSite.Value) != "") {
            ktWeb.Value := 1
            ktPg.Choose(1)
        } else if (ktWin.Value < 1)
            ktApp.Value := 1
        KtSave()
    }

    ; 웹 화면을 고르면 그 창의 주소에서 사이트(호스트)를 채움
    KtWinPicked(*) {
        i := ktWin.Value
        if (i < 1 || i > ktWins.Length)
            return
        url := BrowserUrl(ktWins[i].hwnd)
        if RegExMatch(url, "i)^(?:https?://)?([^/#?\s]+)", &hm)
            ktSite.Value := hm[1]
        ktWeb.Value := 1                                    ; 웹 화면을 골랐으니 대상 = 웹
        ktPg.Choose(1)
        KtSave()
    }

    KtSave(*) {
        web := ktWeb.Value
        try {
            IniWrite(web ? "web" : "app", INI, "keytips", "type")
            IniWrite(ktPg.Value > 1 ? ktPg.Text : "", INI, "keytips", "app")
            IniWrite(Trim(ktSite.Value), INI, "keytips", "site")
        }
        if web
            ktInfo.Value := (Trim(ktSite.Value) != "")
                ? "선택한 대상: 웹 화면 - " Trim(ktSite.Value) (ktWin.Value >= 1 && ktWin.Value <= ktWins.Length ? "  (" ktWins[ktWin.Value].title ")" : "")
                : "웹 화면을 고르거나 사이트 주소 일부를 넣어 주세요."
        else
            ktInfo.Value := (ktPg.Value > 1) ? "선택한 대상: " ktPg.Text (ktPg.Text = "모두의 AI⁺⁺" ? " (모든 프로그램에서 동작)" : (PROG_SITE.Has(ktPg.Text) && PROG_SITE[ktPg.Text] != "" ? " (" PROG_SITE[ktPg.Text] ")" : "")) : "앱/웹을 골라 주세요."
    }

    KtRecStart(*) {
        if ktIH[1]
            return
        ih := InputHook("L0 I")
        ih.BackspaceIsUndo := false                         ; Backspace 를 InputHook 이 따로 처리하지 않고 칸으로 그대로 보냄
        ih.KeyOpt("{All}", "NS")                            ; 모든 키를 알리고, 창에는 보내지 않음
        ih.OnKeyDown := KtRecDown
        ih.OnKeyUp := KtRecUp
        ih.Start()
        ktIH[1] := ih
    }

    KtRecStop(*) {
        ktEnter[1] := false
        ktTxt[1] := false
        if ktIH[1] {
            try ktIH[1].Stop()
            ktIH[1] := 0
        }
        ktMods.Clear()
    }

    KtModName(name) {
        static mm := Map("LAlt", "Alt", "RAlt", "Alt", "LControl", "Ctrl", "RControl", "Ctrl", "LShift", "Shift", "RShift", "Shift", "LWin", "Win", "RWin", "Win")
        return mm.Has(name) ? mm[name] : ""
    }

    ; " 키: 글 입력 켜기/끄기. 글 입력 중에는 키를 막지 않아 한글(IME)·영문·숫자·특수문자가 칸에 그대로 써짐
    KtTextMode(on) {
        ktTxt[1] := on, ktEnter[1] := false
        ih := ktIH[1]
        if !ih
            return
        if on {
            ih.KeyOpt("{All}", "-S")
            ih.KeyOpt("{vkDE}{Enter}{NumpadEnter}{Tab}{Esc}", "+S")   ; " 와 창을 닫거나 넘어가게 하는 키만 막음
            ih.KeyOpt("{Space}{Backspace}{Delete}{NumpadDel}{Left}{Right}{Home}{End}", "-S")   ; "…" 안에서는 Space(띄어쓰기)·Backspace·Delete·방향키를 칸에서 그대로 씀
            ih.KeyOpt("{vkBC}{vkBE}{NumpadDot}{vkBA}{vkBB}{vkBD}{vkBF}{vkC0}{vkDB}{vkDC}{vkDD}{NumpadDiv}{NumpadMult}{NumpadSub}{NumpadAdd}", "-S")   ; 쉼표(,)·마침표(.) 등 특수문자 키도 그대로 씀
        } else
            ih.KeyOpt("{All}", "+S")
    }

    KtImeCommit() {                                    ; 조합 중인 한글 글자를 확정
        if (hIMC := DllCall("imm32\ImmGetContext", "ptr", ktKeys.Hwnd, "ptr")) {
            DllCall("imm32\ImmNotifyIME", "ptr", hIMC, "uint", 0x15, "uint", 1, "uint", 0)   ; NI_COMPOSITIONSTR, CPS_COMPLETE
            DllCall("imm32\ImmReleaseContext", "ptr", ktKeys.Hwnd, "ptr", hIMC)
        }
    }

    KtTextCheck() {                                    ; 여는 " 가 지워졌으면(" 개수가 짝수) 글 입력 모드를 끔
        if ktTxt[1] && !Mod(StrLen(ktKeys.Value) - StrLen(StrReplace(ktKeys.Value, '"')), 2) {
            KtTextMode(false)
            ktKeys.Value := RTrim(RTrim(ktKeys.Value), ",")
            KtCaretEnd()
            KtPreview()
        }
    }

    KtTextEnd() {
        KtImeCommit()
        ktKeys.Value := ktKeys.Value '"'
        KtCaretEnd()
        KtPreview()
    }

    KtRecDown(ih, vk, sc) {
        name := GetKeyName(Format("vk{:x}sc{:x}", vk, sc))
        if (name = "")
            return
        if ktTxt[1] {                                   ; 글 입력 중
            if (vk = 0xDE) {
                if GetKeyState("Shift")                     ; " → 글 입력 끝
                    KtTextMode(false), SetTimer(KtTextEnd, -30)
                else
                    EditPaste("'", ktKeys)
            } else if (vk = 0x08 || vk = 0x2E)              ; Backspace·Delete 는 칸에서 그대로 지움. 여는 " 까지 지우면 글 입력 끝
                SetTimer(KtTextCheck, -30)
            return                                          ; 나머지 키(한글·영문·숫자·특수문자)는 칸에 그대로 써짐 (Enter·Tab·Esc 는 무시)
        }
        if (vk = 0xDE && ktMods.Count = 1 && ktMods.Has("Shift")) {   ; " → 글 입력 시작
            ktMods.Delete("Shift")
            KtAppendTok('"')
            KtTextMode(true)
            return
        }
        md := KtModName(name)
        if (md != "") {
            if !ktMods.Has(md)
                ktMods[md] := 0                             ; 0 = 아직 다른 키와 함께 쓰이지 않음
            return
        }
        ; Enter: 첫 번째는 Key Tips 로 기록, 바로 이어서 한 번 더 누르면 (그 Enter 는 빼고) 아래 목록으로 옮김
        if (!ktMods.Count && (name = "Enter" || name = "NumpadEnter")) {
            if ktEnter[1] {
                ktEnter[1] := false
                v := ktKeys.Value
                p := InStr(v, ",", , -1)
                ktKeys.Value := p ? RTrim(SubStr(v, 1, p - 1)) : ""
                KtPreview()
                SetTimer(KtKeysEnter, -10)
            } else {
                KtAppendTok("Enter")
                ktEnter[1] := true
            }
            return
        }
        ktEnter[1] := false
        if (!ktMods.Count && name = "Backspace") {
            v := RTrim(ktKeys.Value), cut := v
            if (StrLen(v) > 1 && SubStr(v, -1) = '"' && (q := InStr(SubStr(v, 1, StrLen(v) - 1), '"', , -1)))
                cut := SubStr(v, 1, q)                      ; "…" 글은 한 번에 지움
            p := InStr(cut, ",", , -1)
            ktKeys.Value := p ? RTrim(SubStr(v, 1, p - 1)) : ""
            KtCaretEnd()
            KtPreview()
            return
        }
        tok := KeyName1(name)
        if ktMods.Count {
            pre := ""
            for mn in ["Ctrl", "Alt", "Shift", "Win"]
                if ktMods.Has(mn)
                    pre .= mn "+", ktMods[mn] := 1
            tok := pre tok
        }
        KtAppendTok(tok)
    }

    KtRecUp(ih, vk, sc) {
        if ktTxt[1]
            return
        md := KtModName(GetKeyName(Format("vk{:x}sc{:x}", vk, sc)))
        if (md = "" || !ktMods.Has(md))
            return
        ktEnter[1] := false
        used := ktMods[md]
        ktMods.Delete(md)
        if !used
            KtAppendTok(md)                                 ; Alt 만 눌렀다 떼면 "Alt"
    }

    ; ===== 단계 편집 창 (Logi Options+ Smart Actions 처럼: 키 입력·텍스트·지연·앱 실행 단계를 위에서부터 차례로) =====
    ;   (H) 칸의 글을 단계로 나눠 보여 주고, [확인]을 누르면 다시 (H) 칸에 넣음
    KtStepsOf(s) {
        steps := []
        for t in KeyTipsTokens(s) {
            if (SubStr(t, 1, 1) = '"')
                steps.Push({t: "text", v: SubStr(t, 2, StrLen(t) - 2)})
            else if RegExMatch(t, "^(\d+(?:\.\d+)?)초$", &dm)
                steps.Push({t: "wait", v: dm[1]})
            else if (SubStr(t, 1, 3) = "실행:")
                steps.Push({t: "app", v: Trim(SubStr(t, 4))})
            else if RegExMatch(t, "^웹:(크롬|엣지|웨일|기본)( 새창| 단독창)?:(.+)$", &wm)
                steps.Push({t: "web", v: Trim(wm[3]), br: wm[1], nw: wm[2] = " 단독창" ? 2 : wm[2] != "" ? 1 : 0})
            else if (t = "창 최대화")
                steps.Push({t: "max", v: ""})
            else if RegExMatch(t, "^기능:(\w+)(?:\((.*)\))?$", &fm)
                steps.Push({t: "func", v: fm[1], a: fm[2]})
            else if (steps.Length && steps[steps.Length].t = "key")
                steps[steps.Length].v .= ", " t                 ; 이어지는 키는 한 단계로 묶음 (Logi 의 "키 입력")
            else
                steps.Push({t: "key", v: t})
        }
        return steps
    }

    KtStepsJoin(steps) {
        out := ""
        for st in steps {
            v := (st.t = "text") ? '"' st.v '"' : (st.t = "wait") ? st.v "초" : (st.t = "app") ? "실행:" st.v
                : (st.t = "web") ? "웹:" st.br (st.nw = 2 ? " 단독창" : st.nw ? " 새창" : "") ":" st.v : (st.t = "max") ? "창 최대화"
                : (st.t = "func") ? "기능:" st.v (st.a != "" ? "(" st.a ")" : "") : st.v
            out .= (out = "" ? "" : ", ") v
        }
        return out
    }

    KtStepEditor(*) {
        KtRecStop()
        steps := KtStepsOf(ktKeys.Value)
        seWin := Gui("+Owner" dlg.Hwnd " +AlwaysOnTop -MinimizeBox", "단계 편집")
        seWin.SetFont("s10", "맑은 고딕")
        seWin.Add("Text", "w600", "Logi Options+ 의 Smart Actions 처럼 위에서부터 차례로 실행됩니다.`n줄을 고르고 오른쪽 버튼으로 추가·고치기·순서 바꾸기를 하세요. (새 단계는 고른 줄 아래에 들어갑니다)")
        seLv := seWin.Add("ListView", "xm y+8 w450 h420 -Multi Grid NoSortHdr", ["번호", "종류", "내용"])
        seLv.ModifyCol(1, 50), seLv.ModifyCol(2, 80), seLv.ModifyCol(3, 300)
        seLv.OnNotify(-12, LvGrayEmptyDraw.Bind(() => steps))   ; 빈 줄의 "0.3초 대기" 를 회색으로 (2026-12-22)
        bKey := seWin.Add("Button", "x+10 yp w140", "키 입력 추가")
        bTxt := seWin.Add("Button", "xp y+6 w140", "텍스트 추가")
        bWait := seWin.Add("Button", "xp y+6 w140", "지연 추가")
        bApp := seWin.Add("Button", "xp y+6 w140", "앱 실행 추가")
        bWeb := seWin.Add("Button", "xp y+6 w140", "웹 주소 열기 추가")
        bMax := seWin.Add("Button", "xp y+6 w140", "창 최대화 추가")
        bEdit := seWin.Add("Button", "xp y+20 w140", "고치기")
        bDel := seWin.Add("Button", "xp y+6 w140", "삭제")
        bUp := seWin.Add("Button", "xp y+6 w140", "▲ 위로")
        bDown := seWin.Add("Button", "xp y+6 w140", "▼ 아래로")
        bTry := seWin.Add("Button", "xp y+20 w140", "▶ 체험하기")
        seLv.GetPos(&lx, &ly, &lw, &lh)
        bOk := seWin.Add("Button", "x" (lx + 250) " y" (ly + lh + 12) " w100 Default", "확인")
        bCan := seWin.Add("Button", "x+10 w100", "취소")

        TypeName(t) => (t = "empty") ? "" : (t = "key") ? "키 입력" : (t = "text") ? "텍스트" : (t = "wait") ? "지연" : (t = "app") ? "앱 실행"
            : (t = "web") ? "웹 열기" : (t = "func") ? "기능" : "창 최대화"
        Disp(st) => (st.t = "empty") ? "0.3초 대기" : (st.t = "wait") ? st.v " 초 지연" : (st.t = "web") ? st.br (st.nw = 2 ? " 단독 창" : st.nw ? " 새 창" : "") "  " st.v
            : (st.t = "max") ? "지금 앞에 있는 창을 최대화" : (st.t = "func") ? BuiltinFuncDesc(st.v, st.a) : st.v
        Sel() => seLv.GetNext(0)

        Fill(sel := 0) {
            seLv.Delete()
            for si, st in steps
                seLv.Add("", si, TypeName(st.t), Disp(st))
            if (sel >= 1 && sel <= steps.Length)
                seLv.Modify(sel, "Select Focus Vis")
        }

        InsertStep(st) {
            si := Sel()
            if (si && si <= steps.Length && steps[si].t = "empty") {   ; 비워 둔 줄을 골랐으면 그 줄을 채움
                steps[si] := st
                Fill(si)
                return
            }
            pos := si ? si + 1 : steps.Length + 1
            steps.InsertAt(pos, st)
            Fill(pos)
        }

        AskText(def) {
            seWin.Opt("+OwnDialogs")
            r := InputBox("입력할 글 (한글·영문·숫자·특수문자·쉼표·띄어쓰기 모두 가능)`n※ 큰따옴표( `" )만 쓸 수 없어요.", "텍스트", "w460 h150", def)
            if (r.Result != "OK" || r.Value = "")
                return ""
            if InStr(r.Value, '"') {
                MsgBox("큰따옴표( `" )는 넣을 수 없어요.", "텍스트", "Icon! Owner" seWin.Hwnd)
                return ""
            }
            return r.Value
        }

        AskWait(def) {
            seWin.Opt("+OwnDialogs")
            r := InputBox("앞 단계가 끝난 뒤 몇 초 기다릴까요? (예: 0.5, 1, 2)", "지연", "w320 h130", def)
            if (r.Result != "OK")
                return ""
            v := Trim(StrReplace(r.Value, "초"))
            if (!RegExMatch(v, "^\d+(\.\d+)?$") || v + 0 <= 0 || v + 0 > 60) {
                MsgBox("0.1 ~ 60 사이의 초를 숫자로 넣어 주세요. (예: 0.5)", "지연", "Icon! Owner" seWin.Hwnd)
                return ""
            }
            if InStr(v, ".")
                v := RTrim(RTrim(v, "0"), ".")
            return v
        }

        AskApp(def) {
            seWin.Opt("+OwnDialogs")
            f := FileSelect(3, def, "실행할 앱(또는 파일) 고르기", "프로그램 (*.exe; *.lnk; *.bat; *.cmd)")
            if (f = "")
                return ""
            if RegExMatch(f, "[,|`"]") {
                MsgBox("경로에 쉼표( , )나 | 가 있는 파일은 쓸 수 없어요.`n" f, "앱 실행", "Icon! Owner" seWin.Hwnd)
                return ""
            }
            return f
        }

        AddKey(*) => KtKeyRecorder(seWin, "", (v) => (v != "" ? InsertStep({t: "key", v: v}) : 0))
        AddTxt(*) {
            if ((v := AskText("")) != "")
                InsertStep({t: "text", v: v})
        }
        AddWait(*) {
            if ((v := AskWait("0.5")) != "")
                InsertStep({t: "wait", v: v})
        }
        AddApp(*) {
            if ((v := AskApp("")) != "")
                InsertStep({t: "app", v: v})
        }
        AddWeb(*) => KtWebDialog(seWin, {v: "https://", br: "크롬", nw: true}, (w) => InsertStep({t: "web", v: w.v, br: w.br, nw: w.nw}))
        AddMax(*) => InsertStep({t: "max", v: ""})

        EditStep(*) {
            si := Sel()
            if !si
                return
            st := steps[si]
            if (st.t = "key" || st.t = "empty")
                KtKeyRecorder(seWin, st.v, (v) => (st.t := (v = "" ? "empty" : "key"), st.v := v, Fill(si)))   ; 모두 지우고 [확인] = 줄은 두고 종류·내용만 비움
            else if (st.t = "text") {
                if ((v := AskText(st.v)) != "")
                    st.v := v, Fill(si)
            } else if (st.t = "wait") {
                if ((v := AskWait(st.v)) != "")
                    st.v := v, Fill(si)
            } else if (st.t = "web")
                KtWebDialog(seWin, st, (w) => (st.v := w.v, st.br := w.br, st.nw := w.nw, Fill(si)))
            else if (st.t = "max")
                return                                          ; 창 최대화는 고칠 것이 없음
            else if (st.t = "func") {
                seWin.Opt("+OwnDialogs")
                MsgBox("[기능] 단계는 대문자아니에요 안에 만들어 둔 기능을 그대로 부르는 단계라 고칠 수 없어요.`n필요 없으면 [삭제] 하고 다른 단계를 넣으세요.", "고치기", "Iconi")
            }
            else if ((v := AskApp(st.v)) != "")
                st.v := v, Fill(si)
        }

        DelStep(*) {
            if !(si := Sel())
                return
            steps.RemoveAt(si)
            Fill(Min(si, steps.Length))
        }

        MoveStep(d) {
            si := Sel(), j := si + d
            if (!si || j < 1 || j > steps.Length)
                return
            t := steps[si], steps[si] := steps[j], steps[j] := t
            Fill(j)
        }

        ; ▶ 체험하기: 3초 안에 실행할 창(예: 엑셀)을 클릭하면 그 창에서 단계를 그대로 실행해 봄 (저장하지 않음)
        TryRun(*) {
            if !steps.Length
                return
            snd := KeyTipsToSend(KtStepsJoin(steps))
            seWin.Opt("+OwnDialogs")
            if (MsgBox("[확인]을 누른 뒤 3초 안에 실행해 볼 창(예: 엑셀)을 클릭하세요.", "체험하기", "OKCancel Iconi") != "OK")
                return
            loop 3 {
                ToolTip(4 - A_Index "초 뒤에 실행합니다. 실행할 창을 클릭하세요.")
                Sleep 1000
            }
            ToolTip()
            pid := 0
            try pid := WinGetPID("A")
            if (pid = DllCall("GetCurrentProcessId")) {        ; 설정 창이 앞에 있으면 실행하지 않음
                MsgBox("실행할 창을 클릭하지 않아서 체험하기를 취소했어요.", "체험하기", "Icon! Owner" seWin.Hwnd)
                return
            }
            UserCapsSend(snd)
        }

        Done(*) {
            ktKeys.Value := KtStepsJoin(steps)
            KtCaretEnd()
            KtPreview()
            seWin.Destroy()
        }

        bKey.OnEvent("Click", AddKey)
        bTxt.OnEvent("Click", AddTxt)
        bWait.OnEvent("Click", AddWait)
        bApp.OnEvent("Click", AddApp)
        bWeb.OnEvent("Click", AddWeb)
        bMax.OnEvent("Click", AddMax)
        bEdit.OnEvent("Click", EditStep)
        seLv.OnEvent("DoubleClick", EditStep)
        bDel.OnEvent("Click", DelStep)
        bUp.OnEvent("Click", (*) => MoveStep(-1))
        bDown.OnEvent("Click", (*) => MoveStep(1))
        bTry.OnEvent("Click", TryRun)
        bOk.OnEvent("Click", Done)
        bCan.OnEvent("Click", (*) => seWin.Destroy())
        seWin.OnEvent("Escape", (*) => seWin.Destroy())
        Fill(steps.Length ? 1 : 0)
        seWin.Show()
    }

    ; 웹 주소 열기 단계 창: 주소 + 브라우저 + 새 창으로
    KtWebDialog(owner, cur, done) {
        wd := Gui("+Owner" owner.Hwnd " +AlwaysOnTop -MinimizeBox", "웹 주소 열기")
        wd.SetFont("s10", "맑은 고딕")
        wd.Add("Text", "w90", "주소")
        ue := wd.Add("Edit", "x+0 yp-3 w420", cur.v)
        wd.Add("Text", "xm y+12 w90", "브라우저")
        brs := ["크롬", "엣지", "웨일", "기본"]
        bd := wd.Add("DropDownList", "x+0 yp-3 w150", ["크롬", "엣지", "웨일", "기본 브라우저"])
        for wi, b in brs
            if (b = cur.br)
                bd.Choose(wi)
        if !bd.Value
            bd.Choose(1)
        nw := wd.Add("CheckBox", "x+15 yp+3" (cur.nw ? " Checked" : ""), "새 창으로 열고 맨 앞으로")
        ap := wd.Add("CheckBox", "xm+90 y+10" (cur.nw = 2 ? " Checked" : ""), "단독 창으로 (탭·주소창 없는 앱 창, 크롬·엣지·웨일)")
        ap.OnEvent("Click", (*) => nw.Value := (ap.Value ? 1 : nw.Value))
        nw.OnEvent("Click", (*) => ap.Value := (nw.Value ? ap.Value : 0))
        wd.Add("Text", "xm y+12 w510 cGray", "예) https://www.example.com`n새 창을 최대화하려면 이 단계 다음에 [창 최대화] 단계를 넣으세요.")
        bOk := wd.Add("Button", "xm+300 y+12 w100 Default", "확인")
        bCan := wd.Add("Button", "x+10 w100", "취소")
        Ok(*) {
            url := Trim(ue.Value)
            if (url = "" || url = "https://") {
                wd.Opt("+OwnDialogs")
                MsgBox("열 주소를 넣어 주세요.", "웹 주소 열기", "Icon!")
                return
            }
            if InStr(url, '"') {
                wd.Opt("+OwnDialogs")
                MsgBox("주소에 큰따옴표( `" )는 넣을 수 없어요.", "웹 주소 열기", "Icon!")
                return
            }
            if !RegExMatch(url, "i)^[a-z][a-z0-9+.-]*:")
                url := "https://" url                   ; 주소만 쓰면 https:// 를 붙임
            url := StrReplace(StrReplace(StrReplace(url, ",", "%2C"), "|", "%7C"), " ", "%20")   ; 단계 구분(,)·ini 칸(|)과 겹치지 않게
            br := brs[bd.Value], n := ap.Value = 1 && br != "기본" ? 2 : nw.Value = 1 ? 1 : 0
            wd.Destroy()
            done({v: url, br: br, nw: n})
        }
        bOk.OnEvent("Click", Ok)
        bCan.OnEvent("Click", (*) => wd.Destroy())
        wd.OnEvent("Escape", (*) => wd.Destroy())
        wd.Show()
        ue.Focus()
    }

    ; 키 입력 녹화 창 (Logi 의 "키 입력" 녹화와 같음): 칸을 클릭하고 키를 누르면 Enter·Esc·Tab·Backspace 까지 모두 그대로 기록
    KtKeyRecorder(owner, init, done) {
        toks := []
        if (init != "")
            for t in StrSplit(init, ",", " ")
                if (t != "")
                    toks.Push(t)
        rg := Gui("+Owner" owner.Hwnd " +AlwaysOnTop -MinimizeBox", "키 입력 녹화")
        rg.SetFont("s10", "맑은 고딕")
        rg.Add("Text", "w480", "아래 칸을 클릭한 뒤 키를 차례로 누르세요.`nEnter·Esc·Tab·Backspace 도 모두 키로 기록됩니다. (지우기·확인은 마우스로 누르세요)")
        box := rg.Add("Edit", "w480 r3 ReadOnly -WantReturn")
        bUndo := rg.Add("Button", "w120", "마지막 키 지우기")
        bClr := rg.Add("Button", "x+8 w100", "모두 지우기")
        bOk := rg.Add("Button", "x+56 w90", "확인")
        bCan := rg.Add("Button", "x+8 w90", "취소")
        ih := [0], mods := Map()

        ShowToks() {
            s := ""
            for t in toks
                s .= (s = "" ? "" : ", ") t
            box.Value := s
        }

        RecDown(h, vk, sc) {
            kname := GetKeyName(Format("vk{:x}sc{:x}", vk, sc))
            if (kname = "")
                return
            md := KtModName(kname)
            if (md != "") {
                if !mods.Has(md)
                    mods[md] := 0                               ; 0 = 아직 다른 키와 함께 쓰이지 않음
                return
            }
            pre := ""
            for mn in ["Ctrl", "Alt", "Shift", "Win"]
                if mods.Has(mn)
                    pre .= mn "+", mods[mn] := 1
            toks.Push(pre KeyName1(kname))
            ShowToks()
        }

        RecUp(h, vk, sc) {
            md := KtModName(GetKeyName(Format("vk{:x}sc{:x}", vk, sc)))
            if (md = "" || !mods.Has(md))
                return
            used := mods[md]
            mods.Delete(md)
            if !used                                            ; Alt 만 눌렀다 떼면 "Alt"
                toks.Push(md), ShowToks()
        }

        RecStart(*) {
            if ih[1]
                return
            x := InputHook("L0 I")
            x.BackspaceIsUndo := false
            x.KeyOpt("{All}", "NS")                             ; 모든 키를 알리고, 창에는 보내지 않음
            x.OnKeyDown := RecDown
            x.OnKeyUp := RecUp
            x.Start()
            ih[1] := x
        }

        RecStop(*) {
            if ih[1] {
                try ih[1].Stop()
                ih[1] := 0
            }
            mods.Clear()
        }

        Close(ok) {
            s := ""
            for t in toks
                s .= (s = "" ? "" : ", ") t
            RecStop()
            rg.Destroy()
            if ok
                done(s)                                         ; 모두 지운 채 [확인] = "" → 고치던 단계는 종류째 삭제 (2026-12-16)
        }

        box.OnEvent("Focus", RecStart)
        box.OnEvent("LoseFocus", RecStop)
        bUndo.OnEvent("Click", (*) => (toks.Length ? toks.Pop() : 0, ShowToks(), box.Focus()))   ; 지운 뒤 바로 이어서 녹화
        bClr.OnEvent("Click", (*) => (toks.Length := 0, ShowToks(), box.Focus()))
        bOk.OnEvent("Click", (*) => Close(true))
        bCan.OnEvent("Click", (*) => Close(false))
        rg.OnEvent("Close", (*) => Close(false))
        ShowToks()
        rg.Show()
        bOk.Focus()
    }

    ; [+ 지연] 버튼: 몇 초 기다릴지 물어서 Key Tips 끝에 "0.5초" 단계를 붙임
    KtAddDelay(*) {
        dlg.Opt("+OwnDialogs")
        r := InputBox("앞 단계가 끝난 뒤 몇 초 기다릴까요? (예: 0.5, 1, 2)", "지연 추가", "w300 h130", "0.5")
        if (r.Result != "OK")
            return
        v := Trim(StrReplace(r.Value, "초"))
        if (!RegExMatch(v, "^\d+(\.\d+)?$") || v + 0 <= 0 || v + 0 > 60) {
            MsgBox("0.1 ~ 60 사이의 초를 숫자로 넣어 주세요. (예: 0.5)", "지연 추가", "Icon! Owner" dlg.Hwnd)
            return
        }
        if InStr(v, ".")
            v := RTrim(RTrim(v, "0"), ".")
        if (Trim(ktKeys.Value) = "") {
            MsgBox("지연은 앞에 키 입력이나 글 입력이 있을 때 넣을 수 있어요.", "지연 추가", "Icon! Owner" dlg.Hwnd)
            return
        }
        KtAppendTok(v "초")
        ktKeys.Focus()
        KtCaretEnd()
    }

    KtAppendTok(t) {
        v := Trim(ktKeys.Value)
        ktKeys.Value := (v = "") ? t : v ", " t
        KtCaretEnd()
        KtPreview()
    }

    KtCaretEnd() {
        n := StrLen(ktKeys.Value)
        SendMessage(0xB1, n, n, ktKeys)
    }

    ; "동작" + "(Key Tips)" - 이미 붙어 있으면 다시 붙이지 않음
    KtDescWithKeys(nm, lbl) {
        suf := "(" lbl ")"
        if (SubStr(nm, -StrLen(suf)) = suf)
            return nm
        return nm suf
    }

    ; ----- 단계 편집 (탭 안) : 단계 목록 ↔ ktKeys(숨김) -----
    StTypeName(t) => (t = "empty") ? "" : (t = "key") ? "키 입력" : (t = "text") ? "텍스트" : (t = "wait") ? "지연" : (t = "app") ? "앱 실행"
        : (t = "web") ? "웹 열기" : (t = "func") ? "기능" : "창 최대화"
    StDisp(st) => (st.t = "empty") ? "0.3초 대기" : (st.t = "wait") ? st.v " 초 지연" : (st.t = "web") ? st.br (st.nw = 2 ? " 단독 창" : st.nw ? " 새 창" : "") "  " st.v
        : (st.t = "max") ? "지금 앞에 있는 창을 최대화" : (st.t = "func") ? BuiltinFuncDesc(st.v, st.a) : st.v
    StSel() => stLv.GetNext(0)

    StFill(sel := 0) {
        stLv.Delete()
        for si, st in stArr
            stLv.Add("", si, (st.t = "func" && st.v = "CapsRun") ? "Caps Lock+" : StTypeName(st.t), StDisp(st))
        if (sel >= 1 && sel <= stArr.Length)
            stLv.Modify(sel, "Select Focus Vis")
    }

    StLoad() {                                              ; ktKeys → 단계 목록
        stArr.Length := 0
        for st in StepsOfKeys(ktKeys.Value)
            stArr.Push(st)
        StFill()
    }

    StCommit(sel := 0) {                                    ; 단계 목록 → ktKeys
        stBusy[1] := true
        ktKeys.Value := StepsJoinKeys(stArr)
        KtPreview()
        stBusy[1] := false
        StFill(sel)
    }

    StInsert(st) {
        si := StSel()
        if (si && si <= stArr.Length && stArr[si].t = "empty") {   ; 비워 둔 줄(번호만 있는 줄)을 골랐으면 그 줄을 채움 (2026-12-16)
            stArr[si] := st
            StCommit(si)
            return
        }
        pos := si ? si + 1 : stArr.Length + 1
        stArr.InsertAt(pos, st)
        StCommit(pos)
    }

    StAskText(def) {
        dlg.Opt("+OwnDialogs")
        r := InputBox("입력할 글 (한글·영문·숫자·특수문자·쉼표·띄어쓰기 모두 가능)`n※ 큰따옴표( `" )만 쓸 수 없어요.", "텍스트", "w460 h150", def)
        if (r.Result != "OK" || r.Value = "")
            return ""
        if InStr(r.Value, '"') {
            MsgBox("큰따옴표( `" )는 넣을 수 없어요.", "텍스트", "Icon! Owner" dlg.Hwnd)
            return ""
        }
        return r.Value
    }

    StAskWait(def) {
        dlg.Opt("+OwnDialogs")
        r := InputBox("앞 단계가 끝난 뒤 몇 초 기다릴까요? (예: 0.5, 1, 2)", "지연", "w320 h130", def)
        if (r.Result != "OK")
            return ""
        v := Trim(StrReplace(r.Value, "초"))
        if (!RegExMatch(v, "^\d+(\.\d+)?$") || v + 0 <= 0 || v + 0 > 60) {
            MsgBox("0.1 ~ 60 사이의 초를 숫자로 넣어 주세요. (예: 0.5)", "지연", "Icon! Owner" dlg.Hwnd)
            return ""
        }
        if InStr(v, ".")
            v := RTrim(RTrim(v, "0"), ".")
        return v
    }

    StAskApp(def) {
        dlg.Opt("+OwnDialogs")
        f := FileSelect(3, def, "실행할 앱(또는 파일) 고르기", "프로그램 (*.exe; *.lnk; *.bat; *.cmd)")
        if (f = "")
            return ""
        if RegExMatch(f, "[,|`"]") {
            MsgBox("경로에 쉼표( , )나 | 가 있는 파일은 쓸 수 없어요.`n" f, "앱 실행", "Icon! Owner" dlg.Hwnd)
            return ""
        }
        return f
    }

    ; [Caps Lock+ 복제]: 다른 Caps Lock + 단축키를 골라 그 단계들을 지금 내용(고른 단계 아래, 없으면 맨 끝)에 그대로 넣음 (2026-12-18)
    StAddCaps() {
        list := []
        for x in LoadCapsMap()
            if (SubStr(x.keys, 1, 9) = "Key Tips:" && Trim(SubStr(x.keys, 10)) != "")
                list.Push(x)
        if !list.Length {
            MsgBox("단계를 가져올 Caps Lock + 단축키가 없습니다.", "Caps Lock+ 복제", "Iconi Owner" dlg.Hwnd)
            return
        }
        m := Menu()
        for x in list {
            d := RegExReplace(x.desc, "\((기능:|Key Tips).*$")      ; 동작 뒤 괄호 속 단계 목록은 빼고 보여 줌
            d := RegExReplace(d, "\([^()]*(,|기능:)[^()]*\)$")
            if (StrLen(d) > 40)
                d := SubStr(d, 1, 40) "…"
            m.Add("Caps Lock + " KeyLabel(x.ck) "   [" x.prog "]   " StrReplace(d, "&", "&&"), StAddCapsPick.Bind(x))
        }
        m.Show()
    }

    StAddCapsPick(x, *) {
        r := MsgBox("Caps Lock + " KeyLabel(x.ck) " 를 어떻게 넣을까요?`n`n[예] 명칭으로 한 줄 (그 단축키를 고치면 여기도 따라 바뀜)`n[아니요] 단계들을 펼쳐서 그대로 복사", "Caps Lock+ 복제", "YesNoCancel Icon? Owner" dlg.Hwnd)
        if (r = "Cancel")
            return
        if (r = "Yes") {
            StInsert({t: "func", v: "CapsRun", a: x.ck})
            ktInfo.Value := "Caps Lock + " KeyLabel(x.ck) " 를 명칭으로 넣었습니다. [저장] 을 눌러야 반영됩니다."
            return
        }
        sts := StepsOfKeys(Trim(SubStr(x.keys, 10)))
        if !sts.Length
            return
        si := StSel()
        pos := (si && si <= stArr.Length) ? si + 1 : stArr.Length + 1
        for st in sts
            stArr.InsertAt(pos + A_Index - 1, st)
        StCommit(pos + sts.Length - 1)
        ktInfo.Value := "Caps Lock + " KeyLabel(x.ck) " 의 단계 " sts.Length "개를 넣었습니다. [저장] 을 눌러야 반영됩니다."
    }

    StAdd(kind, *) {
        if (kind = "caps")
            return StAddCaps()
        if (kind = "key")
            return KtKeyRecorder(dlg, "", (v) => StInsert(v != "" ? {t: "key", v: v} : {t: "empty", v: ""}))   ; 비우고 [확인] = 빈 줄(0.3초 지연) 추가
        if (kind = "web")
            return KtWebDialog(dlg, {v: "https://", br: "크롬", nw: true}, (w) => StInsert({t: "web", v: w.v, br: w.br, nw: w.nw}))
        if (kind = "max")
            return StInsert({t: "max", v: ""})
        v := (kind = "text") ? StAskText("") : (kind = "wait") ? StAskWait("0.5") : StAskApp("")
        if (v != "")
            StInsert({t: kind, v: v})
    }

    StEdit(*) {
        si := StSel()
        if !si
            return
        st := stArr[si]
        if (st.t = "key" || st.t = "empty")
            KtKeyRecorder(dlg, st.v, (v) => (st.t := (v = "" ? "empty" : "key"), st.v := v, StCommit(si)))   ; 모두 지우고 [확인] = 줄(번호)은 두고 종류·내용만 비움 (2026-12-16)
        else if (st.t = "text") {
            if ((v := StAskText(st.v)) != "")
                st.v := v, StCommit(si)
        } else if (st.t = "wait") {
            if ((v := StAskWait(st.v)) != "")
                st.v := v, StCommit(si)
        } else if (st.t = "web")
            KtWebDialog(dlg, st, (w) => (st.v := w.v, st.br := w.br, st.nw := w.nw, StCommit(si)))
        else if (st.t = "max")
            return
        else if (st.t = "func") {
            dlg.Opt("+OwnDialogs")
            MsgBox("[기능] 단계는 대문자아니에요 안에 만들어 둔 기능을 그대로 부르는 단계라 고칠 수 없어요.`n필요 없으면 [삭제] 하고 다른 단계를 넣으세요.", "고치기", "Iconi")
        }
        else if ((v := StAskApp(st.v)) != "")
            st.v := v, StCommit(si)
    }

    ; [단계 결합]: 체크한 단계들을 한 단계로 합침 (같은 종류끼리만)
    ;   키 입력 → 키를 차례로 이어 붙임 (예: "Alt, H" + "B, T" → "Alt, H, B, T")
    ;   텍스트 → 글을 이어 붙임,  지연 → 초를 더함.  합친 단계는 맨 위에 체크한 단계 자리에 들어감
    StJoin(*) {
        idx := [], r := 0
        while (r := stLv.GetNext(r, "C"))
            if (r <= stArr.Length)
                idx.Push(r)
        if (idx.Length < 2) {
            TrayTip("대문자아니에요", "결합할 단계를 2개 이상 체크하세요.", 1)
            return
        }
        t := stArr[idx[1]].t
        for i in idx
            if (stArr[i].t != t) {
                MsgBox("같은 종류의 단계끼리만 결합할 수 있습니다.`n(키 입력끼리, 텍스트끼리, 지연끼리)", "단계 결합", "Icon! Owner" dlg.Hwnd)
                return
            }
        if !(t = "key" || t = "text" || t = "wait") {
            MsgBox("키 입력·텍스트·지연 단계만 결합할 수 있습니다.", "단계 결합", "Icon! Owner" dlg.Hwnd)
            return
        }
        v := "", sum := 0
        for i in idx {
            if (t = "key")
                v .= (v = "" ? "" : ", ") stArr[i].v
            else if (t = "text")
                v .= stArr[i].v
            else
                sum += stArr[i].v + 0
        }
        if (t = "wait")
            v := RTrim(RTrim(Format("{:.2f}", sum), "0"), ".")
        loop idx.Length - 1                                 ; 뒤에서부터 지움 (앞 번호가 밀리지 않게)
            stArr.RemoveAt(idx[idx.Length - A_Index + 1])
        stArr[idx[1]] := {t: t, v: v}
        StCommit(idx[1])
        TrayTip("대문자아니에요", idx.Length "개 단계를 하나로 결합했습니다.", 1)
    }

    ; [단계 복제]: 고른 단계를 똑같이 하나 더 만들어 바로 아래에 넣음
    StDup(*) {
        if !(si := StSel()) {
            TrayTip("대문자아니에요", "복제할 단계를 먼저 고르세요.", 1)
            return
        }
        stArr.InsertAt(si + 1, stArr[si].Clone())
        StCommit(si + 1)
    }

    StDel(*) {
        if !(si := StSel())
            return
        stArr.RemoveAt(si)
        StCommit(Min(si, stArr.Length))
    }

    ; 단계 줄을 마우스로 끌어 놓은 자리로 옮김 ([▲ 위로]·[▼ 아래로] 대신, 2026-12-18)
    StDragRow() {                                        ; 마우스 아래 줄 번호 (목록 위·아래 바깥이면 0 / 끝줄+1)
        pt := Buffer(24, 0)
        DllCall("GetCursorPos", "ptr", pt)
        DllCall("ScreenToClient", "ptr", stLv.Hwnd, "ptr", pt)
        y := NumGet(pt, 4, "int")
        r := SendMessage(0x1012, 0, pt.Ptr, stLv)          ; LVM_HITTEST
        r := (r = 0xFFFFFFFF || r = -1) ? 0 : r + 1
        if (!r) {
            stLv.GetPos(, , , &lh)
            if (y >= 0 && y < lh)
                r := stArr.Length                          ; 마지막 줄 아래 빈 곳 = 맨 끝
        }
        return [r, y]
    }
    StDragRun(src) {
        if (src < 1 || src > stArr.Length)
            return
        dst := src
        while GetKeyState("LButton", "P") {
            ry := StDragRow(), r := ry[1], y := ry[2]
            stLv.GetPos(, , , &lh)
            if (y < 4)
                SendMessage(0x1014, 0, -20, stLv)          ; LVM_SCROLL: 위 가장자리면 위로 굴림
            else if (y > lh - 8)
                SendMessage(0x1014, 0, 20, stLv)
            if (r && r != dst) {
                dst := r
                stLv.Modify(0, "-Select")
                stLv.Modify(dst, "Select Focus Vis")       ; 놓일 자리를 표시
            }
            ToolTip(src "번 → " dst "번", , , 18)
            Sleep 30
        }
        ToolTip(, , , 18)
        if (dst = src) {
            stLv.Modify(0, "-Select"), stLv.Modify(src, "Select Focus")
            return
        }
        it := stArr.RemoveAt(src)
        stArr.InsertAt(dst, it)
        StCommit(dst)
    }

    StMove(d, *) {
        si := StSel(), j := si + d
        if (!si || j < 1 || j > stArr.Length)
            return
        t := stArr[si], stArr[si] := stArr[j], stArr[j] := t
        StCommit(j)
    }

    ; ▶ 체험하기: 3초 안에 실행할 창(예: 엑셀)을 클릭하면 그 창에서 단계를 그대로 실행해 봄 (저장하지 않음)
    StTry(*) {
        if !stArr.Length
            return
        snd := KeyTipsToSend(StepsJoinKeys(stArr))
        dlg.Opt("+OwnDialogs")
        if (MsgBox("[확인]을 누른 뒤 3초 안에 실행해 볼 창(예: 엑셀)을 클릭하세요.", "체험하기", "OKCancel Iconi") != "OK")
            return
        loop 3 {
            ToolTip(4 - A_Index "초 뒤에 실행합니다. 실행할 창을 클릭하세요.")
            Sleep 1000
        }
        ToolTip()
        pid := 0
        try pid := WinGetPID("A")
        if (pid = DllCall("GetCurrentProcessId")) {
            MsgBox("실행할 창을 클릭하지 않아서 체험하기를 취소했어요.", "체험하기", "Icon! Owner" dlg.Hwnd)
            return
        }
        UserCapsSend(snd)
    }

    KtPreview(*) {
        if !stBusy[1]
            StLoad()                                        ; 단계 목록도 같은 내용으로
        snd := KeyTipsToSend(ktKeys.Value)
        ktSend.Value := (snd = "") ? "" : snd "   (" KeyTipsLabel(ktKeys.Value) ")"
        ktSteps.Value := (snd = "") ? "" : "단계:  " KeyTipsSteps(ktKeys.Value)
    }

    ; 지금 고른 대상(앱 / 웹 화면)의 앱 이름. 웹 화면은 그 사이트의 앱이 없으면 새로 만듦
    KtTargetProg() {
        if !ktWeb.Value {
            if (ktPg.Value <= 1)
                return ""
            n := ktPg.Text
            if ktNew.Has(n) && !PROG_EXE.Has(n) && !PROG_SITE.Has(n) {   ; 처음 보는 앱/웹 → 지금 등록
                nw := ktNew[n]
                AddInstalledApp(n, nw.exe)
                if (nw.site != "") {
                    src := ProgSources()
                    for j, sx in src
                        if (sx[1] = n)
                            src[j] := [sx[1], sx[2], sx[3], sx[4] != "" ? sx[4] : nw.exe, nw.site]
                    SaveProgSources(src)
                    PROG_SITE[n] := nw.site
                }
            }
            return n
        }
        site := RegExReplace(Trim(ktSite.Value), "i)^https?://", "")
        if (site = "")
            return ""
        for n, st in PROG_SITE
            if (StrLower(st) = StrLower(site))
                return n
        exe := "chrome.exe;msedge.exe;whale.exe"
        i := ktWin.Value
        if (i >= 1 && i <= ktWins.Length)
            exe := ktWins[i].proc
        AddInstalledApp(site, exe)
        src := ProgSources()
        for j, sx in src
            if (sx[1] = site)
                src[j] := [sx[1], sx[2], sx[3], sx[4] != "" ? sx[4] : exe, site]
        SaveProgSources(src)
        PROG_SITE[site] := site
        PROG_EXE[site] := exe
        return site
    }

    ; 아래 [저장] 버튼: (G) 동작 + (J) Caps Lock 키 + (H) Key Tips 로 오토핫키를 만들어 대문자아니에요 탭에 추가
    ;   돌려주는 값: true = 저장했거나 넣은 것이 없음, false = 빠진 칸이 있어 저장하지 않음(설정 창을 닫지 않음)
    KtSaveTip(*) {
        pend := ktPending.Length ? ktPending[ktPending.Length] : ""
        if (Trim(ktName.Value) = "" && Trim(ktKeys.Value) = "" && Trim(ktCk.Value) = "" && !IsObject(pend))
            return true
        prog := KtTargetProg()
        if (prog = "") {
            MsgBox("먼저 위에서 앱을 고르거나, 웹 화면(사이트)을 골라 주세요.", "Key Tips", "Icon! Owner" dlg.Hwnd)
            return false
        }
        nm := Trim(StrReplace(ktName.Value, "|", "/"))
        if (Trim(ktKeys.Value) != "")
            snd := KeyTipsToSend(ktKeys.Value), label := "Key Tips: " KeyTipsLabel(ktKeys.Value)
        else if IsObject(pend)                              ; (H) 에서 Enter 두 번으로 넘긴 Key Tips
            snd := pend.send, label := pend.keys
        else
            snd := "", label := ""
        if (nm = "" && IsObject(pend) && Trim(ktKeys.Value) = "")
            nm := pend.desc
        if (nm != "" && label != "")                        ; 동작 뒤에 Key Tips 를 괄호로: 바이너리 파일 저장(Ctrl+Shift+2)
            nm := KtDescWithKeys(nm, KeyTipsClean(SubStr(label, 11)))
        if (nm = "" || snd = "") {
            MsgBox("동작과 Key Tips 를 넣어 주세요.`n예) 동작: 엑셀 틀 고정,  Key Tips: Alt, W, F, F`n(동작에 쓴 글이 대문자아니에요 탭의 [동작] 칸에 그대로 나옵니다.)", "Key Tips", "Icon! Owner" dlg.Hwnd)
            return false
        }
        ck := StrLower(Trim(ktCk.Value))
        if RegExMatch(ck, "^(스페이스|스페이스바|spc|spacebar)$")
            ck := "space"
        if !RegExMatch(ck, "^([a-z0-9]|f([4-9]|1[0-2])|space|tab|[;,./\[\]\\'=-])( \1)?$") {
            MsgBox("Caps Lock 과 함께 누를 키를 영문·숫자·기호 한 글자, F4~F12, space, tab 으로 넣어 주세요.`n(같은 키를 두 번 누르면 '빠르게 두 번' 단축키가 됩니다. 예: 1 1)", "Key Tips", "Icon! Owner" dlg.Hwnd)
            return false
        }
        exe := StrLower(PROG_EXE.Has(prog) ? PROG_EXE[prog] : "")
        site := PROG_SITE.Has(prog) ? PROG_SITE[prog] : ""
        edt := ktEdit[1]
        ; 불러온 기본 단축키를 같은 키로 고쳐 저장: 기본 단축키는 끄고, 같은 키의 나머지(한 번/두 번)도 지금처럼 동작하게 단계로 옮김
        bi := IsObject(edt) && edt.kind = "builtin" && CapsBaseKey(ck) = edt.baseKey
        sibs := []
        if bi {
            for row in LoadCapsHotkeys() {
                rk := StrLower(RegExReplace(row[2], "^Caps Lock \+ "))
                if (rk = row[2] || CapsBaseKey(rk) != edt.baseKey || rk = ck)
                    continue
                b := BuiltinSteps(rk)
                if !IsObject(b) {
                    MsgBox(row[2] " 를 단계로 옮길 수 없어 기본 단축키를 바꿀 수 없습니다.`nCaps Lock + 칸에 다른 키를 넣어 새 단축키로 저장하세요.", "Key Tips", "Icon! Owner" dlg.Hwnd)
                    return false
                }
                sibs.Push({ck: rk, exe: StrLower(PROG_EXE.Has(b.app) ? PROG_EXE[b.app] : ""), send: KeyTipsToSend(b.keys), prog: b.app,
                    keys: "Key Tips: " KeyTipsLabel(b.keys), desc: RegExReplace(row[3], "^\([^)]*빠르게 두 번\)\s*"), lbl: row[2]})
            }
            msg := "기본 단축키 Caps Lock + " KeyLabel(edt.k) " 를 고친 내용으로 바꿀까요?"
            if (ck != edt.k)
                msg .= "`n(키를 Caps Lock + " KeyLabel(ck) " 로 바꿔 저장합니다)"
            for x in sibs
                msg .= "`n`n같은 키의 " x.lbl " 도 지금처럼 동작하도록 단계로 옮겨 둡니다.`n  → " x.desc
            msg .= "`n`n※ 원래 코드는 파일에 그대로 두고 동작만 끕니다. 되돌리려면 대문자아니에요.ini [capsoff] 에서 " edt.baseKey " 를 지우세요."
            if (MsgBox(msg, "기본 단축키 고치기", "YesNo Icon? Owner" dlg.Hwnd) != "Yes")
                return false
        }
        if (!bi && ck != CapsBaseKey(ck) && exe = "" && site = "" && ReservedCapsKeys().Has(CapsBaseKey(ck))) {   ; 앱을 고르면 기본 단축키 키도 '빠르게 두 번' 가능 (예: Excel 의 P P, 2026-12-21)
            MsgBox("Caps Lock + " KeyLabel(CapsBaseKey(ck)) " 는 대문자아니에요 기본 단축키라 '빠르게 두 번'으로는 쓸 수 없습니다.", "Key Tips", "Icon! Owner" dlg.Hwnd)
            return false
        }
        if (!bi && exe = "" && site = "" && ReservedCapsKeys().Has(ck)) {
            MsgBox("Caps Lock + " KeyLabel(ck) " 는 대문자아니에요 기본 단축키라 모든 프로그램용으로는 쓸 수 없습니다.", "Key Tips", "Icon! Owner" dlg.Hwnd)
            return false
        }
        keep := []
        for x in LoadCapsMap() {
            if (IsObject(edt) && edt.kind = "user" && x.ck = edt.e.ck && x.exe = edt.e.exe && x.prog = edt.e.prog
                && x.desc = edt.e.desc && x.keys = edt.e.keys && edt.e.ck = ck && edt.e.exe = exe)
                continue                                    ; 불러와 고친 단축키를 같은 키·같은 앱으로 저장: 예전 것을 바꿈
                                                            ; (Caps Lock + 키나 앱을 바꿨으면 불러온 것은 그대로 두고 새로 추가 - 2026-12-17)
            if (!IsObject(edt) && x.prog = prog && x.desc = nm && SubStr(x.keys, 1, 9) = "Key Tips:")
                continue                                    ; 새로 만들 때: 같은 기능의 예전 Key Tips 는 새로 바꿈
            xsite := PROG_SITE.Has(x.prog) ? PROG_SITE[x.prog] : ""
            if (x.ck = ck && x.exe = exe && xsite = site) {
                if (MsgBox("Caps Lock + " KeyLabel(ck) " 는 이미 [" x.prog "] " x.desc " 에 지정되어 있습니다.`n이 Key Tips 로 바꿀까요?", "Key Tips", "YesNo Icon? Owner" dlg.Hwnd) != "Yes")
                    return false
                continue
            }
            keep.Push(x)
        }
        keep.Push({ck: ck, exe: exe, send: snd, prog: prog, keys: label, desc: nm})
        if bi {                                             ; 같은 키의 나머지 기본 동작도 단계로 저장
            for x in sibs {
                dup := false
                for y in keep
                    if (y.ck = x.ck && y.exe = x.exe)
                        dup := true
                if !dup
                    keep.Push({ck: x.ck, exe: x.exe, send: x.send, prog: x.prog, keys: x.keys, desc: x.desc})
            }
        }
        SaveCapsMap(keep)                                   ; 저장하면 바로 동작 + 대문자아니에요 탭 목록에 추가
        if bi {                                             ; 기본 단축키는 끔 ([capsoff])
            CAPS_OFF[edt.baseKey] := 1
            if CAPS_DBL.Has(edt.baseKey)                    ; 같은 키의 한 번·두 번은 단계로 옮겼으니 둘 다 끔
                CAPS_OFF[edt.baseKey " " edt.baseKey] := 1
            t := ""
            for kk in CAPS_OFF
                t .= (t = "" ? "" : ";") kk
            IniWrite(t, INI, "capsoff", "keys")
        }
        wasEdit := IsObject(edt)
        ktEdit[1] := ""
        ktPending.Length := 0
        ktName.Value := "", ktKeys.Value := "", ktCk.Value := "", ktSend.Value := "", ktSteps.Value := ""
        StLoad()
        Reread()
        KtFillTips()
        CoChanged()
        addNew := wasEdit && edt.kind = "user" && (edt.e.ck != ck || edt.e.exe != exe)
        ktInfo.Value := (addNew ? "새로 추가했습니다 (불러온 단축키는 그대로): [" : wasEdit ? "고쳐서 저장했습니다: [" : "저장했습니다: [") prog "] Caps Lock + " KeyLabel(ck) " → " nm "  - 대문자아니에요 탭 목록에 반영됨"
        TrayTip("대문자아니에요", "Caps Lock + " KeyLabel(ck) " → " nm "  (" prog ")", 1)
        return true
    }

    KtFillTips() {
        ktRows.Length := 0
        ktLv.Opt("-Redraw")
        ktLv.Delete()
        for x in LoadCapsMap()
            if (SubStr(x.keys, 1, 9) = "Key Tips:") {
                ktRows.Push(x)
                ktLv.Add("", "", Trim(SubStr(x.keys, 10)), "Caps Lock +", KeyLabel(x.ck))
            }
        for x in ktPending {                                   ; 키를 아직 안 정한 줄 (오른쪽 칸 비어 있음)
            ktRows.Push(x)
            ktLv.Add("", "", Trim(SubStr(x.keys, 10)), "Caps Lock +", "")
        }
        ktLv.ModifyCol(1, 0), ktLv.ModifyCol(2, "480 Center"), ktLv.ModifyCol(3, "130 Center"), ktLv.ModifyCol(4, "120 Center")
        ktLv.Opt("+Redraw")
    }

    KtPickTip(ctl, row, isSel) {
        if (!isSel || row < 1 || row > ktRows.Length)
            return
        x := ktRows[row]
        ktName.Value := x.desc
        ktKeys.Value := Trim(SubStr(x.keys, 10))
        ktCk.Value := KeyLabel(x.ck)
        KtPreview()
    }

    ; 목록에서 누른 칸이 오른쪽(키) 칸이면 그 칸 위에 입력칸을 띄움
    KtLvClick(ctl, row) {
        if (row < 1 || row > ktRows.Length)
            return
        pt := Buffer(8)
        CoordMode "Mouse", "Screen"
        MouseGetPos(&sx, &sy)
        NumPut("int", sx, "int", sy, pt)
        DllCall("ScreenToClient", "ptr", ktLv.Hwnd, "ptr", pt)
        ht := Buffer(24, 0)
        NumPut("int", NumGet(pt, 0, "int"), "int", NumGet(pt, 4, "int"), ht)
        SendMessage(0x1039, 0, ht, ktLv)                       ; LVM_SUBITEMHITTEST
        if (NumGet(ht, 16, "int") != 3)                         ; 맨 오른쪽 칸(키)만
            return
        KtOpenCell(row)
    }

    ; row 줄의 키 칸 위에 입력칸(커서)을 띄움
    KtOpenCell(row) {
        rc := Buffer(16, 0)
        NumPut("int", 3, rc, 4), NumPut("int", 0, rc, 0)       ; top = 칸 번호, left = LVIR_BOUNDS
        SendMessage(0x1038, row - 1, rc, ktLv)                  ; LVM_GETSUBITEMRECT
        DllCall("MapWindowPoints", "ptr", ktLv.Hwnd, "ptr", dlg.Hwnd, "ptr", rc, "uint", 2)
        x := NumGet(rc, 0, "int"), y := NumGet(rc, 4, "int"), w := NumGet(rc, 8, "int") - x, h := NumGet(rc, 12, "int") - y
        ktCellRow[1] := row
        ktCell.Value := KeyLabel(ktRows[row].ck)
        sc := 96 / A_ScreenDPI
        ktCell.Move(Round((x + 1) * sc), Round(y * sc), Round((w - 2) * sc), Round((h + 1) * sc))
        ktCell.Visible := true
        DllCall("SetWindowPos", "ptr", ktCell.Hwnd, "ptr", 0, "int", 0, "int", 0, "int", 0, "int", 0, "uint", 0x13)   ; 맨 위로
        ktCell.Focus()
        SendMessage(0xB1, 0, -1, ktCell)                        ; 글자 전체 선택 → 바로 새 키 입력
    }

    KtCellCancel() {
        ktCellRow[1] := 0
        ktCell.Visible := false
        try ktLv.Focus()
    }

    ; 입력한 키로 그 줄의 Caps Lock 키를 바꿈
    ; Key Tips 칸에서 Enter → 아래 목록에 새 줄로 옮기고, 그 줄의 오른쪽 칸에 입력 커서
    KtKeysEnter(*) {
        prog := KtTargetProg()
        if (prog = "") {
            MsgBox("먼저 위에서 앱을 고르거나, 웹 화면(사이트)을 골라 주세요.", "Key Tips", "Icon! Owner" dlg.Hwnd)
            return
        }
        snd := KeyTipsToSend(ktKeys.Value)
        if (snd = "") {
            MsgBox("Key Tips 를 넣어 주세요. 예) Alt, W, F, F", "Key Tips", "Icon! Owner" dlg.Hwnd)
            return
        }
        lbl := KeyTipsLabel(ktKeys.Value)
        nm := Trim(StrReplace(ktName.Value, "|", "/"))
        nm := (nm = "") ? KeyTipsClean(lbl) : KtDescWithKeys(nm, KeyTipsClean(lbl))
        ktPending.Push({pending: true, ck: "", exe: StrLower(PROG_EXE.Has(prog) ? PROG_EXE[prog] : ""), send: snd,
            prog: prog, keys: "Key Tips: " lbl, desc: nm})
        ktKeys.Value := "", ktSend.Value := "", ktSteps.Value := ""
        StLoad()
        KtFillTips()
        ktCk.Focus()                                       ; 다음: (J) Caps Lock + 칸
        ktInfo.Value := "Caps Lock + 칸에서 함께 누를 키를 누르고 Enter 를 두 번 누르면 저장됩니다."
    }

    KtCkRecStart(*) {
        if ktCkIH[1]
            return
        ih := InputHook("L0 I")
        ih.KeyOpt("{All}", "NS")
        ih.OnKeyDown := KtCkRecDown
        ih.Start()
        ktCkIH[1] := ih
    }

    KtCkRecStop(*) {
        ktCkEnt[1] := false
        if ktCkIH[1] {
            try ktCkIH[1].Stop()
            ktCkIH[1] := 0
        }
    }

    KtCkRecDown(ih, vk, sc) {
        name := GetKeyName(Format("vk{:x}sc{:x}", vk, sc))
        if (name = "" || RegExMatch(name, "i)^[LR]?(Shift|Control|Alt|Win)$"))
            return                                          ; Shift·Ctrl·Alt·Win 은 무시
        if (name = "Enter" || name = "NumpadEnter") {
            SetTimer(KtCkEnter, -10)
            return
        }
        ktCkEnt[1] := false
        if (name = "Backspace" || name = "Delete") {
            ktCk.Value := ""
            return
        }
        k := StrLower(name)
        if RegExMatch(k, "^numpad(\d)$", &nm)
            k := nm[1]
        if !RegExMatch(k, "^([a-z0-9]|f([4-9]|1[0-2])|space|tab|[;,./\[\]\\'=-])$") {
            ktInfo.Value := "[" name "] 키는 Caps Lock 과 함께 쓸 수 없습니다. (영문·숫자·기호, F4~F12, Space, Tab)", TrayTip("대문자아니에요", "[" name "] 키는 Caps Lock 과 함께 쓸 수 없습니다. (영문·숫자·기호, F4~F12, Space, Tab)", 2)
            return
        }
        if (ktCk.Value = KeyLabel(k " " k)) {            ; 세 번 연속은 금지 - 두 번 그대로 둠 (2026-12-21)
            ktInfo.Value := "Caps Lock + " KeyLabel(k " " k) " (빠르게 두 번) - 세 번 연속은 쓸 수 없습니다. 다른 키를 누르면 바뀝니다."
            return
        }
        k := (ktCk.Value = KeyLabel(k)) ? k " " k : k     ; 같은 키를 한 번 더 누르면 "빠르게 두 번"
        ktCk.Value := KeyLabel(k)
        n := StrLen(ktCk.Value)
        SendMessage(0xB1, n, n, ktCk)
        ktInfo.Value := "Caps Lock + " KeyLabel(k) (InStr(k, " ") ? " (빠르게 두 번)" : "  - 같은 키를 한 번 더 누르면 '빠르게 두 번'") "  - Enter 를 두 번 누르면 저장합니다."
    }

    ; Caps Lock + 칸에서 Enter 두 번 → 아래 목록(대문자아니에요 칸)으로 보냄
    ;   보낼 줄: 목록에서 고른 줄 → 없으면 키를 아직 안 정한 마지막 줄 → 없으면 맨 아래 줄
    KtCkEnter(*) {    ; (녹음기에서 Enter 를 받으면 호출)
        if !ktCkEnt[1] {
            ktCkEnt[1] := true
            ktInfo.Value := "Enter 를 한 번 더 누르면 저장합니다."
            return
        }
        ktCkEnt[1] := false
        if (Trim(ktCk.Value) = "") {
            ktInfo.Value := "Caps Lock + 칸에 키를 먼저 넣어 주세요.", TrayTip("대문자아니에요", "Caps Lock + 칸에 키를 먼저 넣어 주세요.", 2)
            return
        }
        if IsObject(ktEdit[1]) {                            ; 불러온 단축키를 고치는 중이면 그 단축키를 바꿔 저장
            KtSaveTip()
            return
        }
        ; 저장할 Key Tips: (H) 칸에서 Enter 두 번으로 넘긴 것. 아직 (H) 칸에 남아 있으면 지금 넘김
        if (!ktPending.Length && Trim(ktKeys.Value) != "")
            KtKeysEnter()
        if !ktPending.Length {
            ktInfo.Value := "단계를 먼저 넣어 주세요. ([키 입력] 등)", TrayTip("대문자아니에요", "단계를 먼저 넣어 주세요. ([키 입력] 등)", 2)
            return
        }
        KtFillTips()
        row := 0
        loop ktRows.Length
            if ktRows[ktRows.Length - A_Index + 1].HasOwnProp("pending") {
                row := ktRows.Length - A_Index + 1
                break
            }
        if !row
            return
        ktCellRow[1] := row
        ktCell.Value := Trim(ktCk.Value)
        KtCellCommit()
        ktCk.Value := ""
    }

    KtCellCommit() {
        row := ktCellRow[1]
        if !row
            return
        ktCellRow[1] := 0
        ktCell.Visible := false
        if (row > ktRows.Length)
            return
        d := ktRows[row]
        ck := StrLower(Trim(ktCell.Value))
        if RegExMatch(ck, "^(스페이스|스페이스바|spc|spacebar)$")
            ck := "space"
        if (ck = "" || ck = d.ck)
            return
        isNew := d.HasOwnProp("pending")
        if !RegExMatch(ck, "^([a-z0-9]|f([4-9]|1[0-2])|space|tab|[;,./\[\]\\'=-])( \1)?$") {
            MsgBox("Caps Lock 과 함께 누를 키를 영문·숫자·기호 한 글자, F4~F12, space, tab 으로 넣어 주세요.`n(같은 키를 두 번 누르면 '빠르게 두 번' 단축키가 됩니다. 예: 1 1)", "Key Tips", "Icon! Owner" dlg.Hwnd)
            return
        }
        site := PROG_SITE.Has(d.prog) ? PROG_SITE[d.prog] : ""
        if (ck != CapsBaseKey(ck) && d.exe = "" && site = "" && ReservedCapsKeys().Has(CapsBaseKey(ck))) {
            MsgBox("Caps Lock + " KeyLabel(CapsBaseKey(ck)) " 는 대문자아니에요 기본 단축키라 '빠르게 두 번'으로는 쓸 수 없습니다.", "Key Tips", "Icon! Owner" dlg.Hwnd)
            return
        }
        if (d.exe = "" && site = "" && ReservedCapsKeys().Has(ck)) {
            MsgBox("Caps Lock + " KeyLabel(ck) " 는 대문자아니에요 기본 단축키라 모든 프로그램용으로는 쓸 수 없습니다.", "Key Tips", "Icon! Owner" dlg.Hwnd)
            return
        }
        keep := []
        for x in LoadCapsMap() {
            if (x.prog = d.prog && x.ck = d.ck && x.desc = d.desc && x.keys = d.keys) {
                x.ck := ck
                keep.Push(x)
                continue
            }
            xsite := PROG_SITE.Has(x.prog) ? PROG_SITE[x.prog] : ""
            if (x.ck = ck && x.exe = d.exe && xsite = site) {
                if (MsgBox("Caps Lock + " KeyLabel(ck) " 는 이미 [" x.prog "] " x.desc " 에 지정되어 있습니다.`n이 Key Tips 로 바꿀까요?", "Key Tips", "YesNo Icon? Owner" dlg.Hwnd) != "Yes")
                    return
                continue
            }
            keep.Push(x)
        }
        if isNew {                                              ; 새 줄: 이제 저장
            keep.Push({ck: ck, exe: d.exe, send: d.send, prog: d.prog, keys: d.keys, desc: d.desc})
            loop ktPending.Length
                if (ktPending[A_Index] = d) {
                    ktPending.RemoveAt(A_Index)
                    break
                }
        }
        SaveCapsMap(keep)
        Reread()
        KtFillTips()
        ktInfo.Value := (isNew ? "저장했습니다: " : "바꿨습니다: ") d.desc " → Caps Lock + " KeyLabel(ck) "  (대문자아니에요 탭에도 반영)"
    }

    KtDelTip(*) {
        row := ktLv.GetNext(0)
        if (row < 1 || row > ktRows.Length) {
            MsgBox("아래 목록에서 삭제할 줄을 고르세요.", "Key Tips", "Iconi Owner" dlg.Hwnd)
            return
        }
        d := ktRows[row]
        if d.HasOwnProp("pending") {                            ; 아직 저장 안 한 줄은 그냥 지움
            loop ktPending.Length
                if (ktPending[A_Index] = d) {
                    ktPending.RemoveAt(A_Index)
                    break
                }
            KtFillTips()
            return
        }
        if (MsgBox("[" d.prog "] Caps Lock + " KeyLabel(d.ck) " → " d.desc " 를 삭제할까요?", "Key Tips", "YesNo Icon? Owner" dlg.Hwnd) != "Yes")
            return
        keep := []
        for x in LoadCapsMap()
            if !(x.prog = d.prog && x.ck = d.ck && x.desc = d.desc && x.keys = d.keys)
                keep.Push(x)
        SaveCapsMap(keep)
        Reread()
        KtFillTips()
        ktInfo.Value := "삭제했습니다. (대문자아니에요 탭에서도 빠짐)"
    }

    ; ----- 앱 단축키 탭 동작 -----
    ; 프로그램 추가/제거 창에서 바뀌었을 때
    ProgChanged() {
        CoChanged()
        Reread()
    }

    ; 앱 목록 새로 고침 (앱 검색 칸에 글자가 있으면 이름에 그 글자가 든 앱만)
    CoChanged(*) {
        hid := ProgHidden(), q := SearchKey(pgEd.Value)
        names := [], pseen := Map("모두의 AI⁺⁺", 1)            ; 모두의 AI⁺⁺ 는 이 목록에 넣지 않음
        for e in PROG_LIST
            if (!hid.Has(e.prog) && !pseen.Has(e.prog))
                pseen[e.prog] := 1, names.Push(e.prog)
        for x in ProgSources()
            if (!hid.Has(x[1]) && !pseen.Has(x[1]))
                pseen[x[1]] := 1, names.Push(x[1])
        pgMatch.Clear(), pgInst.Clear()
        progs := []
        for n in names
            if (q = "" || InStr(SearchKey(n), q) || (PROG_EXE.Has(n) && InStr(SearchKey(PROG_EXE[n]), q)))
                pgMatch[n] := 1, progs.Push(n)
        nList := progs.Length
        ; 컴퓨터에 설치된 앱 중 목록에 없는 것도 함께 보여 줌 (고르면 목록에 추가)
        if (q != "") {
            if !InstalledAppsReady()
                pcnt.Value := "설치된 앱 찾는 중..."
            low := Map()
            for n in names
                low[StrLower(n)] := 1
            for a in InstalledApps()
                if (InStr(SearchKey(a.name), q) || InStr(SearchKey(a.exe), q)) && !low.Has(StrLower(a.name)) {
                    lbl := "[설치됨] " a.name
                    if !pgInst.Has(lbl)
                        pgInst[lbl] := a, progs.Push(lbl)
                }
        }
        progs.InsertAt(1, q = "" ? "All" : "검색된 앱 모두 (" nList "개)")   ; All = 모든 앱의 단축키 (모두의 AI⁺⁺ 는 목록에서 뺌)
        ddPg.Delete()
        ddPg.Add(progs)
        ddPg.Choose(nList = 1 ? 2 : 1)               ; 목록 앱이 하나만 찾아지면 그 앱을 바로 고름
        FillProg()
    }

    ; [설치됨] 앱을 고르면 앱 단축키 목록에 추가할지 물어봄
    PgChanged(*) {
        lbl := ddPg.Text
        if !pgInst.Has(lbl) {
            FillProg()
            return
        }
        a := pgInst[lbl]
        FillProg()
        if (MsgBox("[" a.name "] 은(는) 컴퓨터에 설치되어 있지만 앱 단축키 목록에 없습니다.`n목록에 추가할까요?"
                 . (a.exe != "" ? "`n(실행파일: " a.exe ")" : ""), "앱 추가", "YesNo Icon? Owner" dlg.Hwnd) != "Yes")
            return
        AddInstalledApp(a.name, a.exe)
        pgEd.Value := a.name
        CoChanged()
        for i, n in ControlGetItems(ddPg)
            if (n = a.name)
                ddPg.Choose(i)
        FillProg()
        MsgBox("[" a.name "] 을(를) 추가했습니다.`n단축키는 [앱/웹 단축키 추가/제거] 에서 공식 단축키 도움말 주소를 넣고`n"
            . "[체크한 앱/웹 업데이트] 로 받아 올 수 있습니다.", "앱 추가", "Iconi Owner" dlg.Hwnd)
    }

    CapsOf(e, cm) {
        for x in cm
            if (x.prog = e.prog)
                for pt in EntryParts(e)
                    if (x.keys = pt.keys && (x.keys != "(직접 지정)" || x.desc = pt.desc))
                        return "Caps Lock + " KeyLabel(x.ck)
        return ""
    }

    FillProg(*) {
        pg := ddPg.Text, q := StrLower(Trim(pflt.Value))
        cm := LoadCapsMap(), hid := ProgHidden()
        shownRows.Length := 0
        plv.Opt("-Redraw")
        plv.Delete()
        ; 앱/웹 이름 오름차순 (같은 앱 안에서는 원래 순서)
        pOrd := ""
        for i, e in PROG_LIST {
            if hid.Has(e.prog) || (ddPg.Value <= 1 ? !pgMatch.Has(e.prog) : e.prog != pg)   ; All = 모든 앱
                continue
            caps := CapsOf(e, cm)
            if (q != "" && !InStr(StrLower(e.prog " " e.keys " " e.desc " " caps), q))
                continue
            pOrd .= (pOrd = "" ? "" : "`n") StrLower(e.prog) Chr(1) Format("{:06}", i)
        }
        for ln in (pOrd = "" ? [] : StrSplit(Sort(pOrd), "`n")) {
            e := PROG_LIST[Integer(SubStr(ln, InStr(ln, Chr(1)) + 1))]
            shownRows.Push(e)
            plv.Add("", shownRows.Length, e.prog, e.desc, e.keys)   ; (Caps Lock+ 칸은 뺌)
        }
        plv.ModifyCol(1, "70 Integer Center"), plv.ModifyCol(2, 125), plv.ModifyCol(3, 335)
        try pAll.Value := 0
        plv.ModifyCol(4, 195)
        plv.Opt("+Redraw")
        tot := 0
        for e in PROG_LIST
            if !hid.Has(e.prog)
                tot++
        pTot[1] := tot
        PCntUpd()
        if pSort[1]
            PSortApply()                                               ; 목록을 다시 채워도 고른 정렬 유지
    }

    PSortClick(col, *) {
        pSort[2] := (pSort[1] = col && pSort[2] = 1) ? -1 : 1           ; 같은 칸을 다시 누르면 방향 바꿈
        pSort[1] := col
        PSortApply()
    }

    ; 보이는 줄을 고른 칸 기준으로 다시 늘어놓음 (체크 상태 유지, 번호는 1부터 다시 매김, 빈 칸은 항상 맨 뒤)
    PSortApply() {
        col := pSort[1], desc := (pSort[2] = -1)
        loop 3
            pHdrs[A_Index + 1].Value := pTitles[A_Index + 1] (A_Index + 1 = col ? (desc ? " ▼" : " ▲") : "")
        n := plv.GetCount()
        if (!col || !n)
            return
        chk := Map(), r := 0
        while (r := plv.GetNext(r, "C"))
            chk[r] := 1
        s := ""
        loop n {
            v := StrLower(plv.GetText(A_Index, col))
            e := (v = "") ? (desc ? "0" : "1") : (desc ? "1" : "0")
            s .= (A_Index = 1 ? "" : "`n") e v Chr(1) Format("{:06}", desc ? 999999 - A_Index : A_Index)
        }
        data := []
        for ln in StrSplit(Sort(s, desc ? "R" : ""), "`n") {
            i := Integer(SubStr(ln, InStr(ln, Chr(1)) + 1))
            i := desc ? 999999 - i : i
            data.Push([shownRows[i], plv.GetText(i, 2), plv.GetText(i, 3), plv.GetText(i, 4), chk.Has(i)])
        }
        plv.Opt("-Redraw")
        plv.Delete()
        shownRows.Length := 0
        for d in data {
            shownRows.Push(d[1])
            plv.Add(d[5] ? "Check" : "", shownRows.Length, d[2], d[3], d[4])
        }
        plv.Opt("+Redraw")
        PCntUpd()
    }

    ; 개수 표시: 체크 n  ·  보이는 줄 수 / 전체 줄 수
    PCntUpd(*) {
        n := 0, r := 0
        while (r := plv.GetNext(r, "C"))
            n += 1
        pcnt.Value := "체크 " n "  ·  " plv.GetCount() " / " pTot[1] "개"
    }

    ; [체크한 단축키 삭제] / Delete 키: 체크한 단축키를 목록에서 지움 (확인 팝업)
    DelProgShortcuts(*) {
        sel := [], r := 0, withCaps := 0, cm := LoadCapsMap()
        while (r := plv.GetNext(r, "C"))
            if (r <= shownRows.Length) {
                e := shownRows[r]
                if (CapsOf(e, cm) != "")
                    withCaps++
                else
                    sel.Push(e)
            }
        dlg.Opt("+OwnDialogs")
        if !sel.Length {
            MsgBox(withCaps ? "체크한 단축키에는 모두 Caps Lock 키가 지정되어 있어 지울 수 없습니다.`n먼저 [해제] 를 누르세요."
                            : "삭제할 단축키의 왼쪽 체크박스를 먼저 체크하세요.", "단축키 삭제", "Iconi")
            return
        }
        txt := ""
        for i, e in sel
            if (i <= 15)
                txt .= "`n  · [" e.prog "] " e.keys "  →  " e.desc
        if (sel.Length > 15)
            txt .= "`n  … 외 " (sel.Length - 15) "개"
        if (MsgBox(sel.Length "개 단축키를 삭제할까요?" txt
                 . (withCaps ? "`n`n※ Caps Lock 키가 지정된 " withCaps "개는 빼고 지웁니다. (먼저 [해제] 하세요)" : "")
                 . "`n`n삭제한 단축키도 나중에 [체크한 앱/웹 업데이트]를 하면 다시 받아 올 수 있습니다.", "단축키 삭제", "YesNo Icon! Default2") != "Yes")
            return
        dm := LoadDeletedShortcuts()
        for e in sel {
            for pt in EntryParts(e)                        ; 합쳐진 줄이면 원래 줄들을 모두 삭제 기록
                dm[StrLower(e.prog "|" NormKeys(pt.keys) "|" Trim(pt.desc))] := 1
            i := PROG_LIST.Length
            while (i >= 1) {
                if (PROG_LIST[i] = e) {
                    PROG_LIST.RemoveAt(i)
                    break
                }
                i--
            }
        }
        SaveDeletedShortcuts(dm)
        FillProg()
        TrayTip("대문자아니에요", sel.Length "개 단축키를 삭제했습니다.", 1)
    }

    ProgSelected(ctl, row, isSel) {
        if (!isSel || row < 1 || row > shownRows.Length)
            return
        e := shownRows[row]
        ; 칸이 좁아 잘려 보이는 기능·단축키 설명을 고른 줄 바로 아래에 다 보여 줌 (몇 초 뒤 사라짐)
        if (StrLen(e.desc) > 22 || StrLen(e.keys) > 16) {
            rc := Buffer(16, 0)
            NumPut("int", 0, rc)                                       ; LVIR_BOUNDS
            SendMessage(0x100E, row - 1, rc.Ptr, plv)                  ; LVM_GETITEMRECT
            pt := Buffer(8, 0)
            NumPut("int", NumGet(rc, 0, "int") + 60, "int", NumGet(rc, 12, "int") + 2, pt)
            DllCall("ClientToScreen", "ptr", plv.Hwnd, "ptr", pt)
            CoordMode("ToolTip", "Screen")
            ToolTip("기능: " e.desc "`nshortcuts/keytips: " e.keys, NumGet(pt, 0, "int"), NumGet(pt, 4, "int"), 19)
            SetTimer(() => ToolTip(, , , 19), -6000)
        } else
            ToolTip(, , , 19)
        sdEd.Value := ToAhkSend(EntryParts(e)[1].keys)            ; 원래 표기로 (화면에는 띄어쓰기 없이 보임)
        ckEd.Value := ""
        for x in LoadCapsMap()
            if (x.prog = e.prog)
                for pt in EntryParts(e)
                    if (x.keys = pt.keys && (x.keys != "(직접 지정)" || x.desc = pt.desc))
                        ckEd.Value := KeyLabel(x.ck), sdEd.Value := x.send
        pinfo.Value := ""                                     ; (보낼 키 칸을 화면에서 뺐으므로 안내도 띄우지 않음)
    }

    AssignCaps(*) {
        row := plv.GetNext(0)
        if row
            e := shownRows[row]
        else if (ddPg.Value > 1 && !pgInst.Has(ddPg.Text)) {
            ; 목록에 없는 기능(예: 위하고 분개장 화면으로 이동)을 이 앱에 직접 지정
            ib := InputBox("[" ddPg.Text "] 에서 Caps Lock + 키로 할 기능의 이름을 넣어 주세요.`n(예: 분개장 화면으로 이동)", "Caps Lock 단축키 - 직접 지정", "w380 h150")
            if (ib.Result != "OK" || Trim(ib.Value) = "")
                return
            e := {co: "", prog: ddPg.Text, cat: "직접 지정", keys: "(직접 지정)", desc: Trim(StrReplace(ib.Value, "|", "/"))}
        } else {
            MsgBox("목록에서 단축키를 고르세요.`n목록에 없는 기능을 지정하려면 위쪽 앱 칸에서 앱 하나를 고르고 [지정]을 누르세요.", "Caps Lock 단축키", "Iconi Owner" dlg.Hwnd)
            return
        }
        ck := StrLower(Trim(ckEd.Value))
        if RegExMatch(ck, "^(스페이스|스페이스바|spc|spacebar)$")
            ck := "space"
        if !RegExMatch(ck, "^([a-z0-9]|f([4-9]|1[0-2])|space|tab|[;,./\[\]\\'=-])$") {
            MsgBox("Caps Lock 과 함께 누를 키를 영문·숫자·기호 한 글자, F4~F12, space, tab 으로 넣어 주세요.", "Caps Lock 단축키", "Icon! Owner" dlg.Hwnd)
            return
        }
        snd := Trim(sdEd.Value)
        if (snd = "" || InStr(snd, "|")) {
            MsgBox("보낼 키를 AHK 표기로, 또는 이동할 화면 주소를 넣어 주세요.`n예) Ctrl+Shift+V → ^+v,  한글 Ctrl+N, T → ^n,t,  Alt+H, O, I → !h,o,i`n"
                . "    화면 이동 → https://smarta.wehago.com/#/... (브라우저 지금 탭에서 그 주소로 이동)", "Caps Lock 단축키", "Icon! Owner" dlg.Hwnd)
            return
        }
        exe := PROG_EXE.Has(e.prog) ? PROG_EXE[e.prog] : ""
        site := PROG_SITE.Has(e.prog) ? PROG_SITE[e.prog] : ""
        ; 모든 앱(Windows)용으로는 대문자아니에요 기본 단축키를 덮어쓸 수 없음 - 앱(·사이트)별이면 그 앱에서만 다른 기능으로 사용 가능
        if (exe = "" && site = "" && ReservedCapsKeys().Has(ck)) {
            MsgBox("Caps Lock + " KeyLabel(ck) " 는 대문자아니에요 기본 단축키입니다.`n모든 프로그램용으로는 바꿀 수 없고, 특정 앱(엑셀·위하고 등)에만 다른 기능으로 지정할 수 있습니다.", "Caps Lock 단축키", "Icon! Owner" dlg.Hwnd)
            return
        }
        keep := []
        for x in LoadCapsMap() {
            if (x.prog = e.prog && x.keys = e.keys && x.desc = e.desc)
                continue                                   ; 같은 단축키의 예전 지정은 새로 바꿈
            xsite := PROG_SITE.Has(x.prog) ? PROG_SITE[x.prog] : ""
            ; 같은 키라도 동작하는 앱·사이트가 다르면 함께 둘 수 있음. 앱과 사이트가 모두 같을 때만 겹침
            if (x.ck = ck && x.exe = StrLower(exe) && xsite = site) {
                if (MsgBox("Caps Lock + " KeyLabel(ck) " 는 이미 [" x.prog "] " x.desc " 에 지정되어 있습니다.`n이 단축키로 바꿀까요?", "Caps Lock 단축키", "YesNo Icon? Owner" dlg.Hwnd) != "Yes")
                    return
                continue
            }
            keep.Push(x)
        }
        keep.Push({ck: ck, exe: StrLower(exe), send: snd, prog: e.prog, keys: e.keys, desc: e.desc})
        if !row                                             ; 직접 지정한 기능도 목록에 한 줄로 남김 (해제할 수 있게)
            AddProgEntries([e])
        SaveCapsMap(keep)
        FillProg()
        Reread()
        pinfo.Value := "지정 완료" (ReservedCapsKeys().Has(ck) ? " (이 앱에서만 기본 기능 대신 동작)" : " (대문자아니에요 탭에도 추가됨)")
    }

    RemoveCaps(*) {
        row := plv.GetNext(0)
        if !row
            return
        e := shownRows[row]
        keep := [], removed := false
        for x in LoadCapsMap() {
            hit := false
            if (x.prog = e.prog)
                for pt in EntryParts(e)
                    if (x.keys = pt.keys && (x.keys != "(직접 지정)" || x.desc = pt.desc))
                        hit := true
            if hit {
                removed := true
                continue
            }
            keep.Push(x)
        }
        if !removed {
            pinfo.Value := "지정된 Caps Lock 단축키가 없습니다."
            return
        }
        SaveCapsMap(keep)
        FillProg()
        Reread()
        ckEd.Value := ""
        pinfo.Value := "해제 완료 (대문자아니에요 탭에서도 뺌)"
    }

    ; ----- 앱 단축키: 다운로드 / 온라인 업데이트 -----
    ProgDownloadMenu(*) {
        m := Menu()
        m.Add("엑셀 (.xlsx)",  (*) => DoProgDownload("xlsx"))
        m.Add("세종대왕만세(.hwp)",   (*) => DoProgDownload("hwp"))
        m.Add("워드 (.docx)",  (*) => DoProgDownload("docx"))
        m.Add("메모장 (.txt)", (*) => DoProgDownload("txt"))
        btnPDown.GetPos(&bx, &by, , &bh)
        m.Show(bx, by + bh)
    }

    DoProgDownload(fmt) {
        rows := [["번호", "앱/웹", "기능", "shortcuts/keytips"]]
        loop plv.GetCount() {
            r := A_Index, line := []
            loop 4
                line.Push(plv.GetText(r, A_Index))
            rows.Push(line)
        }
        if (rows.Length = 1) {
            MsgBox("목록이 비어 있어 저장할 내용이 없습니다.", "다운로드", "Icon! Owner" dlg.Hwnd)
            return
        }
        dlg.Opt("+OwnDialogs")
        names := Map("xlsx", "엑셀 파일 (*.xlsx)", "txt", "텍스트 파일 (*.txt)", "docx", "워드 문서 (*.docx)", "hwp", "세종대왕만세 (*.hwp)")
        def := EnvGet("USERPROFILE") "\Downloads\앱단축키_" FormatTime(, "yyyyMMdd") "." fmt
        path := FileSelect("S16", def, "앱 단축키 저장", names[fmt])
        if (path = "")
            return
        if !RegExMatch(path, "i)\." fmt "$")
            path .= "." fmt
        try {
            saved := ExportHotkeys(rows, fmt, path, "앱 단축키 목록")
        } catch as e {
            MsgBox("저장하지 못했습니다.`n" e.Message, "다운로드", "Iconx Owner" dlg.Hwnd)
            return
        }
        if (MsgBox("저장했습니다.`n" saved "`n`n지금 열어 볼까요?", "다운로드", "YesNo Iconi Owner" dlg.Hwnd) = "Yes")
            try Run('"' saved '"')
    }

    ShowUpdState() {
        last := ""
        try last := IniRead(INI, "progupd", "last", "")
        if ProgUpdateDoneToday() {
            pupd.Value := "오늘(" FormatTime(, "MM-dd") ") 업데이트 완료 · 내일 다시 가능"
            btnUpd.Enabled := false
        } else {
            pupd.Value := "마지막 업데이트: " (last = "" ? "없음" : SubStr(last, 1, 4) "-" SubStr(last, 5, 2) "-" SubStr(last, 7, 2))
                . "  (하루에 한 번)"
            btnUpd.Enabled := true
        }
    }

    UpdateProg(*) {
        if ProgUpdateDoneToday() {
            MsgBox("업데이트는 하루에 한 번만 할 수 있습니다. 내일 다시 해 주세요.", "온라인 업데이트", "Iconi Owner" dlg.Hwnd)
            ShowUpdState()
            return
        }
        if (MsgBox("추가된 프로그램들의 공식 도움말에서 단축키 목록을 받아 와, 지금 목록에 없는 단축키를 추가합니다.`n"
                 . "업데이트는 하루에 한 번만 할 수 있습니다. 지금 할까요?", "온라인 업데이트", "YesNo Icon? Owner" dlg.Hwnd) != "Yes")
            return
        btnUpd.Enabled := false
        pupd.Value := "받아 오는 중입니다... 잠시 기다려 주세요."
        added := FetchProgUpdates(&report, &okCount, "", &fails)
        IniWrite(FormatTime(, "yyyyMMdd"), INI, "progupd", "last")    ; 성공·실패와 상관없이 오늘 횟수에 넣음
        if (okCount = 0) {
            ShowUpdState()
            MsgBox("한 곳에서도 받아 오지 못했습니다. 오늘 업데이트 횟수는 사용되었습니다.`n`n" report, "온라인 업데이트", "Icon! Owner" dlg.Hwnd)
            ShowUpdateFails(fails, dlg.Hwnd)
            return
        }
        if added.Length {
            AddProgEntries(added)
            CoChanged()
        }
        ShowUpdState()
        MsgBox("업데이트를 마쳤습니다. 새로 추가한 단축키: " added.Length "개"
            . (fails.Length ? " (실패 " fails.Length "개 - 다음 창에서 확인)" : "") "`n`n" report
            . "`n추가한 단축키는 대문자아니에요.ini 에 저장됩니다.", "온라인 업데이트", (fails.Length ? "Icon!" : "Iconi") " Owner" dlg.Hwnd)
        ShowUpdateFails(fails, dlg.Hwnd)
    }

    ; 다운로드: 지금 목록에 보이는 단축키(검색했다면 검색 결과)를 파일로 저장
    ShowDownloadMenu(*) {
        m := Menu()
        m.Add("엑셀 (.xlsx)",  (*) => DoDownload("xlsx"))
        m.Add("메모장 (.txt)", (*) => DoDownload("txt"))
        m.Add("워드 (.docx)",  (*) => DoDownload("docx"))
        m.Add("세종대왕만세(.hwp)",   (*) => DoDownload("hwp"))
        m.Add()
        m.Add("불러오기용 파일 (.txt) - 내가 만든 단축키", (*) => ExportCaps())
        btnDown.GetPos(&bx, &by, , &bh)
        m.Show(bx, by + bh)
    }

    ; [불러오기]: 목록에서 고른 단축키를 아래 "■ shortcuts/keytips에 Caps Lock+ 적용" 칸에 채움
    ;   (A) 대상·(B) 앱·(G) 동작·(H) 단계·(J) Caps Lock 키 → [단계 편집…] 으로 실행 과정을 볼 수 있음
    LoadPickedQuiet(*) {                                    ; 체크로 불러올 때: 불러올 수 없는 줄은 창 대신 알림만
        try LoadPickedRun(true)
        catch as err
            TrayTip("대문자아니에요", "불러오지 못했습니다: " err.Message, 2)
    }

    LoadPicked(*) {
        try LoadPickedRun()
        catch as err
            MsgBox("불러오기 중 오류가 났습니다.`n" err.Message "`n(" err.What " / " err.Line "줄)", "불러오기", "Iconx Owner" dlg.Hwnd)
    }

    LoadPickedRun(quiet := false) {
        r := hlv.GetNext(0)
        if !r
            r := hlv.GetNext(0, "F")                            ; 선택이 풀렸으면 마지막으로 누른 줄
        if (!r || r > hkShown.Length) {
            dlg.Opt("+OwnDialogs")
            if (MsgBox("목록에서 불러올 줄을 먼저 고르세요. (예: Caps Lock + C C)`n`n줄을 고르지 않고 [다운로드 ▾ → 불러오기용 파일] 로 저장한 파일을 불러올까요?", "불러오기", "YesNo Iconi") = "Yes")
                ImportCaps()
            return
        }
        h := hkShown[r]
        KtRecStop()
        if (h.Length >= 5 && IsObject(h[5])) {                  ; 내가 만든 단축키 (Key Tips / 앱 단축키 탭)
            e := h[5]
            site := PROG_SITE.Has(e.prog) ? PROG_SITE[e.prog] : ""
            KtLoadTarget(e.exe = "" && site = "" ? "모두의 AI⁺⁺" : e.prog, site)
            if (SubStr(e.keys, 1, 9) = "Key Tips:") {
                lbl := Trim(SubStr(e.keys, 10))
                suf := "(" KeyTipsClean(lbl) ")"
                ktName.Value := (SubStr(e.desc, -StrLen(suf)) = suf) ? SubStr(e.desc, 1, StrLen(e.desc) - StrLen(suf)) : e.desc
                ktKeys.Value := lbl
            } else {
                ktName.Value := e.desc
                ktKeys.Value := RegExReplace(e.keys, "\s*\+\s*", "+")
            }
            ktCk.Value := KeyLabel(e.ck)
            KtPreview()
            ktEdit[1] := {kind: "user", e: e}
            ktPending.Length := 0
            ktInfo.Value := "불러왔습니다: " h[2] "  - 고친 뒤 [저장] 또는 Caps Lock + 칸에서 Enter 두 번 → 이 단축키가 바뀝니다."
            TrayTip("대문자아니에요", "불러왔습니다: " h[2], 1)
            if !quiet                                       ; 체크로 불러올 때는 목록에 커서를 둠 (Ctrl+C 복사가 되게)
                try ktName.Focus()
            return
        }
        k := RegExReplace(h[2], "^Caps Lock \+ ")
        b := (k != h[2]) ? BuiltinSteps(k) : ""
        if !IsObject(b) {
            ktEdit[1] := ""                                     ; 단계로 못 불러오는 줄(Caps Lock 등): 앞에 불러온 내용이 남지 않게 아래 칸을 비움 (2026-12-21)
            ktPending.Length := 0
            ktName.Value := "", ktKeys.Value := "", ktCk.Value := "", ktSend.Value := "", ktSteps.Value := ""
            try ktPg.Choose(1)
            try StLoad()
            ktInfo.Value := ""                                  ; 안내 없이 칸만 비움 (2026-12-21)
            return
        }
        KtLoadTarget(b.app, "")
        ktName.Value := RegExReplace(h[3], "^\([^)]*빠르게 두 번\)\s*")
        ktKeys.Value := b.keys
        ktCk.Value := KeyLabel(StrLower(k))
        KtPreview()
        ktEdit[1] := {kind: "builtin", k: StrLower(k), baseKey: CapsBaseKey(StrLower(k))}   ; (base 라는 이름은 오토핫키에서 특별한 뜻이라 쓰면 안 됨)
        ktPending.Length := 0
        if !quiet
            try ktName.Focus()
        TrayTip("대문자아니에요", "불러왔습니다: " h[2], 1)
        ktInfo.Value := "기본 단축키를 불러왔습니다: " h[2] "  - 고친 뒤 [저장] 또는 Caps Lock + 칸에서 Enter 두 번 → 기본 단축키가 바뀝니다. Caps Lock + 칸에 다른 키를 넣으면 새 단축키로 저장."
    }

    ; [복사후수정]: 고른 단축키를 아래 칸에 복사 - 원래 단축키는 건드리지 않고, 고친 뒤 [저장] 하면 새 단축키로 추가
    CopyPicked(*) {
        r := hlv.GetNext(0)
        if !r
            r := hlv.GetNext(0, "F")
        if (!r || r > hkShown.Length) {
            MsgBox("목록에서 복사할 줄을 먼저 고르세요.", "복사후수정", "Iconi Owner" dlg.Hwnd)
            return
        }
        try {
            LoadPickedRun()
        } catch as err {
            MsgBox("복사하지 못했습니다.`n" err.Message, "복사후수정", "Iconx Owner" dlg.Hwnd)
            return
        }
        if !IsObject(ktEdit[1])                              ; 단계로 옮길 수 없는 기본 기능 등은 LoadPickedRun 이 이미 안내함
            return
        ktEdit[1] := ""                                      ; 새 단축키로 저장 (원래 것을 바꾸지 않음)
        ktPending.Length := 0
        ktCk.Value := ""                                     ; Caps Lock 키는 새로 넣게 비움
        try ktCk.Focus()
        TrayTip("대문자아니에요", "복사했습니다: " hkShown[r][2] "`n동작·대상·단계를 고치고 Caps Lock + 키를 새로 넣은 뒤 [저장] 을 누르세요.", 1)
    }

    ; [대문자아니에요로 보내기] (앱/웹 단축키 탭): 고른 단축키를 [대문자아니에요] 탭 아래
    ;  "shortcuts/keytips에 Caps Lock+ 적용" 칸(대상·동작·단계·Caps Lock +)에 최대한 채우고 그 탭으로 이동. 저장은 하지 않음(미완성)
    SendToKt(*) {
        row := plv.GetNext(0)
        if !row
            row := plv.GetNext(0, "F")
        if (!row || row > shownRows.Length) {
            MsgBox("목록에서 보낼 단축키를 먼저 고르세요.", "대문자아니에요로 보내기", "Iconi Owner" dlg.Hwnd)
            return
        }
        e := shownRows[row]
        try KtRecStop()
        site := PROG_SITE.Has(e.prog) ? PROG_SITE[e.prog] : ""
        try KtLoadTarget(e.prog, site)                          ; 대상
        ktName.Value := e.desc                                  ; 동작
        ktKeys.Value := (e.keys = "(직접 지정)") ? "" : RegExReplace(e.keys, "\s*\+\s*", "+")   ; 단계 (기본 단축키)
        ck := StrLower(Trim(ckEd.Value))                        ; 이 탭의 Caps Lock + 칸에 넣은 키가 있으면 함께
        try ktCk.Value := (ck = "") ? "" : KeyLabel(ck)
        catch
            ktCk.Value := ck
        try KtPreview()
        ktEdit[1] := ""                                         ; 새 단축키로 (기존 것을 바꾸지 않음)
        ktPending.Length := 0
        tabs.Choose(2)
        TabButtons()
        DllCall("RedrawWindow", "ptr", dlg.Hwnd, "ptr", 0, "ptr", 0, "uint", 0x185)
        try (ktCk.Value = "") ? ktCk.Focus() : ktName.Focus()
        TrayTip("대문자아니에요", "보냈습니다: [" e.prog "] " e.desc "`nCaps Lock + 키와 단계를 확인한 뒤 [저장] 을 누르세요.", 1)
    }

    ; [불러오기 취소]: 불러온 단축키를 고치지 않고 아래 칸을 모두 비움 (저장된 단축키는 그대로)
    LoadCancel(*) {
        KtRecStop()
        hkBulk[1] := A_TickCount + 300                  ; 목록의 체크도 해제 (체크 = 불러오기 이므로)
        hlv.Modify(0, "-Check")
        hkBulk[1] := 0
        hkLoaded[1] := ""
        SetTimer(HkCntUpd, -30)
        ktEdit[1] := ""
        ktPending.Length := 0
        ktName.Value := "", ktKeys.Value := "", ktCk.Value := "", ktSend.Value := "", ktSteps.Value := ""
        ktPg.Choose(1)
        StLoad()
        TrayTip("대문자아니에요", "불러오기를 취소했습니다.", 1)
    }

    ; (A) 대상(앱/웹)을 채움
    KtLoadTarget(prog, site) {
        if (prog = "" && site != "")                        ; 사이트만 있으면 그 사이트의 앱/웹 이름을 찾음
            for n, st in PROG_SITE
                if (StrLower(st) = StrLower(site))
                    prog := n
        if (prog = "")
            prog := site
        ktApp.Value := 1
        ktSite.Value := ""
        KtModeChanged()
        items := ControlGetItems(ktPg)
        idx := 0
        for li, it in items
            if (it = prog)
                idx := li
        if !idx
            ktPg.Add([prog]), idx := items.Length + 1
        ktPg.Choose(idx)
        KtSave()
    }

    ; 불러오기용 파일: 내가 만든 Caps Lock 단축키([capsmap])를 한 줄에 하나씩 (키|실행파일|보낼 키|앱|기본 단축키|기능)
    ExportCaps() {
        m := LoadCapsMap()
        if !m.Length {
            MsgBox("내가 만든 Caps Lock 단축키가 없어 저장할 내용이 없습니다.", "다운로드", "Icon! Owner" dlg.Hwnd)
            return
        }
        dlg.Opt("+OwnDialogs")
        def := EnvGet("USERPROFILE") "\Downloads\대문자아니에요_불러오기용_" FormatTime(, "yyyyMMdd") ".txt"
        path := FileSelect("S16", def, "불러오기용 파일 저장", "텍스트 파일 (*.txt)")
        if (path = "")
            return
        if !RegExMatch(path, "i)\.txt$")
            path .= ".txt"
        t := "; 대문자아니에요 단축키 불러오기용 파일 (" FormatTime(, "yyyy-MM-dd") ")`r`n"
           . "; 대문자아니에요 탭의 [불러오기] 로 넣을 수 있습니다. 형식: 키|실행파일|보낼 키|앱|기본 단축키|기능`r`n"
        for e in m
            t .= e.ck "|" e.exe "|" e.send "|" e.prog "|" e.keys "|" e.desc "`r`n"
        try {
            if FileExist(path)
                FileDelete(path)
            FileAppend(t, path, "UTF-8")
        } catch as err {
            MsgBox("저장하지 못했습니다.`n" err.Message, "다운로드", "Iconx Owner" dlg.Hwnd)
            return
        }
        MsgBox("내가 만든 단축키 " m.Length "개를 저장했습니다.`n" path "`n`n다른 컴퓨터의 대문자아니에요에서 [불러오기] 로 넣을 수 있습니다.", "다운로드", "Iconi Owner" dlg.Hwnd)
    }

    ; [불러오기]: 불러오기용 파일의 단축키를 [capsmap] 에 넣음 (같은 키·같은 앱이 이미 있으면 바꿀지 물어봄)
    ImportCaps(*) {
        dlg.Opt("+OwnDialogs")
        path := FileSelect(3, EnvGet("USERPROFILE") "\Downloads", "불러올 파일 고르기 (다운로드 ▾ → 불러오기용 파일)", "텍스트 파일 (*.txt)")
        if (path = "")
            return
        try txt := FileRead(path, "UTF-8")
        catch as err {
            MsgBox("파일을 읽지 못했습니다.`n" err.Message, "불러오기", "Iconx Owner" dlg.Hwnd)
            return
        }
        keyRe := "^([a-z0-9]|f([4-9]|1[0-2])|space|tab|[;,./\[\]\\'=-])( \1)?$"
        news := [], bad := 0
        for line in StrSplit(txt, "`n", "`r") {
            line := Trim(line)
            if (line = "" || SubStr(line, 1, 1) = ";")
                continue
            f := StrSplit(line, "|")
            ck := (f.Length = 6) ? StrLower(Trim(f[1])) : ""
            if (f.Length != 6 || !RegExMatch(ck, keyRe) || f[3] = "") {
                bad += 1
                continue
            }
            exe := StrLower(Trim(f[2]))
            if ((exe = "" && ReservedCapsKeys().Has(ck)) || (ck != CapsBaseKey(ck) && ReservedCapsKeys().Has(CapsBaseKey(ck)))) {
                bad += 1                                        ; 대문자아니에요 기본 단축키와 겹침
                continue
            }
            news.Push({ck: ck, exe: exe, send: f[3], prog: f[4], keys: f[5], desc: f[6]})
        }
        if !news.Length {
            MsgBox("불러올 단축키가 없습니다." (bad ? "`n(형식이 맞지 않거나 기본 단축키와 겹치는 줄 " bad "개)" : "")
                . "`n`n[다운로드 ▾ → 불러오기용 파일] 로 저장한 파일을 골라 주세요.", "불러오기", "Icon! Owner" dlg.Hwnd)
            return
        }
        cur := LoadCapsMap(), dup := 0
        for n in news
            for x in cur
                if (x.ck = n.ck && x.exe = n.exe)
                    dup += 1
        repl := true
        if dup {
            r := MsgBox(news.Length "개 중 " dup "개는 같은 앱에 같은 키가 이미 있습니다.`n`n[예] 불러온 것으로 바꾸기`n[아니요] 이미 있는 것은 그대로 두고 나머지만 넣기", "불러오기", "YesNoCancel Icon? Owner" dlg.Hwnd)
            if (r = "Cancel")
                return
            repl := (r = "Yes")
        }
        keep := [], added := 0
        for x in cur {
            hit := false
            for n in news
                if (x.ck = n.ck && x.exe = n.exe)
                    hit := true
            if !(hit && repl)
                keep.Push(x)
        }
        for n in news {
            hit := false
            for x in keep
                if (x.ck = n.ck && x.exe = n.exe)
                    hit := true
            if !hit
                keep.Push(n), added += 1
        }
        SaveCapsMap(keep)
        Reread()
        MsgBox("단축키 " added "개를 불러왔습니다." (bad ? "`n(형식이 맞지 않거나 기본 단축키와 겹쳐 건너뛴 줄 " bad "개)" : ""), "불러오기", "Iconi Owner" dlg.Hwnd)
    }

    DoDownload(fmt) {
        rows := [["번호", "대문자아니에요", "앱/웹", "대문자는 Shift로"]]            ; 맨 앞에 일련번호
        anyChk := hlv.GetNext(0, "C")                       ; 체크한 줄이 있으면 그 줄만, 없으면 전체
        loop hlv.GetCount()
            if (!anyChk || SendMessage(0x102C, A_Index - 1, 0xF000, hlv) >> 12 = 2)   ; LVM_GETITEMSTATE: 체크됨
                rows.Push([rows.Length, hlv.GetText(A_Index, 2), hlv.GetText(A_Index, 3), hlv.GetText(A_Index, 4)])
        if (rows.Length = 1) {
            MsgBox("목록이 비어 있어 저장할 내용이 없습니다.", "다운로드", "Icon! Owner" dlg.Hwnd)
            return
        }
        dlg.Opt("+OwnDialogs")
        names := Map("xlsx", "엑셀 파일 (*.xlsx)", "txt", "텍스트 파일 (*.txt)", "docx", "워드 문서 (*.docx)", "hwp", "세종대왕만세 (*.hwp)")
        dl := EnvGet("USERPROFILE") "\Downloads"
        def := dl "\대문자아니에요단축키_" FormatTime(, "yyyyMMdd") "." fmt
        path := FileSelect("S16", def, "대문자아니에요 단축키 저장", names[fmt])
        if (path = "")
            return
        if !RegExMatch(path, "i)\." fmt "$")
            path .= "." fmt
        try {
            saved := ExportHotkeys(rows, fmt, path)
        } catch as e {
            MsgBox("저장하지 못했습니다.`n" e.Message, "다운로드", "Iconx Owner" dlg.Hwnd)
            return
        }
        if (MsgBox("저장했습니다.`n" saved "`n`n지금 열어 볼까요?", "다운로드", "YesNo Iconi Owner" dlg.Hwnd) = "Yes")
            try Run('"' saved '"')
    }

    ; [삭제]: 앱 단축키·Key Tips 탭에서 지정한 Caps Lock 단축키를 지움 (기본 단축키는 파일 안에 있어 여기서 지울 수 없음)
    ; [삭제] / Delete 키: 고른 줄(여러 줄 가능)을 모두 삭제
    ;   앱 단축키·Key Tips 에서 지정한 것 → 지정을 지움,  대문자아니에요 기본 단축키 → 그 키를 끔 ([capsoff])
    DelHotkey(*) {
        sel := [], r := 0
        while (r := hlv.GetNext(r, "C"))                    ; 체크한 줄이 있으면 체크한 줄
            if (r <= hkShown.Length)
                sel.Push(hkShown[r])
        if !sel.Length {                                    ; 체크한 줄만 삭제 (파랗게 고른 줄은 지우지 않음)
            MsgBox("삭제할 줄의 왼쪽 체크박스를 먼저 체크하세요.", "삭제", "Iconi Owner" dlg.Hwnd)
            return
        }
        for h in sel
            if (CapsRowKey(h[2]) = "capslock") {
                MsgBox("Caps Lock 은 삭제할 수 없습니다. (대문자 고정 켜기/끄기 기본 기능)", "삭제", "Icon! Owner" dlg.Hwnd)
                return
            }
        ; 다른 Caps Lock 단축키의 단계(기능:CapsRun)에서 불러 쓰는 단축키는 그 상위 단축키가 남아 있으면 삭제 금지 (2026-12-18)
        ;   상위 단축키를 먼저 지우거나, 상위와 함께 체크해서 지우면 됨
        cm := LoadCapsMap(), blk := ""
        SameCaps(a, b2) => (a.ck = b2.ck && a.prog = b2.prog && a.send = b2.send)
        for h in sel {
            if !(h.Length >= 5 && IsObject(h[5]))
                continue
            d := h[5]
            for x in cm {
                if SameCaps(x, d) || (x.prog != d.prog) || !InStr(x.send, "{Func CapsRun " d.ck "}")
                    continue
                inSel := false
                for h2 in sel
                    if (h2.Length >= 5 && IsObject(h2[5]) && SameCaps(h2[5], x))
                        inSel := true
                if !inSel
                    blk .= "`n  · Caps Lock + " StrUpper(d.ck) "  ←  Caps Lock + " StrUpper(x.ck) " 의 단계에서 씀"
            }
        }
        if (blk != "") {
            MsgBox("다른 Caps Lock 단축키가 단계에서 쓰고 있어서 삭제할 수 없습니다." blk
                 . "`n`n그 상위 단축키를 먼저 지우거나, 함께 체크해서 지우세요.", "삭제", "Icon! Owner" dlg.Hwnd)
            return
        }
        offKeys := Map(), users := [], txt := ""
        for h in sel {
            txt .= "`n  · " h[2] "  →  " h[3]
            if (h.Length >= 5 && IsObject(h[5]))
                users.Push(h[5])
            else if ((k := CapsRowFull(h[2])) != "")
                offKeys[k] := 1                                 ; "w w" 를 지우면 두 번 누름만 끔 (W 는 그대로)
        }
        extra := ""                                        ; 같은 키라서 함께 꺼지는 기본 기능
        for x in hkList
            if (x.Length < 5 || !IsObject(x[5])) && offKeys.Has(CapsRowFull(x[2])) {
                chosen := false
                for h in sel
                    if (h = x)
                        chosen := true
                if !chosen
                    extra .= "`n  · " x[2] "  →  " x[3]
            }
        warn := ""
        if offKeys.Has("f1")
            warn .= "`n※ Caps Lock + F1 을 지우면 설정 창은 트레이 H 아이콘 › 설정 으로 여세요."
        if (MsgBox(sel.Length "개를 삭제할까요?" txt
                 . (extra != "" ? "`n`n같은 키라서 함께 꺼지는 기능:" extra : "") (warn != "" ? "`n" warn : ""),
                 "삭제", "YesNo Icon? Owner" dlg.Hwnd) != "Yes")
            return
        if users.Length {
            keep := []
            for x in LoadCapsMap() {
                hit := false
                for d in users
                    if (x.prog = d.prog && x.ck = d.ck && x.keys = d.keys && x.desc = d.desc)
                        hit := true
                if !hit
                    keep.Push(x)
            }
            SaveCapsMap(keep)
        }
        if offKeys.Count {
            for k in offKeys
                CAPS_OFF[k] := 1
            t := ""
            for kk in CAPS_OFF
                t .= (t = "" ? "" : ";") kk
            IniWrite(t, INI, "capsoff", "keys")
        }
        if (hkLoaded[1] != "") {                            ; 지운 단축키를 불러와 둔 아래 칸도 비움
            hkLoaded[1] := ""
            try LoadCancel()
        }
        Reread()
        try KtFillTips()
        try FillProg()
        TrayTip("대문자아니에요", sel.Length "개를 삭제했습니다.", 1)
    }

    ; 파일을 다시 읽어 목록 새로 고침 (창을 연 채로 단축키 파일을 고쳤을 때)
    Reread(*) {
        hkList.Length := 0
        for h in AllHotkeys()
            hkList.Push(h)
        FillHotkeys()
    }

    ; 미리보기용으로 팝업 표시 (마지막 대상 창 오른쪽 아래, 없으면 화면 오른쪽 아래)
    if !shown
        ShowPad((targetHwnd && WinExist("ahk_id " targetHwnd)) ? targetHwnd : DllCall("GetDesktopWindow", "ptr"))
    WinSetTransparent(ALPHA, g)

    ResetPreview(*) {
        hw := targetHwnd
        SetPadColors("2B2B2B", "7CFC00")                    ; 바탕색·글자색도 기본으로 (미리보기에도 적용, [저장] 때 기억)
        ResetSize()
        ShowPad((hw && WinExist("ahk_id " hw)) ? hw : DllCall("GetDesktopWindow", "ptr"))
        WinSetTransparent(sl.Value, g)
    }

    PreviewAlpha(*) {
        slv.Value := "불투명 " Round(sl.Value / 255 * 100) "%"
        PvPaint()                                           ; 미리보기도 같은 투명도로
        if shown
            WinSetTransparent(sl.Value, g)
    }

    PreviewColor(*) {
        k := (lastKey != "") ? lastKey : "5"
        Paint(k, colorCodes[dd.Value])
        PvPaint()
    }

    ; 미리보기 키패드 그리기 (모든 키 = 바탕색, 글자 = 글자·숫자색)
    PvPaint() {
        bg := pickBg[1], tc := pickTxt[1]
        pvPic.Value := "HBITMAP:" DrawPadBitmap(Round(pvW * A_ScreenDPI / 96), Round(pvH * A_ScreenDPI / 96), bg, tc, sl.Value)
        swBg.Opt("c" bg)
        swTxt.Opt("c" tc)
    }

    PickPadColor(which) {
        dlg.Opt("+OwnDialogs")
        c := PickColor(dlg.Hwnd, which = "bg" ? pickBg[1] : pickTxt[1])
        if (c = "")
            return
        SetPadColors(which = "bg" ? c : pickBg[1], which = "txt" ? c : pickTxt[1])
    }

    SetPadColors(bg, tc) {
        pickBg[1] := bg, pickTxt[1] := tc
        PvPaint()
        ApplyPadColors(bg, tc)                              ; 떠 있는 팝업에도 바로 미리 적용
    }

    ; [취소]: 저장하지 않은 변경을 마지막으로 저장한 상태로 되돌림 (창은 그대로 둠)
    RevertDlg(*) {
        ; 설정 탭: 대상 앱/웹 체크, F1~F3 켜기/끄기, 투명도·색상
        loop lv.GetCount() {
            on := false
            if (A_Index <= lvKeys.Length)
                for t in targets
                    if (StrLower(t) = StrLower(lvKeys[A_Index]))
                        on := true
            lv.Modify(A_Index, on ? "Check" : "-Check")
        }
        for fi, fk in ["f1", "f2", "f3"]
            try fChk[fi].Value := CAPS_OFF.Has(fk) ? 0 : 1
        sl.Value := ALPHA
        try slv.Value := "불투명 " Round(ALPHA / 255 * 100) "%"
        for i, c in colorCodes
            if (c = PRESSED)
                dd.Choose(i)
        pickBg[1] := NORMAL, pickTxt[1] := KEY_TXT
        try swBg.Opt("c" NORMAL), swBg.Redraw()
        try swTxt.Opt("c" KEY_TXT), swTxt.Redraw()
        try PvPaint()
        WinSetTransparent(ALPHA, g)
        ApplyPadColors(NORMAL, KEY_TXT)
        k := (lastKey != "") ? lastKey : "5"
        Paint(k, (lastKey != "" ? PRESSED : NORMAL))
        ; 대문자아니에요 탭: 불러온(체크한) 단축키와 아래 칸을 비움
        try LoadCancel()
        TrayTip("대문자아니에요", "저장하지 않은 변경을 되돌렸습니다.", 1)
    }

    CancelDlg(*) {
        ; 저장하지 않고 닫으면 원래 투명도·색상으로 되돌림
        WinSetTransparent(ALPHA, g)
        ApplyPadColors(NORMAL, KEY_TXT)                     ; 바탕색·글자색도 원래대로
        k := (lastKey != "") ? lastKey : "5"
        Paint(k, (lastKey != "" ? PRESSED : NORMAL))
        dlg.Hide()
        HidePad()
    }

    AddManual(*) {
        n := Trim(ed.Value)
        if (n = "")
            return
        if !RegExMatch(n, "i)\.exe$")
            n .= ".exe"
        loop lv.GetCount() {
            if (StrLower(lv.GetText(A_Index, 1)) = StrLower(n)) {
                lv.Modify(A_Index, "Check Vis Select")
                ed.Value := ""
                return
            }
        }
        lv.Insert(1, "Check", n, "(직접 추가)")
        ed.Value := ""
    }

    SaveSel(*) {
        global targets, enabled, ALPHA, PRESSED, NORMAL, KEY_TXT
        if !KtSaveTip()                                      ; Key Tips 탭에 넣은 것이 있으면 먼저 오토핫키로 저장
            return
        newT := []
        r := 0
        while (r := lv.GetNext(r, "Checked"))
            if (r <= lvKeys.Length)
                newT.Push(lvKeys[r])
        targets := newT
        SaveTargets()
        enabled := chkOn.Value ? true : false
        ; Caps Lock + F1~F3 켜기/끄기 ([capsoff])
        if fChk[1].Visible = false
            fChk[1].Value := 1                              ; F1 은 늘 켜 둠
        for fi, fk in ["f1", "f2", "f3"] {
            if fChk[fi].Value {
                if CAPS_OFF.Has(fk)
                    CAPS_OFF.Delete(fk)
            }
            else
                CAPS_OFF[fk] := 1
        }
        t := ""
        for kk in CAPS_OFF
            t .= (t = "" ? "" : ";") kk
        IniWrite(t, INI, "capsoff", "keys")
        ALPHA := sl.Value
        PRESSED := colorCodes[dd.Value]
        IniWrite(ALPHA, INI, "opt", "alpha")
        IniWrite(PRESSED, INI, "opt", "color")
        NORMAL := pickBg[1], KEY_TXT := pickTxt[1]
        IniWrite(NORMAL, INI, "opt", "keybg")
        IniWrite(KEY_TXT, INI, "opt", "keytxt")
        ApplyPadColors(NORMAL, KEY_TXT)
        if (lastKey != "") {
            Paint(lastKey, PRESSED)
        } else {
            Paint("5", NORMAL)
        }
        WinSetTransparent(ALPHA, g)
        ; 저장해도 설정 창은 닫지 않음 (닫기는 [닫기]·[취소] 또는 창 X) - 2026-12-15 변경
        TrayTip("대문자아니에요", "설정을 저장했습니다. (대상 프로그램 " targets.Length "개)", 1)
    }
}

; ---------- 단축키 목록 파일로 저장 (엑셀·메모장·워드·한글) ----------
; 저장한 파일 경로를 돌려줌. 워드·한글 프로그램이 없으면 그 프로그램이 열 수 있는 형식으로 대신 저장.
ExportHotkeys(rows, fmt, path, title := "대문자아니에요 단축키 목록") {
    if FileExist(path)
        FileDelete(path)
    if (fmt = "txt") {
        t := ""
        for r in rows {
            line := ""
            for v in r
                line .= (A_Index = 1 ? "" : "`t") v
            t .= line "`r`n"
        }
        FileAppend(t, path, "UTF-8")          ; 메모장에서 한글이 깨지지 않게 UTF-8(BOM)
        return path
    }
    if (fmt = "xlsx") {
        xl := ComObject("Excel.Application")
        try {
            xl.Visible := false, xl.DisplayAlerts := false
            wb := xl.Workbooks.Add()
            ws := wb.Worksheets(1)
            ws.Name := "단축키 목록"
            lc := Chr(64 + rows[1].Length)                     ; 마지막 열 글자
            ws.Range("B1:" lc rows.Length).NumberFormat := "@"    ; "+" 등으로 시작해도 수식으로 바뀌지 않게
            for i, r in rows
                for j, v in r
                    ws.Cells(i, j).Value := v
            ws.Range("A1:" lc "1").Font.Bold := true
            ws.Range("A1:" lc "1").Interior.Color := 0xDDEBF7
            ws.Columns("A:" lc).AutoFit()
            ws.Range("A1:A" rows.Length).HorizontalAlignment := -4108   ; 번호 가운데 정렬
            wb.SaveAs(path, 51)                                  ; 51 = .xlsx
            wb.Close(false)
        } finally {
            xl.Quit()
        }
        return path
    }
    ; 워드·한글: 표가 든 HTML 을 만들어 그 프로그램으로 열고 원래 형식으로 저장
    html := '<html><head><meta charset="utf-8"></head><body>'
          . '<h2>' HtmlEsc(title) ' (' FormatTime(, "yyyy-MM-dd") ')</h2>'
          . '<table border="1" cellspacing="0" cellpadding="4" style="border-collapse:collapse;font-family:맑은 고딕;font-size:10pt">'
    for i, r in rows {
        html .= "<tr>"
        for v in r
            html .= (i = 1 ? '<th style="background:#DDEBF7">' : "<td>") HtmlEsc(v) (i = 1 ? "</th>" : "</td>")
        html .= "</tr>"
    }
    html .= "</table></body></html>"
    tmp := A_Temp "\단축키목록_" A_TickCount ".html"
    FileAppend(html, tmp, "UTF-8")
    try {
        if (fmt = "docx") {
            try {
                wd := ComObject("Word.Application")
                try {
                    wd.Visible := false
                    doc := wd.Documents.Open(tmp, false, true)
                    doc.SaveAs2(path, 16)                        ; 16 = .docx
                    doc.Close(false)
                } finally {
                    wd.Quit()
                }
                return path
            } catch {
                alt := RegExReplace(path, "i)\.docx$", ".doc")    ; 워드가 없으면 워드에서 열리는 .doc(HTML)로
                FileCopy(tmp, alt, true)
                return alt
            }
        }
        if (fmt = "hwp") {
            try {
                hwp := ComObject("HWPFrame.HwpObject")
                try {
                    try hwp.RegisterModule("FilePathCheckDLL", "FilePathCheckerModule")   ; 파일 접근 확인 창 줄이기(없어도 동작)
                    if !hwp.Open(tmp, "HTML", "forceopen:true")
                        throw Error("세종대왕만세(.hwp) 파일을 열지 못했습니다.")
                    if !hwp.SaveAs(path, "HWP", "")
                        throw Error("세종대왕만세(.hwp) 파일로 저장하지 못했습니다.")
                } finally {
                    try hwp.Clear(1)
                    try hwp.Quit()
                }
                return path
            } catch {
                alt := RegExReplace(path, "i)\.hwp$", ".html")    ; 한글이 없으면 한글에서도 열리는 HTML 로
                FileCopy(tmp, alt, true)
                return alt
            }
        }
    } finally {
        try FileDelete(tmp)
    }
    throw Error("알 수 없는 형식: " fmt)
}

HtmlEsc(s) {
    return StrReplace(StrReplace(StrReplace(StrReplace(s, "&", "&amp;"), "<", "&lt;"), ">", "&gt;"), '"', "&quot;")
}

RunningTitle(name) {
    try
        return WinGetTitle("ahk_exe " name)
    catch
        return "(실행 중 아님)"
}

; ---------- 배치 (창 크기에 맞춰 키와 글자 크기 조절) ----------
DoLayout(w, h) {
    ; 바깥 여백 없이 키패드가 팝업 전체를 채움 (Num·- 가 위쪽 끝, 0·Enter 가 아래쪽 끝)
    gap := Max(2, Round(Min(w, h) * 0.015))
    cw := (w - 3*gap) / 4
    ch := (h - 4*gap) / 5
    fs := Max(7, Round(Min(cw, ch) * 0.28))
    for k in layout {
        c := keys[k[1]]
        x := k[3]*(cw + gap)
        y := k[4]*(ch + gap)
        kw := k[5]*cw + (k[5]-1)*gap
        kh := k[6]*ch + (k[6]-1)*gap
        small := (k[1] = "Enter" || k[1] = "NumLock")
        c.SetFont("s" (small ? Max(7, Round(fs * 0.7)) : fs) " bold", "Segoe UI")
        if (k[1] = "NumLock") {                          ; Num 글자는 칸 아래쪽 (위쪽은 ⚙ 버튼)
            numBg.Move(Round(x), Round(y), Round(kw), Round(kh))
            DllCall("SetWindowPos", "ptr", numBg.Hwnd, "ptr", 1, "int", 0, "int", 0, "int", 0, "int", 0, "uint", 0x13)   ; 맨 아래로
            th := Round(kh * 0.45)
            c.Move(Round(x), Round(y + kh - th), Round(kw), th)
        } else
            c.Move(Round(x), Round(y), Round(kw), Round(kh))
    }
    gs := Max(20, Round(Min(cw, ch) * 0.6))
    gear.SetFont("s" Max(11, Round(gs * 0.62)) " norm", "Segoe UI Symbol")
    gear.Move(1, 0, gs, gs)
    DllCall("SetWindowPos", "ptr", gear.Hwnd, "ptr", 0, "int", 0, "int", 0, "int", 0, "int", 0, "uint", 0x13) ; 맨 위로
    gear.Redraw()
    UpdateNumLock()
}

OnResize(gui, minMax, w, h) {
    global GW, GH
    if (minMax = -1)
        return
    GW := w, GH := h
    DoLayout(w, h)
    SetTimer(SaveSize, -500)
}

SaveSize() {
    IniWrite(GW, INI, "size", "w")
    IniWrite(GH, INI, "size", "h")
}

ResetSize() {
    global GW, GH, MARGIN_R, MARGIN_B
    GW := 260, GH := 325
    MARGIN_R := 70, MARGIN_B := 45
    SaveSize()
    SavePos()
    if shown
        HidePad()
    DoLayout(GW, GH)
}

; ---------- 마우스로 위치 이동 ----------
; 키(텍스트) 위에서 왼쪽 버튼을 누르면 창 제목줄을 잡은 것처럼 끌어서 이동
; ───────── 설정 창 키보드 이동 ─────────
; Tab / Shift+Tab : 칸 이동,  Ctrl+Tab : [설정] → [대문자아니에요] → [앱 단축키] 탭 전환
; 설정 창이 앞에 있을 때만 키보드 훅으로 Tab 을 받아 처리 (다른 프로그램의 Tab 은 그대로)
SET_TABS := 0
SET_ORDER := 0
HotIf(SettingsActive)
Hotkey("$Tab", (*) => SettingsTabMove(1))
Hotkey("$+Tab", (*) => SettingsTabMove(-1))
Hotkey("$^Tab", (*) => SettingsTabSwitch())
Hotkey("$^+Tab", (*) => SettingsTabSwitch())
HotIf()

; Key Tips 목록 칸 입력 중 Enter = 저장, Esc = 취소 (설정 창의 [저장]·[취소]가 눌리지 않게)
KT_CELL := 0
KtCellFocused(*) {
    global KT_CELL
    if !IsObject(KT_CELL)
        return false
    try return DllCall("GetFocus", "ptr") = KT_CELL.hwnd
    return false
}
HotIf(KtCellFocused)
Hotkey("$Enter", (*) => KT_CELL.commit.Call())
Hotkey("$NumpadEnter", (*) => KT_CELL.commit.Call())
Hotkey("$Escape", (*) => KT_CELL.cancel.Call())
HotIf()
; Key Tips 입력칸에 커서가 있으면 Tab 등 설정 창 단축키를 쓰지 않음 (그 키도 Key Tips 로 기록)
KtKeysFocused(*) {
    global KT_CELL
    if !IsObject(KT_CELL)
        return false
    try return DllCall("GetFocus", "ptr") = KT_CELL.keysHwnd
    return false
}

; Key Tips 탭 [Caps Lock +] 칸에서 Enter (두 번 → 아래 목록으로)
KtCkFocused(*) {
    global KT_CELL
    if !IsObject(KT_CELL)
        return false
    try return DllCall("GetFocus", "ptr") = KT_CELL.ckHwnd
    return false
}
; (Enter 는 칸의 키 녹음기가 처리)

SettingsActive(*) {
    global tdlg, SET_ORDER
    if !IsObject(tdlg) || !IsObject(SET_ORDER)
        return false
    if KtKeysFocused() || KtCkFocused()
        return false
    try return WinActive("ahk_id " tdlg.Hwnd) ? true : false
    catch
        return false
}

SET_TABCHG := 0
SettingsTabSwitch() {
    global SET_TABS, SET_TABCHG
    SET_TABS.Choose(Mod(SET_TABS.Value, 3) + 1)      ; 설정 → 대문자아니에요(+Key Tips) → 앱 단축키 → 설정
    try SET_TABCHG()                                  ; 탭마다 보이는 버튼 맞추기
    try SET_TABS.Focus()
}

SettingsTabMove(step) {
    global SET_TABS, SET_ORDER
    list := SET_ORDER[SET_TABS.Value]
    focus := DllCall("GetFocus", "ptr")
    i := 0
    for idx, c in list
        if (c.Hwnd = focus || DllCall("IsChild", "ptr", c.Hwnd, "ptr", focus))
            i := idx
    n := list.Length
    j := (i = 0) ? (step = 1 ? 1 : n) : Mod(i - 1 + step + n, n) + 1
    try list[j].Focus()
}

OnMessage(0x201, DragPad)        ; WM_LBUTTONDOWN
OnMessage(0x232, OnMoveEnd)      ; WM_EXITSIZEMOVE (이동·크기조절 끝)

DragPad(wParam, lParam, msg, hwnd) {
    if (hwnd = gear.Hwnd)          ; ⚙ 버튼은 끌기 대신 설정 창 열기
        return
    ; ⚙ 가 있는 Num 칸 전체(⚙ · Num 글자 · 바탕)를 누르면 설정 창 열기 (2026-12-18)
    try {
        rc := Buffer(16, 0)
        DllCall("GetWindowRect", "ptr", numBg.Hwnd, "ptr", rc)
        nx := NumGet(rc, 0, "int"), ny := NumGet(rc, 4, "int"), nw := NumGet(rc, 8, "int") - nx, nh := NumGet(rc, 12, "int") - ny
        pt := Buffer(8, 0)
        DllCall("GetCursorPos", "ptr", pt)
        cx := NumGet(pt, 0, "int"), cy := NumGet(pt, 4, "int")
        if (nw > 0 && cx >= nx && cx < nx + nw && cy >= ny && cy < ny + nh) {
            SetTimer(() => OpenSettings(), -10)
            return 0
        }
    }
    if (hwnd = g.Hwnd || DllCall("GetParent", "ptr", hwnd, "ptr") = g.Hwnd) {
        PostMessage(0xA1, 2, , , g)    ; WM_NCLBUTTONDOWN, HTCAPTION
        return 0
    }
}

OnMoveEnd(wParam, lParam, msg, hwnd) {
    global MARGIN_R, MARGIN_B
    if (hwnd != g.Hwnd)
        return
    try {
        WinGetPos(&px, &py, &pw, &ph, g)
        WinGetPos(&ex, &ey, &ew, &eh, "ahk_id " targetHwnd)
        MARGIN_R := (ex + ew) - (px + pw)
        MARGIN_B := (ey + eh) - (py + ph)
        SavePos()
    }
}

SavePos() {
    IniWrite(MARGIN_R, INI, "pos", "right")
    IniWrite(MARGIN_B, INI, "pos", "bottom")
}

; 엑셀 외 프로그램에서 팝업 바깥을 클릭하면 숨김 (팝업 위 클릭은 이동·크기조절이므로 제외)
ClickHide(*) {
    MouseGetPos(, , &win)
    if (win != g.Hwnd)
        HidePad()
}

; ---------- 키 입력 처리 ----------
Press(id, hk, *) {
    global typed, newLine, lastKey
    ; 데이터 입력 기준: 숫자·소수점·사칙연산 기호가 실제로 입력되는 키만 팝업을 띄움
    ;   (NumLock 이 꺼져 방향키·Home·End 로 동작하는 키, NumLock 키, Enter 는 팝업을 새로 띄우지 않음)
    isData := RegExMatch(hk, "i)^Numpad(\d|Dot|Div|Mult|Sub|Add)$")
    if (!isData && !shown) {
        SetTimer(UpdateNumLock, -50)
        return
    }
    if (lastKey != "" && lastKey != id) {
        Paint(lastKey, NORMAL)
    }
    lastKey := id
    Paint(id, PRESSED)
    if chars.Has(id) && (isData || id = "Enter") {        ; 방향키로 동작한 키는 입력 기록에 넣지 않음
        if newLine {
            typed := ""
            newLine := false
        }
        typed .= chars[id]
        if (id = "Enter")
            newLine := true
        if StrLen(typed) > MAXLEN
            typed := SubStr(typed, -MAXLEN)
        disp.Value := typed
    }
    UpdateNumLock()
    ShowPad()
    if (IDLE_MS > 0)
        SetTimer(PadIdleHide, -IDLE_MS)   ; 마지막 키 뒤 IDLE_MS 동안 키패드를 안 누르면 숨김
}

PadIdleHide() {
    if (TdlgHwnd() && WinExist("A") = TdlgHwnd())   ; 설정 창을 보는 동안은 유지
        return
    if shown
        HidePad()
}

Release(id, hk, *) {
    ; 마지막 키는 파란색 유지 (다음 키를 누를 때 원래 색으로 돌아감)
    SetTimer(UpdateNumLock, -50)
    ; 키패드 Enter, NumLock 꺼진 키패드 방향키는 커서 이동으로 보고 숨김 (엑셀 포함)
    if (id = "Enter" || (navPad.Has(hk) && navPad[hk]))
        HidePad()
}

; 키 색 칠하기 (밝은 노란색일 때는 글자를 검은색으로 해서 잘 보이게)
Paint(k, bg) {
    c := keys[k]
    c.Opt("+Background" bg)
    if (k = "NumLock")
        numBg.Opt("+Background" bg), numBg.Redraw()
    if (k != "NumLock")
        c.SetFont(bg = "FFD400" ? "c000000" : "c" KEY_TXT)
    c.Redraw()
}

; 키패드 팝업 전체 색 바꾸기 (바탕색·글자색)
ApplyPadColors(bg, txt) {
    for id, c in keys {
        c.Opt("+Background" bg)
        if (id != "NumLock")
            c.SetFont("c" txt)
        c.Redraw()
    }
    numBg.Opt("+Background" bg), numBg.Redraw()
    gear.Opt("+Background" bg), gear.Redraw()
    keys["NumLock"].SetFont(GetKeyState("NumLock", "T") ? "c" txt : "c9FA6B2")
    if (lastKey != "")
        Paint(lastKey, PRESSED)
}

; 키패드 팝업 모양을 그림으로 그림 (설정 창 미리보기용). w·h = 화면 픽셀
DrawPadBitmap(w, h, bg, tc, alpha := 255) {
    ; alpha(투명도)만큼 뒤쪽 밝은 바탕(F9F9F9)과 섞어서 실제 팝업처럼 비쳐 보이게 함
    BGR(hex) {
        v := Integer("0x" hex), a := alpha / 255
        r := Round(((v >> 16) & 0xFF) * a + 0xF9 * (1 - a))
        g := Round(((v >> 8) & 0xFF) * a + 0xF9 * (1 - a))
        b := Round((v & 0xFF) * a + 0xF9 * (1 - a))
        return (b << 16) | (g << 8) | r
    }
    sdc := DllCall("GetDC", "ptr", 0, "ptr")
    dc := DllCall("CreateCompatibleDC", "ptr", sdc, "ptr")
    bm := DllCall("CreateCompatibleBitmap", "ptr", sdc, "int", w, "int", h, "ptr")
    DllCall("ReleaseDC", "ptr", 0, "ptr", sdc)
    obm := DllCall("SelectObject", "ptr", dc, "ptr", bm, "ptr")
    rc := Buffer(16, 0)
    Fill(x1, y1, x2, y2, col) {
        NumPut("int", x1, "int", y1, "int", x2, "int", y2, rc)
        br := DllCall("CreateSolidBrush", "uint", col, "ptr")
        DllCall("FillRect", "ptr", dc, "ptr", rc, "ptr", br)
        DllCall("DeleteObject", "ptr", br)
    }
    Txt(str, x1, y1, x2, y2, px, col, face := "Segoe UI", weight := 700) {
        f := DllCall("CreateFontW", "int", -px, "int", 0, "int", 0, "int", 0, "int", weight, "uint", 0, "uint", 0, "uint", 0
            , "uint", 1, "uint", 0, "uint", 0, "uint", 5, "uint", 0, "str", face, "ptr")     ; CLEARTYPE_QUALITY
        of := DllCall("SelectObject", "ptr", dc, "ptr", f, "ptr")
        DllCall("SetBkMode", "ptr", dc, "int", 1)
        DllCall("SetTextColor", "ptr", dc, "uint", col)
        NumPut("int", x1, "int", y1, "int", x2, "int", y2, rc)
        DllCall("DrawTextW", "ptr", dc, "str", str, "int", -1, "ptr", rc, "uint", 0x25)   ; 가운데·한 줄
        DllCall("SelectObject", "ptr", dc, "ptr", of)
        DllCall("DeleteObject", "ptr", f)
    }
    Fill(0, 0, w, h, BGR("000000"))                              ; 키 사이 틈 = 검정
    gap := Max(2, Round(Min(w, h) * 0.015)), cw := (w - 3 * gap) / 4, ch := (h - 4 * gap) / 5
    fs := Max(9, Round(Min(cw, ch) * 0.37))                      ; 글자 크기 (팝업과 비슷하게)
    for k in layout {
        x := Round(k[3] * (cw + gap)), y := Round(k[4] * (ch + gap))
        kw := Round(k[5] * cw + (k[5] - 1) * gap), kh := Round(k[6] * ch + (k[6] - 1) * gap)
        Fill(x, y, x + kw, y + kh, BGR(bg))
        small := (k[1] = "Enter" || k[1] = "NumLock")
        px := small ? Round(fs * 0.7) : fs
        if (k[1] = "NumLock")
            Txt(k[2], x, y + kh - Round(kh * 0.45), x + kw, y + kh, px, BGR(tc))   ; Num 은 칸 아래쪽
        else
            Txt(k[2], x, y, x + kw, y + kh, px, BGR(tc))
    }
    gs := Round(Min(cw, ch) * 0.5)
    Txt(Chr(0x2699), 1, 0, 1 + gs, gs, Round(gs * 0.8), BGR("BBBBBB"), "Segoe UI Symbol", 400)   ; ⚙
    DllCall("SelectObject", "ptr", dc, "ptr", obm)
    DllCall("DeleteDC", "ptr", dc)
    return bm
}

; 색 고르기 창 (Windows 기본). hex = "RRGGBB" → 고른 색 "RRGGBB" (취소하면 "")
PickColor(owner, hex) {
    static cust := Buffer(64, 0)
    P := A_PtrSize
    cc := Buffer(9 * P, 0)
    rgb := Integer("0x" hex)
    bgr := ((rgb & 0xFF) << 16) | (rgb & 0xFF00) | ((rgb >> 16) & 0xFF)
    NumPut("uint", 9 * P, cc, 0)
    NumPut("ptr", owner, cc, P)
    NumPut("uint", bgr, cc, 3 * P)
    NumPut("ptr", cust.Ptr, cc, 4 * P)
    NumPut("uint", 0x3, cc, 5 * P)                     ; CC_RGBINIT | CC_FULLOPEN
    if !DllCall("comdlg32\ChooseColorW", "ptr", cc)
        return ""
    bgr := NumGet(cc, 3 * P, "uint")
    return Format("{:02X}{:02X}{:02X}", bgr & 0xFF, (bgr >> 8) & 0xFF, (bgr >> 16) & 0xFF)
}

UpdateNumLock() {
    on := GetKeyState("NumLock", "T")
    keys["NumLock"].SetFont(on ? "c" KEY_TXT : "c9FA6B2")
    keys["NumLock"].Redraw()
}

; ---------- 엑셀 선택 셀 / 활성 창 추적 ----------
; 엑셀이 셀 편집 중이면 COM 호출이 거절되므로 그때는 ""를 돌려주고 무시합니다.
; 키패드 팝업용: 지금 엑셀 창에 붙은 엑셀 (엑셀이 여러 개 떠 있으면 ComObjActive 는 다른 엑셀을 줄 수 있음)
;   엑셀 연결을 붙잡아 두지 않음 - 붙잡아 두면 엑셀을 닫아도(Caps Lock + F4 등) 엑셀이 뒤에 남아
;   다음에 켤 때 문서 없는 빈 창이 뜸 (2026-12-21)
PadExcelApp() {
    hw := WinExist("A"), cls := ""
    try cls := WinGetClass("ahk_id " hw)
    if (cls != "XLMAIN")
        return ""
    xl := ExcelAppFromWindow(hw)
    return IsObject(xl) ? xl : ""
}

GetExcelCell() {
    global XL_NOCOM
    try {
        xl := PadExcelApp()
        if !IsObject(xl)
            throw Error("no excel")
    } catch {
        ; 엑셀에 연결이 안 됨 (대문자아니에요가 관리자 권한이고 엑셀은 일반 권한일 때 등)
        ;  → 선택 셀을 알 수 없으니 엑셀도 다른 앱처럼 Enter·방향키·클릭 때 팝업을 숨김
        XL_NOCOM := true
        return ""
    }
    XL_NOCOM := false
    try {
        return xl.ActiveWorkbook.Name "|" xl.ActiveSheet.Name "|" xl.ActiveCell.Address
    } catch {
        return ""                                   ; 셀 편집 중 (잠깐 거절됨)
    }
}

WatchCell() {
    global curCell, baseCell
    act := WinExist("A")
    ; 대상 창에서 다른 프로그램으로 전환하면 숨김
    if (TdlgHwnd() && act = TdlgHwnd())     ; 설정 창을 보는 동안은 미리보기 유지
        return
    if (shown && act != targetHwnd && act != g.Hwnd) {
        HidePad()
        return
    }
    if !IsExcelActive() || HasTarget("EXCEL.EXE") = 0
        return
    addr := GetExcelCell()
    if (addr = "")
        return
    curCell := addr
    if (shown && baseCell = "")   ; 키를 누른 순간 셀 편집 중이라 기준 셀을 못 읽었으면, 처음 읽힌 셀을 기준으로
        baseCell := addr
    if (shown && baseCell != "" && addr != baseCell) {
        HidePad()
        return
    }
    UpdateCellRect()
}

; 엑셀 선택 셀의 화면 좌표 (셀 편집 중에는 COM이 거절되어 마지막 값 유지)
UpdateCellRect() {
    global cellRect
    try {
        xl := PadExcelApp()
        c := xl.ActiveCell
        pane := xl.ActiveWindow.ActivePane
        x1 := pane.PointsToScreenPixelsX(c.Left)
        y1 := pane.PointsToScreenPixelsY(c.Top)
        x2 := pane.PointsToScreenPixelsX(c.Left + c.Width)
        y2 := pane.PointsToScreenPixelsY(c.Top + c.Height)
        cellRect := [x1, y1, x2, y2]
    }
}

; 현재 입력 커서 영역 [x1, y1, x2, y2] (없으면 "")
GetCursorRect() {
    if IsExcelActive() && IsObject(cellRect)
        return cellRect
    try {
        if CaretGetPos(&cx, &cy)
            return [cx - 2, cy - 2, cx + 4, cy + 24]
    }
    return ""
}
SetTimer(WatchCell, POLL_MS)

; 설정 창(tdlg)의 창 번호. 창이 이미 닫혀 없어졌으면 0 (그리고 tdlg 를 비움) - 2026-12-18
;   설정 창을 닫은 뒤에도 tdlg 에 없어진 창이 남아 있어 "Gui has no window." 오류가 나던 것을 막음
TdlgHwnd() {
    global tdlg
    if !IsObject(tdlg)
        return 0
    try return tdlg.Hwnd
    tdlg := 0
    return 0
}

; ---------- 다른 팝업과 겹침 처리 ----------
IsVisibleWin(hwnd) {
    try
        return (WinGetStyle("ahk_id " hwnd) & 0x10000000) ? true : false
    catch
        return false
}

; 피해야 할 "다른 팝업"인지 판단 (대화상자, 항상 위 창, 다른 창에 딸린 팝업, 알림 등)
IsOtherPopup(hwnd) {
    if (hwnd = g.Hwnd || hwnd = targetHwnd)
        return false
    if (TdlgHwnd() && hwnd = TdlgHwnd())
        return false
    try {
        if (WinGetPID("ahk_id " hwnd) = MY_PID)
            return false
        st := WinGetStyle("ahk_id " hwnd)
        ex := WinGetExStyle("ahk_id " hwnd)
        cls := WinGetClass("ahk_id " hwnd)
        WinGetPos(, , &w, &h, "ahk_id " hwnd)
    } catch
        return false
    if !(st & 0x10000000) || (st & 0x20000000)           ; 안 보이거나 최소화
        return false
    if (w < 20 || h < 20)
        return false
    if (w >= SysGet(78) * 0.9 && h >= SysGet(79) * 0.9)  ; 화면 전체 크기 창은 제외
        return false
    for c in ["Shell_TrayWnd", "Shell_SecondaryTrayWnd", "Progman", "WorkerW", "tooltips_class32", "SysShadow", "NotifyIconOverflowWindow",
              "IME", "MSCTFIME UI", "CiceroUIWndFrame", "Windows.UI.Input.InputSite.WindowClass"]
        if (cls = c)
            return false
    cloaked := 0                                         ; 화면에 안 보이는 UWP 창 제외
    DllCall("dwmapi\DwmGetWindowAttribute", "ptr", hwnd, "int", 14, "int*", &cloaked, "int", 4)
    if cloaked
        return false
    owned := DllCall("GetWindow", "ptr", hwnd, "uint", 4, "ptr")   ; GW_OWNER
    return (ex & 0x8) || (cls = "#32770") || ((st & 0x80000000) && owned)
}

; (x,y,w,h) 영역과 겹치는 다른 팝업을 찾아 그 창과 위치를 돌려줌
FindOverlap(x, y, w, h, &ox, &oy, &ow, &oh) {
    for hwnd in WinGetList() {
        if !IsOtherPopup(hwnd)
            continue
        try WinGetPos(&ox, &oy, &ow, &oh, "ahk_id " hwnd)
        catch
            continue
        if (x < ox + ow && ox < x + w && y < oy + oh && oy < y + h)
            return hwnd
    }
    return 0
}

CheckOverlap() {
    global blockedBy
    if !shown
        return
    try WinGetPos(&x, &y, &w, &h, g)
    catch
        return
    ml := SysGet(76), mt := SysGet(77), mr := ml + SysGet(78), mb := mt + SysGet(79)

    ; 1) 입력 커서가 팝업에 가려지면 커서 왼쪽으로 이동 (자리가 없으면 오른쪽)
    if IsObject(cr := GetCursorRect()) {
        pad := 12
        if (x < cr[3] + pad && cr[1] - pad < x + w && y < cr[4] + pad && cr[2] - pad < y + h) {
            nx := cr[1] - pad - w
            if (nx < ml)
                nx := Min(mr - w, cr[3] + pad)
            x := nx
            WinMove(x, y, , , g)
        }
    }

    ; 2) 다른 팝업과 겹치면 왼쪽 아래로 이동, 계속 겹치면 강제 종료
    moves := 0
    loop {
        o := FindOverlap(x, y, w, h, &ox, &oy, &ow, &oh)
        if !o
            return
        if (moves >= MAX_MOVES) {
            ForceClose(o, x, y)
            return
        }
        ; 겹친 팝업의 왼쪽 바깥으로, 조금 아래로 이동
        nx := Max(ml, ox - w - 10)
        ny := Min(mb - h, y + 30)
        if (nx = x && ny = y) {          ; 더 옮길 공간이 없음
            ForceClose(o, x, y)
            return
        }
        x := nx, y := ny
        WinMove(x, y, , , g)
        moves++
    }
}

ForceClose(other, x, y) {
    global blockedBy
    HidePad()
    blockedBy := other
    ToolTip(CLOSE_MSG, x, y)
    SetTimer(() => ToolTip(), -2500)
}


; ---------- 표시 / 숨김 ----------
ShowPad(hw := 0) {
    global shown, baseCell, targetHwnd, blockedBy
    if shown
        return
    ; 겹쳐서 강제 종료했던 팝업이 아직 떠 있으면 다시 띄우지 않음
    if blockedBy {
        if IsVisibleWin(blockedBy)
            return
        blockedBy := 0
    }
    targetHwnd := hw ? hw : WinExist("A")
    ; 엑셀이면 키를 누르기 직전의 선택 셀을 기준으로 삼음
    baseCell := (!hw && IsExcelActive()) ? (curCell != "" ? curCell : GetExcelCell()) : ""
    ; 대상 창의 오른쪽 아래에 표시
    try {
        WinGetPos(&ex, &ey, &ew, &eh, "ahk_id " targetHwnd)
    } catch {
        MonitorGetWorkArea(MonitorGetPrimary(), &ex, &ey, &r, &b)
        ew := r - ex, eh := b - ey
    }
    ; 숨긴 상태로 크기를 정한 뒤, 화면 배율(DPI)·창 테두리까지 포함한 실제 크기로 위치 계산
    g.Show(Format("w{} h{} NoActivate Hide", GW, GH))
    DetectHiddenWindows(true)
    WinGetPos(, , &aw, &ah, g)
    x := ex + ew - aw - MARGIN_R
    y := ey + eh - ah - MARGIN_B
    ; 화면(모든 모니터) 밖으로 나가지 않게 보정
    ml := SysGet(76), mt := SysGet(77), mr := ml + SysGet(78), mb := mt + SysGet(79)
    x := Max(ml, Min(x, mr - aw))
    y := Max(mt, Min(y, mb - ah))
    WinMove(x, y, , , g)
    WinSetTransparent(ALPHA, g)
    DetectHiddenWindows(false)
    DllCall("ShowWindow", "ptr", g.Hwnd, "int", 4)   ; 4 = 포커스 없이 표시
    shown := true
    CheckOverlap()
    SetTimer(CheckOverlap, OVERLAP_MS)
}

HidePad() {
    global shown, typed, newLine, baseCell
    SetTimer(CheckOverlap, 0)
    SetTimer(PadIdleHide, 0)
    g.Hide()
    shown := false
    baseCell := ""
    typed := "", newLine := false
    disp.Value := ""
}

TogglePad() {
    global enabled
    enabled := !enabled
    if !enabled
        HidePad()
    TrayTip("대문자아니에요", enabled ? "켜짐" : "꺼짐", 1)
}
