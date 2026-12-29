# Steam 게임 실행 런처

`launch-game.ps1`은 아래 순서로 동작합니다.

1. Steam이 꺼져 있으면 실행합니다.
2. `loginusers.vdf`의 최근 계정이 `ExpectedSteamId`와 같은지 확인합니다. 다르면 저장 계정인지 확인하고, 저장돼 있으면 사용자가 Steam UI에서 전환할 때까지 기다립니다.
3. 자동 연결 설정이 된 VPN 클라이언트를 실행합니다.
4. 오버레이 앱을 실행합니다.
5. Steam App ID로 게임을 실행합니다.

`launch-game.json`의 경로, SteamID64, App ID를 실제 값으로 바꾸세요. 비밀번호나 인증 코드는 설정 파일에 저장하지 않습니다. Steam이 계정 선택 UI를 제공하지만 스크립트가 저장 계정을 직접 선택하는 공식 명령은 확인하지 못했으므로, 계정이 다르면 Steam UI에서 직접 선택해야 합니다. 런처는 선택 완료를 감지한 뒤 계속 진행합니다.

## SteamID64 확인

SteamID64는 계정마다 다른 17자리 숫자입니다. 이 런처는 Steam에 저장된 계정만 전환 대기 대상으로 인식하므로, Steam의 `loginusers.vdf`에서 계정 이름과 숫자 키를 확인할 수 있습니다.

1. Steam을 종료합니다.
2. `launch-game.json`의 `LoginUsersPath`에 적힌 `loginusers.vdf`를 메모장으로 엽니다.
3. 원하는 계정의 `AccountName`(로그인 이름) 또는 `PersonaName`(프로필 표시 이름)을 찾습니다.
4. 해당 계정 항목을 감싸는 가장 바깥쪽의 17자리 숫자가 SteamID64입니다. 그 숫자를 `ExpectedSteamId`에 입력합니다.

예를 들어 항목이 `"76561198000000000" { ... "AccountName" "mylogin" ... }`라면 `ExpectedSteamId` 값은 `76561198000000000`입니다. `AccountName`과 `PersonaName`이 비슷하거나 같은 경우가 있으니, 대상 계정을 구분할 때는 Steam 로그인 이름도 함께 확인하세요.

## App ID 확인

Steam 상점에서 게임 페이지를 열고 주소의 `/app/` 바로 뒤에 있는 숫자를 사용합니다. 예를 들어 `https://store.steampowered.com/app/123456/Example_Game/` 주소라면 App ID는 `123456`입니다. 숫자만 `Game.AppId`에 입력하면 됩니다.

`start-game.cmd`를 더블클릭하면 실행됩니다. 이 파일이 같은 폴더의 PowerShell 런처를 실행 정책 우회 옵션과 함께 호출합니다. 오류가 나면 창이 닫히지 않고 메시지를 보여줍니다.

직접 PowerShell에서 실행하려면:

```powershell
powershell -ExecutionPolicy Bypass -File .\launch-game.ps1
```

오버레이가 Steam 게임 오버레이를 뜻한다면 별도 앱 실행은 필요하지 않습니다. Steam 설정에서 오버레이를 켜고, 게임의 Steam 오버레이가 켜져 있는지 확인하세요. Discord/Overwolf 등 별도 오버레이라면 해당 실행 파일 경로를 설정합니다.
