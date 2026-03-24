*** Settings ***
Resource          ${PICOLAYER_KEYWORDS}
Test Setup        Reset Emulation
Test Teardown     Reset Emulation

*** Variables ***
${SHELL_PROMPT}    shell>

*** Keywords ***
Start Test
    Start Emulation
    Create Terminal Tester      sysbus.usart2
    Wait For Prompt On Uart     ${SHELL_PROMPT}

*** Test Cases ***
Ping
    [Documentation]             Ping Pong
    [Tags]                      non_critical  factory  uart

    Start Test

    Write Line To Uart          ping
    Wait For Line On Uart       PONG


Help Menu
    [Documentation]             Prints help menu of the command prompt
    [Tags]                      critical  uart

    Start Test

    Write Line To Uart          help
    Wait For Line On Uart       help: Lists all commands
    Wait For Line On Uart       ping: Prints PONG


Greet
    [Documentation]             Greets given name
    [Tags]                      non_critical  uart  input

    Start Test

    Write Line To Uart              greet Tyler

    ${p}=  Wait For Line On Uart    Hello (\\w+)!     treatAsRegex=true
    Should Be True                  'Tyler' == """${p.groups[0]}"""


Trigger Fault
    [Documentation]             Should fail, but fine since non_critical
    [Tags]                      non_critical  uart  input

    Start Test

    Write Line To Uart              fault

    # By now we've crashed — this is expected to fail
    Wait For Line On Uart           Nope     timeout=2
