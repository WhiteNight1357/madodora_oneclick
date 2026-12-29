# 마도드라 원클릭 런처

`launch-game.ps1`은 아래 순서로 동작합니다.

1. Steam이 꺼져 있으면 실행합니다.
2. `loginusers.vdf`의 계정별 `timestamp`를 비교해 `ExpectedSteamId`가 가장 최근에 사용된 계정인지 확인합니다. 다르면 저장 계정인지 확인하고, 저장돼 있으면 사용자가 Steam UI에서 전환할 때까지 기다립니다.
3. 자동 연결 설정이 된 VPN 클라이언트를 실행합니다.
4. 오버레이 앱을 실행합니다.
5. Steam App ID로 게임을 실행합니다.

`launch-game.json`의 경로, SteamID64, App ID를 실제 값으로 바꾸세요. 비밀번호나 인증 코드는 설정 파일에 저장하지 않습니다. 계정이 다르면 Steam UI에서 직접 선택해야 합니다. 런처는 선택 완료를 감지한 뒤 계속 진행합니다.

VPN과 오버레이는 기본적으로 각 실행 파일이 있는 폴더를 작업 디렉터리로 사용합니다. 별도 폴더가 필요하면 해당 설정에 `"WorkingDirectory": "C:/경로"`를 추가하세요.

## SteamID64 확인

SteamID64는 계정마다 다른 17자리 숫자입니다. 이 런처는 Steam에 저장된 계정만 전환 대기 대상으로 인식하므로, Steam의 `loginusers.vdf`에서 계정 이름과 숫자 키를 확인할 수 있습니다.

1. Steam을 종료합니다.
2. `C:/Program Files (x86)/Steam/config`의 `loginusers.vdf`를 메모장으로 엽니다.
3. 원하는 계정의 `AccountName`(로그인 이름) 또는 `PersonaName`(프로필 표시 이름)을 찾습니다.
4. 해당 계정 항목을 감싸는 가장 바깥쪽의 17자리 숫자가 SteamID64입니다. 그 숫자를 `ExpectedSteamId`에 입력합니다.

예를 들어 항목이 `"76561198000000000" { ... "AccountName" "mylogin" ... }`라면 `ExpectedSteamId` 값은 `76561198000000000`입니다. `AccountName`과 `PersonaName`이 비슷하거나 같은 경우가 있으니, 대상 계정을 구분할 때는 Steam 로그인 이름도 함께 확인하세요.

## App ID 확인

Steam 상점에서 게임 페이지를 열고 주소의 `/app/` 바로 뒤에 있는 숫자를 사용합니다. 예를 들어 `https://store.steampowered.com/app/123456/Example_Game/` 주소라면 App ID는 `123456`입니다. 숫자만 `Game.AppId`에 입력하면 됩니다.

마도드라의 경우에는 2987800입니다.

`start-game.cmd`를 더블클릭하면 실행됩니다. 이 파일이 같은 폴더의 PowerShell 런처를 실행 정책 우회 옵션과 함께 호출합니다. 오류가 나면 창이 닫히지 않고 메시지를 보여줍니다.
이 파일의 바로가기를 만들어서 사용하는 것을 권장합니다.

직접 PowerShell에서 실행하려면:

```powershell
powershell -ExecutionPolicy Bypass -File .\launch-game.ps1
```

