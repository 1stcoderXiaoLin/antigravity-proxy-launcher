-- 启动本机 Antigravity，并为它及继承环境的后台进程指定 Clash HTTP 代理。
-- 已运行的实例不会重新读取启动环境，因此提示用户保存工作并完全退出后再启动。
on run
    set appExecutable to "/Applications/Antigravity.app/Contents/MacOS/Antigravity"
    -- 确认可执行文件存在且有执行权限，检测失败时显示具体系统错误以便定位原因。
    try
        do shell script "/bin/test -x " & quoted form of appExecutable
    on error errorMessage number errorNumber
        display dialog ("无法执行反重力程序：" & appExecutable & "。\n\n系统错误（" & errorNumber & "）：" & errorMessage) buttons {"好"} default button "好" with icon caution
        return
    end try

    -- 检查主进程而非 Helper 子进程，避免向已有实例转交启动请求后丢失代理环境。
    set isRunning to do shell script "/usr/bin/pgrep -f '^/Applications/Antigravity[.]app/Contents/MacOS/Antigravity([[:space:]]|$)' >/dev/null && echo yes || echo no"
    if isRunning is "yes" then
        display dialog "反重力已经运行。请先保存工作，在反重力中按 ⌘Q 完全退出，再双击本启动器。\n\n启动器不会强制关闭你的工作。" buttons {"好"} default button "好" with icon caution
        return
    end if

    -- 端口可连接仅说明本地代理入口可用，完整登录与模型请求仍由反重力实际验证。
    try
        do shell script "/usr/bin/nc -z -G 2 127.0.0.1 7897"
    on error
        display dialog "无法连接 Clash 的 127.0.0.1:7897。请先启动 Clash Verge，并确认混合代理端口为 7897，再打开本启动器。" buttons {"好"} default button "好" with icon caution
        return
    end try

    -- 大小写变量兼容不同 HTTP 客户端；本机回环地址直连，供界面与后台相互通信。
    -- 使用独立进程启动，启动器退出后应用继续运行；启动输出保存在应用日志目录。
    set logDirectory to (POSIX path of (path to library folder from user domain)) & "Logs/Antigravity"
    set logFile to logDirectory & "/proxy-launcher.log"
    do shell script "/bin/mkdir -p " & quoted form of logDirectory
    set launchCommand to "/usr/bin/nohup /usr/bin/env HTTP_PROXY=http://127.0.0.1:7897 HTTPS_PROXY=http://127.0.0.1:7897 http_proxy=http://127.0.0.1:7897 https_proxy=http://127.0.0.1:7897 NO_PROXY=localhost,127.0.0.1,::1 no_proxy=localhost,127.0.0.1,::1 " & quoted form of appExecutable & " >> " & quoted form of logFile & " 2>&1 < /dev/null &"
    do shell script launchCommand
end run
