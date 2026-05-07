*** Settings ***
Documentation    Testy dla zarzadzania uzytkownikiem.
Resource         ../../resources/api/user.resource


*** Test Cases ***
Domyslny Admin Powinien Istniec
    [Tags]    smoke
    [Documentation]    Sprawdza, czy domyslny uzytkownik admin istnieje w systemie.
    ${response}=    Send GET Request    /user/${DEFAULT_ADMIN_USERNAME}    expected_status_code=200
    ${username}=    Get Json Field    ${response}    username
    Should Be Equal    ${username}    ${DEFAULT_ADMIN_USERNAME}

Logowanie Domyslnego Uzytkownika Powinno Zwracac Token
    [Documentation]    Sprawdza, czy logowanie domyslnego uzytkownika zwraca token.
    [Teardown]    Logout
    Login As Default Admin
    Should Not Be Empty    ${token}

Utworzenie Oraz Logowanie Testowego Uzytkownika
    [Documentation]    Sprawdza, czy mozna utworzyc testowego uzytkownika i zalogowac sie na niego.
    [Teardown]    Logout
    [Tags]    regression
    Create Authenticated Test User
    Should Not Be Empty    ${token}

Aktualizacja emaila Testowego Uzytkownika
    [Documentation]    Sprawdza, czy mozna zaktualizowac email testowego uzytkownika.
    [Setup]    Create Authenticated Test User
    [Teardown]    Logout
    VAR    ${update_payload}    {"email": "janusz@xxx.com"}
    ${response}=    Update Test User    payload=${update_payload}
    ${user_response}=    Send GET Request    /user/${TEST_USERNAME}    expected_status_code=200
    ${email}=    Get Json Field    ${user_response}    email
    Should Be Equal    ${email}    janusz@xxx.com

Logowanie użytkownika z nieprawidłowym hasłem
    [Documentation]    Sprawdza, czy mozna utworzyc uzytkownika i zalogowac sie przy pomocy niepoprawnego hasła
    [Setup]    Create Test User
    [Teardown]    Logout
    ${auth}=    Evaluate   ($test_username, "Test123")
    ${response}=    Send GET Request    /user/login    auth=${auth}    expected_status_code=401
    ${message}=    Get Json Field    ${response}    detail
    Should Be Equal    ${message}    Invalid username or password

Tworzenie użytkownika z istniejącym już loginem
    [Documentation]    Sprawdza, czy mozna utworzyc uzytkownika nadając mu istniejący już w bazie login
    [Setup]    Create Test User
    [Teardown]    Logout
    ${headers}=    Create Json Headers
    ${payload}=    Build User Payload    username=${test_username}    password=${test_password}
    ${body}=    Serialize To Json    ${payload}
    ${response}=    Send POST Request    /user    payload=${body}    headers=${headers}    expected_status_code=400
    ${message}=    Get Json Field    ${response}    message
    Should Be Equal    ${message}    Username already exists

Pobranie informacji na temat użytkownika, który nie istnieje
    [Documentation]    Sprawdza, czy domyslny uzytkownik admin istnieje w systemie.
    VAR    ${nonexistinguser}    student_idonotexist
    ${response}=    Send GET Request    /user/${nonexistinguser}    expected_status_code=404
    ${message}=    Get Json Field    ${response}    message
    Should Be Equal    ${message}    User not found